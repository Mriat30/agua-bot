class SistemaCancha
  def initialize(conector_api)
    @conector_api = conector_api
  end

  def registrar(nombre_usuario, email, username)
    @conector_api.registrar_usuario(email, nombre_usuario, username)
    true
  rescue StandardError
    false
  end

  def usuario_registrado?(username)
    @conector_api.usuario_registrado?(username)
  end

  def canchas_por_deporte(deporte)
    @conector_api.canchas_por_deporte(deporte)
  end

  def registrar_reserva(username, deporte, fecha, horario, cancha_id)
    @conector_api.registrar_reserva(username, deporte, fecha, horario, cancha_id)
  end

  def registrar_reserva_recurrente(user_id, deporte, dia, hora, cancha_id)
    @conector_api.registrar_reserva_recurrente(user_id, deporte, dia, hora, cancha_id)
  end

  def horarios_disponibles_cancha(cancha_id, fecha)
    @conector_api.horarios_disponibles_cancha(cancha_id, fecha)
  end

  def horarios_disponibles_cancha_recurrente(cancha_id, dia)
    @conector_api.horarios_disponibles_cancha_recurrente(cancha_id, dia)
  end

  def obtener_reservas_abiertas_en_cancha_y_fecha(cancha_id, fecha)
    @conector_api.obtener_reservas_abiertas_en_cancha_y_fecha(cancha_id, fecha)
  end

  def horarios_disponibles_cancha_abierta(cancha_id, fecha)
    @conector_api.horarios_disponibles_cancha_abierta(cancha_id, fecha)
  end

  def inscribirse_en_reserva_abierta(username, reserva_id, cancha_id, fecha, hora)
    @conector_api.inscribirse_en_reserva_abierta(username, reserva_id, cancha_id, fecha, hora)
  end

  def cancelar_reserva(reserva)
    @conector_api.actualizar_estado_reserva(reserva)
  end
end
