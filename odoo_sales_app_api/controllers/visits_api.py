from odoo import http
from odoo.http import request

class VisitsAPI(http.Controller):
    @http.route('/api/v1/concepts', type='json', auth='public', methods=['POST'], csrf=False)
    def get_concepts(self, **kw):
        try:
            concepts = request.env['sales.visit.concept'].sudo().search([('active', '=', True)])
            concept_list = [{'id': c.id, 'name': c.name} for c in concepts]

            # Si no hay conceptos creados en la DB, inicializar los por defecto requeridos
            if not concept_list:
                default_names = ['Toma de pedido', 'Recaudo', 'Entrega de muestras', 'Visita no exitosa']
                for name in default_names:
                    new_concept = request.env['sales.visit.concept'].sudo().create({'name': name})
                    concept_list.append({'id': new_concept.id, 'name': new_concept.name})

            return {
                'status': 'success',
                'data': concept_list,
                'message': 'Conceptos obtenidos con éxito'
            }
        except Exception as e:
            import traceback
            return {
                'status': 'error',
                'message': f"{str(e)}\n{traceback.format_exc()}"
            }

    @http.route('/api/v1/visits', type='json', auth='public', methods=['POST'], csrf=False)
    def handle_visits(self, **kw):
        try:
            visit_vals = {
                'partner_id': kw.get('partner_id'),
                'latitude': kw.get('latitude', 0.0),
                'longitude': kw.get('longitude', 0.0),
                'concept_id': kw.get('concept_id'),
                'order_id': kw.get('order_id'),
                'payment_id': kw.get('payment_id'),
                'description': kw.get('description'),
            }

            new_visit = request.env['sales.visit.report'].sudo().create(visit_vals)

            return {
                'status': 'success',
                'message': 'Visita registrada con éxito',
                'visit_id': new_visit.id
            }

        except Exception as e:
            import traceback
            return {
                'status': 'error',
                'message': f"{str(e)}\n{traceback.format_exc()}"
            }
