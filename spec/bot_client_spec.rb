require 'spec_helper'
require 'web_mock'
require_relative 'stub_request_helper'
# Uncomment to use VCR
# require 'vcr_helper'

require "#{File.dirname(__FILE__)}/../app/bot_client"

def cuando_envio_texto(token, message_text)
  body = { "ok": true, "result": [{ "update_id": 693_981_718,
                                    "message": { "message_id": 11,
                                                 "from": { "id": 141_733_544, "is_bot": false, "first_name": 'Emilio', "last_name": 'Gutter', "username": 'egutter', "language_code": 'en' },
                                                 "chat": { "id": 141_733_544, "first_name": 'Emilio', "last_name": 'Gutter', "username": 'egutter', "type": 'private' },
                                                 "date": 1_557_782_998, "text": message_text,
                                                 "entities": [{ "offset": 0, "length": 6, "type": 'bot_command' }] } }] }

  stub_request(:any, "https://api.telegram.org/bot#{token}/getUpdates")
    .to_return(body: body.to_json, status: 200, headers: { 'Content-Length' => 3 })
end

def when_i_send_keyboard_updates(token, message_text, inline_selection)
  body = {
    "ok": true, "result": [{
      "update_id": 866_033_907,
      "callback_query": { "id": '608740940475689651', "from": { "id": 141_733_544, "is_bot": false, "first_name": 'Emilio', "last_name": 'Gutter', "username": 'egutter', "language_code": 'en' },
                          "message": {
                            "message_id": 626,
                            "from": { "id": 715_612_264, "is_bot": true, "first_name": 'fiuba-memo2-prueba', "username": 'fiuba_memo2_bot' },
                            "chat": { "id": 141_733_544, "first_name": 'Emilio', "last_name": 'Gutter', "username": 'egutter', "type": 'private' },
                            "date": 1_595_282_006,
                            "text": message_text,
                            "reply_markup": {
                              "inline_keyboard": [
                                [{ "text": 'Jon Snow', "callback_data": '1' }],
                                [{ "text": 'Daenerys Targaryen', "callback_data": '2' }],
                                [{ "text": 'Ned Stark', "callback_data": '3' }]
                              ]
                            }
                          },
                          "chat_instance": '2671782303129352872',
                          "data": inline_selection }
    }]
  }

  stub_request(:any, "https://api.telegram.org/bot#{token}/getUpdates")
    .to_return(body: body.to_json, status: 200, headers: { 'Content-Length' => 3 })
end

def entonces_obtengo_texto(token, message_text)
  body = { "ok": true,
           "result": { "message_id": 12,
                       "from": { "id": 715_612_264, "is_bot": true, "first_name": 'fiuba-memo2-prueba', "username": 'fiuba_memo2_bot' },
                       "chat": { "id": 141_733_544, "first_name": 'Emilio', "last_name": 'Gutter', "username": 'egutter', "type": 'private' },
                       "date": 1_557_782_999, "text": message_text } }

  stub_request(:post, "https://api.telegram.org/bot#{token}/sendMessage")
    .with(
      body: { 'chat_id' => '141733544', 'text' => message_text }
    )
    .to_return(status: 200, body: body.to_json, headers: {})
end

def configurar_stubs_registro(api_url)
  stub_helper = StubRequestHelper.new(api_url)
  stub_helper.stub_request_post_usuarios_exito
  stub_helper.stub_request_get_usuario_registrado_falla('141733544')
  ENV['API_URL'] = api_url
end

def ejecutar_flujo_registro(token, app)
  cuando_envio_texto(token, 'user@gmail.com')
  entonces_obtengo_texto(token, 'Decime tu nombre:')
  app.run_once

  cuando_envio_texto(token, 'Usuario Nuevo')
  entonces_obtengo_texto(token, 'Registro exitoso!')
  app.run_once
end

def dado_que_estoy_registrado(token)
  api_url = 'http://fake_url.com'
  configurar_stubs_registro(api_url)

  cuando_envio_texto(token, 'Hola')
  then_i_get_register_keyboard(token)
  app = BotClient.new(token)
  app.run_once

  when_i_send_keyboard_updates(token, '¿Querés registrarte?', 'register')
  entonces_obtengo_texto(token, 'Decime tu email:')
  app.run_once

  ejecutar_flujo_registro(token, app)
