require "#{File.dirname(__FILE__)}/../lib/routing"
require "#{File.dirname(__FILE__)}/../lib/version"
require "#{File.dirname(__FILE__)}/../lib/conector_api"
require "#{File.dirname(__FILE__)}/../lib/sistema_cancha"

# rubocop:disable Metrics/ClassLength
class Routes
  include Routing

  @pending_registrations = {}
  @registered_users = {}

  class << self
    attr_accessor :pending_registrations, :registered_users
  end

  def self.registered?(user_id)
    !!registered_users[user_id]
  end

  def self.mark_registered(user_id)
    registered_users[user_id] = true
  end

  on_message '/version' do |bot, message|
    bot.api.send_message(chat_id: message.chat.id, text: Version.current)
  end

  on_response_to '¿Querés registrarte?' do |bot, message|
    user_id = message.from.id
    chat_id = message.message.chat.id
    Routes.pending_registrations[user_id] = { step: :waiting_email }
    bot.api.send_message(chat_id:, text: 'Decime tu email:')
  end

  on_response_to 'Decime tu email:' do |bot, message|
    user_id = message.from.id
    email = message.text
    Routes.pending_registrations[user_id] = { step: :waiting_name, email: }
    bot.api.send_message(chat_id: message.chat.id, text: 'Decime tu nombre:')
  end

  on_response_to 'Decime tu nombre:' do |bot, message|
    registrar_usuario(bot, message)
  end

  on_response_to 'Menú' do |bot, message|
    data = message.respond_to?(:data) ? message.data : message.callback_query&.data
    next unless data == 'reservar'

    api_url = ENV['API_URL']
    sistema = SistemaCancha.new(ConectorApi.new(api_url))
    deportes = sistema.deportes_disponibles

    kb = deportes.map do |deporte|
      [Telegram::Bot::Types::InlineKeyboardButton.new(text: deporte, callback_data: "deporte:#{deporte}")]
    end
    markup = Telegram::Bot::Types::InlineKeyboardMarkup.new(inline_keyboard: kb)

    bot.api.send_message(chat_id: message.message.chat.id, text: 'Seleccione el deporte', reply_markup: markup)
  end

  on_response_to 'Seleccione el deporte' do |bot, message|
    data = message.respond_to?(:data) ? message.data : message.callback_query&.data
    next unless data&.start_with?('deporte:')

    deporte = data.split(':', 2).last
    mostrar_dias_disponibles(bot, message, deporte, offset: 0)
  end

  on_response_to 'Seleccione el día' do |bot, message|
    data = message.respond_to?(:data) ? message.data : message.callback_query&.data
    next unless data

    if data&.start_with?('dias:')
      _, deporte, offset_str = data.split(':')
      offset = offset_str.to_i + 5
      mostrar_dias_disponibles(bot, message, deporte, offset:)
    elsif data&.start_with?('dia:')
      # usuario seleccionó un día -> mostrar horarios
      _, deporte, dia = data.split(':', 3)
      markup = construir_teclado_horarios(dia, deporte, offset: 0)
      bot.api.send_message(
        chat_id: message.message.chat.id,
        text: 'Seleccione el horario',
        reply_markup: markup
      )
    end
  end

  on_response_to 'Seleccione el horario' do |bot, message|
    data = message.respond_to?(:data) ? message.data : message.callback_query&.data
    next unless data&.start_with?('hora:')

    _, deporte, dia, hora_part, minute_part = data.split(':', 5)
    hora = "#{hora_part}:#{minute_part}"

    api_url = ENV['API_URL']
    sistema = SistemaCancha.new(ConectorApi.new(api_url))

    user_id = message.from.id.to_s
    reserva_exitosa = sistema.registrar_reserva(user_id, deporte, dia, hora)

    texto = if reserva_exitosa
              "✅ ¡Reserva realizada!\nDeporte: #{deporte}\nDía: #{dia}\nHora: #{hora}"
            else
              '❌ No se pudo realizar la reserva. Intentá nuevamente más tarde.'
            end

    bot.api.send_message(chat_id: message.message.chat.id, text: texto)
  end

  default do |bot, message|
    manejar_mensaje_default(bot, message)
  end

  def self.registrar_usuario(bot, message) # rubocop:disable Metrics/AbcSize
    user_id = message.from.id
    nombre = message.text

    stored = pending_registrations.delete(user_id) || {}
    email = stored[:email] || ''

    api_url = ENV['API_URL']
    sistema = SistemaCancha.new(ConectorApi.new(api_url))

    success = sistema.registrar(nombre, email, user_id.to_s)
    texto = if success
              'Registro exitoso!'
            else
              'Hubo un error en el registro. Por favor, intentá nuevamente más tarde.'
            end
    bot.api.send_message(chat_id: message.chat.id, text: texto)
    mark_registered(user_id) if success
  end

  def self.manejar_mensaje_default(bot, message)
    user_id = message.from.id
    pending = pending_registrations[user_id]

    return if procesar_email_pendiente(bot, message, user_id, pending)
    return if procesar_nombre_pendiente(bot, message, user_id, pending)

    if registered?(user_id)
      mostrar_menu(bot, message)
    else
      mostrar_teclado_registro(bot, message)
    end
  end

  def self.mostrar_menu(bot, message)
    kb = [[
      Telegram::Bot::Types::InlineKeyboardButton.new(text: 'Reservar', callback_data: 'reservar')
    ]]
    markup = Telegram::Bot::Types::InlineKeyboardMarkup.new(inline_keyboard: kb)

    bot.api.send_message(
      chat_id: message.chat.id,
      text: 'Menú',
      reply_markup: markup
    )
  end

  def self.procesar_email_pendiente(bot, message, user_id, pending)
    return false unless pending && pending[:step] == :waiting_email

    email = message.text
    pending_registrations[user_id] = { step: :waiting_name, email: }
    bot.api.send_message(chat_id: message.chat.id, text: 'Decime tu nombre:')
    true
  end

  def self.procesar_nombre_pendiente(bot, message, user_id, pending)
    return false unless pending && pending[:step] == :waiting_name

    nombre = message.text
    stored = pending_registrations.delete(user_id) || {}
    email = stored[:email] || ''

    success, texto = perform_registration_and_text(nombre, email, user_id)
    bot.api.send_message(chat_id: message.chat.id, text: texto)
    mark_registered(user_id) if success
    true
  end

  def self.perform_registration_and_text(nombre, email, user_id)
    api_url = ENV['API_URL']
    sistema = SistemaCancha.new(ConectorApi.new(api_url))

    success = sistema.registrar(nombre, email, user_id.to_s)
    texto = if success
              'Registro exitoso!'
            else
              'Hubo un error en el registro. Por favor, intentá nuevamente más tarde.'
            end
    [success, texto]
  end

  def self.mostrar_dias_disponibles(bot, message, deporte, offset: 0)
    dias = generar_dias(offset)
    markup = construir_teclado_dias(dias, deporte, offset)

    bot.api.send_message(
      chat_id: message.message.chat.id,
      text: 'Seleccione el día',
      reply_markup: markup
    )
  end

  def self.generar_dias(offset)
    hoy = Date.today
    (0...5).map { |i| hoy + (i + offset) }
  end

  def self.construir_teclado_dias(dias, deporte, offset)
    boton = dias.map do |dia|
      [Telegram::Bot::Types::InlineKeyboardButton.new(
        text: dia.strftime('%d-%m-%Y'),
        callback_data: "dia:#{deporte}:#{dia.strftime('%d-%m-%Y')}"
      )]
    end

    boton << [Telegram::Bot::Types::InlineKeyboardButton.new(
      text: 'Mostrar más',
      callback_data: "dias:#{deporte}:#{offset}"
    )]

    Telegram::Bot::Types::InlineKeyboardMarkup.new(inline_keyboard: boton)
  end

  def self.mostrar_teclado_registro(bot, message)
    kb = [[
      Telegram::Bot::Types::InlineKeyboardButton.new(text: 'Registrarme', callback_data: 'register')
    ]]
    markup = Telegram::Bot::Types::InlineKeyboardMarkup.new(inline_keyboard: kb)

    bot.api.send_message(
      chat_id: message.chat.id,
      text: '¿Querés registrarte?',
      reply_markup: markup
    )
  end

  def self.construir_teclado_horarios(dia, deporte, offset: 0)
    botones = (9..19).map do |hora|
      Telegram::Bot::Types::InlineKeyboardButton.new(
        text: "#{hora}:00",
        callback_data: "hora:#{deporte}:#{dia}:#{hora}:00"
      )
    end

    filas = botones.each_slice(3).to_a
    filas << [Telegram::Bot::Types::InlineKeyboardButton.new(
      text: 'Mostrar más',
      callback_data: "horas:#{deporte}:#{dia}:#{offset}"
    )]

    Telegram::Bot::Types::InlineKeyboardMarkup.new(inline_keyboard: filas)
  end
end
# rubocop:enable Metrics/ClassLength
