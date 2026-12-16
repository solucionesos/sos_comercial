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

    # Políticas de obligatoriedad en la App Móvil
    sos_require_gps_customer = fields.Boolean(
        string='GPS obligatorio al crear cliente',
        default=False,
    )
    sos_require_gps_order = fields.Boolean(
        string='GPS obligatorio al montar pedido',
        default=False,
    )
    sos_require_gps_visit = fields.Boolean(
        string='GPS obligatorio al reportar visita',
        default=True,
    )
    sos_require_signature_order = fields.Boolean(
        string='Firma obligatoria en pedido',
        default=False,
    )
    sos_require_signature_payment = fields.Boolean(
        string='Firma obligatoria en recaudo',
        default=False,
    )
    sos_require_signature_visit = fields.Boolean(
        string='Firma obligatoria en visita',
        default=False,
    )
    sos_require_photo_order = fields.Boolean(
        string='Evidencia fotográfica obligatoria en pedido',
        default=False,
    )
    sos_require_photo_payment = fields.Boolean(
        string='Evidencia fotográfica obligatoria en recaudo',
        default=False,
    )
    sos_require_photo_visit = fields.Boolean(
        string='Evidencia fotográfica obligatoria en visita',
        default=False,
        help='Si está activo, exige foto en todas las visitas sin importar el concepto.',
    )

    # Modalidad Asesor en Tienda (Venta Asistida)
    sos_default_store_partner_id = fields.Many2one(
        'res.partner',
        string='Cliente Genérico Tienda (Consumidor Final)',
        help='Cliente asignado por defecto al iniciar una atención en tienda hasta que se identifique al comprador.',
    )
    sos_store_allow_discount = fields.Boolean(
        string='Permitir descuento % en tienda',
        default=False,
    )
    sos_store_max_discount_pct = fields.Float(
        string='Descuento máximo en tienda (%)',
        default=10.0,
    )
    sos_store_show_other_warehouses = fields.Boolean(
        string='Consultar stock de otras sedes en tienda',
        default=True,
    )

    def get_sos_app_config(self):
        self.ensure_one()
        default_partner = self.sos_default_store_partner_id
        return {
            'require_gps_customer': bool(self.sos_require_gps_customer),
            'require_gps_order': bool(self.sos_require_gps_order),
            'require_gps_visit': bool(self.sos_require_gps_visit),
            'require_signature_order': bool(self.sos_require_signature_order),
            'require_signature_payment': bool(self.sos_require_signature_payment),
            'require_signature_visit': bool(self.sos_require_signature_visit),
            'require_photo_order': bool(self.sos_require_photo_order),
            'require_photo_payment': bool(self.sos_require_photo_payment),
            'require_photo_visit': bool(self.sos_require_photo_visit),
            'store': {
                'default_partner_id': default_partner.id if default_partner else None,
                'default_partner_name': default_partner.name if default_partner else 'Consumidor Final',
                'allow_discount': bool(self.sos_store_allow_discount),
                'max_discount_pct': float(self.sos_store_max_discount_pct or 0.0),
                'show_other_warehouses': bool(self.sos_store_show_other_warehouses),
            },
        }
