module Api
  class ClientesController < ApplicationController
    def index
      @clientes = Cliente.where(estado: 'ACTIVO').order(created_at: :desc)

      # Registrar evento de auditoría
      registrar_auditoria_simple('clientes', 'listar', 'exito', { total: @clientes.count })

      render json: @clientes
    end

    def show
      @cliente = Cliente.find_by(id: params[:id])

      if @cliente
        # Registrar evento de auditoría
        registrar_auditoria(@cliente, 'consultar', 'exito')

        render json: @cliente
      else
        render json: { error: 'Cliente no encontrado' }, status: :not_found
      end
    end

    def create
      @cliente = Cliente.new(cliente_params)

      if @cliente.save
        # Registrar evento de auditoría
        registrar_auditoria(@cliente, 'crear', 'exito')

        render json: @cliente, status: :created
      else
        # Registrar error en auditoría
        registrar_auditoria(@cliente, 'crear', 'error', @cliente.errors.full_messages.join(', '))

        render json: { errores: @cliente.errors.full_messages }, status: :unprocessable_entity
      end
    end

    private

    def cliente_params
      params.require(:cliente).permit(:nombre_razon_social, :identificacion, :correo, :direccion)
    end

    # Registra un evento en el servicio de auditoría
    def registrar_auditoria(cliente, accion, estado, mensaje_error = nil)
      begin
        datos = {
          evento: {
            servicio: 'clientes',
            entidad: 'Cliente',
            entidad_id: cliente.id.to_s,
            accion: accion,
            estado: estado,
            datos: {
              nombre_razon_social: cliente.nombre_razon_social,
              identificacion: cliente.identificacion,
              correo: cliente.correo,
              estado_cliente: cliente.estado
            }
          }
        }

        datos[:evento][:mensaje_error] = mensaje_error if mensaje_error.present?

        HTTParty.post(
          'http://localhost:3003/api/auditoria',
          body: datos.to_json,
          headers: { 'Content-Type' => 'application/json' },
          timeout: 3
        )
      rescue StandardError => e
        # Log del error pero no detener el flujo
        Rails.logger.error "Error al registrar auditoría: #{e.message}"
      end
    end

    # Versión simplificada para operaciones sin entidad específica
    def registrar_auditoria_simple(entidad, accion, estado, datos = {})
      begin
        payload = {
          evento: {
            servicio: 'clientes',
            entidad: entidad,
            entidad_id: 'N/A',
            accion: accion,
            estado: estado,
            datos: datos
          }
        }

        HTTParty.post(
          'http://localhost:3003/api/auditoria',
          body: payload.to_json,
          headers: { 'Content-Type' => 'application/json' },
          timeout: 3
        )
      rescue StandardError => e
        Rails.logger.error "Error al registrar auditoría: #{e.message}"
      end
    end
  end
end
