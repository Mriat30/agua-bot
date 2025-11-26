require_relative 'vista_base'
require 'time'

class VistaReservas < VistaBase # rubocop:disable Metrics/ClassLength
  def mostrar_opciones_cancelacion
    opciones = [
      [crear_boton('Cancelar reserva única', 'cancelar_reserva_unica')],
      [crear_boton('Cancelar reserva recurrente', 'cancelar_reserva_recurrente')],
      [crear_boton('Cancelar reserva abierta', 'cancelar_reserva_abierta')]
    ]
    markup = crear_teclado(opciones)
    mandar_mensaje('¿Qué reserva deseas cancelar?', reply_markup: markup)
  end

  def mostrar_confirmacion_cancelacion
    mandar_mensaje('✅ Reserva cancelada con éxito')
  end

  def mostrar_confirmacion_cancelacion_recurrente
    mandar_mensaje('✅ La reserva recurrente ha sido cancelada exitosamente.')
  end

  def mostrar_confirmacion_cancelacion_abierta
    mandar_mensaje('✅ La reserva abierta ha sido cancelada exitosamente.')
  end

  def mostrar_reservas_recurrentes_cancelables(reservas)
    return mostrar_reservas_recurrentes_cancelables_vacias if reservas.nil? || reservas.empty?

    reservas = reservas.reject { |r| r.estado == 'cancelada' }

    opciones = Array(reservas).map.with_index(1) do |reserva, index|
      [crear_boton(texto_boton_detallado_para_reserva_recurrente(reserva, index), callback_data_para_reserva_recurrente(reserva))]
    end

    markup = crear_teclado(opciones)
    mandar_mensaje('Tus reservas recurrentes:', reply_markup: markup)
  end

  def mostrar_reservas_recurrentes_cancelables_vacias
    mandar_mensaje('No tenés reservas recurrentes cancelables 💤')
  end

  def mostrar_reservas_cancelables(reservas)
    return mostrar_reservas_cancelables_vacias if reservas.nil? || reservas.empty?

    opciones = Array(reservas).map.with_index(1) do |reserva, index|
      [crear_boton(texto_boton_detallado_para_reserva(reserva, index), callback_data_para_reserva(reserva))]
    end
    markup = crear_teclado(opciones)
    mandar_mensaje('Tus reservas:', reply_markup: markup)
  end

  def mostrar_reservas_cancelables_vacias
    mandar_mensaje('No tenés reservas cancelables 💤')
  end

  def mostrar_reservas_abiertas_cancelables(reservas)
    return mostrar_reservas_abiertas_cancelables_vacias if reservas.nil? || reservas.empty?

    opciones = Array(reservas).map.with_index(1) do |reserva, index|
      [crear_boton(texto_boton_detallado_para_reserva_abierta(reserva, index), callback_data_para_reserva_abierta(reserva))]
    end
    markup = crear_teclado(opciones)
    mandar_mensaje('Tus reservas:', reply_markup: markup)
  end

  def mostrar_reservas_abiertas_cancelables_vacias
    mandar_mensaje('No tenés reservas abiertas cancelables 💤')
  end

  def mostrar_error_cancelacion(mensaje)
    mandar_mensaje("❌ #{mensaje}")
  end

  private

  def texto_boton_para_reserva(reserva)
    datetime = reserva.fecha_y_hora
    fecha_formateada = datetime ? datetime.strftime('%d-%m-%Y') : 'sin fecha'
    hora_formateada = datetime ? datetime.strftime('%H:%M') : 'sin hora'

    "#{reserva.deporte} - #{reserva.cancha_id} - #{fecha_formateada} #{hora_formateada}".strip
  end

  def texto_boton_detallado_para_reserva(reserva, index)
    datetime = reserva.fecha_y_hora
    fecha = datetime ? datetime.strftime('%d/%m') : 'sin fecha'
    hora = datetime ? datetime.strftime('%H:%M') : 'sin hora'

    "#{index}. #{reserva.deporte} | #{fecha} #{hora}"
  end

  def texto_boton_detallado_para_reserva_abierta(reserva, index)
    datetime = reserva.fecha_y_hora
    fecha = datetime ? datetime.strftime('%d/%m') : 'sin fecha'
    hora = datetime ? datetime.strftime('%H:%M') : 'sin hora'

    "#{index}. 👥 #{reserva.deporte} | #{fecha} #{hora}"
  end

  def texto_boton_para_reserva_recurrente(reserva)
    "#{reserva.deporte} - #{reserva.cancha_id} - #{reserva.dia_semana} #{reserva.hora}".strip
  end

  def texto_boton_detallado_para_reserva_recurrente(reserva, index)
    dia = traducir_dia(reserva.turno.dia_semana)
    "#{index}. 🔁 #{reserva.deporte} | #{dia} #{reserva.turno.hora}"
  end

  def traducir_dia(dia_ingles)
    dias = {
      'monday' => 'Lun',
      'tuesday' => 'Mar',
      'wednesday' => 'Mié',
      'thursday' => 'Jue',
      'friday' => 'Vie',
      'saturday' => 'Sáb',
      'sunday' => 'Dom'
    }
    dias[dia_ingles.to_s.downcase] || dia_ingles
  end

  def callback_data_para_reserva(reserva)
    "cancelar_reserva:#{reserva.id}"
  end

  def callback_data_para_reserva_abierta(reserva)
    "cancelar_reserva_abierta:#{reserva.id}"
  end

  def callback_data_para_reserva_recurrente(reserva)
    "cancelar_recurrente:#{reserva.id}"
  end
end
