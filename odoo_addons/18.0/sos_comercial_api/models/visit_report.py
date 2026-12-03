import math

from odoo import api, fields, models


def _haversine_meters(lat1, lon1, lat2, lon2):
    r_earth = 6371000.0
    phi1 = math.radians(lat1)
    phi2 = math.radians(lat2)
    d_phi = math.radians(lat2 - lat1)
    d_lam = math.radians(lon2 - lon1)
    a = math.sin(d_phi / 2.0) ** 2 + math.cos(phi1) * math.cos(phi2) * (math.sin(d_lam / 2.0) ** 2)
    return r_earth * 2.0 * math.atan2(math.sqrt(a), math.sqrt(1.0 - a))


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

    distance_meters = fields.Float(
        string='Distancia al Cliente (m)',
        digits=(10, 1),
        compute='_compute_geofence',
        store=True,
    )
    geofence_status = fields.Selection([
        ('unlocated', 'Cliente sin GPS'),
        ('on_site', 'En Sitio'),
        ('nearby', 'Cercana'),
        ('out_of_range', 'Fuera de Rango'),
    ], string='Validación GPS', compute='_compute_geofence', store=True, index=True)

    order_id = fields.Many2one('sale.order', string='Pedido Relacionado', ondelete='set null')
    payment_id = fields.Many2one('account.payment', string='Recaudo Relacionado', ondelete='set null')
    description = fields.Text(string='Notas / Descripción')
    evidence_image = fields.Binary(string='Evidencia Fotográfica', attachment=True)
    signature_image = fields.Binary(string='Firma Digital del Cliente', attachment=True)

    _sql_constraints = [
        ('client_uuid_unique', 'UNIQUE(client_uuid)', 'Ya existe una visita registrada con este UUID móvil.'),
    ]

    @api.depends(
        'latitude', 'longitude',
        'partner_id.sos_latitude', 'partner_id.sos_longitude',
        'company_id.sos_geofence_ok_meters', 'company_id.sos_geofence_warn_meters',
    )
    def _compute_geofence(self):
        for rec in self:
            p_lat = rec.partner_id.sos_latitude or 0.0
            p_lon = rec.partner_id.sos_longitude or 0.0
            if (not p_lat and not p_lon) or (not rec.latitude and not rec.longitude):
                rec.distance_meters = 0.0
                rec.geofence_status = 'unlocated'
                continue

            dist = round(_haversine_meters(rec.latitude, rec.longitude, p_lat, p_lon), 1)
            rec.distance_meters = dist
            ok_m = rec.company_id.sos_geofence_ok_meters or 150
            warn_m = rec.company_id.sos_geofence_warn_meters or 500
            if dist <= ok_m:
                rec.geofence_status = 'on_site'
            elif dist <= warn_m:
                rec.geofence_status = 'nearby'
            else:
                rec.geofence_status = 'out_of_range'

    def action_set_partner_location(self):
        """Fija las coordenadas de esta visita como ubicación oficial verificada del cliente."""
        for rec in self:
            if rec.partner_id and (rec.latitude or rec.longitude):
                rec.partner_id.sudo().write({
                    'sos_latitude': rec.latitude,
                    'sos_longitude': rec.longitude,
                    'sos_geo_status': 'verified',
                })
        return True

    @api.model_create_multi
    def create(self, vals_list):
        for vals in vals_list:
            if vals.get('name', 'Nuevo') == 'Nuevo':
                vals['name'] = self.env['ir.sequence'].next_by_code('sos.visit.report') or 'VIS/NUEVA'
        return super().create(vals_list)
