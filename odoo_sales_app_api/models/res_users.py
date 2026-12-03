from odoo import models, fields

class ResUsers(models.Model):
    _inherit = 'res.users'

    mobile_api_token = fields.Char(string='Mobile API Token', help='Token de sesión para la aplicación móvil Flutter')
