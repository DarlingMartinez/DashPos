# SCREEN_FLOW.md — DashPos
> **Capa 0 | Artefacto 5 de 6 | INMUTABLE**
> Última actualización: 2026-11-23 | Fase: Inception v1.0

---

## 1. Grafo de Navegación Global (Wireflow)

```mermaid
flowchart TD
    SCR00["SCR-00\nSplash Screen\n(Verificación de sesión)"]

    SCR00 -->|"No autenticado"| SCR01
    SCR00 -->|"role = ADMIN"| SCR05
    SCR00 -->|"role = CASHIER"| SCR15

    subgraph AUTH["🔐 Flujo de Autenticación"]
        SCR01["SCR-01\nBienvenida / Landing"]
        SCR02["SCR-02\nLogin\n(email + password)"]
        SCR03["SCR-03\nOnboarding\nRegistro de Negocio"]
        SCR04["SCR-04\nRegistro Cajero\n(código de invitación)"]
    end

    SCR01 -->|"Tengo cuenta"| SCR02
    SCR01 -->|"Crear negocio"| SCR03
    SCR01 -->|"Tengo código"| SCR04
    SCR02 -->|"Éxito, role=ADMIN"| SCR05
    SCR02 -->|"Éxito, role=CASHIER"| SCR15
    SCR03 -->|"Registro exitoso"| SCR05
    SCR04 -->|"Registro exitoso"| SCR15

    subgraph ADMIN["👤 Módulo Administrador"]
        direction TB

        subgraph INVENTARIO["Pantalla 1: Inventario"]
            SCR05["SCR-05\nInventario Principal\n(lista de productos + totales)"]
            SCR06["SCR-06\nFormulario Producto\n(crear / editar)"]
            SCR07["SCR-07\nDetalle de Producto\n(stats + acciones)"]
            BS01[/"BS-01\nRegistrar Lote\nde Compra\n(bottom sheet)"/]
            BS02[/"BS-02\nTransferir Stock\nTrastienda→Estante\n(bottom sheet)"/]
            DLG01[/"DLG-01\nConfirmar Eliminación\n+ Motivo\n(dialog)"/]
        end

        subgraph DASHBOARD_SCR["Pantalla 2: Dashboard"]
            SCR10["SCR-10\nDashboard Principal\n(KPIs + 3 gráficas + filtros)"]
            BS03[/"BS-03\nCrear / Editar Gráfica\n(chart builder)\n(bottom sheet)"/]
            SCR11["SCR-11\nPrevisualización PDF\n(preview + compartir)"]
        end

        subgraph SETTINGS_SCR["Ajustes (Admin)"]
            SCR13["SCR-13\nGestión de Cajeros\n(lista + generar código)"]
            SCR14["SCR-14\nConfiguracion del Negocio\n(nombre, logo, moneda)"]
        end

        SCR05 -->|"Presiona +"| SCR06
        SCR05 -->|"Toca producto"| SCR07
        SCR07 -->|"Editar"| SCR06
        SCR07 -->|"Registrar compra"| BS01
        SCR07 -->|"Mover a Estante"| BS02
        SCR07 -->|"Eliminar"| DLG01
        SCR05 -.->|"Tab: Dashboard"| SCR10
        SCR10 -->|"Presiona [+] gráfica"| BS03
        SCR10 -->|"Descargar PDF"| SCR11
        SCR05 -.->|"Tab: Ajustes"| SCR13
        SCR13 -->|"Config Negocio"| SCR14
    end

    subgraph CASHIER_MODULE["👤 Módulo Cajero"]
        SCR15["SCR-15\nPOS Principal\n(escáner + carrito)"]
        SCR16["SCR-16\nPrice Check\n(consulta de precio)"]
        SCR17["SCR-17\nResumen de Venta\n(confirmar / cancelar)"]
        SCR18["SCR-18\nTicket Digital\n(compartir)"]
        SCR19["SCR-19\nHistorial de Ventas\n(config: día/semana/mes)"]

        SCR15 -->|"Consultar Precio"| SCR16
        SCR15 -->|"Ver Carrito completo"| SCR17
        SCR17 -->|"Confirmar Venta"| SCR18
        SCR17 -->|"Cancelar"| SCR15
        SCR16 -->|"Volver"| SCR15
        SCR18 -->|"Nueva Venta"| SCR15
        SCR15 -.->|"Tab: Historial"| SCR19
    end
```

---

## 2. Tabla Maestra de Rutas (Contrato del Router)

