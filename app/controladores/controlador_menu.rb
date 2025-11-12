# ruby
# file: app/controladores/controlador_menu.rb
require_relative 'controlador_base'
require_relative 'controlador_reservas'

class ControladorMenu < ControladorBase
  include Routing

  # Menú principal - opción reservar o ver mis reservas
  on_response_to 'Menú' do |bot, mensaje|
    controlador = ControladorReservas.new(bot, mensaje)
    case controlador.callback_data
    when 'reservar'
      controlador.mostrar_deportes
    when 'mis_reservas'
      controlador.mostrar_reservas
    end
  end

  def mostrar
    keyboard = [
      [
        Telegram::Bot::Types::InlineKeyboardButton.new(
          text: 'Reservar',
          callback_data: 'reservar'
        )
      ],
      [
        Telegram::Bot::Types::InlineKeyboardButton.new(
          text: 'Mis reservas',
          callback_data: 'mis_reservas'
        )
      ]
    ]
    markup = Telegram::Bot::Types::InlineKeyboardMarkup.new(inline_keyboard: keyboard)

    send_message('Menú', reply_markup: markup)
  end
end
