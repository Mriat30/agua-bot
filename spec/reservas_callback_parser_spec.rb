require 'spec_helper'
require_relative '../app/parsers/reservas_callback_parser'

describe ReservasCallbackParser do
  describe 'reservas recurrentes' do
    it 'parsea callback de deporte recurrente' do
      parser = described_class.new('deporte_rec:Futbol')

      expect(parser.tipo).to eq('deporte_rec')
      expect(parser.deporte).to eq('Futbol')
      expect(parser.recurrente?).to be true
    end

    it 'parsea callback de cancha recurrente' do
      parser = described_class.new('cancha_rec:Futbol:1')

      expect(parser.tipo).to eq('cancha_rec')
      expect(parser.cancha_id).to eq(1)
      expect(parser.recurrente?).to be true
    end
  end
end
