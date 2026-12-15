# DOMAIN_LOGIC.md — DashPos
> **Capa 0 | Artefacto 2 de 6 | INMUTABLE**
> Última actualización: 2026-11-23 | Fase: Inception v1.0

---

## 1. Glosario del Dominio (Ubiquitous Language)

| Término | Definición |
|---|---|
| **Business (Negocio)** | Entidad raíz multi-tenant. Todo dato del sistema pertenece a un único Business |
| **Estante** | Zona de venta visible. Es el stock directamente disponible para el POS |
| **Trastienda** | Zona de almacenamiento (bodega). Stock de reserva, no disponible para venta directa |
| **Lote de Compra** | Registro de una compra a proveedor: `unidades_recibidas` + `inversión_total` |
| **Costo Unitario** | `inversión_total_lote / unidades_del_lote`. Se calcula del último lote registrado |
| **Ganancia Potencial** | `(precio_venta - costo_unitario) × stock_total`. Lo que se ganaría si se vende todo |
| **Inversión Real en Stock** | `costo_unitario × stock_total`. Lo invertido actualmente en stock vivo |
| **Dinero Real Vendido** | Suma acumulada de todas las ventas `CONFIRMED` del negocio |
| **Ganancia Real** | `dinero_real_vendido - (costo_unitario × unidades_vendidas_totales)` |
| **SKU** | Código identificador único de producto (código de barras EAN/QR o código manual) |
| **Umbral de Alerta** | Stock mínimo en Estante definido por el admin. Al alcanzarlo, dispara notificación FCM |
| **Ticket Digital** | Resumen de una venta CONFIRMED, compartible (imagen/PDF) desde el POS |
| **Código de Invitación** | Token alfanumérico de 8 caracteres generado por el admin para vincular cajeros |
| **Transferencia Interna** | Movimiento de unidades de Trastienda → Estante, registrado en el sistema |
| **Dashboard Config** | Configuración persistida de los 4 KPI cards y 3 chart slots del admin |

---

## 2. Reglas de Negocio Inmutables

### 📦 Inventario y Stock

| ID | Regla |
|---|---|
| **R-01** | El POS descuenta stock únicamente del `stock_estante`. Nunca del `stock_trastienda` directamente. |
| **R-02** | Una `TransferenciaInterna` no puede exceder el `stock_trastienda` disponible en ese momento. |
| **R-03** | Cuando `stock_estante <= umbral_alerta`, el sistema dispara automáticamente una push notification FCM al admin. La alerta se envía una sola vez por cruce de umbral (no en cada venta). |
| **R-04** | Un producto con `stock_estante = 0` se muestra en color rojo en la pantalla de inventario. |
| **R-05** | La eliminación de un producto es un **soft delete** (campo `isActive = false`). El motivo de eliminación (`deletionReason`) es **opcional**; si el administrador no ingresa una observación, el sistema asignará por defecto `"No registra"`. Los datos históricos del producto (ventas pasadas) se conservan intactos. |
| **R-06** | El `costo_unitario` de un producto se actualiza con cada nuevo `LoteDeCompra`: `costo_unitario = inversión_total_lote / unidades_del_lote`. |

### 💰 Rentabilidad y Cálculos

| ID | Regla |
|---|---|
| **R-07** | `ganancia_potencial_producto = (precio_venta - costo_unitario) × (stock_estante + stock_trastienda)` |
| **R-08** | `inversión_real_en_stock = costo_unitario × (stock_estante + stock_trastienda)` |
| **R-09** | `ganancia_real_producto = (precio_venta × unidades_vendidas) - (costo_unitario × unidades_vendidas)` |
| **R-10** | Los **totales globales del negocio** son la suma de todos los productos con `isActive = true`. |
| **R-11** | El `dinero_real_vendido` global es la suma de `totalAmount` de todas las ventas con `status = CONFIRMED`. |

### 🛒 Ventas (POS)

| ID | Regla |
|---|---|
| **R-12** | Si `stock_estante = 0` al escanear un producto, el sistema emite una **advertencia** visual pero NO bloquea la adición al carrito. El cajero decide si procede. |
| **R-13** | Una venta en estado `DRAFT` puede ser cancelada por el cajero en cualquier momento. No descuenta stock. |
| **R-14** | Una venta `CONFIRMED` descuenta inmediatamente el `stock_estante` de cada producto incluido. No puede revertirse desde el POS (solo admin puede gestionar esto). |
| **R-15** | El ticket digital se genera únicamente para ventas con `status = CONFIRMED`. |
| **R-16** | El cajero puede modificar la cantidad de cualquier ítem en el carrito (`DRAFT`) antes de confirmar. |

