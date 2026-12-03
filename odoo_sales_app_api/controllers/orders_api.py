from odoo import http
from odoo.http import request

class OrdersAPI(http.Controller):
    @http.route('/api/v1/orders', type='json', auth='public', methods=['POST'], csrf=False)
    def handle_orders(self, **kw):
        try:
            partner_id = kw.get('partner_id')
            lines = kw.get('lines', [])

            if not partner_id or not lines:
                return {'status': 'error', 'message': 'Datos de pedido incompletos'}

            order_lines = []
            for line in lines:
                order_lines.append((0, 0, {
                    'product_id': line['product_id'],
                    'product_uom_qty': line['quantity'],
                    'price_unit': line['price_unit'],
                }))

            sale_order = request.env['sale.order'].sudo().create({
                'partner_id': partner_id,
                'user_id': request.env.user.id if request.env.user else None,
                'order_line': order_lines,
            })

            auto_confirm = request.env.company.mobile_auto_confirm_orders
            if auto_confirm:
                sale_order.action_confirm()

            return {
                'status': 'success',
                'message': 'Pedido creado exitosamente',
                'order_id': sale_order.id,
                'state': sale_order.state,
                'name': sale_order.name
            }

        except Exception as e:
            import traceback
            return {
                'status': 'error',
                'message': f"{str(e)}\n{traceback.format_exc()}"
            }
