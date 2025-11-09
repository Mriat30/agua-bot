class SistemaCancha
  def initialize(conector_api)
    @conector_api = conector_api
  end

  def registrar(nombre_usuario, email)
    @conector_api.registrar_cliente(email, nombre_usuario)
    true
  rescue StandardError
    false
  end
end
