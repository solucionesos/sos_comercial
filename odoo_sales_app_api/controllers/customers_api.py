from odoo import http
from odoo.http import request

class CustomersAPI(http.Controller):
    @http.route('/api/v1/customers', type='json', auth='public', methods=['POST'], csrf=False)
    def handle_customers(self, **kw):
        try:
            customers = request.env['res.partner'].sudo().search([
                '|', ('customer_rank', '>', 0), ('is_company', '=', True)
            ])

            customer_list = []
            for c in customers:
                debt = c.credit if hasattr(c, 'credit') else 0.0
                is_overdue = debt > 0.0

                customer_list.append({
                    'id': c.id,
                    'name': c.name,
                    'contact': c.phone or c.email or 'Sin contacto',
                    'debt': round(debt, 2),
                    'overdue': is_overdue,
                })

            return {
                'status': 'success',
                'data': customer_list,
                'message': 'Directorio sincronizado'
            }

        except Exception as e:
            import traceback
            return {
                'status': 'error',
                'message': f"{str(e)}\n{traceback.format_exc()}"
            }
