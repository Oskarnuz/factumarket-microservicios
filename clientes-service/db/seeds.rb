puts "🌱 Creando clientes de prueba..."

Cliente.create!([
  {
    nombre_razon_social: "JUAN PÉREZ",
    identificacion: "1234567890",
    correo: "juan@email.com",
    direccion: "Calle 123, Bogotá",
    estado: "ACTIVO",
    fecha_registro: Time.current
  },
  {
    nombre_razon_social: "MARÍA GARCÍA",
    identificacion: "9876543210",
    correo: "maria@email.com",
    direccion: "Carrera 45, Bogotá",
    estado: "ACTIVO",
    fecha_registro: Time.current
  },
  {
    nombre_razon_social: "TECH SOLUTIONS SAS",
    identificacion: "8001234567",
    correo: "info@techsolutions.com",
    direccion: "Avenida 68 #50-30, Bogotá",
    estado: "ACTIVO",
    fecha_registro: Time.current
  }
])

puts "✅ #{Cliente.count} clientes creados exitosamente"
