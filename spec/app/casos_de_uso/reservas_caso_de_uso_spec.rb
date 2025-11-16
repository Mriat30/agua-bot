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
end
