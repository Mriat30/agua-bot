class ReservaRecurrente
  attr_reader :id, :deporte, :cancha_id, :dia_semana, :hora

  def initialize(id, deporte, cancha_id, dia_semana, hora)
    @id = id
    @deporte = deporte
    @cancha_id = cancha_id
    @dia_semana = dia_semana
    @hora = hora
  end
end
