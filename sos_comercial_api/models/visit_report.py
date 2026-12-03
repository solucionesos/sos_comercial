from odoo import api, fields, models


class SosVisitReport(models.Model):
    _name = 'sos.visit.report'
    _description = 'Reporte de Visitas GPS SOS Comercial'
    _order = 'checkin_time desc, id desc'

    name = fields.Char(string='Referencia', required=True, copy=False, readonly=True, default='Nuevo')
    client_uuid = fields.Char(string='UUID Móvil', copy=False, index=True)
    company_id = fields.Many2one(
        'res.company', string='Compañía', required=True, default=lambda self: self.env.company
    )
    user_id = fields.Many2one(
        'res.users', string='Asesor', required=True, default=lambda self: self.env.user, index=True
    )
    partner_id = fields.Many2one('res.partner', string='Cliente', required=True, index=True)
    concept_id = fields.Many2one('sos.visit.concept', string='Concepto', required=True, index=True)
    action_type = fields.Selection(related='concept_id.action_type', string='Tipo de Acción', store=True)

    checkin_time = fields.Datetime(string='Check-In', required=True, default=fields.Datetime.now, index=True)
    checkout_time = fields.Datetime(string='Check-Out')
    latitude = fields.Float(string='Latitud', digits=(10, 7), required=True)
    longitude = fields.Float(string='Longitud', digits=(10, 7), required=True)
    accuracy_meters = fields.Float(string='Precisión GPS (m)', digits=(8, 2))

    order_id = fields.Many2one('sale.order', string='Pedido Relacionado', ondelete='set null')
    payment_id = fields.Many2one('account.payment', string='Recaudo Relacionado', ondelete='set null')
    description = fields.Text(string='Notas / Descripción')
    evidence_image = fields.Binary(string='Evidencia Fotográfica', attachment=True)

    _sql_constraints = [
        ('client_uuid_unique', 'UNIQUE(client_uuid)', 'Ya existe una visita registrada con este UUID móvil.'),
    ]

    @api.model
    def create(self, vals):
        if vals.get('name', 'Nuevo') == 'Nuevo':
            vals['name'] = self.env['ir.sequence'].next_by_code('sos.visit.report') or 'VIS/NUEVA'
        return super().create(vals)
