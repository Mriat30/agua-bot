describe 'Cancelar reserva unica' do
  let(:api_url) { 'http://fake_url.com' }
  let(:stub_helper) { StubRequestHelper.new(api_url) }
  let(:user_id) { '141733544' }
  let(:token) { 'fake_token' }

  before(:each) do
    stub_helper.stub_deportes_disponibles(api_url, %w[Futbol Basquet Tennis])
    stub_helper.stub_request_get_usuario_registrado_exito(user_id)
    stub_helper.stub_request_post_reserva_exito_simple
    stub_helper.stub_request_telegram_llamadas_genericas
    stub_helper.stub_canchas_por_deporte('Futbol', [{ 'id' => 1, 'nombre' => 'Cancha 1' }])
    stub_helper.stub_canchas_por_deporte('Tennis', [{ 'id' => 2, 'nombre' => 'Cancha 2' }])
    stub_helper.stub_canchas_por_deporte('Basquet', [{ 'id' => 3, 'nombre' => 'Cancha 3' }])
    stub_helper.stub_horarios_disponibles_cancha('1', Date.today, ['09:00', '10:00', '18:00'])
  end

  xit 'bCR1 - Cancelar una reserva existente con mas de 24 horas de anticipación es exitoso' do
    reserva = crear_reserva(id: 1, dias_desde_hoy: 2)
    stub_helper.stub_request_get_reservas_usuario_exito(user_id, [reserva])
    stub_helper.stub_request_patch_reserva_exito('1')

    stub_request(:get, "#{api_url}/usuarios/#{user_id}/reservas")
      .to_return(status: 200, body: [reserva].to_json, headers: { 'Content-Type' => 'application/json' })

    navegar_hasta_cancelar_reserva(token, 1)
    verificar_mensaje_telegram(token, /Reserva cancelada con éxito/i)
  end

  xit 'bCR2 - Querer cancelar reservas unicas con menos de 24 horas de anticipación lanza error' do
    reserva = crear_reserva(id: 2, dias_desde_hoy: 1)
    stub_helper.stub_request_get_reservas_usuario_exito(user_id, [reserva])
    stub_helper.stub_request_patch_reserva_falla(2)

    navegar_hasta_cancelar_reserva(token, 2)
    verificar_mensaje_telegram(token, /No se puede cancelar con menos de 24 horas de anticipación/i)
  end

  xit 'bRC3 - Cuando intento cancelar una reserva unica pasada, solo se pueden cancelar reservas futuras' do
    reserva = crear_reserva(id: 3, dias_desde_hoy: -1)
    stub_helper.stub_request_get_reservas_usuario_exito(user_id, [reserva])
    stub_helper.stub_request_patch_reserva_falla(3)

    navegar_hasta_cancelar_reserva(token, 3)
    verificar_mensaje_telegram(token, /Solo se pueden cancelar reservas futuras/i)
  end

  private

  # Crear reservas con diferentes fechas
  def crear_reserva(id:, dias_desde_hoy:, hora: '18:00')
    {
      'id' => id,
      'deporte' => 'Futbol',
      'cancha' => 'Cancha 1',
      'fecha' => (Date.today + dias_desde_hoy).strftime('%d-%m-%Y'),
      'hora' => hora
    }
  end

  # Secuencia de navegación hasta cancelar
  def navegar_hasta_cancelar_reserva(token, reserva_id)
    dado_que_estoy_registrado(token)
    cuando_envio_texto(token, 'Hola')
    entonces_obtengo_boton_reservar(token)
    app = BotClient.new(token)
    app.run_once

    when_i_send_keyboard_updates(token, 'Menú', 'mis_reservas')
    app.run_once

    when_i_send_keyboard_updates(token, 'Tus reservas:', "cancelar_reserva:#{reserva_id}")
    app.run_once
  end

  # Verificación mensaje de Telegram
  def verificar_mensaje_telegram(token, texto_regex)
    expect(
      a_request(:post, "https://api.telegram.org/bot#{token}/sendMessage")
        .with(body: hash_including('text' => texto_regex))
    ).to have_been_made.at_least_once
  end
end