| Screen ID | Path | Acceso | Guard | Notas |
|---|---|---|---|---|
| SCR-00 | `/splash` | Público | — | Verifica sesión y redirige |
| SCR-01 | `/welcome` | Público | — | Landing de bienvenida |
| SCR-02 | `/login` | Público | — | Email + password |
| SCR-03 | `/onboarding` | Público | — | Registro de negocio nuevo |
| SCR-04 | `/register-cashier` | Público | — | Requiere código de invitación válido |
| SCR-05 | `/admin/inventory` | Admin | `role == ADMIN` | Pantalla raíz del admin |
| SCR-06 | `/admin/product/form` | Admin | `role == ADMIN` | Params: `productId?` (null = crear) |
| SCR-07 | `/admin/product/:id` | Admin | `role == ADMIN` | Params: `productId` |
| SCR-10 | `/admin/dashboard` | Admin | `role == ADMIN` | Tab 2 del admin |
| SCR-11 | `/admin/dashboard/pdf` | Admin | `role == ADMIN` | Previsualización PDF |
| SCR-13 | `/admin/settings/cashiers` | Admin | `role == ADMIN` | Gestión de cajeros |
| SCR-14 | `/admin/settings/business` | Admin | `role == ADMIN` | Config del negocio |
| SCR-15 | `/cashier/pos` | Cajero | `role == CASHIER` | Pantalla raíz del cajero |
| SCR-16 | `/cashier/price-check` | Cajero | `role == CASHIER` | Modo solo consulta |
| SCR-17 | `/cashier/checkout` | Cajero | `role == CASHIER` | Resumen previo a confirmar |
| SCR-18 | `/cashier/ticket` | Cajero | `role == CASHIER` | Params: `saleId` |
| SCR-19 | `/cashier/history` | Cajero | `role == CASHIER` | Período configurable por admin |

> **Regla de guardia:** `go_router` debe validar `role` desde el token de Firebase Auth antes de cada navegación. Cualquier ruta del admin accedida por un cajero redirige a `/cashier/pos`.

---

## 3. Catálogo de Pantallas y Componentes

---

### SCR-05 — Inventario Principal

**Propósito:** Vista central del módulo Admin. Muestra todos los productos activos del negocio con métricas de rentabilidad.

**Componentes clave:**
- `AppBar`: título "Inventario" + botón "+" (crear producto)
- `BottomNavigationBar`: tabs [Inventario | Dashboard | Ajustes]
- `FilterBar`: dropdown de Categorías para filtrar lista
- `ProductCard` (por producto):
  - Nombre, SKU, Categoría
  - Stock Estante (con color: verde > umbral, naranja ≤ umbral, rojo = 0)
  - Stock Trastienda
  - Ganancia Potencial
  - Botones: [Editar] [Ver Detalle]
- `GlobalSummaryFooter` (sticky al fondo):
  - Total Ganancia Potencial (todo el inventario)
  - Total Inversión Real en Stock
  - Total Dinero Real Vendido

---

### SCR-10 — Dashboard Principal

**Propósito:** Centro de inteligencia del negocio (*Executive Cockpit* responsive para Web y Mobile) con Smart Insights accionables, KPIs comparativos y gráficas configurables.

**Componentes clave:**
- `FilterBar` global:
  - Presets rápidos: [Hoy] [Esta semana] [Este mes] + selector Desde / Hasta
  - Dropdown: Categoría (Todas o específica)
  - Botón Restablecer
- `SmartInsightsPanel` ("Centro de Inteligencia"):
  - Tarjetas automáticas con severidad (`INFO`, `WARNING`, `CRITICAL`, `OPPORTUNITY`) y acción contextual (ej. ir a transferir stock desde Trastienda)
- `KPIGrid`: 4 tarjetas configurables (4×1 en Web/Desktop, 2×2 en Móvil)
  - Cada KPICard: label, valor, ícono, variación `%` y tendencia (`UP`/`DOWN`/`FLAT`) vs período anterior equivalente
- `ChartSlot` × 3: gráficas interactivas configurables individualmente
  - Título de la gráfica + nota ejecutiva (`insightNote`)
  - Renderizado interactivo con Plotly (`webview_flutter` en móvil / contenedor web nativo en Flutter Web)
  - Botón ✏️ editar configuración de esa gráfica (abre BS-03)
- `FAB` (Floating Action Button): "+" → abre BS-03 para nueva gráfica
- `DownloadButton`: "Descargar Informe PDF"

---

### BS-03 — Creador de Gráfica (Bottom Sheet)

**Propósito:** Interfaz guiada por preguntas de negocio para que el admin configure gráficas avanzadas sin conocimiento técnico de BI.

**Componentes clave:**
- Selector visual "¿Qué pregunta quieres responder?":
  - 🏆 Productos más vendidos (`TOP_PRODUCTS`)
  - 📈 Tendencia de ventas en el tiempo (`SALES_OVER_TIME`)
  - 🗂️ Comparar categorías (`SALES_BY_CATEGORY`)
  - 💰 Productos más rentables (`MOST_PROFITABLE`)
  - ⚠️ Stock crítico en Estante (`CRITICAL_STOCK`)
  - 📅 Comparativo mes a mes (`MONTHLY_COMPARISON`)
  - 💧 ¿En qué se va mi dinero? Ventas → Costo → Ganancia (`PROFIT_WATERFALL`)
  - 🎯 Regla 80/20: productos que generan mayor ganancia (`PARETO_PROFIT`)
  - 🔥 Días y horas pico de demanda (`DEMAND_HEATMAP`)
  - 🧱 Mapa de capital/ganancia por categoría (`CATEGORY_TREEMAP`)
