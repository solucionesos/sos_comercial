import json
from datetime import datetime, timedelta

from odoo import http
from odoo.http import request


class SosComercialVisitMapController(http.Controller):

    @http.route('/sos_comercial/map', type='http', auth='user', website=False)
    def render_map(self, **kw):
        domain = []

        user_id = kw.get('user_id')
        partner_id = kw.get('partner_id')
        concept_id = kw.get('concept_id')
        date_filter = kw.get('date_filter', 'month')
        start_date_str = kw.get('start_date') or ''
        end_date_str = kw.get('end_date') or ''

        if user_id and user_id != 'all':
            try:
                domain.append(('user_id', '=', int(user_id)))
            except ValueError:
                pass

        if partner_id and partner_id != 'all':
            try:
                domain.append(('partner_id', '=', int(partner_id)))
            except ValueError:
                pass

        if concept_id and concept_id != 'all':
            try:
                domain.append(('concept_id', '=', int(concept_id)))
            except ValueError:
                pass

        now = datetime.now()
        start_date = None
        end_date = None

        if date_filter == 'today':
            start_date = now.replace(hour=0, minute=0, second=0, microsecond=0)
            end_date = now.replace(hour=23, minute=59, second=59, microsecond=999999)
        elif date_filter == 'week':
            start_date = (now - timedelta(days=now.weekday())).replace(hour=0, minute=0, second=0, microsecond=0)
            end_date = (start_date + timedelta(days=6)).replace(hour=23, minute=59, second=59, microsecond=999999)
        elif date_filter == 'month':
            start_date = now.replace(day=1, hour=0, minute=0, second=0, microsecond=0)
            next_month = now.replace(day=28) + timedelta(days=4)
            end_date = (next_month - timedelta(days=next_month.day)).replace(
                hour=23, minute=59, second=59, microsecond=999999
            )
        elif date_filter == 'year':
            start_date = now.replace(month=1, day=1, hour=0, minute=0, second=0, microsecond=0)
            end_date = now.replace(month=12, day=31, hour=23, minute=59, second=59, microsecond=999999)
        elif date_filter == 'custom':
            if start_date_str:
                try:
                    start_date = datetime.strptime(start_date_str, '%Y-%m-%d')
                except ValueError:
                    pass
            if end_date_str:
                try:
                    end_date = datetime.strptime(end_date_str, '%Y-%m-%d').replace(
                        hour=23, minute=59, second=59, microsecond=999999
                    )
                except ValueError:
                    pass

        if start_date:
            domain.append(('checkin_time', '>=', start_date))
        if end_date:
            domain.append(('checkin_time', '<=', end_date))

        visits = request.env['sos.visit.report'].search(domain, order='checkin_time desc')
        users = request.env['res.users'].sudo().search([('share', '=', False)], order='name asc')
        partners = request.env['res.partner'].sudo().search(
            ['|', ('customer_rank', '>', 0), ('is_company', '=', True)], order='name asc'
        )
        concepts = request.env['sos.visit.concept'].sudo().search([('active', '=', True)], order='sequence asc')

        visits_payload = []
        for v in visits:
            if not v.latitude and not v.longitude:
                continue
            visits_payload.append({
                'id': v.id,
                'name': v.name,
                'user_name': v.user_id.name or '',
                'partner_name': v.partner_id.name or '',
                'concept_name': v.concept_id.name or '',
                'action_type': v.action_type or 'note',
                'checkin_time': v.checkin_time.strftime('%Y-%m-%d %H:%M') if v.checkin_time else '',
                'latitude': float(v.latitude),
                'longitude': float(v.longitude),
                'description': v.description or '',
                'order_id': v.order_id.id if v.order_id else None,
                'order_name': v.order_id.name if v.order_id else None,
                'payment_id': v.payment_id.id if v.payment_id else None,
                'payment_name': (v.payment_id.name or v.payment_id.ref or 'Ver Recaudo') if v.payment_id else None,
            })

        return request.render('sos_comercial_api.visit_map_template', {
            'visits_count': len(visits_payload),
            'visits_json': json.dumps(visits_payload),
            'users': users,
            'partners': partners,
            'concepts': concepts,
            'selected_user_id': int(user_id) if (user_id and user_id != 'all' and user_id.isdigit()) else 'all',
            'selected_partner_id': int(partner_id) if (partner_id and partner_id != 'all' and partner_id.isdigit()) else 'all',
            'selected_concept_id': int(concept_id) if (concept_id and concept_id != 'all' and concept_id.isdigit()) else 'all',
            'date_filter': date_filter,
            'start_date': start_date_str,
            'end_date': end_date_str,
        })
