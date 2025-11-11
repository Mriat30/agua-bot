class ConectorApi
  def initialize(api_url)
    @api_url = api_url
  end

  def registrar_cliente(mail, nombre, username)
    body = { mail:, nombre:, username: }
    respuesta = Faraday.post("#{@api_url}/usuarios") do |req|
      req.headers['Content-Type'] = 'application/json'
      req.body = body.to_json
    end
    return true if respuesta.status == 201

    raise StandardError
  end

  def usuario_registrado?(username)
    respuesta = Faraday.get("#{@api_url}/usuarios") do |req|
      req.headers['Content-Type'] = 'application/json'
      req.body = { username: }.to_json
    end
    respuesta.status == 200
  rescue StandardError
    false
  end

  def deportes_disponibles
    respuesta = Faraday.get("#{@api_url}/deportes") do |req|
      req.headers['Content-Type'] = 'application/json'
    end
    if respuesta.status == 200
      parsed = JSON.parse(respuesta.body)
      Array(parsed['deportes'] || [])
    else
      raise StandardError
    end
  rescue StandardError
    []
  end

  def registrar_reserva(username, deporte, fecha, horario); end
end
