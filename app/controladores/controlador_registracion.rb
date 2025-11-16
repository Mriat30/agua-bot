require_relative 'controlador_base'
require "#{File.dirname(__FILE__)}/../../app/casos_de_uso/registracion_caso_de_uso"

class ControladorRegistracion < ControladorBase
  include Routing

  on_response_to '¿Querés registrarte?' do |bot, mensaje|
    new(bot, mensaje).iniciar_registracion
  end

  on_response_to 'Decime tu email:' do |bot, mensaje|
    new(bot, mensaje).procesar_mail(mensaje.text)
    controlador.procesar_mail(mensaje.text)
  end

  on_response_to 'Decime tu nombre:' do |bot, mensaje|
    new(bot, mensaje).procesar_nombre(mensaje.text)
  end

  class << self
    def registraciones_pendientes
      @registraciones_pendientes ||= {}
    end

    def sistema
      @sistema ||= begin
        api_url = ENV['API_URL']
        RegistracionCasoDeUso.new(ConectorApiUsuarios.new(api_url))
      end
    end

    def usuarios_registrados
      @usuarios_registrados ||= {}
    end

    def registrado?(user_id)
      return true if usuarios_registrados[user_id]

      if sistema.usuario_registrado?(user_id.to_s)
        marcar_registrado(user_id)
        return true
      end
      false
    end

    def marcar_registrado(user_id)
      usuarios_registrados[user_id] = true
    end

    def pending_for(user_id)
      registraciones_pendientes[user_id]
    end

    def set_pending(user_id, data)
      registraciones_pendientes[user_id] = data
    end

    def clear_pending(user_id)
      registraciones_pendientes.delete(user_id)
    end
  end

  def mostrar_formulario_registro
    kb = [[
      Telegram::Bot::Types::InlineKeyboardButton.new(
        text: 'Registrarme',
        callback_data: 'register'
      )
    ]]
    markup = Telegram::Bot::Types::InlineKeyboardMarkup.new(inline_keyboard: kb)
    send_message('¿Querés registrarte?', reply_markup: markup)
  end

  def iniciar_registracion
    self.class.set_pending(user_id, { step: :waiting_email })
    send_message('Decime tu email:')
  end

  def procesar_mail(email)
    self.class.set_pending(user_id, { step: :waiting_name, email: })
    send_message('Decime tu nombre:')
  end

  def procesar_nombre(nombre)
    stored = self.class.clear_pending(user_id) || {}
    email = stored[:email] || ''

    success = sistema.registrar(nombre, email, user_id.to_s)

    texto = if success
              'Registro exitoso!'
            else
              'Hubo un error en el registro. Por favor, intentá nuevamente más tarde.'
            end

    send_message(texto)
    self.class.marcar_registrado(user_id) if success
    success
  end

  def manejar_registraciones_pendientes
    pending = self.class.pending_for(user_id)
    return false unless pending

    case pending[:step]
    when :waiting_email
      procesar_mail(message.text)
      true
    when :waiting_name
      procesar_nombre(message.text)
      true
    else
      false
    end
  end
end
