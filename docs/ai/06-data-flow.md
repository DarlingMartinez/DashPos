# 06-DATA-FLOW.md — DashPos
> **Capa 1: Contexto Vivo de Código | Documento 06**

---

## 1. Flujo de Datos Transaccional (POS y Ventas)

```
[ Cajero escanea SKU ]
         │
         ▼
[ Camera / Mobile Scanner ] ──► Emite código decodificado
         │
         ▼
[ SaleBloc: ScanProductEvent ] ──► Consulta local/cache de productos
         │
         ▼
[ UI emite estado actualizado con nuevo CartItem ]
         │
    (Cajero presiona "Cobrar")
         ▼
[ SaleBloc: ConfirmSaleEvent ]
         │
         ▼
[ ConfirmSaleUseCase ]
         │
         ▼
[ SaleRepositoryImpl ]
         │
         ▼
[ Firestore Transaction (Atómica) ]
   1. Valida existencia y estado del producto
   2. Descuenta Product.stockEstante
   3. Incrementa Product.totalUnitsSold y totalRevenue
   4. Escribe Sale document con status = CONFIRMED
   5. Escribe subcolección SaleItem
         │
         ├──► Éxito: Emite SaleSuccessState ──► Navega a Ticket Digital
         │
         └──► Chequeo Asíncrono de Alertas:
              Si stockEstante <= alertThreshold ──► Invocación /notify-stock (FastAPI)
```

---

## 2. Flujo de Datos Analítico (Dashboards & Reportes)

```
[ Admin abre Tab Dashboard ]
         │
         ▼
[ DashboardBloc: LoadDashboardEvent ] ──► Recupera DashboardConfig de Firestore
         │
         ▼
[ Dio Client: POST /analytics ] ──► Envía filtros y configuración a FastAPI
         │
         ▼
[ FastAPI: AnalyticsRouter ] ──► Valida payload con AnalyticsRequestDTO
         │
         ▼
[ AnalyticsService (Python) ]
   1. Extrae ventas de Firestore mediante firebase-admin SDK
   2. Transforma registros en Pandas DataFrame
   3. Calcula KPIs financieros (Venta total, Ganancia neta, ROI, Margen)
   4. Genera JSON figures de Plotly para los 3 chart slots
         │
         ▼
[ FastAPI retorna AnalyticsResponseDTO ]
         │
         ▼
[ DashboardBloc emite DashboardLoadedState ] ──► UI renderiza KPI Cards y Gráficas
```
