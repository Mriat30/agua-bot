require 'spec_helper'
require_relative '../lib/conector_api'

describe 'ConectorApi' do
  it 'registrar que llama a la api' do
    api_url = 'http://fake_url.com'

    conector_api = ConectorApi.new(api_url)
    conector_api.registrar_cliente('usuario_nuevo@gmail.com', 'Usuario Nuevo')
  end
end
