class Reserva
  class ReservaNoCancelableError < StandardError; end

  attr_accessor :id, :username, :deporte, :cancha_id, :fecha_y_hora, :estado, :descripcion, :cancha

  def initialize(id, username, deporte, cancha_id, fecha_y_hora, descripcion, estado = nil, cancha = nil) # rubocop:disable Metrics/ParameterLists
    @id = id
    @username = username
    @deporte = deporte
    @cancha_id = cancha_id
    @fecha_y_hora = fecha_y_hora
    @estado = estado
    @descripcion = descripcion
    @cancha = cancha
  end

  def mensaje; end

  def cancelable?
    @estado
  end
end
