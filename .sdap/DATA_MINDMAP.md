# DATA_MINDMAP.md — DashPos
> **Capa 0 | Artefacto 3 de 6 | INMUTABLE**
> Última actualización: 2026-11-23 | Fase: Inception v1.0

---

## 1. Estructura Multi-tenant en Firestore

```
businesses/{businessId}/
  ├── products/{productId}
  ├── categories/{categoryId}
  ├── sales/{saleId}
  │     └── items/{itemId}         ← sub-colección
  ├── purchase_batches/{batchId}
  ├── stock_transfers/{transferId}
  ├── users/{userId}
  ├── invitation_codes/{codeId}
  └── dashboard_configs/default    ← documento único por negocio
```

> **Regla de acceso:** Ninguna consulta puede cruzar el `businessId` de otro negocio. Las reglas de seguridad de Firestore deben validar que `request.auth.token.businessId == resource.data.businessId`.

---

## 2. Esquemas de Entidades

### Business
```
businessId        : String  [PK, auto-generated]
name              : String  [required]
logoUrl           : String? [nullable]
primaryColor      : String? [nullable, hex ej: "#1E3A5F", branding de negocio]
secondaryColor    : String? [nullable, hex ej: "#2E86AB", branding de negocio]
currency          : String  [default: "COP"]
nit               : String? [nullable, opcional]
adminUserId       : String  [FK → User.userId]
cashierHistoryPeriod : Enum(DAY, WEEK, MONTH) [default: DAY]
createdAt         : Timestamp
```

### User
```
userId            : String  [PK = Firebase Auth UID]
businessId        : String  [FK → Business]
email             : String  [unique]
displayName       : String
role              : Enum(ADMIN, CASHIER)
isActive          : bool    [default: true]
invitationCodeId  : String? [FK → InvitationCode, solo CASHIER]
createdAt         : Timestamp
```

### InvitationCode
```
codeId            : String  [PK, auto-generated]
businessId        : String  [FK → Business]
code              : String  [8 chars alfanumérico, unique]
generatedByAdminId: String  [FK → User(ADMIN)]
usedByUserId      : String? [FK → User(CASHIER), nullable]
status            : Enum(PENDING, USED, EXPIRED)
expiresAt         : Timestamp [createdAt + 7 days]
createdAt         : Timestamp
```

### Category
```
categoryId        : String  [PK, auto-generated]
businessId        : String  [FK → Business]
name              : String  [required, e.g.: "Bebidas", "Snacks"]
createdAt         : Timestamp
```

### Product
```
productId         : String  [PK, auto-generated]
businessId        : String  [FK → Business]
categoryId        : String  [FK → Category]
name              : String  [required]
sku               : String  [unique within businessId]
stockEstante      : int     [>= 0]
stockTrastienda   : int     [>= 0]
alertThreshold    : int     [umbral para notificación FCM]
salePrice         : double  [precio de venta al cliente]
unitCost          : double  [calculado del último PurchaseBatch]
totalUnitsSold    : int     [acumulado histórico de unidades vendidas]
totalRevenue      : double  [acumulado histórico de ingresos]
isActive          : bool    [false = soft deleted]
deletionReason    : String? [opcional, si null default: "No registra"]
deletedAt         : Timestamp?
createdAt         : Timestamp
updatedAt         : Timestamp
```

### PurchaseBatch (Lote de Compra)
```
batchId           : String  [PK, auto-generated]
businessId        : String  [FK → Business]
productId         : String  [FK → Product]
providerName      : String? [nombre del proveedor, opcional]
unitsReceived     : int     [total de unidades del lote]
totalInvestment   : double  [dinero total pagado por el lote]
unitCost          : double  [calculado: totalInvestment / unitsReceived]
addedToEstante    : int     [unidades asignadas al Estante]
addedToTrastienda : int     [unidades asignadas a Trastienda]
purchasedAt       : Timestamp
```

> **Invariante:** `addedToEstante + addedToTrastienda = unitsReceived`

### StockTransfer (Transferencia Interna)
```
transferId        : String  [PK, auto-generated]
businessId        : String  [FK → Business]
productId         : String  [FK → Product]
adminId           : String  [FK → User(ADMIN)]
unitsTransferred  : int     [> 0, <= stockTrastienda al momento]
fromLocation      : String  [siempre "TRASTIENDA"]
toLocation        : String  [siempre "ESTANTE"]
transferredAt     : Timestamp
```

