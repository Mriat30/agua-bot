require 'json'
require 'faraday'
require_relative '../../app/modelos/deporte'

class ConectorApiDeportes
  def initialize(api_url, logger)
    @api_url = api_url
    @logger = logger
  end

  def deportes_disponibles
    @logger&.debug 'Obteniendo deportes disponibles'
    respuesta = obtener_deportes_desde_api
    return [] unless respuesta.success?

    deportes = parsear_deportes(respuesta.body)
    @logger&.info "Se obtuvieron #{deportes.size} deportes"
    deportes
  rescue Faraday::Error, JSON::ParserError => e
    @logger&.error "Error al obtener deportes: #{e.message}"
    []
  end

  def canchas_por_deporte(deporte)
    query = URI.encode_www_form(deporte:, activa: true)
    url = "#{@api_url}/canchas?#{query}"
    respuesta = Faraday.get(url) do |req|
      req.headers['Content-Type'] = 'application/json'
    end
    return Array(JSON.parse(respuesta.body)['canchas'] || []) if respuesta.status == 200

    []
  rescue StandardError
    []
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
    return [] unless respuesta.status == 200

    parseado = JSON.parse(respuesta.body)
    extract_horarios_disponibles(parseado)
  rescue StandardError
    []
  end

  def horarios_disponibles_cancha_recurrente(cancha_id, dia)
    respuesta = Faraday.get("#{@api_url}/canchas/#{cancha_id}/disponibles_recurrentes") do |req|
      req.headers['Content-Type'] = 'application/json'
      req.params['dia_semana'] = dia
    end
    return [] unless respuesta.status == 200

    parseado = JSON.parse(respuesta.body)
    extract_horarios_disponibles(parseado)
  rescue StandardError
    []
  end

  def horarios_disponibles_cancha_abierta(cancha_id, fecha)
    fecha_param = format_fecha(fecha)
    respuesta = Faraday.get("#{@api_url}/canchas/#{cancha_id}/disponibles_abiertas") do |req|
      req.headers['Content-Type'] = 'application/json'
      req.params['fecha'] = fecha_param
    end
    return [] unless respuesta.status == 200

    parseado = JSON.parse(respuesta.body)
    extract_horarios_disponibles(parseado)
  rescue StandardError
    []
  end

  private

  def obtener_deportes_desde_api
    Faraday.get("#{@api_url}/deportes") do |req|
      req.headers['Content-Type'] = 'application/json'
    end
  end

  def parsear_deportes(body)
    parseado = JSON.parse(body)
    Array(parseado['deportes']).map do |deporte_hash|
      Deporte.new(deporte_hash['nombre'], deporte_hash['activo'])
    end
  end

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
