require_relative '../modelos/reserva'

class ReservasCasoDeUso
  def initialize(conector_api, servicio_notificaciones = nil)
    @api = conector_api
    @servicio_notificaciones = servicio_notificaciones
  end

  def obtener_reservas_usuario(username)
    reservas = @api.reservas_usuario(username)
    reservas.nil? ? [] : reservas
  rescue StandardError => e
    puts "ERROR en obtener_reservas_usuario: #{e.message}"
    []
  end

  def obtener_reservas_cancelables_por_usuario(username)
    @api.reservas_cancelables_por_usuario(username)
  end

  def inscribirse_en_reserva_abierta(username, reserva_id, cancha_id, fecha, hora)
    reserva = @api.inscribirse_en_reserva_abierta(username, reserva_id, cancha_id, fecha, hora)

    @servicio_notificaciones.notificar_reserva_abierta_completa(reserva) if reserva.is_a?(ReservaAbierta) && reserva.completa

    reserva
  end

  def registrar_reserva(username, deporte, dia, hora, cancha_id)
    @api.registrar_reserva(username, deporte, dia, hora, cancha_id)
  rescue StandardError => e
    puts "ERROR en registrar_reserva: #{e.message}"
    false
  end

  def registrar_reserva_recurrente(user_id, deporte, dia, hora, cancha_id)
    @api.registrar_reserva_recurrente(user_id, deporte, dia, hora, cancha_id)
  rescue StandardError => e
    puts "ERROR en registrar_reserva_recurrente: #{e.message}"
  end

  def registrar_reserva_abierta(username, deporte, dia, hora, cancha_id)
    reserva_abierta = @api.registrar_reserva_abierta(username, deporte, dia, hora, cancha_id)
    puts "Reserva abierta registrada: #{reserva_abierta.completa}"
    @servicio_notificaciones.notificar_reserva_abierta_completa(reserva_abierta) if reserva_abierta.completa

    reserva_abierta
  rescue StandardError => e
    puts "ERROR en registrar_reserva_abierta: #{e.message}"
    false
  end

  def obtener_reservas_recurrentes_usuario(username)
    @api.reservas_recurrentes_usuario(username)
  end

  def obtener_reservas_abiertas_usuario(username)
    @api.reservas_abiertas_usuario(username)
  rescue StandardError => e
    puts "ERROR en obtener_reservas_abiertas_usuario: #{e.message}"
    []
  end

  def obtener_reservas_abiertas_en_cancha_y_fecha(cancha_id, fecha)
    @api.obtener_reservas_abiertas_en_cancha_y_fecha(
      cancha_id,
      fecha
    )
  end

  def cancelar_reserva(reserva_id, username)
    @api.cancelar_reserva(reserva_id, username)
  end

  def cancelar_reserva_recurrente(reserva_recurrente_id, username)
    @api.cancelar_reserva_recurrente(reserva_recurrente_id, username)
  end

  def obtener_reservas_recurrentes_cancelables_por_usuario(username)
    @api.reservas_recurrentes_cancelables_por_usuario(username)
  end

  def cancelar_reserva_abierta(reserva_id, username)
    @api.cancelar_reserva_abierta(reserva_id, username)
  end

  def obtener_reservas_abiertas_cancelables_por_usuario(username)
    @api.reservas_abiertas_cancelables_por_usuario(username)
  end
end
