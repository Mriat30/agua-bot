class ConectorApi
  def initialize(api_url)
    @api_url = api_url
  end

  def registrar_cliente(mail, nombre)
    body = {  mail:, nombre: }
    respuesta = Faraday.post("#{@api_url}/usuarios", body.to_json)
    if respuesta.status == 201
      true
    else
      raise StandardError
    end
  end
end
