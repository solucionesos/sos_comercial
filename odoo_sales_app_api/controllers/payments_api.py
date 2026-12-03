from odoo import http
from odoo.http import request

class PaymentsAPI(http.Controller):
    @http.route('/api/v1/payments', type='json', auth='public', methods=['POST'], csrf=False)
    def handle_payments(self, **kw):
        try:
            payment = request.env['account.payment'].sudo().create({
                'partner_id': kw.get('partner_id'),
                'amount': kw.get('amount'),
                'payment_type': 'inbound',
                'partner_type': 'customer',
                'ref': kw.get('reference', 'Abono desde App Móvil'),
            })

            return {
                'status': 'success',
                'message': 'Recaudo registrado',
                'payment_id': payment.id
            }

        except Exception as e:
            import traceback
            return {
                'status': 'error',
                'message': f"{str(e)}\n{traceback.format_exc()}"
            }
