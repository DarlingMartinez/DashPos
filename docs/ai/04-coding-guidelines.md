# 04-CODING-GUIDELINES.md — DashPos
> **Capa 1: Contexto Vivo de Código | Documento 04**

---

## 1. Guías de Código para Dart / Flutter

- **Convención de Nombrado:**
  - Archivos: `snake_case.dart` (ej: `product_card_widget.dart`).
  - Clases, Enums, Typedefs: `UpperCamelCase` (ej: `ProductRepositoryImpl`).
  - Variables, Métodos, Parámetros: `lowerCamelCase` (ej: `stockEstante`).
  - Constantes: `lowerCamelCase` o `kConstantName` (ej: `defaultCurrency`).

- **Inmutabilidad y Tipado Estricto:**
  - Se prohíbe el uso de `dynamic` salvo excepciones en serialización JSON pura.
  - Toda entidad o estado de BLoC debe ser inmutable (`@immutable`) y extender de `Equatable`.
  - Preferir constructores `const` siempre que sea posible para optimizar el árbol de widgets.

- **Manejo de Nulos (Sound Null Safety):**
  - No usar el operador de aserción forzada `!` a menos que esté protegido por un chequeo explícito inmediatamente superior.
  - Campos opcionales deben tener valores de respaldo o fallback claros (ej: `deletionReason ?? "No registra"`).

---

## 2. Guías de Código para Python / FastAPI

- **Convención de Nombrado:**
  - Archivos y paquetes: `snake_case.py` (ej: `analytics_service.py`).
  - Clases y Modelos Pydantic: `UpperCamelCase` (ej: `AnalyticsRequestDTO`).
  - Funciones, Métodos y Variables: `snake_case` (ej: `calculate_net_profit`).
  - Constantes globales: `UPPER_SNAKE_CASE` (ej: `DEFAULT_CURRENCY = "COP"`).

- **Tipado Estricto (Type Hinting):**
  - Toda función o método debe especificar tipos de entrada y retorno (usando `typing` o tipos nativos de Python 3.11+).
  - Validar todos los payloads mediante Pydantic v2 schemas.

- **Buenas Prácticas con Pandas:**
  - Evitar bucles iterativos `for index, row in df.iterrows()`. Usar operaciones vectorizadas y agrupaciones nativas (`groupby`, `agg`, `sum`).
  - Manejo de valores nulos con `.fillna(0)` o conversiones seguras para prevenir errores en cálculo de métricas financieras.
