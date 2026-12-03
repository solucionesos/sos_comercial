from odoo import http
from odoo.http import request
from datetime import datetime, timedelta

class VisitMapController(http.Controller):
    @http.route('/sales_visit/map', type='http', auth='user', website=True)
    def render_map(self, **kw):
        domain = []

        # Obtener filtros de query parameters
        user_id = kw.get('user_id')
        partner_id = kw.get('partner_id')
        date_filter = kw.get('date_filter', 'today') # today, week, month, year, custom
        start_date_str = kw.get('start_date')
        end_date_str = kw.get('end_date')

        # Filtro de Asesor
        if user_id and user_id != 'all':
            domain.append(('user_id', '=', int(user_id)))

        # Filtro de Cliente
        if partner_id and partner_id != 'all':
            domain.append(('partner_id', '=', int(partner_id)))

        # Filtro de Fecha
        now = datetime.now()
        start_date = None
        end_date = None

        if date_filter == 'today':
            start_date = now.replace(hour=0, minute=0, second=0, microsecond=0)
            end_date = now.replace(hour=23, minute=59, second=59, microsecond=999)
        elif date_filter == 'week':
            start_date = now - timedelta(days=now.weekday())
            start_date = start_date.replace(hour=0, minute=0, second=0, microsecond=0)
            end_date = start_date + timedelta(days=6)
            end_date = end_date.replace(hour=23, minute=59, second=59, microsecond=999)
        elif date_filter == 'month':
            start_date = now.replace(day=1, hour=0, minute=0, second=0, microsecond=0)
            next_month = (now.replace(day=28) + timedelta(days=4))
            end_date = (next_month - timedelta(days=next_month.day)).replace(hour=23, minute=59, second=59, microsecond=999)
        elif date_filter == 'year':
            start_date = now.replace(month=1, day=1, hour=0, minute=0, second=0, microsecond=0)
            end_date = now.replace(month=12, day=31, hour=23, minute=59, second=59, microsecond=999)
        elif date_filter == 'custom':
            if start_date_str:
                start_date = datetime.strptime(start_date_str, '%Y-%m-%d')
            if end_date_str:
                end_date = datetime.strptime(end_date_str, '%Y-%m-%d').replace(hour=23, minute=59, second=59, microsecond=999)

        if start_date:
            domain.append(('checkin_time', '>=', start_date))
        if end_date:
            domain.append(('checkin_time', '<=', end_date))

        # Consultar visitas con el dominio filtrado
        visits = request.env['sales.visit.report'].sudo().search(domain)

        # Consultar asesores y clientes para los filtros del frontend
        users = request.env['res.users'].sudo().search([])
        partners = request.env['res.partner'].sudo().search([('customer_rank', '>', 0)])

        return request.render('odoo_sales_app_api.visit_map_template', {
            'visits': visits,
            'users': users,
            'partners': partners,
            'selected_user_id': int(user_id) if (user_id and user_id != 'all') else 'all',
            'selected_partner_id': int(partner_id) if (partner_id and partner_id != 'all') else 'all',
            'date_filter': date_filter,
            'start_date': start_date_str or '',
            'end_date': end_date_str or '',
        })
