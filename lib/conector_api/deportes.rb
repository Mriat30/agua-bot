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
    resp = get('/deportes')
    return [] unless resp

    deportes = Array(resp['deportes']).map do |d|
      Deporte.new(d['nombre'], d['activo'])
    end
    @logger&.info "Se obtuvieron #{deportes.size} deportes"
    deportes
  end

  def canchas_por_deporte(deporte)
    params = { deporte:, activa: true }
    resp = get('/canchas', params)
    Array(resp['canchas'] || [])
  end

  def horarios_disponibles(deporte, fecha)
    resp = get("/deportes/#{deporte}/disponibilidad", fecha: format_fecha(fecha))
    extract_horas(resp, 'horarios')
  end

  def horarios_disponibles_cancha(cancha_id, fecha)
    resp = get("/canchas/#{cancha_id}/disponibles", fecha: format_fecha(fecha))
    extract_horas(resp)
  end

  def horarios_disponibles_cancha_recurrente(cancha_id, dia)
    resp = get("/canchas/#{cancha_id}/disponibles_recurrentes", dia_semana: dia)
    extract_horas(resp)
  end

  def horarios_disponibles_cancha_abierta(cancha_id, fecha)
    resp = get("/canchas/#{cancha_id}/disponibles_abiertas", fecha: format_fecha(fecha))
    extract_horas(resp)
  end

  private

  def get(path, params = {}) # rubocop:disable Metrics/AbcSize
    respuesta = Faraday.get("#{@api_url}#{path}") do |req|
      req.headers['Content-Type'] = 'application/json'
      req.headers['X-API-KEY'] = ENV['AGUA_API_KEY']
      req.headers['cid'] = Thread.current[:cid] if Thread.current[:cid]
      params.each { |k, v| req.params[k] = v }
    end

    return nil unless respuesta.status == 200

    JSON.parse(respuesta.body)
  rescue StandardError => e
    @logger&.error "Error GET #{path}: #{e.message}"
    nil
  end

  def format_fecha(fecha)
    fecha.respond_to?(:strftime) ? fecha.strftime('%Y-%m-%d') : fecha.to_s
  end

  def extract_horas(resp, key = 'horarios_disponibles')
    return [] unless resp

    Array(resp[key] || []).map { |h| h.is_a?(Hash) ? h['hora'] : h }
  end
end
