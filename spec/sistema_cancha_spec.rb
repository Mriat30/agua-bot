require 'spec_helper'
require_relative '../lib/sistema_cancha'

describe 'SistemaCancha' do
  it 'registrar devulve true si el resgitro es exitoso' do
    conector = instance_double(ConectorApi)
    allow(conector).to receive(:registrar_cliente).and_return(true)
    sistema_cancha = SistemaCancha.new(conector)
    resultado = sistema_cancha.registrar('usuario_nuevo', 'usuario_nuevo@gmail.com', '0000000000')
    expect(resultado).to be true
  end

  it 'registrar devuelve false si el resgitro falla' do
    conector = instance_double(ConectorApi)
    allow(conector).to receive(:registrar_cliente).and_raise(StandardError)

    sistema_cancha = SistemaCancha.new(conector)
    resultado = sistema_cancha.registrar('usuario_existente', 'usuario_existente@gmail.com', '0000000000')
    expect(resultado).to be false
  end

  it 'registrado? devuelve true si el usuario ya esta registrado' do
    conector = instance_double(ConectorApi)
    allow(conector).to receive(:usuario_registrado?).and_return(true)

    sistema_cancha = SistemaCancha.new(conector)
    resultado = sistema_cancha.usuario_registrado?('usuario_existente')
    expect(resultado).to be true
  end

  it 'registrado? devuelve false si el usuario no esta registrado' do
    conector = instance_double(ConectorApi)
    allow(conector).to receive(:usuario_registrado?).and_return(false)

    sistema_cancha = SistemaCancha.new(conector)
    resultado = sistema_cancha.usuario_registrado?('usuario_inexistente')
    expect(resultado).to be false
  end

  it 'preguntar_deportes devuelve la lista de deportes disponibles' do
    conector = instance_double(ConectorApi)
    deportes_disponibles = %w[Futbol Tenis Padel]
    allow(conector).to receive(:deportes_disponibles).and_return(deportes_disponibles)

    sistema_cancha = SistemaCancha.new(conector)
    resultado = sistema_cancha.deportes_disponibles
    expect(resultado).to eq(deportes_disponibles)
  end
end
