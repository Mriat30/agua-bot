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

  xit 'bIRA1 - Cuando se completa una reserva abierta, notifica a todos los usuarios inscritos' do # rubocop:disable RSpec/ExampleLength
    # Stub para inscripción que completa la reserva
    stub_request(:post, "#{api_url}/reservas/abiertas/1/inscribirse")
      .with(body: { username: user_id }.to_json)
      .to_return(
        status: 200,
        body: {
          mensaje: 'Inscripción en reserva abierta exitosa',
          reserva_id: 1,
          cancha_id: 1,
          fecha: (Date.today + 2).strftime('%d-%m-%Y'),
          hora: '18:00',
          completa: true,
          usuarios_inscriptos: [user_id, user_id_2]
        }.to_json,
        headers: { 'Content-Type' => 'application/json' }
      )

    # TODO: Implementar flujo de inscripción
    # inscribirse_en_reserva_abierta(token, 1)

    # Verificar que se envió notificación de reserva completa
    verificar_mensaje_telegram(token, /La reserva abierta está completa/i)
    verificar_mensaje_telegram(token, /Futbol/i)
    verificar_mensaje_telegram(token, /18:00/i)
  end

  xit 'bIRA2 - Cuando me inscribo pero NO se completa la reserva, NO notifica' do # rubocop:disable RSpec/ExampleLength
    # Stub para inscripción que NO completa la reserva
    stub_request(:post, "#{api_url}/reservas/abiertas/1/inscribirse")
      .with(body: { username: user_id }.to_json)
      .to_return(
        status: 200,
        body: {
          mensaje: 'Inscripción en reserva abierta exitosa',
          reserva_id: 1,
          cancha_id: 1,
          fecha: (Date.today + 2).strftime('%d-%m-%Y'),
          hora: '18:00',
          completa: false,
          usuarios_inscriptos: [user_id]
        }.to_json,
        headers: { 'Content-Type' => 'application/json' }
      )

    # TODO: Implementar flujo de inscripción
    # inscribirse_en_reserva_abierta(token, 1)

    # Verificar que NO se envió notificación de reserva completa
    verificar_mensaje_telegram(token, /La reserva abierta está completa/i, debe_existir: false)
  end
end
