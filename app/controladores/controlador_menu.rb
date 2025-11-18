# ruby
# file: app/controladores/controlador_menu.rb
require_relative 'controlador_base'
require_relative 'controlador_reservas'
require_relative 'controlador_registracion'
require_relative '../vistas/vista_menu'

class ControladorMenu < ControladorBase
  include Routing

  # Menú principal - opción reservar o ver mis reservas
  on_response_to 'Menú' do |bot, mensaje|
    controlador = ControladorReservas.new(bot, mensaje)
    case controlador.callback_data
    when 'reservar_unica'
      controlador.mostrar_deportes
    when 'mis_reservas'
      controlador.mostrar_reservas
    when 'cancelar_reserva'
      controlador.mostrar_opciones_cancelacion
    when 'reservar_recurrente'
      controlador.mostrar_reservas_recurrentes
    end
  end

  def mostrar
    vista = VistaMenu.new(bot, message)
    vista.mostrar_menu_usuario_registrado
  end
end
