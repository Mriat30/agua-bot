require_relative '../controlador_base'
require_relative '../../vistas/vista_cancelar_reserva'
require_relative '../../casos_de_uso/reservas_caso_de_uso'
require_relative '../../parsers/reservas_callback_parser'

class ControladorCancelarReserva < ControladorBase
  include Routing

  def initialize(bot, mensaje)
    super(bot, mensaje)
    @caso_de_uso = ReservasCasoDeUso.new(conector_api_reservas)
    @vista = VistaReservas.new(bot, mensaje)
  end

  def vista
    @vista = VistaReservas.new(@bot, @message)
  end

  on_response_to '¿Qué reserva deseas cancelar?' do |bot, mensaje|
    controlador = new(bot, mensaje)
    controlador.mostrar_reservas_cancelables if controlador.parser.tipo?('cancelar_reserva_unica')
    controlador.mostrar_reservas_recurrentes_cancelables if controlador.parser.tipo?('cancelar_reserva_recurrente')
    controlador.mostrar_reservas_abiertas_cancelables if controlador.parser.tipo?('cancelar_reserva_abierta')
  end

  on_response_to 'Tus reservas:' do |bot, mensaje|
    controlador = new(bot, mensaje)
    if controlador.parser.empieza_con?('cancelar_reserva:')
      controlador.cancelar_reserva(controlador.parser.reserva_id)
    elsif controlador.parser.empieza_con?('cancelar_reserva_abierta:')
      controlador.cancelar_reserva_abierta(controlador.parser.reserva_id)
    end
  end

  on_response_to 'Tus reservas recurrentes:' do |bot, mensaje|
    controlador = new(bot, mensaje)
    next unless controlador.parser.empieza_con?('cancelar_recurrente:')

    controlador.cancelar_reserva_recurrente(controlador.parser.reserva_id)
  end

  def mostrar_reservas_recurrentes_cancelables
    reservas = @caso_de_uso.obtener_reservas_recurrentes_cancelables_por_usuario(user_id.to_s)
    @vista.mostrar_reservas_recurrentes_cancelables(reservas)
  end

  def cancelar_reserva_recurrente(reserva_recurrente_id)
    @caso_de_uso.cancelar_reserva_recurrente(reserva_recurrente_id, user_id.to_s)
    @vista.mostrar_confirmacion_cancelacion_recurrente
  rescue Reserva::ReservaNoCancelableError
    @vista.mostrar_error_cancelacion('Esta reserva recurrente no puede ser cancelada. Por favor intente con otra')
  end

  def mostrar_opciones_cancelacion
    vista.mostrar_opciones_cancelacion
  end

  def mostrar_reservas_cancelables
    reservas = @caso_de_uso.obtener_reservas_cancelables_por_usuario(user_id.to_s)
    vista.mostrar_reservas_cancelables(reservas)
  end

  def cancelar_reserva(reserva_id)
    @caso_de_uso.cancelar_reserva(reserva_id, user_id.to_s)
    vista.mostrar_confirmacion_cancelacion
  rescue Reserva::ReservaNoCancelableError
    @vista.mostrar_error_cancelacion('Esta reserva no puede ser cancelada. Por favor intente con otra')
  end

  def mostrar_reservas_abiertas_cancelables
    reservas = @caso_de_uso.obtener_reservas_abiertas_cancelables_por_usuario(user_id.to_s)
    @vista.mostrar_reservas_abiertas_cancelables(reservas)
  end

  def cancelar_reserva_abierta(reserva_id)
    @caso_de_uso.cancelar_reserva_abierta(reserva_id, user_id.to_s)
    @vista.mostrar_confirmacion_cancelacion_abierta
  rescue Reserva::ReservaNoCancelableError
    @vista.mostrar_error_cancelacion('Esta reserva abierta no puede ser cancelada. Por favor intente con otra')
  end

  def parser
    @parser ||= ReservasCallbackParser.new(callback_data)
  end
end
