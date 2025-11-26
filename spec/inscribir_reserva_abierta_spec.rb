require 'spec_helper'
require_relative 'stub_request_helper'
require_relative 'bot_client_spec'

describe 'Reservas abiertas — disponibilidad de horarios', :reservas_abiertas do
  let(:api_url) { 'http://fake_url.com' }
  let(:stub_helper) { StubRequestHelper.new(api_url) }
  let(:user_id) { '141733544' }
  let(:token) { 'fake_token' }
  let(:app) { BotClient.new(token) }

  before(:each) do
    # Usuario registrado
    stub_helper.stub_request_get_usuario_registrado_exito(user_id)

    # Deportes y canchas
    stub_helper.stub_deportes_disponibles(api_url, %w[Futbol])
    stub_helper.stub_canchas_por_deporte('Futbol', [{ 'id' => 4, 'nombre' => 'Cancha 4' }])

    # Stub horarios disponibles del endpoint nuevo
    stub_request(:get, "#{api_url}/reservas/abiertas?cancha_id=4&fecha=28-11-2025")
      .to_return(
        status: 200,
        body: { 'horarios_disponibles' => ['16:00'] }.to_json,
        headers: { 'Content-Type' => 'application/json' }
      )

    stub_request(
      :get,
      "#{api_url}/canchas/4/disponibles_abiertas?fecha=28-11-2025"
    ).to_return(
      status: 200,
      body: { 'horarios_disponibles' => ['16:00'] }.to_json,
      headers: { 'Content-Type' => 'application/json' }
    )

    # Telegram básicos
    stub_helper.stub_request_telegram_llamadas_genericas

    dado_que_estoy_registrado(token)
  end

  def navegar_hasta_reservas_abiertas(token) # rubocop:disable Metrics/AbcSize
    cuando_envio_texto(token, 'Hola')

    stub_request(:post, "https://api.telegram.org/bot#{token}/sendMessage")
      .with(body: hash_including('text' => 'Menú'))
      .to_return(status: 200, body: { ok: true }.to_json)

    app.run_once

    when_i_send_keyboard_updates(token, 'Menú', 'reservar')
    app.run_once

    when_i_send_keyboard_updates(token, '¿Qué tipo de reserva querés hacer?', 'reservar_abierta')
    app.run_once

    stub_request(:post, "https://api.telegram.org/bot#{token}/sendMessage")
      .with(body: hash_including('text' => 'Seleccione el deporte'))
      .to_return(status: 200, body: { ok: true }.to_json)

    app.run_once

    when_i_send_keyboard_updates(token, 'Seleccione el deporte', 'deporte:abierta:Futbol')
    app.run_once

    stub_request(:post, "https://api.telegram.org/bot#{token}/sendMessage")
      .with(body: hash_including('text' => 'Seleccione la cancha'))
      .to_return(status: 200, body: { ok: true }.to_json)

    app.run_once

    when_i_send_keyboard_updates(token, 'Seleccione la cancha', 'cancha:abierta:Futbol:4')
    app.run_once
  end

  it 'RAH1 - Devuelve horarios disponibles correctamente sin intentar parsear reservas' do
    navegar_hasta_reservas_abiertas(token)

    stub_request(:post, "https://api.telegram.org/bot#{token}/sendMessage").with(body: hash_including('text' => 'Seleccione el horario')).to_return(status: 200, body: { ok: true }.to_json)

    when_i_send_keyboard_updates(token, 'Seleccione el día', 'dia:abierta:Futbol:4:28-11-2025')
    app.run_once

    stub_request(:post, "https://api.telegram.org/bot#{token}/sendMessage").with(body: hash_including('text' => 'Seleccione el horario')).to_return(status: 200, body: { ok: true }.to_json)

    app.run_once

    expect(a_request(:post, "https://api.telegram.org/bot#{token}/sendMessage").with { |req| URI.decode_www_form_component(req.body).include?('16:00') }).to have_been_made.at_least_once
  end
end
