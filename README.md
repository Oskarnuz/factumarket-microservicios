# Sistema de Facturación Electrónica - FactuMarket

![Ruby](https://img.shields.io/badge/Ruby-3.4.1-red)
![Rails](https://img.shields.io/badge/Rails-7.1%20%7C%208.0-red)
![PostgreSQL](https://img.shields.io/badge/PostgreSQL-15-blue)
![MongoDB](https://img.shields.io/badge/MongoDB-7.0-green)

Sistema de microservicios para facturación electrónica desarrollado con Ruby on Rails, PostgreSQL y MongoDB. Implementa **Clean Architecture**, **MVC** y patrones de microservicios.

## 📋 Tabla de Contenidos

- [Descripción del Proyecto](#-descripción-del-proyecto)
- [Arquitectura](#-arquitectura)
- [Tecnologías Utilizadas](#-tecnologías-utilizadas)
- [Microservicios](#-microservicios)
- [Requisitos Previos](#-requisitos-previos)
- [Instalación y Configuración](#-instalación-y-configuración)
- [Uso del Sistema](#-uso-del-sistema)
- [Ejemplos de Uso](#-ejemplos-de-uso)
- [Pruebas](#-pruebas)
- [Estructura del Proyecto](#-estructura-del-proyecto)
- [Documentación Adicional](#-documentación-adicional)
- [Autor](#-autor)

## 🎯 Descripción del Proyecto

Este proyecto es una solución completa de microservicios para el sistema de facturación electrónica de FactuMarket S.A. El sistema moderniza el proceso de facturación, resolviendo problemas de:

- ✅ Demoras en la emisión de facturas
- ✅ Duplicación de información
- ✅ Falta de trazabilidad
- ✅ Escasa flexibilidad tecnológica

## 🏗️ Arquitectura

El sistema implementa una **arquitectura de microservicios** con los siguientes componentes:

```
┌─────────────────────────────────────────────────────────────────┐
│                    Sistema FactuMarket                          │
├─────────────────────────────────────────────────────────────────┤
│  ┌──────────────┐     ┌──────────────┐     ┌──────────────┐   │
│  │   Servicio   │     │   Servicio   │     │   Servicio   │   │
│  │  de Clientes │────▶│ de Facturas  │────▶│ de Auditoría │   │
│  │  (Puerto     │     │  (Puerto     │     │  (Puerto     │   │
│  │   3001)      │     │   3002)      │     │   3003)      │   │
│  └──────┬───────┘     └──────┬───────┘     └──────┬───────┘   │
│         │                    │                    │           │
│         ▼                    ▼                    ▼           │
│  ┌──────────────────────────────────────────────────────────┐ │
│  │       PostgreSQL (Transaccional)    │    MongoDB (NoSQL) │ │
│  └──────────────────────────────────────────────────────────┘ │
└─────────────────────────────────────────────────────────────────┘
```

**Principios Aplicados**:
- **Clean Architecture**: Separación de capas (Dominio, Aplicación, Infraestructura)
- **MVC**: Organización en Models, Views (JSON), Controllers
- **Microservicios**: Independencia, escalabilidad, despliegue autónomo

Para más detalles, ver [ARQUITECTURA.md](./ARQUITECTURA.md)

## 🛠️ Tecnologías Utilizadas

### Backend
- **Ruby 3.4.1**
- **Ruby on Rails 7.1 / 8.0** (API Mode)
- **PostgreSQL 15** (Base de datos transaccional)
- **MongoDB 7.0** (Base de datos NoSQL para auditoría)
- **Mongoid 9.0** (ODM para MongoDB)
- **HTTParty** (Cliente HTTP para comunicación entre servicios)

### DevOps
- **Docker & Docker Compose**
- **Git**

### Testing
- **RSpec** (Pruebas unitarias)

## 📦 Microservicios

### 1. Servicio de Clientes (Puerto 3001)
**Responsabilidad**: Gestión de clientes

**Endpoints**:
- `POST /api/clientes` - Crear cliente
- `GET /api/clientes/:id` - Consultar cliente
- `GET /api/clientes` - Listar clientes activos
- `GET /health` - Health check

**Base de Datos**: PostgreSQL

### 2. Servicio de Facturas (Puerto 3002)
**Responsabilidad**: Emisión y gestión de facturas electrónicas

**Endpoints**:
- `POST /api/facturas` - Crear factura
- `GET /api/facturas/:id` - Consultar factura
- `GET /api/facturas?fecha_inicio=X&fecha_fin=Y` - Listar facturas por rango de fechas
- `GET /health` - Health check

**Base de Datos**: PostgreSQL

**Integraciones**:
- Valida existencia de clientes con el Servicio de Clientes
- Registra eventos en el Servicio de Auditoría

### 3. Servicio de Auditoría (Puerto 3003)
**Responsabilidad**: Registro de eventos del sistema

**Endpoints**:
- `POST /api/auditoria` - Registrar evento
- `GET /api/auditoria/:entidad_id` - Consultar eventos por entidad
- `GET /api/auditoria` - Listar eventos con filtros
- `GET /health` - Health check

**Base de Datos**: MongoDB

## 📋 Requisitos Previos

- **Ruby 3.4.1**
- **Docker & Docker Compose**
- **Git**

## 🚀 Instalación y Configuración

### 1. Clonar el repositorio

```bash
git clone https://github.com/tu-usuario/factumarket-microservicios.git
cd factumarket-microservicios
```

### 2. Opción A: Ejecución con Docker (Recomendado)

```bash
# Construir y levantar todos los servicios
docker-compose up --build

# Los servicios estarán disponibles en:
# - Clientes: http://localhost:3001
# - Facturas: http://localhost:3002
# - Auditoría: http://localhost:3003
# - PostgreSQL: localhost:5432
# - MongoDB: localhost:27017
```

### 3. Opción B: Ejecución Local

#### Paso 1: Levantar las bases de datos

```bash
docker-compose up postgres mongodb
```

#### Paso 2: Configurar y ejecutar cada servicio

**Servicio de Clientes:**
```bash
cd clientes-service
bundle install
rails db:create db:migrate
rails server -p 3001
```

**Servicio de Facturas:**
```bash
cd facturas-service
bundle install
rails db:create db:migrate
rails server -p 3002
```

**Servicio de Auditoría:**
```bash
cd auditoria-service
bundle install
rails server -p 3003
```

## 💻 Uso del Sistema

### Verificar que los servicios estén corriendo

```bash
curl http://localhost:3001/health  # Clientes
curl http://localhost:3002/health  # Facturas
curl http://localhost:3003/health  # Auditoría
```

## 📝 Ejemplos de Uso

### 1. Crear un Cliente

```bash
curl -X POST http://localhost:3001/api/clientes \
  -H "Content-Type: application/json" \
  -d '{
    "cliente": {
      "nombre_razon_social": "Empresa Ejemplo S.A.",
      "identificacion": "900123456",
      "correo": "contacto@ejemplo.com",
      "direccion": "Calle 123 #45-67, Bogotá"
    }
  }'
```

**Respuesta:**
```json
{
  "id": 1,
  "nombre_razon_social": "Empresa Ejemplo S.A.",
  "identificacion": "900123456",
  "correo": "contacto@ejemplo.com",
  "direccion": "Calle 123 #45-67, Bogotá",
  "estado": "ACTIVO",
  "fecha_registro": "2025-10-30T18:00:00.000Z",
  "created_at": "2025-10-30T18:00:00.000Z",
  "updated_at": "2025-10-30T18:00:00.000Z"
}
```

### 2. Consultar un Cliente

```bash
curl http://localhost:3001/api/clientes/1
```

### 3. Listar Clientes

```bash
curl http://localhost:3001/api/clientes
```

### 4. Crear una Factura

```bash
curl -X POST http://localhost:3002/api/facturas \
  -H "Content-Type: application/json" \
  -d '{
    "factura": {
      "cliente_id": 1,
      "monto": 1500000.50,
      "descripcion": "Servicios de consultoría - Octubre 2025"
    }
  }'
```

**Respuesta:**
```json
{
  "id": 1,
  "cliente_id": 1,
  "numero_factura": "FAC-20251030-0001",
  "fecha_emision": "2025-10-30T18:00:00.000Z",
  "monto": "1500000.50",
  "estado": "PENDIENTE",
  "descripcion": "Servicios de consultoría - Octubre 2025",
  "created_at": "2025-10-30T18:00:00.000Z",
  "updated_at": "2025-10-30T18:00:00.000Z"
}
```

### 5. Consultar Facturas por Rango de Fechas

```bash
curl "http://localhost:3002/api/facturas?fecha_inicio=2025-10-01&fecha_fin=2025-10-31"
```

### 6. Consultar Eventos de Auditoría

```bash
# Por entidad específica (ej: factura con id 1)
curl http://localhost:3003/api/auditoria/1

# Todos los eventos
curl http://localhost:3003/api/auditoria

# Filtrar por servicio
curl "http://localhost:3003/api/auditoria?servicio=facturas"

# Filtrar por estado
curl "http://localhost:3003/api/auditoria?estado=exito"
```

## 🧪 Pruebas

### Ejecutar pruebas unitarias

**Servicio de Clientes:**
```bash
cd clientes-service
bundle exec rspec spec/models/cliente_spec.rb
```

**Servicio de Facturas:**
```bash
cd facturas-service
bundle exec rspec spec/models/factura_spec.rb
```

Las pruebas cubren:
- ✅ Validaciones de negocio
- ✅ Callbacks y valores por defecto
- ✅ Scopes y consultas
- ✅ Generación automática de datos

## 📁 Estructura del Proyecto

```
factumarket-microservicios/
├── clientes-service/          # Microservicio de Clientes
│   ├── app/
│   │   ├── controllers/
│   │   │   └── api/
│   │   │       └── clientes_controller.rb
│   │   └── models/
│   │       └── cliente.rb
│   ├── config/
│   │   ├── database.yml
│   │   ├── routes.rb
│   │   └── puma.rb
│   ├── db/
│   │   └── migrate/
│   ├── spec/
│   │   └── models/
│   │       └── cliente_spec.rb
│   ├── Dockerfile
│   └── Gemfile
│
├── facturas-service/          # Microservicio de Facturas
│   ├── app/
│   │   ├── controllers/
│   │   │   └── api/
│   │   │       └── facturas_controller.rb
│   │   └── models/
│   │       └── factura.rb
│   ├── config/
│   ├── db/
│   ├── spec/
│   │   └── models/
│   │       └── factura_spec.rb
│   ├── Dockerfile
│   └── Gemfile
│
├── auditoria-service/         # Microservicio de Auditoría
│   ├── app/
│   │   ├── controllers/
│   │   │   └── api/
│   │   │       └── auditoria_controller.rb
│   │   └── models/
│   │       └── evento_auditoria.rb
│   ├── config/
│   │   └── mongoid.yml
│   ├── Dockerfile
│   └── Gemfile
│
├── docker-compose.yml         # Orquestación de servicios
├── ARQUITECTURA.md           # Documentación de arquitectura
└── README.md                 # Este archivo
```

## 📚 Documentación Adicional

- **[ARQUITECTURA.md](./ARQUITECTURA.md)**: Documentación completa de la arquitectura del sistema
  - Diagramas de componentes
  - Flujos de comunicación
  - Aplicación de Clean Architecture
  - Estrategias de persistencia
  - Patrones de diseño

## 🔧 Configuración Avanzada

### Variables de Entorno

Puedes personalizar la configuración mediante variables de entorno:

```bash
# Servicio de Clientes
PORT=3001
DATABASE_HOST=localhost
DATABASE_USER=postgres
DATABASE_PASSWORD=postgres123

# Servicio de Facturas
PORT=3002
DATABASE_HOST=localhost
DATABASE_USER=postgres
DATABASE_PASSWORD=postgres123

# Servicio de Auditoría
PORT=3003
MONGODB_URI=mongodb://admin:mongo123@localhost:27017/auditoria_development?authSource=admin
```

## 🐛 Troubleshooting

### Los servicios no se conectan a las bases de datos

Asegúrate de que PostgreSQL y MongoDB estén corriendo:
```bash
docker-compose ps
```

### Error de puerto en uso

Verifica que los puertos 3001, 3002, 3003, 5432 y 27017 estén disponibles:
```bash
# Windows
netstat -ano | findstr "3001"

# Linux/Mac
lsof -i :3001
```

### Limpiar y reiniciar

```bash
# Detener todos los servicios
docker-compose down

# Limpiar volúmenes (¡cuidado! esto elimina los datos)
docker-compose down -v

# Reconstruir y levantar
docker-compose up --build
```

## 🚀 Próximos Pasos

- [ ] Implementar autenticación y autorización (JWT)
- [ ] Agregar Circuit Breaker para resiliencia
- [ ] Implementar Message Queue (RabbitMQ/Kafka) para eventos asincrónicos
- [ ] Agregar API Gateway
- [ ] Implementar monitoreo (Prometheus + Grafana)
- [ ] Configurar logging centralizado (ELK Stack)
- [ ] Agregar integración con DIAN (entidad tributaria)

## 👨‍💻 Autor

**Oscar Nuñez**

Prueba Técnica - Double V Partners NYX

---

**Nota**: Este proyecto fue desarrollado como parte de la prueba técnica para Double V Partners NYX, demostrando capacidades en:
- Arquitectura de microservicios
- Clean Architecture
- Ruby on Rails (API Mode)
- PostgreSQL y MongoDB
- Docker y contenedorización
- Patrones de diseño
- Testing y buenas prácticas
