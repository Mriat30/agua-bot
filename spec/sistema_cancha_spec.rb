require 'spec_helper'
require_relative '../lib/sistema_cancha'

describe 'SistemaCancha' do
  it 'registrar devulve true si el resgitro es exitoso' do
    conector = instance_double(ConectorApi)
    sistema_cancha = SistemaCancha.new(conector)
    resultado = sistema_cancha.registrar('usuario_nuevo', 'usuario_nuevo@gmail.com')
    expect(resultado).to be true
  end
end
