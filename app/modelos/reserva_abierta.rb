class ReservaAbierta
  attr_reader :id, :deporte, :dia, :hora, :cancha_id, :usuarios_inscriptos, :completa

  def initialize(id:, cancha:, dia:, hora:, deporte:, usuarios_inscriptos:, completa: false) # rubocop:disable Metrics/ParameterLists
    @id = id
    @deporte = deporte
    @dia = dia
    @hora = hora
    @cancha = cancha
    @cancha_id = cancha
    @usuarios_inscriptos = usuarios_inscriptos || []
    @completa = completa
  end
end
