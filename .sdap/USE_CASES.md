# USE_CASES.md — DashPos
> **Capa 0 | Artefacto 4 de 6 | INMUTABLE**
> Última actualización: 2026-11-23 | Fase: Inception v1.0

---

## 1. Diagrama de Actores y Casos de Uso

```mermaid
flowchart LR
    Admin(["👤 Administrador"])
    Cashier(["👤 Cajero"])
    System(["⚙️ Sistema\nDashPos"])
    FastAPI(["🐍 FastAPI\nService"])
    FCM(["🔔 FCM"])

    subgraph AUTH ["Módulo: Autenticación"]
        CU01["CU-01\nRegistrar Negocio\n(Onboarding)"]
        CU02["CU-02\nIniciar Sesión"]
        CU03["CU-03\nGenerar Código\nde Invitación"]
        CU04["CU-04\nRegistrarse como\nCajero (con código)"]
    end

    subgraph INVENTORY ["Módulo: Inventario (Admin)"]
        CU05["CU-05\nCrear Producto"]
        CU06["CU-06\nEditar Producto"]
        CU07["CU-07\nEliminar Producto"]
        CU08["CU-08\nRegistrar Lote\nde Compra"]
        CU09["CU-09\nTransferir Stock\nTrastienda → Estante"]
        CU10["CU-10\nVer Inventario\ny Rentabilidad"]
    end

    subgraph POS ["Módulo: POS (Cajero)"]
        CU11["CU-11\nEscanear Producto\n(añadir al carrito)"]
        CU12["CU-12\nModificar Carrito"]
        CU13["CU-13\nConsultar Precio\n(Price Check)"]
        CU14["CU-14\nConfirmar Venta"]
        CU15["CU-15\nCancelar Venta"]
        CU16["CU-16\nCompartir Ticket\nDigital"]
        CU17["CU-17\nVer Historial\nde Ventas"]
    end

    subgraph DASHBOARD ["Módulo: Dashboard (Admin)"]
        CU18["CU-18\nVer Dashboard\nPrincipal"]
        CU19["CU-19\nConfigurar KPIs\ny Gráficas"]
        CU20["CU-20\nCrear Gráfica\nPersonalizada"]
        CU21["CU-21\nDescargar Informe\nPDF"]
    end

    subgraph SYSTEM_AUTO ["Sistema Automático"]
        CU22["CU-22\nEnviar Alerta de\nStock Crítico"]
    end

    Admin --> CU01
    Admin --> CU02
    Admin --> CU03
    Admin --> CU05
    Admin --> CU06
    Admin --> CU07
    Admin --> CU08
    Admin --> CU09
    Admin --> CU10
    Admin --> CU18
    Admin --> CU19
    Admin --> CU20
    Admin --> CU21

    Cashier --> CU02
    Cashier --> CU04
    Cashier --> CU11
    Cashier --> CU12
    Cashier --> CU13
    Cashier --> CU14
    Cashier --> CU15
    Cashier --> CU16
    Cashier --> CU17

    System --> CU22
    CU22 --> FCM
    CU21 --> FastAPI
    CU18 --> FastAPI
```

---

## 2. Catálogo Formal de Casos de Uso

---

### CU-01 — Registrar Negocio (Onboarding)

| Campo | Detalle |
|---|---|
| **Actor Principal** | Administrador (nuevo usuario) |
| **Precondiciones** | El usuario no tiene cuenta en DashPos |
| **Trigger** | Usuario presiona "Crear mi negocio" en la pantalla de bienvenida |
| **Flujo Principal** | 1. Sistema muestra formulario de registro. 2. Admin ingresa: nombre del negocio, correo, contraseña, moneda (default COP), NIT (opcional), logo (opcional), y opcionalmente sus colores de marca empresarial (`primaryColor`, `secondaryColor`). Si no ingresa colores, se asignan los valores por defecto del design system corporativo. 3. Sistema crea cuenta en Firebase Auth. 4. Sistema crea documento `Business` en Firestore con `adminUserId` y configuración de branding. 5. Sistema crea documento `User` con `role = ADMIN`. 6. Sistema redirige a SCR-05 (Inventario). |
| **Flujos Alternos** | 2a. Correo ya registrado → error "Este correo ya tiene una cuenta". |
| **Postcondiciones** | Business y User creados. Admin autenticado en la app. |
| **Reglas Vinculadas** | DA-01 (multi-tenant), R-17 |

