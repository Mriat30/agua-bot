require 'json'
require 'faraday'
require 'semantic_logger'

class ConectorApiReputacion
  def initialize(api_url, logger = nil)
    @api_url = api_url
    @logger = logger || SemanticLogger['ConectorApiReputacion']
  end

  def obtener_reputacion(username)
    @logger&.debug "Obteniendo reputación para usuario #{username}"

    respuesta = obtener_reputacion(username)
    procesar_respuesta_reputacion(username, respuesta)
  rescue Faraday::Error => e
    manejar_error_conexion(e)
  end

  def usuario_restringido?(username)
    datos = obtener_reputacion(username)
    datos['restringido']
  rescue StandardError => e
    @logger&.error "Error al verificar si usuario está restringido: #{e.message}"
    raise
  end

  private

  def obtener_reputacion(username)
    Faraday.get("#{@api_url}/usuarios/#{username}") do |req|
      req.headers['Content-Type'] = 'application/json'
    end
  end

  def procesar_respuesta_reputacion(username, respuesta)
    case respuesta.status
    when 200
      datos = JSON.parse(respuesta.body)
      @logger&.info "Reputación obtenida para #{username}: #{datos['reputacion']}"
      {
        'reputacion' => datos['reputacion'],
        'restringido' => datos['restringido']
      }
    end
  end
end

class UsuarioNoRegistradoError < StandardError; end
