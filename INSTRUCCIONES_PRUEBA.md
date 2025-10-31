# Instrucciones para Probar el Sistema

## ⚠️ Nota sobre Problemas de Conexión en Windows

Se ha detectado un problema conocido de compatibilidad entre Rails, PostgreSQL en Docker y Windows relacionado con IPv6. Las migraciones ya están aplicadas en las bases de datos, por lo que podemos omitir ese paso.

## 🚀 Opción 1: Ejecutar con Docker Compose (Recomendado)

Esta es la forma más sencilla de ejecutar todo el sistema:

```bash
# Levantar todos los servicios
docker-compose up --build

# Los servicios estarán disponibles en:
# - Clientes: http://localhost:3001
# - Facturas: http://localhost:3002
# - Auditoría: http://localhost:3003
```

## 🔧 Opción 2: Ejecutar Servicios Manualmente (Sin Docker)

### Prerrequisitos

1. PostgreSQL debe estar corriendo en el puerto 5432
2. MongoDB debe estar corriendo en el puerto 5432
3. Ruby 3.4.1 instalado

### Paso 1: Levantar Base de Datos

```bash
docker-compose up -d postgres mongodb
```

### Paso 2: Verificar que las bases de datos existan

```bash
# Verificar PostgreSQL
docker exec factumarket_postgres psql -U postgres -c "\l"

# Deberías ver:
# - clientes_development
# - facturas_development

# Verificar MongoDB
docker exec factumarket_mongodb mongosh --eval "db.adminCommand('listDatabases')"
```

### Paso 3: Iniciar Servicio de Auditoría (MongoDB)

```bash
cd auditoria-service
bundle install
rails s -p 3003
```

En otra terminal:

### Paso 4: Iniciar Servicio de Clientes

```bash
cd clientes-service
bundle install
# Saltar migraciones - ya están aplicadas
rails s -p 3001
```

En otra terminal:

### Paso 5: Iniciar Servicio de Facturas

```bash
cd facturas-service
bundle install
# Crear base de datos si no existe
docker exec factumarket_postgres psql -U postgres -c "CREATE DATABASE IF NOT EXISTS facturas_development;"
rails s -p 3002
```

## 📝 Pruebas Funcionales

### 1. Health Check - Verificar que todos los servicios estén corriendo

```bash
curl http://localhost:3001/health
curl http://localhost:3002/health
curl http://localhost:3003/health
```

### 2. Crear un Cliente

```bash
curl -X POST http://localhost:3001/api/clientes \
  -H "Content-Type: application/json" \
  -d "{\"cliente\": {\"nombre_razon_social\": \"Empresa Test S.A.\", \"identificacion\": \"900123456\", \"correo\": \"test@example.com\", \"direccion\": \"Calle 123\"}}"
```

**Respuesta esperada:** JSON con el cliente creado (status 201)

### 3. Consultar el Cliente Creado

```bash
curl http://localhost:3001/api/clientes/1
```

### 4. Listar Todos los Clientes

```bash
curl http://localhost:3001/api/clientes
```

### 5. Crear una Factura (Validará que el Cliente Exista)

```bash
curl -X POST http://localhost:3002/api/facturas \
  -H "Content-Type: application/json" \
  -d "{\"factura\": {\"cliente_id\": 1, \"monto\": 1500000.50, \"descripcion\": \"Servicios de consultoría\"}}"
```

**Nota:** Este endpoint:
1. Validará que el cliente con ID 1 exista (llamada al servicio de clientes)
2. Generará automáticamente el número de factura
3. Registrará el evento en el servicio de auditoría

### 6. Consultar la Factura Creada

```bash
curl http://localhost:3002/api/facturas/1
```

### 7. Listar Facturas por Rango de Fechas

```bash
curl "http://localhost:3002/api/facturas?fecha_inicio=2025-10-01&fecha_fin=2025-10-31"
```

### 8. Verificar Eventos de Auditoría

```bash
# Consultar todos los eventos
curl http://localhost:3003/api/auditoria

# Consultar eventos del servicio de clientes
curl "http://localhost:3003/api/auditoria?servicio=clientes"

# Consultar eventos del servicio de facturas
curl "http://localhost:3003/api/auditoria?servicio=facturas"

# Consultar eventos exitosos
curl "http://localhost:3003/api/auditoria?estado=exito"
```

## 🧪 Prueba Completa del Flujo

Ejecuta este script completo para probar todo el sistema:

```bash
# 1. Health checks
echo "=== HEALTH CHECKS ==="
curl -s http://localhost:3001/health && echo ""
curl -s http://localhost:3002/health && echo ""
curl -s http://localhost:3003/health && echo ""

# 2. Crear cliente
echo -e "\n=== CREAR CLIENTE ==="
curl -s -X POST http://localhost:3001/api/clientes \
  -H "Content-Type: application/json" \
  -d "{\"cliente\": {\"nombre_razon_social\": \"ACME Corp\", \"identificacion\": \"900555666\", \"correo\": \"contacto@acme.com\", \"direccion\": \"Av Principal 123\"}}"
echo ""

# 3. Esperar un poco
sleep 2

# 4. Crear factura (esto validará el cliente y registrará en auditoría)
echo -e "\n=== CREAR FACTURA ==="
curl -s -X POST http://localhost:3002/api/facturas \
  -H "Content-Type: application/json" \
  -d "{\"factura\": {\"cliente_id\": 1, \"monto\": 2500000, \"descripcion\": \"Factura de prueba completa\"}}"
echo ""

# 5. Verificar auditoría
echo -e "\n=== EVENTOS DE AUDITORÍA ==="
curl -s "http://localhost:3003/api/auditoria?servicio=clientes"
echo ""
curl -s "http://localhost:3003/api/auditoria?servicio=facturas"
echo ""
```

## 🐛 Solución de Problemas

### PostgreSQL no acepta conexiones desde Rails

Si ves errores de conexión:

1. Verifica que PostgreSQL esté corriendo:
   ```bash
   docker ps | grep postgres
   ```

2. Verifica que puedas conectarte directamente:
   ```bash
   docker exec -it factumarket_postgres psql -U postgres
   ```

3. Si el problema persiste, reinicia el contenedor:
   ```bash
   docker restart factumarket_postgres
   ```

### MongoDB no acepta conexiones

```bash
# Verificar logs
docker logs factumarket_mongodb

# Reiniciar si es necesario
docker restart factumarket_mongodb
```

### Puerto en uso

```bash
# Windows
netstat -ano | findstr "3001"
netstat -ano | findstr "3002"
netstat -ano | findstr "3003"

# Matar proceso si es necesario (usa el PID del comando anterior)
taskkill /PID <PID> /F
```

## ✅ Validación Final

El sistema está funcionando correctamente si:

1. ✅ Los 3 health checks responden con 200 OK
2. ✅ Puedes crear un cliente y recibes status 201
3. ✅ Puedes crear una factura y recibes status 201
4. ✅ La factura valida que el cliente existe (rechaza clientes inexistentes)
5. ✅ Los eventos aparecen en el servicio de auditoría
6. ✅ El número de factura se genera automáticamente con formato FAC-YYYYMMDD-NNNN

## 📚 Documentación Adicional

- [README.md](./README.md) - Documentación completa del proyecto
- [ARQUITECTURA.md](./ARQUITECTURA.md) - Documentación de la arquitectura
