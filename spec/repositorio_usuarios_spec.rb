require 'spec_helper'
require_relative '../app/repositorios/repositorio_usuarios'
require_relative '../app/modelos/usuario'
require_relative '../lib/conector_api'
require 'webmock/rspec'

describe 'RepositorioUsuarios' do
  let(:api_url) { 'http://fake_url.com' }
  let(:conector_api) { ConectorApi.new(api_url) }
  let(:repositorio) { RepositorioUsuarios.new(conector_api) }

  describe '#registrar' do
    it 'registra el usuario y devuelve true' do
      stub_request(:post, "#{api_url}/usuarios")
        .with(
          body: { 'mail' => 'test@example.com', 'nombre' => 'Test User', 'username' => '123456' }.to_json,
          headers: { 'Content-Type' => 'application/json' }
        )
        .to_return(status: 201)

      usuario = Usuario.new(id: '123456', username: '123456', nombre: 'Test User', email: 'test@example.com')
      resultado = repositorio.registrar(usuario)

      expect(resultado).to be true
    end
  end
end
