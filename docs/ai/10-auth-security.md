# 10-AUTH-SECURITY.md — DashPos
> **Capa 1: Contexto Vivo de Código | Documento 10**

---

## 1. Mecanismo de Autenticación y Autorización

DashPos utiliza **Firebase Authentication** complementado con Custom Claims y verificación de documentos en Firestore.

### 1. Custom Claims en el JWT
Al iniciar sesión, el token de usuario contiene:
```json
{
  "businessId": "uuid-del-negocio",
  "role": "ADMIN" // o "CASHIER"
}
```

### 2. Guardas de Navegación en Flutter (`go_router`)
- El router evalúa el estado de autenticación y el rol antes de permitir la transición a cualquier ruta:
  - Si un usuario no autenticado intenta acceder a rutas `/admin/*` o `/cashier/*`, es redirigido inmediatamente a `/welcome`.
  - Si un usuario con rol `CASHIER` intenta acceder a una ruta prefijada con `/admin`, es interceptado y redirigido a `/cashier/pos`.
  - Si un usuario con rol `ADMIN` ingresa a la app, su ruta por defecto es `/admin/inventory`.

---

## 2. Reglas de Seguridad en Firestore (`firestore.rules`)

```javascript
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    
    function isAuthenticated() {
      return request.auth != null;
    }
    
    function belongsToBusiness(businessId) {
      return isAuthenticated() && request.auth.token.businessId == businessId;
    }
    
    function isAdmin(businessId) {
      return belongsToBusiness(businessId) && request.auth.token.role == 'ADMIN';
    }

    match /businesses/{businessId}/{document=**} {
      allow read, write: if belongsToBusiness(businessId);
    }
    
    match /businesses/{businessId}/dashboard_configs/{config} {
      allow read, write: if isAdmin(businessId);
    }
  }
}
```
