describe 'Cancelar reserva recurrente' do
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
    stub_helper.stub_request_telegram_llamadas_genericas

    # Canchas por deporte
    stub_helper.stub_canchas_por_deporte('Futbol', [{ 'id' => 1, 'nombre' => 'Cancha 1' }])

    dado_que_estoy_registrado(token)
  end

  # Auxiliares
  # -------------------------
  def iniciar_conversacion(token)
    cuando_envio_texto(token, 'Hola')
    app.run_once
  end

  def elegir_menu(token, opcion)
    when_i_send_keyboard_updates(token, 'Menú', opcion)
    app.run_once
  end

  def elegir(token, prompt, opcion)
    when_i_send_keyboard_updates(token, prompt, opcion)
    app.run_once
  end

  def crear_reserva_recurrente(id:, deporte: 'Futbol', cancha: 'Cancha 1', dia: 'Lunes', hora: '10:00')
    {
      'id' => id,
      'username' => user_id,
      'deporte' => deporte,
      'cancha' => cancha,
      'dia_semana' => dia,
      'hora' => hora,
      'tipo' => 'recurrente'
    }
  end

  def navegar_hasta_crear_recurrente(token)
    iniciar_conversacion(token)
    entonces_obtengo_menu_con_reserva_recurrente(token)

    elegir_menu(token, 'reservar_recurrente')
    elegir(token, 'Seleccione el deporte', 'Futbol')
    elegir(token, 'Seleccione la cancha', 'cancha:1')
    elegir(token, 'Seleccione el día', 'dia:Lunes')
    elegir(token, 'Seleccione la hora', 'hora:10:00')
  end

  def navegar_a_reserva_unica(token)
    iniciar_conversacion(token)
    entonces_obtengo_menu(token)

    elegir_menu(token, 'reservar')
    elegir(token, 'Seleccione el deporte', 'Futbol')
    elegir(token, 'Seleccione la cancha', 'cancha:1')
    elegir(token, 'Seleccione una fecha', Date.today.strftime('%d-%m-%Y'))
  end

  def intentar_crear_recurrente(token, dia:, hora:)
    iniciar_conversacion(token)
    entonces_obtengo_menu_con_reserva_recurrente(token)

    elegir_menu(token, 'reservar_recurrente')
    elegir(token, 'Seleccione el deporte', 'Futbol')
    elegir(token, 'Seleccione la cancha', 'cancha:1')
    elegir(token, 'Seleccione el día', "dia:#{dia}")
    elegir(token, 'Seleccione la hora', "hora:#{hora}")
  end

  def entonces_obtengo_menu_con_reserva_recurrente(token)
    body = { "ok": true, "result": { "message_id": 99 } }

    stub_request(:post, "https://api.telegram.org/bot#{token}/sendMessage")
      .with(
        body: hash_including(
          'chat_id' => user_id,
          'text' => 'Menú',
          'reply_markup' => /Reservar recurrente/
        )
      )
      .to_return(status: 200, body: body.to_json)
  end

  def entonces_obtengo_menu(token)
    stub_request(:post, "https://api.telegram.org/bot#{token}/sendMessage")
      .with(body: hash_including('text' => 'Menú'))
      .to_return(status: 200, body: { ok: true }.to_json)
  end

  def navegar_hasta_cancelar_recurrente(token)
    cuando_envio_texto(token, 'Hola')
    entonces_obtengo_menu_con_cancelar_recurrente(token)
    app.run_once

    when_i_send_keyboard_updates(token, 'Menú', 'cancelar_reserva_recurrente')
    app.run_once
  end

  def entonces_obtengo_menu_con_cancelar_recurrente(token)
    body = { "ok": true, "result": { "message_id": 123 } }

    stub_request(:post, "https://api.telegram.org/bot#{token}/sendMessage")
      .with(
        body: hash_including(
          'chat_id' => user_id,
          'text' => 'Menú',
          'reply_markup' => /Cancelar reserva recurrente/
        )
      )
      .to_return(status: 200, body: body.to_json)
  end

  def verificar_mensaje_telegram(token, regex)
    expect(
      a_request(:post, "https://api.telegram.org/bot#{token}/sendMessage")
        .with(body: hash_including('text' => regex))
    ).to have_been_made.at_least_once
  end

  # Tests
  # -------------------------

  xit 'bRRC1 - Cancelar una reserva recurrente con más de 24 horas de anticipación es exitoso' do
    # Reserva recurrente válida
    reserva = crear_reserva_recurrente(id: 10)

    stub_helper.stub_request_get_reservas_recurrentes_usuario_exito(user_id, [reserva])
    stub_helper.stub_request_patch_reserva_recurrente_exito(api_url, '10')

    navegar_hasta_cancelar_recurrente(token)

    # Selecciono la reserva recurrente específica
    when_i_send_keyboard_updates(token, 'Tus reservas recurrentes:', 'cancelar_reserva_recurrente:10')
    app.run_once

    verificar_mensaje_telegram(token, /Reserva recurrente cancelada con éxito/i)
  end

  xit 'bRRC2 - La reserva recurrente ocupa el turno turnos del día y no debe mostrarse en horarios disponibles' do
    recurrente = reserva_recurrente(dia: 'Lunes', hora: '10:00')

    stub_helper.stub_request_get_reservas_recurrentes_usuario_exito(user_id, [recurrente])

    stub_helper.stub_horarios_disponibles_cancha('1', Date.today, ['09:00', '10:00', '11:00'])

    navegar_a_reserva_unica(token)

    expect(
      a_request(:post, "https://api.telegram.org/bot#{token}/sendMessage")
        .with(body: hash_including('text' => /10:00/))
    ).not_to have_been_made
  end

  xit 'bRRC3 - Si ya tengo una recurrente en ese horario, no puedo reservar una única' do
    recurrente = reserva_recurrente(dia: 'Lunes', hora: '10:00')

    stub_helper.stub_request_get_reservas_recurrentes_usuario_exito(user_id, [recurrente])

    # El único horario que server ofrece es justo el ocupado por recurrente
    stub_helper.stub_horarios_disponibles_cancha('1', Date.today, ['10:00'])

    navegar_a_reserva_unica(token)

    # El usuario intenta seleccionar el horario bloqueado
    when_i_send_keyboard_updates(token, 'Seleccione la hora', 'hora:10:00')
    app.run_once

    verificar_mensaje_telegram(token, /Ya tenés una reserva recurrente en este horario/i)
  end

  xit 'bRRC4 - Si ya tengo una recurrente en ese horario, no puedo crear otra recurrente' do
    recurrente_existente = crear_reserva_recurrente(id: 99, dia: 'Lunes', hora: '10:00')

    stub_helper.stub_request_get_reservas_recurrentes_usuario_exito(user_id, [recurrente_existente])
    stub_helper.stub_horarios_disponibles_cancha('1', Date.today, ['09:00', '10:00', '11:00'])

    intentar_crear_recurrente(token, dia: 'Lunes', hora: '10:00')

    verificar_mensaje_telegram(token, /Ya tenés una reserva recurrente en este horario/i)
  end
end
