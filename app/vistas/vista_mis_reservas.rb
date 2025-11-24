require_relative 'vista_base'
require 'time'

# rubocop: disable Metrics/ClassLength
class VistaMisReservas < VistaBase
  def mostrar_reservas(reservas)
    if reservas.empty?
      mandar_mensaje('No tenés reservas 💤')
      return
    end
    texto = formatear_reservas(reservas)
    mandar_mensaje("Tus reservas:\n\n#{texto}")
  end

  def mostrar_reservas_abiertas(reservas)
    if reservas.empty?
      mandar_mensaje('No tenés reservas 💤')
      return
    end
    texto = formatear_reservas_abiertas(reservas)
    mandar_mensaje("Tus reservas:\n\n#{texto}")
  end

  def mostrar_menu_reservas
    botones = [
      [
        Telegram::Bot::Types::InlineKeyboardButton.new(
          text: '📅 Reservas únicas',
          callback_data: 'mis_reservas_unicas'
        )
      ],
      [
        Telegram::Bot::Types::InlineKeyboardButton.new(
          text: '🔁 Reservas recurrentes',
          callback_data: 'mis_reservas_recurrentes'
        )
      ],
      [
        Telegram::Bot::Types::InlineKeyboardButton.new(
          text: '👥 Reservas abiertas',
          callback_data: 'mis_reservas_abiertas'
        )
      ]
    ]

    markup = Telegram::Bot::Types::InlineKeyboardMarkup.new(inline_keyboard: botones)
    mandar_mensaje('¿Qué tipo de reservas querés ver?', { reply_markup: markup })
  end

  private

  def formatear_reservas(reservas)
    return 'No tenés reservas 💤' if reservas.empty?

    reservas.map.with_index(1) { |r, i| formatear_reserva(r, i) }.join("\n\n")
  end

  def formatear_reservas_abiertas(reservas)
    return 'No tenés reservas 💤' if reservas.empty?

    reservas.map.with_index(1) { |r, i| formatear_reserva_abierta(r, i) }.join("\n\n")
  end

  def formatear_reserva(content, index)
    if content.is_a?(Hash)
      formatear_reserva_hash(content, index)
    else
      formatear_reserva_objeto(content, index)
    end
  end

  def formatear_reserva_abierta(reserva, index)
    "#{index}.\n" \
      "Deporte: #{reserva.deporte}\n" \
      "️🏟️ Descripción: #{reserva.descripcion}\n" \
      "📅 Día: #{reserva.fecha_y_hora&.strftime('%d/%m/%Y') || 'sin fecha'}\n" \
      "🕒 Hora: #{reserva.fecha_y_hora&.strftime('%H:%M') || 'sin hora'}\n" \
      "📋 Estado: #{formatear_estado_reserva(reserva.estado)}"
  end

  def formatear_reserva_hash(content, index)
    es_recurrente = content.key?('dia_semana')
    if es_recurrente
      mostrar_reserva_recurrente_realizada(index, content)
    else
      mostrar_reserva_unica_realizada(index, content)
    end
  end

  def formatear_reserva_objeto(reserva, index)
    if reserva.respond_to?(:dia_semana)
      mostrar_reserva_recurrente(reserva, index)
    else
      mostrar_reserva_unica(reserva, index)
    end
  end

  def traducir_dia(dia_ingles)
    dias = {
      'monday' => 'Lunes',
      'tuesday' => 'Martes',
      'wednesday' => 'Miércoles',
      'thursday' => 'Jueves',
      'friday' => 'Viernes',
      'saturday' => 'Sábado',
      'sunday' => 'Domingo'
    }
    dias[dia_ingles.to_s.downcase] || dia_ingles
  end

  def formatear_estado_reserva(estado)
    case estado.to_s.downcase
    when 'confirmada', 'activa'
      '✅ Confirmada'
    when 'cancelada'
      '❌ Cancelada'
    when 'pendiente'
      '⏳ Pendiente'
    else
      "📋 #{estado.to_s.capitalize}"
    end
  end

  def mostrar_reserva_unica(reserva, index)
    "#{index}.\n" \
      "Deporte: #{reserva.deporte}\n" \
      "️🏟️ Descripción: #{reserva.descripcion}\n" \
      "📅 Día: #{reserva.fecha_y_hora&.strftime('%d/%m/%Y') || 'sin fecha'}\n" \
      "🕒 Hora: #{reserva.fecha_y_hora&.strftime('%H:%M') || 'sin hora'}"
  end

  def mostrar_reserva_recurrente(reserva, index)
    "#{index}. 🔁\n" \
      "Deporte: #{reserva.cancha.deporte}\n" \
      "️🏟️ Descripción: #{reserva.cancha.descripcion}\n" \
      "📅 Día: Todos los #{traducir_dia(reserva.turno.dia_semana)}\n" \
      "🕒 Hora: #{reserva.turno.hora}\n" \
      "📋 Estado: #{formatear_estado_reserva(reserva.estado)}"
  end

  def mostrar_reserva_recurrente_realizada(index, content)
    deporte = content['deporte'] || 'desconocido'
    hora    = content['hora'] || 'sin hora'
    dia = content[:dia_semana] || 'sin día'
    descripcion = content['descripcion_cancha']

    "#{index}. 🔁recu resevas\n" \
      "Deporte: #{deporte}\n" \
      "️🏟️ Descripción: #{descripcion}\n" \
      "📅 Día: Todos los #{traducir_dia(dia)}\n" \
      "🕒 Hora: #{hora}\n" \
      "📋 Estado: #{formatear_estado_reserva(reserva.estado)}"
  end

  def mostrar_reserva_unica_realizada(index, content)
    deporte = content['deporte'] || 'desconocido'
    hora    = content['hora'] || 'sin hora'
    estado  = content['estado'] || 'activa'
    fecha = content['fecha'] || 'sin fecha'
    descripcion = content['descripcion_cancha']

    puts "Content: #{content.inspect}"
    "#{index}.\n" \
      "Deporte: #{deporte}\n" \
      "️🏟️ Descripción: #{descripcion}\n" \
      "📅 Día: #{fecha}\n" \
      "🕒 Hora: #{hora}\n" \
      "📋 Estado: #{formatear_estado_reserva(estado)}"
  end
end
# rubocop: enable Metrics/ClassLength
