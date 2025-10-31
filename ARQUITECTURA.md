# Arquitectura del Sistema de Facturación Electrónica - FactuMarket

## 1. Visión General de la Arquitectura

El sistema está diseñado siguiendo una arquitectura de microservicios, donde cada servicio tiene responsabilidades específicas y se comunica con otros servicios a través de APIs REST. La arquitectura aplica principios de **Clean Architecture** y el patrón **MVC** para la exposición de endpoints.

### 1.1. Microservicios Implementados

```
┌─────────────────────────────────────────────────────────────────┐
│                    Sistema FactuMarket                          │
├─────────────────────────────────────────────────────────────────┤
│                                                                 │
│  ┌──────────────┐     ┌──────────────┐     ┌──────────────┐   │
│  │   Servicio   │     │   Servicio   │     │   Servicio   │   │
│  │  de Clientes │────▶│ de Facturas  │────▶│ de Auditoría │   │
│  │  (Puerto     │     │  (Puerto     │     │  (Puerto     │   │
│  │   3001)      │     │   3002)      │     │   3003)      │   │
│  └──────┬───────┘     └──────┬───────┘     └──────┬───────┘   │
│         │                    │                    │           │
│         ▼                    ▼                    ▼           │
│  ┌──────────────────────────────────────────────────────────┐ │
│  │              PostgreSQL              │     MongoDB       │ │
│  │         (Clientes y Facturas)        │   (Auditoría)    │ │
│  └──────────────────────────────────────────────────────────┘ │
└─────────────────────────────────────────────────────────────────┘
```

## 2. Descripción de los Microservicios

### 2.1. Servicio de Clientes (Puerto 3001)

**Responsabilidad**: Gestión de información de clientes.

**Tecnologías**:
- Ruby on Rails 7.1 (API Mode)
- PostgreSQL (Persistencia transaccional)
- HTTParty (Comunicación HTTP)

**Endpoints**:
- `POST /api/clientes` - Registrar un nuevo cliente
- `GET /api/clientes/:id` - Consultar cliente por ID
- `GET /api/clientes` - Listar clientes activos
- `GET /health` - Health check

**Validaciones de Negocio**:
- Nombre/razón social requerido (máx. 200 caracteres)
- Identificación única y requerida
- Formato de correo válido
- Estado válido (ACTIVO/INACTIVO)

**Integración con otros servicios**:
- Registra eventos en el Servicio de Auditoría para cada operación (crear, consultar, listar)

### 2.2. Servicio de Facturas (Puerto 3002)

**Responsabilidad**: Creación y gestión de facturas electrónicas.

**Tecnologías**:
- Ruby on Rails 8.0 (API Mode)
- PostgreSQL (Persistencia transaccional)
- HTTParty (Comunicación HTTP)

**Endpoints**:
- `POST /api/facturas` - Crear nueva factura
- `GET /api/facturas/:id` - Consultar factura por ID
- `GET /api/facturas` - Listar facturas con filtros
  - Parámetros: `fecha_inicio`, `fecha_fin`, `cliente_id`, `estado`
- `GET /health` - Health check

**Validaciones de Negocio**:
- Cliente debe existir (validación contra Servicio de Clientes)
- Monto > 0
- Fecha de emisión no puede ser futura
- Número de factura único (generado automáticamente)
- Estado válido (PENDIENTE/EMITIDA/ANULADA)

**Integración con otros servicios**:
- **Servicio de Clientes**: Valida que el cliente exista antes de crear factura
- **Servicio de Auditoría**: Registra todos los eventos (crear, consultar, listar)

### 2.3. Servicio de Auditoría (Puerto 3003)

**Responsabilidad**: Registro y consulta de eventos del sistema.

**Tecnologías**:
- Ruby on Rails 8.0 (API Mode)
- MongoDB (Base de datos NoSQL para logs y eventos)
- Mongoid (ODM para MongoDB)

**Endpoints**:
- `POST /api/auditoria` - Registrar evento de auditoría
- `GET /api/auditoria/:entidad_id` - Consultar eventos por entidad
- `GET /api/auditoria` - Listar eventos con filtros
  - Parámetros: `servicio`, `entidad`, `estado`, `fecha_inicio`, `fecha_fin`
- `GET /health` - Health check

**Estructura de Evento**:
```json
{
  "servicio": "clientes|facturas|auditoria",
  "entidad": "Cliente|Factura|...",
  "entidad_id": "123",
  "accion": "crear|consultar|listar|actualizar|eliminar|error",
  "estado": "exito|error",
  "datos": { ... },
  "mensaje_error": "...",
  "timestamp": "2025-10-30T18:00:00Z"
}
```

## 3. Estrategia de Persistencia

### 3.1. PostgreSQL (Datos Transaccionales)
- **Servicio de Clientes**: Tabla `clientes`
- **Servicio de Facturas**: Tabla `facturas`
- **Características**:
  - ACID compliance para transacciones
  - Integridad referencial
  - Índices optimizados para consultas frecuentes

### 3.2. MongoDB (Datos de Auditoría)
- **Servicio de Auditoría**: Colección `evento_auditorias`
- **Características**:
  - Alta velocidad de escritura
  - Esquema flexible para diferentes tipos de eventos
  - Consultas eficientes por índices (servicio, entidad_id, timestamp, estado)

