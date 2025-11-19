require 'spec_helper'
require 'webmock/rspec'
require 'json'
require_relative '../../lib/conector_api/usuarios'

describe ConectorApiUsuarios do
  let(:api_url) { 'http://fake-api.com' }
  let(:mail) { 'juan@test.com' }
  let(:nombre) { 'Juan Perez' }
  let(:username) { '12345' }
  let(:headers) { { 'Content-Type' => 'application/json' } }

  describe 'Errores de registracion de usuarios' do
    it 'lanza EmailYaTomadoError cuando la API responde que el email ya existe' do
      stub_request(:post, "#{api_url}/usuarios")
        .to_return(status: 409, body: { mensaje: 'Email ya tomado' }.to_json, headers:)

      expect do
        described_class.new(api_url).registrar_usuario(mail, nombre, username)
      end.to raise_error(ErroresUsuarios::EmailYaTomadoError)
    end

    it 'lanza UsernameYaTomadoError cuando la API responde que el username ya existe' do
      stub_request(:post, "#{api_url}/usuarios")
        .to_return(status: 409, body: { mensaje: 'Username ya tomado' }.to_json, headers:)
      expect do
        described_class.new(api_url).registrar_usuario(mail, nombre, username)
      end.to raise_error(ErroresUsuarios::UsernameYaTomadoError)
    end
  end
end
