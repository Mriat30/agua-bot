require 'spec_helper'
require_relative '../lib/sistema_cancha'

describe 'SistemaCancha' do
  it 'registrar devulve true si el resgitro es exitoso' do
    conector = instance_double(ConectorApi)
    allow(conector).to receive(:registrar_usuario).and_return(true)
    sistema_cancha = SistemaCancha.new(conector)
    resultado = sistema_cancha.registrar('usuario_nuevo', 'usuario_nuevo@gmail.com', '0000000000')
    expect(resultado).to be true
  end

  it 'registrar devuelve false si el resgitro falla' do
    conector = instance_double(ConectorApi)
    allow(conector).to receive(:registrar_usuario).and_raise(StandardError)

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

  it 'horarios_disponibles_cancha devuelve una lista de horarios disponibles para una cancha y fecha' do
    conector = instance_double(ConectorApi)
    sistema = SistemaCancha.new(conector)
    horarios = ['09:00', '10:00', '11:00']

    allow(conector).to receive(:horarios_disponibles_cancha)
      .with('1', '2024-07-01')
      .and_return(horarios)

    resultado = sistema.horarios_disponibles_cancha('1', '2024-07-01')

    expect(resultado).to eq(horarios)
  end

  it 'al seleccionar el deporte, me muestra las canchas disponibles para ese deporte' do
    conector = instance_double(ConectorApi)

    deporte = 'Futbol'
    canchas = [{ 'id' => 1, 'nombre' => 'Cancha 1' }, { 'id' => 2, 'nombre' => 'Cancha 2' }]

    allow(conector).to receive(:canchas_por_deporte)
      .with(deporte)
      .and_return(canchas)

    sistema_cancha = SistemaCancha.new(conector)

    resultado = sistema_cancha.canchas_por_deporte(deporte)

    expect(resultado).to eq(canchas)
  end
end
