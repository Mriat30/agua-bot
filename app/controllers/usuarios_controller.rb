class UsuariosController
  def iniciar_registro(bot, message)
    user_id = message.from.id
    chat_id = message.message.chat.id
    Routes.pending_registrations[user_id] = { step: :waiting_email }
    bot.api.send_message(chat_id:, text: 'Decime tu email:')
  end

  def recibir_email(bot, message)
    user_id = message.from.id
    email = message.text
    Routes.pending_registrations[user_id] = { step: :waiting_name, email: }
    bot.api.send_message(chat_id: message.chat.id, text: 'Decime tu nombre:')
  end

  def registrar_usuario(bot, message)
    user_id = message.from.id
    nombre = message.text
    email = obtener_email_pendiente(user_id)

    success = registrar_en_sistema(nombre, email, user_id)
    texto = mensaje_registro(success)

    bot.api.send_message(chat_id: message.chat.id, text: texto)
    Routes.mark_registered(user_id) if success
  end

  private

  def obtener_email_pendiente(user_id)
    stored = Routes.pending_registrations.delete(user_id) || {}
    stored[:email] || ''
  end

  def registrar_en_sistema(nombre, email, user_id)
    api_url = ENV['API_URL']
    sistema = SistemaCancha.new(ConectorApi.new(api_url))
    sistema.registrar(nombre, email, user_id.to_s)
  end

  def mensaje_registro(success)
    if success
      'Registro exitoso!'
    else
      'Hubo un error en el registro. Por favor, intentá nuevamente más tarde.'
    end
  end
end
