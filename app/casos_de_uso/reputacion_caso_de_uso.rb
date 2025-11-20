class ReputacionCasoDeUso
  def initialize(conector_api)
    @api = conector_api
  end

  def obtener_reputacion_usuario(username)
    @api.obtener_reputacion(username)
  rescue StandardError => e
    puts "ERROR en obtener_reputacion_usuario: #{e.message}"
    raise
  end
end
