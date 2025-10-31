class EventoAuditoria
  include Mongoid::Document
  include Mongoid::Timestamps

  # Campos del documento
  field :servicio, type: String
  field :entidad, type: String
  field :entidad_id, type: String
  field :accion, type: String
  field :datos, type: Hash
  field :estado, type: String
  field :mensaje_error, type: String
  field :timestamp, type: DateTime

  # Validaciones
  validates :servicio, presence: true, inclusion: { in: %w[clientes facturas auditoria] }
  validates :entidad, presence: true
  validates :accion, presence: true, inclusion: { in: %w[crear consultar listar actualizar eliminar error] }
  validates :estado, presence: true, inclusion: { in: %w[exito error] }

  # Callback para establecer el timestamp
  before_create :set_timestamp

  # Índices para mejorar las consultas
  index({ servicio: 1, entidad_id: 1 })
  index({ timestamp: -1 })
  index({ estado: 1 })

  private

  def set_timestamp
    self.timestamp ||= Time.current
  end
end
