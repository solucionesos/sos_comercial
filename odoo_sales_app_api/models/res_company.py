from odoo import models, fields

class ResCompany(models.Model):
    _inherit = 'res.company'

    mobile_auto_confirm_orders = fields.Boolean(
        string='Auto-Confirmar Pedidos Móviles',
        help='Si está marcado, los pedidos enviados desde la app móvil nacerán como Pedidos de Venta Confirmados. Si está desmarcado, nacerán como Presupuestos (Borradores).',
        default=False
    )
