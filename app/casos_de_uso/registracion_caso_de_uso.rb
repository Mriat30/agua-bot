class RegistracionCasoDeUso
  def initialize(conector_api)
    @conector_api = conector_api
  end

  def registrar(nombre_usuario, email, username)
    @conector_api.registrar_usuario(email, nombre_usuario, username)
    true
  rescue StandardError
    false
  end

  def usuario_registrado?(username)
    @conector_api.usuario_registrado?(username)
  end
end
