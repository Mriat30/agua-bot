class Reserva
  class ReservaNoCancelableError < StandardError; end

  attr_accessor :id, :username, :deporte, :cancha_id, :fecha_y_hora, :estado

  def initialize(id:, username:, deporte:, cancha_id:, fecha_y_hora:)
    @id = id
    @username = username
    @deporte = deporte
    @cancha_id = cancha_id
    @fecha_y_hora = fecha_y_hora
    @estado = nil
  end

  def nuevo_estado(estado)
    @estado = estado
  end

  def mensaje; end
end
