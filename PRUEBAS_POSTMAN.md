# Guía de Pruebas con Postman - FactuMarket

## URLs de los Servicios

- **Clientes**: http://localhost:3001
- **Facturas**: http://localhost:3002
- **Auditoría**: http://localhost:3003

## 1. Health Checks (Verificar que todo esté corriendo)

### 1.1 Health Check - Clientes
```
GET http://localhost:3001/health
```
**Respuesta esperada**: `{"status":"ok"}`

### 1.2 Health Check - Facturas
```
GET http://localhost:3002/health
```
**Respuesta esperada**: `{"status":"ok"}`

### 1.3 Health Check - Auditoría
```
GET http://localhost:3003/health
```
**Respuesta esperada**: `{"status":"ok"}`

---

## 2. Servicio de Clientes

### 2.1 Crear un Cliente
```
POST http://localhost:3001/api/clientes
Content-Type: application/json

{
  "cliente": {
    "nombre_razon_social": "ACME Corporation S.A.",
    "identificacion": "900123456",
    "correo": "contacto@acme.com",
    "direccion": "Av. Principal 123, Bogotá"
  }
}
```
**Respuesta esperada (201)**: Cliente creado con ID, estado ACTIVO, y fecha_registro

### 2.2 Listar Todos los Clientes
```
GET http://localhost:3001/api/clientes
```

### 2.3 Consultar un Cliente Específico
```
GET http://localhost:3001/api/clientes/1
```
**Nota**: Reemplaza `1` con el ID del cliente creado

### 2.4 Actualizar un Cliente
```
PUT http://localhost:3001/api/clientes/1
Content-Type: application/json

{
  "cliente": {
    "correo": "nuevo@acme.com",
    "direccion": "Nueva dirección 456"
  }
}
```

### 2.5 Listar Solo Clientes Activos
```
GET http://localhost:3001/api/clientes?estado=ACTIVO
```

---

## 3. Servicio de Facturas

### 3.1 Crear una Factura (Valida que el Cliente Exista)
```
POST http://localhost:3002/api/facturas
Content-Type: application/json

{
  "factura": {
    "cliente_id": 1,
    "monto": 2500000.50,
    "descripcion": "Consultoría de desarrollo de software - Octubre 2025"
  }
}
```
**Respuesta esperada (201)**:
- Factura creada con número generado automáticamente (formato: FAC-YYYYMMDD-NNNN)
- Estado PENDIENTE
- Fecha de emisión automática
- **Valida contra el servicio de clientes que el cliente_id exista**

### 3.2 Crear Factura con Cliente Inexistente (Debe Fallar)
```
POST http://localhost:3002/api/facturas
Content-Type: application/json

{
  "factura": {
    "cliente_id": 999,
    "monto": 1000000,
    "descripcion": "Esta factura debe fallar"
  }
}
```
**Respuesta esperada (422)**: Error indicando que el cliente no existe

### 3.3 Consultar una Factura
```
GET http://localhost:3002/api/facturas/1
```

### 3.4 Listar Todas las Facturas
```
GET http://localhost:3002/api/facturas
```

### 3.5 Filtrar Facturas por Rango de Fechas
```
GET http://localhost:3002/api/facturas?fecha_inicio=2025-10-01&fecha_fin=2025-10-31
```

### 3.6 Filtrar Facturas por Estado
```
GET http://localhost:3002/api/facturas?estado=PENDIENTE
```

### 3.7 Actualizar Estado de una Factura
```
PUT http://localhost:3002/api/facturas/1
Content-Type: application/json

{
  "factura": {
    "estado": "EMITIDA"
  }
}
```

---

## 4. Servicio de Auditoría

### 4.1 Listar Todos los Eventos de Auditoría
```
GET http://localhost:3003/api/auditoria
```
**Respuesta**: Array de eventos registrados de todos los servicios

### 4.2 Filtrar Eventos por Servicio - Clientes
```
GET http://localhost:3003/api/auditoria?servicio=clientes
```

### 4.3 Filtrar Eventos por Servicio - Facturas
```
GET http://localhost:3003/api/auditoria?servicio=facturas
```

### 4.4 Filtrar Eventos por Estado Exitoso
```
GET http://localhost:3003/api/auditoria?estado=exito
```

### 4.5 Filtrar Eventos por Estado de Error
```
GET http://localhost:3003/api/auditoria?estado=error
```

### 4.6 Filtrar Eventos por Rango de Fechas
```
GET http://localhost:3003/api/auditoria?fecha_inicio=2025-10-31T00:00:00&fecha_fin=2025-10-31T23:59:59
```

### 4.7 Consultar un Evento Específico
```
GET http://localhost:3003/api/auditoria/{id}
```
**Nota**: Reemplaza `{id}` con el ID del evento

---

## 5. Flujo Completo de Prueba (Orden Recomendado)

### Paso 1: Health Checks
Verificar que los 3 servicios respondan OK

