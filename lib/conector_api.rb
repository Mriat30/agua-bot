class ConectorApi
  def initialize(api_url)
    @api_url = api_url
  end

  def registrar_cliente(_mail, _nombre)
    # TODO: implementar llamada HTTP real a la API externa y manejar errores/respuestas.
    true
  end
end
