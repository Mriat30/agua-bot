require_relative 'vista_base'
require 'time'

class VistaMisReservas < VistaBase
  def mostrar_reservas(reservas)
    if reservas.empty?
      mandar_mensaje('No tenés reservas 💤')
      return
    end
    texto = formatear_reservas(reservas)
    mandar_mensaje("Tus reservas:\n\n#{texto}")
  end

  private

  def formatear_reservas(reservas)
    return 'No tenés reservas 💤' if reservas.empty?

    reservas.map.with_index(1) { |r, i| formatear_reserva(r, i) }.join("\n\n")
  end

  def formatear_reserva(content, index)
    deporte = content['deporte'] || 'desconocido'
    cancha  = content['cancha'] || 'N/A'
    dia     = content['fecha'] || 'sin fecha'
    hora    = content['hora'] || 'sin hora'
    estado  = content['estado'] || 'desconocido'

    "#{index}.\n" \
      "Deporte: #{deporte}\n" \
      "🏟️ Cancha: #{cancha}\n" \
      "📅 Día: #{dia}\n" \
      "🕒 Hora: #{hora}\n" \
      "📋 Estado: #{formatear_estado_reserva(estado)}"
  end

  def formatear_estado_reserva(estado)
    case estado.downcase
    when 'confirmada', 'activa'
      '✅ Confirmada'
    when 'cancelada'
      '❌ Cancelada'
    when 'pendiente'
      '⏳ Pendiente'
    else
      "📋 #{estado.capitalize}"
    end
  end
end
