require 'ostruct'
require 'json'
require 'date'
require 'faraday'
require_relative 'conector_api/reservas'
require_relative '../app/dominio/deporte'

# rubocop:disable Metrics/ClassLength
class ConectorApi
  def initialize(api_url)
    @api_url = api_url
    @reservas = ConectorApiReservas.new(api_url)
  end

  def reservas_usuario(username)
    @reservas.reservas_usuario(username)
  end

  def registrar_cliente(mail, nombre, username)
    body = { 'mail' => mail, 'nombre' => nombre, 'username' => username }
    respuesta = Faraday.post("#{@api_url}/usuarios") do |req|
      req.headers['Content-Type'] = 'application/json'
      req.body = body.to_json
    end
    return true if respuesta.status == 201

    raise StandardError
  end

  def registrar_usuario(email:, nombre:, username: nil)
    registrar_cliente(email, nombre, username || email)
  end

  def usuario_registrado?(username)
    respuesta = Faraday.get("#{@api_url}/usuarios/#{username}") do |req|
      req.headers['Content-Type'] = 'application/json'
    end
    respuesta.status == 200
  rescue StandardError
    false
  end

  def deportes_disponibles
    respuesta = Faraday.get("#{@api_url}/deportes") do |req|
      req.headers['Content-Type'] = 'application/json'
    end

    return [] unless respuesta.success?

    parseado = JSON.parse(respuesta.body)

    parseado['deportes'].map do |deporte_hash|
      Deporte.new(deporte_hash['nombre'], deporte_hash['activo'])
    end
  rescue Faraday::Error, JSON::ParserError => e
    logger.error "Falló la conexión o parseo de deportes: #{e.message}"
    []
  end

  def canchas_por_deporte(deporte)
    query = URI.encode_www_form(deporte:)
    url = "#{@api_url}/canchas?#{query}"
    respuesta = Faraday.get(url) do |req|
      req.headers['Content-Type'] = 'application/json'
    end
    if respuesta.status == 200
      parseado = JSON.parse(respuesta.body)
      Array(parseado['canchas'] || [])
    else
      raise StandardError
    end
  rescue StandardError
    []
  end

  def registrar_reserva(username, deporte, fecha, horario, cancha)
    body = { 'username' => username, 'deporte' => deporte, 'fecha' => fecha, 'hora' => horario, 'cancha' => cancha }
    respuesta = Faraday.post("#{@api_url}/reservas") do |req|
      req.headers['Content-Type'] = 'application/json'
      req.body = body.to_json
    end
    if respuesta.status == 201
      parseado = JSON.parse(respuesta.body)
      @reservas.construir_reserva(parseado)
    elsif respuesta.status == 409
      false
    else
      raise StandardError
    end
  end

  def horarios_disponibles(deporte, fecha)
    fecha_param = format_fecha(fecha)
    respuesta = Faraday.get("#{@api_url}/deportes/#{deporte}/disponibilidad") do |req|
      req.headers['Content-Type'] = 'application/json'
      req.params['fecha'] = fecha_param
    end
    return [] unless respuesta.status == 200

    parseado = JSON.parse(respuesta.body)
    extract_horarios(parseado)
  rescue StandardError
    []
  end

  def horarios_disponibles_cancha(cancha_id, fecha)
    fecha_param = format_fecha(fecha)
    respuesta = Faraday.get("#{@api_url}/canchas/#{cancha_id}/disponibles") do |req|
      req.headers['Content-Type'] = 'application/json'
      req.params['fecha'] = fecha_param
    end
    puts "Respuesta API: #{respuesta.status} - #{respuesta.body}"
    return [] unless respuesta.status == 200

    parseado = JSON.parse(respuesta.body)
    extract_horarios_disponibles(parseado)
  rescue StandardError
    []
  end

  private

  def format_fecha(fecha)
    fecha.respond_to?(:strftime) ? fecha.strftime('%Y-%m-%d') : fecha.to_s
  end

  def extract_horarios_disponibles(parseado)
    horarios = Array(parseado['horarios_disponibles'] || [])
    horarios.map { |h| h.is_a?(Hash) ? h['hora'] : h }
  end

  def extract_horarios(parseado)
    horarios = Array(parseado['horarios'] || [])
    horarios.map { |h| h.is_a?(Hash) ? h['hora'] : h }
  end
end
# rubocop:enable Metrics/ClassLength
