# Hitos.md — Registro de Evolución y Seguimiento de DashPos

> Documento vivo de trazabilidad bajo la metodología **SDAP (Spec-Driven Agentic Programming)**.
> Registra qué se realizó, qué se agregó, qué se modificó y qué se eliminó en cada fase del proyecto.

---

## Resumen del Estado Actual

| Fase SDAP | Estado | Fecha | Artefactos Principales |
|---|---|---|---|
| **Fase 0:** Análisis Metodológico SDAP | ✅ Completada | 2026-11-22 | Revisión de `sdap-template-main/specification/` |
| **Fase 1:** *Human-AI Inception* (Dialéctica) | ✅ Completada | 2026-11-22 | Definición del Objetivo Emergente de DashPos |
| **Fase 2:** Cristalización y Refinamiento Capa 0 | ✅ Completada | 2026-11-23 / 2026-11-25 | 6 archivos inmutables en `.sdap/` |
| **Fase 3:** Estructuración Capa 1 (Contexto Vivo) | ✅ Completada | 2026-11-25 | 15 archivos operativos en `docs/ai/` |
| **Fase 4:** Ejecución Atómica y *Reverse Sync* | 🔄 En progreso (Hito 4.2 completado) | 2026-12-15 | `dashpos_app/` (Flutter) + `dashpos_backend/` (FastAPI) |

---

## Detalle Cronológico por Fases

### Fase 0 — Análisis de la Metodología SDAP (2026-11-22)
- **Qué se hizo:**
  - Lectura y análisis de la especificación completa de SDAP (`00-Introduccion.md`, `01-Chapter-I.md`, `02-Chapter-II.md`, `03-Chapter-III.md`, `04-Chapter-IV.md`).
  - Adopción formal de la arquitectura de doble capa (`.sdap/` + `docs/ai/`), el modelado en Mermaid, el *Context Injection Protocol* y el ciclo de *Reverse Sync*.

---

### Fase 1 — *Human-AI Inception*: Co-Diseño Dialéctico (2026-11-22)
- **Qué se agregó / definió:**
  - **Nombre del proyecto:** `DashPos`.
  - **Arquitectura base:** Cliente Flutter + Firebase (Firestore, Auth, FCM) + Microservicio Python con FastAPI (Pandas, Plotly, ReportLab) en Google Cloud Run.
  - **Modelo Multi-Tenant:** Aislamiento raíz por `businessId` en Firestore (`businesses/{businessId}/...`).
  - **Gestión de Inventario Dual:** Separación entre `Estante` (stock visible/POS) y `Trastienda` (bodega), con registro de transferencias internas (`StockTransfer`).
  - **Rentabilidad por Lotes:** Registro de compras al por mayor por bultos/pacas (`PurchaseBatch`) con soporte de proveedor opcional y cálculo automático de `unitCost`.
  - **Roles y Acceso:** `ADMIN` y `CASHIER`. Registro de cajeros mediante código de invitación de 8 caracteres (TTL 7 días) e historial de ventas del cajero configurable (`DAY`, `WEEK`, `MONTH`).
  - **Módulo POS:** Escaneo por cámara del celular o escáner externo, carrito editable (`DRAFT`), advertencia sin bloqueo cuando `stockEstante = 0`, consulta de precios (*Price Check*) y ticket digital compartible.
  - **Módulo Dashboard:** Pantalla principal con hasta 4 KPI Cards configurables + 3 gráficas configurables mediante creador visual sin jerga BI + exportación a PDF con logo y fecha.
- **Qué se eliminó / descartó del alcance MVP:**
  - **Explicación de dashboards con LLM (Gemini API):** Eliminado del MVP por presupuesto/alcance.
  - **Pasarela de pagos integrada:** Descartada; el POS únicamente registra las ventas en el sistema.
  - **Impresión física por impresora térmica Bluetooth:** Descartada para el MVP; se mantiene el ticket digital compartible.
  - **Fotografías de productos:** Eliminadas del registro de producto; la identificación se realiza por nombre y SKU.
  - **Fórmulas DAX / Power BI:** Descartado; el motor analítico se implementa con Python (`pandas` + `plotly`).

---

