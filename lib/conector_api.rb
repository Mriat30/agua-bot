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
end
