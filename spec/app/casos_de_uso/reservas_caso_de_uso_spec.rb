require 'spec_helper'
require_relative '../../../app/casos_de_uso/reservas_caso_de_uso'

describe ReservasCasoDeUso do
  let(:username) { '1234567890' }
  let(:conector) { instance_double('ConectorApiReservas') }
  let(:ahora) { DateTime.new(2024, 6, 1, 12, 0) }
  let(:servicio_notificaciones) { instance_double('ServicioNotificaciones') }

  it 'reservar envia username, deporte, fecha y horario a la api y devuelve la reserva' do
    reserva = instance_double('Reserva', mensaje: 'Reserva registrada con Ã©xito', id: 42, cancha_id: 2,
                                         username: 'usuario1', deporte: 'Futbol', fecha_y_hora: DateTime.new(2024, 7, 1, 9, 0))

    allow(conector).to receive(:registrar_reserva)
      .with('usuario1', 'Futbol', '2024-07-01', '09:00', '1')
      .and_return(reserva)

    reservas_caso_de_uso = described_class.new(conector)
    resultado = reservas_caso_de_uso.registrar_reserva('usuario1', 'Futbol', '2024-07-01', '09:00', '1')

    expect(resultado.id).to eq 42
    expect(resultado.cancha_id).to eq 2
  end

  it 'cancelar reserva con mas de 24 horas de anticipacion es exitoso' do
    reserva_id = 42

    allow(conector).to receive(:cancelar_reserva)
      .with(reserva_id, username)
      .and_return(true)

    caso_de_uso = described_class.new(conector)
    resultado = caso_de_uso.cancelar_reserva(reserva_id, username)
    expect(resultado).to be true
  end

  it 'obtener_reservas_cancelables devuelve las reservas que pueden ser canceladas' do
    reservas = [instance_double('Reserva', id: 1, fecha_y_hora: ahora + 2),
                instance_double('Reserva', id: 3, fecha_y_hora: ahora + 3)]
    allow(conector).to receive(:reservas_cancelables_por_usuario)
      .with(username)
      .and_return(reservas)

    caso_de_uso = described_class.new(conector)
    reservas_cancelables = caso_de_uso.obtener_reservas_cancelables_por_usuario(username)

    expect(reservas_cancelables.map(&:id)).to contain_exactly(1, 3)
  end

  it 'cancelar_reserva_recurrente llama al conector de reservas y cancela exitosamente' do
    conector_api = instance_double('ConectorApiReservas')
    reserva_recurrente_id = 5

    allow(conector_api).to receive(:cancelar_reserva_recurrente)
      .with(reserva_recurrente_id, username)
      .and_return(true)

    caso_de_uso = described_class.new(conector_api)
    resultado = caso_de_uso.cancelar_reserva_recurrente(reserva_recurrente_id, username)
    expect(resultado).to be true
  end

  describe 'Obtener reservas recurrentes cancelables por usuario' do # rubocop:disable RSpec/MultipleMemoizedHelpers
    let(:cancha) { instance_double('Cancha', id: '1', descripcion: 'Cancha 1', deporte: 'Futbol') }
    let(:usuario) { instance_double('Usuario', username:) }
    let(:turno) { instance_double('Turno', hora: '10:00', dia: 'Lunes') }

    it 'obtener_reservas_recurrentes_cancelables_por_usuario devuelve las reservas recurrentes que pueden ser canceladas' do
      reservas_recurrentes = instance_double('ReservaRecurrente', id: 10, usuario:, cancha:,
                                                                  turno:)
      allow(conector).to receive(:reservas_recurrentes_cancelables_por_usuario)
        .with(username)
        .and_return(reservas_recurrentes)
      caso_de_uso = described_class.new(conector)
      reservas_cancelables = caso_de_uso.obtener_reservas_recurrentes_cancelables_por_usuario(username)

      expect(reservas_cancelables.id).to eq 10
    end
  end

  describe 'Cancelar reserva abierta' do
    it 'cancelar_reserva_abierta llama al conector de reservas y cancela exitosamente' do
      conector_api = instance_double('ConectorApiReservas')
      reserva_id = 7

      allow(conector_api).to receive(:cancelar_reserva_abierta)
        .with(reserva_id, username)
        .and_return(true)

      caso_de_uso = described_class.new(conector_api)
      resultado = caso_de_uso.cancelar_reserva_abierta(reserva_id, username)
      expect(resultado).to be true
    end
  end

  it 'consultar reservas abiertas cancelables devuelve las reservas abiertas que pueden ser canceladas' do
    reservas = [instance_double('Reserva', id: 11, fecha_y_hora: ahora + 2),
                instance_double('Reserva', id: 12, fecha_y_hora: ahora + 3)]
    allow(conector).to receive(:reservas_abiertas_cancelables_por_usuario)
      .with(username)
      .and_return(reservas)

    caso_de_uso = described_class.new(conector)
    reservas_cancelables = caso_de_uso.obtener_reservas_abiertas_cancelables_por_usuario(username)

    expect(reservas_cancelables.map(&:id)).to contain_exactly(11, 12)
  end

  describe 'Notificar a usuarios inscritos en reserva abierta' do
    it 'inscribir_en_reserva_abierta llama al conector de reservas y devuelve el resultado de la inscripción' do # rubocop:disable RSpec/ExampleLength
      conector_api = instance_double('ConectorApiReservas')
      usuario_creador = instance_double('Usuario', username: 'creador_reserva')
      usuarios_inscriptos = %w[user1 user2]

      reserva_abierta = instance_double('ReservaAbierta',
                                        id: 1,
                                        completa: true,
                                        deporte: 'Futbol',
                                        cancha_id: '1',
                                        dia: '2024-06-01',
                                        hora: '12:00',
                                        usuarios_inscriptos:)

      allow(conector_api).to receive(:registrar_reserva_abierta)
        .with(usuario_creador.username, 'Futbol', ahora, ahora.to_time, '1')
        .and_return(reserva_abierta)

      expect(servicio_notificaciones).to receive(:notificar_reserva_abierta_completa)
        .with(reserva_abierta)

      caso_de_uso = described_class.new(conector_api, servicio_notificaciones)
      resultado = caso_de_uso.registrar_reserva_abierta(usuario_creador.username, 'Futbol', ahora, ahora.to_time, '1')
      expect(resultado.id).to eq 1
      expect(resultado.completa).to be true
    end
  end
end