---

### CU-02 — Iniciar Sesión

| Campo | Detalle |
|---|---|
| **Actor Principal** | Administrador / Cajero |
| **Precondiciones** | El usuario ya tiene cuenta registrada |
| **Trigger** | Usuario ingresa correo + contraseña y presiona "Ingresar" |
| **Flujo Principal** | 1. Sistema autentica con Firebase Auth. 2. Sistema recupera documento `User` para obtener `role` y `businessId`. 3. Si `role = ADMIN` → redirige a SCR-05 (Inventario). 4. Si `role = CASHIER` → redirige a SCR-15 (POS). |
| **Flujos Alternos** | 1a. Credenciales inválidas → error "Correo o contraseña incorrectos". 1b. Usuario `isActive = false` → error "Tu cuenta ha sido desactivada. Contacta al administrador". |
| **Postcondiciones** | Usuario autenticado y redirigido según su rol. |
| **Reglas Vinculadas** | R-20 |

---

### CU-03 — Generar Código de Invitación

| Campo | Detalle |
|---|---|
| **Actor Principal** | Administrador |
| **Precondiciones** | Admin autenticado |
| **Trigger** | Admin presiona "Añadir Cajero" en SCR-13 (Gestión de Cajeros) |
| **Flujo Principal** | 1. Sistema genera código alfanumérico de 8 caracteres único. 2. Sistema crea documento `InvitationCode` con `status = PENDING` y TTL de 7 días. 3. Sistema muestra el código al admin para compartirlo con el cajero. |
| **Postcondiciones** | Código creado con estado PENDING. Admin puede copiarlo/compartirlo. |
| **Reglas Vinculadas** | R-18 |

---

### CU-04 — Registrarse como Cajero

| Campo | Detalle |
|---|---|
| **Actor Principal** | Cajero (nuevo usuario) |
| **Precondiciones** | Cajero posee un código de invitación válido (`status = PENDING`, no expirado) |
| **Trigger** | Cajero presiona "Tengo un código de invitación" en la pantalla de bienvenida |
| **Flujo Principal** | 1. Sistema solicita el código de 8 caracteres. 2. Sistema valida el código contra Firestore: busca `InvitationCode` con `code = input` y `status = PENDING` y `expiresAt > now`. 3. Sistema solicita nombre, correo y contraseña. 4. Sistema crea cuenta en Firebase Auth. 5. Sistema crea `User` con `role = CASHIER` y `businessId` del código. 6. Sistema actualiza `InvitationCode.status = USED`. 7. Sistema redirige a SCR-15 (POS). |
| **Flujos Alternos** | 2a. Código no encontrado → "Código inválido". 2b. Código expirado → "Este código ha vencido. Solicita uno nuevo al administrador". |
| **Postcondiciones** | Cajero activo vinculado al negocio. |
| **Reglas Vinculadas** | R-17, R-18 |

---

### CU-05 — Crear Producto

| Campo | Detalle |
|---|---|
| **Actor Principal** | Administrador |
| **Precondiciones** | Admin autenticado. Al menos una categoría creada. |
| **Trigger** | Admin presiona "+" en SCR-05 (Inventario) |
| **Flujo Principal** | 1. Sistema abre SCR-06 (Formulario de Producto). 2. Admin ingresa: nombre, SKU (manual o por cámara), categoría, stock inicial Estante, stock inicial Trastienda, umbral de alerta, precio de venta, lote inicial (proveedor opcional, unidades, inversión total). 3. Sistema calcula `unitCost = inversión / unidades`. 4. Sistema crea documento `Product` y el `PurchaseBatch` inicial. 5. Sistema redirige a SCR-05. |
| **Flujos Alternos** | 2a. SKU ya existe en el negocio → error "Ya existe un producto con este SKU". |
| **Postcondiciones** | Producto activo en inventario. PurchaseBatch registrado. |
| **Reglas Vinculadas** | R-06, R-03 |

