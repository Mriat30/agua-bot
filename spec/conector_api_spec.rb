require 'spec_helper'
require_relative '../lib/conector_api'
require_relative 'stub_request_helper'
require_relative '../app/modelos/deporte'
require_relative '../app/modelos/reserva'

describe ConectorApi do
  let(:api_url) { 'http://fake_url.com' }
  let(:stub_request_helper) { StubRequestHelper.new(api_url) }

  let(:username) { '0000000000' }

  it 'registrar que llama a la api' do
    api_url = 'http://fake_url.com'
    StubRequestHelper.new(api_url).stub_request_post_usuarios_exito

    conector_api = described_class.new(api_url)
    conector_api.registrar_usuario('usuario_nuevo@gmail.com', 'Usuario Nuevo', '0000000000')
  end

  it 'registrar llama a la api y lanza error cuando falla el llamado' do
    api_url = 'http://invalid_url.com'
    StubRequestHelper.new(api_url).stub_request_post_usuarios_falla

    conector_api = described_class.new(api_url)
    expect do
      conector_api.registrar_usuario('usuario_nuevo@gmail.com', 'Usuario Nuevo', '0000000000')
    end.to raise_error(StandardError)
  end

  it 'obtener si usuario esta registrado llama a la api y devuelve true' do
    api_url = 'http://fake_url.com'
    StubRequestHelper.new(api_url).stub_request_get_usuario_registrado_exito

    conector_api = described_class.new(api_url)
    registrado = conector_api.usuario_registrado?('0000000000')
    expect(registrado).to be true
  end

  it 'obtener si usuario no esta registrado llama a la api y devuelve false' do
    api_url = 'http://fake_url.com'
    StubRequestHelper.new(api_url).stub_request_get_usuario_registrado_falla

    conector_api = described_class.new(api_url)
    registrado = conector_api.usuario_registrado?('0000000000')
    expect(registrado).to be false
  end

  it 'deportes_disponibles llama a la api y devuelve la lista de deportes' do
    api_url = 'http://fake_url.com'
    StubRequestHelper.new(api_url).stub_request_get_deportes_exito

    conector_api = described_class.new(api_url)
    deportes = conector_api.deportes_disponibles

    nombres_de_deportes = deportes.map(&:nombre)

    expect(nombres_de_deportes).to eq(%w[Futbol Basquet Tennis])
  end

  it 'reservar_cancha llama a la api con username, cancha, deporte, fecha y horario a la api y devuelve la reserva' do
    api_url = 'http://fake_url.com'
    StubRequestHelper.new(api_url).stub_request_post_reserva_exito

    conector_api = described_class.new(api_url)
    reserva = conector_api.registrar_reserva('0000000000', 'Futbol', '2023-09-01', '10:00', '1')
    expect(reserva).to be_truthy
  end

  it 'reservar_cancha llama a la api y devuelve false cuando no se puede reservar' do
    api_url = 'http://fake_url.com'
    StubRequestHelper.new(api_url).stub_request_post_reserva_falla

    conector_api = described_class.new(api_url)
    reserva = conector_api.registrar_reserva('0000000000', 'Futbol', '2023-09-01', '10:00', '1')
    expect(reserva).to eq(:pedido_invalido)
  end

  it 'horarios_disponibles_cancha llama a la api con cancha_id y fecha' do
    conector = described_class.new('http://fake_url.com')

    StubRequestHelper.new.stub_horarios('http://fake_url.com', '1', '2023-09-01', ['09:00', '10:00', '11:00'])

    expect(
      conector.horarios_disponibles_cancha('1', Date.new(2023, 9, 1))
    ).to eq(['09:00', '10:00', '11:00'])
  end

  describe 'reservas recurrentes' do
    it 'registrar_reserva_recurrente llama a la api con username, deporte, dia_semana, hora y cancha_id' do
      stub_request_helper.stub_request_post_reserva_recurrente_exito(api_url, {
                                                                       username:,
                                                                       deporte: 'Futbol',
                                                                       dia_semana: 'Lunes',
                                                                       hora: '10:00',
                                                                       cancha_id: 1
                                                                     })

      conector_api = described_class.new(api_url)
      resultado = conector_api.registrar_reserva_recurrente(username, 'Futbol', 'Lunes', '10:00', 1)

      expect(resultado['mensaje']).to eq('Reserva recurrente registrada con éxito')
    end

    it 'registrar_reserva_recurrente devuelve false cuando el slot está ocupado' do
      stub_request_helper.stub_request_post_reserva_recurrente_falla_conflicto(api_url)

      conector_api = described_class.new(api_url)
      resultado = conector_api.registrar_reserva_recurrente(username, 'Futbol', 'Lunes', '10:00', 1)

      expect(resultado).to eq(:pedido_invalido)
    end
  end
end
