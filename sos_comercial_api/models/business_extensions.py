import logging
import urllib.parse
import urllib.request
import json

from odoo import fields, models

_logger = logging.getLogger(__name__)


class ResPartner(models.Model):
    _inherit = 'res.partner'

    sos_client_uuid = fields.Char(string='UUID Móvil SOS', copy=False, index=True)
    sos_latitude = fields.Float(string='Latitud GPS (SOS)', digits=(10, 7))
    sos_longitude = fields.Float(string='Longitud GPS (SOS)', digits=(10, 7))
    sos_geo_status = fields.Selection([
        ('none', 'Sin ubicar'),
        ('estimated', 'Estimada (Dirección)'),
        ('verified', 'Verificada en Campo'),
    ], string='Estado GPS (SOS)', default='none')

    _sql_constraints = [
        ('sos_partner_uuid_unique', 'UNIQUE(sos_client_uuid)', 'Ya existe un cliente creado con este UUID móvil.'),
    ]

    def _build_colombia_address_query(self):
        self.ensure_one()
        parts = [
            (self.street or '').strip(),
            (self.city or '').strip(),
            (self.state_id.name or '').strip() if self.state_id else '',
            (self.country_id.name or 'Colombia').strip() if self.country_id else 'Colombia',
        ]
        return ', '.join([p for p in parts if p])

    def action_sos_geocode_address(self):
        """Geocodifica la dirección del cliente usando Google Maps (si hay API Key) o Nominatim (gratis)."""
        google_key = (self.env.company.sos_google_maps_api_key or '').strip()
        for partner in self:
            if partner.sos_geo_status == 'verified' and (partner.sos_latitude or partner.sos_longitude):
                continue
            query = partner._build_colombia_address_query()
            if not query:
                continue

            lat, lon = None, None
            try:
                if google_key:
                    url = 'https://maps.googleapis.com/maps/api/geocode/json?' + urllib.parse.urlencode({
                        'address': query,
                        'region': 'co',
                        'key': google_key,
                    })
                    req = urllib.request.Request(url, headers={'User-Agent': 'SOSComercialOdoo/2.0'})
                    with urllib.request.urlopen(req, timeout=8) as resp:
                        data = json.loads(resp.read().decode('utf-8'))
                        results = data.get('results') or []
                        if results:
                            loc = results[0]['geometry']['location']
                            lat, lon = float(loc['lat']), float(loc['lng'])
                else:
                    url = 'https://nominatim.openstreetmap.org/search?' + urllib.parse.urlencode({
                        'q': query,
                        'countrycodes': 'co',
                        'format': 'json',
                        'limit': 1,
                    })
                    req = urllib.request.Request(url, headers={'User-Agent': 'SOSComercialOdoo/2.0 (solucionesos.com)'})
                    with urllib.request.urlopen(req, timeout=8) as resp:
                        results = json.loads(resp.read().decode('utf-8'))
                        if results:
                            lat, lon = float(results[0]['lat']), float(results[0]['lon'])
            except Exception as exc:
                _logger.warning('SOS Comercial geocode failed for partner %s (%s): %s', partner.id, query, exc)

            if lat is not None and lon is not None:
                partner.write({
                    'sos_latitude': lat,
                    'sos_longitude': lon,
                    'sos_geo_status': 'estimated',
                })
        return True


class SaleOrder(models.Model):
    _inherit = 'sale.order'

    sos_client_uuid = fields.Char(string='UUID Móvil SOS', copy=False, index=True)
    sos_signature_image = fields.Binary(string='Firma Digital del Cliente (SOS)', attachment=True)
    sos_evidence_image = fields.Binary(string='Evidencia Fotográfica (SOS)', attachment=True)
    sos_latitude = fields.Float(string='Latitud GPS Pedido (SOS)', digits=(10, 7))
    sos_longitude = fields.Float(string='Longitud GPS Pedido (SOS)', digits=(10, 7))
    sos_channel = fields.Selection([
        ('field', 'Asesor Viajero / Calle'),
        ('store', 'Asesor en Tienda'),
    ], string='Canal SOS Comercial', default='field')
    sos_store_session_id = fields.Many2one('sos.store.session', string='Atención en Tienda', readonly=True)

    _sql_constraints = [
        ('sos_order_uuid_unique', 'UNIQUE(sos_client_uuid)', 'Ya existe un pedido creado con este UUID móvil.'),
    ]


class AccountPayment(models.Model):
    _inherit = 'account.payment'

    sos_client_uuid = fields.Char(string='UUID Móvil SOS', copy=False, index=True)
    sos_evidence_image = fields.Binary(string='Soporte Fotográfico (SOS)', attachment=True)
    sos_signature_image = fields.Binary(string='Firma Digital del Cliente (SOS)', attachment=True)

    _sql_constraints = [
        ('sos_payment_uuid_unique', 'UNIQUE(sos_client_uuid)', 'Ya existe un recaudo creado con este UUID móvil.'),
    ]
