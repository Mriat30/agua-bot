require_relative 'repositorio_base'
require_relative '../modelos/usuario'

class RepositorioUsuarios < RepositorioBase
  def registrar(usuario)
    conector_api.registrar_cliente(usuario.email, usuario.nombre, usuario.id)
  end
end
