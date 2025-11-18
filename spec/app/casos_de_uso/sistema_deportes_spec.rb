require 'spec_helper'
require_relative '../../../app/casos_de_uso/sistema_deportes'
require_relative '../../../app/modelos/deporte'

describe SistemaDeportes do
  it 'deportes disponibles devuelve una lista de deportes activos' do
    conector = instance_double(ConectorApiDeportes)
    deportes = [Deporte.new('Futbol', true), Deporte.new('Tenis', true), Deporte.new('Padel', false)]
    deportes_activos = deportes.select(&:activo)
    allow(conector).to receive(:deportes_disponibles).and_return(deportes)

    sistema_deportes = described_class.new(conector)
    resultado = sistema_deportes.deportes_disponibles

    expect(resultado).to eq(deportes_activos)
  end
end
