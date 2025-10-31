require 'rails_helper'

RSpec.describe Factura, type: :model do
  describe 'validaciones de presencia' do
    it 'es válido con atributos válidos' do
      factura = Factura.new(
        cliente_id: 1,
        numero_factura: 'FAC-20251030-0001',
        fecha_emision: Time.current,
        monto: 1000.50,
        estado: 'PENDIENTE',
        descripcion: 'Factura de prueba'
      )

      # Mock de la validación de cliente
      allow(factura).to receive(:cliente_existe).and_return(true)

      expect(factura).to be_valid
    end

    it 'no es válido sin cliente_id' do
      factura = Factura.new(cliente_id: nil)
      expect(factura).not_to be_valid
      expect(factura.errors[:cliente_id]).to include("can't be blank")
    end

    it 'no es válido sin monto' do
      factura = Factura.new(
        cliente_id: 1,
        monto: nil
      )
      expect(factura).not_to be_valid
      expect(factura.errors[:monto]).to include("can't be blank")
    end
  end

  describe 'validaciones de negocio' do
    it 'no es válido con monto menor o igual a 0' do
      factura = Factura.new(
        cliente_id: 1,
        monto: 0
      )
      expect(factura).not_to be_valid
      expect(factura.errors[:monto]).to include("must be greater than 0")
    end

    it 'no es válido con monto negativo' do
      factura = Factura.new(
        cliente_id: 1,
        monto: -100
      )
      expect(factura).not_to be_valid
      expect(factura.errors[:monto]).to include("must be greater than 0")
    end

    it 'no es válido con fecha de emisión futura' do
      factura = Factura.new(
        cliente_id: 1,
        monto: 1000,
        fecha_emision: 1.day.from_now
      )

      allow(factura).to receive(:cliente_existe).and_return(true)

      expect(factura).not_to be_valid
      expect(factura.errors[:fecha_emision]).to include("no puede ser una fecha futura")
    end

    it 'es válido con fecha de emisión actual' do
      factura = Factura.new(
        cliente_id: 1,
        monto: 1000,
        fecha_emision: Time.current,
        numero_factura: 'FAC-20251030-0001'
      )

      allow(factura).to receive(:cliente_existe).and_return(true)

      expect(factura).to be_valid
    end

    it 'es válido con fecha de emisión pasada' do
      factura = Factura.new(
        cliente_id: 1,
        monto: 1000,
        fecha_emision: 1.day.ago,
        numero_factura: 'FAC-20251030-0001'
      )

      allow(factura).to receive(:cliente_existe).and_return(true)

      expect(factura).to be_valid
    end

    it 'no es válido con estado incorrecto' do
      factura = Factura.new(
        cliente_id: 1,
        monto: 1000,
        estado: 'ESTADO_INVALIDO'
      )
      expect(factura).not_to be_valid
      expect(factura.errors[:estado]).to be_present
    end
  end

  describe 'callbacks' do
    it 'genera número de factura automáticamente' do
      factura = Factura.new(
        cliente_id: 1,
        monto: 1000,
        fecha_emision: Time.current
      )

      allow(factura).to receive(:cliente_existe).and_return(true)
      allow(factura).to receive(:save).and_return(true)

      factura.send(:generar_numero_factura)

      expect(factura.numero_factura).to match(/FAC-\d{8}-\d{4}/)
    end

    it 'asigna estado PENDIENTE por defecto' do
      factura = Factura.new(
        cliente_id: 1,
        monto: 1000
      )

      factura.send(:set_defaults)

      expect(factura.estado).to eq('PENDIENTE')
    end

    it 'asigna fecha_emision automáticamente si no se proporciona' do
      factura = Factura.new(
        cliente_id: 1,
        monto: 1000
      )

      factura.send(:set_defaults)

      expect(factura.fecha_emision).to be_present
      expect(factura.fecha_emision).to be_within(1.second).of(Time.current)
    end
  end

  describe 'scopes' do
    before do
      @factura_pendiente = Factura.create!(
        cliente_id: 1,
        numero_factura: 'FAC-TEST-0001',
        fecha_emision: Time.current,
        monto: 1000,
        estado: 'PENDIENTE'
      )

      @factura_emitida = Factura.create!(
        cliente_id: 1,
        numero_factura: 'FAC-TEST-0002',
        fecha_emision: Time.current,
        monto: 2000,
        estado: 'EMITIDA'
      )

      @factura_antigua = Factura.create!(
        cliente_id: 1,
        numero_factura: 'FAC-TEST-0003',
        fecha_emision: 10.days.ago,
        monto: 3000,
        estado: 'EMITIDA'
      )
    end

    it 'scope pendientes retorna solo facturas pendientes' do
      facturas_pendientes = Factura.pendientes
      expect(facturas_pendientes).to include(@factura_pendiente)
      expect(facturas_pendientes).not_to include(@factura_emitida)
    end

    it 'scope emitidas retorna solo facturas emitidas' do
      facturas_emitidas = Factura.emitidas
      expect(facturas_emitidas).to include(@factura_emitida)
      expect(facturas_emitidas).to include(@factura_antigua)
      expect(facturas_emitidas).not_to include(@factura_pendiente)
    end

    it 'scope por_rango_fechas filtra correctamente' do
      fecha_inicio = 5.days.ago
      fecha_fin = Time.current

      facturas_rango = Factura.por_rango_fechas(fecha_inicio, fecha_fin)

      expect(facturas_rango).to include(@factura_pendiente)
      expect(facturas_rango).to include(@factura_emitida)
      expect(facturas_rango).not_to include(@factura_antigua)
    end
  end
end