### Sale (Venta)
```
saleId            : String  [PK, auto-generated]
businessId        : String  [FK → Business]
cashierId         : String  [FK → User(CASHIER)]
status            : Enum(DRAFT, CONFIRMED, CANCELLED)
totalAmount       : double  [suma de subtotales de items]
itemCount         : int     [total de líneas en el carrito]
confirmedAt       : Timestamp?
cancelledAt       : Timestamp?
createdAt         : Timestamp
```

### SaleItem (Ítem de Venta)
```
itemId            : String  [PK, auto-generated]
saleId            : String  [FK → Sale]
productId         : String  [FK → Product — referencia, no snapshot]
productName       : String  [snapshot del nombre al momento de la venta]
sku               : String  [snapshot del SKU al momento de la venta]
quantity          : int     [> 0]
unitPrice         : double  [snapshot del precio de venta al confirmar]
subtotal          : double  [quantity × unitPrice]
```

### DashboardConfig
```
configId          : String  [PK = "default", único por businessId]
businessId        : String  [FK → Business]
kpiCards          : List<KPICardConfig>   [max 4 elementos]
chartSlots        : List<ChartSlotConfig> [max 3 elementos]
updatedAt         : Timestamp
```

#### KPICardConfig (embebido en DashboardConfig)
```
position          : int     [1-4]
metricType        : Enum(TOTAL_SALES, NET_PROFIT, ROI, AVG_TICKET,
                          TOTAL_INVESTMENT, UNITS_SOLD)
customLabel       : String? [etiqueta personalizada del admin]
```

#### ChartSlotConfig (embebido en DashboardConfig)
```
position          : int     [1-3]
chartType         : Enum(BAR, LINE, PIE, WATERFALL, PARETO, HEATMAP, TREEMAP)
dataType          : Enum(TOP_PRODUCTS, SALES_OVER_TIME, SALES_BY_CATEGORY,
                          MOST_PROFITABLE, CRITICAL_STOCK, MONTHLY_COMPARISON,
                          PROFIT_WATERFALL, PARETO_PROFIT, DEMAND_HEATMAP,
                          CATEGORY_TREEMAP)
dateRange         : Enum(TODAY, WEEK, MONTH, CUSTOM)
dateFrom          : Timestamp? [solo si dateRange = CUSTOM]
dateTo            : Timestamp? [solo si dateRange = CUSTOM]
categoryFilter    : String?   [categoryId o null = todas las categorías]
title             : String    [título amigable de la gráfica]
```

---

## 3. DTOs de Comunicación (Flutter ↔ FastAPI)

### AnalyticsRequestDTO (Flutter → `POST /analytics`)
```json
{
  "businessId": "string",
  "dateFrom": "2026-01-01T00:00:00Z",
  "dateTo": "2026-01-31T23:59:59Z",
  "categoryId": "string | null",
  "branding": {
    "primaryColor": "#1E3A5F",
    "secondaryColor": "#2E86AB"
  },
  "kpiMetrics": ["TOTAL_SALES", "NET_PROFIT", "ROI", "AVG_TICKET"],
  "includeInsights": true,
  "charts": [
    {
      "position": 1,
      "chartType": "PARETO",
      "dataType": "PARETO_PROFIT",
      "title": "Pareto 80/20 de Rentabilidad",
      "categoryFilter": "string | null"
    }
  ]
}
```

### AnalyticsResponseDTO (FastAPI → Flutter)
```json
{
  "kpis": {
    "TOTAL_SALES": {
      "value": 7420000.0,
      "previousValue": 6500000.0,
      "deltaPercent": 14.15,
      "trend": "UP"
    },
    "NET_PROFIT": {
      "value": 2100000.0,
      "previousValue": 1850000.0,
      "deltaPercent": 13.51,
      "trend": "UP"
    }
  },
  "insights": [
    {
      "id": "insight-restock-01",
      "severity": "WARNING",
      "category": "RESTOCK",
      "title": "Riesgo de quiebre en Estante",
      "description": "A este ritmo, 'Gaseosa 1.5L' se agota en ~2 días. Tienes 24 uds en Trastienda.",
      "actionLabel": "Transferir desde Trastienda",
      "productId": "prod_123"
    }
  ],
  "charts": [
    {
      "position": 1,
      "chartType": "PARETO",
      "title": "Pareto 80/20 de Rentabilidad",
      "insightNote": "El 20% de tus productos genera el 78% de tu ganancia neta.",
      "plotlyJson": "{...Plotly figure JSON...}"
    }
  ],
  "generatedAt": "2026-11-23T13:00:00Z"
}
```