---

### CU-06 — Editar Producto

| Campo | Detalle |
|---|---|
| **Actor Principal** | Administrador |
| **Precondiciones** | Producto existe y `isActive = true` |
| **Trigger** | Admin presiona icono de editar en la tarjeta del producto en SCR-05 |
| **Flujo Principal** | 1. Sistema abre SCR-06 con datos actuales pre-cargados. 2. Admin modifica los campos deseados (nombre, categoría, umbral de alerta, precio de venta). 3. Admin guarda cambios. 4. Sistema actualiza `Product.updatedAt`. |
| **Restricciones** | El SKU no es editable una vez creado. El unitCost solo se actualiza mediante un nuevo `PurchaseBatch` (CU-08). |
| **Postcondiciones** | Producto actualizado en Firestore. |
| **Reglas Vinculadas** | R-06 |

---

### CU-07 — Eliminar Producto

| Campo | Detalle |
|---|---|
| **Actor Principal** | Administrador |
| **Precondiciones** | Producto existe y `isActive = true` |
| **Trigger** | Admin presiona icono de eliminar en SCR-05 y confirma |
| **Flujo Principal** | 1. Sistema muestra diálogo de confirmación con campo de texto opcional "Motivo de eliminación" (placeholder o sugerencia: "¿Por qué lo eliminas?"). 2. Admin puede escribir el motivo o dejarlo en blanco y presiona "Eliminar". 3. Sistema actualiza `Product.isActive = false`, `deletionReason = texto ingresado || "No registra"`, `deletedAt = now`. 4. Producto desaparece del inventario activo. |
| **Flujos Alternos** | — |
| **Postcondiciones** | Producto soft-deleted. Historial de ventas preservado. |
| **Reglas Vinculadas** | R-05 |

---

### CU-08 — Registrar Lote de Compra (Reabastecimiento)

| Campo | Detalle |
|---|---|
| **Actor Principal** | Administrador |
| **Precondiciones** | Producto existe y `isActive = true` |
| **Trigger** | Admin presiona "Registrar compra" en la pantalla de detalle del producto |
| **Flujo Principal** | 1. Sistema abre bottom sheet de registro de lote. 2. Admin ingresa: nombre del proveedor (opcional), total de unidades recibidas, inversión total pagada, cuántas unidades van al Estante y cuántas a Trastienda. 3. Sistema valida: `addedToEstante + addedToTrastienda = unitsReceived`. 4. Sistema crea `PurchaseBatch`. 5. Sistema actualiza `Product.stockEstante += addedToEstante`, `Product.stockTrastienda += addedToTrastienda`, `Product.unitCost = totalInvestment / unitsReceived`. |
| **Flujos Alternos** | 3a. La distribución no suma al total → error de validación en campo. |
| **Postcondiciones** | Stock actualizado. unitCost recalculado. PurchaseBatch registrado en historial. |
| **Reglas Vinculadas** | R-06, R-01, R-02 |

---

### CU-09 — Transferir Stock (Trastienda → Estante)

| Campo | Detalle |
|---|---|
| **Actor Principal** | Administrador |
| **Precondiciones** | `Product.stockTrastienda > 0` |
| **Trigger** | Admin presiona "Mover a Estante" en la pantalla de detalle del producto |
| **Flujo Principal** | 1. Sistema muestra bottom sheet con `stockTrastienda` disponible. 2. Admin ingresa número de unidades a transferir. 3. Sistema valida: `unidades <= stockTrastienda`. 4. Sistema crea `StockTransfer`. 5. Sistema actualiza `Product.stockTrastienda -= unidades` y `Product.stockEstante += unidades`. |
| **Flujos Alternos** | 3a. Unidades > stockTrastienda → error "No hay suficiente stock en Trastienda". |
| **Postcondiciones** | Stock redistribuido. StockTransfer registrado. |
| **Reglas Vinculadas** | R-02 |

