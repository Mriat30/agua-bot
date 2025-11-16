require_relative 'vista_base'

class VistaMenu < VistaBase
  def mostrar_menu_usuario_registrado
    keyboard = [
      [crear_boton('Reservar', 'reservar')],
      [crear_boton('Mis reservas', 'mis_reservas')],
      [crear_boton('Cancelar reserva', 'cancelar_reserva')]
    ]
    markup = crear_teclado(keyboard)

    mandar_mensaje('Menú', reply_markup: markup)
  end
end
