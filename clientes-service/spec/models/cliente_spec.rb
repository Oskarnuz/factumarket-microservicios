require 'rails_helper'

RSpec.describe Cliente, type: :model do
  describe 'validaciones' do
    it 'es válido con atributos válidos' do
      cliente = Cliente.new(
        nombre_razon_social: 'Empresa Test S.A.',
        identificacion: '900123456',
        correo: 'test@example.com',
        direccion: 'Calle 123',
        estado: 'ACTIVO'
      )
      expect(cliente).to be_valid
    end

    it 'no es válido sin nombre_razon_social' do
      cliente = Cliente.new(nombre_razon_social: nil)
      expect(cliente).not_to be_valid
      expect(cliente.errors[:nombre_razon_social]).to include("can't be blank")
    end

    it 'no es válido sin identificación' do
      cliente = Cliente.new(identificacion: nil)
      expect(cliente).not_to be_valid
      expect(cliente.errors[:identificacion]).to include("can't be blank")
    end

    it 'no es válido con identificación duplicada' do
      Cliente.create!(
        nombre_razon_social: 'Primera Empresa',
        identificacion: '900123456',
        correo: 'primera@example.com'
      )

      cliente_duplicado = Cliente.new(
        nombre_razon_social: 'Segunda Empresa',
        identificacion: '900123456',
        correo: 'segunda@example.com'
      )

      expect(cliente_duplicado).not_to be_valid
      expect(cliente_duplicado.errors[:identificacion]).to include("has already been taken")
    end

    it 'no es válido con formato de correo incorrecto' do
      cliente = Cliente.new(
        nombre_razon_social: 'Empresa Test',
        identificacion: '900123456',
        correo: 'correo_invalido'
      )
      expect(cliente).not_to be_valid
      expect(cliente.errors[:correo]).to be_present
    end

    it 'no es válido con estado incorrecto' do
      cliente = Cliente.new(
        nombre_razon_social: 'Empresa Test',
        identificacion: '900123456',
        estado: 'INVALIDO'
      )
      expect(cliente).not_to be_valid
      expect(cliente.errors[:estado]).to be_present
    end
  end

  describe 'callbacks' do
    it 'asigna estado ACTIVO por defecto' do
      cliente = Cliente.create!(
        nombre_razon_social: 'Empresa Test',
        identificacion: '900123456'
      )
      expect(cliente.estado).to eq('ACTIVO')
    end

    it 'asigna fecha_registro automáticamente' do
      cliente = Cliente.create!(
        nombre_razon_social: 'Empresa Test',
        identificacion: '900123456'
      )
      expect(cliente.fecha_registro).to be_present
      expect(cliente.fecha_registro).to be_within(1.second).of(Time.current)
    end
  end

  describe 'scopes' do
    before do
      @cliente_activo = Cliente.create!(
        nombre_razon_social: 'Cliente Activo',
        identificacion: '900111111',
        estado: 'ACTIVO'
      )

      @cliente_inactivo = Cliente.create!(
        nombre_razon_social: 'Cliente Inactivo',
        identificacion: '900222222',
        estado: 'INACTIVO'
      )
    end

    it 'scope activos retorna solo clientes activos' do
      clientes_activos = Cliente.activos
      expect(clientes_activos).to include(@cliente_activo)
      expect(clientes_activos).not_to include(@cliente_inactivo)
    end
  end
end
