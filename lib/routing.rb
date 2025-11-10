module Routing
  @message_handlers = {}
  @regex_message_handlers = {}
  @callback_query_handlers = {}
  @callback_location_handler = nil

  DEFAULT = '_default_handler_'.freeze

  def self.message_handlers
    @message_handlers
  end

  def self.regex_message_handlers
    @regex_message_handlers
  end

  def self.callback_query_handlers
    @callback_query_handlers
  end

  def self.callback_location_handler
    @callback_location_handler
  end

  def self.callback_location_handler=(handler)
    @callback_location_handler = handler
  end

  def self.included(clazz)
    clazz.extend ClazzMethods
  end

  def extract_message_text(message)
    return '' if message.nil?

    text_from_direct(message) ||
      text_from_data_and_message(message) ||
      text_from_callback_query_wrapper(message) ||
      ''
  end

  def handle(bot, message)
    handler = find_handler_for(message)
    handler, named_captures = find_regex_handler_for(message) if handler.nil?

    if !handler.nil?
      handler.call(bot, message, named_captures)
    else
      target_message = if message.respond_to?(:message) && !message.respond_to?(:text)
                         message.message
                       else
                         message
                       end
      (handler || default_handler(target_message)).call(bot, target_message)
    end
  end

  module ClazzMethods
    def on_message(expected_message, &block)
      Routing.message_handlers[expected_message] = block
    end

    def on_message_pattern(expected_message_regex, &block)
      Routing.regex_message_handlers[expected_message_regex] = block
    end

    def on_response_to(expected_message, &block)
      Routing.callback_query_handlers[expected_message] = block
    end

    def on_location_response(&block)
      Routing.callback_location_handler = block
    end

    def default(&block)
      Routing.message_handlers[DEFAULT] = block
    end
  end

  private

  def text_from_direct(message)
    return unless message.respond_to?(:text)

    message.text unless message.text.nil?
  end

  def text_from_data_and_message(message)
    return unless message.respond_to?(:data) && message.respond_to?(:message) && message.message.respond_to?(:text)

    return message.message.text unless message.message.text.nil?
    return message.data unless message.data.nil?

    nil
  end

  def text_from_callback_query_wrapper(message)
    return unless message.respond_to?(:callback_query) && message.callback_query

    cbq = message.callback_query
    callback_query_data(cbq) || callback_query_message_text(cbq)
  end

  def callback_query_data(cbq)
    return unless cbq.respond_to?(:data)

    cbq.data unless cbq.data.nil?
  end

  def callback_query_message_text(cbq)
    return unless cbq.respond_to?(:message) && cbq.message.respond_to?(:text)

    cbq.message.text unless cbq.message.text.nil?
  end

  def find_handler_for(message)
    case message
    when Telegram::Bot::Types::Message
      if message.location.nil?
        Routing.message_handlers[message.text]
      else
        Routing.callback_location_handler
      end
    when Telegram::Bot::Types::CallbackQuery
      Routing.callback_query_handlers[message.message.text]
    end
  end

  def find_regex_handler_for(message)
    message_text = extract_message_text(message)
    regex, handler = Routing.regex_message_handlers.find do |regex, _block|
      message_text =~ regex
    end
    return unless handler

    matches = message_text.match(regex)

    named_captures = matches.respond_to?(:named_captures) ? matches.named_captures : {}
    [handler, named_captures]
  end

  def default_handler(message)
    Routing.message_handlers[DEFAULT] ||
      (raise "Unkown message [#{message.inspect}]. Please define new handler or a default handler")
  end
end
