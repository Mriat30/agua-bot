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

  it 'reservar envia username, deporte, fecha y horario a la api y devuelve la reserva' do
    conector = instance_double(described_class)
    reserva = instance_double('Reserva', mensaje: 'Reserva registrada con Ã©xito', id: 42, cancha_id: 2,
                                         username: 'usuario1', deporte: 'Futbol', fecha_y_hora: DateTime.new(2024, 7, 1, 9, 0))

    allow(conector).to receive(:registrar_reserva)
      .with('usuario1', 'Futbol', '2024-07-01', '09:00', '1')
      .and_return(reserva)

    reservas_caso_de_uso = ReservasCasoDeUso.new(conector)
    resultado = reservas_caso_de_uso.registrar_reserva('usuario1', 'Futbol', '2024-07-01', '09:00', '1')

    expect(resultado.id).to eq 42
    expect(resultado.cancha_id).to eq 2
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
      a_request(:patch, "#{api_url}/reservas/recurrentes/#{id_reserva}")
        .with(body: { username: }.to_json)
    ).to have_been_made.once
  end

  it 'obtener reservas_recurrentes_cancelables_por_usuario llama a la api y devuelve las reservas recurrentes cancelables' do
    stub_request_helper.stub_request_get_reservas_recurrentes_cancelables_exito(api_url, username)
    resultado = described_class.new(api_url, nil)
    reservas = resultado.reservas_recurrentes_cancelables_por_usuario(username)

    expect(reservas.size).to eq(2)
    expect(reservas.first.cancha.deporte).to eq('Futbol')

    expect(
      a_request(:get, "#{api_url}/usuarios/#{username}/reservas")
        .with(query: { 'cancelable' => 'false', 'recurrente' => 'true' })  # ✅ false
    ).to have_been_made.once
  end

  describe 'reservas abiertas' do
    it 'registrar_reserva_abierta llama a la api y devuelve la reserva cuando es exitosa' do
      stub_request_helper.stub_request_post_reserva_abierta_exito

      conector_api = described_class.new(api_url, nil)
      resultado = conector_api.registrar_reserva_abierta('0000000000', 'Futbol', '2023-09-01', '10:00', '1')

      expect(resultado).to be_truthy
      expect(resultado.status).to eq(:ok)
      expect(resultado.data['mensaje']).to eq('Reserva registrada con éxito')
    end

    it 'registrar_reserva_abierta devuelve error cuando el slot está ocupado' do
      stub_request_helper.stub_request_post_reserva_abierta_falla

      conector_api = described_class.new(api_url, nil)
      resultado = conector_api.registrar_reserva_abierta('0000000000', 'Futbol', '2023-09-01', '10:00', '1')

      expect(resultado.status).to eq(:pedido_invalido)
    end

    it 'registrar_reserva_abierta envía el tipo correcto a la API' do
      stub_request_helper.stub_request_post_reserva_abierta_exito

      conector_api = described_class.new(api_url, nil)
      conector_api.registrar_reserva_abierta('0000000000', 'Futbol', '2023-09-01', '10:00', '1')

      expect(
        a_request(:post, "#{api_url}/reservas")
          .with(body: hash_including('tipo' => 'abierta'))
      ).to have_been_made.once
    end

    describe 'obtener_reservas_abiertas_en_cancha_y_fecha' do
      it 'llama a la API y devuelve las reservas abiertas en esa cancha y fecha' do # rubocop:disable RSpec/ExampleLength, RSpec/MultipleExpectations
        cancha_id = 1
        fecha = '2025-11-10'

        respuesta_api = [
          {
            'id' => 10,
            'deporte' => 'Futbol',
            'fecha_hora' => '10-11-2025 18:00',
            'cancha_id' => cancha_id.to_s
          }
        ]

        stub_request(:get, "#{api_url}/reservas/abiertas?cancha_id=#{cancha_id}&fecha=#{fecha}").to_return(status: 200, body: respuesta_api.to_json)

        conector_api = described_class.new(api_url, nil)

        reservas = conector_api.obtener_reservas_abiertas_en_cancha_y_fecha(cancha_id, fecha)

        expect(reservas.size).to eq(1)
        reserva = reservas.first

        expect(reserva.id).to eq(10)
        expect(reserva.cancha_id).to eq('1')
        expect(reserva.deporte).to eq('Futbol')

        expect(
          a_request(:get, "#{api_url}/reservas/abiertas?cancha_id=#{cancha_id}&fecha=#{fecha}")
        ).to have_been_made.once
      end
    end

    describe 'cancelar_reserva_abierta' do
      it 'llama a la API y devuelve true cuando la cancelación es exitosa' do
        reserva_id = 42
        stub_request_helper.stub_request_patch_cancelar_reserva_abierta_exito(api_url, reserva_id, username)

        resultado = described_class.new(api_url, nil).cancelar_reserva_abierta(reserva_id, username)

        expect(resultado).to be true

        expect(
          a_request(:patch, "#{api_url}/reservas/abiertas/#{reserva_id}")
            .with(body: { username: }.to_json)
        ).to have_been_made.once
      end
    end

    it 'consultar por reservas abiertas cancelables por usuario llama a la api y devuelve las reservas abiertas cancelables' do
      stub_request_helper.stub_request_get_reservas_abiertas_cancelables_exito(api_url, username)
      resultado = described_class.new(api_url, nil)
      reservas = resultado.reservas_abiertas_cancelables_por_usuario(username)

      expect(reservas.size).to eq(2)
      expect(reservas.first.cancha.deporte).to eq('Futbol')

      expect(
        a_request(:get, "#{api_url}/usuarios/#{username}/reservas")
          .with(query: { 'cancelable' => 'true', 'abierta' => 'true' })
      ).to have_been_made.once
    end

    it 'consultar reservas abiertas cancelables devuelve lista vacía cuando la API responde con error' do
      stub_request(:get, "#{api_url}/usuarios/#{username}/reservas")
        .with(query: { 'cancelable' => 'true', 'abierta' => 'true' })
        .to_return(status: 500, body: '')

      resultado = described_class.new(api_url, nil)
      reservas = resultado.reservas_abiertas_cancelables_por_usuario(username)

      expect(reservas).to be_empty
    end
  end

  describe 'Notificar usuarios' do
    it 'registrar_reserva_abierta devuelve la reserva creada con los usuarios inscriptos' do
      stub_request_helper.stub_request_post_reserva_abierta_con_usuarios_inscriptos_exito

      conector_api = described_class.new(api_url, nil)
      resultado = conector_api.registrar_reserva_abierta('0000000000', 'Futbol', '2023-09-01', '10:00', '1')

      expect(resultado).to be_truthy
      expect(resultado.status).to eq(:ok)
      expect(resultado.data['usuarios_inscriptos']).to eq(%w[user1 user2])
    end
  end
end
