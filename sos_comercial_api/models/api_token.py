import hashlib
import secrets
from datetime import datetime, timedelta

from odoo import api, fields, models


class SosComercialToken(models.Model):
    _name = 'sos.comercial.token'
    _description = 'Tokens Bearer de Acceso Móvil SOS Comercial'
    _order = 'create_date desc'

    name = fields.Char(string='Dispositivo', required=True, default='Android')
    user_id = fields.Many2one('res.users', string='Usuario', required=True, ondelete='cascade', index=True)
    device_id = fields.Char(string='ID Dispositivo', index=True)
    token_prefix = fields.Char(string='Prefijo', readonly=True)
    token_hash = fields.Char(string='Hash SHA-256', required=True, readonly=True, index=True)
    active = fields.Boolean(string='Activo', default=True)
    expires_at = fields.Datetime(string='Expira el', required=True)
    last_used_at = fields.Datetime(string='Último Uso')

    _sql_constraints = [
        ('token_hash_unique', 'UNIQUE(token_hash)', 'El hash del token debe ser único.'),
    ]

    @api.model
    def hash_token(self, raw_token):
        return hashlib.sha256(raw_token.encode('utf-8')).hexdigest()

    @api.model
    def issue_token(self, user, device_id='', device_name='Android'):
        """Genera un token Bearer aleatorio y almacena únicamente su hash SHA-256."""
        ttl_days = user.company_id.sos_token_ttl_days or 30
        expires_at = fields.Datetime.now() + timedelta(days=ttl_days)

        # Revocar tokens anteriores del mismo usuario + mismo dispositivo para evitar acumulación
        if device_id:
            old_tokens = self.sudo().search([
                ('user_id', '=', user.id),
                ('device_id', '=', device_id),
                ('active', '=', True),
            ])
            if old_tokens:
                old_tokens.write({'active': False})

        raw_token = 'sosc_live_' + secrets.token_urlsafe(32)
        token_rec = self.sudo().create({
            'name': (device_name or 'Android')[:80],
            'user_id': user.id,
            'device_id': (device_id or '')[:120],
            'token_prefix': raw_token[:16],
            'token_hash': self.hash_token(raw_token),
            'expires_at': expires_at,
            'last_used_at': fields.Datetime.now(),
        })
        return raw_token, token_rec

    @api.model
    def authenticate_raw_token(self, raw_token):
        if not raw_token:
            return False
        token_hash = self.hash_token(raw_token.strip())
        rec = self.sudo().search([
            ('token_hash', '=', token_hash),
            ('active', '=', True),
        ], limit=1)
        if not rec:
            return False
        now = fields.Datetime.now()
        if rec.expires_at and rec.expires_at < now:
            rec.write({'active': False})
            return False
        if not rec.user_id.active:
            return False
        rec.sudo().write({'last_used_at': now})
        return rec

    def action_revoke(self):
        self.write({'active': False})
