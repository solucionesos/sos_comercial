# Contrato API v2 — SOS Comercial

Este documento es la **fuente única de verdad** entre:
1. **Servidor Central de Licencias** (`sos_cloud_panel` — FastAPI)
2. **Conectores Odoo** (`sos_comercial_api` en Odoo 15, Odoo 18 y futuras versiones)
3. **App Móvil Android** (`com.solucionesos.comercial` — Flutter)

Cualquier conector de una nueva versión de Odoo que cumpla este contrato funcionará automáticamente con la app móvil sin cambios en el cliente.

---

## 1. Convenciones Generales

* **Formato:** HTTP REST JSON puro (`Content-Type: application/json`, `Accept: application/json`).
* **Sin sobre JSON-RPC propietario:** En v2 todos los endpoints `/api/v2/sos-comercial/*` usan `type='http'` en Odoo (leyendo y retornando JSON puro con códigos HTTP reales: `200`, `201`, `400`, `401`, `403`, `404`, `409`, `500`). Esto garantiza compatibilidad uniforme entre Odoo 15, 18 y futuras versiones.
* **Fechas:** ISO-8601 UTC (`YYYY-MM-DDTHH:MM:SSZ`).
* **Idempotencia:** Toda operación de escritura móvil envía un `client_uuid` (UUID v4). Si Odoo recibe un `client_uuid` ya procesado, **NO duplica** el registro: devuelve `200 OK` con el ID ya creado y `"idempotent_replay": true`.
* **Estructura estándar de respuesta:**

```json
{
  "ok": true,
  "data": {},
  "meta": {},
  "error": null
}
```

En caso de error (`4xx`/`5xx`):

```json
{
  "ok": false,
  "data": null,
  "meta": {},
  "error": {
    "code": "INVALID_TOKEN",
    "message": "La sesión ha expirado. Inicie sesión nuevamente."
  }
}
```

> **Regla de Seguridad:** Nunca devolver `traceback` de Python ni detalles internos de PostgreSQL en respuestas HTTP.

---

## 2. Servidor Central de Licencias (`sos_cloud_panel`)

Activo únicamente cuando `ENABLE_SOS_COMERCIAL_LICENSING=true`.

### 2.1 Bootstrap de Empresa
`POST /api/sos-comercial/bootstrap` *(Público, sin autenticación previa)*

**Request:**
```json
{
  "company_code": "POLARIS-01",
  "app_version": "2.0.0",
  "device_id": "android-uuid-opcional"
}
```

**Response `200 OK`:**
```json
{
  "ok": true,
  "data": {
    "company_code": "POLARIS-01",
    "company_name": "Polaris S.A.S.",
    "status": "active",
    "plan_name": "Comercial Pro",
    "expires_at": "2027-12-31T23:59:59Z",
    "offline_grace_days": 7,
    "max_users": 10,
    "odoo": {
      "base_url": "https://polaris.solucionesos.com",
      "database": "polaris",
      "version": "15.0"
    },
    "modules": {
      "catalog": true,
      "pricelists": true,
      "customers": true,
      "create_customers": true,
      "visits_gps": true,
      "visit_photos": true,
      "orders": true,
      "payments_portfolio": true
    },
    "branding": {
      "app_title": "SOS Comercial",
      "primary_color": "#E17726",
      "secondary_color": "#51344D",
      "logo_url": ""
    },
    "license_signature": "<hmac-sha256-base64>",
    "issued_at": "2026-12-03T15:00:00Z"
  },
  "error": null
}
```

**Códigos de error:**
* `404` `COMPANY_NOT_FOUND` — Código de empresa inválido.
* `403` `LICENSE_SUSPENDED` — Licencia suspendida por administración.
* `403` `LICENSE_EXPIRED` — Licencia vencida.

---

## 3. Autenticación en Odoo (`/api/v2/sos-comercial/auth/*`)

Todos los endpoints de negocio exigen el header:
`Authorization: Bearer <access_token>`

### 3.1 Login
`POST /api/v2/sos-comercial/auth/login`

**Request:**
```json
{
  "database": "polaris",
  "login": "asesor@empresa.com",
  "password": "secret",
  "device_id": "android-device-uuid",
  "device_name": "Samsung Galaxy A54"
}
```

**Response `200 OK`:**
```json
{
  "ok": true,
  "data": {
    "access_token": "sosc_live_...",
    "expires_at": "2027-01-02T15:00:00Z",
    "user": {
      "id": 7,
      "name": "Carlos Pérez",
      "login": "asesor@empresa.com",
      "company_id": 1,
      "company_name": "Polaris S.A.S.",
      "currency_symbol": "$",
      "currency_name": "COP"
    },
    "server_info": {
      "odoo_version": "15.0",
      "api_version": "2.0.0"
    }
  }
}
```

### 3.2 Perfil Actual y Logout
* `GET /api/v2/sos-comercial/auth/me` — Valida token y devuelve datos del usuario.
* `POST /api/v2/sos-comercial/auth/logout` — Revoca el token actual.

---