### Fase 2 — Cristalización de Capa 0 (`.sdap/`) y Ajustes de Gobernanza (2026-11-23 a 2026-11-25)
- **Qué se agregó:**
  - `.sdap/ARCH_SKELETON.md`: Tech Fence, patrón Clean Architecture (Flutter) + Layered (FastAPI), diagrama C4, límites modulares y decisiones arquitectónicas.
  - `.sdap/DOMAIN_LOGIC.md`: Glosario del dominio, reglas de negocio (`R-01` a `R-23`) y máquinas de estado (Stock, Venta, Cajero, Código de Invitación).
  - `.sdap/DATA_MINDMAP.md`: Esquema jerárquico de Firestore, entidades, invariantes, DTOs Flutter ↔ FastAPI y diagrama ERD.
  - `.sdap/USE_CASES.md`: Diagrama de actores y catálogo de casos de uso (`CU-01` a `CU-22`).
  - `.sdap/SCREEN_FLOW.md`: Wireflow global, tabla de rutas `go_router` (`SCR-00` a `SCR-19`, `BS-01` a `BS-03`, `DLG-01`), matriz de 4 estados UI y sistema de colores.
  - `.sdap/INTERFACE_FLOW.md`: Delimitación de alcance y diagramas de secuencia numerados (`IF-01` a `IF-06`) con tabla de casos límite.
- **Qué se modificó / ajustó tras revisión:**
  - **Eliminación de productos (`R-05`, `CU-07`, `Product.deletionReason`):** Se eliminó la obligatoriedad del motivo de eliminación; ahora es **opcional** y toma `"No registra"` por defecto si queda vacío.
  - **Sistema de colores y marca (`R-22`, `SCREEN_FLOW.md`, `DATA_MINDMAP.md`, `USE_CASES.md`):** Se fijó la paleta empresarial de 8 tokens (`#1E3A5F`, `#2E86AB`, `#17A589`, `#F39C12`, `#C0392B`, `#F4F6F8`, `#1A1A2E`, `#6C7A89`) y se añadieron `primaryColor` y `secondaryColor` opcionales por negocio desde el onboarding.
  - **Soporte Multiplataforma (`DA-08` en `ARCH_SKELETON.md`):** Se amplió el alcance de Flutter de solo móvil a **Mobile (Android/iOS) + Web** para permitir despliegue web como demo de portafolio.
  - **Roadmap Analítico (`DA-09` en `ARCH_SKELETON.md`):** Se documentó el desacoplamiento entre Firestore (OLTP) y una futura extensión hacia **Google BigQuery** (OLAP).

---

### Fase 3 — Estructuración de Capa 1 (`docs/ai/`) (2026-11-25)
- **Qué se agregó:**
  - `docs/ai/00-project-overview.md` — Visión ejecutiva, roles y topología.
  - `docs/ai/01-tech-stack.md` — Versiones de stack y matriz de plataformas.
  - `docs/ai/02-folder-structure.md` — Estructura exacta de `dashpos_app/` y `dashpos_backend/`.
  - `docs/ai/03-architecture-patterns.md` — Reglas de Clean Architecture, BLoC y microservicio FastAPI.
  - `docs/ai/04-coding-guidelines.md` — Estándares de nombrado, tipado estricto y buenas prácticas con Pandas.
  - `docs/ai/05-ui-patterns.md` — Tokens de color, *Custom Branding* y matriz de 4 estados visuales.
  - `docs/ai/06-data-flow.md` — Flujo transaccional POS y flujo analítico de Dashboards.
  - `docs/ai/07-services-layer.md` — Especificación de `AnalyticsService`, `PdfService` y `NotificationService`.
  - `docs/ai/08-database-orm.md` — Índices compuestos de Firestore, transacciones atómicas y soft deletes.
  - `docs/ai/09-error-handling.md` — Jerarquía `Failure` en Dart y manejo HTTP en FastAPI.
  - `docs/ai/10-auth-security.md` — Custom Claims JWT, guardas de `go_router` y `firestore.rules`.
  - `docs/ai/11-testing-strategy.md` — Pruebas unitarias, `bloc_test` y `pytest`.
  - `docs/ai/12-dependencies.md` — Catálogo y política de congelamiento de dependencias.
  - `docs/ai/13-how-to-add-features.md` — Algoritmo de 6 pasos para nuevas features y *Reverse Sync*.
  - `docs/ai/14-ai-rules.md` — Guardrails obligatorios para ejecución autónoma.

---