---

### CU-10 — Ver Inventario y Rentabilidad

| Campo | Detalle |
|---|---|
| **Actor Principal** | Administrador |
| **Precondiciones** | Admin autenticado |
| **Trigger** | Admin navega a SCR-05 |
| **Flujo Principal** | 1. Sistema carga todos los productos con `isActive = true` del `businessId`. 2. Lista se muestra ordenada por categoría. Productos con `stock_estante = 0` aparecen en rojo. 3. Cada tarjeta muestra: nombre, SKU, categoría, stockEstante, stockTrastienda, gananciasPotencial, inversión real. 4. Footer global muestra: total ganancia potencial de todo el inventario, total inversión, total dinero real vendido. |
| **Postcondiciones** | Admin tiene visión completa del estado financiero del inventario. |
| **Reglas Vinculadas** | R-04, R-07, R-08, R-09, R-10, R-11 |

---

### CU-11 — Escanear Producto (añadir al carrito)

| Campo | Detalle |
|---|---|
| **Actor Principal** | Cajero |
| **Precondiciones** | Cajero autenticado. App en SCR-15 (POS). |
| **Trigger** | Cajero presiona el botón de escaneo y apunta la cámara al código de barras / QR |
| **Flujo Principal** | 1. `mobile_scanner` decodifica el SKU. 2. Sistema busca `Product` con `sku = decoded` en el `businessId` del cajero. 3. Si el producto ya está en el carrito → incrementa cantidad en 1. 4. Si es producto nuevo → lo añade al carrito con cantidad = 1. 5. Sistema muestra nombre, precio y subtotal actualizado. |
| **Flujos Alternos** | 2a. SKU no encontrado → toast "Producto no encontrado en el sistema". 2b. `stock_estante = 0` → diálogo de advertencia "Stock en 0. ¿Deseas añadirlo igual?" con opciones [Añadir / Cancelar]. |
| **Postcondiciones** | Ítem añadido al carrito (venta en estado DRAFT). |
| **Reglas Vinculadas** | R-12, R-16 |

---

### CU-12 — Modificar Carrito

| Campo | Detalle |
|---|---|
| **Actor Principal** | Cajero |
| **Precondiciones** | Venta en estado `DRAFT` con al menos un ítem |
| **Trigger** | Cajero toca las flechas +/- de un ítem o lo desliza para eliminarlo |
| **Flujo Principal** | 1. Cajero modifica cantidad de un ítem (o lo elimina con cantidad = 0). 2. Sistema recalcula subtotal del ítem y total del carrito en tiempo real. |
| **Postcondiciones** | Carrito actualizado. Total recalculado. |
| **Reglas Vinculadas** | R-16 |

---

### CU-13 — Consultar Precio (Price Check)

| Campo | Detalle |
|---|---|
| **Actor Principal** | Cajero |
| **Precondiciones** | Cajero autenticado |
| **Trigger** | Cajero presiona botón "Consultar Precio" en SCR-15 |
| **Flujo Principal** | 1. Sistema activa el escáner en modo Price Check. 2. Cajero escanea el SKU del producto. 3. Sistema muestra: nombre del producto y precio de venta. 4. No se modifica el carrito ni se registra ninguna transacción. |
| **Postcondiciones** | Precio consultado. Carrito sin cambios. |

---

### CU-14 — Confirmar Venta

| Campo | Detalle |
|---|---|
| **Actor Principal** | Cajero |
| **Precondiciones** | Venta en estado `DRAFT` con al menos un ítem |
| **Trigger** | Cajero presiona "Confirmar Venta" en SCR-17 |
| **Flujo Principal** | 1. Sistema muestra resumen de la venta (ítems, cantidades, total). 2. Cajero confirma. 3. Sistema crea/actualiza `Sale` con `status = CONFIRMED` y `confirmedAt = now`. 4. Sistema descuenta `stockEstante` de cada producto vendido. 5. Sistema actualiza `Product.totalUnitsSold` y `Product.totalRevenue`. 6. Sistema verifica si algún producto cruzó el `alertThreshold` → llama a FastAPI para disparar FCM si aplica. 7. Sistema genera ticket digital (SCR-18). |
| **Postcondiciones** | Venta CONFIRMED. Stock descontado. Ticket disponible. FCM disparado si corresponde. |
| **Reglas Vinculadas** | R-01, R-13, R-14, R-15, R-03 |

