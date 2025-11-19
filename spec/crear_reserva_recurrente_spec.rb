describe 'Crear reserva recurrente' do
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

    stub_helper.stub_canchas_por_deporte('Futbol', [{ 'id' => 1, 'nombre' => 'Cancha 1' }])
    stub_helper.stub_horarios_disponibles_cancha_recurrente('1', 'Lunes', ['09:00', '10:00', '11:00'])

    dado_que_estoy_registrado(token)
  end

  # Helpers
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
    # Formato nuevo: deporte:recurrente:Futbol
    elegir(token, 'Seleccione el deporte', 'deporte:recurrente:Futbol')
    # Formato nuevo: cancha:recurrente:Futbol:1
    elegir(token, 'Seleccione la cancha', 'cancha:recurrente:Futbol:1')
    # Formato nuevo: dia_semana:recurrente:Futbol:1:Lunes
    elegir(token, 'Seleccione el día de la semana', 'dia_semana:recurrente:Futbol:1:Lunes')
  end

  def navegar_hasta_dia_para_recurrente
    iniciar_conversacion(token)
    entonces_obtengo_menu_con_reserva_recurrente(token)
    elegir_menu(token, 'reservar_recurrente')
    elegir(token, 'Seleccione el deporte', 'deporte:recurrente:Futbol')
    elegir(token, 'Seleccione la cancha', 'cancha:recurrente:Futbol:1')
  end

  def intentar_crear_recurrente(token, dia:, hora:)
    iniciar_conversacion(token)
    entonces_obtengo_menu_con_reserva_recurrente(token)

    elegir_menu(token, 'reservar_recurrente')
    elegir(token, 'Seleccione el deporte', 'deporte:recurrente:Futbol')
    elegir(token, 'Seleccione la cancha', 'cancha:recurrente:Futbol:1')
    elegir(token, 'Seleccione el día de la semana', "dia_semana:recurrente:Futbol:1:#{dia}")
    elegir(token, 'Seleccione el horario', "hora:recurrente:Futbol:1:#{dia}:#{hora}")
  end

  def entonces_obtengo_menu_con_reserva_recurrente(token)
    body = { ok: true, result: { message_id: 99 } }

    stub_request(:post, "https://api.telegram.org/bot#{token}/sendMessage")
      .with(
        body: hash_including(
          'chat_id' => user_id,
          'text' => 'Menú',
          'reply_markup' => /Reservar turno recurrente/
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

  # TESTS
  # =========================

  it 'RRC1 - Crear una reserva recurrente correctamente' do
    stub_helper.stub_request_post_reserva_recurrente_exito(api_url, {
                                                             username: user_id,
                                                             deporte: 'Futbol',
                                                             cancha_id: 1,
                                                             dia_semana: 'Lunes',
                                                             hora: '10:00'
                                                           })

    navegar_hasta_crear_recurrente(token)

    # Selecciono la hora final - formato nuevo: hora:recurrente:Futbol:1:Lunes:10:00
    elegir(token, 'Seleccione el horario', 'hora:recurrente:Futbol:1:Lunes:10:00')

    verificar_mensaje_telegram(token, /Reserva recurrente realizada/i)
  end

  it 'RRC2 - El turno ocupado por una recurrente no debe mostrarse' do
    recurrente = crear_reserva_recurrente(id: 1, dia: 'Lunes', hora: '10:00')

    stub_helper.stub_request_get_reservas_recurrentes_usuario_exito(user_id, [recurrente])
    stub_helper.stub_horarios_disponibles_cancha_recurrente('1', 'Lunes', ['09:00', '11:00'])

    navegar_hasta_dia_para_recurrente
    elegir(token, 'Seleccione el día de la semana', 'dia_semana:recurrente:Futbol:1:Lunes')

    expect(
      a_request(:post, "https://api.telegram.org/bot#{token}/sendMessage")
        .with(body: hash_including('text' => /10:00/))
    ).not_to have_been_made
  end

  it 'RRC3 - No puedo crear dos recurrentes en el mismo horario' do
    existente = crear_reserva_recurrente(id: 99, dia: 'Lunes', hora: '10:00')

    stub_helper.stub_request_get_reservas_recurrentes_usuario_exito(user_id, [existente])
    stub_helper.stub_horarios_disponibles_cancha_recurrente('1', 'Lunes', ['09:00', '10:00', '11:00'])

    stub_helper.stub_request_post_reserva_recurrente_falla_conflicto(api_url)

    intentar_crear_recurrente(token, dia: 'Lunes', hora: '10:00')

    verificar_mensaje_telegram(token, /Turno ocupado, intente con otro horario/i)
  end

  it 'RRC4 - Una reserva recurrente ocupa el turno y no puede crearse una reserva única en ese horario' do
    existente = crear_reserva_recurrente(id: 42, dia: 'Lunes', hora: '10:00')

    stub_helper.stub_request_get_reservas_recurrentes_usuario_exito(user_id, [existente])
    stub_helper.stub_horarios_disponibles_cancha_recurrente('1', 'Lunes', ['10:00'])

    stub_helper.stub_request_post_reserva_recurrente_falla_conflicto(api_url)

    intentar_crear_recurrente(token, dia: 'Lunes', hora: '10:00')

    verificar_mensaje_telegram(token, /Turno ocupado, intente con otro horario/i)
  end
end
