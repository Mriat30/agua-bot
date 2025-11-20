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
  end
end
