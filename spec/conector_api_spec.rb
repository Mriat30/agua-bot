require 'spec_helper'
require_relative '../lib/conector_api'
require 'webmock/rspec'

describe 'ConectorApi' do
  def stub_request_post_usuarios_exito
    stub_request(:post, 'http://fake_url.com/usuarios')
      .with(
        body: { '{"mail":"usuario_nuevo@gmail.com","nombre":"Usuario Nuevo"}' => nil },
        headers: {
          'Accept' => '*/*',
          'Accept-Encoding' => 'gzip;q=1.0,deflate;q=0.6,identity;q=0.3',
          'Content-Type' => 'application/x-www-form-urlencoded',
          'User-Agent' => 'Faraday v2.7.4'
        }
      )
      .to_return(status: 201, body: '', headers: {})
  end

  def stub_request_post_usuarios_falla
    stub_request(:post, 'http://invalid_url/usuarios')
      .with(
        body: { '{"mail":"usuario_nuevo@gmail.com","nombre":"Usuario Nuevo"}' => nil },
        headers: {
          'Accept' => '*/*',
          'Accept-Encoding' => 'gzip;q=1.0,deflate;q=0.6,identity;q=0.3',
          'Content-Type' => 'application/x-www-form-urlencoded',
          'User-Agent' => 'Faraday v2.7.4'
        }
      )
      .to_return(status: 500, body: '', headers: {})
  end

  it 'registrar que llama a la api' do
    stub_request_post_usuarios_exito
    api_url = 'http://fake_url.com'

    conector_api = ConectorApi.new(api_url)
    conector_api.registrar_cliente('usuario_nuevo@gmail.com', 'Usuario Nuevo')
  end

  it 'registrar llama a la api y lanza error cuando falla el llamado' do
    stub_request_post_usuarios_falla
    api_url = 'http://invalid_url'

    conector_api = ConectorApi.new(api_url)
    expect do
      conector_api.registrar_cliente('usuario_nuevo@gmail.com', 'Usuario Nuevo')
    end.to raise_error(StandardError)
  end
end
