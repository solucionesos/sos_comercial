{
    'name': 'API REST - App Fuerza de Ventas',
    'version': '15.0.1.0.0',
    'category': 'Sales',
    'summary': 'Módulo backend para exponer endpoints a la aplicación móvil Flutter',
    'author': 'Soluciones Open Source',
    'depends': ['base', 'sale_management', 'account', 'crm', 'contacts'],
    'data': [
        'security/ir.model.access.csv',
        'views/visit_map_templates.xml',
        'views/sales_visit_views.xml',
    ],
    'installable': True,
    'application': False,
}
