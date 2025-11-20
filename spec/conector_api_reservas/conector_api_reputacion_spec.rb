require 'spec_helper'
require 'webmock/rspec'
require 'json'
require_relative '../../lib/conector_api/reputacion'

describe ConectorApiReputacion do
  let(:api_url) { 'http://fake-api.com' }
  let(:logger) { instance_double('Logger', debug: nil, info: nil, error: nil) }
  let(:username) { 'test_user' }
  let(:headers) { { 'Content-Type' => 'application/json' } }

  describe '#obtener_reputacion' do
    it 'devuelve reputación y restricción cuando la API responde 200' do
      stub_request(:get, "#{api_url}/usuarios/#{username}")
        .to_return(
          status: 200,
          body: { reputacion: 4.5, restringido: false }.to_json,
          headers:
        )

      conector = described_class.new(api_url, logger)
      respuesta = conector.obtener_reputacion(username)

      expect(respuesta['reputacion']).to eq(4.5)
      expect(respuesta['restringido']).to eq(false)
    end

    it 'lanza StandardError cuando la API devuelve un status 500 ' do
      stub_request(:get, "#{api_url}/usuarios/#{username}")
        .to_return(status: 500, body: {}.to_json, headers:)

      conector = described_class.new(api_url, logger)

      expect { conector.obtener_reputacion(username) }
        .to raise_error(StandardError, 'Error inesperado en el servidor')

      expect(logger).to have_received(:error).with(/Error inesperado al obtener reputación: 500/)
    end
  end

  describe 'usuario_restringido?' do
    it 'devuelve true cuando la API indica que el usuario está restringido' do
      stub_request(:get, "#{api_url}/usuarios/#{username}")
        .to_return(
          status: 200,
          body: { reputacion: 2.0, restringido: true }.to_json,
          headers:
        )

      conector = described_class.new(api_url, logger)
      expect(conector.usuario_restringido?(username)).to eq(true)
    end
  end
end
