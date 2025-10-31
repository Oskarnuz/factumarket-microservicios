module Api
  class FacturasController < ApplicationController
    # POST /api/facturas
    # Crea una nueva factura validando que el cliente exista
    def create
      @factura = Factura.new(factura_params)

      if @factura.save
        # Registrar evento de auditoría
        registrar_auditoria(@factura, 'crear', 'exito')

        render json: @factura, status: :created
      else
        # Registrar error en auditoría
        registrar_auditoria(@factura, 'crear', 'error', @factura.errors.full_messages.join(', '))

        render json: { errores: @factura.errors.full_messages }, status: :unprocessable_entity
      end
    end

    # GET /api/facturas/:id
    # Consulta una factura por ID
    def show
      @factura = Factura.find_by(id: params[:id])

      if @factura
        # Registrar evento de auditoría
        registrar_auditoria(@factura, 'consultar', 'exito')

        render json: @factura
      else
        render json: { error: 'Factura no encontrada' }, status: :not_found
      end
    end

    # GET /api/facturas
    # Lista facturas con filtros opcionales por rango de fechas
    def index
      @facturas = Factura.all

      # Filtro por rango de fechas
      if params[:fecha_inicio].present? && params[:fecha_fin].present?
        begin
          fecha_inicio = DateTime.parse(params[:fecha_inicio])
          fecha_fin = DateTime.parse(params[:fecha_fin])
          @facturas = @facturas.por_rango_fechas(fecha_inicio, fecha_fin)
        rescue ArgumentError
          return render json: { error: 'Formato de fecha inválido' }, status: :bad_request
        end
      end

      # Filtro por cliente
      @facturas = @facturas.where(cliente_id: params[:cliente_id]) if params[:cliente_id].present?

      # Filtro por estado
      @facturas = @facturas.where(estado: params[:estado]) if params[:estado].present?

      @facturas = @facturas.order(fecha_emision: :desc)

      # Registrar evento de auditoría
      registrar_auditoria_simple('facturas', 'listar', 'exito', { total: @facturas.count })

      render json: @facturas
    end

    private

    def factura_params
      params.require(:factura).permit(:cliente_id, :monto, :descripcion, :fecha_emision, :numero_factura)
    end

    # Registra un evento en el servicio de auditoría
    def registrar_auditoria(factura, accion, estado, mensaje_error = nil)
      begin
        datos = {
          evento: {
            servicio: 'facturas',
            entidad: 'Factura',
            entidad_id: factura.id.to_s,
            accion: accion,
            estado: estado,
            datos: {
              numero_factura: factura.numero_factura,
              cliente_id: factura.cliente_id,
              monto: factura.monto,
              estado_factura: factura.estado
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
            servicio: 'facturas',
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
