require 'spec_helper'
require_relative '../lib/conector_api'
require_relative 'stub_request_helper'

describe 'ConectorApi' do
  it 'registrar que llama a la api' do
    api_url = 'http://fake_url.com'
    StubRequestHelper.new(api_url).stub_request_post_usuarios_exito

    conector_api = ConectorApi.new(api_url)
    conector_api.registrar_cliente('usuario_nuevo@gmail.com', 'Usuario Nuevo', '0000000000')
  end

  it 'registrar llama a la api y lanza error cuando falla el llamado' do
    api_url = 'http://invalid_url.com'
    StubRequestHelper.new(api_url).stub_request_post_usuarios_falla

    conector_api = ConectorApi.new(api_url)
    expect do
      conector_api.registrar_cliente('usuario_nuevo@gmail.com', 'Usuario Nuevo', '0000000000')
    end.to raise_error(StandardError)
  end

  it 'obtener si usuario esta registrado llama a la api y devuelve true' do
    api_url = 'http://fake_url.com'
    StubRequestHelper.new(api_url).stub_request_get_usuario_registrado_exito

    conector_api = ConectorApi.new(api_url)
    registrado = conector_api.usuario_registrado?('0000000000')
    expect(registrado).to be true
  end

  it 'obtener si usuario no esta registrado llama a la api y devuelve false' do
    api_url = 'http://fake_url.com'
    StubRequestHelper.new(api_url).stub_request_get_usuario_registrado_falla

    conector_api = ConectorApi.new(api_url)
    registrado = conector_api.usuario_registrado?('0000000000')
    expect(registrado).to be false
  end

  it 'deportes_disponibles llama a la api y devuelve la lista de deportes' do
    api_url = 'http://fake_url.com'
    StubRequestHelper.new(api_url).stub_request_get_deportes_exito

    conector_api = ConectorApi.new(api_url)
    deportes = conector_api.deportes_disponibles
    expect(deportes).to eq(%w[Futbol Basquet Tennis])
  end

  it 'reservar_cancha llama a la api con username, deporte, fecha y horario a la api y devuelve la reserva' do
    api_url = 'http://fake_url.com'
    StubRequestHelper.new(api_url).stub_request_post_reserva_exito

    conector_api = ConectorApi.new(api_url)
    reserva = conector_api.registrar_reserva('0000000000', 'Futbol', '2023-09-01', '10:00')
    expect(reserva).to be_truthy
  end

  it 'reservar_cancha llama a la api y devuelve false cuando no se puede reservar' do
    api_url = 'http://fake_url.com'
    StubRequestHelper.new(api_url).stub_request_post_reserva_falla

    conector_api = ConectorApi.new(api_url)
    reserva = conector_api.registrar_reserva('0000000000', 'Futbol', '2023-09-01', '10:00')
    expect(reserva).to be_falsey
  end

  it 'horarios_disponibles llama a la api con deporte y fecha' do
    api_url = 'http://fake_url.com'
    StubRequestHelper.new(api_url).stub_request_get_horarios_disponibles_exito

    conector_api = ConectorApi.new(api_url)
    horarios = conector_api.horarios_disponibles('Futbol', '2023-09-01')
    expect(horarios).to eq(%w[09:00 10:00 11:00 12:00])
  end

  it 'llama a la api de reservas y devuelve los datos esperados de la reserva' do
    api_url = 'http://fake_url.com'
    stub_request(:get, "#{api_url}/usuarios/0000000000/reservas")
      .to_return(status: 200, body: [{ 'id' => 1, 'fecha_hora' => '10-11-2025 18:00', 'deporte' => 'Futbol' }].to_json)

    conector_api = ConectorApi.new(api_url)
    reservas = conector_api.reservas_usuario('0000000000')
    expect(reservas.size).to eq(1)
    expect(reservas.first['deporte']).to eq('Futbol')
  end
end
