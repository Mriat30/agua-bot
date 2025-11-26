class ReservaAbierta
  attr_reader :id, :deporte, :dia, :hora, :cancha_id

  def initialize(id:, cancha:, dia:, hora:, usuarios_inscriptos:)
    @id = id
    @deporte = deporte
    @dia = dia
    @hora = hora
    @cancha = cancha
    @usuarios_inscriptos = usuarios_inscriptos || []
  end
end