### Fase 4 — Ejecución Atómica Multidimensional (Próxima / Pendiente)
- **Hitos planificados:**
  - [x] **Hito 4.1 — Scaffolding Base:** Inicializar `dashpos_app/` (Flutter Web + Mobile) y `dashpos_backend/` (FastAPI) con `core/theme`, `core/router` y estructura de carpetas.
  - [x] **Hito 4.2 — Módulo `auth`:** Onboarding de negocio + branding (`CU-01`), Login (`CU-02`), códigos de invitación y registro de cajero (`CU-03` pendiente en `SCR-13` / Hito 4.5, `CU-04` e `IF-06` completados), y reglas de seguridad Firestore.
  - [ ] **Hito 4.3 — Módulo `inventory`:** CRUD de productos y categorías (`CU-05`–`CU-07`), registro de lotes (`CU-08`, `IF-03`), transferencias Trastienda → Estante (`CU-09`) y vista de rentabilidad (`CU-10`).
  - [ ] **Hito 4.4 — Módulo `pos`:** Escáner SKU, carrito editable (`CU-11`, `CU-12`), *Price Check* (`CU-13`), confirmación atómica (`CU-14`, `IF-01`), cancelación (`CU-15`), ticket digital (`CU-16`), historial (`CU-17`) y alerta FCM (`CU-22`, `IF-02`).
  - [ ] **Hito 4.5 — Backend FastAPI & Módulo `dashboard`:** Servicios Pandas/Plotly/ReportLab (`/analytics`, `/pdf`, `/notify-stock`), UI de KPIs + 3 gráficas configurables (`CU-18`–`CU-20`, `IF-04`), exportación PDF (`CU-21`, `IF-05`) y ajustes de negocio (`settings`).
  - [ ] **Hito 4.6 — Auditoría, Tests y Despliegue:** Suite de tests (`flutter test` + `pytest`), auditoría contra `.sdap/` y `14-ai-rules.md`, despliegue Web + Cloud Run y *Reverse Sync* final.


---

### Hito 4.1 — Scaffolding Base y Ajustes de Dependencias (2026-12-08)
- **Qué se agregó:**
  - **Dependencias Flutter (`dashpos_app/pubspec.yaml`):** Se incorporaron las librerías aprobadas en el Tech Fence (`flutter_bloc`, `equatable`, `go_router`, `mobile_scanner`, `dio`, `firebase_core`, `firebase_auth`, `cloud_firestore`, `firebase_messaging`, `intl`, `shimmer`, `flutter_svg`, `share_plus`) y en `dev_dependencies` (`bloc_test`, `mocktail`).
  - **Infraestructura `core/` en `dashpos_app/lib/core/`:**
    - `constants/app_colors.dart` (8 tokens corporativos + resolución de colores de marca `resolveBrandColor`) y `constants/app_strings.dart`.
    - `theme/app_theme.dart` (`AppTheme.build` con soporte de `brandPrimaryHex` y `brandSecondaryHex`, manteniendo `warning` y `danger` fijos por `R-22`).
    - `errors/failures.dart` (`Failure`, `ServerFailure`, `NetworkFailure`, `AuthFailure`, `InventoryFailure`, `ValidationFailure`).
    - `network/dio_client.dart`, `utils/formatters.dart`.
    - `router/app_routes.dart`, `router/app_router.dart` (contrato completo `SCR-00` a `SCR-19` con guardas de rol `ADMIN` / `CASHIER`) y `router/module_scaffold_page.dart`.
  - **Estructura de módulos Clean Architecture:** Carpetas `data/`, `domain/` y `presentation/` creadas para `auth`, `pos`, `inventory`, `dashboard` y `settings`.
  - **Entrypoint, Seguridad y Tests:** Actualización de `dashpos_app/lib/main.dart` (inicialización de Firebase y `DashPosApp`), actualización de `dashpos_app/test/widget_test.dart` (3 pruebas pasando con `flutter test`), y creación de `firestore.rules` multi-tenant en la raíz.
  - **Scaffolding Backend (`dashpos_backend/`):** `requirements.txt`, `Dockerfile`, `app/main.py` (FastAPI + CORS + handler global + `/health`), `app/core/config.py`, `app/core/firebase.py`, carpetas `schemas/`, `routers/`, `services/` y `tests/test_health.py`.
- **Qué se ajustó:**
  - Se retiró `material_ui: ^1.1.0` de `dashpos_app/pubspec.yaml` para alinear el proyecto al Tech Fence inicial (nota: Flutter 3.50.1 emite un `info` de deprecación sobre `package:flutter/material.dart` sugiriendo `material_ui`, pendiente decidir en equipo si se restaura explícitamente).
  - En `dashpos_backend/requirements.txt` se mantuvo únicamente el conjunto aprobado en `12-dependencies.md`, usando `os.getenv` + `pydantic.BaseModel` en `app/core/config.py` para evitar agregar `pydantic-settings`.
- **Nota de diseño abierta antes de Hito 4.5:**
  - Co-diseñar y elevar el alcance analítico/visual del módulo **Dashboard** ("inteligencia del negocio") antes de su implementación.

---

