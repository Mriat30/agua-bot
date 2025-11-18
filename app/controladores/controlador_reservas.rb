# app/controladores/controlador_reservas.rb
require_relative 'controlador_base'
require_relative '../vistas/vista_reservas'
require_relative '../casos_de_uso/reservas_caso_de_uso'
require_relative '../parsers/reservas_callback_parser'

class ControladorReservas < ControladorBase
  include Routing

  def initialize(bot, mensaje)
    super(bot, mensaje)
    @caso_de_uso = ReservasCasoDeUso.new(ConectorApiReservas.new(@api_url, @logger))
    @vista = VistaReservas.new(bot, mensaje)
  end

  on_response_to '¿Qué reserva deseas cancelar?' do |bot, mensaje|
    controlador = new(bot, mensaje)
    next unless controlador.parser.tipo?('cancelar_reserva_unica')

    controlador.mostrar_reservas_cancelables
  end

  on_response_to 'Tus reservas:' do |bot, mensaje|
    controlador = new(bot, mensaje)
    next unless controlador.parser.empieza_con?('cancelar_reserva:')

    controlador.cancelar_reserva(controlador.parser.reserva_id)
  end

  def mostrar_opciones_cancelacion
    @vista.mostrar_opciones_cancelacion
  end

  def mostrar_reservas_cancelables
    reservas = @caso_de_uso.obtener_reservas_cancelables_por_usuario(user_id.to_s)
    @vista.mostrar_reservas_cancelables(reservas)
  end

  def cancelar_reserva(reserva_id)
    @caso_de_uso.cancelar_reserva(reserva_id, user_id.to_s)
    @vista.mostrar_confirmacion_cancelacion
  rescue Reserva::ReservaNoCancelableError
    @vista.mostrar_error_cancelacion('Esta reserva no puede ser cancelada. Por favor intente con otra')
  end

  def mostrar_reservas
    reservas = @caso_de_uso.obtener_reservas_usuario(user_id.to_s)
    @vista.mostrar_reservas(reservas)
  end

  def parser
    @parser ||= ReservasCallbackParser.new(callback_data)
  end
end
