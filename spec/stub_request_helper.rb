require 'spec_helper'
require 'webmock/rspec'

class StubRequestHelper
  include WebMock::API
  def initialize(api_url = 'http://fake_url.com')
    @api_url = api_url
  end

  def stub_request_post_usuarios_exito
    stub_request(:post, "#{@api_url}/usuarios")
      .with(
        headers: { 'Content-Type' => 'application/json' },
        body: hash_including(mail: String, nombre: String, username: String)
      )
      .to_return(
        status: 201,
        body: { id: 1, mail: 'usuario_nuevo@gmail.com', nombre: 'Usuario Nuevo' }.to_json,
        headers: { 'Content-Type' => 'application/json' }
      )
  end

  def stub_deportes_disponibles(api_url, deportes = %w[Fútbol Tenis Básquet])
    body = { deportes: }.to_json
    stub_request(:get, "#{api_url}/deportes")
      .to_return(status: 200, body:, headers: { 'Content-Type' => 'application/json' })
  end

  def stub_request_post_usuarios_falla
    stub_request(:post, "#{@api_url}/usuarios")
      .with(headers: { 'Content-Type' => 'application/json' })
      .to_return(
        status: 500,
        body: { error: 'internal' }.to_json,
        headers: { 'Content-Type' => 'application/json' }
      )
  end

  def stub_request_get_usuario_registrado_exito
    stub_request(:get, "#{@api_url}/usuarios")
      .with(
        headers: { 'Content-Type' => 'application/json' },
        body: hash_including(username: String)
      )
      .to_return(
        status: 200,
        body: { mail: 'usuario_registrado@gmail.com', nombre: 'Usuario Registrado' }.to_json,
        headers: { 'Content-Type' => 'application/json' }
      )
  end

  def stub_request_get_usuario_registrado_falla
    stub_request(:get, "#{@api_url}/usuarios")
      .with(
        headers: { 'Content-Type' => 'application/json' },
        body: hash_including(username: String)
      )
      .to_return(
        status: 404,
        body: { error: 'not_found' }.to_json,
        headers: { 'Content-Type' => 'application/json' }
      )
  end

  def stub_request_get_deportes_exito
    stub_request(:get, "#{@api_url}/deportes")
      .with(
        headers: { 'Content-Type' => 'application/json' }
      )
      .to_return(
        status: 200,
        body: { deportes: %w[Futbol Basquet Tennis] }.to_json,
        headers: { 'Content-Type' => 'application/json' }
      )
  end

  def stub_request_post_reserva_exito
    stub_request(:post, "#{@api_url}/reservas")
      .with(
        headers: { 'Content-Type' => 'application/json' },
        body: hash_including(username: String, deporte: String, fecha: String, fecha_hora: String)
      )
      .to_return(
        status: 201,
        body: {
          id: 123,
          cancha: 5,
          usuario: '0000000000',
          deporte: 'Futbol',
          fecha_y_hora: '2023-09-01T10:00:00Z',
          mensaje: 'Reserva registrada con éxito'
        }.to_json,
        headers: { 'Content-Type' => 'application/json' }
      )
  end
end
