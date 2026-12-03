from odoo import fields, models


class ResUsers(models.Model):
    _inherit = 'res.users'

    sos_map_color = fields.Char(
        string='Color en Mapa GPS (SOS Comercial)',
        default='#E17726',
        help='Color hexadecimal (ej. #E17726) usado para los pines y rutas de este asesor en el Mapa de Visitas GPS.',
    )