- Selector "¿Cómo mostrarlo?":
  - [📊 Barras] [📈 Línea] [🥧 Pastel] [💧 Cascada] [🎯 Pareto] [🔥 Calor] [🧱 Treemap]
- Selector de rango de fecha: [Hoy] [Esta semana] [Este mes] [Personalizado]
- Campo: Título personalizado de la gráfica
- Botón: "Guardar como favorita" / "Actualizar"

---

### SCR-15 — POS Principal (Cajero)

**Propósito:** Pantalla de trabajo principal del cajero para registrar ventas.

**Componentes clave:**
- `AppBar`: nombre del negocio + ícono perfil cajero
- `ScannerButton`: botón grande central para activar cámara de escaneo
- `CartList`: lista de ítems en el carrito actual (DRAFT)
  - Nombre, precio unitario, cantidad (+/-), subtotal
  - Swipe to delete
- `CartTotal`: total acumulado del carrito
- `ActionButtons`:
  - [Consultar Precio] → SCR-16
  - [Ver Carrito / Cobrar] → SCR-17 (habilitado solo si carrito no vacío)
- `BottomNavigationBar`: tabs [POS | Historial]

---

### SCR-16 — Price Check (Cajero)

**Propósito:** Consultar el precio de un producto sin afectar el carrito.

**Componentes clave:**
- Escáner activo (cámara)
- `ResultCard` (tras escaneo): nombre del producto + precio de venta
- Botón "Volver al POS"
- El carrito NO se modifica en ningún momento

---

### SCR-18 — Ticket Digital

**Propósito:** Resumen de la venta confirmada, compartible.

**Contenido del ticket:**
- Logo y nombre del negocio
- Fecha y hora de la venta
- ID de la venta (saleId)
- Nombre del cajero
- Lista de productos: nombre, cantidad, precio unitario, subtotal
- Total pagado
- Mensaje de agradecimiento (configurable)

**Acciones:**
- [Compartir] → Share sheet nativo (WhatsApp, email, guardar)
- [Nueva Venta] → Regresa a SCR-15 con carrito vacío

---

## 4. Matriz de 4 Estados por Pantalla

| Pantalla | Loading/Skeleton | Data/Idle | Empty State | Error/Retry |
|---|---|---|---|---|
| SCR-05 Inventario | Skeleton de tarjetas de productos | Lista de productos cargada | "Aún no tienes productos. Presiona + para agregar el primero." | "Error al cargar inventario. [Reintentar]" |
| SCR-10 Dashboard | Skeleton de KPI cards + áreas de gráficas | KPIs y gráficas renderizadas | "Configura tus primeras gráficas con el botón +" | "Error al generar el dashboard. [Reintentar]" |
| SCR-15 POS | — | Escáner listo, carrito vacío o con ítems | Carrito vacío: "Escanea un producto para comenzar" | "Error de conexión. Los datos pueden estar desactualizados." |
| SCR-19 Historial | Skeleton de lista de ventas | Lista de ventas del período | "No hay ventas en este período." | "Error al cargar historial. [Reintentar]" |
| SCR-13 Cajeros | Skeleton de lista | Lista de cajeros activos | "No hay cajeros registrados. Genera un código de invitación." | "Error al cargar cajeros. [Reintentar]" |

---

## 5. Paleta de Colores: Base Empresarial y Soporte de Marca del Negocio

> **R-22:** Los dashboards, gráficas de Plotly y reportes PDF soportan personalización de marca. Cada negocio puede definir sus colores institucionales en la configuración (`primaryColor`, `secondaryColor`). Si no se configuran, se aplica la **paleta empresarial estándar** por defecto.

### Paleta Empresarial Estándar (Por Defecto)

| Token | Uso | Hex |
|---|---|---|
| `color.primary` | Acciones primarias, KPI positivo | `#1E3A5F` (Azul marino profundo) |
| `color.secondary` | Acciones secundarias, acentos | `#2E86AB` (Azul corporativo) |
| `color.accent` | Highlights, ROI positivo | `#17A589` (Verde esmeralda) |
| `color.warning` | Stock cerca del umbral | `#F39C12` (Naranja ámbar) |
| `color.danger` | Stock en 0, errores | `#C0392B` (Rojo corporativo) |
| `color.neutral` | Fondos, separadores | `#F4F6F8` |
| `color.textPrimary` | Textos principales | `#1A1A2E` |
| `color.textSecondary` | Textos secundarios, labels | `#6C7A89` |

### Integración de Colores de Marca del Negocio (*Business Branding*)
- **`brandPrimaryColor` (opcional en Business):** Reemplaza a `color.primary` en barras principales, encabezados del PDF y KPI cards destacados.
- **`brandSecondaryColor` (opcional en Business):** Reemplaza a `color.secondary` para series secundarias en gráficas comparativas.
- **Invariantes funcionales:** Los colores de estado operativo (`color.danger` para stock 0 y `color.warning` para stock crítico) son fijos y universales para garantizar la usabilidad y no confundir las alertas visuales.
