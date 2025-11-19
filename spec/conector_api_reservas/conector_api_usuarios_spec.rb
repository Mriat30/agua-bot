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

    it 'lanza EmailFormatoInvalidoError cuando el email tiene formato incorrecto' do
      stub_request(:post, "#{api_url}/usuarios")
        .to_return(
          status: 400,
          body: { mensaje: 'El email tiene un formato incorrecto' }.to_json,
          headers:
        )

      expect do
        described_class.new(api_url).registrar_usuario('mail_malo', nombre, username)
      end.to raise_error(ErroresUsuarios::EmailFormatoInvalidoError)
    end

    it 'lanza NombreSoloLetrasYEspaciosError cuando el nombre tiene caracteres inválidos' do
      stub_request(:post, "#{api_url}/usuarios")
        .to_return(
          status: 400,
          body: { mensaje: 'El nombre solo permite letras y espacios' }.to_json,
          headers:
        )

      expect do
        described_class.new(api_url).registrar_usuario(mail, 'Juan123', username)
      end.to raise_error(ErroresUsuarios::NombreSoloLetrasYEspaciosError)
    end

    it 'lanza ErrorRegistroGenerico ante un error 500 del servidor' do
      stub_request(:post, "#{api_url}/usuarios")
        .to_return(status: 500, body: { error: 'Internal Server Error' }.to_json, headers:)

      expect do
        described_class.new(api_url).registrar_usuario(mail, nombre, username)
      end.to raise_error(ErroresUsuarios::ErrorRegistroGenerico)
    end

    it 'lanza EmailRequeridoError cuando la API indica que falta el email' do
      stub_request(:post, "#{api_url}/usuarios")
        .to_return(
          status: 400,
          body: { mensaje: 'Email requerido' }.to_json,
          headers:
        )

      expect do
        # Simulamos enviar nil o vacío
        described_class.new(api_url).registrar_usuario(nil, nombre, username)
      end.to raise_error(ErroresUsuarios::EmailRequeridoError)
    end
  end
end
