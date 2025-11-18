# app/controladores/controlador_crear_reserva.rb
require_relative '../controlador_base'
require_relative '../../vistas/vista_crear_reserva'
require_relative '../../casos_de_uso/reservas_caso_de_uso'
require_relative '../../casos_de_uso/sistema_deportes'
require_relative '../../parsers/reservas_callback_parser'
require 'date'

class ControladorCrearReserva < ControladorBase
  include Routing

  def initialize(bot, mensaje)
    super(bot, mensaje)
    @caso_de_uso = ReservasCasoDeUso.new(conector_api_reservas)
    @sistema_deporte = SistemaDeportes.new(conector_api_deportes)
    @vista = VistaCrearReserva.new(bot, mensaje)
  end

  def vista
    @vista = VistaCrearReserva.new(@bot, @message)
  end

  on_response_to 'Seleccione el deporte' do |bot, mensaje|
    controlador = new(bot, mensaje)
    next unless controlador.parser.empieza_con?('deporte:')

    controlador.mostrar_canchas(controlador.parser.deporte)
  end

  on_response_to 'Seleccione la cancha' do |bot, mensaje|
    controlador = new(bot, mensaje)
    if controlador.parser.empieza_con?('cancha:')
      controlador.mostrar_dias(controlador.parser.deporte, controlador.parser.cancha_id) unless controlador.parser.tipo?('reservar_recurrente')
      controlador.mostrar_dias_semana(controlador.parser.deporte, controlador.parser.cancha_id)
    end
  end

  on_response_to 'Seleccione el día' do |bot, mensaje|
    controlador = new(bot, mensaje)
    next unless controlador.parser.valido?

    if controlador.parser.empieza_con?('dias:')
      controlador.mostrar_dias(controlador.parser.deporte, controlador.parser.cancha_id, offset: controlador.parser.offset + 5)
    elsif controlador.parser.empieza_con?('dia:')
      controlador.mostrar_horarios_opciones(controlador.parser.deporte, controlador.parser.cancha_id, controlador.parser.dia)
    end
  end

  on_response_to 'Seleccione el día de la semana' do |bot, mensaje|
    controlador = new(bot, mensaje)
    next unless controlador.parser.valido?

    controlador.mostrar_horarios_opciones_recurrente(controlador.parser.deporte, controlador.parser.cancha_id, controlador.parser.dia) if controlador.parser.empieza_con?('dia_semana:')
  end

  on_response_to 'Seleccione el horario' do |bot, mensaje|
    controlador = new(bot, mensaje)
    next unless controlador.parser.empieza_con?('hora:')

    controlador.confirmar_reserva(
      controlador.parser.deporte,
      controlador.parser.cancha_id,
      controlador.parser.dia,
      controlador.parser.hora
    )
  end

  def iniciar_flujo_unica
    deportes = @sistema_deporte.deportes_disponibles
    @vista.mostrar_deportes(deportes)
  end

  def iniciar_flujo_recurrente
    deportes = @sistema_deporte.deportes_disponibles
    @vista.mostrar_deportes(deportes)
  end

  def mostrar_canchas(deporte)
    canchas = sistema.canchas_por_deporte(deporte)
    @vista.mostrar_canchas(canchas, deporte)
  end

  def mostrar_dias(deporte, cancha_id, offset: 0)
    dias = generar_dias(offset)
    @vista.mostrar_dias(dias, deporte, cancha_id, offset)
  end

  def mostrar_dias_semana(deporte, cancha_id)
    dias_semana = %w[Lunes Martes Miércoles Jueves Viernes Sábado Domingo]
    @vista.mostrar_dias_semana(dias_semana, deporte, cancha_id)
  end

  def mostrar_horarios_opciones(deporte, cancha_id, dia)
    fecha = Date.strptime(dia, '%d-%m-%Y')
    horarios = sistema.horarios_disponibles_cancha(cancha_id, fecha)
    @vista.mostrar_horarios(horarios, dia, deporte, cancha_id)
  end

  def mostrar_horarios_opciones_recurrente(deporte, cancha_id, dia)
    horarios = sistema.horarios_disponibles_cancha_recurrente(cancha_id, dia)
    @vista.mostrar_horarios(horarios, dia, deporte, cancha_id)
  end

  def confirmar_reserva(deporte, cancha_id, dia, hora)
    exito = @caso_de_uso.registrar_reserva(user_id.to_s, deporte, dia, hora, cancha_id)

    if exito
      @vista.mostrar_confirmacion_reserva(deporte, dia, hora, cancha_id)
    else
      @vista.mostrar_error_reserva
    end
  end

  def parser
    @parser ||= ReservasCallbackParser.new(callback_data)
  end

  private

  def generar_dias(offset)
    hoy = Date.today
    (0...5).map { |i| hoy + (i + offset) }
  end
end
