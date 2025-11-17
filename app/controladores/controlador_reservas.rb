# app/controladores/controlador_reservas.rb
require_relative 'controlador_base'
require_relative '../casos_de_uso/reservas_caso_de_uso'
require_relative '../vistas/vista_reservas'
require_relative '../../lib/conector_api'
require 'date'

# rubocop:disable Metrics/ClassLength
class ControladorReservas < ControladorBase
  include Routing

  def initialize(bot, mensaje)
    super(bot, mensaje)
    @caso_de_uso = ReservasCasoDeUso.new(ConectorApi.new(ENV['API_URL'], @logger))
  end

  def vista
    @vista ||= VistaReservas.new(@bot, @message)
  end

  # Selección de deporte
  on_response_to 'Seleccione el deporte' do |bot, mensaje|
    controlador = new(bot, mensaje)
    datos = controlador.callback_data
    next unless datos&.start_with?('deporte:')

    deporte = datos.split(':', 2).last
    controlador.mostrar_canchas(deporte)
  end

  # Selección de cancha
  on_response_to 'Seleccione la cancha' do |bot, mensaje|
    controlador = new(bot, mensaje)
    datos = controlador.callback_data
    next unless datos&.start_with?('cancha:')

    _, deporte, cancha_id = datos.split(':', 3)

    controlador.mostrar_dias(deporte, cancha_id, offset: 0)
  end

  # Selección de día
  on_response_to 'Seleccione el día' do |bot, mensaje|
    controlador = new(bot, mensaje)
    datos = controlador.callback_data
    next unless datos

    if datos.start_with?('dias:')
      _, deporte, cancha_id, offset_str = datos.split(':', 4)
      controlador.mostrar_dias(deporte, cancha_id, offset: offset_str.to_i + 5)
    elsif datos.start_with?('dia:')
      _, deporte, cancha_id, dia = datos.split(':', 4)
      controlador.mostrar_horarios_opciones(deporte, cancha_id, dia)
    end
  end

  # Selección de horario
  on_response_to 'Seleccione el horario' do |bot, mensaje|
    controlador = new(bot, mensaje)
    datos = controlador.callback_data
    next unless datos&.start_with?('hora:')

    _, deporte, cancha_id, dia, hora_part, minuto_part = datos.split(':', 6)
    hora = "#{hora_part}:#{minuto_part}"

    controlador.confirmar_reserva(deporte, cancha_id, dia, hora, cancha_id)
  end

  # Cuando selecciona cancelar una reserva única
  on_response_to '¿Qué reserva deseas cancelar?' do |bot, mensaje|
    controlador = new(bot, mensaje)
    datos = controlador.callback_data
    next unless datos == 'cancelar_reserva_unica'

    controlador.mostrar_reservas_cancelables
  end

  # Cuando selecciona la reserva específica a cancelar
  on_response_to 'Tus reservas:' do |bot, mensaje|
    controlador = new(bot, mensaje)
    datos = controlador.callback_data
    next unless datos&.start_with?('cancelar_reserva:')

    reserva_id = datos.split(':', 2).last
    controlador.cancelar_reserva(reserva_id)
  end

  def mostrar_deportes
    deportes = sistema.deportes_disponibles
    vista.mostrar_deportes(deportes)
  end

  def mostrar_dias(deporte, cancha_id, offset: 0)
    dias = generar_dias(offset)
    vista.mostrar_dias(dias, deporte, cancha_id, offset)
  end

  def mostrar_horarios_opciones(deporte, cancha_id, dia)
    fecha = Date.strptime(dia, '%d-%m-%Y')
    horarios = sistema.horarios_disponibles_cancha(cancha_id, fecha)
    vista.mostrar_horarios(horarios, dia, deporte, cancha_id)
  end

  def confirmar_reserva(deporte, _cancha_id, dia, hora, cancha_id)
    reserva_exitosa = @caso_de_uso.registrar_reserva(user_id.to_s, deporte, dia, hora, cancha_id)

    if reserva_exitosa
      vista.mostrar_confirmacion_reserva(deporte, dia, hora, cancha_id)
    else
      vista.mostrar_error_reserva
    end
  end

  def mostrar_reservas
    reservas = @caso_de_uso.obtener_reservas_usuario(user_id.to_s)
    vista.mostrar_reservas(reservas)
  end

  def mostrar_canchas(deporte)
    canchas = sistema.canchas_por_deporte(deporte)
    vista.mostrar_canchas(canchas, deporte)
  end

  def mostrar_opciones_cancelacion
    vista.mostrar_opciones_cancelacion
  end

  def mostrar_reservas_cancelables
    reservas = @caso_de_uso.obtener_reservas_usuario(user_id.to_s)
    vista.mostrar_reservas_cancelables(reservas)
  end

  def cancelar_reserva(reserva_id)
    @caso_de_uso.cancelar_reserva(reserva_id, user_id.to_s)
    vista.mostrar_confirmacion_cancelacion
  rescue Reserva::ReservaNoCancelableError
    vista.mostrar_error_cancelacion('Esta reserva no puede ser cancelada. Por favor intente con otra')
  end

  private

  def generar_dias(offset)
    hoy = Date.today
    (0...5).map { |i| hoy + (i + offset) }
  end
end
# rubocop:enable Metrics/ClassLength
