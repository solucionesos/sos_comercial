import functools
import json
import logging
from datetime import datetime, timezone

from odoo.exceptions import AccessError
from odoo.http import Response, request

_logger = logging.getLogger(__name__)

API_VERSION = '2.0.0'
ODOO_VERSION = '18.0'


def json_ok(data=None, meta=None, status=200):
    payload = {
        'ok': True,
        'data': data,
        'meta': meta or {},
        'error': None,
    }
    return Response(
        json.dumps(payload, default=str),
        status=status,
        content_type='application/json; charset=utf-8',
    )


def json_error(code, message, status=400, meta=None):
    payload = {
        'ok': False,
        'data': None,
        'meta': meta or {},
        'error': {
            'code': code,
            'message': message,
        },
    }
    return Response(
        json.dumps(payload, default=str),
        status=status,
        content_type='application/json; charset=utf-8',
    )


def parse_json_body():
    raw = request.httprequest.get_data(as_text=True) or ''
    if not raw.strip():
        return {}
    try:
        parsed = json.loads(raw)
        if not isinstance(parsed, dict):
            return None
        return parsed
    except (ValueError, TypeError):
        return None


def to_iso_utc(dt):
    if not dt:
        return None
    if isinstance(dt, str):
        return dt
    if dt.tzinfo is None:
        return dt.strftime('%Y-%m-%dT%H:%M:%SZ')
    return dt.astimezone(timezone.utc).strftime('%Y-%m-%dT%H:%M:%SZ')


def parse_iso_utc(value):
    if not value:
        return None
    text = str(value).strip()
    if not text:
        return None
    try:
        if text.endswith('Z'):
            text = text[:-1] + '+00:00'
        dt = datetime.fromisoformat(text)
        if dt.tzinfo is not None:
            dt = dt.astimezone(timezone.utc).replace(tzinfo=None)
        return dt
    except ValueError:
        return None


def parse_pagination(params, default_limit=200, max_limit=500):
    try:
        limit = int(params.get('limit', default_limit))
    except (TypeError, ValueError):
        limit = default_limit
    try:
        offset = int(params.get('offset', 0))
    except (TypeError, ValueError):
        offset = 0
    limit = max(1, min(max_limit, limit))
    offset = max(0, offset)
    return limit, offset


def extract_bearer_token():
    auth_header = request.httprequest.headers.get('Authorization', '')
    if auth_header.startswith('Bearer '):
        return auth_header[7:].strip()
    return None


def require_api_token(func):
    """Decorador para autenticar endpoints /api/v2/sos-comercial/* vía Bearer Token."""
    @functools.wraps(func)
    def wrapper(self, *args, **kwargs):
        raw_token = extract_bearer_token()
        if not raw_token:
            return json_error(
                'MISSING_TOKEN',
                'Se requiere encabezado Authorization: Bearer <token>.',
                status=401,
            )

        token_rec = request.env['sos.comercial.token'].sudo().authenticate_raw_token(raw_token)
        if not token_rec:
            return json_error(
                'INVALID_TOKEN',
                'El token es inválido o ha expirado. Inicie sesión nuevamente.',
                status=401,
            )

        request.sos_token = token_rec
        request.sos_user = token_rec.user_id
        request.sos_env = request.env(user=token_rec.user_id.id)

        try:
            return func(self, *args, **kwargs)
        except Exception:
            _logger.exception('SOS Comercial API error in %s', func.__name__)
            return json_error(
                'INTERNAL_ERROR',
                'Ocurrió un error interno procesando la solicitud.',
                status=500,
            )

    return wrapper


def get_user_warehouse_scope(env, user):
    """Determina almacenes y ubicaciones internas permitidos según ir.rule del usuario.

    Respeta reglas de registro en `stock.warehouse` (ej. [('id', 'in', [5])])
    y/o en `stock.location` ejecutando búsquedas sin sudo() en el entorno del usuario.
    """
    company_id = user.company_id.id
    all_company_warehouses = env['stock.warehouse'].sudo().search([('company_id', '=', company_id)])
    try:
        allowed_warehouses = env['stock.warehouse'].search([('company_id', '=', company_id)])
    except AccessError:
        allowed_warehouses = env['stock.warehouse'].browse()

    warehouse_restricted = bool(all_company_warehouses) and (
        len(allowed_warehouses) < len(all_company_warehouses)
    )

    loc_domain = [
        ('usage', '=', 'internal'),
        '|', ('company_id', '=', False), ('company_id', '=', company_id),
    ]
    if allowed_warehouses:
        wh_root_loc_ids = allowed_warehouses.sudo().mapped('lot_stock_id').ids
        if wh_root_loc_ids:
            loc_domain.append(('id', 'child_of', wh_root_loc_ids))

    all_internal_locs = env['stock.location'].sudo().search([
        ('usage', '=', 'internal'),
        '|', ('company_id', '=', False), ('company_id', '=', company_id),
    ])
    try:
        allowed_locations = env['stock.location'].search(loc_domain)
    except AccessError:
        allowed_locations = env['stock.location'].browse()

    location_restricted = bool(all_internal_locs) and (
        len(allowed_locations) < len(all_internal_locs)
    )

    allowed_location_ids = allowed_locations.ids
    if not allowed_location_ids and allowed_warehouses:
        allowed_location_ids = allowed_warehouses.sudo().mapped('lot_stock_id').ids

    return {
        'warehouses': allowed_warehouses,
        'location_ids': allowed_location_ids,
        'restricted': warehouse_restricted or location_restricted,
    }
