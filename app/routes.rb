require "#{File.dirname(__FILE__)}/../lib/routing"
require "#{File.dirname(__FILE__)}/../lib/version"
require "#{File.dirname(__FILE__)}/tv/series"
require "#{File.dirname(__FILE__)}/../lib/conector_api"
require "#{File.dirname(__FILE__)}/../lib/sistema_cancha"

require_relative 'controllers/usuarios_controller'
require_relative 'controllers/menu_controller'

class Routes
  include Routing

  @pending_registrations = {}
  @registered_users = {}

  class << self
    attr_accessor :pending_registrations, :registered_users
  end

  def initialize(usuarios_controller, menu_controller)
    @usuarios_controller = usuarios_controller
    @menu_controller = menu_controller
    self.class.instance_variable_set(:@usuarios_controller, usuarios_controller)
    self.class.instance_variable_set(:@menu_controller, menu_controller)
  end

  def self.registered?(user_id)
    !!registered_users[user_id]
  end

  def self.mark_registered(user_id)
    registered_users[user_id] = true
  end

  on_response_to '¿Querés registrarte?' do |bot, message|
    @usuarios_controller.iniciar_registro(bot, message)
  end

  on_response_to 'Decime tu email:' do |bot, message|
    @usuarios_controller.recibir_email(bot, message)
  end

  on_response_to 'Decime tu nombre:' do |bot, message|
    @usuarios_controller.registrar_usuario(bot, message)
  end

  on_message '/version' do |bot, message|
    bot.api.send_message(chat_id: message.chat.id, text: Version.current)
  end

  default do |bot, message|
    user_id = message.from.id

    if registered?(user_id)
      @menu_controller.mostrar_menu(bot, message)
    else
      @menu_controller.mostrar_teclado_registro(bot, message)
    end
  end
end
