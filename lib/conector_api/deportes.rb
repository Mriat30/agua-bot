require 'json'
require 'faraday'
require_relative '../../app/dominio/deporte'

class ConectorApiDeportes
  def initialize(api_url)
    @api_url = api_url
  end

  def deportes_disponibles
    respuesta = Faraday.get("#{@api_url}/deportes") do |req|
      req.headers['Content-Type'] = 'application/json'
    end
    return [] unless respuesta.success?

    parseado = JSON.parse(respuesta.body)
    Array(parseado['deportes']).map do |deporte_hash|
      Deporte.new(deporte_hash['nombre'], deporte_hash['activo'])
    end
  rescue Faraday::Error, JSON::ParserError
    []
  end

  def canchas_por_deporte(deporte)
    query = URI.encode_www_form(deporte:)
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
