require_relative '../lib/conector_api'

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

  def registrar_reserva(username, deporte, dia, hora, cancha_id)
    @api.registrar_reserva(username, deporte, dia, hora, cancha_id)
  rescue StandardError => e
    puts "ERROR en registrar_reserva: #{e.message}"
    false
  end

  def cancelar_reserva(reserva_id, username)
    @api.cancelar_reserva(reserva_id, username)
  end

  def formatear_reservas(reservas)
    return 'No tenés reservas 💤' if reservas.empty?

    reservas.map.with_index(1) { |r, i| formatear_reserva(r, i) }.join("\n\n")
  end

  private

  def formatear_reserva(content, index)
    deporte = content['deporte'] || 'desconocido'
    cancha  = content['cancha'] || 'N/A'
    dia     = content['fecha'] || 'sin fecha'
    hora    = content['hora'] || 'sin hora'

    "#{index}.\n" \
      "Deporte: #{deporte}\n" \
      "🏟️ Cancha: #{cancha}\n" \
      "📅 Día: #{dia}\n" \
      "🕒 Hora: #{hora}"
  end
end
