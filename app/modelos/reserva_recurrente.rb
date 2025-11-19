class ReservaRecurrente
  attr_reader :id, :usuario, :cancha, :turno, :estado

  def initialize(id, usuario, cancha, turno, estado = 'activa')
    @id = id
    @usuario = usuario
    @cancha = cancha
    @turno = turno
    @estado = estado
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
