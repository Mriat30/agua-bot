require_relative 'vista_base'

class VistaMenu < VistaBase
  def mostrar_menu_usuario_registrado
    botones = [
      [crear_boton('Reservar turno único', 'reservar_unica')],
      [crear_boton('Mis reservas', 'mis_reservas')],
      [crear_boton('Cancelar reserva', 'cancelar_reserva')],
      [crear_boton('Reservar turno recurrente', 'reservar_recurrente')],
      [crear_boton('Ver reputación', 'ver_reputacion')]
    ]
    markup = crear_teclado(botones)

    mandar_mensaje('Menú', reply_markup: markup)
  end
end
