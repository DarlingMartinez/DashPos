# 12-DEPENDENCIES.md — DashPos
> **Capa 1: Contexto Vivo de Código | Documento 12**

---

## 1. Registro Central de Dependencias

Cualquier adición de librerías debe estar justificada y respetar el **Tech Fence** inmutable.

### Dependencias Principales en Flutter (`pubspec.yaml`)
- `flutter_bloc` & `equatable`: Gestión de estados predecibles y sin efectos colaterales.
- `go_router`: Navegación declarativa multiplataforma (Mobile + Web deep links).
- `mobile_scanner`: Soporte nativo de escáner por hardware de cámara en dispositivos móviles.
- `dio`: Cliente HTTP robusto con interceptores para comunicación con FastAPI.
- `firebase_core`, `cloud_firestore`, `firebase_auth`, `firebase_messaging`: Infraestructura NoSQL y autenticación.
- `intl`: Formateo de fechas y monedas locales (COP, USD).
- `shimmer`: Renderizado de skeletons para el estado Loading.
- `webview_flutter`: Renderizado interactivo de figuras Plotly JSON en cliente móvil (complementado en Web por contenedor HTML nativo).

### Dependencias Principales en Python (`requirements.txt`)
- `fastapi` & `uvicorn`: Framework web asíncrono y servidor ASGI de alto rendimiento.
- `pydantic`: Validación de contratos de entrada/salida.
- `pandas` & `numpy`: Motor de cálculo vectorial y agregación analítica de datos.
- `plotly`: Librería de visualización de datos de nivel profesional.
- `reportlab`: Motor de generación programática de documentos PDF.
- `kaleido`: Compilación de figuras Plotly interactivas a imágenes estáticas PNG para inserción en PDF.
- `firebase-admin`: Acceso autenticado y seguro al ecosistema Google Cloud / Firestore.

---

## 2. Política de Actualización
- Se congelan las versiones mayores (`major versions`) para evitar incompatibilidades en compilación.
- Prohibido agregar paquetes de UI no aprobados que introduzcan patrones de diseño ajenos a la paleta empresarial.
