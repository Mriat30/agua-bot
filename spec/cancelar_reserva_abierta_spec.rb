require 'spec_helper'
require_relative 'stub_request_helper'
require_relative 'bot_client_spec'

describe 'Cancelar reserva abierta' do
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
    stub_helper.stub_request_post_reserva_abierta_exito_dos
    stub_helper.stub_request_telegram_llamadas_genericas
    stub_helper.stub_canchas_por_deporte('Futbol', [{ 'id' => 1, 'nombre' => 'Cancha 1' }])
    stub_helper.stub_canchas_por_deporte('Tennis', [{ 'id' => 2, 'nombre' => 'Cancha 2' }])
    stub_helper.stub_canchas_por_deporte('Basquet', [{ 'id' => 3, 'nombre' => 'Cancha 3' }])
    stub_helper.stub_horarios_disponibles_cancha('1', Date.today, ['09:00', '10:00', '18:00'])
    dado_que_estoy_registrado(token)
  end

  def crear_reserva_abierta_cancelable(id:, dias_desde_hoy:, deporte: 'Futbol', hora: '18:00', cancha: 'Cancha 1')
    {
      'id' => id,
      'username' => user_id,
      'deporte' => deporte,
      'cancha' => cancha,
      'cancha_id' => cancha,
      'fecha' => (Date.today + dias_desde_hoy).strftime('%d-%m-%Y'),
      'fecha_y_hora' => "#{(Date.today + dias_desde_hoy).strftime('%d-%m-%Y')} #{hora}",
      'hora' => hora,
      'abierta' => true,
      'estado' => 'activa'
    }
  end

  # Helper para navegar hasta el menú de cancelar reserva
  def navegar_hasta_menu_cancelar(token)
    cuando_envio_texto(token, 'Hola')
    body = { "ok": true, "result": { "message_id": 99 } }
    stub_request(:post, "https://api.telegram.org/bot#{token}/sendMessage")
      .with(body: hash_including('chat_id' => '141733544', 'text' => 'Menú'))
      .to_return(status: 200, body: body.to_json, headers: {})
    app.run_once

    when_i_send_keyboard_updates(token, 'Menú', 'cancelar_reserva')
    app.run_once
  end

  def seleccionar_cancelar_reserva_abierta(token)
    when_i_send_keyboard_updates(token, '¿Qué reserva deseas cancelar?', 'cancelar_reserva_abierta')
    app.run_once
  end

  def cancelar_reserva_abierta_especifica(token, reserva_id)
    when_i_send_keyboard_updates(token, 'Tus reservas:', "cancelar_reserva_abierta:#{reserva_id}")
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

  it 'bCRA1 - Cancelar una reserva abierta con más de 24 horas de anticipación es exitoso' do
    reserva = crear_reserva_abierta_cancelable(id: 1, dias_desde_hoy: 2)
    stub_helper.stub_request_get_reservas_abiertas_cancelables_exito(api_url, user_id, [reserva])
    stub_helper.stub_request_patch_cancelar_reserva_abierta_exito_con_id(api_url, 1, user_id)

    navegar_hasta_menu_cancelar(token)
    seleccionar_cancelar_reserva_abierta(token)
    cancelar_reserva_abierta_especifica(token, 1)

    verificar_mensaje_telegram(token, /La reserva abierta ha sido cancelada exitosamente/i)
  end

  it 'bCRA4 - Ver solo reservas abiertas cancelables' do
    reserva_cancelable = crear_reserva_abierta_cancelable(id: 4, dias_desde_hoy: 2, deporte: 'Futbol')
    stub_helper.stub_request_get_reservas_abiertas_cancelables_exito(api_url, user_id, [reserva_cancelable])

    navegar_hasta_menu_cancelar(token)
    seleccionar_cancelar_reserva_abierta(token)

    verificar_mensaje_telegram(token, /Tus reservas:/i)
    verificar_mensaje_contiene(token, /Futbol/)
    verificar_mensaje_contiene(token, /Tennis/, debe_existir: false)
  end
end