### Paso 2: Crear Cliente
```
POST http://localhost:3001/api/clientes
{
  "cliente": {
    "nombre_razon_social": "Tech Solutions S.A.S.",
    "identificacion": "900555777",
    "correo": "admin@techsolutions.com",
    "direccion": "Cra 15 # 93-45, Bogotá"
  }
}
```
**Guardar el ID retornado** (ejemplo: `"id": 1`)

### Paso 3: Verificar Auditoría del Cliente
```
GET http://localhost:3003/api/auditoria?servicio=clientes&accion=create
```
Debe mostrar el evento de creación del cliente

### Paso 4: Crear Factura
```
POST http://localhost:3002/api/facturas
{
  "factura": {
    "cliente_id": 1,
    "monto": 5000000,
    "descripcion": "Desarrollo de aplicación web - Sprint 1"
  }
}
```
Este endpoint:
- Validará que el cliente con ID 1 existe (llama al servicio de clientes)
- Generará número de factura automáticamente
- Registrará el evento en auditoría

### Paso 5: Verificar Auditoría de la Factura
```
GET http://localhost:3003/api/auditoria?servicio=facturas&accion=create
```

### Paso 6: Listar Facturas del Mes Actual
```
GET http://localhost:3002/api/facturas?fecha_inicio=2025-10-01&fecha_fin=2025-10-31
```

### Paso 7: Probar Validación de Cliente Inexistente
```
POST http://localhost:3002/api/facturas
{
  "factura": {
    "cliente_id": 99999,
    "monto": 1000000,
    "descripcion": "Esta debe fallar"
  }
}
```
**Debe retornar error 422**: "el cliente no existe o no está disponible"

### Paso 8: Verificar Evento de Error en Auditoría
```
GET http://localhost:3003/api/auditoria?estado=error
```

---

## 6. Casos de Prueba Adicionales

### 6.1 Validación de Correo Electrónico (Cliente)
```
POST http://localhost:3001/api/clientes
{
  "cliente": {
    "nombre_razon_social": "Test Corp",
    "identificacion": "900111222",
    "correo": "correo_invalido",
    "direccion": "Calle 1"
  }
}
```
**Debe fallar**: formato de correo inválido

### 6.2 Monto Negativo en Factura
```
POST http://localhost:3002/api/facturas
{
  "factura": {
    "cliente_id": 1,
    "monto": -1000,
    "descripcion": "Test monto negativo"
  }
}
```
**Debe fallar**: monto debe ser mayor que 0

### 6.3 Cliente Duplicado
```
POST http://localhost:3001/api/clientes
{
  "cliente": {
    "nombre_razon_social": "Otra Empresa",
    "identificacion": "900555777",
    "correo": "otro@test.com"
  }
}
```
**Debe fallar**: identificación ya existe

---

## 7. Colección de Postman (JSON)

Para importar en Postman, puedes usar este JSON básico o las requests anteriores una por una.

**Tip**: Guarda el proyecto completo y usa las variables de entorno en Postman:
- `BASE_URL_CLIENTES`: http://localhost:3001
- `BASE_URL_FACTURAS`: http://localhost:3002
- `BASE_URL_AUDITORIA`: http://localhost:3003

---

## 8. Comandos curl Alternativos

Si prefieres usar curl desde la terminal:

```bash
# Health checks
curl http://localhost:3001/health
curl http://localhost:3002/health
curl http://localhost:3003/health

# Crear cliente
curl -X POST http://localhost:3001/api/clientes \
  -H "Content-Type: application/json" \
  -d '{"cliente": {"nombre_razon_social": "Test S.A.", "identificacion": "900123456", "correo": "test@test.com", "direccion": "Calle 1"}}'

# Crear factura
curl -X POST http://localhost:3002/api/facturas \
  -H "Content-Type: application/json" \
  -d '{"factura": {"cliente_id": 1, "monto": 1000000, "descripcion": "Test"}}'

# Ver auditoría
curl http://localhost:3003/api/auditoria
```

---

## 9. Verificación de Funcionalidades Clave

✅ **Microservicios independientes**: Cada servicio tiene su propia base de datos
✅ **Comunicación HTTP entre servicios**: Facturas valida clientes vía HTTP
✅ **Validaciones**: Clientes y facturas tienen validaciones completas
✅ **Auditoría centralizada**: Todos los eventos se registran en MongoDB
✅ **Auto-generación**: Números de factura se generan automáticamente
✅ **Filtros y búsquedas**: Por fechas, estado, servicio
✅ **Clean Architecture**: Separación de capas en cada servicio
✅ **Health endpoints**: Monitoreo de estado de servicios

---

## 10. Pruebas Unitarias

Para ejecutar las pruebas unitarias:

```bash
# Servicio de Clientes
cd clientes-service
bundle exec rspec

# Servicio de Facturas
cd facturas-service
bundle exec rspec
```

**Ubicación de las pruebas**:
- `clientes-service/spec/models/cliente_spec.rb`
- `facturas-service/spec/models/factura_spec.rb`
