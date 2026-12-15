# INTERFACE_FLOW.md — DashPos
> **Capa 0 | Artefacto 6 de 6 | INMUTABLE**
> Última actualización: 2026-11-23 | Fase: Inception v1.0

---

## Tabla de Delimitación de Alcance

| Flujo | Módulo Flutter | Endpoint FastAPI | Prohibido tocar |
|---|---|---|---|
| IF-01 Confirmar Venta | `pos` | — | `inventory`, `dashboard`, `auth` |
| IF-02 Alerta Stock Crítico | `pos` → Sistema | `POST /notify-stock` | Lógica de ventas, cálculos de dashboard |
| IF-03 Registrar Lote de Compra | `inventory` | — | `pos`, `dashboard` |
| IF-04 Generar Dashboard | `dashboard` | `POST /analytics` | `pos`, `inventory`, `auth` |
| IF-05 Descargar PDF | `dashboard` | `POST /pdf` | `pos`, `inventory` |
| IF-06 Registro Cajero con Código | `auth` | — | `pos`, `inventory`, `dashboard` |

---

## IF-01 — Confirmar Venta (POS)

**Caso de Uso:** CU-14 | **Pantalla:** SCR-15 → SCR-17 → SCR-18

```mermaid
sequenceDiagram
    autonumber
    actor C as Cajero
    participant UI as Flutter POS UI
    participant Bloc as SaleBloc
    participant Repo as SaleRepository
    participant FS as Firestore
    participant Notify as NotificationTrigger

    C->>UI: Presiona "Cobrar" en SCR-17
    UI->>Bloc: SaleConfirmEvent(cartItems)
    Bloc->>Bloc: Valida carrito no vacío
    Bloc->>Repo: confirmSale(saleData)
    
    Repo->>FS: Transacción atómica:
    Note over Repo,FS: 1. Sale.status = CONFIRMED\n2. Sale.confirmedAt = now\n3. Para cada SaleItem:\n   - Crea SaleItem document\n   - Product.stockEstante -= quantity\n   - Product.totalUnitsSold += quantity\n   - Product.totalRevenue += subtotal
    
    FS-->>Repo: Transacción exitosa
    Repo-->>Bloc: Sale confirmada (saleId)
    
    Bloc->>Notify: checkStockAlerts(updatedProducts)
    Note over Bloc,Notify: Verifica si algún producto\ncruzó su alertThreshold
    
    Notify-->>Bloc: Lista de productos críticos
    
    alt Hay productos críticos
        Bloc->>FS: Lee FCM token del admin
        FS-->>Bloc: adminFcmToken
        Bloc->>Repo: triggerStockAlerts(products, adminFcmToken)
        Note over Bloc,Repo: Llama a FastAPI /notify-stock\nasíncronamente (no bloquea UI)
    end
    
    Bloc-->>UI: SaleConfirmedState(saleId)
    UI->>C: Navega a SCR-18 (Ticket Digital)
```

---

## IF-02 — Envío de Alerta de Stock Crítico (Sistema → FCM)

**Caso de Uso:** CU-22 | **Trigger:** Post-confirmación de venta

```mermaid
sequenceDiagram
    autonumber
    participant Flutter as Flutter App
    participant FastAPI as FastAPI Service\n(Cloud Run)
    participant FS as Firestore\n(firebase-admin)
    participant FCM as Firebase Cloud\nMessaging

    Flutter->>FastAPI: POST /notify-stock\n{businessId, products: [{productId, name, stockEstante, threshold}]}
    
    FastAPI->>FS: Lee User donde role=ADMIN y businessId=X
    FS-->>FastAPI: adminUser {fcmToken}
    
    loop Para cada producto crítico
        FastAPI->>FCM: messages.send({token: fcmToken,\nnotification: {title, body},\ndata: {type, productId, businessId}})
        FCM-->>FastAPI: messageId (éxito)
    end
    
    FastAPI-->>Flutter: 200 OK {notificationsSent: n}
    Note over Flutter: Respuesta asíncrona\nno bloquea la UI del cajero
```

---

