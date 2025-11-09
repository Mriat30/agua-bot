require "#{File.dirname(__FILE__)}/../lib/routing"
require "#{File.dirname(__FILE__)}/../lib/version"
require "#{File.dirname(__FILE__)}/tv/series"
require "#{File.dirname(__FILE__)}/../lib/conector_api"
require "#{File.dirname(__FILE__)}/../lib/sistema_cancha"
# rubocop:disable Metrics/ClassLength
class Routes
  # rubocop:disable Style/GlobalVars
  # rubocop:disable Metrics/BlockLength
  include Routing

  # tabla en memoria para mantener estado de registración por usuario (id)
  $pending_registrations ||= {}

  on_message '/start' do |bot, message|
    bot.api.send_message(chat_id: message.chat.id, text: "Hola, #{message.from.first_name}")
  end

  on_message_pattern %r{/say_hi (?<name>.*)} do |bot, message, args|
    bot.api.send_message(chat_id: message.chat.id, text: "Hola, #{args['name']}")
  end

  on_message '/stop' do |bot, message|
    bot.api.send_message(chat_id: message.chat.id, text: "Chau, #{message.from.username}")
  end

  on_message '/time' do |bot, message|
    bot.api.send_message(chat_id: message.chat.id, text: "La hora es, #{Time.now}")
  end

  on_message '/tv' do |bot, message|
    kb = [Tv::Series.all.map do |tv_serie|
      Telegram::Bot::Types::InlineKeyboardButton.new(text: tv_serie.name, callback_data: tv_serie.id.to_s)
    end]
    markup = Telegram::Bot::Types::InlineKeyboardMarkup.new(inline_keyboard: kb)

    bot.api.send_message(chat_id: message.chat.id, text: 'Quien se queda con el trono?', reply_markup: markup)
  end

  on_message '/busqueda_centro' do |bot, message|
    kb = [[
      Telegram::Bot::Types::KeyboardButton.new(text: 'Compartime tu ubicacion', request_location: true)
    ]]
    markup = Telegram::Bot::Types::ReplyKeyboardMarkup.new(keyboard: kb)
    bot.api.send_message(chat_id: message.chat.id, text: 'Busqueda por ubicacion', reply_markup: markup)
  end

  on_location_response do |bot, message|
    response = "Ubicacion es Lat:#{message.location.latitude} - Long:#{message.location.longitude}"
    puts response
    bot.api.send_message(chat_id: message.chat.id, text: response)
  end

  on_response_to 'Quien se queda con el trono?' do |bot, message|
    response = Tv::Series.handle_response message.data
    bot.api.send_message(chat_id: message.message.chat.id, text: response)
  end

  on_message '/version' do |bot, message|
    bot.api.send_message(chat_id: message.chat.id, text: Version.current)
  end

  # handler para el botón "Registrarme"
  on_response_to '¿Querés registrarte?' do |bot, message|
    user_id = message.from.id
    chat_id = message.message.chat.id
    $pending_registrations[user_id] = { step: :waiting_email }
    bot.api.send_message(chat_id:, text: 'Decime tu email:')
  end

  on_message '/version' do |bot, message|
    bot.api.send_message(chat_id: message.chat.id, text: Version.current)
  end

  # respuesta al pedido de email
  on_response_to 'Decime tu email:' do |bot, message|
    user_id = message.from.id
    email = message.text
    # guardo email y avanzo al siguiente paso
    $pending_registrations[user_id] = { step: :waiting_name, email: }
    bot.api.send_message(chat_id: message.chat.id, text: 'Decime tu nombre:')
  end

  # respuesta al pedido de nombre -> realizo el registro
  on_response_to 'Decime tu nombre:' do |bot, message|
    user_id = message.from.id
    nombre = message.text

    stored = $pending_registrations.delete(user_id) || {}
    email = stored[:email] || ''

    api_url = ENV['API_URL']
    sistema = SistemaCancha.new(ConectorApi.new(api_url))

    if sistema.registrar(nombre, email)
      bot.api.send_message(chat_id: message.chat.id, text: 'Registro exitoso!')
    else
      bot.api.send_message(chat_id: message.chat.id, text: 'Hubo un error en el registro. Por favor, intentá nuevamente más tarde.')
    end
  end

  default do |bot, message|
    user_id = message.from.id
    pending = $pending_registrations[user_id]

    if pending && pending[:step] == :waiting_email
      # usuario respondió con el email
      email = message.text
      $pending_registrations[user_id] = { step: :waiting_name, email: }
      bot.api.send_message(chat_id: message.chat.id, text: 'Decime tu nombre:')
      next
    end

    if pending && pending[:step] == :waiting_name
      # usuario respondió con el nombre -> intentar registrar
      nombre = message.text
      stored = $pending_registrations.delete(user_id) || {}
      email = stored[:email] || ''

      api_url = ENV['API_URL']
      sistema = SistemaCancha.new(ConectorApi.new(api_url))

      if sistema.registrar(nombre, email)
        bot.api.send_message(chat_id: message.chat.id, text: 'Registro exitoso!')
      else
        bot.api.send_message(chat_id: message.chat.id, text: 'Hubo un error en el registro. Por favor, intentá nuevamente más tarde.')
      end
      next
    end

    # comportamiento por defecto (mostrar teclado de registración)
    kb = [
      [
        Telegram::Bot::Types::InlineKeyboardButton.new(text: 'Registrarme', callback_data: 'register')
      ]
    ]
    markup = Telegram::Bot::Types::InlineKeyboardMarkup.new(inline_keyboard: kb)

    bot.api.send_message(
      chat_id: message.chat.id,
      text: '¿Querés registrarte?',
      reply_markup: markup
    )
  end
  # rubocop:enable Style/GlobalVars
  # rubocop:enable Metrics/BlockLength
end
# rubocop:enable Metrics/ClassLength
