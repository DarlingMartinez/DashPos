# 09-ERROR-HANDLING.md — DashPos
> **Capa 1: Contexto Vivo de Código | Documento 09**

---

## 1. Manejo de Errores en Flutter (Failure Pattern)

El cliente Flutter utiliza una jerarquía de clases `Failure` que extiende de `Equatable`:

```dart
abstract class Failure extends Equatable {
  final String message;
  const Failure(this.message);

  @override
  List<Object?> get props => [message];
}

class ServerFailure extends Failure {
  const ServerFailure([String message = 'Ocurrió un error en el servidor']) : super(message);
}

class NetworkFailure extends Failure {
  const NetworkFailure([String message = 'Verifica tu conexión a internet']) : super(message);
}

class AuthFailure extends Failure {
  const AuthFailure(super.message);
}

class InventoryFailure extends Failure {
  const InventoryFailure(super.message);
}
```

### Reglas de Presentación:
- Los métodos de repositorio capturan excepciones de bajo nivel (`FirebaseException`, `DioException`) y retornan tipos seguros o lanzan subclases de `Failure`.
- La capa de presentación (`BLoC`) nunca muestra trazas técnicas de error (`stack trace`) al usuario; traduce los fallos en mensajes comprensibles para el usuario de tienda.

---

## 2. Manejo de Errores en FastAPI (Python)

- Utilizar `HTTPException` con códigos de estado estándar de la RFC:
  - `400 Bad Request`: Parámetros o filtros incoherentes.
  - `401 Unauthorized`: Token de acceso no provisto o inválido.
  - `404 Not Found`: Negocio, producto o recurso no existente.
  - `422 Unprocessable Entity`: Fallo de validación semántica en esquemas Pydantic.
  - `500 Internal Server Error`: Errores no controlados, capturados mediante un handler global con logging estructurado.
