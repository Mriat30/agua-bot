require_relative 'vista_base'

class VistaMenu < VistaBase
  def mostrar_menu_usuario_registrado
    botones = [
      [crear_boton('Reservar', 'reservar')],
      [crear_boton('Mis reservas', 'mis_reservas')],
      [crear_boton('Cancelar reserva', 'cancelar_reserva')]
    ]
    markup = crear_teclado(botones)

    mandar_mensaje('Menú', reply_markup: markup)
  end
end
