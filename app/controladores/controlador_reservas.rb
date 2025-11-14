# app/controladores/controlador_reservas.rb
require_relative 'controlador_base'
require_relative '../reservas_caso_de_uso'
require 'date'

# rubocop:disable Metrics/ClassLength
class ControladorReservas < ControladorBase
  include Routing

  # Selección de deporte
  on_response_to 'Seleccione el deporte' do |bot, mensaje|
    controlador = new(bot, mensaje)
    datos = controlador.callback_data
    next unless datos&.start_with?('deporte:')

    deporte = datos.split(':', 2).last
    controlador.mostrar_canchas(deporte)
  end

  # Selección de cancha
  on_response_to 'Seleccione la cancha' do |bot, mensaje|
    controlador = new(bot, mensaje)
    datos = controlador.callback_data
    next unless datos&.start_with?('cancha:')

    _, deporte, _cancha_id = datos.split(':', 3)

    controlador.mostrar_dias(deporte, offset: 0)
  end

  # Selección de día
  on_response_to 'Seleccione el día' do |bot, mensaje|
    controlador = new(bot, mensaje)
    datos = controlador.callback_data
    next unless datos

    if datos.start_with?('dias:')
      _, deporte, offset_str = datos.split(':')
      controlador.mostrar_dias(deporte, offset: offset_str.to_i + 5)
    elsif datos.start_with?('dia:')
      _, deporte, dia = datos.split(':', 3)
      controlador.mostrar_horarios(deporte, dia, offset: 0)
    end
  end

  # Selección de horario
  on_response_to 'Seleccione el horario' do |bot, mensaje|
    controlador = new(bot, mensaje)
    datos = controlador.callback_data
    next unless datos&.start_with?('hora:')

    _, deporte, dia, hora_part, minuto_part = datos.split(':', 5)
    hora = "#{hora_part}:#{minuto_part}"

    controlador.confirmar_reserva(deporte, dia, hora)
  end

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
    caso = ReservasCasoDeUso.new(api_url: ENV['API_URL'] || 'http://fake_url.com')
    reserva_exitosa = caso.registrar_reserva(user_id.to_s, deporte, dia, hora)

    texto = if reserva_exitosa
              "✅ ¡Reserva realizada!\nDeporte: #{deporte}\nDía: #{dia}\nHora: #{hora}"
            else
              '❌ Turno ocupado, intente con otro horario.'
            end
    send_message(texto)
  end

  def mostrar_reservas
    caso = ReservasCasoDeUso.new(api_url: ENV['API_URL'] || 'http://fake_url.com')
    reservas = caso.obtener_reservas_usuario(user_id.to_s)
    texto = caso.formatear_reservas(reservas)
    send_message("Tus reservas:\n\n#{texto}")
  end

  def mostrar_canchas(deporte)
    canchas = sistema.canchas_por_deporte(deporte)
    opciones = canchas.map do |cancha|
      [Telegram::Bot::Types::InlineKeyboardButton.new(
        text: cancha['nombre'],
        callback_data: "cancha:#{deporte}:#{cancha['id']}"
      )]
    end

    markup = Telegram::Bot::Types::InlineKeyboardMarkup.new(
      inline_keyboard: opciones
    )
    send_message('Seleccione la cancha', reply_markup: markup)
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
  # rubocop:enable Metrics/ClassLength
end
