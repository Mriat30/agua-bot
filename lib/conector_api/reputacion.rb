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

    respuesta = get_reputacion(username)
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

  def get_reputacion(username)
    Faraday.get("#{@api_url}/usuarios/#{username}") do |req|
      req.headers['Content-Type'] = 'application/json'
      req.headers['X-API-KEY'] = ENV['AGUA_API_KEY']
      req.headers['cid'] = Thread.current[:cid] if Thread.current[:cid]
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
    when 404
      @logger&.error "Usuario #{username} no encontrado"
      raise UsuarioNoRegistradoError, 'Usuario no está registrado'
    else
      @logger&.error "Error inesperado al obtener reputación: #{respuesta.status}"
      raise StandardError, 'Error inesperado en el servidor'
    end
  end

  def manejar_error_conexion(error)
    @logger&.error "Error de conexión al obtener reputación: #{error.message}"
    raise StandardError, 'Error de conexión con el servidor'
  end
end

class UsuarioNoRegistradoError < StandardError; end
