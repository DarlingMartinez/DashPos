# 13-HOW-TO-ADD-FEATURES.md — DashPos
> **Capa 1: Contexto Vivo de Código | Documento 13**

---

## 1. Protocolo Estandarizado para Agregar una Feature

Cuando un agente de IA o desarrollador deba incorporar una nueva funcionalidad, debe ejecutar estrictamente este algoritmo de 6 pasos:

### Paso 1: Verificación de Gobernanza (Capa 0)
1. Confirmar que la funcionalidad cuenta con un caso de uso registrado en `.sdap/USE_CASES.md`.
2. Verificar que los modelos de datos y DTOs requeridos existen en `.sdap/DATA_MINDMAP.md`.
3. Revisar la ruta declarativa en `.sdap/SCREEN_FLOW.md` y la secuencia técnica en `.sdap/INTERFACE_FLOW.md`.

### Paso 2: Definición de Dominio en Flutter (`features/X/domain/`)
1. Crear la Entidad de negocio inmutable (`XEntity extends Equatable`).
2. Declarar el contrato abstracto del repositorio (`abstract class XRepository`).
3. Implementar el Caso de Uso ejecutable (`class DoSomethingUseCase`).

### Paso 3: Implementación de Datos en Flutter (`features/X/data/`)
1. Diseñar el modelo de datos con serializadores (`XModel.fromJson`, `XModel.fromFirestore`).
2. Implementar el datasource (llamada a Firestore o endpoint FastAPI via Dio).
3. Implementar el repositorio concreto (`XRepositoryImpl`).

### Paso 4: Capa de Presentación en Flutter (`features/X/presentation/`)
1. Declarar Eventos y Estados en el BLoC (`XBloc`, `XEvent`, `XState`).
2. Implementar la pantalla (`XPage`) y subcomponentes (`XWidget`).
3. Registrar la ruta correspondiente en `lib/core/router/app_router.dart`.

### Paso 5: Backend en FastAPI (Si requiere cómputo o analítica)
1. Definir los esquemas Pydantic en `app/schemas/`.
2. Implementar la función de cálculo/procesamiento en `app/services/`.
3. Exponer y documentar el endpoint en `app/routers/`.

### Paso 6: Sincronización Inversa (*Reverse Sync*)
Si la feature modificó dependencias, rutas o contratos, actualizar inmediatamente el archivo correspondiente en `docs/ai/`.
