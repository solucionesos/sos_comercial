from odoo import fields, models


class SosVisitRoute(models.Model):
    _name = 'sos.visit.route'
    _description = 'Rutero Comercial por Asesor y Día'
    _order = 'day_of_week asc, name asc'

    name = fields.Char(string='Nombre de Ruta', required=True)
    user_id = fields.Many2one('res.users', string='Asesor', required=True, index=True)
    company_id = fields.Many2one(
        'res.company', string='Compañía', required=True, default=lambda self: self.env.company
    )
    day_of_week = fields.Selection([
        ('0', 'Lunes'),
        ('1', 'Martes'),
        ('2', 'Miércoles'),
        ('3', 'Jueves'),
        ('4', 'Viernes'),
        ('5', 'Sábado'),
        ('6', 'Domingo'),
    ], string='Día de la Semana', required=True, default='0', index=True)
    active = fields.Boolean(string='Activa', default=True)
    line_ids = fields.One2many('sos.visit.route.line', 'route_id', string='Clientes en Ruta')
    stop_count = fields.Integer(string='Paradas', compute='_compute_stop_count')

    def _compute_stop_count(self):
        for rec in self:
            rec.stop_count = len(rec.line_ids)


class SosVisitRouteLine(models.Model):
    _name = 'sos.visit.route.line'
    _description = 'Parada de Rutero Comercial'
    _order = 'sequence asc, id asc'

    route_id = fields.Many2one('sos.visit.route', string='Ruta', required=True, ondelete='cascade')
    sequence = fields.Integer(string='Orden', default=10)
    partner_id = fields.Many2one('res.partner', string='Cliente', required=True)
    partner_city = fields.Char(related='partner_id.city', string='Ciudad', readonly=True)
    partner_street = fields.Char(related='partner_id.street', string='Dirección', readonly=True)
    notes = fields.Char(string='Indicaciones')
