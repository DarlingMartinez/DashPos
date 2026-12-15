# ARCH_SKELETON.md — DashPos
> **Capa 0 | Artefacto 1 de 6 | INMUTABLE**
> Última actualización: 2026-11-23 | Fase: Inception v1.0

---

## 1. Descripción del Sistema

**DashPos** es una aplicación móvil multi-tenant de gestión comercial para tiendas medianas. Permite a negocios independientes controlar su inventario (en dos zonas: Estante y Trastienda), registrar ventas mediante escaneo de SKU, analizar la rentabilidad de sus productos y visualizar dashboards analíticos generados con Python. El sistema admite dos roles: **Administrador** y **Cajero**, con acceso y vistas completamente diferenciadas.

---

## 2. Tech Fence — Valla Tecnológica

### ✅ AUTORIZADO

| Tecnología | Versión | Uso |
|---|---|---|
| Flutter | 3.x (Dart 3.x) | App multiplataforma: Mobile (Android/iOS) + Web (para reclutadores y admin) |
| FastAPI | 0.100+ (Python 3.11+) | Microservicio de analytics y generación de PDF |
| Firebase Firestore | v9+ | Base de datos NoSQL principal (multi-tenant) |
| Firebase Auth | v9+ | Autenticación de usuarios |
| Firebase Cloud Messaging (FCM) | v9+ | Push notifications de stock crítico |
| Google Cloud Run | — | Hosting del servicio FastAPI (serverless) |
| `flutter_bloc` + `equatable` | — | Gestión de estado en Flutter (exclusivo) |
| `go_router` | — | Navegación declarativa en Flutter |
| `mobile_scanner` | — | Escaneo de códigos de barras / QR por cámara |
| `dio` | — | Cliente HTTP en Flutter para FastAPI |
| `firebase_messaging` | — | Recepción de FCM en Flutter |
| `webview_flutter` | — | Renderizado interactivo de gráficas Plotly (HTML/JS) en móvil (y `web` nativo en Flutter Web) |
| `pandas` | 2.x | Manipulación y análisis de datos en Python |
| `plotly` | 5.x | Generación de gráficas en Python |
| `reportlab` | — | Generación de PDF en Python |
| `firebase-admin` | — | Acceso a Firestore desde Python |

### ❌ PROHIBIDO (Tech Fence Violations)

| Prohibición | Razón |
|---|---|
| SQLite / bases de datos locales | Firestore es la única fuente de verdad |
| `provider` / `riverpod` / `GetX` | Solo `flutter_bloc` como gestor de estado |
| Firebase Realtime Database | Se usa exclusivamente Firestore |
| Firebase Cloud Functions (Node.js) | El backend Python corre en Cloud Run |
| Integración de pasarelas de pago | Fuera del alcance de este MVP |
| Paquetes Python no listados | Requieren aprobación explícita antes de añadirse |
| Modificar `pubspec.yaml` o `requirements.txt` sin instrucción explícita | Cambio de dependencias es una decisión arquitectónica |

---

## 3. Patrón Arquitectónico

### Flutter App — Clean Architecture

```
lib/
├── core/              # Dependencias globales, router, theme, constants
├── features/
│   ├── auth/          # Login, registro, invitation code
│   ├── pos/           # Carrito, escaneo, ticket
│   ├── inventory/     # Productos, stock, compras, transferencias
│   ├── dashboard/     # KPIs, gráficas, PDF export
│   └── settings/      # Config cajero, negocio
└── main.dart
```

Cada `feature/` sigue la estructura:
```
feature/
├── data/        → repositories_impl/, datasources/, models/
├── domain/      → entities/, repositories/ (abstract), use_cases/
└── presentation/→ bloc/, pages/, widgets/
```

### FastAPI Service — Layered Architecture

```
app/
├── routers/     # endpoints: /analytics, /pdf
├── services/    # lógica de negocio: analytics_service, pdf_service
├── schemas/     # DTOs Pydantic (request/response)
└── firebase/    # cliente firebase-admin
```

---

## 4. Diagrama C4 — Contenedores

