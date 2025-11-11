# app/controladores/controlador_reservas.rb
require_relative 'controlador_base'
require 'date'

class ControladorReservas < ControladorBase
  def mostrar_deportes
    deportes = sistema.deportes_disponibles

    opciones = deportes.map do |deporte|
      [Telegram::Bot::Types::InlineKeyboardButton.new(
        text: deporte,
        callback_data: "deporte:#{deporte}"
      )]
    end
    markup = Telegram::Bot::Types::InlineKeyboardMarkup.new(inline_keyboard: opciones)

    send_message('Seleccione el deporte', reply_markup: markup)
  end

  def mostrar_dias(deporte, offset: 0)
    dias = generar_dias(offset)
    markup = mostrar_dias_opciones(dias, deporte, offset)

    send_message('Seleccione el día', reply_markup: markup)
  end

  def mostrar_horarios(deporte, dia, offset: 0)
    markup = mostrar_horarios_opciones(dia, deporte, offset:)

    send_message('Seleccione el horario', reply_markup: markup)
  end

  def confirmar_reserva(deporte, dia, hora)
    reserva_exitosa = sistema.registrar_reserva(user_id.to_s, deporte, dia, hora)

    texto = if reserva_exitosa
              "✅ ¡Reserva realizada!\nDeporte: #{deporte}\nDía: #{dia}\nHora: #{hora}"
            else
              '❌ No se pudo realizar la reserva. Intentá nuevamente más tarde.'
            end

    send_message(texto)
  end

  private

  def generar_dias(offset)
    hoy = Date.today
    (0...5).map { |i| hoy + (i + offset) }
  end

  def mostrar_dias_opciones(dias, deporte, offset)
    botones = dias.map do |dia|
      [Telegram::Bot::Types::InlineKeyboardButton.new(
        text: dia.strftime('%d-%m-%Y'),
        callback_data: "dia:#{deporte}:#{dia.strftime('%d-%m-%Y')}"
      )]
    end

    botones << [Telegram::Bot::Types::InlineKeyboardButton.new(
      text: 'Mostrar más',
      callback_data: "dias:#{deporte}:#{offset}"
    )]

    Telegram::Bot::Types::InlineKeyboardMarkup.new(inline_keyboard: botones)
  end

  def mostrar_horarios_opciones(dia, deporte, offset: 0)
    botones = (9..21).map do |hora|
      hora_formateada = format('%02d:00', hora)
      Telegram::Bot::Types::InlineKeyboardButton.new(
        text: hora_formateada,
        callback_data: "hora:#{deporte}:#{dia}:#{hora_formateada}"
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
