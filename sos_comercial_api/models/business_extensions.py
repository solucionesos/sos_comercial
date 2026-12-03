from odoo import fields, models


class ResPartner(models.Model):
    _inherit = 'res.partner'

    sos_client_uuid = fields.Char(string='UUID Móvil SOS', copy=False, index=True)
    sos_latitude = fields.Float(string='Latitud GPS (SOS)', digits=(10, 7))
    sos_longitude = fields.Float(string='Longitud GPS (SOS)', digits=(10, 7))

    _sql_constraints = [
        ('sos_partner_uuid_unique', 'UNIQUE(sos_client_uuid)', 'Ya existe un cliente creado con este UUID móvil.'),
    ]


class SaleOrder(models.Model):
    _inherit = 'sale.order'

    sos_client_uuid = fields.Char(string='UUID Móvil SOS', copy=False, index=True)

    _sql_constraints = [
        ('sos_order_uuid_unique', 'UNIQUE(sos_client_uuid)', 'Ya existe un pedido creado con este UUID móvil.'),
    ]


class AccountPayment(models.Model):
    _inherit = 'account.payment'

    sos_client_uuid = fields.Char(string='UUID Móvil SOS', copy=False, index=True)
    sos_evidence_image = fields.Binary(string='Soporte Fotográfico (SOS)', attachment=True)

    _sql_constraints = [
        ('sos_payment_uuid_unique', 'UNIQUE(sos_client_uuid)', 'Ya existe un recaudo creado con este UUID móvil.'),
    ]