## 4. Flujo de Comunicación entre Servicios

### 4.1. Comunicación Síncrona (REST)

**Ejemplo: Creación de una Factura**

```
1. Cliente → POST /api/facturas (servicio de facturas)
2. Servicio de Facturas → GET /api/clientes/:id (validar cliente)
3. Servicio de Clientes → Respuesta 200 OK o 404
4. Servicio de Facturas → Guarda factura en PostgreSQL
5. Servicio de Facturas → POST /api/auditoria (registrar evento)
6. Servicio de Auditoría → Guarda evento en MongoDB
7. Servicio de Facturas → Respuesta 201 Created al cliente
```

### 4.2. Manejo de Errores

- Las llamadas a servicios externos tienen timeout configurado (3-5 segundos)
- Los errores de auditoría no interrumpen el flujo principal (se registran en logs)
- Respuestas HTTP estándar (200, 201, 404, 422, 500)

## 5. Aplicación de Principios

### 5.1. Microservicios

✅ **Independencia**: Cada servicio puede desplegarse independientemente
✅ **Responsabilidad única**: Cada servicio tiene una responsabilidad clara
✅ **Escalabilidad**: Servicios pueden escalarse individualmente
✅ **Base de datos por servicio**: Clientes/Facturas (PostgreSQL), Auditoría (MongoDB)
✅ **Comunicación vía API**: REST con JSON

### 5.2. Clean Architecture

**Separación en Capas**:

```
┌────────────────────────────────────────┐
│        Capa de Presentación            │
│   (Controllers - MVC)                  │
│   - API::ClientesController            │
│   - API::FacturasController            │
├────────────────────────────────────────┤
│      Capa de Aplicación                │
│   (Use Cases / Business Logic)         │
│   - Validaciones de negocio            │
│   - Callbacks del modelo               │
│   - Comunicación entre servicios       │
├────────────────────────────────────────┤
│        Capa de Dominio                 │
│   (Modelos / Entidades)                │
│   - Cliente, Factura, EventoAuditoria  │
│   - Validaciones de dominio            │
├────────────────────────────────────────┤
│    Capa de Infraestructura             │
│   (Persistencia / Comunicación)        │
│   - PostgreSQL / MongoDB               │
│   - HTTParty (HTTP clients)            │
└────────────────────────────────────────┘
```

**Beneficios**:
- Testabilidad: Lógica de dominio independiente de frameworks
- Mantenibilidad: Cambios en infraestructura no afectan la lógica
- Flexibilidad: Fácil cambio de base de datos o frameworks

### 5.3. MVC (Model-View-Controller)

**Organización en la Capa de Exposición**:

- **Models**: Entidades de dominio con validaciones
  - `Cliente`, `Factura`, `EventoAuditoria`

- **Views**: Respuestas JSON (implícitas con `render json:`)

- **Controllers**: Endpoints REST organizados por namespaces
  - `Api::ClientesController`
  - `Api::FacturasController`
  - `Api::AuditoriaController`

## 6. Patrones de Diseño Implementados

### 6.1. Repository Pattern (implícito)
- ActiveRecord actúa como repositorio
- Encapsula lógica de acceso a datos

### 6.2. Service Layer Pattern
- Métodos privados en controladores para lógica de integración
- `registrar_auditoria()`, `cliente_existe()`

### 6.3. Factory Pattern
- Generación automática de número de factura
- Asignación de valores por defecto

## 7. Consistencia entre Servicios

### 7.1. Eventual Consistency
- Los eventos de auditoría se registran de forma asíncrona
- Si falla el registro de auditoría, no se revierte la transacción principal
- Se loggea el error para análisis posterior

### 7.2. Validaciones Distribuidas
- El servicio de Facturas valida la existencia del cliente en tiempo real
- Si el servicio de Clientes no está disponible, la creación de factura falla

## 8. Escalabilidad y Despliegue

### 8.1. Contenedorización
- Cada servicio tiene su propio `Dockerfile`
- `docker-compose.yml` orquesta todos los servicios
- Volúmenes persistentes para datos

### 8.2. Health Checks
- Todos los servicios exponen `/health`
- PostgreSQL y MongoDB tienen health checks configurados
- Permite monitoreo y auto-healing

### 8.3. Variables de Entorno
- Configuración flexible por ambiente
- Credenciales de base de datos externalizadas
- Puertos configurables

## 9. Seguridad

### 9.1. Validaciones de Entrada
- Strong parameters en Rails
- Validaciones de formato y tipo
- Prevención de inyección SQL (ActiveRecord ORM)

### 9.2. Timeout en Requests
- Prevención de requests colgados
- Timeout de 3-5 segundos en llamadas HTTP

## 10. Próximas Mejoras Sugeridas

1. **Autenticación y Autorización**: JWT tokens, OAuth2
2. **Circuit Breaker**: Resilience4j para manejo de fallos
3. **Message Queue**: RabbitMQ o Kafka para eventos asincrónicos
4. **API Gateway**: Kong o AWS API Gateway
5. **Monitoreo**: Prometheus + Grafana
6. **Logging Centralizado**: ELK Stack (Elasticsearch, Logstash, Kibana)
7. **Service Mesh**: Istio para comunicación entre servicios
8. **Rate Limiting**: Protección contra abuso de APIs
