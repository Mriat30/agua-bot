require_relative 'vista_base'

class VistaMenu < VistaBase
  def mostrar_menu_usuario_registrado
    botones = [
      [crear_boton('Reservar', 'reservar')],
      [crear_boton('Mis reservas', 'mis_reservas')],
      [crear_boton('Cancelar reserva', 'cancelar_reserva')],
      [crear_boton('Ver reputación', 'ver_reputacion')]
    ]
    markup = crear_teclado(botones)

    mandar_mensaje('Menú', reply_markup: markup)
  end

  def mostrar_opciones_reserva
    botones = [
      [crear_boton('Único', 'reservar_unica')],
      [crear_boton('Recurrente', 'reservar_recurrente')],
      [crear_boton('Abierta', 'reservar_abierta')],
      [crear_boton('Inscribirme en reserva abierta', 'inscribirse_reserva_abierta')]
    ]
    markup = crear_teclado(botones)

    mandar_mensaje('¿Qué tipo de reserva querés hacer?', reply_markup: markup)
  end
end
