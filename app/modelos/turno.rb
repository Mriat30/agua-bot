class Turno
  attr_reader :hora, :dia

  def initialize(hora, dia)
    @hora = hora
    @dia = dia
  end

  def dia_semana
    @dia
  end
end