## IF-03 — Registrar Lote de Compra (Reabastecimiento)

**Caso de Uso:** CU-08 | **Pantalla:** SCR-07 → BS-01

```mermaid
sequenceDiagram
    autonumber
    actor A as Administrador
    participant UI as Flutter Inventory UI
    participant Bloc as InventoryBloc
    participant Repo as InventoryRepository
    participant FS as Firestore

    A->>UI: Completa BS-01 y presiona "Guardar"
    UI->>Bloc: RegisterBatchEvent(productId, providerName?, unitsReceived,\ntotalInvestment, addedToEstante, addedToTrastienda)
    
    Bloc->>Bloc: Valida: addedToEstante + addedToTrastienda == unitsReceived
    
    alt Validación falla
        Bloc-->>UI: ValidationErrorState("La distribución no suma al total")
        UI->>A: Muestra error en campo
    else Validación exitosa
        Bloc->>Repo: registerPurchaseBatch(batchData)
        
        Repo->>FS: Transacción atómica:
        Note over Repo,FS: 1. Crea PurchaseBatch\n2. Product.stockEstante += addedToEstante\n3. Product.stockTrastienda += addedToTrastienda\n4. Product.unitCost = totalInvestment/unitsReceived\n5. Product.updatedAt = now
        
        FS-->>Repo: Transacción exitosa
        Repo-->>Bloc: BatchRegistered(updatedProduct)
        Bloc-->>UI: BatchSuccessState
        UI->>A: Cierra BS-01, actualiza SCR-07 con nuevo stock
    end
```

---

## IF-04 — Generar Dashboard (Carga de Pantalla)

**Caso de Uso:** CU-18 | **Pantalla:** SCR-10

```mermaid
sequenceDiagram
    autonumber
    actor A as Administrador
    participant UI as Flutter Dashboard UI
    participant Bloc as DashboardBloc
    participant FRepo as FirestoreRepo
    participant API as FastAPI /analytics
    participant PY as Python\n(pandas + plotly)

    A->>UI: Navega a SCR-10 (tab Dashboard)
    UI->>Bloc: LoadDashboardEvent(businessId)
    
    Bloc->>FRepo: getDashboardConfig(businessId)
    FRepo-->>Bloc: DashboardConfig {kpiCards, chartSlots}
    
    Bloc->>UI: ShowSkeletonState (mientras carga datos)
    UI->>A: Muestra skeleton de KPIs y gráficas
    
    Bloc->>API: POST /analytics {businessId, dateFrom, dateTo,\ncategoryId, branding, kpiMetrics, includeInsights, charts[]}
    
    API->>PY: analytics_service.compute(request)
    Note over PY: 1. Lee Firestore via firebase-admin\n2. Filtra sales período actual y anterior\n3. pandas: calcula KPIs + deltaPercent + Smart Insights\n4. plotly: genera JSON de cada gráfica avanzada\n   (Bar/Line/Pie/Waterfall/Pareto/Heatmap/Treemap)\n   con paleta empresarial
    PY-->>API: AnalyticsResult
    
    API-->>Bloc: 200 AnalyticsResponseDTO {kpis, insights[], charts[]}
    Bloc-->>UI: DashboardLoadedState(kpis, insights, charts)
    UI->>A: Renderiza Smart Insights + 4 KPI Cards + 3 gráficas
```

---

## IF-05 — Descargar Informe PDF

**Caso de Uso:** CU-21 | **Pantalla:** SCR-10 → SCR-11

