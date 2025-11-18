require_relative '../../lib/conector_api/reservas'
require_relative '../../app/modelos/reserva'
require_relative '../stub_request_helper'

describe ConectorApiReservas do
  let(:api_url) { 'http://fake_url.com' }
  let(:stub_request_helper) { StubRequestHelper.new(api_url) }

  let(:username) { '0000000000' }

  it 'llama a la api de reservas y devuelve los datos esperados de la reserva' do
    api_url = 'http://fake_url.com'
    stub_request(:get, "#{api_url}/usuarios/0000000000/reservas")
      .to_return(status: 200, body: [{ 'id' => 1, 'fecha_hora' => '10-11-2025 18:00', 'deporte' => 'Futbol' }].to_json)

    conector_api = described_class.new(api_url, nil)
    reservas = conector_api.reservas_usuario('0000000000')
    expect(reservas.size).to eq(1)
    expect(reservas.first['deporte']).to eq('Futbol')
  end

  it 'cancelar reserva devuelve true cuando la API responde 200' do
    id_reserva = 42

    stub_request(:patch, "#{api_url}/reservas/#{id_reserva}")
      .with(body: { username:, estado: 'cancelada' }.to_json)
      .to_return(status: 200, body: { estado: 'cancelada' }.to_json)

    resultado = described_class.new(api_url, nil).cancelar_reserva(id_reserva, username)

    expect(resultado).to be true
    expect(a_request(:patch, "#{api_url}/reservas/#{id_reserva}")).to have_been_made.once
  end

  it 'querer cancelar una reserva lanza ReservaNoCancelableError cuando la API responde 409' do
    id_reserva = 42
    stub_request_helper.stub_request_patch_cancelar_reserva_falla(id_reserva, username)

    expect { described_class.new(api_url, nil).cancelar_reserva(id_reserva, username) }.to raise_error(Reserva::ReservaNoCancelableError)
  end

  describe 'reservas_cancelables_por_usuario' do
    before(:each) do
      reservas_response = [
        { 'id' => 1, 'fecha_hora' => (DateTime.now + 2).strftime('%d-%m-%Y %H:%M'), 'deporte' => 'Futbol', 'usuario' => username, 'cancha_id' => '1' },
        { 'id' => 2, 'fecha_hora' => (DateTime.now + 0.5).strftime('%d-%m-%Y %H:%M'), 'deporte' => 'Tennis', 'usuario' => username, 'cancha_id' => '2' },
        { 'id' => 3, 'fecha_hora' => (DateTime.now + 3).strftime('%d-%m-%Y %H:%M'), 'deporte' => 'Basquet', 'usuario' => username, 'cancha_id' => '3' }
      ].to_json
      stub_request_helper.stub_request_get_reservas_cancelables_usuario_exito(username, JSON.parse(reservas_response))
    end

    it 'reservas_cancelables_por_usuario llama a la api y devuelve las reservas cancelables' do
      resultado = described_class.new(api_url, nil)
      reservas = resultado.reservas_cancelables_por_usuario(username)

      primera_reserva = reservas.find { |r| r.id == 1 }
      expect(primera_reserva.deporte).to eq('Futbol')
      expect(primera_reserva.cancha_id).to eq('1')
      expect(primera_reserva.fecha_y_hora).to be_a(Time)
    end
  end

  it 'cancelar_reserva_recurrente llama a la api y devuelve true cuando la cancelacion es exitosa' do
    id_reserva = 42
    stub_request_helper.stub_request_patch_cancelar_reserva_recurrente_exito(api_url, id_reserva, username)

    resultado = described_class.new(api_url, nil).cancelar_reserva_recurrente(id_reserva, username)

    expect(resultado).to be true

    expect(
      a_request(:patch, "#{api_url}/reservas/#{id_reserva}")
      .with(query: { 'recurrente' => 'true' })
    ).to have_been_made.once
  end
end
