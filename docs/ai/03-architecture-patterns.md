# 03-ARCHITECTURE-PATTERNS.md — DashPos
> **Capa 1: Contexto Vivo de Código | Documento 03**

---

## 1. Clean Architecture en Flutter

El cliente Flutter sigue estrictamente el principio de inversión de dependencias:

```
[ Presentation (BLoC / UI) ] ──► [ Domain (Use Cases / Entities) ] ◄── [ Data (Repositories / Datasources) ]
```

### Reglas de Dependencia:
1. **Domain no depende de nadie:** No contiene imports de Firebase, Dio ni paquetes de UI. Solo Dart puro y `equatable`.
2. **Data implementa a Domain:** `ProductRepositoryImpl` implementa `ProductRepository`. Convierte `ProductModel` (JSON/Firestore) en `ProductEntity`.
3. **Presentation consulta a Domain:** Los Blocs solo inyectan Casos de Uso (`GetProductsUseCase`, `ConfirmSaleUseCase`), nunca repositorios directos ni datasources.

---

## 2. Gestión de Estado: BLoC Pattern

Se prohíbe el uso de `setState` para lógica de negocio o de `ChangeNotifier`/`Provider`.

### Estructura Canónica de un BLoC:
1. **Event (`equatable`):** Acciones disparadas por el usuario o eventos del sistema (ej: `ScanProductEvent`, `ConfirmSaleEvent`).
2. **State (`equatable`):** Estados inmutables emitidos hacia la UI (ej: `SaleInitial`, `SaleLoading`, `SaleSuccess`, `SaleFailure`).
3. **Bloc:** Recibe eventos, ejecuta los casos de uso correspondientes y emite nuevos estados mediante `emit()`.

---

## 3. Patrón de Microservicio en FastAPI

El backend de analítica sigue una arquitectura en capas desacoplada:
1. **Router:** Valida payloads con Pydantic, maneja códigos HTTP y delega inmediatamente al servicio.
2. **Service:** Contiene la lógica matemática, filtrado con Pandas, generación de gráficas Plotly y construcción del PDF.
3. **Core / Firebase:** Provee acceso autenticado a Firestore mediante credenciales de servicio administradas.
