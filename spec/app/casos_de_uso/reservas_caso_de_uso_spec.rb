require 'spec_helper'
require_relative '../../../app/casos_de_uso/reservas_caso_de_uso'

describe ReservasCasoDeUso do
  it 'cancelar reserva con mas de 24 horas de anticipacion es exitoso' do
    conector_api = instance_double('ConectorApi')
    reserva_id = 42
    username = '1234567890'

    allow(conector_api).to receive(:cancelar_reserva)
      .with(reserva_id, username)
      .and_return(true)

    caso_de_uso = described_class.new(conector_api)
    resultado = caso_de_uso.cancelar_reserva(reserva_id, username)
    expect(resultado).to be true
  end

  it 'obtener_reservas_cancelables devuelve las reservas que pueden ser canceladas' do
    conector_api = instance_double('ConectorApiReservas')
    username = '1234567890'
    reservas = [instance_double('Reserva', id: 1, fecha_y_hora: DateTime.now + 2),
                instance_double('Reserva', id: 3, fecha_y_hora: DateTime.now + 3)]
    allow(conector_api).to receive(:reservas_cancelables_por_usuario)
      .with(username)
      .and_return(reservas)

    caso_de_uso = described_class.new(conector_api)
    reservas_cancelables = caso_de_uso.obtener_reservas_cancelables_por_usuario(username)

    expect(reservas_cancelables.map(&:id)).to contain_exactly(1, 3)
  end
end
