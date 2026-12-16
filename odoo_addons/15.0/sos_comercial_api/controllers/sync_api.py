import base64

from odoo import fields, http
from odoo.http import Response, request

from .utils import (
    get_user_warehouse_scope,
    json_error,
    json_ok,
    parse_iso_utc,
    parse_pagination,
    require_api_token,
    to_iso_utc,
)


class SosComercialSyncController(http.Controller):

    @http.route(
        '/api/v2/sos-comercial/catalog',
        type='http',
        auth='public',
        methods=['GET'],
        csrf=False,
    )
    @require_api_token
    def get_catalog(self, **kw):
        env = request.sos_env
        limit, offset = parse_pagination(kw)
        updated_since = parse_iso_utc(kw.get('updated_since'))

        domain = [('sale_ok', '=', True)]
        scope = get_user_warehouse_scope(env, request.sos_user)
        extra_ctx = {}
        if updated_since:
            domain.append(('write_date', '>=', fields.Datetime.to_string(updated_since)))
            extra_ctx['active_test'] = False
        if scope['restricted'] and scope['location_ids']:
            extra_ctx['location'] = scope['location_ids']

        ctx_model = env['product.product'].with_context(**extra_ctx) if extra_ctx else env['product.product']

        total = ctx_model.search_count(domain)
        products = ctx_model.search(domain, limit=limit, offset=offset, order='id asc')

        no_stock_access = scope['restricted'] and not scope['location_ids']
        items = []
        for p in products:
            taxes = [
                {'id': t.id, 'name': t.name, 'amount': t.amount}
                for t in p.taxes_id
                if not t.company_id or t.company_id == request.sos_user.company_id
            ]
            qty_avail = 0.0 if no_stock_access else float(getattr(p, 'qty_available', 0.0) or 0.0)
            items.append({
                'id': p.id,
                'product_tmpl_id': p.product_tmpl_id.id,
                'name': p.display_name or p.name,
                'default_code': p.default_code or '',
                'barcode': p.barcode or '',
                'list_price': float(p.list_price or 0.0),
                'qty_available': qty_avail,
                'uom_name': p.uom_id.name if p.uom_id else 'Und',
                'category_id': p.categ_id.id if p.categ_id else None,
                'category_name': p.categ_id.complete_name if p.categ_id else 'General',
                'taxes': taxes,
                'has_image': bool(p.image_128),
                'image_url': f'/api/v2/sos-comercial/catalog/{p.id}/image' if p.image_128 else None,
                'active': bool(p.active),
                'write_date': to_iso_utc(p.write_date),
            })

        return json_ok(
            data=items,
            meta={
                'total': total,
                'limit': limit,
                'offset': offset,
                'has_more': (offset + len(items)) < total,
                'warehouse_restricted': scope['restricted'],
                'warehouses': [{'id': w.id, 'name': w.name} for w in scope['warehouses']],
                'server_time': to_iso_utc(fields.Datetime.now()),
            },
        )

    @http.route(
        '/api/v2/sos-comercial/catalog/<int:product_id>/image',
        type='http',
        auth='public',
        methods=['GET'],
        csrf=False,
    )
    @require_api_token
    def get_product_image(self, product_id, **kw):
        product = request.sos_env['product.product'].browse(product_id)
        if not product.exists() or not product.image_128:
            return json_error('IMAGE_NOT_FOUND', 'El producto no tiene imagen disponible.', status=404)

        img_bytes = base64.b64decode(product.image_128)
        etag = f'"prod-{product.id}-{int(product.write_date.timestamp()) if product.write_date else 0}"'
        if request.httprequest.headers.get('If-None-Match') == etag:
            return Response(status=304)

        return Response(
            img_bytes,
            status=200,
            headers=[
                ('Content-Type', 'image/png'),
                ('Cache-Control', 'private, max-age=86400'),
                ('ETag', etag),
            ],
        )

    @http.route(
        '/api/v2/sos-comercial/catalog/<int:product_id>/stock-by-warehouse',
        type='http',
        auth='public',
        methods=['GET'],
        csrf=False,
    )
    @require_api_token
    def get_stock_by_warehouse(self, product_id, **kw):
        """Consulta disponibilidad de un producto en todas las sedes/almacenes de la compañía."""
        env = request.sos_env
        company = request.sos_user.company_id
        if not company.sos_store_show_other_warehouses:
            return json_error('FORBIDDEN', 'Consulta de otras sedes deshabilitada.', status=403)

        product = env['product.product'].sudo().browse(product_id)
        if not product.exists():
            return json_error('NOT_FOUND', 'Producto no encontrado.', status=404)

        warehouses = env['stock.warehouse'].sudo().search([('company_id', '=', company.id)], order='id asc')
        result = []
        for wh in warehouses:
            loc_id = wh.lot_stock_id.id if wh.lot_stock_id else False
            qty = float(product.with_context(location=loc_id).qty_available or 0.0) if loc_id else 0.0
            result.append({
                'warehouse_id': wh.id,
                'warehouse_name': wh.name,
                'warehouse_code': wh.code or '',
                'qty_available': qty,
            })

        return json_ok(
            data={
                'product_id': product.id,
                'product_name': product.display_name or product.name,
                'warehouses': result,
            },
            meta={'server_time': to_iso_utc(fields.Datetime.now())},
        )

    @http.route(
        '/api/v2/sos-comercial/pricelists',
        type='http',
        auth='public',
        methods=['GET'],
        csrf=False,
    )
    @require_api_token
    def get_pricelists(self, **kw):
        env = request.sos_env
        company = request.sos_user.company_id
        pricelists = env['product.pricelist'].search([
            ('active', '=', True),
            '|', ('company_id', '=', False), ('company_id', '=', company.id),
        ])

        result = []
        for pl in pricelists:
            rules = []
            for item in pl.item_ids:
                rules.append({
                    'id': item.id,
                    'applied_on': item.applied_on,
                    'product_id': item.product_id.id if item.product_id else None,
                    'product_tmpl_id': item.product_tmpl_id.id if item.product_tmpl_id else None,
                    'categ_id': item.categ_id.id if item.categ_id else None,
                    'min_quantity': float(item.min_quantity or 0.0),
                    'compute_price': item.compute_price,
                    'fixed_price': float(item.fixed_price or 0.0),
                    'percent_price': float(item.percent_price or 0.0),
                    'date_start': to_iso_utc(item.date_start),
                    'date_end': to_iso_utc(item.date_end),
                })
            result.append({
                'id': pl.id,
                'name': pl.name,
                'currency_name': pl.currency_id.name if pl.currency_id else 'COP',
                'items': rules,
            })

        return json_ok(
            data=result,
            meta={'total': len(result), 'server_time': to_iso_utc(fields.Datetime.now())},
        )

    @http.route(
        '/api/v2/sos-comercial/customers',
        type='http',
        auth='public',
        methods=['GET'],
        csrf=False,
    )
    @require_api_token
    def get_customers(self, **kw):
        env = request.sos_env
        user = request.sos_user
        limit, offset = parse_pagination(kw)
        updated_since = parse_iso_utc(kw.get('updated_since'))

        domain = ['|', ('customer_rank', '>', 0), ('is_company', '=', True)]
        if user.company_id.sos_filter_customers_by_user and not user.has_group('sales_team.group_sale_manager'):
            domain.append(('user_id', '=', user.id))

        if updated_since:
            since_str = fields.Datetime.to_string(updated_since)
            # res.partner.credit es computado y no actualiza partner.write_date al pagar/conciliar:
            # incluimos clientes con facturas o pagos modificados desde updated_since.
            changed_move_partners = env['account.move'].sudo().search([
                ('write_date', '>=', since_str),
                ('partner_id', '!=', False),
            ]).mapped('partner_id').ids
            changed_pay_partners = env['account.payment'].sudo().search([
                ('write_date', '>=', since_str),
                ('partner_id', '!=', False),
            ]).mapped('partner_id').ids
            dirty_partner_ids = list(set(changed_move_partners + changed_pay_partners))
            if dirty_partner_ids:
                domain += ['|', ('write_date', '>=', since_str), ('id', 'in', dirty_partner_ids)]
            else:
                domain.append(('write_date', '>=', since_str))
            ctx_model = env['res.partner'].with_context(active_test=False)
        else:
            ctx_model = env['res.partner']

        total = ctx_model.search_count(domain)
        partners = ctx_model.search(domain, limit=limit, offset=offset, order='id asc')

        today = fields.Date.context_today(user)
        # Calcular cartera total y saldo vencido directamente desde facturas abiertas
        # (evita conflictos con módulos de terceros que sobreescriben res.partner.credit)
        partner_ids = partners.ids
        total_due_map = {}
        overdue_map = {}
        if partner_ids:
            open_invs = env['account.move'].sudo().search([
                ('partner_id', 'in', partner_ids),
                ('move_type', '=', 'out_invoice'),
                ('state', '=', 'posted'),
                ('amount_residual', '>', 0),
            ])
            for inv in open_invs:
                pid = inv.partner_id.id
                residual = float(inv.amount_residual or 0.0)
                total_due_map[pid] = total_due_map.get(pid, 0.0) + residual
                if inv.invoice_date_due and inv.invoice_date_due < today:
                    overdue_map[pid] = overdue_map.get(pid, 0.0) + residual

        items = []
        for c in partners:
            total_due = round(total_due_map.get(c.id, 0.0), 2)
            overdue_amt = round(overdue_map.get(c.id, 0.0), 2)
            items.append({
                'id': c.id,
                'name': c.name,
                'vat': c.vat or '',
                'phone': c.phone or '',
                'mobile': c.mobile or '',
                'email': c.email or '',
                'street': c.street or '',
                'city': c.city or '',
                'pricelist_id': c.property_product_pricelist.id if c.property_product_pricelist else None,
                'payment_term_name': c.property_payment_term_id.name if c.property_payment_term_id else '',
                'credit_limit': round(float(getattr(c, 'credit_limit', 0.0) or 0.0), 2),
                'total_due': total_due,
                'overdue_amount': overdue_amt,
                'latitude': float(c.sos_latitude or 0.0),
                'longitude': float(c.sos_longitude or 0.0),
                'active': bool(c.active),
                'write_date': to_iso_utc(c.write_date),
            })

        return json_ok(
            data=items,
            meta={
                'total': total,
                'limit': limit,
                'offset': offset,
                'has_more': (offset + len(items)) < total,
                'server_time': to_iso_utc(fields.Datetime.now()),
            },
        )

    @http.route(
        '/api/v2/sos-comercial/invoices',
        type='http',
        auth='public',
        methods=['GET'],
        csrf=False,
    )
    @require_api_token
    def get_invoices(self, **kw):
        env = request.sos_env
        user = request.sos_user
        limit, offset = parse_pagination(kw)
        updated_since = parse_iso_utc(kw.get('updated_since'))

        domain = [
            ('move_type', '=', 'out_invoice'),
            ('state', '=', 'posted'),
            ('amount_residual', '>', 0),
        ]
        if kw.get('partner_id'):
            try:
                domain.append(('partner_id', '=', int(kw['partner_id'])))
            except ValueError:
                return json_error('INVALID_PARAM', 'partner_id debe ser entero.', status=400)
        elif user.company_id.sos_filter_customers_by_user and not user.has_group('sales_team.group_sale_manager'):
            domain.append(('partner_id.user_id', '=', user.id))

        if updated_since:
            domain.append(('write_date', '>=', fields.Datetime.to_string(updated_since)))

        model = env['account.move'].sudo()
        total = model.search_count(domain)
        invoices = model.search(domain, limit=limit, offset=offset, order='invoice_date_due asc, id asc')

        today = fields.Date.context_today(user)
        items = []
        for inv in invoices:
            due_date = inv.invoice_date_due or inv.invoice_date
            days_overdue = (today - due_date).days if (due_date and today > due_date) else 0
            items.append({
                'id': inv.id,
                'name': inv.name,
                'partner_id': inv.partner_id.id,
                'invoice_date': inv.invoice_date.isoformat() if inv.invoice_date else None,
                'invoice_date_due': due_date.isoformat() if due_date else None,
                'amount_total': round(float(inv.amount_total), 2),
                'amount_residual': round(float(inv.amount_residual), 2),
                'days_overdue': days_overdue,
                'state': inv.payment_state,
                'write_date': to_iso_utc(inv.write_date),
            })

        return json_ok(
            data=items,
            meta={
                'total': total,
                'limit': limit,
                'offset': offset,
                'has_more': (offset + len(items)) < total,
                'server_time': to_iso_utc(fields.Datetime.now()),
            },
        )

    @http.route(
        '/api/v2/sos-comercial/concepts',
        type='http',
        auth='public',
        methods=['GET'],
        csrf=False,
    )
    @require_api_token
    def get_concepts(self, **kw):
        concepts = request.sos_env['sos.visit.concept'].search([('active', '=', True)], order='sequence asc, id asc')
        items = [{
            'id': c.id,
            'name': c.name,
            'action_type': c.action_type,
            'requires_photo': bool(c.requires_photo),
            'requires_notes': bool(c.requires_notes),
            'sequence': c.sequence,
            'active': bool(c.active),
        } for c in concepts]
        return json_ok(
            data=items,
            meta={'total': len(items), 'server_time': to_iso_utc(fields.Datetime.now())},
        )

    @http.route(
        '/api/v2/sos-comercial/payment-methods',
        type='http',
        auth='public',
        methods=['GET'],
        csrf=False,
    )
    @require_api_token
    def get_payment_methods(self, **kw):
        company = request.sos_user.company_id
        journals = request.sos_env['account.journal'].sudo().search([
            ('type', 'in', ('cash', 'bank')),
            ('company_id', '=', company.id),
        ], order='type desc, name asc')
        items = [{
            'id': j.id,
            'name': j.name,
            'type': j.type,
        } for j in journals]
        return json_ok(
            data=items,
            meta={'total': len(items), 'server_time': to_iso_utc(fields.Datetime.now())},
        )

    @http.route(
        '/api/v2/sos-comercial/routes',
        type='http',
        auth='public',
        methods=['GET'],
        csrf=False,
    )
    @require_api_token
    def get_routes(self, **kw):
        user = request.sos_user
        routes = request.sos_env['sos.visit.route'].sudo().search([
            ('active', '=', True),
            ('user_id', '=', user.id),
            ('company_id', '=', user.company_id.id),
        ], order='day_of_week asc, id asc')

        items = []
        for route in routes:
            for idx, line in enumerate(route.line_ids.sorted(key=lambda l: (l.sequence, l.id)), start=1):
                items.append({
                    'id': line.id,
                    'route_id': route.id,
                    'route_name': route.name,
                    'day_of_week': int(route.day_of_week),
                    'sequence': idx,
                    'partner_id': line.partner_id.id,
                    'notes': line.notes or '',
                })

        return json_ok(
            data=items,
            meta={'total': len(items), 'server_time': to_iso_utc(fields.Datetime.now())},
        )

    @http.route(
        '/api/v2/sos-comercial/customers/<int:partner_id>/orders',
        type='http',
        auth='public',
        methods=['GET'],
        csrf=False,
    )
    @require_api_token
    def get_customer_orders(self, partner_id, **kw):
        try:
            limit = max(1, min(30, int(kw.get('limit', 15))))
        except (TypeError, ValueError):
            limit = 15

        state_labels = {
            'draft': 'Cotización',
            'sent': 'Enviado',
            'sale': 'Confirmado',
            'done': 'Entregado',
            'cancel': 'Cancelado',
        }
        orders = request.sos_env['sale.order'].sudo().search(
            [('partner_id', '=', partner_id)],
            order='date_order desc, id desc',
            limit=limit,
        )

        items = []
        for o in orders:
            lines = []
            for line in o.order_line:
                if line.display_type or not line.product_id:
                    continue
                lines.append({
                    'product_id': line.product_id.id,
                    'product_name': line.product_id.display_name or line.name,
                    'quantity': float(line.product_uom_qty or 0.0),
                    'price_unit': float(line.price_unit or 0.0),
                    'discount': float(line.discount or 0.0),
                    'subtotal': round(float(line.price_subtotal or 0.0), 2),
                })
            items.append({
                'id': o.id,
                'name': o.name,
                'partner_id': partner_id,
                'date_order': to_iso_utc(o.date_order),
                'state': o.state,
                'state_label': state_labels.get(o.state, o.state),
                'amount_total': round(float(o.amount_total or 0.0), 2),
                'lines': lines,
            })

        return json_ok(
            data=items,
            meta={'total': len(items), 'server_time': to_iso_utc(fields.Datetime.now())},
        )

    @http.route(
        '/api/v2/sos-comercial/dashboard/kpis',
        type='http',
        auth='public',
        methods=['GET'],
        csrf=False,
    )
    @require_api_token
    def get_dashboard_kpis(self, **kw):
        from datetime import datetime
        import pytz

        user = request.sos_user
        env = request.sos_env
        tz_name = user.tz or 'America/Bogota'
        try:
            local_tz = pytz.timezone(tz_name)
        except Exception:
            local_tz = pytz.timezone('America/Bogota')

        now_local = datetime.now(local_tz)
        month_start_utc = now_local.replace(day=1, hour=0, minute=0, second=0, microsecond=0).astimezone(pytz.UTC).replace(tzinfo=None)
        today_start_utc = now_local.replace(hour=0, minute=0, second=0, microsecond=0).astimezone(pytz.UTC).replace(tzinfo=None)

        month_start_str = fields.Datetime.to_string(month_start_utc)
        today_start_str = fields.Datetime.to_string(today_start_utc)

        # Pedidos del asesor en el mes (excluye cancelados)
        orders = env['sale.order'].sudo().search([
            ('user_id', '=', user.id),
            ('state', '!=', 'cancel'),
            ('date_order', '>=', month_start_str),
        ])
        sales_month = round(sum(float(o.amount_total or 0.0) for o in orders), 2)

        # Recaudos registrados por el asesor en el mes (excluye cancelados)
        payments = env['account.payment'].sudo().search([
            ('payment_type', '=', 'inbound'),
            ('state', '!=', 'cancel'),
            ('create_uid', '=', user.id),
            ('create_date', '>=', month_start_str),
        ])
        collections_month = round(sum(float(p.amount or 0.0) for p in payments), 2)

        # Visitas del asesor en el mes y hoy
        visits_month = env['sos.visit.report'].sudo().search([
            ('user_id', '=', user.id),
            ('checkin_time', '>=', month_start_str),
        ])
        visits_today_count = env['sos.visit.report'].sudo().search_count([
            ('user_id', '=', user.id),
            ('checkin_time', '>=', today_start_str),
        ])
        effective_visits = sum(1 for v in visits_month if v.action_type in ('order', 'payment'))
        visits_month_count = len(visits_month)
        effectiveness_pct = round((effective_visits / visits_month_count) * 100.0, 1) if visits_month_count else 0.0

        return json_ok(
            data={
                'sales_month': sales_month,
                'sales_target': round(float(user.sos_monthly_sales_target or 0.0), 2),
                'orders_month_count': len(orders),
                'collections_month': collections_month,
                'collections_target': round(float(user.sos_monthly_collection_target or 0.0), 2),
                'payments_month_count': len(payments),
                'visits_today': visits_today_count,
                'visits_month': visits_month_count,
                'effectiveness_pct': effectiveness_pct,
            },
            meta={'server_time': to_iso_utc(fields.Datetime.now()), 'tz': tz_name},
        )

    @http.route(
        '/api/v2/sos-comercial/customers/<int:partner_id>/insights',
        type='http',
        auth='public',
        methods=['GET'],
        csrf=False,
    )
    @require_api_token
    def get_customer_insights(self, partner_id, **kw):
        """Calcula alertas comerciales inteligentes y productos sugeridos desde Odoo (costo $0)."""
        from datetime import datetime

        env = request.sos_env
        user = request.sos_user
        partner = env['res.partner'].sudo().browse(partner_id)
        if not partner.exists():
            return json_error('NOT_FOUND', 'Cliente no encontrado.', status=404)

        now_utc = datetime.utcnow()
        today = fields.Date.context_today(user)
        alerts = []

        # 1. Análisis de cartera vencida
        open_invs = env['account.move'].sudo().search([
            ('partner_id', '=', partner_id),
            ('move_type', '=', 'out_invoice'),
            ('state', '=', 'posted'),
            ('amount_residual', '>', 0),
        ])
        overdue_total = 0.0
        max_overdue_days = 0
        for inv in open_invs:
            if inv.invoice_date_due and inv.invoice_date_due < today:
                overdue_total += float(inv.amount_residual or 0.0)
                d = (today - inv.invoice_date_due).days
                if d > max_overdue_days:
                    max_overdue_days = d

        if overdue_total > 0:
            alerts.append({
                'type': 'warning',
                'title': 'Cartera vencida',
                'detail': f'Tiene saldo en mora (${overdue_total:,.0f}) con hasta {max_overdue_days} días de atraso.',
            })

        # 2. Análisis de frecuencia de pedidos y productos estrella
        orders = env['sale.order'].sudo().search([
            ('partner_id', '=', partner_id),
            ('state', '!=', 'cancel'),
        ], order='date_order desc, id desc', limit=20)

        days_since_last_order = None
        avg_order_value = 0.0
        suggested_products = []

        if orders:
            last_order = orders[0]
            if last_order.date_order:
                days_since_last_order = max(0, (now_utc - last_order.date_order).days)
            avg_order_value = round(sum(float(o.amount_total or 0.0) for o in orders) / len(orders), 2)

            if days_since_last_order is not None and days_since_last_order >= 30:
                alerts.append({
                    'type': 'warning',
                    'title': 'Cliente sin pedidos recientes',
                    'detail': f'Lleva {days_since_last_order} días sin pedir (ticket promedio: ${avg_order_value:,.0f}).',
                })

            # Productos más comprados históricamente por este cliente
            prod_stats = {}
            last_order_prod_ids = set(last_order.order_line.mapped('product_id').ids)
            for o in orders:
                o_days = max(0, (now_utc - o.date_order).days) if o.date_order else 0
                for line in o.order_line:
                    if line.display_type or not line.product_id or not line.product_id.active:
                        continue
                    pid = line.product_id.id
                    st = prod_stats.setdefault(pid, {
                        'product_id': pid,
                        'product_name': line.product_id.display_name or line.product_id.name,
                        'times': 0,
                        'total_qty': 0.0,
                        'last_days_ago': o_days,
                    })
                    st['times'] += 1
                    st['total_qty'] += float(line.product_uom_qty or 0.0)
                    if o_days < st['last_days_ago']:
                        st['last_days_ago'] = o_days

            ranked = sorted(prod_stats.values(), key=lambda x: (-x['times'], -x['total_qty']))
            for st in ranked[:5]:
                avg_qty = max(1.0, round(st['total_qty'] / st['times'], 1))
                suggested_products.append({
                    'product_id': st['product_id'],
                    'product_name': st['product_name'],
                    'quantity': avg_qty,
                    'times_ordered': st['times'],
                    'last_days_ago': st['last_days_ago'],
                    'missing_in_last': st['product_id'] not in last_order_prod_ids,
                })

            # Generar alerta de oportunidad con el producto frecuente que no pidió recientemente
            missed = [p for p in suggested_products if p['missing_in_last'] or p['last_days_ago'] >= 30]
            if missed:
                top_m = missed[0]
                alerts.append({
                    'type': 'opportunity',
                    'title': 'Oportunidad de recompra',
                    'detail': f'Suele comprar "{top_m["product_name"]}" ({top_m["times_ordered"]} veces) y hace {top_m["last_days_ago"]} días no lo pide.',
                })
        else:
            alerts.append({
                'type': 'info',
                'title': 'Cliente sin historial de pedidos',
                'detail': 'Buena oportunidad para presentar el catálogo y concretar primera compra.',
            })

        return json_ok(
            data={
                'partner_id': partner_id,
                'days_since_last_order': days_since_last_order,
                'avg_order_value': avg_order_value,
                'alerts': alerts,
                'suggested_products': suggested_products,
            },
            meta={'server_time': to_iso_utc(fields.Datetime.now())},
        )
