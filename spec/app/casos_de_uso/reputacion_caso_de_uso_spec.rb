require 'spec_helper'
require_relative '../../../app/casos_de_uso/reputacion_caso_de_uso'

describe ReputacionCasoDeUso do
  let(:conector_api) { instance_double(ConectorApiReputacion) }
  let(:caso_de_uso) { described_class.new(conector_api) }
  let(:username) { 'usuario_test' }

  describe 'obtener_reputacion_usuario' do
    it 'devuelve los datos de reputación si la llamada es exitosa' do
      reputacion_data = { 'reputacion' => 4.8, 'restringido' => false }
      allow(conector_api).to receive(:obtener_reputacion).with(username).and_return(reputacion_data)

      resultado = caso_de_uso.obtener_reputacion_usuario(username)

      expect(resultado).to eq(reputacion_data)
    end
  end

  describe 'usuario_restringido?' do
    it 'devuelve true si el usuario está restringido' do
      allow(conector_api).to receive(:usuario_restringido?).with(username).and_return(true)

      resultado = caso_de_uso.usuario_restringido?(username)

      expect(resultado).to be true
    end
  end
end
