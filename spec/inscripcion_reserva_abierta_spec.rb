require 'spec_helper'
require_relative 'stub_request_helper'
require_relative 'bot_client_spec'

describe 'Inscripción en reserva abierta' do # rubocop:disable RSpec/MultipleMemoizedHelpers
  let(:api_url) { 'http://fake_url.com' }
  let(:stub_helper) { StubRequestHelper.new(api_url) }
  let(:user_id) { '141733544' }
  let(:user_id_2) { '987654321' } # rubocop:disable Naming/VariableNumber
  let(:token) { 'fake_token' }
  let(:app) { BotClient.new(token) }

  before(:each) do
    stub_helper.stub_deportes_disponibles(api_url, %w[Futbol Basquet Tennis])
    stub_helper.stub_request_get_usuario_registrado_exito(user_id)
    stub_helper.stub_request_get_usuario_registrado_exito(user_id_2)
    stub_helper.stub_request_get_usuario_registrado_exito_por_username(user_id)
    stub_request(:get, %r{#{api_url}/usuarios/\d+})
      .to_return(status: 200, body: { id: 1, username: '123', mail: 'test@test.com', nombre: 'Test' }.to_json)
    stub_helper.stub_request_telegram_llamadas_genericas
    stub_helper.stub_canchas_por_deporte('Futbol', [{ 'id' => 1, 'nombre' => 'Cancha 1' }])
    stub_helper.stub_horarios_disponibles_cancha('1', Date.today, ['09:00', '10:00', '18:00'])
    dado_que_estoy_registrado(token)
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

  def navegar_hasta_inscripcion_reserva_abierta(token)
    cuando_envio_texto(token, 'Hola')
    app.run_once

    when_i_send_keyboard_updates(token, 'Menú', 'inscribirse_reserva_abierta')
    app.run_once
  end

  def inscribirse_en_reserva(token, reserva_id)
    when_i_send_keyboard_updates(token, 'Reservas abiertas disponibles:', "inscribirse:#{reserva_id}")
    app.run_once
  end

  xit 'bIRA1 - Cuando se completa una reserva abierta, notifica a todos los usuarios inscriptos' do # rubocop:disable RSpec/ExampleLength
    fecha_reserva = (Date.today + 2).strftime('%d-%m-%Y')
    stub_helper.stub_reserva_abierta_disponible(1, '1', fecha_reserva, '18:00')
    stub_helper.stub_inscripcion_reserva_abierta_exitosa(user_id, 1, "#{fecha_reserva} 18:00", [user_id, user_id_2],
                                                         completa: true)
    stub_helper.stub_notificacion_telegram([user_id, user_id_2])

    navegar_hasta_inscripcion_reserva_abierta(token)
    when_i_send_keyboard_updates(token, 'Seleccione el deporte para inscribirse', 'inscripcion_deporte:Futbol')
    app.run_once

    when_i_send_keyboard_updates(token, 'Seleccione la cancha para inscribirse', 'inscripcion_cancha:Futbol:1')
    app.run_once

    when_i_send_keyboard_updates(token, 'Seleccione el día para inscribirse', "inscripcion_dia:Futbol:1:#{(Date.today + 2).strftime('%d-%m-%Y')}")
    app.run_once

    when_i_send_keyboard_updates(token, 'Seleccione la reserva abierta', 'inscribir_reserva:1:1:28-11-2025:18:00')
    app.run_once

    verificar_mensaje_telegram(token, /La reserva abierta está completa/i)
    verificar_mensaje_telegram(token, /Futbol/i)
  end
end
