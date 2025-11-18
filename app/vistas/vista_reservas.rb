# app/vistas/vista_reservas.rb
require_relative 'vista_base'
require 'time'

class VistaReservas < VistaBase
  def mostrar_opciones_cancelacion
    opciones = [
      [crear_boton('Cancelar reserva única', 'cancelar_reserva_unica')]
    ]
    markup = crear_teclado(opciones)
    mandar_mensaje('¿Qué reserva deseas cancelar?', reply_markup: markup)
  end

  def mostrar_reservas_cancelables(reservas)
    return mostrar_reservas_cancelables_vacias if reservas.nil? || reservas.empty?

    opciones = Array(reservas).map { |reserva| [crear_boton(texto_boton_para_reserva(reserva), callback_data_para_reserva(reserva))] }
    markup = crear_teclado(opciones)
    mandar_mensaje('Tus reservas:', reply_markup: markup)
  end

  def mostrar_reservas_cancelables_vacias
    mandar_mensaje('No tenés reservas cancelables 💤')
  end

  def mostrar_confirmacion_cancelacion
    mandar_mensaje('✅ Reserva cancelada con éxito')
  end

  def mostrar_error_cancelacion(mensaje)
    mandar_mensaje("❌ #{mensaje}")
  end

  def mostrar_reservas(reservas)
    if reservas.empty?
      mandar_mensaje('No tenés reservas 💤')
      return
    end
    texto = formatear_reservas(reservas)
    mandar_mensaje("Tus reservas:\n\n#{texto}")
  end

  private

  def texto_boton_para_reserva(reserva)
    datetime = reserva.fecha_y_hora
    fecha_formateada = datetime ? datetime.strftime('%d-%m-%Y') : 'sin fecha'
    hora_formateada = datetime ? datetime.strftime('%H:%M') : 'sin hora'

    "#{reserva.deporte} - #{reserva.cancha_id} - #{fecha_formateada} #{hora_formateada}".strip
  end

  def callback_data_para_reserva(reserva)
    "cancelar_reserva:#{reserva.id}"
  end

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