### Enmienda SDAP — Elevación del Módulo Dashboard BI (2026-12-15)
- **Qué se agregó / actualizó en Capa 0 (`.sdap/`) y Capa 1 (`docs/ai/`) antes de Hito 4.5:**
  - **`ARCH_SKELETON.md` & `12-dependencies.md` & `01-tech-stack.md`:** Se registró la decisión arquitectónica `DA-10` (Motor BI Determinista en Python con Smart Insights + Plotly avanzado) y se autorizó `webview_flutter` (y contenedor HTML nativo en Flutter Web) para renderizado interactivo de Plotly JSON.
  - **`DOMAIN_LOGIC.md`:** Se amplió `R-21` y `R-23`, y se añadió la regla `R-24` formalizando los *Smart Insights* deterministas (riesgo de quiebre en Estante con sugerencia de traspaso desde Trastienda, Pareto 80/20, capital inmovilizado sin rotación y franjas pico).
  - **`DATA_MINDMAP.md`:** Se extendió `ChartSlotConfig` (`WATERFALL`, `PARETO`, `HEATMAP`, `TREEMAP` y sus `dataType`), `AnalyticsRequestDTO` (branding + `includeInsights`) y `AnalyticsResponseDTO` (KPIs comparativos con `previousValue`, `deltaPercent`, `trend` + lista `insights[]` + `insightNote` por gráfica).
  - **`SCREEN_FLOW.md` & `05-ui-patterns.md`:** Se definió `SCR-10` como *Executive Cockpit* responsive (Web `4×1` + Mobile `2×2`), panel `SmartInsightsPanel` y `BS-03` con plantillas guiadas por preguntas de negocio.
  - **`USE_CASES.md`, `INTERFACE_FLOW.md` & `07-services-layer.md`:** Se actualizaron `CU-18`, `CU-21`, `IF-04`, `IF-05`, `AnalyticsService` y `PdfService` para soportar comparativas entre períodos, generación de insights y reportes PDF ejecutivos.


---

### Hito 4.2 — Módulo `auth` Completo (2026-12-15)
- **Qué se agregó (`dashpos_app/lib/features/auth/`):**
  - **Capa Domain:**
    - Entidades inmutables (`Equatable`): `BusinessEntity` (`CashierHistoryPeriod`), `UserEntity` (`UserRole`), `InvitationCodeEntity` (`InvitationCodeStatus`, validación de TTL de 7 días) y `AuthSessionEntity`.
    - Contrato `AuthRepository` y 6 casos de uso atómicos: `GetCurrentSessionUseCase`, `LoginUseCase`, `RegisterBusinessUseCase`, `ValidateInvitationCodeUseCase`, `RegisterCashierUseCase` y `LogoutUseCase`.
  - **Capa Data:**
    - Modelos Firestore (`BusinessModel`, `UserModel`, `InvitationCodeModel`).
    - `AuthRemoteDataSourceImpl` (Firebase Auth + transacciones/batches en Firestore multi-tenant, creación inicial de `dashboard_configs/default`, validación `collectionGroup` de códigos `PENDING` y rollback si falla la escritura tras crear usuario en Auth) y `AuthRepositoryImpl`.
  - **Capa Presentation (`AuthBloc` + UI):**
    - `AuthBloc`, `AuthEvent`, `AuthState` (preservación de `validatedCode` en errores de `SCR-04`).
    - Widgets reutilizables: `BrandHeader`, `AuthErrorBanner` y `BrandColorPicker` (con `brandPrimarySwatches` / `brandSecondarySwatches` agregados a `AppColors`).
    - Pantallas reales: `SplashPage` (`SCR-00`), `WelcomePage` (`SCR-01` responsive Mobile + Web), `LoginPage` (`SCR-02`), `OnboardingPage` (`SCR-03` con selector de moneda y vista previa en vivo de branding) y `RegisterCashierPage` (`SCR-04` en 2 pasos).
  - **Integración, Seguridad y Pruebas:**
    - Conexión reactiva de `AuthBloc` en `dashpos_app/lib/main.dart` (tema dinámico por `primaryColor`/`secondaryColor` de `BusinessEntity`) y `dashpos_app/lib/core/router/app_router.dart`.
    - Actualización de `firestore.rules` para soportar `CU-01`, consulta `collectionGroup` en `CU-02` y validación/canje atómico de códigos en `CU-04` (`IF-06`) manteniendo aislamiento por `businessId`.
    - Pruebas unitarias/BLoC y de widgets (`dashpos_app/test/features/auth/presentation/bloc/auth_bloc_test.dart` y `dashpos_app/test/widget_test.dart`: 9/9 pruebas pasando).
- **Qué se dejó pendiente para su hito correspondiente:**
  - Generación de códigos de invitación (`CU-03` en `SCR-13`) dentro del módulo `settings` (Hito 4.5).
