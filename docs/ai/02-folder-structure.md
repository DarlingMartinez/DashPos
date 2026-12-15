# 02-FOLDER-STRUCTURE.md — DashPos
> **Capa 1: Contexto Vivo de Código | Documento 02**

---

## 1. Árbol de Directorios del Repositorio

```
BASH/
├── .sdap/                        # Capa 0: Gobernanza inmutable (6 dimensiones)
├── docs/ai/                      # Capa 1: Contexto vivo de código (15 archivos)
│
├── dashpos_app/                  # Aplicación Flutter Multiplataforma (Mobile/Web)
│   ├── android/
│   ├── web/
│   ├── ios/
│   ├── lib/
│   │   ├── main.dart             # Punto de entrada e inicialización de servicios
│   │   ├── core/                 # Infraestructura compartida y transversal
│   │   │   ├── constants/        # Tokens de color, strings, assets
│   │   │   ├── network/          # Configuración de Dio, interceptores
│   │   │   ├── router/           # Configuración de go_router y guardas de rol
│   │   │   ├── theme/            # AppTheme, soporte de branding empresarial
│   │   │   └── utils/            # Formateadores de moneda, fechas, validadores
│   │   │
│   │   └── features/             # Módulos del sistema (Clean Architecture)
│   │       ├── auth/             # Login, Onboarding, Invitación Cajero
│   │       ├── pos/              # Scanner, Carrito, Ticket Digital, Price Check
│   │       ├── inventory/        # Catálogo, Lotes de Compra, Transferencias
│   │       ├── dashboard/        # KPI Cards, Chart Slots, Filtros, PDF Viewer
│   │       └── settings/         # Gestión de cajeros, branding de negocio
│   │
│   ├── test/                     # Pruebas unitarias y de widgets en Flutter
│   └── pubspec.yaml
│
└── dashpos_backend/              # Microservicio Analítico FastAPI (Python)
    ├── app/
    │   ├── main.py               # Instancia FastAPI y registro de routers
    │   ├── core/
    │   │   ├── config.py         # Variables de entorno y configuración
    │   │   └── firebase.py       # Inicialización de firebase-admin SDK
    │   ├── schemas/              # DTOs Pydantic (Request y Response)
    │   │   ├── analytics_dto.py
    │   │   ├── pdf_dto.py
    │   │   └── notification_dto.py
    │   ├── routers/              # Endpoints HTTP
    │   │   ├── analytics.py      # /analytics
    │   │   ├── pdf.py            # /pdf
    │   │   └── notify.py         # /notify-stock
    │   └── services/             # Lógica pura de análisis y generación
    │       ├── analytics_service.py # Lógica de agregación Pandas + Plotly
    │       ├── pdf_service.py       # Ensamblador de reportes ReportLab
    │       └── notification_service.py # Envío de alertas FCM
    ├── tests/                    # Tests de endpoints y transformaciones de datos
    ├── requirements.txt
    └── Dockerfile
```

---

## 2. Anatomía de una Feature en Flutter (`lib/features/X/`)

Cada feature debe implementar obligatoriamente la separación en tres capas:

```
feature_name/
├── data/
│   ├── datasources/        # Clases que interactúan directamente con Firestore o Dio
│   ├── models/             # Modelos serializables (fromJson / toJson)
│   └── repositories/       # Implementación concreta del repositorio del dominio
├── domain/
│   ├── entities/           # Clases inmutables de negocio (Equatable)
│   ├── repositories/       # Contratos abstractos de repositorios
│   └── use_cases/          # Clases ejecutables atómicas (un caso de uso por archivo)
└── presentation/
    ├── bloc/               # State, Event y Bloc de la feature
    ├── pages/              # Pantallas completas declaradas en go_router
    └── widgets/            # Subcomponentes y widgets reutilizables de la feature
```
