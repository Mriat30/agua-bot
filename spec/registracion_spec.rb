require 'spec_helper'
require 'webmock/rspec'
require_relative 'bot_client_spec'

describe 'US 1.1.1: Errores en Registración' do # rubocop:disable RSpec/MultipleMemoizedHelpers
  let(:user_id) { '141733544' }
  let(:token) { 'fake_token' }
  let(:api_url) { ENV['API_URL'] || 'http://fake_url.com' }
  let(:stub_helper) { StubRequestHelper.new(api_url) }
  let(:app) { BotClient.new(token) }
  let(:email_valido) { 'juan@test.com' }
  let(:email_invalido) { 'juan_at_test.com' }
  let(:nombre_valido) { 'Juan Perez' }
  let(:nombre_invalido) { 'Juan123' }

  before(:each) do
    ControladorRegistracion.clear_pending(user_id)

    stub_helper.stub_usuario_no_registrado(user_id)

    stub_request(:post, "https://api.telegram.org/bot#{token}/sendMessage").to_return(status: 200, body: {}.to_json)
  end

  def iniciar_flujo_registro
    cuando_envio_texto(token, 'Hola')
    app.run_once

    when_i_send_keyboard_updates(token, '¿Querés registrarte?', 'register')
    app.run_once
  end

  def ingresar_email(email)
    cuando_envio_texto(token, email)
    app.run_once
  end

  def ingresar_nombre(nombre)
    cuando_envio_texto(token, nombre)
    app.run_once
  end

  def verificar_mensaje_bot(texto_esperado)
    matcher = texto_esperado.is_a?(Regexp) ? texto_esperado : include(texto_esperado)

    expectation = expect(
      a_request(:post, "https://api.telegram.org/bot#{token}/sendMessage")
        .with(body: hash_including('text' => matcher))
    )

    expectation.to have_been_made.at_least_once
  end

  it 'REG01 - El email ya está tomado: muestra error y vuelve a pedir email' do
    stub_helper.stub_registro_usuario_falla_email_tomado(email_valido, nombre_valido, user_id.to_s)

    iniciar_flujo_registro
    verificar_mensaje_bot('Decime tu email:')

    ingresar_email(email_valido)
    verificar_mensaje_bot('Decime tu nombre:')

    ingresar_nombre(nombre_valido)

    verificar_mensaje_bot('❌ El email ya está registrado. Por favor, usá otro email.')
    verificar_mensaje_bot('Decime tu email:')
  end

  it 'REG02 - El username ya está tomado: muestra error específico' do
    stub_helper.stub_registro_usuario_falla_username_tomado(email_valido, nombre_valido, user_id.to_s)

    iniciar_flujo_registro
    verificar_mensaje_bot('Decime tu email:')

    ingresar_email(email_valido)
    verificar_mensaje_bot('Decime tu nombre:')

    ingresar_nombre(nombre_valido)
    verificar_mensaje_bot('❌ Este usuario de Telegram ya está registrado.')
  end

  it 'REG03 - El formato del email es inválido: muestra error y vuelve a pedir email' do
    stub_helper.stub_registro_usuario_falla_formato_email(email_invalido, nombre_valido, user_id.to_s)

    iniciar_flujo_registro
    ingresar_email(email_invalido)
    ingresar_nombre(nombre_valido)

    verificar_mensaje_bot('❌ El formato del email es inválido. Por favor, ingresá un email válido.')
    verificar_mensaje_bot('Decime tu email:')
  end

  it 'REG04 - El nombre tiene caracteres inválidos: muestra error y vuelve a pedir nombre' do
    stub_helper.stub_registro_usuario_falla_nombre_invalido(email_valido, nombre_invalido, user_id.to_s)

    iniciar_flujo_registro
    ingresar_email(email_valido)
    ingresar_nombre(nombre_invalido)

    verificar_mensaje_bot('❌ El nombre solo puede contener letras y espacios.')
    verificar_mensaje_bot('Decime tu nombre:')
  end

  it 'REG05 - Error del servidor (500): Muestra mensaje de error genérico' do
    stub_helper.stub_registro_usuario_error_servidor

    iniciar_flujo_registro
    ingresar_email(email_valido)
    ingresar_nombre(nombre_valido)

    verificar_mensaje_bot(/Internal Server Error/i)
  end

  it 'REG06 - Falta un campo requerido: muestra error y reinicia el registro' do
    stub_request(:post, "#{api_url}/usuarios")
      .to_return(status: 400, body: { mensaje: 'Email requerido' }.to_json, headers: { 'Content-Type' => 'application/json' })

    iniciar_flujo_registro
    ingresar_email(email_valido)
    ingresar_nombre(nombre_valido)

    verificar_mensaje_bot('❌ Todos los campos son requeridos. Intentemos de nuevo.')
    verificar_mensaje_bot('Decime tu email:')
  end
end
