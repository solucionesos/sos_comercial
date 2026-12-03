from odoo import fields, models


class ResCompany(models.Model):
    _inherit = 'res.company'

    sos_auto_confirm_orders = fields.Boolean(
        string='Confirmar Pedidos Móviles Automáticamente',
        default=False,
        help='Si está activo, los pedidos creados desde SOS Comercial pasan de borrador a confirmado.',
    )
    sos_filter_customers_by_user = fields.Boolean(
        string='Filtrar Clientes por Asesor Asignado',
        default=False,
        help='Si está activo, cada asesor solo sincroniza los clientes donde él es el vendedor asignado (user_id).',
    )
    sos_token_ttl_days = fields.Integer(
        string='Vigencia de Token Móvil (días)',
        default=30,
        help='Cantidad de días que un token de sesión móvil permanece válido antes de pedir login nuevamente.',
    )
