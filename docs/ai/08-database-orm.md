# 08-DATABASE-ORM.md — DashPos
> **Capa 1: Contexto Vivo de Código | Documento 08**

---

## 1. Esquema de Acceso a Firestore

Se utiliza Cloud Firestore en modo nativo. Todas las colecciones viven bajo el árbol jerárquico del negocio para garantizar el aislamiento multi-tenant:

```
businesses/{businessId}/
   ├── products/{productId}
   ├── categories/{categoryId}
   ├── purchase_batches/{batchId}
   ├── stock_transfers/{transferId}
   ├── sales/{saleId}/items/{itemId}
   ├── invitation_codes/{codeId}
   └── dashboard_configs/default
```

---

## 2. Índices Compuestos Necesarios

Para garantizar consultas eficientes sin degradación de latencia:
1. `products`: `businessId` (Ascendente) + `categoryId` (Ascendente) + `isActive` (Ascendente).
2. `sales`: `businessId` (Ascendente) + `confirmedAt` (Descendente) + `status` (Ascendente).
3. `purchase_batches`: `productId` (Ascendente) + `purchasedAt` (Descendente).
4. `invitation_codes`: `code` (Ascendente) + `status` (Ascendente) + `expiresAt` (Descendente).

---

## 3. Transacciones y Concurrencia

- **Confirmación de Venta:** Debe ejecutarse bajo una transacción de Firestore (`runTransaction`). Si dos cajeros venden la última unidad en el mismo milisegundo, la transacción detectará el conflicto y evitará inconsistencias.
- **Soft Deletes:** La eliminación de registros nunca usa `.delete()`. Actualiza el campo `isActive: false`, `deletedAt: Timestamp.now()`, y `deletionReason: reason ?? "No registra"`.
