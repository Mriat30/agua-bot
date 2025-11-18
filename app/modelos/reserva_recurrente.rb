class ReservaRecurrente
  attr_reader :id, :usuario, :cancha, :turno

  def initialize(id, usuario, cancha, turno)
    @id = id
    @usuario = usuario
    @cancha = cancha
    @turno = turno
  end
end
