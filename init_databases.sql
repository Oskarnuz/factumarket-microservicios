-- Script para inicializar todas las bases de datos y tablas
-- Ejecutar con: docker exec -i factumarket_postgres psql -U postgres < init_databases.sql

-- Crear base de datos de facturas si no existe
SELECT 'CREATE DATABASE facturas_development'
WHERE NOT EXISTS (SELECT FROM pg_database WHERE datname = 'facturas_development')\gexec

-- Conectar a clientes_development y crear tabla si no existe
\c clientes_development

CREATE TABLE IF NOT EXISTS clientes (
  id SERIAL PRIMARY KEY,
  nombre_razon_social VARCHAR(200),
  identificacion VARCHAR(255) UNIQUE NOT NULL,
  correo VARCHAR(255),
  direccion TEXT,
  estado VARCHAR(50) NOT NULL DEFAULT 'ACTIVO',
  fecha_registro TIMESTAMP,
  created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE IF NOT EXISTS schema_migrations (
  version VARCHAR(255) PRIMARY KEY
);

-- Conectar a facturas_development y crear tabla
\c facturas_development

CREATE TABLE IF NOT EXISTS facturas (
  id SERIAL PRIMARY KEY,
  cliente_id INTEGER NOT NULL,
  numero_factura VARCHAR(255) UNIQUE NOT NULL,
  fecha_emision TIMESTAMP NOT NULL,
  monto DECIMAL(12,2) NOT NULL,
  estado VARCHAR(50) NOT NULL DEFAULT 'PENDIENTE',
  descripcion TEXT,
  created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
);

CREATE INDEX IF NOT EXISTS index_facturas_on_numero_factura ON facturas(numero_factura);
CREATE INDEX IF NOT EXISTS index_facturas_on_cliente_id ON facturas(cliente_id);
CREATE INDEX IF NOT EXISTS index_facturas_on_fecha_emision ON facturas(fecha_emision);
CREATE INDEX IF NOT EXISTS index_facturas_on_estado ON facturas(estado);

CREATE TABLE IF NOT EXISTS schema_migrations (
  version VARCHAR(255) PRIMARY KEY
);

-- Verificar tablas creadas
\c clientes_development
\dt

\c facturas_development
\dt
