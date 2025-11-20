# app/controladores/controlador_base.rb
require 'semantic_logger'

class ControladorBase
  attr_reader :bot, :message, :api_url, :correlation_id

  def initialize(bot, message, correlation_id = nil)
    @bot = bot
    @message = message
    @logger = SemanticLogger[self.class.name]
    @api_url = ENV['API_URL']
    @correlation_id = correlation_id
  end

  def chat_id
    if message.is_a?(Telegram::Bot::Types::CallbackQuery)
      message.message.chat.id
    else
      message.chat.id
    end
  end

  def user_id
    message.from.id
  end

  def callback_data
    message.respond_to?(:data) ? message.data : message.callback_query&.data
  end

  def send_message(text, options = {})
    bot.api.send_message(options.merge(chat_id:, text:))
  end

  def sistema
    @sistema ||= begin
      api_url = ENV['API_URL']
      SistemaCancha.new(ConectorApi.new(api_url, @logger))
    end
  end

  protected

  def conector_api_reservas
    ConectorApiReservas.new(@api_url, @logger)
  end

  def conector_api_deportes
    ConectorApiDeportes.new(@api_url, @logger)
  end

  def conector_api_usuarios
    ConectorApiUsuarios.new(@api_url, @logger)
  end
end
