require "#{File.dirname(__FILE__)}/../lib/routing"
require "#{File.dirname(__FILE__)}/../lib/version"
require "#{File.dirname(__FILE__)}/../lib/conector_api"
require "#{File.dirname(__FILE__)}/../lib/sistema_cancha"
require_relative 'controladores/controlador_registracion'
require_relative 'controladores/controlador_menu'

class Routes
  include Routing

  # Comando de versión
  on_message '/version' do |bot, message|
    respuesta = Version.current
    bot.api.send_message(chat_id: message.chat.id, text: respuesta)
    bot.logger.info("mensaje de respuesta #{respuesta} ")
  end

  on_message '/toapi' do |bot, message|
    require 'faraday'
    correlation_id = Thread.current[:cid]
    Faraday.get("#{@api_url}/version", {}, { 'cid' => correlation_id })
    respuesta = Version.current
    bot.api.send_message(chat_id: message.chat.id, text: respuesta)
    bot.logger.info("mensaje de respuesta #{respuesta} ")
  rescue StandardError => e
    bot.logger.error(e.message)
  end

  # Manejo de mensajes por defecto
  default do |bot, mensaje|
    controlador = ControladorRegistracion.new(bot, mensaje)

    unless controlador.manejar_registraciones_pendientes
      # Si está registrado, mostrar menú
      if ControladorRegistracion.registrado?(mensaje.from.id)
        controlador_menu = ControladorMenu.new(bot, mensaje)
        controlador_menu.mostrar
      else
        controlador.mostrar_formulario_registro
      end
    end
  end
end
