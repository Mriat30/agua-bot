class ReputacionCasoDeUso
  def initialize(conector_api)
    @api = conector_api
  end

  def obtener_reputacion_usuario(username)
    @api.obtener_reputacion(username)
  end

  def usuario_restringido?(username)
    @api.usuario_restringido?(username)
  end
end