### PDFReportRequestDTO (Flutter → `POST /pdf`)
```json
{
  "businessId": "string",
  "businessName": "string",
  "logoUrl": "string | null",
  "currency": "COP",
  "dateFrom": "2026-01-01T00:00:00Z",
  "dateTo": "2026-01-31T23:59:59Z",
  "analyticsData": { "...AnalyticsResponseDTO..." }
}
```

### PDFReportResponseDTO (FastAPI → Flutter)
```
Content-Type: application/pdf
Body: Binary PDF file
Filename: dashpos_report_{businessId}_{date}.pdf
```

### NotificationPayloadDTO (FastAPI → FCM)
```json
{
  "token": "FCM_device_token_del_admin",
  "notification": {
    "title": "⚠️ Stock Crítico — DashPos",
    "body": "El producto '{productName}' llegó al límite de {threshold} unidades en Estante."
  },
  "data": {
    "type": "STOCK_ALERT",
    "productId": "string",
    "businessId": "string"
  }
}
```

---

## 4. Diagrama ERD

```mermaid
erDiagram
    BUSINESS {
        string businessId PK
        string name
        string logoUrl
        string currency
        string nit
        string adminUserId FK
        string cashierHistoryPeriod
        timestamp createdAt
    }

    USER {
        string userId PK
        string businessId FK
        string email
        string displayName
        string role
        bool isActive
        string invitationCodeId FK
        timestamp createdAt
    }

    INVITATION_CODE {
        string codeId PK
        string businessId FK
        string code
        string generatedByAdminId FK
        string usedByUserId FK
        string status
        timestamp expiresAt
    }

    CATEGORY {
        string categoryId PK
        string businessId FK
        string name
    }

    PRODUCT {
        string productId PK
        string businessId FK
        string categoryId FK
        string name
        string sku
        int stockEstante
        int stockTrastienda
        int alertThreshold
        double salePrice
        double unitCost
        int totalUnitsSold
        double totalRevenue
        bool isActive
        string deletionReason
    }

    PURCHASE_BATCH {
        string batchId PK
        string businessId FK
        string productId FK
        string providerName
        int unitsReceived
        double totalInvestment
        double unitCost
        int addedToEstante
        int addedToTrastienda
        timestamp purchasedAt
    }

    STOCK_TRANSFER {
        string transferId PK
        string businessId FK
        string productId FK
        string adminId FK
        int unitsTransferred
        timestamp transferredAt
    }

    SALE {
        string saleId PK
        string businessId FK
        string cashierId FK
        string status
        double totalAmount
        int itemCount
        timestamp confirmedAt
    }

    SALE_ITEM {
        string itemId PK
        string saleId FK
        string productId FK
        string productName
        string sku
        int quantity
        double unitPrice
        double subtotal
    }

    DASHBOARD_CONFIG {
        string configId PK
        string businessId FK
        json kpiCards
        json chartSlots
        timestamp updatedAt
    }

    BUSINESS ||--o{ USER : "tiene"
    BUSINESS ||--o{ INVITATION_CODE : "genera"
    BUSINESS ||--o{ CATEGORY : "posee"
    BUSINESS ||--o{ PRODUCT : "registra"
    BUSINESS ||--o{ SALE : "acumula"
    BUSINESS ||--|| DASHBOARD_CONFIG : "configura"
    CATEGORY ||--o{ PRODUCT : "clasifica"
    PRODUCT ||--o{ PURCHASE_BATCH : "reabastecido_via"
    PRODUCT ||--o{ STOCK_TRANSFER : "transferido_via"
    PRODUCT ||--o{ SALE_ITEM : "incluido_en"
    SALE ||--o{ SALE_ITEM : "contiene"
    USER ||--o{ SALE : "procesa"
    USER }o--o| INVITATION_CODE : "registrado_con"
```
