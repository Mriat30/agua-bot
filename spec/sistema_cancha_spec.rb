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
    deportes_disponibles = [Deporte.new('Futbol', true), Deporte.new('Tenis', true), Deporte.new('Padel', true)]
    allow(conector).to receive(:deportes_disponibles).and_return(deportes_disponibles)

    sistema_cancha = SistemaCancha.new(conector)
    resultado = sistema_cancha.deportes_disponibles
    expect(resultado).to eq(deportes_disponibles)
  end

  it 'reservar envia username, deporte, fecha y horario a la api y devuelve la reserva' do
    conector = instance_double(ConectorApi)
    reserva = instance_double('Reserva', mensaje: 'Reserva registrada con Ã©xito', id: 42, cancha_id: 2,
                                         usuario: 'usuario1', deporte: 'Futbol', fecha_y_hora: DateTime.new(2024, 7, 1, 9, 0))

    allow(conector).to receive(:registrar_reserva)
      .with('usuario1', 'Futbol', '2024-07-01', '09:00', '1')
      .and_return(reserva)

    sistema_cancha = SistemaCancha.new(conector)
    resultado = sistema_cancha.registrar_reserva('usuario1', 'Futbol', '2024-07-01', '09:00', '1')

    expect(resultado.id).to eq 42
    expect(resultado.cancha_id).to eq 2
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

  it 'deportes disponibles devuelve una lista de deportes activos' do
    conector = instance_double(ConectorApi)
    deportes = [Deporte.new('Futbol', true), Deporte.new('Tenis', true), Deporte.new('Padel', false)]
    deportes_activos = deportes.select(&:activo)
    allow(conector).to receive(:deportes_disponibles).and_return(deportes)

    sistema_cancha = SistemaCancha.new(conector)
    resultado = sistema_cancha.deportes_disponibles

    expect(resultado).to eq(deportes_activos)
  end

  it 'cancelar reserva con mas de 24 horas de anticipacion es exitoso' do
    conector = instance_double(ConectorApiReservas)
    reserva = instance_double('Reserva', id: 42, cancha_id: 2, username: '1234567890', deporte: 'Futbol',
                                         fecha_y_hora: DateTime.now + 2, estado: 'cancelada')
    allow(conector).to receive(:actualizar_estado_reserva)
      .with(reserva)
      .and_return(true)

    sistema_cancha = SistemaCancha.new(conector)
    resultado = sistema_cancha.cancelar_reserva(reserva)
    expect(resultado).to be true
  end
end
