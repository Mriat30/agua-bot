class MenuController
  def mostrar_menu(bot, message)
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

  def mostrar_teclado_registro(bot, message)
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
end
