# 05-UI-PATTERNS.md — DashPos
> **Capa 1: Contexto Vivo de Código | Documento 05**

---

## 1. Sistema de Diseño Empresarial y Tokens de Color

DashPos implementa un sistema visual sobrio y corporativo basado en tokens universales:

| Token | Propósito / Semántica | Hex Default |
|---|---|---|
| `AppColors.primary` | Acciones primarias, cabeceras, botones principales | `#1E3A5F` |
| `AppColors.secondary` | Acciones secundarias, barras complementarias | `#2E86AB` |
| `AppColors.accent` | Destacados positivos, ROI elevado, métricas favorables | `#17A589` |
| `AppColors.warning` | Alertas de stock bajo (cercano o igual al umbral) | `#F39C12` |
| `AppColors.danger` | Stock en 0, errores críticos, eliminación | `#C0392B` |
| `AppColors.neutral` | Fondos de pantalla, tarjetas, bordes sutiles | `#F4F6F8` |
| `AppColors.textPrimary` | Títulos, cifras numéricas principales, etiquetas clave | `#1A1A2E` |
| `AppColors.textSecondary` | Subtítulos, timestamps, textos descriptivos | `#6C7A89` |

---

## 2. Soporte de Marca del Negocio (*Custom Branding*)

En la inicialización del negocio, el administrador puede proveer `primaryColor` y `secondaryColor`:
- Si están definidos en la entidad `Business`, la app inyecta dinámicamente estos colores sobre `AppColors.primary` y `AppColors.secondary`.
- Las gráficas generadas en Python (`Plotly`) y los encabezados del PDF reciben estos valores hexadecimales en el `AnalyticsRequestDTO` para mantener coherencia visual exacta entre cliente y backend.
- `AppColors.danger` y `AppColors.warning` **nunca se reemplazan**, garantizando la señalización universal de alertas de inventario.

---

## 3. Matriz de Estados de Pantalla

Todo widget de vista debe reaccionar a la matriz estándar de 4 estados:
1. **Loading / Skeleton:** `Shimmer` o placeholders que preservan la estructura del layout sin saltos visuales.
2. **Data / Idle:** Contenido renderizado con animaciones sutiles.
3. **Empty State:** Ilustración o ícono centrado, mensaje amigable y llamada a la acción clara.
4. **Error / Retry:** Mensaje de fallo no técnico con botón visible de "Reintentar".

---

## 4. Patrón Ejecutivo del Dashboard (*Executive Cockpit*)

- **Layout Responsive:** En **Web/Desktop** (`width >= 900px`) el Dashboard organiza las 4 KPI Cards en fila `4×1`, el panel de *Smart Insights* destacado arriba y las 3 gráficas Plotly en grilla modular ancha; en **Mobile** se apila en `2×2` para KPIs y tarjetas verticales.
- **KPIs Comparativos:** Cada tarjeta muestra valor principal, variación porcentual (`deltaPercent`) vs. período anterior equivalente e indicador de tendencia (`UP` con `AppColors.accent`, `DOWN` con `AppColors.danger`, `FLAT` neutro).
- **Smart Insights:** Tarjetas accionables con icono y severidad (`CRITICAL`, `WARNING`, `OPPORTUNITY`, `INFO`) que conectan el análisis con acciones del inventario o compras.
