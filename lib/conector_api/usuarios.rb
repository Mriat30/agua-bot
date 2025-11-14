require 'json'
require 'faraday'

class ConectorApiUsuarios
  def initialize(api_url)
    @api_url = api_url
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
end
