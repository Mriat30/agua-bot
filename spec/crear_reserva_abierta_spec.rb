require 'spec_helper'
require_relative 'stub_request_helper'
require_relative 'bot_client_spec'

describe 'Crear reserva abierta' do
  let(:api_url) { 'http://fake_url.com' }
  let(:stub_helper) { StubRequestHelper.new(api_url) }
  let(:user_id) { '141733544' }
  let(:token) { 'fake_token' }
  let(:app) { BotClient.new(token) }

  before(:each) do
    stub_helper.stub_deportes_disponibles(api_url, %w[Futbol Basquet Tennis])
    stub_helper.stub_request_get_usuario_registrado_exito(user_id)
    stub_helper.stub_request_get_usuario_registrado_exito('715612264')
    stub_helper.stub_request_get_usuario_registrado_exito_por_username('141733544')
    stub_helper.stub_request_post_reserva_exito_simple
    stub_helper.stub_request_post_reserva_abierta_exito_dos
    stub_helper.stub_request_telegram_llamadas_genericas
    stub_helper.stub_canchas_por_deporte('Futbol', [{ 'id' => 1, 'nombre' => 'Cancha 1' }])
    stub_helper.stub_canchas_por_deporte('Tennis', [{ 'id' => 2, 'nombre' => 'Cancha 2' }])
    stub_helper.stub_canchas_por_deporte('Basquet', [{ 'id' => 3, 'nombre' => 'Cancha 3' }])
    stub_helper.stub_horarios_disponibles_cancha('1', Date.today, ['09:00', '10:00', '18:00'])
    stub_request(:get, %r{#{api_url}/canchas/1/disponibles_abiertas})
      .to_return(status: 200, body: { horarios: ['09:00', '10:00', '18:00'] }.to_json, headers: {})
    dado_que_estoy_registrado(token)
  end

  def crear_reserva_abierta(id:, dias_desde_hoy:, deporte: 'Futbol', hora: '18:00', cancha: 'Cancha 1')
    {
      'id' => id,
      'username' => user_id,
      'deporte' => deporte,
      'cancha' => cancha,
      'cancha_id' => cancha,
      'fecha' => (Date.today + dias_desde_hoy).strftime('%d-%m-%Y'),
      'fecha_y_hora' => "#{(Date.today + dias_desde_hoy).strftime('%d-%m-%Y')} #{hora}",
      'hora' => hora,
      'abierta' => true
    }
  end

  def entonces_obtengo_menu_principal(token)
    body = { "ok": true, "result": { "message_id": 99 } }

    stub_request(:post, "https://api.telegram.org/bot#{token}/sendMessage")
      .with(
        body: hash_including(
          'chat_id' => '141733544',
          'text' => 'Menú'
        )
      )
      .to_return(status: 200, body: body.to_json, headers: {})
  end

  def navegar_hasta_tipo_reserva(token)
    cuando_envio_texto(token, 'Hola')
    entonces_obtengo_menu_principal(token)
    app.run_once

    when_i_send_keyboard_updates(token, 'Menú', 'reservar')
    app.run_once
  end

  def seleccionar_reserva_abierta(token)
    when_i_send_keyboard_updates(token, '¿Qué tipo de reserva querés hacer?', 'reservar_abierta')
    app.run_once
  end

  def seleccionar_deporte(token, deporte)
    when_i_send_keyboard_updates(token, 'Seleccione el deporte', "deporte:abierta:#{deporte}")
    app.run_once
  end

  def seleccionar_cancha(token, cancha_id, deporte)
    when_i_send_keyboard_updates(token, 'Seleccione la cancha', "cancha:abierta:#{deporte}:#{cancha_id}")
    app.run_once
  end

  def seleccionar_dia(token, dias_offset, deporte, cancha_id)
    fecha = (Date.today + dias_offset).strftime('%d-%m-%Y')
    when_i_send_keyboard_updates(token, 'Seleccione el día', "dia:abierta:#{deporte}:#{cancha_id}:#{fecha}")
    app.run_once
  end

  def seleccionar_hora(token, hora, deporte, cancha_id, fecha)
    when_i_send_keyboard_updates(token, 'Seleccione el horario', "hora:abierta:#{deporte}:#{cancha_id}:#{fecha}:#{hora}")
    app.run_once
  end

  def confirmar_reserva_abierta(token)
    when_i_send_keyboard_updates(token, 'Por favor confirma tu reserva', 'confirmar_reserva')
    app.run_once
  end

  def verificar_mensaje_telegram(token, texto_regex, debe_existir: true)
    expectation = expect(
      a_request(:post, "https://api.telegram.org/bot#{token}/sendMessage")
        .with(body: hash_including('text' => texto_regex))
    )

    if debe_existir
      expectation.to have_been_made.at_least_once
    else
      expectation.not_to have_been_made
    end
  end

  def verificar_mensaje_contiene(token, texto_regex, debe_existir: true)
    expectation = expect(
      a_request(:post, "https://api.telegram.org/bot#{token}/sendMessage")
        .with(body: texto_regex)
    )

    if debe_existir
      expectation.to have_been_made.at_least_once
    else
      expectation.not_to have_been_made
    end
  end

  def entonces_obtengo_cancha_abierta(token)
    body = { "ok": true, "result": { "message_id": 99 } }
    stub_request(:post, "https://api.telegram.org/bot#{token}/sendMessage")
      .with(
        body: hash_including(
          'chat_id' => '141733544',
          'text' => 'Seleccione la cancha'
        )
      )
      .to_return(status: 200, body: body.to_json, headers: {})
  end

  def entonces_obtengo_dia_abierta(token)
    body = { "ok": true, "result": { "message_id": 99 } }

    stub_request(:post, "https://api.telegram.org/bot#{token}/sendMessage")
      .with(
        body: hash_including(
          'chat_id' => '141733544',
          'text' => 'Seleccione el día'
        )
      )
      .to_return(status: 200, body: body.to_json, headers: {})
  end

  def entonces_obtengo_horario_abierta(token)
    body = { "ok": true, "result": { "message_id": 99 } }

    stub_request(:post, "https://api.telegram.org/bot#{token}/sendMessage")
      .with(
        body: hash_including(
          'chat_id' => '141733544',
          'text' => 'Seleccione el horario'
        )
      )
      .to_return(status: 200, body: body.to_json, headers: {})
  end

  def entonces_obtengo_confirmacion_abierta(token)
    body = { "ok": true, "result": { "message_id": 99 } }
    stub_request(:post, "https://api.telegram.org/bot#{token}/sendMessage")
      .with(
        body: hash_including(
          'chat_id' => '141733544',
          'text' => /Por favor confirma tu reserva/i
        )
      )
      .to_return(status: 200, body: body.to_json, headers: {})
  end

  it 'bRA1 - Crear una reserva abierta exitosamente' do # rubocop:disable RSpec/ExampleLength
    navegar_hasta_tipo_reserva(token)
    seleccionar_reserva_abierta(token)

    entonces_obtengo_cancha_abierta(token)
    seleccionar_deporte(token, 'Futbol')

    entonces_obtengo_dia_abierta(token)
    seleccionar_cancha(token, '1', 'Futbol')

    entonces_obtengo_horario_abierta(token)
    seleccionar_dia(token, 2, 'Futbol', '1')

    entonces_obtengo_confirmacion_abierta(token)
    seleccionar_hora(token, '18:00', 'Futbol', '1', (Date.today + 2).strftime('%d-%m-%Y'))

    confirmar_reserva_abierta(token)

    verificar_mensaje_telegram(token, /Reserva abierta realizada/i)
  end

  it 'bRA2 - Ver reservas abiertas en el menú "Mis reservas"' do # rubocop:disable RSpec/ExampleLength
    reserva_abierta = crear_reserva_abierta(id: 1, dias_desde_hoy: 2, deporte: 'Futbol')

    stub_request(:get, "#{api_url}/usuarios/#{user_id}/reservas?abierta=true")
      .to_return(status: 200, body: [reserva_abierta].to_json, headers: { 'Content-Type' => 'application/json' })

    cuando_envio_texto(token, 'Hola')
    entonces_obtengo_menu_principal(token)
    app.run_once

    when_i_send_keyboard_updates(token, 'Menú', 'mis_reservas')
    app.run_once

    when_i_send_keyboard_updates(token, '¿Qué tipo de reservas querés ver?', 'mis_reservas_abiertas')
    app.run_once

    verificar_mensaje_telegram(token, /Tus reservas:/i)
    verificar_mensaje_telegram(token, /Deporte: Futbol/)
    verificar_mensaje_telegram(token, /18:00/)
  end

  it 'bRA3 - Ver múltiples reservas abiertas en "Mis reservas"' do # rubocop:disable RSpec/ExampleLength
    reserva_abierta1 = crear_reserva_abierta(id: 1, dias_desde_hoy: 2, deporte: 'Futbol', hora: '18:00')
    reserva_abierta2 = crear_reserva_abierta(id: 2, dias_desde_hoy: 3, deporte: 'Tennis', hora: '10:00', cancha: 'Cancha 2')

    stub_request(:get, "#{api_url}/usuarios/#{user_id}/reservas?abierta=true")
      .to_return(status: 200, body: [reserva_abierta1, reserva_abierta2].to_json, headers: { 'Content-Type' => 'application/json' })

    cuando_envio_texto(token, 'Hola')
    entonces_obtengo_menu_principal(token)
    app.run_once

    when_i_send_keyboard_updates(token, 'Menú', 'mis_reservas')
    app.run_once

    when_i_send_keyboard_updates(token, '¿Qué tipo de reservas querés ver?', 'mis_reservas_abiertas')
    app.run_once

    verificar_mensaje_telegram(token, /Tus reservas:/i)
    verificar_mensaje_telegram(token, /Futbol/)
    verificar_mensaje_telegram(token, /Tennis/)
  end

  it 'bRA4 - Ver reservas abiertas con estado' do # rubocop:disable RSpec/ExampleLength
    reserva_abierta = crear_reserva_abierta(id: 1, dias_desde_hoy: 2, deporte: 'Futbol')
    reserva_abierta['estado'] = 'activa'

    stub_request(:get, "#{api_url}/usuarios/#{user_id}/reservas?abierta=true")
      .to_return(status: 200, body: [reserva_abierta].to_json, headers: { 'Content-Type' => 'application/json' })

    cuando_envio_texto(token, 'Hola')
    entonces_obtengo_menu_principal(token)
    app.run_once

    when_i_send_keyboard_updates(token, 'Menú', 'mis_reservas')
    app.run_once

    when_i_send_keyboard_updates(token, '¿Qué tipo de reservas querés ver?', 'mis_reservas_abiertas')
    app.run_once

    verificar_mensaje_telegram(token, /Tus reservas:/i)
    verificar_mensaje_telegram(token, /Futbol/)
    verificar_mensaje_telegram(token, /Estado/)
  end
end
