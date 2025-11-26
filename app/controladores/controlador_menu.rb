require_relative 'controlador_base'
require_relative 'controladores_reserva/controlador_crear_reservas'
require_relative 'controladores_reserva/controlador_mis_reservas'
require_relative 'controladores_reserva/controlador_cancelar_reserva'
require_relative 'controladores_reserva/controlador_reservas_abiertas'
require_relative 'controlador_reputacion'
require_relative '../vistas/vista_menu'

class ControladorMenu < ControladorBase
  include Routing

  on_response_to 'Menú' do |bot, mensaje|
    data = mensaje.data

    case data
    when 'reservar'
      VistaMenu.new(bot, mensaje).mostrar_opciones_reserva

    when 'cancelar_reserva'
      ControladorCancelarReserva.new(bot, mensaje).mostrar_opciones_cancelacion

    when 'mis_reservas'
      ControladorMisReservas.new(bot, mensaje).mostrar_reservas

    when 'ver_reputacion'
      ControladorReputacion.new(bot, mensaje).mostrar_reputacion
    end
  end

  on_response_to '¿Qué tipo de reserva querés hacer?' do |bot, mensaje|
    data = mensaje.data

    case data
    when 'reservar_unica'
      ControladorCrearReserva.new(bot, mensaje).iniciar_flujo_unica

    when 'reservar_recurrente'
      ControladorCrearReserva.new(bot, mensaje).iniciar_flujo_recurrente

    when 'reservar_abierta'
      ControladorCrearReserva.new(bot, mensaje).iniciar_flujo_abierta

    when 'inscribirse_reserva_abierta'
      ControladorReservasAbiertas.new(bot, mensaje).iniciar_flujo_inscripcion
    end
  end

  on_response_to '¿Qué tipo de reservas querés ver?' do |bot, mensaje|
    data = mensaje.data

    case data
    when 'mis_reservas_unicas'
      ControladorMisReservas.new(bot, mensaje).mostrar_reservas_unicas

    when 'mis_reservas_recurrentes'
      ControladorMisReservas.new(bot, mensaje).mostrar_reservas_recurrentes
    when 'mis_reservas_abiertas'
      ControladorMisReservas.new(bot, mensaje).mostrar_reservas_abiertas
    end
  end

  on_response_to 'ver_reputacion' do |bot, mensaje|
    ControladorReputacion.new(bot, mensaje).mostrar_reputacion
  end

  def mostrar
    vista = VistaMenu.new(bot, message)
    vista.mostrar_menu_usuario_registrado
  end
end
