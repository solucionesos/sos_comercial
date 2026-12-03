from odoo import fields, models


class SosVisitConcept(models.Model):
    _name = 'sos.visit.concept'
    _description = 'Conceptos de Visita SOS Comercial'
    _order = 'sequence, name'

    name = fields.Char(string='Nombre del Concepto', required=True)
    sequence = fields.Integer(string='Orden', default=10)
    action_type = fields.Selection([
        ('order', 'Toma de Pedido'),
        ('payment', 'Recaudo de Cartera'),
        ('note', 'Gestión / Observación'),
    ], string='Tipo de Acción en App', required=True, default='note',
       help='Define qué flujo abrirá automáticamente la app Android sin depender del nombre del concepto.')
    requires_photo = fields.Boolean(string='Exigir Foto Evidencia', default=False)
    requires_notes = fields.Boolean(string='Exigir Notas', default=False)
    active = fields.Boolean(string='Activo', default=True)
