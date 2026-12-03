from odoo import models, fields, api

class SalesVisitReport(models.Model):
    _name = 'sales.visit.report'
    _description = 'Reporte de Visitas GPS de Vendedores'
    _order = 'checkin_time desc'

    name = fields.Char(string='Referencia', required=True, copy=False, readonly=True, default='Nuevo')
    user_id = fields.Many2one('res.users', string='Vendedor', required=True, default=lambda self: self.env.user)
    partner_id = fields.Many2one('res.partner', string='Cliente', required=True)
    checkin_time = fields.Datetime(string='Fecha y Hora Check-In', default=fields.Datetime.now, required=True)
    latitude = fields.Float(string='Latitud', digits=(10, 8), required=True)
    longitude = fields.Float(string='Longitud', digits=(10, 8), required=True)
    
    # Campo dinámico de conceptos (soportando CRUD desde Odoo)
    concept_id = fields.Many2one('sales.visit.concept', string='Concepto de Visita', required=True)
    
    # Enlaces opcionales a transacciones reales creadas durante la visita
    order_id = fields.Many2one('sale.order', string='Pedido Relacionado')
    payment_id = fields.Many2one('account.payment', string='Recaudo Relacionado')
    
    # Notas descriptivas
    description = fields.Text(string='Notas / Descripción')

    # Guardamos la compatibilidad por si acaso
    category = fields.Selection([
        ('pedido', 'Pedido'),
        ('recaudo', 'Recaudo'),
        ('muestra', 'Entrega de Muestras / POP'),
        ('no_venta', 'Gestión No Venta')
    ], string='Categoría de Visita (Legacy)', required=False)
    no_sale_reason = fields.Text(string='Motivo No Venta (Legacy)')
    evidence_image = fields.Binary(string='Foto Evidencia (Legacy)', attachment=True)

    @api.model
    def create(self, vals):
        if vals.get('name', 'Nuevo') == 'Nuevo':
            vals['name'] = self.env['ir.sequence'].next_by_code('sales.visit.report') or 'Visita'
        
        # Llenar categoría legacy automáticamente para compatibilidad si hay un concepto mapeado
        if 'concept_id' in vals and not vals.get('category'):
            concept = self.env['sales.visit.concept'].browse(vals['concept_id'])
            if concept.exists():
                c_name = concept.name.lower()
                if 'pedido' in c_name or 'orden' in c_name:
                    vals['category'] = 'pedido'
                elif 'recaudo' in c_name or 'cobro' in c_name or 'pago' in c_name:
                    vals['category'] = 'recaudo'
                elif 'muestra' in c_name:
                    vals['category'] = 'muestra'
                else:
                    vals['category'] = 'no_venta'
                    
        return super(SalesVisitReport, self).create(vals)
