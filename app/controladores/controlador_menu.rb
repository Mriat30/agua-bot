# app/controladores/controlador_menu.rb
require_relative 'controlador_base'
require_relative 'controladores_reserva/controlador_crear_reservas'
require_relative 'controladores_reserva/controlador_mis_reservas'
require_relative 'controladores_reserva/controlador_cancelar_reserva'
require_relative '../vistas/vista_menu'

class ControladorMenu < ControladorBase
  include Routing

  on_response_to 'Menú' do |bot, mensaje|
    data = mensaje.data

    case data
    when 'reservar_unica'
      ControladorCrearReserva.new(bot, mensaje).iniciar_flujo

    when 'cancelar_reserva'
      ControladorCancelarReserva.new(bot, mensaje).mostrar_opciones_cancelacion

    when 'mis_reservas'
      ControladorMisReservas.new(bot, mensaje).mostrar_reservas

    when 'reservar_recurrente'
      ControladorCancelarReserva.new(bot, mensaje).mostrar_reservas_recurrentes
    end
  end

  def mostrar
    vista = VistaMenu.new(bot, message)
    vista.mostrar_menu_usuario_registrado
  end
end
