require 'telegram/bot'

class ServicioNotificacion
  def initialize(bot)
    @bot = bot
  end

  def notificar_reserva_abierta_completa(reserva_abierta)
    mensaje = construir_mensaje_reserva_completa(reserva_abierta)
    puts "Notificando a usuarios inscriptos: #{reserva_abierta.usuarios_inscriptos.inspect}"
    reserva_abierta.usuarios_inscriptos.each do |username|
      puts "Enviando notificación a #{username}"
      enviar_notificacion(username, mensaje)
    end
  end

  private

  def construir_mensaje_reserva_completa(reserva_abierta)
    "🎉 ¡La reserva abierta está completa!\n\n" \
    "⚽ Deporte: #{reserva_abierta.deporte}\n" \
    "🏟️ Cancha: #{reserva_abierta.descripcion_cancha || reserva_abierta.cancha_id}\n" \
    "📅 Fecha: #{reserva_abierta.dia}\n" \
    "🕒 Hora: #{reserva_abierta.hora}\n\n" \
    '¡Nos vemos en la cancha!'
  end

  def enviar_notificacion(username, mensaje)
    @bot.api.send_message(
      chat_id: username,
      text: mensaje
    )
  rescue StandardError => e
    puts "Error al enviar notificación a #{username}: #{e.message}"
  end
end
