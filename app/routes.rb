require "#{File.dirname(__FILE__)}/../lib/routing"
require "#{File.dirname(__FILE__)}/../lib/version"
require "#{File.dirname(__FILE__)}/../lib/conector_api"
require "#{File.dirname(__FILE__)}/../lib/sistema_cancha"
require_relative 'controladores/controlador_registracion'
require_relative 'controladores/controlador_menu'
require_relative 'controladores/controlador_reservas'

class Routes
  include Routing

  # Comando de versión
  on_message '/version' do |bot, mensaje|
    bot.api.send_message(chat_id: mensaje.chat.id, text: Version.current)
  end

  # Inicio del proceso de registro
  on_response_to '¿Querés registrarte?' do |bot, mensaje|
    controlador = ControladorRegistracion.new(bot, mensaje)
    controlador.iniciar_registracion
  end

  # Procesamiento de email
  on_response_to 'Decime tu email:' do |bot, mensaje|
    controlador = ControladorRegistracion.new(bot, mensaje)
    controlador.procesar_mail(mensaje.text)
  end

  # Procesamiento de nombre
  on_response_to 'Decime tu nombre:' do |bot, mensaje|
    controlador = ControladorRegistracion.new(bot, mensaje)
    controlador.procesar_nombre(mensaje.text)
  end

  # Menú principal - opción reservar
  on_response_to 'Menú' do |bot, mensaje|
    controlador = ControladorReservas.new(bot, mensaje)
    next unless controlador.callback_data == 'reservar'

    controlador.mostrar_deportes
  end

  # Selección de deporte
  on_response_to 'Seleccione el deporte' do |bot, mensaje|
    controlador = ControladorReservas.new(bot, mensaje)
    datos = controlador.callback_data
    next unless datos&.start_with?('deporte:')

    deporte = datos.split(':', 2).last
    controlador.mostrar_dias(deporte, offset: 0)
  end

  # Selección de día
  on_response_to 'Seleccione el día' do |bot, mensaje|
    controlador = ControladorReservas.new(bot, mensaje)
    datos = controlador.callback_data
    next unless datos

    if datos&.start_with?('dias:')
      # Mostrar más días
      _, deporte, offset_str = datos.split(':')
      offset = offset_str.to_i + 5
      controlador.mostrar_dias(deporte, offset:)
    elsif datos&.start_with?('dia:')
      # Usuario seleccionó un día específico
      _, deporte, dia = datos.split(':', 3)
      controlador.mostrar_horarios(deporte, dia, offset: 0)
    end
  end

  # Selección de horario
  on_response_to 'Seleccione el horario' do |bot, mensaje|
    controlador = ControladorReservas.new(bot, mensaje)
    datos = controlador.callback_data
    next unless datos&.start_with?('hora:')

    _, deporte, dia, hora_part, minuto_part = datos.split(':', 5)
    hora = "#{hora_part}:#{minuto_part}"

    controlador.confirmar_reserva(deporte, dia, hora)
  end

  # Manejo de mensajes por defecto
  default do |bot, mensaje|
    controlador = ControladorRegistracion.new(bot, mensaje)

    # Intentar procesar registro pendiente
    unless controlador.manejar_registraciones_pendientes
      # Si está registrado, mostrar menú
      if ControladorRegistracion.registrado?(mensaje.from.id)
        controlador_menu = ControladorMenu.new(bot, mensaje)
        controlador_menu.mostrar
      else
        # Si no está registrado, mostrar formulario de registro
        controlador.mostrar_formulario_registro
      end
    end
  end
end
