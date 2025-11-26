require 'spec_helper'
require_relative '../../../app/servicios/servicio_notificacion'

describe ServicioNotificacion do
  let(:bot) { double('Telegram::Bot::Client', api:) } # rubocop:disable RSpec/VerifiedDoubles
  let(:api) { double('Telegram::Bot::Api') } # rubocop:disable RSpec/VerifiedDoubles
  let(:servicio) { described_class.new(bot) }

  describe '#notificar_reserva_abierta_completa' do
    it 'envía notificaciones a todos los usuarios inscriptos' do # rubocop:disable RSpec/ExampleLength
      reserva_abierta = double('ReservaAbierta', # rubocop:disable RSpec/VerifiedDoubles
                               deporte: 'Futbol',
                               cancha_id: '5',
                               descripcion_cancha: 'Cancha Principal',
                               dia: '2024-12-01',
                               hora: '10:00',
                               usuarios_inscriptos: %w[user1 user2])

      expect(api).to receive(:send_message).with(
        chat_id: 'user1',
        text: include('¡La reserva abierta está completa!')
      ).once

      expect(api).to receive(:send_message).with(
        chat_id: 'user2',
        text: include('¡La reserva abierta está completa!')
      ).once

      servicio.notificar_reserva_abierta_completa(reserva_abierta)
    end
  end
end
