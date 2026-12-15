# 07-SERVICES-LAYER.md — DashPos
> **Capa 1: Contexto Vivo de Código | Documento 07**

---

## 1. Servicios del Backend FastAPI

El directorio `dashpos_backend/app/services/` encapsula toda la lógica de cálculo y generación:

### 1. `AnalyticsService`
- **Responsabilidad:** Extracción de datos de ventas e inventario, transformación tabular mediante Pandas, cálculo comparativo entre períodos, motor determinista de *Smart Insights* y generación de gráficas Plotly.
- **Métodos Principales:**
  - `get_kpis(business_id: str, date_from: datetime, date_to: datetime, category_id: Optional[str]) -> dict[str, KPIDetailDTO]` (incluye `value`, `previousValue`, `deltaPercent`, `trend`)
  - `generate_smart_insights(business_id: str, sales_df: pd.DataFrame, products_df: pd.DataFrame) -> list[SmartInsightDTO]` (quiebre proyectado en Estante con stock en Trastienda, Pareto 80/20, capital inmovilizado, franjas pico)
  - `generate_chart(business_id: str, config: ChartConfigDTO, branding: BrandingDTO) -> ChartResultDTO` (soporta `BAR`, `LINE`, `PIE`, `WATERFALL`, `PARETO`, `HEATMAP`, `TREEMAP` en Plotly JSON + `insightNote`)
- **Fórmulas de Negocio Implementadas:**
  - **Facturación Total:** $\sum (\text{items.quantity} \times \text{items.unitPrice})$
  - **Ganancia Neta Real:** $\text{Facturación Total} - \sum (\text{items.quantity} \times \text{items.productUnitCost})$
  - **Margen Bruto Promedio:** $\frac{\text{Ganancia Neta Real}}{\text{Facturación Total}} \times 100$
  - **ROI:** $\frac{\text{Ganancia Neta Real}}{\text{Costo de Mercancía Vendida}} \times 100$
  - **Ticket Promedio:** $\frac{\text{Facturación Total}}{\text{Total de Transacciones}}$

### 2. `PdfService`
- **Responsabilidad:** Construcción de documentos PDF imprimibles y de alta calidad mediante `reportlab`.
- **Flujo de Renderizado:**
  1. Dibuja el membrete superior con logo del negocio, fecha de emisión y datos fiscales opcionales (NIT).
  2. Incorpora bloque de **Resumen Ejecutivo (*Smart Insights*)** con hallazgos clave del período.
  3. Inserta tabla estilizada de KPI Cards financieros comparativos (`valor` y `Δ%` vs. período anterior).
  4. Convierte las figuras de Plotly en imágenes PNG estáticas usando `kaleido`.
  5. Incorpora las gráficas en el documento respetando los colores de marca corporativa.
  6. Agrega pie de página con número de página y sello de verificación DashPos.

### 3. `NotificationService`
- **Responsabilidad:** Orquestación de alertas críticas hacia Firebase Cloud Messaging (FCM).
- **Flujo:** Recupera el `fcmToken` del Administrador desde la colección `users/` y despacha el mensaje push con payload de datos para navegación directa al producto en alerta.
