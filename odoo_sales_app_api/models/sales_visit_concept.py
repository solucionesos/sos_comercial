from odoo import models, fields

class SalesVisitConcept(models.Model):
    _name = 'sales.visit.concept'
    _description = 'Conceptos de Visitas de Ventas'

    name = fields.Char(string='Nombre del Concepto', required=True)
    active = fields.Boolean(string='Activo', default=True)
