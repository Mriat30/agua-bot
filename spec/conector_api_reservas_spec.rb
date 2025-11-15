require 'spec_helper'
require_relative '../lib/conector_api/reservas'
require_relative 'stub_request_helper'

describe ConectorApiReservas do
  let(:api_url) { 'http://fake_url.com' }
  let(:stub_request_helper) { StubRequestHelper.new(api_url) }

  it 'cancelar reserva llama a la api y devuelve true si la cancelacion es exitosa' do
    id_reserva = 42
    username = '1234567890'
    estado = 'cancelada'
    reserva = instance_double('Reserva', id: id_reserva, username:, estado:)
    allow(reserva).to receive(:id).and_return(id_reserva)
    allow(reserva).to receive(:username).and_return(username)
    allow(reserva).to receive(:estado).and_return(estado)
    stub_request_helper.stub_request_patch_cancelar_reserva_con_exito(reserva)

    resultado = described_class.new(api_url).actualizar_estado_reserva(reserva)
    expect(resultado).to be true
  end
end