### 🔐 Acceso y Seguridad

| ID | Regla |
|---|---|
| **R-17** | Un cajero solo accede a los datos del `businessId` al que fue vinculado mediante su código de invitación. |
| **R-18** | Los códigos de invitación tienen un TTL de **7 días**. Tras ese período pasan a estado `EXPIRED` y no pueden usarse. |
| **R-19** | El admin configura el período de historial visible para los cajeros: `DAY`, `WEEK` o `MONTH`. Esta configuración aplica a todos los cajeros del negocio. |
| **R-20** | Ningún cajero puede acceder al módulo de Administración (inventario, dashboards, configuración, gestión de cajeros). |

### 📊 Dashboards

| ID | Regla |
|---|---|
| **R-21** | El PDF de reporte **siempre** incluye: logo del negocio + fecha del reporte. El contenido adicional (KPIs comparativos, Smart Insights + gráficas) refleja la configuración guardada del admin. |
| **R-22** | Los dashboards y reportes admiten **personalización de marca empresarial**: usan la paleta base corporativa y permiten incorporar los colores propios del negocio (`primaryColor`, `secondaryColor`) si el administrador los configuró. Los colores de estado crítico (rojo/amarillo) permanecen fijos. |
| **R-23** | El admin puede configurar hasta **4 KPI Cards** (con variación porcentual vs. período anterior equivalente) y **3 Chart Slots**, acompañados de un panel automático de **Smart Insights** generados con Pandas. |
| **R-24** | Los **Smart Insights** se calculan de forma determinista en FastAPI/Pandas sobre los datos del negocio (riesgo de quiebre en Estante con sugerencia de traspaso desde Trastienda, análisis Pareto 80/20, detección de capital inmovilizado sin rotación y franjas horarias pico). |

---

## 3. Máquinas de Estado

### Estado del Stock de Producto

```mermaid
stateDiagram-v2
    [*] --> NORMAL : Producto creado\nstock_estante > umbral_alerta

    NORMAL --> CRITICAL : stock_estante <= umbral_alerta\n[Dispara notificación FCM]
    CRITICAL --> NORMAL : stock_estante > umbral_alerta\n(por Transferencia Interna o Restock)
    CRITICAL --> OUT_OF_STOCK : stock_estante = 0\n[Producto en rojo en inventario]
    OUT_OF_STOCK --> CRITICAL : 0 < stock_estante <= umbral\n(Transferencia Interna)
    OUT_OF_STOCK --> NORMAL : stock_estante > umbral\n(Transferencia Interna o Restock)
    NORMAL --> DISCONTINUED : Admin elimina producto\n[deletionReason opcional (default: "No registra")]
    CRITICAL --> DISCONTINUED : Admin elimina producto\n[deletionReason opcional (default: "No registra")]
    OUT_OF_STOCK --> DISCONTINUED : Admin elimina producto\n[deletionReason opcional (default: "No registra")]
    DISCONTINUED --> [*]
```

### Estado de una Venta

```mermaid
stateDiagram-v2
    [*] --> DRAFT : Cajero inicia carrito\n(escanea primer producto)

    DRAFT --> DRAFT : Cajero agrega / edita\ncantidades de ítems
    DRAFT --> CANCELLED : Cajero presiona Cancelar\n[No descuenta stock]
    DRAFT --> CONFIRMED : Cajero confirma venta\n[Descuenta stock_estante]\n[Genera Ticket Digital]

    CONFIRMED --> [*] : Ticket compartible disponible
    CANCELLED --> [*]
```

### Estado de un Cajero

```mermaid
stateDiagram-v2
    [*] --> PENDING : Admin genera código de invitación\n(TTL 7 días)

    PENDING --> ACTIVE : Cajero se registra\ncon el código válido
    PENDING --> EXPIRED : Código no usado en 7 días
    ACTIVE --> INACTIVE : Admin desactiva cajero
    INACTIVE --> ACTIVE : Admin reactiva cajero
    EXPIRED --> [*]
```

### Estado de un Código de Invitación

```mermaid
stateDiagram-v2
    [*] --> PENDING : Admin genera código

    PENDING --> USED : Cajero se registra con él
    PENDING --> EXPIRED : TTL de 7 días alcanzado
    USED --> [*]
    EXPIRED --> [*]
```
