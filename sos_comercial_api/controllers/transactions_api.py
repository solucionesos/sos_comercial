from odoo import Command, fields, http
from odoo.http import request

from .utils import (
    get_user_warehouse_scope,
    json_error,
    json_ok,
    parse_iso_utc,
    parse_json_body,
    require_api_token,
)


class SosComercialTransactionsController(http.Controller):

    @http.route(
        '/api/v2/sos-comercial/customers',
        type='http',
        auth='public',
        methods=['POST'],
        csrf=False,
    )
    @require_api_token
    def create_customer(self, **kw):
        body = parse_json_body()
        if body is None:
            return json_error('INVALID_JSON', 'JSON inválido.', status=400)

        client_uuid = (body.get('client_uuid') or '').strip()
        name = (body.get('name') or '').strip()
        if not client_uuid or not name:
            return json_error('MISSING_FIELDS', 'client_uuid y name son obligatorios.', status=400)

        env = request.sos_env
        existing = env['res.partner'].sudo().search([('sos_client_uuid', '=', client_uuid)], limit=1)
        if existing:
            return json_ok({'id': existing.id, 'name': existing.name, 'idempotent_replay': True}, status=200)

        partner = env['res.partner'].create({
            'name': name,
            'vat': (body.get('vat') or '').strip() or False,
            'phone': (body.get('phone') or '').strip() or False,
            'mobile': (body.get('mobile') or '').strip() or False,
            'email': (body.get('email') or '').strip() or False,
            'street': (body.get('street') or '').strip() or False,
            'city': (body.get('city') or '').strip() or False,
            'sos_latitude': float(body.get('latitude') or 0.0),
            'sos_longitude': float(body.get('longitude') or 0.0),
            'user_id': request.sos_user.id,
            'customer_rank': 1,
            'sos_client_uuid': client_uuid,
        })
        return json_ok({'id': partner.id, 'name': partner.name, 'idempotent_replay': False}, status=201)

    @http.route(
        '/api/v2/sos-comercial/orders',
        type='http',
        auth='public',
        methods=['POST'],
        csrf=False,
    )
    @require_api_token
    def create_order(self, **kw):
        body = parse_json_body()
        if body is None:
            return json_error('INVALID_JSON', 'JSON inválido.', status=400)

        client_uuid = (body.get('client_uuid') or '').strip()
        partner_id = body.get('partner_id')
        lines = body.get('lines') or []

        if not client_uuid or not partner_id or not lines:
            return json_error(
                'MISSING_FIELDS',
                'client_uuid, partner_id y al menos una línea de pedido son obligatorios.',
                status=400,
            )

        env = request.sos_env
        existing = env['sale.order'].sudo().search([('sos_client_uuid', '=', client_uuid)], limit=1)
        if existing:
            return json_ok({
                'id': existing.id,
                'name': existing.name,
                'state': existing.state,
                'amount_total': round(float(existing.amount_total), 2),
                'idempotent_replay': True,
            }, status=200)

        order_lines = []
        for line in lines:
            prod_id = line.get('product_id')
            qty = float(line.get('quantity') or 0.0)
            if not prod_id or qty <= 0:
                return json_error('INVALID_LINE', 'Cada línea requiere product_id y quantity > 0.', status=400)
            line_vals = {
                'product_id': int(prod_id),
                'product_uom_qty': qty,
                'discount': float(line.get('discount') or 0.0),
            }
            if line.get('price_unit') is not None:
                line_vals['price_unit'] = float(line['price_unit'])
            order_lines.append(Command.create(line_vals))

        vals = {
            'partner_id': int(partner_id),
            'user_id': request.sos_user.id,
            'order_line': order_lines,
            'sos_client_uuid': client_uuid,
        }
        scope = get_user_warehouse_scope(env, request.sos_user)
        allowed_whs = scope['warehouses']
        if scope['restricted'] and not allowed_whs:
            return json_error(
                'NO_WAREHOUSE_ACCESS',
                'El usuario no tiene permisos sobre ningún almacén de la compañía.',
                status=403,
            )
        if allowed_whs:
            requested_wh = body.get('warehouse_id')
            default_wh = getattr(request.sos_user, 'property_warehouse_id', False)
            if requested_wh and int(requested_wh) in allowed_whs.ids:
                vals['warehouse_id'] = int(requested_wh)
            elif default_wh and default_wh.id in allowed_whs.ids:
                vals['warehouse_id'] = default_wh.id
            else:
                vals['warehouse_id'] = allowed_whs[0].id

        if body.get('pricelist_id'):
            vals['pricelist_id'] = int(body['pricelist_id'])
        if body.get('note'):
            vals['note'] = str(body['note'])
        if body.get('signature_base64'):
            vals['sos_signature_image'] = body['signature_base64']
        if body.get('evidence_base64'):
            vals['sos_evidence_image'] = body['evidence_base64']
        if body.get('latitude') is not None:
            vals['sos_latitude'] = float(body['latitude'])
        if body.get('longitude') is not None:
            vals['sos_longitude'] = float(body['longitude'])

        sale_order = env['sale.order'].create(vals)
        if request.sos_user.company_id.sos_auto_confirm_orders:
            sale_order.action_confirm()

        return json_ok({
            'id': sale_order.id,
            'name': sale_order.name,
            'state': sale_order.state,
            'amount_total': round(float(sale_order.amount_total), 2),
            'idempotent_replay': False,
        }, status=201)

    @http.route(
        '/api/v2/sos-comercial/payments',
        type='http',
        auth='public',
        methods=['POST'],
        csrf=False,
    )
    @require_api_token
    def create_payment(self, **kw):
        body = parse_json_body()
        if body is None:
            return json_error('INVALID_JSON', 'JSON inválido.', status=400)

        client_uuid = (body.get('client_uuid') or '').strip()
        partner_id = body.get('partner_id')
        amount = float(body.get('amount') or 0.0)

        if not client_uuid or not partner_id or amount <= 0:
            return json_error(
                'MISSING_FIELDS',
                'client_uuid, partner_id y amount > 0 son obligatorios.',
                status=400,
            )

        env = request.sos_env
        existing = env['account.payment'].sudo().search([('sos_client_uuid', '=', client_uuid)], limit=1)
        if existing:
            return json_ok({
                'id': existing.id,
                'name': existing.name,
                'state': existing.state,
                'idempotent_replay': True,
            }, status=200)

        ref_text = (body.get('reference') or 'Recaudo SOS Comercial')[:120]
        ref_field = 'memo' if 'memo' in env['account.payment']._fields else 'ref'
        vals = {
            'partner_id': int(partner_id),
            'amount': amount,
            'payment_type': 'inbound',
            'partner_type': 'customer',
            ref_field: ref_text,
            'sos_client_uuid': client_uuid,
        }
        if body.get('journal_id'):
            vals['journal_id'] = int(body['journal_id'])
        if body.get('evidence_base64'):
            vals['sos_evidence_image'] = body['evidence_base64']
        if body.get('signature_base64'):
            vals['sos_signature_image'] = body['signature_base64']

        payment = env['account.payment'].sudo().with_company(request.sos_user.company_id).create(vals)
        return json_ok({
            'id': payment.id,
            'name': payment.name or f'PAY/{payment.id}',
            'state': payment.state,
            'idempotent_replay': False,
        }, status=201)

    @http.route(
        '/api/v2/sos-comercial/visits',
        type='http',
        auth='public',
        methods=['POST'],
        csrf=False,
    )
    @require_api_token
    def create_visit(self, **kw):
        body = parse_json_body()
        if body is None:
            return json_error('INVALID_JSON', 'JSON inválido.', status=400)

        client_uuid = (body.get('client_uuid') or '').strip()
        partner_id = body.get('partner_id')
        concept_id = body.get('concept_id')

        if not client_uuid or not partner_id or not concept_id:
            return json_error(
                'MISSING_FIELDS',
                'client_uuid, partner_id y concept_id son obligatorios.',
                status=400,
            )

        env = request.sos_env
        existing = env['sos.visit.report'].sudo().search([('client_uuid', '=', client_uuid)], limit=1)
        if existing:
            return json_ok({
                'id': existing.id,
                'name': existing.name,
                'idempotent_replay': True,
            }, status=200)

        checkin_dt = parse_iso_utc(body.get('checkin_time')) or fields.Datetime.now()
        checkout_dt = parse_iso_utc(body.get('checkout_time'))

        vals = {
            'client_uuid': client_uuid,
            'user_id': request.sos_user.id,
            'company_id': request.sos_user.company_id.id,
            'partner_id': int(partner_id),
            'concept_id': int(concept_id),
            'checkin_time': fields.Datetime.to_string(checkin_dt),
            'checkout_time': fields.Datetime.to_string(checkout_dt) if checkout_dt else False,
            'latitude': float(body.get('latitude') or 0.0),
            'longitude': float(body.get('longitude') or 0.0),
            'accuracy_meters': float(body.get('accuracy_meters') or 0.0),
            'description': (body.get('description') or '').strip() or False,
            'order_id': int(body['order_id']) if body.get('order_id') else False,
            'payment_id': int(body['payment_id']) if body.get('payment_id') else False,
            'evidence_image': body.get('evidence_base64') or False,
            'signature_image': body.get('signature_base64') or False,
        }

        visit = env['sos.visit.report'].create(vals)
        return json_ok({
            'id': visit.id,
            'name': visit.name,
            'idempotent_replay': False,
        }, status=201)
