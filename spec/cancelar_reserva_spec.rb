require 'spec_helper'
require_relative 'stub_request_helper'
require_relative 'bot_client_spec'

describe 'Cancelar reserva unica' do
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
    stub_helper.stub_request_telegram_llamadas_genericas
    stub_helper.stub_canchas_por_deporte('Futbol', [{ 'id' => 1, 'nombre' => 'Cancha 1' }])
    stub_helper.stub_canchas_por_deporte('Tennis', [{ 'id' => 2, 'nombre' => 'Cancha 2' }])
    stub_helper.stub_canchas_por_deporte('Basquet', [{ 'id' => 3, 'nombre' => 'Cancha 3' }])
    stub_helper.stub_horarios_disponibles_cancha('1', Date.today, ['09:00', '10:00', '18:00'])
    dado_que_estoy_registrado(token)
  end

  # Helper para crear reservas cancelables
  def crear_reserva_cancelable(id:, dias_desde_hoy:, deporte: 'Futbol', hora: '18:00', cancha: 'Cancha 1')
    {
      'id' => id,
      'username' => user_id,
      'deporte' => deporte,
      'cancha' => cancha,
      'cancha_id' => cancha,
      'fecha' => (Date.today + dias_desde_hoy).strftime('%d-%m-%Y'),
      'fecha_y_hora' => "#{(Date.today + dias_desde_hoy).strftime('%d-%m-%Y')} #{hora}",
      'hora' => hora
    }
  end

  # Helper para stub del menú con opción de cancelar
  def entonces_obtengo_menu_con_cancelar(token)
    body = { "ok": true, "result": { "message_id": 99 } }

    stub_request(:post, "https://api.telegram.org/bot#{token}/sendMessage")
      .with(
        body: hash_including(
          'chat_id' => '141733544',
          'text' => 'Menú',
          'reply_markup' => '{
          "inline_keyboard":[[{"text":"Reservar","callback_data":"reservar"}],[{"text":"Mis reservas","callback_data":"mis_reservas"}],[{"text":"Cancelar reserva","callback_data":"cancelar_reserva"
          }]]}'
        )
      )
      .to_return(status: 200, body: body.to_json, headers: {})
  end

  # Helper para navegar hasta seleccionar una reserva para cancelar
  def navegar_hasta_seleccion_reserva_cancelable(token)
    cuando_envio_texto(token, 'Hola')
    entonces_obtengo_menu_con_cancelar(token)
    app.run_once

    when_i_send_keyboard_updates(token, 'Menú', 'cancelar_reserva')
    app.run_once

    when_i_send_keyboard_updates(token, '¿Qué reserva deseas cancelar?', 'cancelar_reserva_unica')
    app.run_once
  end

  # Helper para cancelar una reserva específica
  def cancelar_reserva_especifica(token, reserva_id)
    when_i_send_keyboard_updates(token, 'Tus reservas:', "cancelar_reserva:#{reserva_id}")
    app.run_once
  end

  # Helper para verificar mensaje de Telegram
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

  # Helper para verificar que un mensaje contiene cierto texto (sin hash_including)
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

  it 'bCR1 - Cancelar una reserva existente con mas de 24 horas de anticipación es exitoso' do
    reserva = crear_reserva_cancelable(id: 1, dias_desde_hoy: 2)
    stub_helper.stub_request_get_reservas_cancelables_usuario_exito(user_id, [reserva])
    stub_helper.stub_request_patch_cancelar_reserva_exito(1, user_id)

    navegar_hasta_seleccion_reserva_cancelable(token)
    cancelar_reserva_especifica(token, 1)

    verificar_mensaje_telegram(token, /Reserva cancelada con éxito/i)
  end

  it 'bCR2 - Querer cancelar reservas unicas con menos de 24 horas de anticipación lanza error' do
    stub_helper.stub_request_get_reservas_cancelables_usuario_exito(user_id, [])
    stub_helper.stub_request_patch_cancelar_reserva_falla(2, user_id)

    navegar_hasta_seleccion_reserva_cancelable(token)
    cancelar_reserva_especifica(token, 2)

    verificar_mensaje_telegram(token, /Esta reserva no puede ser cancelada. Por favor intente con otra/i)
  end

  it 'bCR3 - Al ver el menu "¿Qué reserva deseas cancelar?", solo veo las reservas cancelables' do
    reserva_futbol = crear_reserva_cancelable(id: 1, dias_desde_hoy: 2, deporte: 'Futbol')
    stub_helper.stub_request_get_reservas_cancelables_usuario_exito(user_id, [reserva_futbol])

    navegar_hasta_seleccion_reserva_cancelable(token)

    verificar_mensaje_telegram(token, /Tus reservas:/i)
    verificar_mensaje_contiene(token, /Futbol/)
    verificar_mensaje_telegram(token, /Basquet/, debe_existir: false)
  end
end
