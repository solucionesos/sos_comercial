from odoo import fields, models


class ResUsers(models.Model):
    _inherit = 'res.users'

    sos_map_color = fields.Char(
        string='Color en Mapa GPS (SOS Comercial)',
        default='#E17726',
        help='Color hexadecimal (ej. #E17726) usado para los pines y rutas de este asesor en el Mapa de Visitas GPS.',
    )
    sos_monthly_sales_target = fields.Float(
        string='Meta Mensual de Ventas',
        default=0.0,
        help='Meta mensual de ventas asignada a este asesor para el Dashboard de Metas en SOS Comercial.',
    )
    sos_monthly_collection_target = fields.Float(
        string='Meta Mensual de Recaudo',
        default=0.0,
        help='Meta mensual de recaudo de cartera asignada a este asesor.',
    )
    sos_advisor_mode = fields.Selection([
        ('field', 'Asesor Viajero / Calle'),
        ('store', 'Asesor en Tienda / Piso de Venta'),
        ('hybrid', 'Híbrido (Calle y Tienda)'),
    ], string='Modalidad App SOS Comercial', default='field')
