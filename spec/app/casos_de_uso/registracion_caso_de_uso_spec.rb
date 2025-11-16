require 'spec_helper'
require_relative '../../../app/casos_de_uso/registracion_caso_de_uso'

describe RegistracionCasoDeUso do
  it 'registrar devulve true si el resgitro es exitoso' do
    conector = instance_double(ConectorApiUsuarios)
    allow(conector).to receive(:registrar_usuario).and_return(true)
    sistema_registracion = described_class.new(conector)
    resultado = sistema_registracion.registrar('usuario', 'usuario_nuevo@gmail.com', '0000000000')
    expect(resultado).to be true
  end

  it 'usuario_registrado? devuelve true si el usuario está registrado' do
    conector = instance_double(ConectorApiUsuarios)
    allow(conector).to receive(:usuario_registrado?).and_return(true)
    sistema_registracion = described_class.new(conector)
    resultado = sistema_registracion.usuario_registrado?('0000000000')
    expect(resultado).to be true
  end
end
