# 00-PROJECT-OVERVIEW.md — DashPos
> **Capa 1: Contexto Vivo de Código | Documento 00**

---

## 1. Misión y Propósito del Software

**DashPos** es una solución integral y multiplataforma (**Mobile + Web**) de gestión comercial, Punto de Venta (POS) y Business Intelligence diseñada para negocios medianos y comercios independientes. 

El sistema fue concebido bajo dos objetivos estratégicos:
1. **Solución Real para Negocios:** Proporcionar control riguroso de inventario en dos zonas físicas (Estante vs. Trastienda), registro ágil de ventas mediante escaneo de SKU por cámara o lector, cálculo de rentabilidad real por lote de compra (bultos/pacas) y dashboards analíticos exportables en PDF.
2. **Portafolio Profesional de Alto Impacto:** Servir como proyecto insignia en la hoja de vida para roles de **Desarrollo de Software Fullstack y Análisis de Datos**, demostrando dominio en Flutter (Clean Architecture, BLoC, Web+Mobile), Python (FastAPI, Pandas, Plotly, ReportLab), Cloud/NoSQL (Firebase Firestore Multi-tenant) y preparación arquitectónica para Big Data (Google BigQuery).

---

## 2. Roles del Sistema

| Rol | Entorno Primario | Responsabilidades y Permisos |
|---|---|---|
| **Administrador (`ADMIN`)** | Móvil / Web | Control total: gestión de inventario, registro de compras y lotes, traspasos de stock, visualización y configuración de dashboards analíticos, exportación de reportes PDF, configuración de branding y gestión de cajeros. |
| **Cajero (`CASHIER`)** | Móvil / Tablet | Operación de caja: escaneo de productos por cámara/lector, gestión de carrito editable, consulta de precios (Price Check), confirmación de ventas con generación de ticket digital e historial de ventas acotado. Sin acceso a datos sensibles de inversión o inventario general. |

---

## 3. Topología de la Solución

```
   ┌──────────────────────────────────────────────────────────────┐
   │             Flutter Multiplatform Client                     │
   │  (Web: Demo Reclutadores / Backoffice | Mobile: POS Cámara)  │
   └───────────────┬───────────────────────────────┬──────────────┘
                   │                               │
        Transacciones CRUD / Auth                  │ Peticiones Analíticas / PDF
                   ▼                               ▼
       ┌──────────────────────┐        ┌──────────────────────────────┐
       │   Firebase Platform  │◄───────┤    FastAPI Analytics Service │
       │  - Firestore Multi-T │ (Sync) │         (Python 3.11+)       │
       │  - Firebase Auth     │        │  - Agregaciones con Pandas   │
       │  - Cloud Messaging   │        │  - Generación Plotly Figures │
       └──────────────────────┘        │  - Renderizado PDF ReportLab │
                                       └──────────────┬───────────────┘
                                                      │ (Extensión Futura / ETL)
                                                      ▼
                                       ┌──────────────────────────────┐
                                       │   Google BigQuery Warehouse  │
                                       └──────────────────────────────┘
```

---

## 4. Filosofía de Desarrollo SDAP

Toda interacción de desarrollo y asistencia de IA en este proyecto está gobernada por la metodología **Spec-Driven Agentic Programming (SDAP)**:
- **Capa 0 (`.sdap/`):** Gobernanza inmutable que ningún cambio puede transgredir sin un ciclo formal de Inception.
- **Capa 1 (`docs/ai/`):** Contexto vivo y manual de operaciones del código fuente para garantizar código limpio, tipado estricto y sin alucinaciones técnicas.
