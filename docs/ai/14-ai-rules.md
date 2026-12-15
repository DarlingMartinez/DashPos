# 14-AI-RULES.md — DashPos
> **Capa 1: Contexto Vivo de Código | Documento 14**
> **ESTATUTO DE GUARDRAILS PARA AGENTES AUTÓNOMOS DE IA**

---

## 1. Prohibiciones Absolutas (Violaciones de Gobernanza)

1. **PROHIBIDO inventar gestores de estado:** Solo se permite `flutter_bloc`. Está terminantemente prohibido proponer, importar o mezclar `Provider`, `Riverpod`, `GetX`, `MobX` o llamadas descontroladas a `setState` para lógica de negocio.
2. **PROHIBIDO alterar la Valla Tecnológica (Tech Fence):** No modifiques `pubspec.yaml` ni `requirements.txt` para agregar paquetes arbitrarios sin instrucción explícita del desarrollador.
3. **PROHIBIDO romper el aislamiento Multi-Tenant:** Ninguna consulta a Firestore puede omitir el `businessId`. Queda prohibido escribir o leer colecciones globales fuera de `businesses/{businessId}/`.
4. **PROHIBIDO modificar la regla de stock 0:** En el escaneo POS, si un producto tiene stock 0, se debe emitir una advertencia, pero **NUNCA** bloquear la venta (R-12 inmutable).
5. **PROHIBIDO hardcodear colores:** Todos los estilos deben utilizar los tokens semánticos de `AppColors` o los colores inyectados de branding (`primaryColor`, `secondaryColor`).
6. **PROHIBIDO inventar rutas huérfanas:** Toda navegación debe estar explícitamente declarada en `.sdap/SCREEN_FLOW.md` y pasar por `go_router`.
7. **PROHIBIDO dejar código muerto o inconcluso:** Cero comentarios tipo `// TODO: implementar después`, mocks silenciosos o bloques de código comentados. Toda implementación solicitada debe ser completa, tipada y funcional.

---

## 2. Directivas de Ejecución Atómica

- Antes de generar o editar código, el agente debe verificar el payload multidimensional SDAP:
  $$\text{Alcance} = \text{Caso de Uso} \cap \text{Diagrama de Secuencia} \cap \text{Contrato de Datos} \cap \text{Guardrails}$$
- Si un requisito funcional o contrato es ambiguo, el agente debe **detenerse inmediatamente y solicitar aclaración** en lugar de hacer suposiciones lógicas.
- Si una tarea atómica requiere tocar un archivo fuera del alcance delimitado en el prompt, el agente debe advertirlo antes de proceder.