end

def then_i_get_register_keyboard(token)
  body = { "ok": true, "result": { "message_id": 99 } }

  stub_request(:post, "https://api.telegram.org/bot#{token}/sendMessage")
    .with(
      body: hash_including(
        'chat_id' => '141733544',
        'text' => '¿Querés registrarte?',
        'reply_markup' => '{"inline_keyboard":[[{"text":"Registrarme","callback_data":"register"}]]}'
      )
    )
    .to_return(status: 200, body: body.to_json, headers: {})
end

def entonces_obtengo_boton_reservar(token)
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

def then_i_get_sport_selection_keyboard(token)
  body = { "ok": true, "result": { "message_id": 99 } }
  # Usamos el body exacto del error de WebMock para asegurar el match
  reply_markup = {
    inline_keyboard: [
      [{ 'text' => 'Futbol',  'callback_data' => 'deporte:Futbol' }],
      [{ 'text' => 'Basquet', 'callback_data' => 'deporte:Basquet' }],
      [{ 'text' => 'Tennis',  'callback_data' => 'deporte:Tennis' }]
    ]
  }.to_json

  exact_body = {
    'chat_id' => '141733544',
    'reply_markup' => reply_markup,
    'text' => 'Seleccione el deporte'
  }

  stub_request(:post, "https://api.telegram.org/bot#{token}/sendMessage")
    .with(body: exact_body)
    .to_return(status: 200, body: body.to_json, headers: {})
end

