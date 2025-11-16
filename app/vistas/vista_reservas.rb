require_relative 'vista_base'

class VistaReservas < VistaBase
  def mostrar_opciones_cancelacion
    opciones = [
      [crear_boton('Cancelar reserva única', 'cancelar_reserva_unica')]
    ]
    markup = crear_teclado(opciones)
    mandar_mensaje('¿Qué reserva deseas cancelar?', reply_markup: markup)
  end

  def mostrar_reservas_cancelables(reservas)
    opciones = Array(reservas).map do |reserva|
      texto_boton = "#{reserva['deporte']} - #{reserva['cancha']} - #{reserva['fecha']} #{reserva['hora']}"
      callback_data = "cancelar_reserva:#{reserva['id']}"
      [crear_boton(texto_boton, callback_data)]
    end

    markup = crear_teclado(opciones)
    mandar_mensaje('Tus reservas:', reply_markup: markup)
  end

  def mostrar_confirmacion_cancelacion
    mandar_mensaje('✅ Reserva cancelada con éxito')
  end

  def mostrar_error_cancelacion(mensaje)
    mandar_mensaje("❌ #{mensaje}")
  end
end
