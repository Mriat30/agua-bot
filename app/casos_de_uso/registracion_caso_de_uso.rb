require_relative '../../lib/conector_api/errores_usuarios'

class RegistracionCasoDeUso
  include ErroresUsuarios

  def initialize(conector_api)
    @conector_api = conector_api
  end

  def registrar(nombre_usuario, email, username)
    @conector_api.registrar_usuario(email, nombre_usuario, username)
    true
  end

  def usuario_registrado?(username)
    @conector_api.usuario_registrado?(username)
  end
end
