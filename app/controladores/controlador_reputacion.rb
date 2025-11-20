require_relative 'controlador_base'
require_relative '../vistas/vista_reputacion'
require_relative '../../lib/conector_api/reputacion'
require_relative '../casos_de_uso/reputacion_caso_de_uso'

class ControladorReputacion < ControladorBase
  def mostrar_reputacion
    username = user_id.to_s

    begin
      caso_uso = ReputacionCasoDeUso.new(conector_api_reputacion)
      datos_reputacion = caso_uso.obtener_reputacion_usuario(username)

      vista = VistaReputacion.new(bot, message)
      vista.mostrar_reputacion(datos_reputacion)
    rescue UsuarioNoRegistradoError => e
      send_message("❌ #{e.message}")
    end
  end

  private

  def conector_api_reputacion
    ConectorApiReputacion.new(@api_url, @logger)
  end
end
