class Factura < ApplicationRecord
  # Validaciones de presencia
  validates :cliente_id, presence: true
  validates :numero_factura, presence: true, uniqueness: true
  validates :fecha_emision, presence: true
  validates :monto, presence: true, numericality: { greater_than: 0 }
  validates :estado, presence: true, inclusion: { in: %w[PENDIENTE EMITIDA ANULADA] }

  # Validación personalizada: La fecha de emisión no puede ser futura
  validate :fecha_emision_no_futura

  # Validación personalizada: El cliente debe existir en el servicio de Clientes
  validate :cliente_existe, on: :create

  # Callbacks
  before_validation :generar_numero_factura, on: :create
  before_validation :set_defaults, on: :create

  # Scopes
  scope :por_rango_fechas, ->(fecha_inicio, fecha_fin) {
    where(fecha_emision: fecha_inicio..fecha_fin)
  }
  scope :emitidas, -> { where(estado: 'EMITIDA') }
  scope :pendientes, -> { where(estado: 'PENDIENTE') }

  private

  def fecha_emision_no_futura
    if fecha_emision.present? && fecha_emision > Time.current
      errors.add(:fecha_emision, "no puede ser una fecha futura")
    end
  end

  def cliente_existe
    return if cliente_id.blank?

    begin
      response = HTTParty.get(
        "http://localhost:3001/api/clientes/#{cliente_id}",
        timeout: 5
      )

      unless response.success?
        errors.add(:cliente_id, "el cliente no existe o no está disponible")
      end
    rescue StandardError => e
      errors.add(:base, "Error al validar cliente: #{e.message}")
    end
  end

  def generar_numero_factura
    return if numero_factura.present?

    # Generar número de factura con formato: FAC-YYYYMMDD-NNNN
    fecha = Time.current.strftime("%Y%m%d")
    ultimo = Factura.where("numero_factura LIKE ?", "FAC-#{fecha}-%").count + 1
    self.numero_factura = "FAC-#{fecha}-#{ultimo.to_s.rjust(4, '0')}"
  end

  def set_defaults
    self.estado ||= 'PENDIENTE'
    self.fecha_emision ||= Time.current
  end
end
