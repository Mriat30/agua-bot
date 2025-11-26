# app/vistas/vista_reservas_abiertas.rb
require_relative 'vista_base'

class VistaReservasAbiertas < VistaBase
  def mostrar_deportes_para_inscripcion(deportes)
    opciones = deportes.map do |deporte|
      [crear_boton(deporte.nombre, "inscripcion_deporte:#{deporte.nombre}")]
    end
    markup = crear_teclado(opciones)
    mandar_mensaje('Seleccione el deporte para inscribirse', reply_markup: markup)
  end

  def mostrar_canchas_para_inscripcion(canchas, deporte)
    if canchas.nil? || canchas.empty?
      mandar_mensaje("❌ No hay canchas disponibles para #{deporte}.")
      return
    end

    opciones = canchas.map do |c|
      [crear_boton(c['descripcion'].to_s, "inscripcion_cancha:#{deporte}:#{c['id']}")]
    end
    markup = crear_teclado(opciones)
    mandar_mensaje('Seleccione la cancha para inscribirse', reply_markup: markup)
  end

  def mostrar_dias_para_inscripcion(dias, deporte, cancha_id, offset)
    opciones = dias.map do |dia|
      [crear_boton(dia.strftime('%d-%m-%Y'), "inscripcion_dia:#{deporte}:#{cancha_id}:#{dia.strftime('%d-%m-%Y')}")]
    end
    opciones << [crear_boton('Mostrar más', "inscripcion_dias:#{deporte}:#{cancha_id}:#{offset}")]

    markup = crear_teclado(opciones)
    mandar_mensaje('Seleccione el día para inscribirse', reply_markup: markup)
  end

  def mostrar_reservas_abiertas_disponibles(reservas, _deporte, cancha_id, dia)
    opciones = reservas.map do |reserva|
      hora = reserva['hora'] || reserva[:hora]
      reserva_id = reserva['id'] || reserva[:id]

      # Manejar diferentes tipos de dato para hora
      hora_formateada = case hora
                        when Time, DateTime
                          hora.strftime('%H:%M')
                        when String
                          # Si ya es un string, intentar parsearlo para formatear
                          begin
                            DateTime.parse(hora).strftime('%H:%M')
                          rescue StandardError
                            hora # Si falla el parseo, usar el string tal cual
                          end
                        else
                          hora.to_s
                        end

      texto = hora_formateada.to_s

      [crear_boton(
        texto,
        "inscribir_reserva:#{reserva_id}:#{cancha_id}:#{dia}:#{hora_formateada}"
      )]
    end

    markup = crear_teclado(opciones)
    mandar_mensaje('Seleccione la reserva abierta', reply_markup: markup)
  end

  def mostrar_sin_reservas_abiertas
    mandar_mensaje('❌ No hay reservas abiertas disponibles para esta fecha.')
  end

  def mostrar_inscripcion_exitosa(fecha, hora)
    texto = "✅ ¡Te inscribiste exitosamente!\n" \
      "📅 Fecha: #{fecha}\n" \
      "🕒 Hora: #{hora}"
    mandar_mensaje(texto)
  end

  def mostrar_error_ya_inscripto
    mandar_mensaje('⚠️ Ya estás inscripto en esta reserva abierta.')
  end

  def mostrar_error_turno_lleno
    mandar_mensaje('❌ Esta reserva abierta ya está llena. Intenta con otra.')
  end

  def mostrar_error_reserva_inexistente
    mandar_mensaje('❌ Esta reserva abierta ya no existe.')
  end

  def mostrar_error_inscripcion
    mandar_mensaje('❌ Hubo un error al inscribirte. Intenta nuevamente.')
  end
end
