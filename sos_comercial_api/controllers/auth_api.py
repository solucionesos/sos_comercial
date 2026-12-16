import logging

from odoo import http
from odoo.exceptions import AccessDenied
from odoo.http import request

from .utils import (
    API_VERSION,
    ODOO_VERSION,
    json_error,
    json_ok,
    parse_json_body,
    require_api_token,
    to_iso_utc,
)

_logger = logging.getLogger(__name__)


class SosComercialAuthController(http.Controller):

    @http.route(
        '/api/v2/sos-comercial/auth/login',
        type='http',
        auth='none',
        methods=['POST'],
        csrf=False,
    )
    def login(self, **kw):
        body = parse_json_body()
        if body is None:
            return json_error('INVALID_JSON', 'El cuerpo de la petición debe ser JSON válido.', status=400)

        db = (body.get('database') or request.session.db or '').strip()
        login_name = (body.get('login') or '').strip()
        password = body.get('password') or ''
        device_id = (body.get('device_id') or '').strip()
        device_name = (body.get('device_name') or 'Android').strip()

        if not db or not login_name or not password:
            return json_error(
                'MISSING_CREDENTIALS',
                'Debe proporcionar database, login y password.',
                status=400,
            )

        try:
            credential = {
                'type': 'password',
                'login': login_name,
                'password': password,
            }
            auth_info = request.session.authenticate(db, credential)
            uid = auth_info.get('uid') if isinstance(auth_info, dict) else auth_info
        except AccessDenied:
            return json_error(
                'INVALID_CREDENTIALS',
                'Usuario o contraseña incorrectos.',
                status=401,
            )
        except Exception:
            _logger.exception('Error autenticando en SOS Comercial login (db=%s)', db)
            return json_error(
                'AUTH_FAILED',
                'No fue posible autenticar contra la base de datos indicada.',
                status=401,
            )

        if not uid:
            return json_error(
                'INVALID_CREDENTIALS',
                'Usuario o contraseña incorrectos.',
                status=401,
            )

        user = request.env['res.users'].sudo().browse(uid)
        raw_token, token_rec = request.env['sos.comercial.token'].sudo().issue_token(
            user=user,
            device_id=device_id,
            device_name=device_name,
        )

        company = user.company_id
        currency = company.currency_id
        return json_ok({
            'access_token': raw_token,
            'expires_at': to_iso_utc(token_rec.expires_at),
            'user': {
                'id': user.id,
                'name': user.name,
                'login': user.login,
                'company_id': company.id,
                'company_name': company.name,
                'currency_symbol': currency.symbol or '$',
                'currency_name': currency.name or 'COP',
                'advisor_mode': user.sos_advisor_mode or 'field',
            },
            'app_config': company.get_sos_app_config(),
            'server_info': {
                'odoo_version': ODOO_VERSION,
                'api_version': API_VERSION,
            },
        })

    @http.route(
        '/api/v2/sos-comercial/auth/me',
        type='http',
        auth='public',
        methods=['GET'],
        csrf=False,
    )
    @require_api_token
    def me(self, **kw):
        user = request.sos_user
        company = user.company_id
        currency = company.currency_id
        return json_ok({
            'user': {
                'id': user.id,
                'name': user.name,
                'login': user.login,
                'company_id': company.id,
                'company_name': company.name,
                'currency_symbol': currency.symbol or '$',
                'currency_name': currency.name or 'COP',
                'advisor_mode': user.sos_advisor_mode or 'field',
            },
            'app_config': company.get_sos_app_config(),
            'token_expires_at': to_iso_utc(request.sos_token.expires_at),
            'server_info': {
                'odoo_version': ODOO_VERSION,
                'api_version': API_VERSION,
            },
        })

    @http.route(
        '/api/v2/sos-comercial/auth/logout',
        type='http',
        auth='public',
        methods=['POST'],
        csrf=False,
    )
    @require_api_token
    def logout(self, **kw):
        request.sos_token.sudo().action_revoke()
        return json_ok({'revoked': True})