```mermaid
sequenceDiagram
    autonumber
    actor A as Administrador
    participant UI as Flutter Dashboard UI
    participant Bloc as DashboardBloc
    participant API as FastAPI /pdf
    participant PY as Python\n(plotly + reportlab)

    A->>UI: Presiona "Descargar PDF"
    UI->>Bloc: ExportPDFEvent(currentAnalyticsData)
    Bloc-->>UI: PDFLoadingState
    UI->>A: Muestra indicador de carga
    
    Bloc->>API: POST /pdf {businessId, businessName, logoUrl?,\ncurrency, dateFrom, dateTo, analyticsData}
    
    API->>PY: pdf_service.generate(request)
    Note over PY: 1. Descarga logoUrl (si existe)\n2. Para cada gráfica:\n   plotly → imagen PNG (kaleido)\n3. reportlab: compone PDF ejecutivo:\n   - Header: logo + nombre negocio + fecha\n   - Resumen de Smart Insights\n   - KPI Cards comparativos (Δ%) como tabla\n   - Gráficas como imágenes\n   - Footer: "Generado por DashPos"\n4. Retorna PDF binario
    PY-->>API: PDF binary
    
    API-->>Bloc: 200 application/pdf (binary)
    Bloc->>Bloc: Guarda PDF en directorio temporal
    Bloc-->>UI: PDFReadyState(filePath)
    UI->>A: Abre Share Sheet nativo del OS\n(WhatsApp, email, guardar en galería)
```

---

## IF-06 — Registro de Cajero con Código de Invitación

**Caso de Uso:** CU-04 | **Pantalla:** SCR-04

```mermaid
sequenceDiagram
    autonumber
    actor Ca as Cajero (nuevo)
    participant UI as Flutter Auth UI
    participant Bloc as AuthBloc
    participant Repo as AuthRepository
    participant FS as Firestore
    participant FAuth as Firebase Auth

    Ca->>UI: Ingresa código de 8 caracteres + nombre + email + contraseña
    UI->>Bloc: RegisterCashierEvent(code, name, email, password)
    
    Bloc->>Repo: validateInvitationCode(code)
    Repo->>FS: Query InvitationCode donde code=X\ny status=PENDING y expiresAt > now
    
    alt Código inválido o expirado
        FS-->>Repo: null
        Repo-->>Bloc: InvalidCodeError
        Bloc-->>UI: Error("Código inválido o expirado")
        UI->>Ca: Muestra mensaje de error
    else Código válido
        FS-->>Repo: InvitationCode {codeId, businessId}
        Repo-->>Bloc: ValidCode(businessId)
        
        Bloc->>FAuth: createUserWithEmailAndPassword(email, password)
        FAuth-->>Bloc: UserCredential (userId)
        
        Bloc->>Repo: createCashierUser(userId, businessId, name, codeId)
        Repo->>FS: Transacción atómica:
        Note over Repo,FS: 1. Crea User {role: CASHIER, businessId}\n2. InvitationCode.status = USED\n3. InvitationCode.usedByUserId = userId
        
        FS-->>Repo: Éxito
        Repo-->>Bloc: CashierCreated
        Bloc-->>UI: AuthSuccessState(role: CASHIER)
        UI->>Ca: Redirige a SCR-15 (POS)
    end
```

---

## Tabla de Casos Límite Técnicos

| Flujo | Caso Límite | Código de Respuesta | Comportamiento |
|---|---|---|---|
| IF-01 | Stock = 0 al confirmar | — | Advertencia en SCR-17, venta procede (R-12) |
| IF-01 | Falla de transacción Firestore | Firestore Error | Bloc emite `SaleErrorState`, carrito se conserva |
| IF-02 | FCM token del admin no existe | FastAPI 404 | Log de error silencioso, no afecta la venta |
| IF-02 | FastAPI no disponible (timeout) | Timeout 5s | Flutter reintenta 1 vez, luego ignora silenciosamente |
| IF-03 | `addedToEstante + addedToTrastienda ≠ unitsReceived` | Validación cliente | Error en campo antes de llamar a Firestore |
| IF-04 | FastAPI no disponible | 503 | `DashboardErrorState`: "Error generando dashboard. [Reintentar]" |
| IF-05 | Logo URL no accesible | — | PDF se genera sin logo (placeholder vacío) |
| IF-05 | PDF > 10MB | FastAPI 413 | Error: "El informe es muy grande. Reduce el rango de fechas." |
| IF-06 | Código expirado (TTL > 7 días) | — | Error: "Código vencido. Solicita uno nuevo al administrador" |
| IF-06 | Email ya registrado en Firebase Auth | Firebase Error | Error: "Este correo ya está en uso" |
