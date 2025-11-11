# app/controladores/controlador_menu.rb
require_relative 'controlador_base'
require_relative 'controlador_reservas'

class ControladorMenu < ControladorBase
  include Routing

  # Menú principal - opción reservar
  on_response_to 'Menú' do |bot, mensaje|
    controlador = ControladorReservas.new(bot, mensaje)
    next unless controlador.callback_data == 'reservar'

    controlador.mostrar_deportes
  end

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
