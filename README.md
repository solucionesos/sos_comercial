# SOS Comercial

Aplicación móvil Android offline-first de fuerza de ventas de **Soluciones Open Source**, modular y compatible con múltiples versiones de Odoo (**15.0**, **18.0** y futuras versiones).

## Estructura del Repositorio

```text
.
├── docs/
│   └── API_CONTRACT_V2.md          # Contrato API único (multi-versión Odoo + Licenciamiento)
├── odoo_addons/
│   ├── 15.0/
│   │   └── sos_comercial_api/      # Conector Odoo 15 Community
│   └── 18.0/
│       └── sos_comercial_api/      # Conector Odoo 18+ (mismo contrato /api/v2)
└── mobile_app/                     # App Android (Flutter + Drift SQLite + Riverpod + GoRouter)
```

> **Historial:** El prototipo inicial (v1) se conserva intacto en la rama `legacy`.

## Control de Licencias

El control central de empresas, planes, módulos activos y branding reside en `sos_cloud_panel`, habilitado únicamente mediante la variable de entorno:

```env
ENABLE_SOS_COMERCIAL_LICENSING=true
```
