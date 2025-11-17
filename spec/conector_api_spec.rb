require 'spec_helper'
require_relative '../lib/conector_api'
require_relative 'stub_request_helper'
require_relative '../model/deporte'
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
    expect(reserva).to be_falsey
  end

  it 'horarios_disponibles_cancha llama a la api con cancha_id y fecha' do
    conector = described_class.new('http://fake_url.com')

    stub_horarios('http://fake_url.com', '1', '2023-09-01', ['09:00', '10:00', '11:00'])

    expect(
      conector.horarios_disponibles_cancha('1', Date.new(2023, 9, 1))
    ).to eq(['09:00', '10:00', '11:00'])
  end

  it 'llama a la api de reservas y devuelve los datos esperados de la reserva' do
    api_url = 'http://fake_url.com'
    stub_request(:get, "#{api_url}/usuarios/0000000000/reservas")
      .to_return(status: 200, body: [{ 'id' => 1, 'fecha_hora' => '10-11-2025 18:00', 'deporte' => 'Futbol' }].to_json)

    conector_api = described_class.new(api_url)
    reservas = conector_api.reservas_usuario('0000000000')
    expect(reservas.size).to eq(1)
    expect(reservas.first['deporte']).to eq('Futbol')
  end

  it 'cancelar reserva devuelve true cuando la API responde 200' do
    id = 42
    user = '1234567890'

    stub_request(:patch, "#{api_url}/reservas/#{id}")
      .with(body: { username: user, estado: 'cancelada' }.to_json)
      .to_return(status: 200, body: { estado: 'cancelada' }.to_json)

    resultado = described_class.new(api_url).cancelar_reserva(id, user)

    expect(resultado).to be true
    expect(a_request(:patch, "#{api_url}/reservas/#{id}")).to have_been_made.once
  end

  it 'querer cancelar una reserva lanza ReservaNoCancelableError cuando la API responde 409' do
    id = 42
    user = '1234567890'
    stub_request_helper.stub_request_patch_cancelar_reserva_falla_con_body(id)

    expect { described_class.new(api_url).cancelar_reserva(id, user) }.to raise_error(Reserva::ReservaNoCancelableError)
  end

  describe 'reservas_cancelables_por_usuario' do
    before(:each) do
      reservas_response = [
        { 'id' => 1, 'fecha_hora' => (DateTime.now + 2).strftime('%d-%m-%Y %H:%M'), 'deporte' => 'Futbol', 'usuario' => username, 'cancha_id' => '1' },
        { 'id' => 2, 'fecha_hora' => (DateTime.now + 0.5).strftime('%d-%m-%Y %H:%M'), 'deporte' => 'Tennis', 'usuario' => username, 'cancha_id' => '2' },
        { 'id' => 3, 'fecha_hora' => (DateTime.now + 3).strftime('%d-%m-%Y %H:%M'), 'deporte' => 'Basquet', 'usuario' => username, 'cancha_id' => '3' }
      ].to_json
      stub_request_helper.stub_request_get_reservas_cancelables_usuario_exito(username, JSON.parse(reservas_response))
    end

    it 'reservas_cancelables_por_usuario llama a la api y devuelve las reservas cancelables' do
      resultado = ConectorApiReservas.new(api_url, nil)
      reservas = resultado.reservas_cancelables_por_usuario(username)

      primera_reserva = reservas.find { |r| r.id == 1 }
      expect(primera_reserva.deporte).to eq('Futbol')
      expect(primera_reserva.cancha_id).to eq('1')
      expect(primera_reserva.fecha_y_hora).to be_a(DateTime)
    end
  end

  private

  def stub_horarios(api_url, cancha_id, fecha, horarios)
    stub_request(:get, "#{api_url}/canchas/#{cancha_id}/disponibles?fecha=#{fecha}")
      .to_return(
        status: 200,
        body: { horarios_disponibles: horarios }.to_json,
        headers: { 'Content-Type' => 'application/json' }
      )
  end
end