```mermaid
graph TD
    Admin["👤 Administrador\nUsuario del negocio"]
    Cashier["👤 Cajero\nEmpleado del negocio"]

    subgraph DashPos["Sistema DashPos"]
        FlutterApp["📱 Flutter Multiplatform App\nMobile (Android/iOS) + Web\n──────────────\nUI + BLoC\nRepositories\ngo_router"]
        
        subgraph GCP["Google Cloud Platform"]
            CloudRun["🐍 FastAPI Service\nPython 3.11\nCloud Run (serverless)\n──────────────\nAnalytics Engine\nPDF Generator"]
            
            subgraph Firebase["Firebase"]
                Firestore["🗄️ Firestore\nNoSQL Multi-tenant\nbusinesses/{id}/..."]
                FCM["🔔 FCM\nPush Notifications"]
                Auth["🔑 Firebase Auth\nJWT Tokens"]
            end
        end
    end

    Admin -->|"Gestión inventario\nDashboards\nConfig sistema"| FlutterApp
    Cashier -->|"POS ventas\nConsulta precios\nHistorial"| FlutterApp
    FlutterApp -->|"CRUD\nTiempo real"| Firestore
    FlutterApp -->|"Login / Register"| Auth
    FlutterApp -->|"POST /analytics\nPOST /pdf"| CloudRun
    CloudRun -->|"Lee colecciones\n(firebase-admin SDK)"| Firestore
    CloudRun -->|"Dispara notificaciones\nstock crítico"| FCM
    FCM -->|"Push notification\nal admin"| FlutterApp
```

---

## 5. Límites de Módulos

| Módulo Flutter | Responsabilidad | Interactúa con |
|---|---|---|
| `auth` | Login, registro de negocio (onboarding), registro cajero con código de invitación | Firebase Auth, Firestore |
| `pos` | Escáner SKU (cámara/físico), carrito editable, consulta de precio, ticket digital | Firestore (productos, ventas) |
| `inventory` | CRUD productos, categorías, lotes de compra, transferencias stock, alertas | Firestore |
| `dashboard` | KPIs configurables, 3 gráficas configurables, creador de gráficas, PDF export | FastAPI, Firestore |
| `settings` | Config período historial cajero, gestión de cajeros, códigos de invitación | Firestore |

| Endpoint FastAPI | Responsabilidad |
|---|---|
| `POST /analytics` | Calcula KPIs y genera Plotly JSON para las gráficas según filtros |
| `POST /pdf` | Genera PDF con logo, fecha, KPIs y gráficas configuradas |

---

## 6. Decisiones Arquitectónicas Registradas

| ID | Decisión | Justificación |
|---|---|---|
| DA-01 | Multi-tenant via `businessId` como raíz en Firestore | Permite escalar a múltiples negocios sin cambios estructurales |
| DA-02 | Acceso cajero via código de invitación (8 chars, TTL 7 días) | Simplicidad operativa para admin de tienda mediana |
| DA-03 | Analytics y PDF en Python (FastAPI / Cloud Run) | Experiencia real de analista de datos: pandas + plotly + reportlab |
| DA-04 | Flutter BLoC como único gestor de estado | Consistencia, testabilidad y predictibilidad del estado |
| DA-05 | Stock dual: Estante + Trastienda | Modela la realidad de tiendas medianas con bodega separada |
| DA-06 | Ticket solo digital (compartible) | Elimina dependencia de hardware (impresora Bluetooth) del MVP |
| DA-08 | Flutter Web + Mobile (Single Codebase) | Permite desplegar el sistema en la web (Firebase Hosting / Vercel) como demo interactiva para reclutadores, además del uso móvil con cámara. |
| DA-09 | Arquitectura Analítica con Python/Pandas (Roadmap BigQuery) | En el MVP se usa Pandas en FastAPI. Está desacoplado para permitir migrar/extender el data warehouse hacia Google BigQuery (extrayendo de Firestore) para analítica a gran escala. |
| DA-10 | Motor BI Determinista en Python (Smart Insights + Plotly Avanzado) | Convierte el Dashboard en el centro inteligente del negocio sin costos de LLM: comparativos Δ% vs. período anterior, alertas deterministas (quiebre de stock, Pareto 80/20, capital inmovilizado, horas pico) y visualizaciones ejecutivas (Waterfall, Pareto, Heatmap, Treemap) en Plotly. |
