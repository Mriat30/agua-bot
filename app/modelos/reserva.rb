class Reserva
  class ReservaNoCancelableError < StandardError; end

  attr_accessor :id, :usuario, :fecha_y_hora, :estado, :cancha

  def initialize(id, usuario, fecha_y_hora, estado = nil, cancha = nil)
    @id = id
    @usuario = usuario
    @fecha_y_hora = fecha_y_hora
    @estado = estado
    @cancha = cancha
  end

  def deporte
    @cancha&.deporte
  end

  def cancha_id
    @cancha&.id
  end

  def descripcion
    @cancha&.descripcion
  end

  def username
    @usuario&.username
  end

  def mensaje; end

  def cancelable?
    @estado
  end
end
