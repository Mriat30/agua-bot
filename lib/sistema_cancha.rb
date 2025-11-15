class SistemaCancha
  def initialize(conector_api)
    @conector_api = conector_api
  end

  def registrar(nombre_usuario, email, username)
    @conector_api.registrar_cliente(email, nombre_usuario, username)
    true
  rescue StandardError
    false
  end

  def usuario_registrado?(username)
    @conector_api.usuario_registrado?(username)
  end

  def deportes_disponibles
    @conector_api.deportes_disponibles.select(&:activo)
  end

  def canchas_por_deporte(deporte)
    @conector_api.canchas_por_deporte(deporte)
  end

  def registrar_reserva(username, deporte, fecha, horario, cancha_id)
    @conector_api.registrar_reserva(username, deporte, fecha, horario, cancha_id)
  end

  def horarios_disponibles_cancha(cancha_id, fecha)
    @conector_api.horarios_disponibles_cancha(cancha_id, fecha)
  end

  def cancelar_reserva(reserva)
    @conector_api.actualizar_estado_reserva(reserva)
  end
end
