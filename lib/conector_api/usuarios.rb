require 'json'
require 'faraday'
require 'semantic_logger'
require_relative 'errores_usuarios'

class ConectorApiUsuarios
  include ErroresUsuarios

  def initialize(api_url, logger = nil)
    @api_url = api_url
    @logger = logger || SemanticLogger['ConectorApiUsuarios']
  end

  def registrar_usuario(mail, nombre, username)
    @logger&.info "Registrando usuario: username=#{username}, mail=#{mail}, nombre=#{nombre}"
    respuesta = enviar_request_registro(mail, nombre, username)

    return procesar_respuesta_exitosa(username) if respuesta.status == 201

    procesar_respuesta_error(username, respuesta)
  rescue Faraday::Error => e
    @logger&.error "Error de conexión al registrar usuario #{username}: #{e.message}"
    raise ErrorRegistroGenerico, 'Error de conexión con el servidor'
  end

  def usuario_registrado?(username) # rubocop:disable Metrics/AbcSize
    @logger&.debug "Verificando si usuario #{username} está registrado"
    respuesta = Faraday.get("#{@api_url}/usuarios/#{username}") do |req|
      req.headers['Content-Type'] = 'application/json'
      req.headers['X-API-KEY'] = ENV['AGUA_API_KEY']
      req.headers['cid'] = Thread.current[:cid] if Thread.current[:cid]
    end
    registrado = respuesta.status == 200
    @logger&.info "Usuario #{username} #{registrado ? 'está' : 'no está'} registrado (status: #{respuesta.status})"
    registrado
  rescue StandardError => e
    @logger&.error "Error al verificar si usuario #{username} está registrado: #{e.message}"
    false
  end

  private

  def enviar_request_registro(mail, nombre, username)
    body = { 'mail' => mail, 'nombre' => nombre, 'username' => username }
    Faraday.post("#{@api_url}/usuarios") do |req|
      req.headers['Content-Type'] = 'application/json'
      req.headers['X-API-KEY'] = ENV['AGUA_API_KEY']
      req.headers['cid'] = Thread.current[:cid] if Thread.current[:cid]
      req.body = body.to_json
    end
  end

  def procesar_respuesta_exitosa(username)
    @logger&.info "Usuario #{username} registrado exitosamente"
    true
  end

  def procesar_respuesta_error(username, respuesta)
    @logger&.error "Error al registrar usuario #{username}: status #{respuesta.status}, body: #{respuesta.body}"
    manejar_error_registro(respuesta)
  end

  def manejar_error_registro(respuesta)
    mensaje = extraer_mensaje_error(respuesta)
    @logger&.debug "Manejando error de registro - Status: #{respuesta.status}, Mensaje: '#{mensaje}'"

    case respuesta.status
    when 409 then manejar_error_conflicto(mensaje)
    when 400 then manejar_error_solicitud_invalida(mensaje)
    else raise ErrorRegistroGenerico, "Error inesperado: #{mensaje}"
    end
  end

  def extraer_mensaje_error(respuesta)
    body = JSON.parse(respuesta.body)
    body['mensaje'] || body['error'] || ''
  rescue JSON::ParserError
    respuesta.body
  end

  def manejar_error_conflicto(mensaje)
    if mensaje.include?('Email ya tomado')
      raise EmailYaTomadoError, 'El email ya está registrado'
    elsif mensaje.include?('Username ya tomado')
      raise UsernameYaTomadoError, 'El username ya está registrado'
    else
      raise ErrorRegistroGenerico, mensaje
    end
  end

  def manejar_error_solicitud_invalida(mensaje)
    case mensaje
    when /Email requerido/i
      raise EmailRequeridoError, 'El email es requerido'
    when /Email.*formato.*incorrecto/i, /Email.*incorrecto/i
      raise EmailFormatoInvalidoError, 'El formato del email es inválido'
    when /Nombre requerido/i
      raise NombreRequeridoError, 'El nombre es requerido'
    when /Nombre.*solo.*permite/i, /Nombre.*letras.*espacios/i
      raise NombreSoloLetrasYEspaciosError, 'El nombre solo puede contener letras y espacios'
    when /Username requerido/i
      raise UsernameRequeridoError, 'El username es requerido'
    else
      raise ErrorRegistroGenerico, mensaje
    end
  end
end
