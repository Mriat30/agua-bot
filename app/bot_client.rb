require 'telegram/bot'
require "#{File.dirname(__FILE__)}/../app/routes"
require 'semantic_logger'
require_relative '../lib/routing'
require_relative '../app/controladores/controlador_registracion'
require_relative '../app/controladores/controlador_menu'

class BotClient
  def initialize(token = ENV['TELEGRAM_TOKEN'], log_level = ENV['LOG_LEVEL'] || 'error', log_url = ENV['LOG_URL'])
    @token = token
    @username = ENV['TELEGRAM_USERNAME']
    SemanticLogger.default_level = log_level.to_sym
    SemanticLogger.add_appender(
      io: $stdout
    )
    unless log_url.nil? || log_url.empty?
      SemanticLogger.add_appender(
        appender: :http,
        url: log_url,
        application: 'bot'
      )
    end
    @logger = SemanticLogger['BotClient']
    @manejador = Routes.new
  end

  def start
    @logger.info "Starting bot at version:#{Version.current}"
    @logger.info "username is #{@username}"
    @logger.info "token is #{@token}"
    run_client do |bot|
      escuchar_mensajes(bot)
    end
  end

  def run_once
    run_client do |bot|
      bot.fetch_updates do |message|
        @logger.debug "From: @#{message.from.username}, message: #{format_message(message)}"
        @manejador.handle(bot, message)
      end
    end
  end

  private

  def format_message(message)
    if message.is_a?(Telegram::Bot::Types::CallbackQuery)
      "callback_query(data: #{message.data})"
    elsif message.is_a?(Telegram::Bot::Types::Message)
      "message(text: #{message.text})"
    else
      message.class.name
    end
  end

  def run_client(&block)
    Telegram::Bot::Client.run(@token, logger: @logger) { |bot| block.call bot }
  end

  def escuchar_mensajes(bot) # rubocop:disable Metrics/AbcSize
    bot.listen do |message|
      correlation_id = if message.is_a?(Telegram::Bot::Types::CallbackQuery)
                         "cid:#{message.message.chat.id}-#{message.id}"
                       else
                         "cid:#{message.chat.id}-#{message.message_id}"
                       end
      Thread.current[:cid] = correlation_id
      SemanticLogger.tagged(correlation_id) do
        @logger.debug "From: @#{message.from.username}, message: #{format_message(message)}"
        @manejador.handle(bot, message)
      end
    rescue StandardError => e
      @logger.fatal "Error manejando mensaje: #{e.message}"
      @logger.fatal e.backtrace.join("\n")
    end
  rescue StandardError => e
    @logger.fatal e.message
  end
end