describe 'BotClient' do
  let(:token) { 'fake_token' }
  let(:api_url) { 'http://fake_url.com' }
  let(:stub_helper) { StubRequestHelper.new(api_url, token) }
  let(:user_id) { '141733544' }
  let(:app) { BotClient.new(token) }

  before(:each) do
    ENV['API_URL'] = api_url
  end

  it 'should get a /version message and respond with current version' do
    token = 'fake_token'

    cuando_envio_texto(token, '/version')
    entonces_obtengo_texto(token, Version.current)

    app = BotClient.new(token)

    app.run_once
  end

  describe 'La reserva es exitosa' do
    before(:each) do
      stub_helper.stub_deportes_disponibles(api_url, %w[Futbol Basquet Tennis])
      stub_helper.stub_request_get_usuario_registrado_exito(user_id)
      stub_helper.stub_request_post_reserva_exito_simple
      stub_helper.stub_request_telegram_llamadas_genericas
      dado_que_estoy_registrado(token)
    end

    # rubocop:disable RSpec/ExampleLength
    it 'bRC1 - Cuando intento reservar una cancha estando registrado y hay disponibilidad, es exitoso' do
      stub_helper.stub_canchas_por_deporte('Futbol', [{ 'id' => 1, 'nombre' => 'Cancha 1' }])
      stub_helper.stub_canchas_por_deporte('Tennis', [{ 'id' => 2, 'nombre' => 'Cancha 2' }])
      stub_helper.stub_canchas_por_deporte('Basquet', [{ 'id' => 3, 'nombre' => 'Cancha 3' }])
      stub_helper.stub_horarios_disponibles_cancha('1', Date.today, ['09:00', '10:00', '18:00'])

      # 1. Mostrar menú
      cuando_envio_texto(token, 'Hola')
      entonces_obtengo_boton_reservar(token)
      app.run_once

      # 2. Al 'Reservar' → pide seleccionar deporte
      when_i_send_keyboard_updates(token, 'Menú', 'reservar')
      app.run_once

      # 3. Seleccionar deporte → pide cancha
      when_i_send_keyboard_updates(token, 'Seleccione el deporte', 'deporte:Futbol')
      app.run_once

      # 4. Seleccionar cancha → pide día
      when_i_send_keyboard_updates(token, 'Seleccione la cancha', 'cancha:Futbol:1')
      app.run_once

      # 5. Seleccionar día → pide horario
      first_day = Date.today.strftime('%d-%m-%Y')
      when_i_send_keyboard_updates(token, 'Seleccione el día', "dia:Futbol:1:#{first_day}")
      app.run_once

      # 6. Seleccionar horario → confirma reserva
      when_i_send_keyboard_updates(token, 'Seleccione el horario', "hora:Futbol:1:#{first_day}:18:00")
      app.run_once

      expect(
        a_request(:post, "https://api.telegram.org/bot#{token}/sendMessage")
          .with(body: hash_including('text' => /Reserva realizada/i))
      ).to have_been_made.at_least_once
    end
  end

  it 'bRC2 - Cuando intento reservar una cancha en horario ocupado estando registrado, muestra mensaje Turno ocupado, intente con otro horario' do
    token = 'prueba'
    api_url = 'http://fake_url.com'
    ENV['API_URL'] = api_url

    stub_helper = StubRequestHelper.new(api_url)
    stub_helper.stub_deportes_disponibles(api_url, %w[Futbol Basquet Tennis])
    stub_helper.stub_request_get_usuario_registrado_exito('141733544')
    stub_helper.stub_canchas_por_deporte('Futbol', [{ 'id' => 1, 'nombre' => 'Cancha 1' }])
    stub_helper.stub_canchas_por_deporte('Tennis', [{ 'id' => 2, 'nombre' => 'Cancha 2' }])
    stub_helper.stub_canchas_por_deporte('Basquet', [{ 'id' => 3, 'nombre' => 'Cancha 3' }])
    stub_helper.stub_horarios_disponibles_cancha('1', Date.today, ['09:00', '10:00', '18:00'])

    # Simular respuesta de reserva fallida por horario ocupado
    stub_request(:post, "#{api_url}/reservas")
      .to_return(status: 409, body: { success: false, error: 'Turno ocupado' }.to_json, headers: {})

    stub_request(:any, "https://api.telegram.org/bot#{token}/getUpdates")
      .to_return(status: 200, body: '{}', headers: {})
    stub_request(:post, "https://api.telegram.org/bot#{token}/sendMessage")
      .to_return(status: 200, body: '{}', headers: {})

    dado_que_estoy_registrado(token)
    app = BotClient.new(token)

    # 1. Mostrar menú
    cuando_envio_texto(token, 'Hola')
    entonces_obtengo_boton_reservar(token)
    app.run_once

    # 2. Al 'Reservar' → pide seleccionar deporte
    when_i_send_keyboard_updates(token, 'Menú', 'reservar')
    app.run_once

    # 3. Seleccionar deporte → pide cancha
    when_i_send_keyboard_updates(token, 'Seleccione el deporte', 'deporte:Futbol')
    app.run_once

    # 4. Seleccionar cancha → pide día
    when_i_send_keyboard_updates(token, 'Seleccione la cancha', 'cancha:Futbol:1')
    app.run_once

    # 5. Seleccionar día → pide horario
    first_day = Date.today.strftime('%d-%m-%Y')
    when_i_send_keyboard_updates(token, 'Seleccione el día', "dia:Futbol:1:#{first_day}")
    app.run_once

    # 6. Seleccionar horario → confirma reserva (debería fallar y notificar)
    when_i_send_keyboard_updates(token, 'Seleccione el horario', "hora:Futbol:1:#{first_day}:18:00")
    app.run_once

    expect(
      a_request(:post, "https://api.telegram.org/bot#{token}/sendMessage")
        .with(body: hash_including('text' => /Turno ocupado, intente con otro horario/i))
    ).to have_been_made.at_least_once
  end

  # it 'responde con botón de registración cuando envío un texto' do
  #  token = 'prueba'
  #  api_url = 'http://fake_url.com'
  #  ENV['API_URL'] = api_url
  #
  #  stub_helper = StubRequestHelper.new(api_url)
  #  stub_helper.stub_request_get_usuario_registrado_falla('141733544')

  # then_i_get_register_keyboard(token)
  #
  # cuando_envio_texto(token, 'Hola')
  #  app = BotClient.new(token)
  #
  #  app.run_once
  # end

  it 'bRU1 - Cuando intento registrarme con mail no tomado, es exitoso' do
    token = 'fake_token'
    api_url = 'http://fake_url.com'

    stub_helper = StubRequestHelper.new(api_url)
    # stub de la llamada a la API externa que realiza el registro
    stub_helper.stub_request_post_usuarios_exito
    # stub para verificar que el usuario NO está registrado
    stub_helper.stub_request_get_usuario_registrado_falla('141733544')

    then_i_get_register_keyboard(token)

    ENV['API_URL'] = api_url

    # paso 1: envío un texto cualquiera -> debería recibir el teclado de "Registrarme"
    cuando_envio_texto(token, 'Hola')
    entonces_obtengo_boton_reservar(token)
    app = BotClient.new(token)
    app.run_once

    # paso 2: presiono el botón "Registrarme" (callback)
    when_i_send_keyboard_updates(token, '¿Querés registrarte?', 'register')
    entonces_obtengo_texto(token, 'Decime tu email:')
    app.run_once

    # paso 3: envío el email -> espera el nombre
    cuando_envio_texto(token, 'user@gmail.com')
    entonces_obtengo_texto(token, 'Decime tu nombre:')
    app.run_once

    # paso 4: envío el nombre -> debe intentar registrar y responder "Registro exitoso!"
    cuando_envio_texto(token, 'Usuario Nuevo')
    entonces_obtengo_texto(token, 'Registro exitoso!')
    app.run_once
  end

  it 'dado que estoy registrado, cuando envío un texto, obtengo opción reservar en el menú' do
    token = 'prueba'
    api_url = 'http://fake_url.com'
    ENV['API_URL'] = api_url

    stub_helper = StubRequestHelper.new(api_url)
    stub_helper.stub_request_get_usuario_registrado_exito('141733544')

    entonces_obtengo_boton_reservar(token)
    dado_que_estoy_registrado(token)

    cuando_envio_texto(token, 'Hola')
    app = BotClient.new(token)

    app.run_once # se intenta enviar el Menú

    # Asegurar que se haya hecho la llamada al menú.
    expect(
      a_request(:post, "https://api.telegram.org/bot#{token}/sendMessage")
        .with(body: hash_including('text' => 'Menú'))
    ).to have_been_made.at_least_once
  end

  it 'cuando quiero reservar en el menú, me muestra las opciones de deportes' do
    token = 'prueba'
    api_url = 'http://fake_url.com'
    ENV['API_URL'] = api_url

    stub_helper = StubRequestHelper.new(api_url)
    # Stub la API de deportes
    stub_helper.stub_deportes_disponibles(api_url, %w[Futbol Basquet Tennis])
    stub_helper.stub_request_get_usuario_registrado_exito('141733544')
    stub_helper.stub_canchas_por_deporte('Futbol', [{ 'id' => 1, 'nombre' => 'Cancha 1' }])
    stub_helper.stub_canchas_por_deporte('Tennis', [{ 'id' => 2, 'nombre' => 'Cancha 2' }])
    stub_helper.stub_canchas_por_deporte('Basquet', [{ 'id' => 3, 'nombre' => 'Cancha 3' }])

    # Stubs de Telegram
    entonces_obtengo_boton_reservar(token)
    then_i_get_sport_selection_keyboard(token)

    # Registrar usuario
    dado_que_estoy_registrado(token)

    # 1. Enviar 'Hola' (muestra el Menú, usando el stub entonces_obtengo_boton_reservar)
    cuando_envio_texto(token, 'Hola')
    app = BotClient.new(token)
    app.run_once

    # 2. Hacer click en 'Reservar'
    when_i_send_keyboard_updates(token, 'Menú', 'reservar')

    # 3. Este run_once llama a la API externa (stubbeada) y luego intenta enviar
    app.run_once

    # Verificar que se envió la selección de deportes
    expect(
      a_request(:post, "https://api.telegram.org/bot#{token}/sendMessage")
        .with(body: hash_including('text' => 'Seleccione el deporte'))
    ).to have_been_made
  end

  it 'al seleccionar reservar y el deporte, se muestran las opciones de canchas' do
    token = 'prueba'
    api_url = 'http://fake_url.com'
    ENV['API_URL'] = api_url

    stub_helper = StubRequestHelper.new(api_url)
    stub_helper.stub_deportes_disponibles(api_url, %w[Futbol Basquet Tennis])
    stub_helper.stub_request_get_usuario_registrado_exito('141733544')
    stub_helper.stub_canchas_por_deporte('Futbol', [{ 'id' => 1, 'nombre' => 'Cancha 1' }])
    stub_helper.stub_canchas_por_deporte('Tennis', [{ 'id' => 2, 'nombre' => 'Cancha 2' }])
    stub_helper.stub_canchas_por_deporte('Basquet', [{ 'id' => 3, 'nombre' => 'Cancha 3' }])

    stub_request(:any, "https://api.telegram.org/bot#{token}/getUpdates")
      .to_return(status: 200, body: '{}', headers: {})
    stub_request(:post, "https://api.telegram.org/bot#{token}/sendMessage")
      .to_return(status: 200, body: '{}', headers: {})

    dado_que_estoy_registrado(token)
    cuando_envio_texto(token, 'Hola')
    app = BotClient.new(token)
    app.run_once

    when_i_send_keyboard_updates(token, 'Menú', 'reservar')
    app.run_once

    when_i_send_keyboard_updates(token, 'Seleccione el deporte', 'deporte:Tennis')
    app.run_once

    expect(
      a_request(:post, "https://api.telegram.org/bot#{token}/sendMessage")
        .with(body: hash_including('text' => 'Seleccione la cancha')) # ← Cambiar aquí
    ).to have_been_made
  end

  it 'al seleccionar un día, se muestran los horarios (paginar de a 5)' do
    token = 'prueba'
    api_url = 'http://fake_url.com'
    ENV['API_URL'] = api_url

    stub_helper = StubRequestHelper.new(api_url)
    stub_helper.stub_deportes_disponibles(api_url, %w[Futbol Basquet Tennis])
    stub_helper.stub_request_get_usuario_registrado_exito('141733544')
    stub_helper.stub_canchas_por_deporte('Futbol', [{ 'id' => 1, 'nombre' => 'Cancha 1' }])
    stub_helper.stub_canchas_por_deporte('Tennis', [{ 'id' => 2, 'nombre' => 'Cancha 2' }])
    stub_helper.stub_canchas_por_deporte('Basquet', [{ 'id' => 3, 'nombre' => 'Cancha 3' }])
    stub_helper.stub_horarios_disponibles_cancha('2', Date.today, ['09:00', '10:00', '11:00'])

    # permitir llamadas genéricas a Telegram
    stub_request(:any, "https://api.telegram.org/bot#{token}/getUpdates")
      .to_return(status: 200, body: '{}', headers: {})
    stub_request(:post, "https://api.telegram.org/bot#{token}/sendMessage")
      .to_return(status: 200, body: '{}', headers: {})

    dado_que_estoy_registrado(token)
    cuando_envio_texto(token, 'Hola')
    app = BotClient.new(token)
    app.run_once

    when_i_send_keyboard_updates(token, 'Menú', 'reservar')
    app.run_once

    when_i_send_keyboard_updates(token, 'Seleccione el deporte', 'deporte:Tennis')
    app.run_once

    # NUEVO: Seleccionar cancha
    when_i_send_keyboard_updates(token, 'Seleccione la cancha', 'cancha:Tennis:2')
    app.run_once

    # seleccionar el primer día generado por el bot
    first_day = Date.today.strftime('%d-%m-%Y')
    when_i_send_keyboard_updates(token, 'Seleccione el día', "dia:Tennis:2:#{first_day}")
    app.run_once

    expect(
      a_request(:post, "https://api.telegram.org/bot#{token}/sendMessage")
        .with(body: hash_including('text' => 'Seleccione el horario'))
    ).to have_been_made
  end

  describe 'Mostrar mis reservas' do
    before(:each) do
      stub_helper.stub_request_get_usuario_registrado_exito(user_id)
    end

    it 'dado que estoy registrado y NO tengo reservas, cuando selecciono "Mis reservas", muestra mensaje sin reservas' do
      token = 'prueba'
      api_url = 'http://fake_url.com'
      ENV['API_URL'] = api_url

      stub_helper = StubRequestHelper.new(api_url)
      stub_helper.stub_request_get_usuario_registrado_exito('141733544')
      stub_request(:get, "#{api_url}/usuarios/141733544/reservas")
        .to_return(status: 200, body: [].to_json, headers: { 'Content-Type' => 'application/json' })

      stub_request(:any, "https://api.telegram.org/bot#{token}/getUpdates")
        .to_return(status: 200, body: '{}', headers: {})
      stub_request(:post, "https://api.telegram.org/bot#{token}/sendMessage")
        .to_return(status: 200, body: '{}', headers: {})

      dado_que_estoy_registrado(token)

      cuando_envio_texto(token, 'Hola')
      app = BotClient.new(token)
      app.run_once

      when_i_send_keyboard_updates(token, 'Menú', 'mis_reservas')
      app.run_once

      expect(
        a_request(:get, "#{api_url}/usuarios/141733544/reservas")
      ).to have_been_made.once

      expect(
        a_request(:post, "https://api.telegram.org/bot#{token}/sendMessage")
        .with(body: hash_including('text' => /No tenés reservas/i))
      ).to have_been_made.at_least_once
    end

    it 'dado que estoy registrado y tengo reservas, cuando selecciono "Mis reservas", las muestra correctamente' do
      token = 'prueba'
      api_url = 'http://fake_url.com'
      ENV['API_URL'] = api_url

      stub_helper = StubRequestHelper.new(api_url)
      stub_helper.stub_request_get_usuario_registrado_exito('141733544')

      reservas_response = [
        {
          'deporte' => 'Futbol',
          'cancha' => 'Cancha 1',
          'fecha' => '15-11-2025',
          'hora' => '18:00'
        }
      ]

      stub_request(:get, "#{api_url}/usuarios/141733544/reservas")
        .to_return(status: 200, body: reservas_response.to_json, headers: { 'Content-Type' => 'application/json' })

      stub_request(:any, "https://api.telegram.org/bot#{token}/getUpdates")
        .to_return(status: 200, body: '{}', headers: {})
      stub_request(:post, "https://api.telegram.org/bot#{token}/sendMessage")
        .to_return(status: 200, body: '{}', headers: {})

      dado_que_estoy_registrado(token)

      cuando_envio_texto(token, 'Hola')
      app = BotClient.new(token)
      app.run_once

      when_i_send_keyboard_updates(token, 'Menú', 'mis_reservas')
      app.run_once

      expect(
        a_request(:get, "#{api_url}/usuarios/141733544/reservas")
      ).to have_been_made.once

      expect(
        a_request(:post, "https://api.telegram.org/bot#{token}/sendMessage")
        .with(body: hash_including('text' => /Tus reservas:/i))
      ).to have_been_made.at_least_once

      expect(
        a_request(:post, "https://api.telegram.org/bot#{token}/sendMessage")
        .with(body: hash_including('text' => /Futbol/))
      ).to have_been_made.at_least_once
    end
  end

  it 'Cuando intento reservar una cancha estando registrado y hay disponibilidad, es exitoso' do
    stub_helper.stub_deportes_disponibles(api_url, %w[Futbol Basquet Tennis])
    stub_helper.stub_request_get_usuario_registrado_exito(user_id)
    stub_helper.stub_request_post_reserva_exito_simple
    stub_helper.stub_request_telegram_llamadas_genericas
    stub_helper.stub_canchas_por_deporte('Futbol', [{ 'id' => 1, 'nombre' => 'Cancha 1' }])
    stub_helper.stub_canchas_por_deporte('Tennis', [{ 'id' => 2, 'nombre' => 'Cancha 2' }])
    stub_helper.stub_canchas_por_deporte('Basquet', [{ 'id' => 3, 'nombre' => 'Cancha 3' }])
    stub_helper.stub_horarios_disponibles_cancha('1', Date.today, ['09:00', '10:00', '18:00'])

    dado_que_estoy_registrado(token)
    app = BotClient.new(token)

    # 1. Mostrar menú
    cuando_envio_texto(token, 'Hola')
    entonces_obtengo_boton_reservar(token)
    app.run_once

    # 2. Al 'Reservar' → pide seleccionar deporte
    when_i_send_keyboard_updates(token, 'Menú', 'reservar')
    app.run_once

    # 3. Seleccionar deporte → pide cancha
    when_i_send_keyboard_updates(token, 'Seleccione el deporte', 'deporte:Futbol')
    app.run_once

    # 4. Seleccionar cancha → pide día
    when_i_send_keyboard_updates(token, 'Seleccione la cancha', 'cancha:Futbol:1')
    app.run_once

    # 5. Seleccionar día → pide horario
    first_day = Date.today.strftime('%d-%m-%Y')
    when_i_send_keyboard_updates(token, 'Seleccione el día', "dia:Futbol:1:#{first_day}")
    app.run_once

    # 6. Seleccionar horario → confirma reserva
    when_i_send_keyboard_updates(token, 'Seleccione el horario', "hora:Futbol:1:#{first_day}:18:00")
    app.run_once

    expect(
      a_request(:post, "https://api.telegram.org/bot#{token}/sendMessage")
        .with(body: hash_including('text' => /Reserva realizada/i))
    ).to have_been_made.at_least_once
  end

  it 'bRDD1 - Cuando intento reservar una cancha ocupada estando registrado, no se muestra la hora ocupada en el listado' do
    token = 'fake_token'
    api_url = 'http://fake_url.com'
    ENV['API_URL'] = api_url

    stub_helper = StubRequestHelper.new(api_url, token)

    # Simular deportes y canchas
    stub_helper.stub_deportes_disponibles(api_url, %w[Futbol])
    stub_helper.stub_canchas_por_deporte('Futbol', [{ 'id' => 1, 'nombre' => 'Cancha 1' }])

    # Fecha y horarios: la hora ocupada (18:00) NO está presente en los horarios disponibles
    target_date = Date.new(2025, 11, 10)
    stub_helper.stub_horarios_disponibles_cancha('1', target_date, ['09:00', '10:00'])

    # Permitir llamadas genéricas a Telegram
    stub_request(:any, "https://api.telegram.org/bot#{token}/getUpdates")
      .to_return(status: 200, body: '{}', headers: {})
    stub_request(:post, "https://api.telegram.org/bot#{token}/sendMessage")
      .to_return(status: 200, body: '{}', headers: {})

    # Asegurar que el usuario esté registrado en el flujo
    dado_que_estoy_registrado(token)

    # 1. Mostrar menú
    cuando_envio_texto(token, 'Hola')
    app = BotClient.new(token)
    app.run_once

    # 2. Presiono 'Reservar' -> seleccionar deporte
    when_i_send_keyboard_updates(token, 'Menú', 'reservar')
    app.run_once

    # 3. Selecciono deporte -> seleccionar cancha
    when_i_send_keyboard_updates(token, 'Seleccione el deporte', 'deporte:Futbol')
    app.run_once

    # 4. Selecciono cancha -> seleccionar día
    when_i_send_keyboard_updates(token, 'Seleccione la cancha', 'cancha:Futbol:1')
    app.run_once

    # 5. Selecciono día concreto (10-11-2025) -> se muestran horarios (deben no incluir 18:00)
    first_day = target_date.strftime('%d-%m-%Y')
    when_i_send_keyboard_updates(token, 'Seleccione el día', "dia:Futbol:1:#{first_day}")
    app.run_once

    # Afirmar que NO se envió ningún mensaje que contenga la hora ocupada '18:00'
    expect(
      a_request(:post, "https://api.telegram.org/bot#{token}/sendMessage")
        .with(body: hash_including('text' => /18:00/))
    ).not_to have_been_made
  end

  describe 'Cancelar reserva unica' do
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
    it 'bCR1 - Canelar una reserva existente con mas de 24 horas de anticipación es exitoso' do
      reservas_lejanas = [
        { 'id' => 1,
          'username' => '141733544',
          'deporte' => 'Futbol',
          'cancha' => 'Cancha 1',
          'fecha' => (Date.today + 2).strftime('%d-%m-%Y'),
          'hora' => '18:00' }
      ]
      stub_helper.stub_request_get_reservas_cancelables_usuario_exito(user_id, reservas_lejanas)
      stub_helper.stub_request_patch_reserva_exito(api_url, '1')

      cuando_envio_texto(token, 'Hola')
      entonces_obtengo_menu_con_cancelar(token)
      app.run_once

      when_i_send_keyboard_updates(token, 'Menú', 'cancelar_reserva')
      app.run_once

      when_i_send_keyboard_updates(token, '¿Qué reserva deseas cancelar?', 'cancelar_reserva_unica')
      app.run_once

      when_i_send_keyboard_updates(token, 'Tus reservas:', 'cancelar_reserva:1')
      app.run_once

      expect(
        a_request(:post, "https://api.telegram.org/bot#{token}/sendMessage")
        .with(body: hash_including('text' => /Reserva cancelada con éxito/i))
      ).to have_been_made.at_least_once
    end

    it 'bCR2 - Querer cancelar reservas unicas con menos de 24 horas de anticipación lanza error' do
      # La API solo devuelve reservas cancelables, así que esta reserva cercana no debería aparecer
      reservas_cancelables = []
      stub_helper.stub_request_get_reservas_cancelables_usuario_exito(user_id, reservas_cancelables)
      stub_helper.stub_request_patch_cancelar_reserva_falla_con_body('2')

      cuando_envio_texto(token, 'Hola')
      entonces_obtengo_menu_con_cancelar(token)
      app.run_once

      when_i_send_keyboard_updates(token, 'Menú', 'cancelar_reserva')
      app.run_once

      when_i_send_keyboard_updates(token, '¿Qué reserva deseas cancelar?', 'cancelar_reserva_unica')
      app.run_once

      when_i_send_keyboard_updates(token, 'Tus reservas:', 'cancelar_reserva:2')
      app.run_once

      expect(
        a_request(:post, "https://api.telegram.org/bot#{token}/sendMessage")
        .with(body: hash_including('text' => /Esta reserva no puede ser cancelada. Por favor intente con otra/i))
      ).to have_been_made.at_least_once
    end

    it 'bCR3 - Al ver el menu "¿Qué reserva deseas cancelar?", solo veo las reservas cancelables' do
      # Solo la reserva de Fútbol es cancelable (más de 24 horas de anticipación)
      reservas_cancelables = [
        { 'id' => 1,
          'deporte' => 'Futbol',
          'cancha_id' => 'Cancha 1',
          'fecha_y_hora' => "#{(Date.today + 2).strftime('%d-%m-%Y')} 18:00" }
      ]
      stub_helper.stub_request_get_reservas_cancelables_usuario_exito(user_id, reservas_cancelables)

      cuando_envio_texto(token, 'Hola')
      entonces_obtengo_menu_con_cancelar(token)
      app.run_once

      when_i_send_keyboard_updates(token, 'Menú', 'cancelar_reserva')
      app.run_once

      when_i_send_keyboard_updates(token, '¿Qué reserva deseas cancelar?', 'cancelar_reserva_unica')
      app.run_once

      expect(
        a_request(:post, "https://api.telegram.org/bot#{token}/sendMessage")
        .with(body: hash_including('text' => /Tus reservas:/i))
      ).to have_been_made.at_least_once

      expect(
        a_request(:post, "https://api.telegram.org/bot#{token}/sendMessage")
        .with(body: /Futbol/)
      ).to have_been_made.at_least_once

      expect(
        a_request(:post, "https://api.telegram.org/bot#{token}/sendMessage")
        .with(body: hash_including('text' => /Basquet/))
      ).not_to have_been_made
    end
  end

  xit 'bCRU1 - Al apretar en menu "Ver Reputacion", me muestra mi reputacion con porcetaje con tick verde al no estar restringido' do
    stub_helper.stub_request_get_reservas_usuario_exito(api_url, user_id, reservas_cercanas)

    cuando_envio_texto(token, 'Hola')
    entonces_obtengo_menu_con_cancelar(token)
    app.run_once

    when_i_send_keyboard_updates(token, 'Menú', 'Ver Reputacion')
    app.run_once

    expect(
      a_request(:post, "https://api.telegram.org/bot#{token}/sendMessage")
      .with(body: hash_including('text' => /✅ Tu reputación es del 100%/i))
    ).to have_been_made.at_least_once
  end

  xit 'bCRU2 - Al apretar en menu "Ver Reputacion", me muestra mi reputacion con porcetaje con advertencia al estar restringido' do
    stub_helper.stub_request_get_reservas_usuario_exito(api_url, user_id, reservas_cercanas)

    cuando_envio_texto(token, 'Hola')
    entonces_obtengo_menu_con_cancelar(token)
    app.run_once

    when_i_send_keyboard_updates(token, 'Menú', 'Ver Reputacion')
    app.run_once

    expect(
      a_request(:post, "https://api.telegram.org/bot#{token}/sendMessage")
      .with(body: hash_including('text' => /❌ Tu reputación es del 0%/i))
    ).to have_been_made.at_least_once
  end

  # rubocop:enable RSpec/ExampleLength
end
