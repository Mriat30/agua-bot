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
    rescue UsuarioNoRegistradoError
      send_message('❌ Se debe registrar para poder mostrar su reputación.')
    rescue StandardError => e
      @logger&.error "Error al mostrar reputación: #{e.message}"
      send_message('❌ Hubo un error al obtener tu reputación. Intentá nuevamente.')
    end
  end

  private

  def conector_api_reputacion
    ConectorApiReputacion.new(@api_url, @logger)
  end
end
