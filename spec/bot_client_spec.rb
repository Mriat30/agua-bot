require 'spec_helper'
require 'web_mock'
# Uncomment to use VCR
# require 'vcr_helper'

require "#{File.dirname(__FILE__)}/../app/bot_client"

def when_i_send_text(token, message_text)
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

def then_i_get_keyboard_message(token, message_text)
  body = { "ok": true,
           "result": { "message_id": 12,
                       "from": { "id": 715_612_264, "is_bot": true, "first_name": 'fiuba-memo2-prueba', "username": 'fiuba_memo2_bot' },
                       "chat": { "id": 141_733_544, "first_name": 'Emilio', "last_name": 'Gutter', "username": 'egutter', "type": 'private' },
                       "date": 1_557_782_999, "text": message_text } }

  stub_request(:post, "https://api.telegram.org/bot#{token}/sendMessage")
    .with(
      body: { 'chat_id' => '141733544',
              'reply_markup' => '{"inline_keyboard":[[{"text":"Jon Snow","callback_data":"1"},{"text":"Daenerys Targaryen","callback_data":"2"},{"text":"Ned Stark","callback_data":"3"}]]}',
              'text' => 'Quien se queda con el trono?' }
    )
    .to_return(status: 200, body: body.to_json, headers: {})
end

describe 'BotClient' do
  it 'should get a /version message and respond with current version' do
    token = 'fake_token'

    when_i_send_text(token, '/version')
    entonces_obtengo_texto(token, Version.current)

    app = BotClient.new(token)

    app.run_once
  end

  it 'should get a /say_hi message and respond with Hola Emilio' do
    token = 'fake_token'

    when_i_send_text(token, '/say_hi Emilio')
    entonces_obtengo_texto(token, 'Hola, Emilio')

    app = BotClient.new(token)

    app.run_once
  end

  it 'should get a /start message and respond with Hola' do
    token = 'fake_token'

    when_i_send_text(token, '/start')
    entonces_obtengo_texto(token, 'Hola, Emilio')

    app = BotClient.new(token)

    app.run_once
  end

  it 'should get a /stop message and respond with Chau' do
    token = 'fake_token'

    when_i_send_text(token, '/stop')
    entonces_obtengo_texto(token, 'Chau, egutter')

    app = BotClient.new(token)

    app.run_once
  end

  it 'should get a /tv message and respond with an inline keyboard' do
    token = 'fake_token'

    when_i_send_text(token, '/tv')
    then_i_get_keyboard_message(token, 'Quien se queda con el trono?')

    app = BotClient.new(token)

    app.run_once
  end

  it 'should get a "Quien se queda con el trono?" message and respond with' do
    token = 'fake_token'

    when_i_send_keyboard_updates(token, 'Quien se queda con el trono?', '2')
    entonces_obtengo_texto(token, 'A mi también me encantan los dragones!')

    app = BotClient.new(token)

    app.run_once
  end

  # xit 'bRU1 - Cuando intento registrarme con mail no tomado, es exitoso' do
  #   token = 'fake_token'
  #   when_i_send_text(token, 'aleatoreo')
  #   then_i_get_register_keyboard(token)
  #   app = BotClient.new(token)
  #   app.run_once
  #   when_i_press_register_button(token)
  #   entonces_obtengo_texto(token, 'Decime tu email:')
  #   app.run_once
  #   when_i_send_text(token, 'user@gmail.com')
  #   entonces_obtengo_texto(token, 'Decime tu nombre:')
  #   app.run_once
  #   when_i_send_text(token, 'user')
  #   entonces_obtengo_texto(token, 'Registro exitoso!')
  #   app.run_once
  # end

  # xit 'bRC1 - Cuando intento reservar una cancha estando registrado y hay disponibilidad, es exitoso' do
  #   token = 'fake_token'
  #   dado_que_estoy_registrado(token)
  #   dado_que_hay_cancha_disponible(token, "Fútbol")
  #   app = BotClient.new(token)
  #   app.run_once
  #   cuando_aprieto_reservar_cancha_boton(token)
  #   entonces_obtengo_texto(token, 'Seleccione el deporte')
  #   cuando_aprieto_seleccionar_deporte_boton(token, "Fútbol")
  #   entonces_obtengo_texto(token, 'Seleccione la cancha')
  #   cuando_aprieto_seleccionar_cancha_boton(token)
  #   entonces_obtengo_texto(token, 'Seleccione el día')
  #   cuando_aprieto_seleccionar_dia_boton(token, "10-11-2025")
  #   entonces_obtengo_texto(token, 'Seleccione el horario')
  #   cuando_aprieto_seleccionar_horario_boton(token, "18:00")
  #   entonces_obtengo_texto(token, 'Confirma la reserva para el día 10-11-2025 en el horario 18:00 en la cancha x para jugar Fútbol')
  #   cuando_aprieto_confirmar_reserva_boton(token)
  #   entonces_obtengo_texto(token, 'Reserva exitosa!')
  # end

  # xit 'bRC2 - Cuando intento reservar una cancha ocupada estando registrado, no se muestra la cancha en el listado' do
  #   token = 'fake_token'
  #   dado_que_estoy_registrado(token)
  #   dado_que_hay_cancha_ocupada(token, "Fútbol", "10-11-2025", "18:00")
  #   app = BotClient.new(token)
  #   app.run_once
  #   cuando_aprieto_reservar_cancha_boton(token)
  #   entonces_obtengo_texto(token, 'Seleccione el deporte')
  #   cuando_aprieto_seleccionar_deporte_boton(token, "Fútbol")
  #   entonces_obtengo_texto(token, 'Seleccione la cancha')
  #   cuando_aprieto_seleccionar_cancha_boton(token)
  #   entonces_obtengo_texto(token, 'Seleccione el día')
  #   cuando_aprieto_seleccionar_dia_boton(token, "10-11-2025")
  #   entonces_obtengo_texto(token, 'Seleccione el horario')
  #   no_se_muestra_horario_ocupado(token, "18:00")
  # end

  # xit 'bRC3 - Cuando intento reservar una cancha no estando registrado, obtengo texto de que debo estarlo' do
  #   token = 'fake_token'
  #   dado_que_hay_cancha_disponible(token, "Fútbol")
  #   app = BotClient.new(token)
  #   app.run_once
  #   cuando_aprieto_reservar_cancha_boton(token)
  #   entonces_obtengo_texto(token, 'Debe registrarse para reservar una cancha.')
  # end

  it 'responde con botón de registración cuando envío un texto' do
    token = 'prueba'
    when_i_send_text(token, 'Hola')
    then_i_get_register_keyboard(token)

    app = BotClient.new(token)
    app.run_once
  end
end
