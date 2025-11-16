require 'json'
require 'faraday'

class ConectorApiUsuarios
  def initialize(api_url, logger = ENV['LOG_LEVEL'])
    @api_url = api_url
    @logger = logger
  end

  def registrar_usuario(mail, nombre, username)
    @logger&.info "Registrando usuario: username=#{username}, mail=#{mail}, nombre=#{nombre}"
    body = { 'mail' => mail, 'nombre' => nombre, 'username' => username }
    respuesta = Faraday.post("#{@api_url}/usuarios") do |req|
      req.headers['Content-Type'] = 'application/json'
      req.body = body.to_json
    end
    if respuesta.status == 201
      @logger&.info "Usuario #{username} registrado exitosamente"
      return true
    end

    @logger&.error "Error al registrar usuario #{username}: status #{respuesta.status}"
    raise StandardError
  rescue Faraday::Error => e
    @logger&.error "Error de conexión al registrar usuario #{username}: #{e.message}"
    raise StandardError
  end

  def usuario_registrado?(username)
    @logger&.debug "Verificando si usuario #{username} está registrado"
    respuesta = Faraday.get("#{@api_url}/usuarios/#{username}") do |req|
      req.headers['Content-Type'] = 'application/json'
    end
    registrado = respuesta.status == 200
    @logger&.info "Usuario #{username} #{registrado ? 'está' : 'no está'} registrado"
    registrado
  rescue StandardError
    false
  end
end
