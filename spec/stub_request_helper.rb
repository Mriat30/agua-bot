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
        # Agrega esta línea para que también espere un body que sea un JSON
        body: hash_including(mail: String, nombre: String, username: String)
      )
      .to_return(
        status: 201,
        body: { id: 1, mail: 'usuario_nuevo@gmail.com', nombre: 'Usuario Nuevo' }.to_json,
        headers: { 'Content-Type' => 'application/json' }
      )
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
end
