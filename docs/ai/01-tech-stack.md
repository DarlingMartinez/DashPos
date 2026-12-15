# 01-TECH-STACK.md — DashPos
> **Capa 1: Contexto Vivo de Código | Documento 01**

---

## 1. Stack Tecnológico Estandarizado

Este proyecto utiliza exclusivamente las tecnologías aprobadas en el **Tech Fence** de la Capa 0 (`ARCH_SKELETON.md`).

### 📱 Frontend Multiplataforma (Mobile & Web)
- **Framework:** Flutter 3.x / Dart 3.x
- **Gestor de Estado Único:** `flutter_bloc` (^8.1.3) + `equatable` (^2.0.5)
- **Enrutamiento:** `go_router` (^13.x)
- **Captura / Escaneo:** `mobile_scanner` (^5.x)
- **Cliente HTTP:** `dio` (^5.x)
- **Servicios Firebase:** `firebase_core`, `firebase_auth`, `cloud_firestore`, `firebase_messaging`
- **Renderizado Visual:** `flutter_svg`, `intl`, `share_plus`, `webview_flutter` (para gráficas interactivas Plotly en móvil y soporte Web)

### 🐍 Backend Analítico & Microservicios
- **Lenguaje:** Python 3.11+
- **Framework Web:** FastAPI (^0.110.0) + Uvicorn
- **Validación de Datos:** Pydantic v2
- **Motor de Datos (Analytics):** `pandas` (^2.2.0) + `numpy`
- **Visualización de Datos:** `plotly` (^5.20.0)
- **Generación de Reportes PDF:** `reportlab` (^4.1.0) + `kaleido` (exportación de gráficas Plotly a PNG)
- **SDK Cloud:** `firebase-admin` (^6.5.0), `google-cloud-firestore`

### ☁️ Infraestructura & Persistencia
- **Base de Datos Operativa:** Google Cloud Firestore (Modo Nativo, NoSQL jerárquico multi-tenant)
- **Autenticación:** Firebase Authentication (Email/Password + Claims personalizados)
- **Hosting Web:** Firebase Hosting (para la versión Flutter Web visible por reclutadores)
- **Contenedores & Ejecución Backend:** Google Cloud Run (Serverless, auto-scaling)
- **Alertas Push:** Firebase Cloud Messaging (FCM HTTP v1)

---

## 2. Compatibilidad de Plataformas

| Plataforma | Estado | Propósito Principal |
|---|---|---|
| **Android** | Primario | Terminal POS en mano, uso de cámara como lector de barras, notificaciones push |
| **Web** | Primario | Acceso de escritorio para el Administrador y portafolio online para reclutadores |
| **iOS** | Secundario | Compatible nativamente mediante compilación en macOS |
