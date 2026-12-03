from odoo import http
from odoo.http import request

class CatalogAPI(http.Controller):
    @http.route('/api/v1/catalog', type='json', auth='public', methods=['POST'], csrf=False)
    def handle_catalog(self, **kw):
        try:
            include_images = kw.get('include_images', False)

            # Consultar productos que se pueden vender
            products = request.env['product.product'].sudo().search([('sale_ok', '=', True)])

            product_list = []
            for p in products:
                prod_data = {
                    'id': p.id,
                    'name': p.name,
                    'default_code': p.default_code or '',
                    'list_price': p.list_price,
                    'qty_available': p.qty_available if hasattr(p, 'qty_available') else 0.0,
                    'category': p.categ_id.name if p.categ_id else 'General',
                    'image_base64': None,
                }
                if include_images and p.image_128:
                    import base64
                    prod_data['image_base64'] = base64.b64encode(p.image_128).decode('utf-8')

                product_list.append(prod_data)

            return {
                'status': 'success',
                'data': product_list,
                'message': 'Catálogo sincronizado'
            }

        except Exception as e:
            import traceback
            return {
                'status': 'error',
                'message': f"{str(e)}\n{traceback.format_exc()}"
            }
