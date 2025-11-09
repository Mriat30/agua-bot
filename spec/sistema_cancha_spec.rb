require 'spec_helper'
require_relative '../lib/sistema_cancha'

describe 'SistemaCancha' do
  it 'registrar devulve true si el resgitro es exitoso' do
    conector = instance_double(ConectorApi)
    allow(conector).to receive(:registrar_cliente).and_return(true)
    sistema_cancha = SistemaCancha.new(conector)
    resultado = sistema_cancha.registrar('usuario_nuevo', 'usuario_nuevo@gmail.com', '0000000000')
    expect(resultado).to be true
  end

  it 'registrar devuelve false si el resgitro falla' do
    conector = instance_double(ConectorApi)
    allow(conector).to receive(:registrar_cliente).and_raise(StandardError)

    sistema_cancha = SistemaCancha.new(conector)
    resultado = sistema_cancha.registrar('usuario_existente', 'usuario_existente@gmail.com', '0000000000')
    expect(resultado).to be false
  end
end
