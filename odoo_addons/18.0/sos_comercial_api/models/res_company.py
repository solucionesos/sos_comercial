from odoo import fields, models


class ResCompany(models.Model):
    _inherit = 'res.company'

    sos_auto_confirm_orders = fields.Boolean(
        string='Confirmar Pedidos Móviles Automáticamente',
        default=False,
        help='Si está activo, los pedidos creados desde SOS Comercial pasan de borrador a confirmado.',
    )
    sos_filter_customers_by_user = fields.Boolean(
        string='Filtrar Clientes por Asesor Asignado',
        default=False,
        help='Si está activo, cada asesor solo sincroniza los clientes donde él es el vendedor asignado (user_id).',
    )
    sos_token_ttl_days = fields.Integer(
        string='Vigencia de Token Móvil (días)',
        default=30,
        help='Cantidad de días que un token de sesión móvil permanece válido antes de pedir login nuevamente.',
    )
    sos_geofence_ok_meters = fields.Integer(
        string='Radio En Sitio (metros)',
        default=150,
        help='Distancia máxima (m) respecto a la ubicación oficial del cliente para marcar la visita como En Sitio.',
    )
    sos_geofence_warn_meters = fields.Integer(
        string='Radio Advertencia (metros)',
        default=500,
        help='Distancia máxima (m) para marcar como Cercana; por encima se marca como Fuera de Rango.',
    )
    sos_google_maps_api_key = fields.Char(
        string='Google Maps Geocoding API Key (opcional)',
        help='Si se configura, la geocodificación de direcciones usará Google Maps; si está vacía, usará OpenStreetMap (Nominatim) sin costo.',
    )