## 4. Sincronización de Datos Maestros (Lectura Incremental y Paginada)

Todos los endpoints `GET` de sincronización aceptan:
* `updated_since` *(opcional, ISO-8601 UTC)* — Solo devuelve registros modificados desde esa fecha.
* `limit` *(default `200`, máx `500`)*
* `offset` *(default `0`)*

`meta` siempre incluye:
```json
{
  "total": 1250,
  "limit": 200,
  "offset": 0,
  "has_more": true,
  "server_time": "2026-12-03T15:10:00Z"
}
```

### 4.1 Catálogo de Productos
`GET /api/v2/sos-comercial/catalog`
* Campos: `id`, `name`, `default_code`, `barcode`, `list_price`, `qty_available`, `uom_name`, `category_id`, `category_name`, `taxes` (`[{id, name, amount}]`), `has_image`, `image_url`, `active`, `write_date`.
* **Imágenes bajo demanda:** `GET /api/v2/sos-comercial/catalog/<product_id>/image` (binario PNG/JPEG con cache HTTP `ETag`, nunca Base64 masivo en la lista).

### 4.2 Listas de Precios (Módulo `pricelists`)
`GET /api/v2/sos-comercial/pricelists`
* Devuelve tarifas activas y sus reglas simplificadas (`pricelist_id`, `name`, `items`: `product_id`, `categ_id`, `min_quantity`, `fixed_price`, `percent_price`, `date_start`, `date_end`).

### 4.3 Clientes (Módulo `customers`)
`GET /api/v2/sos-comercial/customers`
* Filtra por vendedor asignado (`user_id`) cuando el usuario no es gerente, o según configuración en Odoo.
* Campos: `id`, `name`, `vat`, `phone`, `mobile`, `email`, `street`, `city`, `pricelist_id`, `payment_term_name`, `credit_limit`, `total_due`, `overdue_amount`, `latitude`, `longitude`, `active`, `write_date`.

### 4.4 Facturas / Cartera Pendiente (Módulo `payments_portfolio`)
`GET /api/v2/sos-comercial/invoices`
* Facturas publicadas con saldo pendiente (`amount_residual > 0`) de clientes accesibles al asesor.
* Campos: `id`, `name`, `partner_id`, `invoice_date`, `invoice_date_due`, `amount_total`, `amount_residual`, `days_overdue`, `state`, `write_date`.

### 4.5 Conceptos de Visita y Métodos de Pago
* `GET /api/v2/sos-comercial/concepts`
  * Campos: `id`, `name`, `action_type` (`"order"` | `"payment"` | `"note"`), `requires_photo`, `requires_notes`, `sequence`, `active`.
* `GET /api/v2/sos-comercial/payment-methods`
  * Diarios de cobro permitidos en Odoo (`id`, `name`, `type`: `cash` | `bank`).

---

## 5. Operaciones Transaccionales (Escritura Idempotente)

### 5.1 Crear Cliente / Prospecto (`create_customers`)
`POST /api/v2/sos-comercial/customers`
* Body: `client_uuid`, `name`, `vat`, `phone`, `email`, `street`, `city`, `latitude`, `longitude`.
* Response `201`: `{ "id": 450, "idempotent_replay": false }`.

### 5.2 Crear Pedido (`orders`)
`POST /api/v2/sos-comercial/orders`
* Body:
```json
{
  "client_uuid": "550e8400-e29b-41d4-a716-446655440000",
  "partner_id": 120,
  "pricelist_id": 1,
  "note": "Entregar en horario de la mañana",
  "created_at_mobile": "2026-12-03T14:30:00Z",
  "lines": [
    {
      "product_id": 42,
      "quantity": 5.0,
      "price_unit": 25000.0,
      "discount": 5.0
    }
  ]
}
```
* Response `201`: `{ "id": 88, "name": "S00088", "state": "draft", "amount_total": 118750.0, "idempotent_replay": false }`.

### 5.3 Registrar Recaudo (`payments_portfolio`)
`POST /api/v2/sos-comercial/payments`
* Body: `client_uuid`, `partner_id`, `journal_id`, `amount`, `reference`, `invoice_ids` (opcional), `evidence_base64` (opcional), `created_at_mobile`.
* Response `201`: `{ "id": 31, "name": "PBNK1/2026/0031", "state": "draft", "idempotent_replay": false }`.

### 5.4 Reportar Visita GPS (`visits_gps`)
`POST /api/v2/sos-comercial/visits`
* Body:
```json
{
  "client_uuid": "770e8400-e29b-41d4-a716-446655440001",
  "partner_id": 120,
  "concept_id": 1,
  "checkin_time": "2026-12-03T14:25:00Z",
  "checkout_time": "2026-12-03T14:35:00Z",
  "latitude": 6.244203,
  "longitude": -75.581212,
  "accuracy_meters": 12.5,
  "description": "Cliente solicita catálogo actualizado",
  "order_id": 88,
  "payment_id": null,
  "evidence_base64": null
}
```
* Response `201`: `{ "id": 15, "name": "VIS/2026/0015", "idempotent_replay": false }`.
