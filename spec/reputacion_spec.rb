require 'spec_helper'
require 'web_mock'
require_relative 'stub_request_helper'

describe 'BotClient - Reputación' do
  let(:token) { 'fake_token' }
  let(:api_url) { 'http://fake_url.com' }
  let(:stub_helper) { StubRequestHelper.new(api_url, token) }
  let(:app) { BotClient.new(token) }
  let(:reservas_cercanas) { [] }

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

  before(:each) do
    ENV['API_URL'] = api_url
    stub_request(:any, "https://api.telegram.org/bot#{token}/getUpdates")
      .to_return(status: 200, body: '{}', headers: {})
    stub_request(:post, "https://api.telegram.org/bot#{token}/sendMessage")
      .to_return(status: 200, body: '{}', headers: {})
  end

  describe 'Ver Reputación' do
    before(:each) do
      stub_helper.stub_request_get_usuario_registrado_exito('141733544')
      dado_que_estoy_registrado(token)
    end

    xit 'bCRU1 - Al apretar en menu "Ver Reputacion", me muestra mi reputacion con porcentaje con tick verde al no estar restringido' do
      stub_helper.stub_request_get_reservas_usuario_exito(api_url, '141733544', reservas_cercanas)

      cuando_envio_texto(token, 'Hola')
      entonces_obtengo_menu_con_cancelar(token)
      app.run_once

      when_i_send_keyboard_updates(token, 'Menú', 'ver_reputacion')
      app.run_once

      expect(
        a_request(:post, "https://api.telegram.org/bot#{token}/sendMessage")
          .with(body: hash_including('text' => /Usuario no está registrado/i))
      ).to have_been_made.at_least_once
    end

    xit 'bCRU2 - Muestra mensaje de usuario no registrado al fallar la reputación' do
      stub_request(:get, "#{api_url}/usuarios/141733544/reputacion")
        .to_raise(StandardError.new('error'))

      cuando_envio_texto(token, 'Hola')
      app.run_once

      when_i_send_keyboard_updates(token, 'Menú', 'ver_reputacion')
      app.run_once

      expect(
        a_request(:post, "https://api.telegram.org/bot#{token}/sendMessage")
          .with(body: hash_including('text' => /Usuario no está registrado/i))
      ).to have_been_made.at_least_once
    end
  end
end
