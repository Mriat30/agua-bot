require 'spec_helper'
require_relative '../app/parsers/reservas_callback_parser'

describe ReservasCallbackParser do
  describe 'reservas recurrentes' do
    it 'parsea callback de deporte recurrente' do
      parser = described_class.new('deporte:recurrente:Futbol')

      expect(parser.tipo).to eq('deporte')
      expect(parser.tipo_reserva).to eq('recurrente')
      expect(parser.deporte).to eq('Futbol')
    end

    it 'parsea callback de cancha recurrente' do
      parser = described_class.new('cancha:recurrente:Futbol:1')

      expect(parser.tipo).to eq('cancha')
      expect(parser.tipo_reserva).to eq('recurrente')
      expect(parser.deporte).to eq('Futbol')
    end
  end
end
