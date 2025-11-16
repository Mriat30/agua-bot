# app/controladores/controlador_reservas.rb
require_relative 'controlador_base'
require_relative '../casos_de_uso/reservas_caso_de_uso'
require_relative '../vistas/vista_reservas'
require_relative '../../lib/conector_api'
require 'date'

# rubocop:disable Metrics/ClassLength
class ControladorReservas < ControladorBase
  include Routing

  def initialize(bot, mensaje)
    super(bot, mensaje)
    @caso_de_uso = ReservasCasoDeUso.new(ConectorApi.new(ENV['API_URL']))
  end

  def vista
    @vista ||= VistaReservas.new(@bot, @message)
  end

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

    _, deporte, cancha_id = datos.split(':', 3)

    controlador.mostrar_dias(deporte, cancha_id, offset: 0)
  end

  # Selección de día
  on_response_to 'Seleccione el día' do |bot, mensaje|
    controlador = new(bot, mensaje)
    datos = controlador.callback_data
    next unless datos

    if datos.start_with?('dias:')
      _, deporte, cancha_id, offset_str = datos.split(':', 4)
      controlador.mostrar_dias(deporte, cancha_id, offset: offset_str.to_i + 5)
    elsif datos.start_with?('dia:')
      _, deporte, cancha_id, dia = datos.split(':', 4)
      controlador.mostrar_horarios_opciones(deporte, cancha_id, dia)
    end
  end

  # Selección de horario
  on_response_to 'Seleccione el horario' do |bot, mensaje|
    controlador = new(bot, mensaje)
    datos = controlador.callback_data
    next unless datos&.start_with?('hora:')

    _, deporte, cancha_id, dia, hora_part, minuto_part = datos.split(':', 6)
    hora = "#{hora_part}:#{minuto_part}"

    controlador.confirmar_reserva(deporte, cancha_id, dia, hora, cancha_id)
  end

  # Cuando el usuario selecciona "cancelar_reserva" del menú
  on_response_to 'Menú' do |bot, mensaje|
    controlador = new(bot, mensaje)
    datos = controlador.callback_data
    next unless datos == 'cancelar_reserva'

    controlador.mostrar_opciones_cancelacion
  end

  # Cuando selecciona cancelar una reserva única
  on_response_to '¿Qué reserva deseas cancelar?' do |bot, mensaje|
    controlador = new(bot, mensaje)
    datos = controlador.callback_data
    next unless datos == 'cancelar_reserva_unica'

    controlador.mostrar_reservas_cancelables
  end

  # Cuando selecciona la reserva específica a cancelar
  on_response_to 'Tus reservas:' do |bot, mensaje|
    controlador = new(bot, mensaje)
    datos = controlador.callback_data
    next unless datos&.start_with?('cancelar_reserva:')

    reserva_id = datos.split(':', 2).last
    controlador.cancelar_reserva(reserva_id)
  end

  def mostrar_deportes
    deportes = sistema.deportes_disponibles
    opciones = deportes.map do |deporte|
      [Telegram::Bot::Types::InlineKeyboardButton.new(
        text: deporte.nombre,
        callback_data: "deporte:#{deporte.nombre}"
      )]
    end
    markup = Telegram::Bot::Types::InlineKeyboardMarkup.new(inline_keyboard: opciones)
    send_message('Seleccione el deporte', reply_markup: markup)
  end

  def mostrar_dias(deporte, cancha_id, offset: 0)
    dias = generar_dias(offset)
    markup = mostrar_dias_opciones(dias, deporte, cancha_id, offset)
    send_message('Seleccione el día', reply_markup: markup)
  end

  def mostrar_horarios_opciones(deporte, cancha_id, dia)
    fecha = Date.strptime(dia, '%d-%m-%Y')
    horarios = sistema.horarios_disponibles_cancha(cancha_id, fecha)

    reply_markup = generar_horarios_botones(horarios, dia, deporte, cancha_id)
    send_message('Seleccione el horario', reply_markup:)
  end

  def confirmar_reserva(deporte, _cancha_id, dia, hora, cancha_id)
    reserva_exitosa = @caso_de_uso.registrar_reserva(user_id.to_s, deporte, dia, hora, cancha_id)

    texto = if reserva_exitosa
              "✅ ¡Reserva realizada!\nDeporte: #{deporte}\nDía: #{dia}\nHora: #{hora} \nCancha: #{cancha_id}"
            else
              '❌ Turno ocupado, intente con otro horario.'
            end
    send_message(texto)
  end

  def mostrar_reservas
    reservas = @caso_de_uso.obtener_reservas_usuario(user_id.to_s)
    texto = @caso_de_uso.formatear_reservas(reservas)
    send_message("Tus reservas:\n\n#{texto}")
  end

  def mostrar_canchas(deporte)
    canchas = sistema.canchas_por_deporte(deporte)
    if canchas.nil? || canchas.empty?
      send_message("❌ No hay canchas disponibles para #{deporte}.")
      return
    end

    opciones = canchas.map do |c|
      [
        Telegram::Bot::Types::InlineKeyboardButton.new(
          text: (c['descripcion']).to_s,
          callback_data: "cancha:#{deporte}:#{c['id']}"
        )
      ]
    end
    markup = Telegram::Bot::Types::InlineKeyboardMarkup.new(inline_keyboard: opciones)
    send_message('Seleccione la cancha', reply_markup: markup)
  end

  def mostrar_opciones_cancelacion
    vista.mostrar_opciones_cancelacion
  end

  def mostrar_reservas_cancelables
    reservas = @caso_de_uso.obtener_reservas_usuario(user_id.to_s)
    vista.mostrar_reservas_cancelables(reservas)
  end

  def cancelar_reserva(reserva_id)
    @caso_de_uso.cancelar_reserva(reserva_id, user_id.to_s)
    vista.mostrar_confirmacion_cancelacion
  end

  private

  def generar_dias(offset)
    hoy = Date.today
    (0...5).map { |i| hoy + (i + offset) }
  end

  def generar_horarios_botones(horarios, dia, deporte, cancha_id)
    if horarios.empty?
      botones = [[
        Telegram::Bot::Types::InlineKeyboardButton.new(
          text: 'No hay horarios disponibles',
          callback_data: 'no_disponible'
        )
      ]]
      return Telegram::Bot::Types::InlineKeyboardMarkup.new(inline_keyboard: botones)
    end

    botones = horarios.map do |horario|
      Telegram::Bot::Types::InlineKeyboardButton.new(
        text: horario,
        callback_data: "hora:#{deporte}:#{cancha_id}:#{dia}:#{horario}"
      )
    end

    filas = botones.each_slice(3).to_a
    Telegram::Bot::Types::InlineKeyboardMarkup.new(inline_keyboard: filas)
  end

  def mostrar_dias_opciones(dias, deporte, cancha_id, offset)
    botones = dias.map do |dia|
      [Telegram::Bot::Types::InlineKeyboardButton.new(
        text: dia.strftime('%d-%m-%Y'),
        callback_data: "dia:#{deporte}:#{cancha_id}:#{dia.strftime('%d-%m-%Y')}"
      )]
    end
    botones << [Telegram::Bot::Types::InlineKeyboardButton.new(
      text: 'Mostrar más',
      callback_data: "dias:#{deporte}:#{cancha_id}:#{offset}"
    )]
    Telegram::Bot::Types::InlineKeyboardMarkup.new(inline_keyboard: botones)
  end
end
# rubocop:enable Metrics/ClassLength
