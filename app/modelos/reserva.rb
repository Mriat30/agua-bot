class Reserva
  class ReservaNoCancelableError < StandardError; end

  attr_accessor :id, :username, :fecha_y_hora, :estado, :descripcion, :cancha

  def initialize(id, username, _deporte, _cancha_id, fecha_y_hora, descripcion, estado = nil, cancha = nil) # rubocop:disable Metrics/ParameterLists
    @id = id
    @username = username
    @fecha_y_hora = fecha_y_hora
    @estado = estado
    @descripcion = descripcion
    @cancha = cancha
  end

  def deporte
    @cancha&.deporte
  end

  def cancha_id
    @cancha&.id
  end

  def mensaje; end

  def cancelable?
    @estado
  end
end
