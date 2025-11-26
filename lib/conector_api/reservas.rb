require 'json'
require 'ostruct'
require 'date'
require 'faraday'
require_relative '../../app/modelos/reserva'
require_relative '../../app/modelos/reserva_recurrente'
require_relative '../../app/modelos/reserva_abierta'
require_relative '../../app/modelos/cancha'
require_relative '../../app/modelos/turno'
require_relative '../../app/modelos/usuario'

class ConectorApiReservas # rubocop:disable Metrics/ClassLength
  SUCCESS = :ok
  RESTRICTED = :restringido
  ALREADY_REGISTERED = :ya_inscripto
  CONFLICT = :conflicto
  BAD_REQUEST = :pedido_invalido

  RespuestaReserva = Struct.new(:status, :data)

  def initialize(api_url, logger)
    @api_url = api_url
    @logger = logger
  end

  def reservas_usuario(username, cancelable: false)
    url = construir_url_reservas(username, cancelable)
    @logger&.debug log_message_reservas(username, cancelable, 'debug')
    respuesta = hacer_request_reservas(url)
    if respuesta.status == 200
      parsear_respuesta_reservas(respuesta, username, cancelable)
    else
      []
    end
  rescue StandardError => e
    @logger&.error log_message_reservas(username, cancelable, 'error', e.message)
    []
  end

  def reservas_cancelables_por_usuario(username)
    @logger&.debug "Obteniendo reservas cancelables para usuario #{username}"
    reservas_data = reservas_usuario(username, cancelable: true)
    reservas = Array(reservas_data).map do |reserva_data|
      construir_reserva(reserva_data)
    end
    @logger&.info "Se obtuvieron #{reservas.size} reservas cancelables para usuario #{username}"
    reservas
  end

  def reservas_recurrentes_cancelables_por_usuario(username)
    @logger&.debug "Obteniendo reservas recurrentes cancelables para usuario #{username}"

    url_base = "#{@api_url}/usuarios/#{username}/reservas"
    params = {
      'recurrente' => 'true',
      'cancelable' => 'false'
    }

    url = construir_url_con_parametros(url_base, params)

    respuesta = hacer_request_reservas(url)

    if respuesta.status == 200
      JSON.parse(respuesta.body).map do |reserva_data|
        construir_reserva_recurrente(reserva_data)
      end
    else
      @logger&.error "Error al obtener reservas recurrentes cancelables. Status: #{respuesta.status}"
      []
    end
  end

  def construir_reserva_recurrente(reserva_data)
    ReservaRecurrente.new(
      reserva_data['id'],
      Usuario.new(reserva_data['usuario'] || reserva_data['username']),
      Cancha.new(reserva_data['cancha_id'] || reserva_data['cancha'], reserva_data['descripcion_cancha'], reserva_data['deporte']),
      Turno.new(reserva_data['hora'], reserva_data['dia_semana']),
      reserva_data['estado'] || 'activa'
    )
  end

  def construir_reserva(reserva_data)
    @logger&.debug "Construyendo reserva con datos: #{reserva_data.inspect}"
    fecha_y_hora = parsear_fecha(extraer_fecha_str(reserva_data), reserva_data)
    cancha = Cancha.new(reserva_data['cancha_id'] || reserva_data['cancha'], reserva_data['descripcion_cancha'], reserva_data['deporte'])
    usuario = Usuario.new(reserva_data['usuario'] || reserva_data['username'])

    Reserva.new(
      reserva_data['id'],
      usuario,
      fecha_y_hora,
      reserva_data['estado'],
      cancha
    )
  end

  def registrar_reserva(username, deporte, fecha, horario, cancha)
    @logger&.info "Registrando reserva: usuario=#{username}, deporte=#{deporte}, fecha=#{fecha}, hora=#{horario}, cancha=#{cancha}"
    respuesta = enviar_solicitud_reserva(username, deporte, fecha, horario, cancha)
    procesar_respuesta_reserva(respuesta, true)
  rescue Faraday::Error => e
    @logger&.error "Error de conexión al registrar reserva: #{e.message}"
    raise StandardError
  end

  def cancelar_reserva(reserva_id, username)
    @logger&.info "Cancelando reserva #{reserva_id} para usuario #{username}"
    respuesta = enviar_solicitud_cancelacion(reserva_id, username, recurrente: false)
    procesar_respuesta_cancelacion(respuesta, reserva_id)
  rescue Faraday::Error => e
    @logger&.error "Error de conexión al cancelar reserva #{reserva_id}: #{e.message}"
    false
  end

  def cancelar_reserva_recurrente(reserva_recurrente_id, username)
    @logger&.info "Cancelando reserva recurrente #{reserva_recurrente_id} para usuario #{username}"
    respuesta = enviar_solicitud_cancelacion_recurrente(reserva_recurrente_id, username)
    respuesta.status == 200
  end

  def registrar_reserva_recurrente(username, deporte, dia_semana, hora, cancha_id)
    @logger&.info "Registrando reserva recurrente: usuario=#{username}, deporte=#{deporte}, dia=#{dia_semana}, hora=#{hora}, cancha=#{cancha_id}"
    respuesta = enviar_solicitud_reserva_recurrente(username, deporte, dia_semana, hora, cancha_id)
    procesar_respuesta_reserva(respuesta, false)
  rescue Faraday::Error => e
    @logger&.error "Error de conexión al registrar reserva recurrente: #{e.message}"
    raise StandardError
  end

  def reservas_recurrentes_usuario(username)
    url = "#{@api_url}/usuarios/#{username}/reservas?recurrente=true&cancelable=false"
    respuesta = hacer_request_reservas(url)
    puts "Respuesta reservas recurrentes usuario: #{respuesta.status} - #{respuesta.body}"
    @logger&.info "respuesta reservas recurrentes usuario: #{respuesta.status} - #{respuesta.body}"

    if respuesta.status == 200
      datos = JSON.parse(respuesta.body)
      Array(datos).map { |reserva| construir_reserva_recurrente(reserva) }
    else
      []
    end
  end

  def reservas_abiertas_usuario(username)
    url = "#{@api_url}/usuarios/#{username}/reservas?abierta=true"
    respuesta = hacer_request_reservas(url)
    puts "Respuesta reservas abiertas usuario: #{respuesta.status} - #{respuesta.body}"
    @logger&.info "respuesta reservas abiertas usuario: #{respuesta.status} - #{respuesta.body}"

    if respuesta.status == 200
      datos = JSON.parse(respuesta.body)
      Array(datos).map { |reserva| construir_reserva(reserva) }
    else
      []
    end
  end

  def registrar_reserva_abierta(username, deporte, fecha, horario, cancha)
    @logger&.info "Registrando reserva abierta: usuario=#{username}, deporte=#{deporte}, fecha=#{fecha}, hora=#{horario}, cancha=#{cancha}"
    respuesta = enviar_solicitud_reserva_abierta(username, deporte, fecha, horario, cancha)

    if respuesta.status == 201
      data = JSON.parse(respuesta.body)
      puts "Respuesta reserva exitosa: #{respuesta.body}"
      reserva = construir_reserva_abierta(data)
      puts "Reserva abierta construida: #{reserva.inspect}"
      reserva
    end
  rescue Faraday::Error => e
    @logger&.error "Error de conexión al registrar reserva abierta: #{e.message}"
    raise StandardError
  end

  def obtener_reservas_abiertas_en_cancha_y_fecha(cancha_id, fecha)
    url = "#{@api_url}/reservas/abiertas?cancha_id=#{cancha_id}&fecha=#{fecha}"
    respuesta = hacer_request_reservas(url)
    return [] unless respuesta.status == 200

    datos = JSON.parse(respuesta.body)

    # devuelve: { "horarios_disponibles": [{ "hora": "16:00", "reserva_id": 123 }] }
    if datos.is_a?(Hash) && datos.key?('horarios_disponibles')
      return datos['horarios_disponibles'].map do |item|
        {
          'id' => item['reserva_id'],
          'hora' => item['hora'],
          'cancha_id' => cancha_id,
          'fecha' => fecha
        }
      end
    end

    # Si es un array, asumimos que el backend envió reservas completas
    return datos.map { |reserva_data| construir_reserva(reserva_data) } if datos.is_a?(Array)

    []
  end

  def cancelar_reserva_abierta(reserva_id, username)
    body = { username: }
    respuesta = Faraday.patch("#{@api_url}/reservas/abiertas/#{reserva_id}") do |req|
      req.headers['Content-Type'] = 'application/json'
      req.headers['X-API-KEY'] = ENV['AGUA_API_KEY']
      req.body = body.to_json
    end
    respuesta.status == 200
  end

  def reservas_abiertas_cancelables_por_usuario(username)
    @logger&.debug "Obteniendo reservas abiertas cancelables para usuario #{username}"
    url_base = "#{@api_url}/usuarios/#{username}/reservas"
    params = {
      'abierta' => 'true',
      'cancelable' => 'true'
    }

    url = construir_url_con_parametros(url_base, params)
    respuesta = hacer_request_reservas(url)

    if respuesta.status == 200
      datos = JSON.parse(respuesta.body)
      Array(datos).map { |reserva_data| construir_reserva(reserva_data) }
    else
      @logger&.error "Error al obtener reservas abiertas cancelables. Status: #{respuesta.status}"
      []
    end
  end

  # TODO: refactorizar este método para mejorar su complejidad
  def inscribirse_en_reserva_abierta(username, reserva_id, cancha_id, fecha, hora) # rubocop:disable Metrics/AbcSize, Metrics/CyclomaticComplexity, Metrics/PerceivedComplexity
    respuesta = enviar_solicitud_inscripcion_reserva_abierta(username, reserva_id, fecha, hora, cancha_id)
    case respuesta.status
    when 200, 201
      data = JSON.parse(respuesta.body)
      construir_reserva_abierta(data)
    when 409
      body = begin
        JSON.parse(respuesta.body)
      rescue StandardError
        {}
      end
      if body['error']&.include?('Ya estás inscrito')
        RespuestaReserva.new(:ya_inscripto, nil)
      elsif body['error']&.include?('llena') || body['error']&.include?('completa')
        RespuestaReserva.new(:turno_lleno, nil)
      else
        RespuestaReserva.new(:conflicto, nil)
      end
    when 404
      RespuestaReserva.new(:reserva_inexistente, nil)
    when 400
      RespuestaReserva.new(:pedido_invalido, nil)
    when 403
      RespuestaReserva.new(:restringido, nil)
    else
      @logger&.error("Error inscribiendo en reserva abierta: #{respuesta.status} - #{respuesta.body}")
      RespuestaReserva.new(:error, nil)
    end
  rescue StandardError
    RespuestaReserva.new(:error, nil)
  end

  private

  def construir_reserva_abierta(data)
    fecha, hora = extraer_fecha_hora(data)
    ReservaAbierta.new(
      id: data['id'] || data['reserva_id'],
      cancha: data['cancha_id'] || data['cancha'],
      dia: fecha,
      hora:,
      deporte: data['deporte'],
      usuarios_inscriptos: data['usuarios_inscriptos'] || [],
      descripcion_cancha: data['descripcion_cancha'],
      completa: data['completa'] || false
    )
  end

  def extraer_fecha_hora(data)
    fecha_hora_str = data['fecha_hora'] || data['fecha_y_hora']
    if fecha_hora_str
      partes = fecha_hora_str.split(' ')
      [partes.first, partes.last]
    else
      [data['fecha'], data['hora']]
    end
  end

  def construir_url_con_parametros(base_url, parametros)
    return base_url if parametros.empty?

    query_string = parametros.map { |k, v| "#{k}=#{v}" }.join('&')
    "#{base_url}?#{query_string}"
  end

  def construir_url_reservas(username, cancelable)
    url = "#{@api_url}/usuarios/#{username}/reservas"
    url += '?cancelable=true' if cancelable
    url
  end

  def log_message_reservas(username, cancelable, level, error_msg = nil)
    base = "reservas#{cancelable ? ' cancelables' : ''} para usuario #{username}"
    case level
    when 'debug'
      "Obteniendo #{base}"
    when 'info'
      "Se obtuvieron X #{base}" # Placeholder, se reemplaza en parsear
    when 'error'
      "Error al obtener #{base}: #{error_msg}"
    end
  end

  def hacer_request_reservas(url)
    Faraday.get(url) do |req|
      req.headers['Content-Type'] = 'application/json'
      req.headers['X-API-KEY'] = ENV['AGUA_API_KEY']
      req.headers['cid'] = Thread.current[:cid] if Thread.current[:cid]
    end
  end

  def parsear_respuesta_reservas(respuesta, username, tipo)
    parseado = JSON.parse(respuesta.body)
    reservas = Array(parseado)
    @logger&.info log_message_reservas(username, tipo, 'info').sub('X', reservas.size.to_s)
    reservas
  end

  def extraer_fecha_str(reserva_data)
    return nil unless reserva_data.is_a?(Hash)

    reserva_data['fecha_hora'] ||
      reserva_data['fecha_y_hora'] ||
      (reserva_data['fecha'] && reserva_data['hora'] ? "#{reserva_data['fecha']} #{reserva_data['hora']}" : nil)
  end

  def parsear_fecha(fecha_str, reserva_data)
    return nil unless fecha_str

    Time.parse(fecha_str.to_s)
  rescue ArgumentError, TypeError
    @logger&.warn "No se pudo parsear fecha '#{fecha_str}' para reserva #{reserva_data['id']}. Datos: #{reserva_data.inspect}"
    nil
  end

  def enviar_solicitud_reserva(username, deporte, fecha, horario, cancha)
    body = { 'tipo' => 'unica', 'cancha_id' => cancha, 'username' => username, 'deporte' => deporte, 'fecha' => fecha, 'hora' => horario }
    Faraday.post("#{@api_url}/reservas") do |req|
      req.headers['Content-Type'] = 'application/json'
      req.headers['X-API-KEY'] = ENV['AGUA_API_KEY']
      req.body = body.to_json
    end
  end

  def procesar_respuesta_reserva(respuesta, unica)
    status = respuesta.status

    resultado = mapear_resultado_reserva(status)

    interpretar_resultado_reserva(resultado, respuesta, unica)
  end

  def mapear_resultado_reserva(status)
    {
      201 => :ok,
      400 => :conflicto,
      403 => :restringido,
      409 => :pedido_invalido
    }[status]
  end

  def interpretar_resultado_reserva(resultado, respuesta, unica)
    case resultado
    when :ok
      manejar_exito_reserva(respuesta, unica)
    when :conflicto, :restringido, :pedido_invalido
      manejar_error_reserva(resultado)
    else
      manejar_error_desconocido(resultado)
    end
  end

  def manejar_exito_reserva(respuesta, unica)
    @logger&.info 'Reserva registrada exitosamente'
    puts "Respuesta reserva exitosa: #{respuesta.body}"
    data = JSON.parse(respuesta.body)
    unica ? construir_reserva(data) : data
    RespuestaReserva.new(status: :ok, data:)
  end

  def manejar_error_reserva(resultado)
    case resultado
    when :conflicto
      @logger&.warn 'Solicitud inválida: conflicto'
    when :restringido
      @logger&.warn 'Usuario restringido'
    when :pedido_invalido
      @logger&.warn 'Pedido inválido: turno ocupado'
    end

    RespuestaReserva.new(status: resultado)
  end

  def manejar_error_desconocido(resultado)
    @logger&.error "Resultado inesperado al registrar reserva: #{resultado}"
    raise StandardError
  end

  def enviar_solicitud_cancelacion(reserva_id, username, recurrente: false)
    url = "#{@api_url}/reservas/#{reserva_id}"
    url += '?recurrente=true' if recurrente

    Faraday.patch(url) do |req|
      req.headers['Content-Type'] = 'application/json'
      req.headers['X-API-KEY'] = ENV['AGUA_API_KEY']
      req.body = { username:, estado: 'cancelada' }.to_json
    end
  end

  def enviar_solicitud_cancelacion_recurrente(reserva_id, username)
    url = "#{@api_url}/reservas/recurrentes/#{reserva_id}"

    Faraday.patch(url) do |req|
      req.headers['Content-Type'] = 'application/json'
      req.headers['X-API-KEY'] = ENV['AGUA_API_KEY']
      req.body = { username: }.to_json
    end
  end

  def procesar_respuesta_cancelacion(respuesta, reserva_id)
    case respuesta.status
    when 200
      @logger&.info "Reserva #{reserva_id} cancelada exitosamente"
      true
    when 409
      @logger&.warn "No se puede cancelar la reserva #{reserva_id}: conflicto (409)"
      raise Reserva::ReservaNoCancelableError
    else
      @logger&.error "Error al cancelar reserva #{reserva_id}: status #{respuesta.status}"
      false
    end
  end

  def enviar_solicitud_reserva_recurrente(username, deporte, dia_semana, hora, cancha_id)
    body = {
      'tipo' => 'recurrente',
      'username' => username,
      'deporte' => deporte,
      'dia_semana' => dia_semana,
      'hora' => hora,
      'cancha_id' => cancha_id
    }
    Faraday.post("#{@api_url}/reservas") do |req|
      req.headers['Content-Type'] = 'application/json'
      req.headers['X-API-KEY'] = ENV['AGUA_API_KEY']
      req.body = body.to_json
    end
  end

  def enviar_solicitud_reserva_abierta(username, deporte, fecha, horario, cancha)
    body = {
      'tipo' => 'abierta',
      'cancha_id' => cancha,
      'username' => username,
      'deporte' => deporte,
      'fecha' => fecha,
      'hora' => horario
    }
    Faraday.post("#{@api_url}/reservas") do |req|
      req.headers['Content-Type'] = 'application/json'
      req.headers['X-API-KEY'] = ENV['AGUA_API_KEY']
      req.body = body.to_json
    end
  end

  def obtener_hora(reserva_data)
    hora_str = reserva_data['fecha_y_hora'] || reserva_data['fecha_hora'] || reserva_data['hora']
    Time.parse(hora_str)
  end

  def enviar_solicitud_inscripcion_reserva_abierta(username, reserva_id, fecha, hora, cancha_id)
    puts "Parametros: username=#{username}, reserva_id=#{reserva_id}, fecha=#{fecha}, hora=#{hora}, cancha_id=#{cancha_id}"
    body = {
      'tipo' => 'inscribir_abierta',
      'reserva_id' => reserva_id,
      'username' => username,
      'cancha_id' => cancha_id,
      'fecha' => fecha,
      'hora' => hora
    }

    Faraday.post("#{@api_url}/reservas") do |req|
      req.headers['Content-Type'] = 'application/json'
      req.headers['X-API-KEY'] = ENV['AGUA_API_KEY']
      req.body = body.to_json
    end
  end
end
