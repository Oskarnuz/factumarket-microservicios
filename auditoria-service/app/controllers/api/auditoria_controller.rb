module Api
  class AuditoriaController < ApplicationController
    # POST /api/auditoria
    # Registra un nuevo evento de auditoría
    def create
      @evento = EventoAuditoria.new(evento_params)

      if @evento.save
        render json: @evento, status: :created
      else
        render json: { errores: @evento.errors.full_messages }, status: :unprocessable_entity
      end
    end

    # GET /api/auditoria/:entidad_id
    # Consulta eventos relacionados con una entidad específica (ej: una factura)
    def show
      @eventos = EventoAuditoria.where(entidad_id: params[:id])
                                .order(timestamp: :desc)

      if @eventos.any?
        render json: @eventos
      else
        render json: { mensaje: 'No se encontraron eventos para esta entidad' }, status: :not_found
      end
    end

    # GET /api/auditoria
    # Lista todos los eventos de auditoría con filtros opcionales
    def index
      @eventos = EventoAuditoria.all

      # Filtros opcionales
      @eventos = @eventos.where(servicio: params[:servicio]) if params[:servicio].present?
      @eventos = @eventos.where(entidad: params[:entidad]) if params[:entidad].present?
      @eventos = @eventos.where(estado: params[:estado]) if params[:estado].present?

      # Filtro por rango de fechas
      if params[:fecha_inicio].present? && params[:fecha_fin].present?
        @eventos = @eventos.where(
          :timestamp.gte => DateTime.parse(params[:fecha_inicio]),
          :timestamp.lte => DateTime.parse(params[:fecha_fin])
        )
      end

      @eventos = @eventos.order(timestamp: :desc).limit(100)

      render json: @eventos
    end

    private

    def evento_params
      params.require(:evento).permit(
        :servicio,
        :entidad,
        :entidad_id,
        :accion,
        :estado,
        :mensaje_error,
        datos: {}
      )
    end
  end
end
