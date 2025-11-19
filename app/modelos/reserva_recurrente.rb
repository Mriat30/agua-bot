class ReservaRecurrente
  attr_reader :id, :usuario, :cancha, :turno

  def initialize(id, usuario, cancha, turno)
    @id = id
    @usuario = usuario
    @cancha = cancha
    @turno = turno
  end

  def deporte
    @cancha.deporte
  end

  def cancha_id
    @cancha.id
  end

  def dia_semana
    @turno.dia_semana
  end

  def hora
    @turno.hora
  end
end
