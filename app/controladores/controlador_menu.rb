# app/controladores/controlador_menu.rb
require_relative 'controlador_base'

class ControladorMenu < ControladorBase
  def mostrar
    keyboard = [[
      Telegram::Bot::Types::InlineKeyboardButton.new(
        text: 'Reservar',
        callback_data: 'reservar'
      )
    ]]
    markup = Telegram::Bot::Types::InlineKeyboardMarkup.new(inline_keyboard: keyboard)

    send_message('Menú', reply_markup: markup)
  end
end
