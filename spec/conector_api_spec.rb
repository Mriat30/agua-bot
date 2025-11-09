require 'spec_helper'
require_relative '../lib/conector_api'
require_relative 'stub_request_helper'

describe 'ConectorApi' do
  it 'registrar que llama a la api' do
    api_url = 'http://fake_url.com'
    StubRequestHelper.new(api_url).stub_request_post_usuarios_exito

    conector_api = ConectorApi.new(api_url)
    conector_api.registrar_cliente('usuario_nuevo@gmail.com', 'Usuario Nuevo', '0000000000')
  end

  it 'registrar llama a la api y lanza error cuando falla el llamado' do
    api_url = 'http://invalid_url.com'
    StubRequestHelper.new(api_url).stub_request_post_usuarios_falla

    conector_api = ConectorApi.new(api_url)
    expect do
      conector_api.registrar_cliente('usuario_nuevo@gmail.com', 'Usuario Nuevo', '0000000000')
    end.to raise_error(StandardError)
  end
end
