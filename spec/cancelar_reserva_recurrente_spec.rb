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
    stub_helper.stub_request_post_reserva_exito_simple
    stub_helper.stub_request_telegram_llamadas_genericas
    stub_helper.stub_canchas_por_deporte('Futbol', [{ 'id' => 1, 'nombre' => 'Cancha 1' }])
    stub_helper.stub_canchas_por_deporte('Tennis', [{ 'id' => 2, 'nombre' => 'Cancha 2' }])
    stub_helper.stub_canchas_por_deporte('Basquet', [{ 'id' => 3, 'nombre' => 'Cancha 3' }])
    stub_helper.stub_horarios_disponibles_cancha('1', Date.today, ['09:00', '10:00', '18:00'])
    dado_que_estoy_registrado(token)
  end

  def entonces_obtengo_menu_principal(token)
    json_keyboard = {
      inline_keyboard: [
        [{ text: 'Reservar', callback_data: 'reservar' }],
        [{ text: 'Mis reservas', callback_data: 'mis_reservas' }],
        [{ text: 'Cancelar reserva', callback_data: 'ir_a_cancelar' }]
      ]
    }.to_json

    expect(
      a_request(:post, "https://api.telegram.org/bot#{token}/sendMessage")
        .with(body: hash_including('text' => 'Menú', 'reply_markup' => json_keyboard))
    ).to have_been_made.at_least_once
  end

  def entonces_obtengo_submenu_tipo_cancelacion(token)
    json_keyboard = {
      inline_keyboard: [
        [{ text: 'Cancelar reserva única', callback_data: 'cancelar_reserva_unica' }],
        [{ text: 'Cancelar reserva recurrente', callback_data: 'cancelar_reserva_recurrente' }]
      ]
    }.to_json

    expect(
      a_request(:post, "https://api.telegram.org/bot#{token}/sendMessage")
        .with(body: hash_including(
          'text' => '¿Qué tipo de reserva querés cancelar?',
          'reply_markup' => json_keyboard
        ))
    ).to have_been_made.at_least_once
  end

  def crear_reserva_cancelable(id, _dia_de_la_semana, deporte = 'Futbol', hora = '18:00', cancha_id = 'Cancha 1')
    {
      'id' => id,
      'username' => user_id,
      'deporte' => deporte,
      'cancha_id' => cancha_id,
      'dia_de_la_semana' => dia_de_la_semana,
      'hora' => hora
    }
  end

  def entonces_obtengo_menu_con_cancelar_recurrente(token)
    body = { "ok": true, "result": { "message_id": 99 } }

    stub_request(:post, "https://api.telegram.org/bot#{token}/sendMessage")
      .with(
        body: hash_including(
          'chat_id' => '141733544',
          'text' => 'Menú',
          'reply_markup' => '{
            "inline_keyboard":[[{
              "text":"Reservar","callback_data":"reservar"}],[{"text":"Mis reservas","callback_data":"mis_reservas"}],[{"text":"Cancelar reserva","callback_data":"cancelar_reserva_recurrente"
              }]]}'
        )
      )
      .to_return(status: 200, body: body.to_json, headers: {})
  end

  def navegar_hasta_submenu_cancelar(token)
    cuando_envio_texto(token, 'Hola')
    entonces_obtengo_menu_principal(token)
    app.run_once

    when_i_send_keyboard_updates(token, 'Menú', 'ir_a_cancelar')
    entonces_obtengo_submenu_tipo_cancelacion(token)
    app.run_once
  end

  def seleccionar_cancelar_recurrente(token)
    texto_submenu = '¿Qué tipo de reserva querés cancelar?'
    when_i_send_keyboard_updates(token, texto_submenu, 'cancelar_reserva_recurrente')
    app.run_once
  end

  def cancelar_reserva_especifica(token, reserva_id)
    when_i_send_keyboard_updates(token, 'Tus reservas:', "cancelar_reserva:#{reserva_id}")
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

  xit 'bCSRR1 - cancelar una reserva recurrente muestra las reservas recurrentes y confirma la cancelación' do
    reserva1 = crear_reserva_cancelable(1, 'Lunes', 'Futbol', '18:00')
    reserva2 = crear_reserva_cancelable(2, 'Miércoles', 'Tennis', '10:00')
    stub_reservas_recurrentes_usuario([reserva1, reserva2])
    stub_helper.stub_request_patch_cancelar_reserva_exito(1, user_id)
    navegar_hasta_submenu_cancelar(token)
    seleccionar_cancelar_recurrente(token)

    verificar_mensaje_telegram(token, /Tus reservas recurrentes:/)
    cancelar_reserva_especifica(token, 1)

    verificar_mensaje_telegram(token, /✅ La reserva recurrente ha sido cancelada exitosamente./)
  end
end