---

### CU-15 — Cancelar Venta

| Campo | Detalle |
|---|---|
| **Actor Principal** | Cajero |
| **Precondiciones** | Venta en estado `DRAFT` |
| **Trigger** | Cajero presiona "Cancelar Venta" |
| **Flujo Principal** | 1. Sistema muestra diálogo de confirmación. 2. Cajero confirma. 3. Sistema marca `Sale.status = CANCELLED`. 4. No se modifica ningún stock. |
| **Postcondiciones** | Venta CANCELLED. Carrito vaciado. |
| **Reglas Vinculadas** | R-13 |

---

### CU-18 — Ver Dashboard Principal

| Campo | Detalle |
|---|---|
| **Actor Principal** | Administrador |
| **Precondiciones** | Admin autenticado. `DashboardConfig` existe. |
| **Trigger** | Admin navega a SCR-10 |
| **Flujo Principal** | 1. Sistema carga `DashboardConfig` del negocio. 2. Flutter envía `AnalyticsRequestDTO` (incluyendo colores de marca del negocio) a `POST /analytics` con la configuración guardada y filtros actuales. 3. FastAPI calcula KPIs comparativos vs. período anterior, genera `Smart Insights` deterministas con Pandas y construye las gráficas Plotly (Barras, Línea, Pastel, Cascada, Pareto, Heatmap, Treemap). 4. Flutter renderiza el panel de Smart Insights, las 4 KPI Cards comparativas y las 3 gráficas interactivas en layout responsive Web/Mobile. |
| **Postcondiciones** | Dashboard ejecutivo visible con insights accionables y datos actualizados. |
| **Reglas Vinculadas** | R-21, R-22, R-23, R-24 |

---

### CU-21 — Descargar Informe PDF

| Campo | Detalle |
|---|---|
| **Actor Principal** | Administrador |
| **Precondiciones** | Dashboard cargado con datos |
| **Trigger** | Admin presiona "Descargar PDF" en SCR-10 |
| **Flujo Principal** | 1. Flutter envía `PDFReportRequestDTO` a `POST /pdf` con logo, nombre del negocio, fecha y los datos de analytics (KPIs comparativos, Smart Insights y gráficas). 2. FastAPI genera PDF ejecutivo con reportlab: membrete con logo y fecha, resumen de Smart Insights, tabla comparativa de KPIs (Δ%) y gráficas Plotly en alta resolución. 3. Flutter recibe el PDF binario. 4. Sistema abre diálogo de compartir nativo del OS (o descarga directa en Web). |
| **Postcondiciones** | PDF ejecutivo generado y disponible para compartir/descargar. |
| **Reglas Vinculadas** | R-21, R-22, R-24 |

---

### CU-22 — Enviar Alerta de Stock Crítico (Automático)

| Campo | Detalle |
|---|---|
| **Actor Principal** | Sistema (trigger automático post-venta) |
| **Precondiciones** | Venta CONFIRMED. `stockEstante <= alertThreshold`. |
| **Trigger** | Invocado internamente al finalizar CU-14 |
| **Flujo Principal** | 1. Sistema identifica productos cuyo `stockEstante` cruzó el `alertThreshold` en esta venta. 2. Sistema llama a FastAPI con la lista de productos afectados. 3. FastAPI recupera el token FCM del admin desde Firestore. 4. FastAPI envía push notification via FCM al dispositivo del admin. |
| **Postcondiciones** | Admin recibe notificación push con nombre del producto y stock actual. |
| **Reglas Vinculadas** | R-03 |
