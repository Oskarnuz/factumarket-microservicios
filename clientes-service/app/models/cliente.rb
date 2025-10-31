class Cliente < ApplicationRecord
  validates :nombre_razon_social, presence: true, length: { maximum: 200 }
  validates :identificacion, presence: true, uniqueness: true
  validates :correo, format: { with: URI::MailTo::EMAIL_REGEXP, allow_blank: true }
  validates :estado, inclusion: { in: %w[ACTIVO INACTIVO] }

  before_validation :set_defaults, on: :create

  scope :activos, -> { where(estado: 'ACTIVO') }

  private

  def set_defaults
    self.estado ||= 'ACTIVO'
    self.fecha_registro ||= Time.current
  end
end
