require_relative '../modelos/reserva'

class ReservasCasoDeUso
  def initialize(conector_api)
    @api = conector_api
  end

  def obtener_reservas_usuario(username)
    reservas = @api.reservas_usuario(username)
    reservas.nil? ? [] : reservas
  rescue StandardError => e
    puts "ERROR en obtener_reservas_usuario: #{e.message}"
    []
  end

  def obtener_reservas_cancelables_por_usuario(username)
    reservas = @api.reservas_cancelables(username)
    reservas.nil? ? [] : reservas
  end

  def registrar_reserva(username, deporte, dia, hora, cancha_id)
    @api.registrar_reserva(username, deporte, dia, hora, cancha_id)
  rescue StandardError => e
    puts "ERROR en registrar_reserva: #{e.message}"
    false
  end

  def cancelar_reserva(reserva_id, username)
    @api.cancelar_reserva(reserva_id, username)
  end
end
