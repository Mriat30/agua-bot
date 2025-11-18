# app/vistas/vista_crear_reserva.rb
require_relative 'vista_base'

class VistaCrearReserva < VistaBase
  def mostrar_deportes(deportes)
    opciones = deportes.map do |deporte|
      [crear_boton(deporte.nombre, "deporte:#{deporte.nombre}")]
    end
    markup = crear_teclado(opciones)
    mandar_mensaje('Seleccione el deporte', reply_markup: markup)
  end

  def mostrar_canchas(canchas, deporte)
    if canchas.nil? || canchas.empty?
      mandar_mensaje("❌ No hay canchas disponibles para #{deporte}.")
      return
    end

    opciones = canchas.map do |c|
      [crear_boton(c['descripcion'].to_s, "cancha:#{deporte}:#{c['id']}")]
    end
    markup = crear_teclado(opciones)
    mandar_mensaje('Seleccione la cancha', reply_markup: markup)
  end

  def mostrar_dias(dias, deporte, cancha_id, offset)
    opciones = dias.map do |dia|
      [crear_boton(dia.strftime('%d-%m-%Y'), "dia:#{deporte}:#{cancha_id}:#{dia.strftime('%d-%m-%Y')}")]
    end
    opciones << [crear_boton('Mostrar más', "dias:#{deporte}:#{cancha_id}:#{offset}")]

    markup = crear_teclado(opciones)
    mandar_mensaje('Seleccione el día', reply_markup: markup)
  end

  def mostrar_dias_semana(dias_semana, deporte, cancha_id)
    opciones = dias_semana.map do |dia|
      [crear_boton(dia, "dia_semana:#{deporte}:#{cancha_id}:#{dia}")]
    end

    markup = crear_teclado(opciones)
    mandar_mensaje('Seleccione el día de la semana', reply_markup: markup)
  end

  def mostrar_horarios(horarios, dia, deporte, cancha_id)
    if horarios.empty?
      opciones = [[crear_boton('No hay horarios disponibles', 'no_disponible')]]
      markup = crear_teclado(opciones)
      mandar_mensaje('Seleccione el horario', reply_markup: markup)
      return
    end

    opciones = horarios.map do |horario|
      crear_boton(horario, "hora:#{deporte}:#{cancha_id}:#{dia}:#{horario}")
    end

    filas = opciones.each_slice(3).to_a
    markup = crear_teclado(filas)
    mandar_mensaje('Seleccione el horario', reply_markup: markup)
  end

  def mostrar_confirmacion_reserva(deporte, dia, hora, cancha_id)
    texto = "✅ ¡Reserva realizada!\nDeporte: #{deporte}\nDía: #{dia}\nHora: #{hora} \nCancha: #{cancha_id}"
    mandar_mensaje(texto)
  end

  def mostrar_error_reserva
    mandar_mensaje('❌ Turno ocupado, intente con otro horario.')
  end
end
