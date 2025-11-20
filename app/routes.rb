require "#{File.dirname(__FILE__)}/../lib/routing"
require "#{File.dirname(__FILE__)}/../lib/version"
require "#{File.dirname(__FILE__)}/../lib/conector_api"
require "#{File.dirname(__FILE__)}/../lib/sistema_cancha"
require_relative 'controladores/controlador_registracion'
require_relative 'controladores/controlador_menu'

class Routes
  include Routing

  # Comando de versión
  on_message '/version' do |bot, mensaje|
    bot.api.send_message(chat_id: mensaje.chat.id, text: Version.current)
  end

  # Manejo de mensajes por defecto
  default do |bot, mensaje, correlation_id| # <--- AGREGAR correlation_id
    controlador = ControladorRegistracion.new(bot, mensaje, correlation_id) # <--- PASAR CID
    unless controlador.manejar_registraciones_pendientes
      # Si está registrado, mostrar menú
      if ControladorRegistracion.registrado?(mensaje.from.id)
        controlador_menu = ControladorMenu.new(bot, mensaje, correlation_id) # <--- PASAR CID
        controlador_menu.mostrar
      else
        controlador.mostrar_formulario_registro
      end
    end
  end
end
