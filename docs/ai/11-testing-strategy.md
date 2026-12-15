# 11-TESTING-STRATEGY.md — DashPos
> **Capa 1: Contexto Vivo de Código | Documento 11**

---

## 1. Estrategia de Pruebas en Flutter

- **Pruebas Unitarias de Lógica y Casos de Uso:**
  - Archivos: `test/features/X/domain/use_cases/`.
  - Herramientas: `test`, `mocktail`.
  - Objetivo: Verificar que los cálculos de rentabilidad, validaciones de stock y transformaciones no dependan de APIs externas.

- **Pruebas de BLoC:**
  - Herramientas: `bloc_test`.
  - Estructura canónica:
    ```dart
    blocTest<SaleBloc, SaleState>(
      'emite [SaleLoading, SaleConfirmed] cuando la venta es exitosa',
      build: () => SaleBloc(mockConfirmSaleUseCase),
      act: (bloc) => bloc.add(ConfirmSaleEvent(cartItems)),
      expect: () => [isA<SaleLoading>(), isA<SaleConfirmed>()],
    );
    ```

- **Pruebas de Widgets y UI:**
  - Verificar renderizado correcto de la matriz de 4 estados (Loading, Data, Empty, Error).

---

## 2. Estrategia de Pruebas en FastAPI (Python)

- **Framework:** `pytest` + `httpx.AsyncClient`.
- **Pruebas de Analytics y Pandas:**
  - Verificar que el cálculo de `ROI`, `Margen Bruto`, `Ganancia Neta` y agregaciones por categoría sea matemáticamente exacto con datasets de prueba conocidos.
  - Asegurar que no existan excepciones por división entre cero (`ZeroDivisionError`) cuando la venta total o el costo sea cero.
- **Pruebas de Generación de PDF:**
  - Validar que el endpoint `/pdf` retorne código HTTP 200, header `Content-Type: application/pdf` y un stream de bytes válido.
