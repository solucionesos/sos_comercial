from odoo import api, fields, models


class SosStoreSession(models.Model):
    _name = 'sos.store.session'
    _description = 'Atención de Asesor en Tienda (SOS Comercial)'
    _order = 'started_at desc, id desc'

    name = fields.Char(string='Referencia', required=True, copy=False, readonly=True, default='Nuevo')
    client_uuid = fields.Char(string='UUID Móvil', copy=False, index=True)
    user_id = fields.Many2one('res.users', string='Asesor', required=True, index=True, default=lambda self: self.env.user)
    company_id = fields.Many2one('res.company', string='Compañía', required=True, default=lambda self: self.env.company)
    warehouse_id = fields.Many2one('stock.warehouse', string='Almacén / Tienda')
    partner_id = fields.Many2one('res.partner', string='Cliente')
    customer_label = fields.Char(string='Etiqueta de Atención')
    started_at = fields.Datetime(string='Inicio Atención', required=True, default=fields.Datetime.now)
    ended_at = fields.Datetime(string='Fin Atención')
    duration_minutes = fields.Float(
        string='Duración (min)',
        compute='_compute_duration_minutes',
        store=True,
    )
    state = fields.Selection([
        ('sent_to_cashier', 'Enviado a Facturación'),
        ('abandoned', 'Sin Compra / Abandonado'),
    ], string='Resultado', required=True, default='sent_to_cashier', index=True)
    abandon_reason = fields.Selection([
        ('price', 'Precio'),
        ('no_stock', 'Sin stock / talla'),
        ('just_looking', 'Solo mirando'),
        ('other', 'Otro motivo'),
    ], string='Motivo Sin Compra')
    notes = fields.Text(string='Observaciones')
    sale_order_id = fields.Many2one('sale.order', string='Pedido Generado', readonly=True)
    amount_total = fields.Float(string='Valor del Pedido', default=0.0)

    _sql_constraints = [
        ('sos_store_session_uuid_unique', 'UNIQUE(client_uuid)', 'Ya existe una atención registrada con este UUID.'),
    ]

    @api.depends('started_at', 'ended_at')
    def _compute_duration_minutes(self):
        for rec in self:
            if rec.started_at and rec.ended_at and rec.ended_at >= rec.started_at:
                rec.duration_minutes = round((rec.ended_at - rec.started_at).total_seconds() / 60.0, 1)
            else:
                rec.duration_minutes = 0.0

    @api.model_create_multi
    def create(self, vals_list):
        for vals in vals_list:
            if vals.get('name', 'Nuevo') == 'Nuevo':
                vals['name'] = self.env['ir.sequence'].next_by_code('sos.store.session') or 'ATN/NEW'
        return super().create(vals_list)
