require_relative '../controlador_base'
require_relative '../../vistas/vista_reservas_abiertas'
require_relative '../../casos_de_uso/reservas_caso_de_uso'
require_relative '../../casos_de_uso/sistema_deportes'
require_relative '../../parsers/reservas_abiertas_callback_parser'
require_relative '../../servicios/servicio_notificacion'
require 'date'

class ControladorReservasAbiertas < ControladorBase # rubocop:disable Metrics/ClassLength
  include Routing

  def initialize(bot, mensaje)
    super(bot, mensaje)
    servicio_notificacion = ServicioNotificacion.new(bot)
    @caso_de_uso = ReservasCasoDeUso.new(conector_api_reservas, servicio_notificacion)
    @sistema_deporte = SistemaDeportes.new(conector_api_deportes)
    @vista = VistaReservasAbiertas.new(bot, mensaje)
  end

  def vista
    @vista = VistaReservasAbiertas.new(@bot, @message)
  end

  on_response_to 'Seleccione el deporte para inscribirse' do |bot, mensaje|
    controlador = new(bot, mensaje)
    next unless controlador.parser.empieza_con?('inscripcion_deporte:')

    controlador.mostrar_canchas_para_inscripcion(controlador.parser.deporte)
  end

  on_response_to 'Seleccione la cancha para inscribirse' do |bot, mensaje|
    controlador = new(bot, mensaje)
    next unless controlador.parser.empieza_con?('inscripcion_cancha:')

    deporte = controlador.parser.deporte
    cancha_id = controlador.parser.cancha_id

    controlador.mostrar_dias_para_inscripcion(deporte, cancha_id)
  end

  on_response_to 'Seleccione el día para inscribirse' do |bot, mensaje|
    controlador = new(bot, mensaje)
    next unless controlador.parser.valido?

    if controlador.parser.empieza_con?('inscripcion_dias:')
      controlador.mostrar_dias_para_inscripcion(
        controlador.parser.deporte,
        controlador.parser.cancha_id,
        offset: controlador.parser.offset + 5
      )
    elsif controlador.parser.empieza_con?('inscripcion_dia:')
      controlador.mostrar_reservas_abiertas_disponibles(
        controlador.parser.deporte,
        controlador.parser.cancha_id,
        controlador.parser.dia
      )
    end
  end

  on_response_to 'Seleccione la reserva abierta' do |bot, mensaje|
    controlador = new(bot, mensaje)
    next unless controlador.parser.empieza_con?('inscribir_reserva:')

    controlador.inscribir_en_reserva_abierta(
      controlador.parser.reserva_id,
      controlador.parser.cancha_id,
      controlador.parser.fecha,
      controlador.parser.hora
    )
  end

  def iniciar_flujo_inscripcion
    deportes = @sistema_deporte.deportes_disponibles
    puts "Deportes disponibles para inscripcion: #{deportes.map(&:nombre).join(', ')}"
    @vista.mostrar_deportes_para_inscripcion(deportes)
  end

  def mostrar_canchas_para_inscripcion(deporte)
    canchas = sistema.canchas_por_deporte(deporte)
    @vista.mostrar_canchas_para_inscripcion(canchas, deporte)
  end

  def mostrar_dias_para_inscripcion(deporte, cancha_id, offset: 0)
    dias = generar_dias(offset)
    @vista.mostrar_dias_para_inscripcion(dias, deporte, cancha_id, offset)
  end

  def mostrar_reservas_abiertas_disponibles(deporte, cancha_id, dia)
    reservas_abiertas = @caso_de_uso.obtener_reservas_abiertas_en_cancha_y_fecha(cancha_id, dia)

    if reservas_abiertas.empty?
      @vista.mostrar_sin_reservas_abiertas
    else
      @vista.mostrar_reservas_abiertas_disponibles(reservas_abiertas, deporte, cancha_id, dia)
    end
  end

  def inscribir_en_reserva_abierta(reserva_id, cancha_id, fecha, hora)
    resultado = @caso_de_uso.inscribirse_en_reserva_abierta(
      user_id.to_s,
      reserva_id,
      cancha_id,
      fecha,
      hora
    )

    if resultado.is_a?(ReservaAbierta)
      @vista.mostrar_inscripcion_exitosa(resultado.dia, resultado.hora)
      return
    end

    case resultado.status
    when :ok
      @vista.mostrar_inscripcion_exitosa(fecha, hora)
    when :ya_inscripto
      @vista.mostrar_error_ya_inscripto
    when :turno_lleno
      @vista.mostrar_error_turno_lleno
    when :reserva_inexistente
      @vista.mostrar_error_reserva_inexistente
    else
      @vista.mostrar_error_inscripcion
    end
  end

  def parser
    @parser ||= ReservasAbiertasCallbackParser.new(callback_data)
  end

  private

  def generar_dias(offset)
    hoy = Date.today
    (0...5).map { |i| hoy + (i + offset) }
  end
end
