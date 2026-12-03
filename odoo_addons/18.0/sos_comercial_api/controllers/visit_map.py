import json
import re
from datetime import datetime, timedelta

import pytz

from odoo import fields, http
from odoo.http import request

HEX_RE = re.compile(r'^#[0-9A-Fa-f]{6}$')
FALLBACK_USER_COLORS = [
    '#E17726', '#2563EB', '#059669', '#7C3AED',
    '#DB2777', '#0891B2', '#CA8A04', '#DC2626',
]


def _resolve_user_color(user):
    raw = (getattr(user, 'sos_map_color', None) or '').strip()
    if HEX_RE.match(raw):
        return raw.upper()
    return FALLBACK_USER_COLORS[user.id % len(FALLBACK_USER_COLORS)]


def _resolve_icon_kind(visit):
    action = visit.action_type or 'note'
    if action == 'order':
        return 'order'
    if action == 'payment':
        return 'payment'
    cname = (visit.concept_id.name or '').lower()
    if 'muestra' in cname or 'pop' in cname:
        return 'sample'
    if 'no exitosa' in cname or 'fallid' in cname or 'cerrad' in cname or 'no venta' in cname:
        return 'failed'
    return 'note'


class SosComercialVisitMapController(http.Controller):

    @http.route('/sos_comercial/map', type='http', auth='user', website=False)
    def render_map(self, **kw):
        domain = []

        raw_user_ids = request.httprequest.args.getlist('user_id')
        selected_user_ids = [int(uid) for uid in raw_user_ids if uid and uid.isdigit()]
        partner_id = kw.get('partner_id')
        concept_id = kw.get('concept_id')
        geofence_filter = kw.get('geofence_filter', 'all')
        date_filter = kw.get('date_filter', 'today')
        start_date_str = kw.get('start_date') or ''
        end_date_str = kw.get('end_date') or ''

        if selected_user_ids:
            domain.append(('user_id', 'in', selected_user_ids))

        if partner_id and partner_id != 'all' and partner_id.isdigit():
            domain.append(('partner_id', '=', int(partner_id)))

        if concept_id and concept_id != 'all' and concept_id.isdigit():
            domain.append(('concept_id', '=', int(concept_id)))

        if geofence_filter in ('on_site', 'nearby', 'out_of_range', 'unlocated'):
            domain.append(('geofence_status', '=', geofence_filter))

        tz_name = request.env.user.tz or 'America/Bogota'
        try:
            local_tz = pytz.timezone(tz_name)
        except Exception:
            local_tz = pytz.timezone('America/Bogota')

        now_local = datetime.now(local_tz)
        start_local = None
        end_local = None

        if date_filter == 'today':
            start_local = now_local.replace(hour=0, minute=0, second=0, microsecond=0)
            end_local = now_local.replace(hour=23, minute=59, second=59, microsecond=999999)
        elif date_filter == 'week':
            start_local = (now_local - timedelta(days=now_local.weekday())).replace(
                hour=0, minute=0, second=0, microsecond=0
            )
            end_local = (start_local + timedelta(days=6)).replace(
                hour=23, minute=59, second=59, microsecond=999999
            )
        elif date_filter == 'month':
            start_local = now_local.replace(day=1, hour=0, minute=0, second=0, microsecond=0)
            next_month = now_local.replace(day=28) + timedelta(days=4)
            end_local = (next_month - timedelta(days=next_month.day)).replace(
                hour=23, minute=59, second=59, microsecond=999999
            )
        elif date_filter == 'year':
            start_local = now_local.replace(month=1, day=1, hour=0, minute=0, second=0, microsecond=0)
            end_local = now_local.replace(month=12, day=31, hour=23, minute=59, second=59, microsecond=999999)
        elif date_filter == 'custom':
            if start_date_str:
                try:
                    d = datetime.strptime(start_date_str, '%Y-%m-%d')
                    start_local = local_tz.localize(d.replace(hour=0, minute=0, second=0))
                except ValueError:
                    pass
            if end_date_str:
                try:
                    d = datetime.strptime(end_date_str, '%Y-%m-%d')
                    end_local = local_tz.localize(d.replace(hour=23, minute=59, second=59))
                except ValueError:
                    pass

        if start_local:
            start_utc = start_local.astimezone(pytz.UTC).replace(tzinfo=None)
            domain.append(('checkin_time', '>=', fields.Datetime.to_string(start_utc)))
        if end_local:
            end_utc = end_local.astimezone(pytz.UTC).replace(tzinfo=None)
            domain.append(('checkin_time', '<=', fields.Datetime.to_string(end_utc)))

        # Orden cronológico ascendente para trazado de ruta 1 -> 2 -> 3
        visits = request.env['sos.visit.report'].search(domain, order='checkin_time asc, id asc')
        users = request.env['res.users'].sudo().search([('share', '=', False)], order='name asc')
        partners = request.env['res.partner'].sudo().search(
            ['|', ('customer_rank', '>', 0), ('is_company', '=', True)], order='name asc'
        )
        concepts = request.env['sos.visit.concept'].sudo().search([('active', '=', True)], order='sequence asc')

        visits_payload = []
        for v in visits:
            if not v.latitude and not v.longitude:
                continue

            checkin_local_dt = None
            if v.checkin_time:
                checkin_local_dt = pytz.UTC.localize(v.checkin_time).astimezone(local_tz)
            checkout_local_dt = None
            if v.checkout_time:
                checkout_local_dt = pytz.UTC.localize(v.checkout_time).astimezone(local_tz)

            duration_min = None
            if checkin_local_dt and checkout_local_dt and checkout_local_dt >= checkin_local_dt:
                duration_min = int((checkout_local_dt - checkin_local_dt).total_seconds() // 60)

            has_evidence = bool(v.evidence_image)
            visits_payload.append({
                'id': v.id,
                'name': v.name,
                'user_id': v.user_id.id,
                'user_name': v.user_id.name or '',
                'user_color': _resolve_user_color(v.user_id),
                'partner_id': v.partner_id.id,
                'partner_name': v.partner_id.name or '',
                'concept_name': v.concept_id.name or '',
                'action_type': v.action_type or 'note',
                'icon_kind': _resolve_icon_kind(v),
                'visit_day': checkin_local_dt.strftime('%Y-%m-%d') if checkin_local_dt else '',
                'checkin_time': checkin_local_dt.strftime('%Y-%m-%d %H:%M') if checkin_local_dt else '',
                'checkin_hour': checkin_local_dt.strftime('%H:%M') if checkin_local_dt else '',
                'duration_min': duration_min,
                'latitude': float(v.latitude),
                'longitude': float(v.longitude),
                'partner_lat': float(v.partner_id.sos_latitude or 0.0),
                'partner_lon': float(v.partner_id.sos_longitude or 0.0),
                'partner_geo_status': v.partner_id.sos_geo_status or 'none',
                'distance_meters': float(v.distance_meters or 0.0),
                'geofence_status': v.geofence_status or 'unlocated',
                'description': v.description or '',
                'order_id': v.order_id.id if v.order_id else None,
                'order_name': v.order_id.name if v.order_id else None,
                'payment_id': v.payment_id.id if v.payment_id else None,
                'payment_name': (v.payment_id.name or getattr(v.payment_id, 'memo', None) or getattr(v.payment_id, 'ref', None) or 'Ver Recaudo') if v.payment_id else None,
                'has_evidence': has_evidence,
                'evidence_url': f'/web/image/sos.visit.report/{v.id}/evidence_image' if has_evidence else None,
            })

        user_colors = {u.id: _resolve_user_color(u) for u in users}
        return request.render('sos_comercial_api.visit_map_template', {
            'visits_count': len(visits_payload),
            'visits_json': json.dumps(visits_payload),
            'tz_name': tz_name,
            'users': users,
            'user_colors': user_colors,
            'partners': partners,
            'concepts': concepts,
            'selected_user_ids': selected_user_ids,
            'selected_partner_id': int(partner_id) if (partner_id and partner_id != 'all' and partner_id.isdigit()) else 'all',
            'selected_concept_id': int(concept_id) if (concept_id and concept_id != 'all' and concept_id.isdigit()) else 'all',
            'geofence_filter': geofence_filter,
            'date_filter': date_filter,
            'start_date': start_date_str,
            'end_date': end_date_str,
        })
