# app/controladores/controlador_crear_reserva.rb
require_relative '../controlador_base'
require_relative '../../vistas/vista_crear_reserva'
require_relative '../../casos_de_uso/reservas_caso_de_uso'
require_relative '../../casos_de_uso/sistema_deportes'
require_relative '../../parsers/reservas_callback_parser'
require 'date'

class ControladorCrearReserva < ControladorBase # rubocop:disable Metrics/ClassLength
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

    tipo_reserva = controlador.parser.tipo_reserva
    controlador.mostrar_canchas(controlador.parser.deporte, tipo_reserva)
  end

  on_response_to 'Seleccione la cancha' do |bot, mensaje|
    controlador = new(bot, mensaje)
    next unless controlador.parser.empieza_con?('cancha:')

    tipo_reserva = controlador.parser.tipo_reserva
    deporte = controlador.parser.deporte
    cancha_id = controlador.parser.cancha_id

    if tipo_reserva == 'recurrente'
      controlador.mostrar_dias_semana(deporte, cancha_id, tipo_reserva)
    else
      controlador.mostrar_dias(deporte, cancha_id, tipo_reserva)
    end
  end

  on_response_to 'Seleccione el día' do |bot, mensaje|
    controlador = new(bot, mensaje)
    next unless controlador.parser.valido?

    tipo_reserva = controlador.parser.tipo_reserva

    if controlador.parser.empieza_con?('dias:')
      controlador.mostrar_dias(
        controlador.parser.deporte,
        controlador.parser.cancha_id,
        tipo_reserva,
        offset: controlador.parser.offset + 5
      )
    elsif controlador.parser.empieza_con?('dia:')
      controlador.mostrar_horarios_opciones(
        controlador.parser.deporte,
        controlador.parser.cancha_id,
        controlador.parser.dia,
        tipo_reserva
      )
    end
  end

  on_response_to 'Seleccione el día de la semana' do |bot, mensaje|
    controlador = new(bot, mensaje)
    next unless controlador.parser.valido?
    next unless controlador.parser.empieza_con?('dia_semana:')

    tipo_reserva = controlador.parser.tipo_reserva
    controlador.mostrar_horarios_opciones_recurrente(
      controlador.parser.deporte,
      controlador.parser.cancha_id,
      controlador.parser.dia,
      tipo_reserva
    )
  end

  on_response_to 'Seleccione el horario' do |bot, mensaje|
    controlador = new(bot, mensaje)
    next unless controlador.parser.empieza_con?('hora:')

    tipo_reserva = controlador.parser.tipo_reserva
    controlador.confirmar_reserva(
      tipo_reserva,
      controlador.parser.deporte,
      controlador.parser.cancha_id,
      controlador.parser.dia,
      controlador.parser.hora
    )
  end

  def iniciar_flujo_unica
    deportes = @sistema_deporte.deportes_disponibles
    @vista.mostrar_deportes(deportes, 'unica')
  end

  def iniciar_flujo_recurrente
    deportes = @sistema_deporte.deportes_disponibles
    @vista.mostrar_deportes(deportes, 'recurrente')
  end

  def iniciar_flujo_abierta
    deportes = @sistema_deporte.deportes_disponibles
    @vista.mostrar_deportes(deportes, 'abierta')
  end

  def mostrar_canchas(deporte, tipo_reserva = 'unica')
    canchas = sistema.canchas_por_deporte(deporte)
    @vista.mostrar_canchas(canchas, deporte, tipo_reserva)
  end

  def mostrar_dias(deporte, cancha_id, tipo_reserva = 'unica', offset: 0)
    dias = generar_dias(offset)
    @vista.mostrar_dias(dias, deporte, cancha_id, offset, tipo_reserva)
  end

  def mostrar_dias_semana(deporte, cancha_id, tipo_reserva = 'recurrente')
    dias_semana = %w[Lunes Martes Miércoles Jueves Viernes Sábado Domingo]
    @vista.mostrar_dias_semana(dias_semana, deporte, cancha_id, tipo_reserva)
  end

  def mostrar_horarios_opciones(deporte, cancha_id, dia, tipo_reserva = 'unica')
    if tipo_reserva == 'abierta'
      horarios = sistema.horarios_disponibles_cancha_abierta(cancha_id, dia)
    else
      fecha = Date.strptime(dia, '%d-%m-%Y')
      horarios = sistema.horarios_disponibles_cancha(cancha_id, fecha)
    end
    @vista.mostrar_horarios(horarios, dia, deporte, cancha_id, tipo_reserva)
  end

  def mostrar_horarios_opciones_recurrente(deporte, cancha_id, dia, tipo_reserva = 'recurrente')
    horarios = sistema.horarios_disponibles_cancha_recurrente(cancha_id, dia)
    @vista.mostrar_horarios(horarios, dia, deporte, cancha_id, tipo_reserva)
  end

  def confirmar_reserva(tipo_reserva, deporte, cancha_id, dia, hora)
    resultado = registrar_segun_tipo(tipo_reserva, deporte, cancha_id, dia, hora)

    if tipo_reserva == 'abierta'
      manejar_resultado_reserva_abierta(resultado, deporte, dia, hora)
    else
      manejar_resultado_respuesta_reserva(resultado, tipo_reserva, deporte, dia, hora)
    end
  end

  def manejar_resultado_reserva_abierta(reserva_abierta, deporte, dia, hora)
    if reserva_abierta.is_a?(ReservaAbierta)
      descripcion = 'Cancha'
      @vista.mostrar_confirmacion_reserva_abierta(deporte, dia, hora, descripcion)
    else
      @vista.mostrar_error_reserva
    end
  end

  def manejar_resultado_respuesta_reserva(resultado, tipo_reserva, deporte, dia, hora)
    case resultado.status
    when :restringido
      @vista.mostrar_error_restriccion
    when :conflicto
      @vista.mostrar_error_conflicto_horario
    when :pedido_invalido
      @vista.mostrar_error_reserva
    when :ok
      descripcion = resultado.data['descripcion_cancha']

      if tipo_reserva == 'recurrente'
        @vista.mostrar_confirmacion_reserva_recurrente(deporte, dia, hora, descripcion)
      else
        @vista.mostrar_confirmacion_reserva(deporte, dia, hora, descripcion)
      end
    else
      @vista.mostrar_error_reserva
    end
  end

  def registrar_segun_tipo(tipo_reserva, deporte, cancha_id, dia, hora)
    case tipo_reserva
    when 'recurrente'
      @caso_de_uso.registrar_reserva_recurrente(user_id.to_s, deporte, dia, hora, cancha_id)
    when 'abierta'
      @caso_de_uso.registrar_reserva_abierta(user_id.to_s, deporte, dia, hora, cancha_id)
    else
      @caso_de_uso.registrar_reserva(user_id.to_s, deporte, dia, hora, cancha_id)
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
