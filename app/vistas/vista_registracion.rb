require_relative 'vista_base'

class VistaRegistracion < VistaBase
  def mostrar_formulario_registro
    boton = crear_boton('Registrarme', 'register')
    teclado = crear_teclado([[boton]])
    mandar_mensaje('¿Querés registrarte?', reply_markup: teclado)
  end

  def pedir_email
    mandar_mensaje('Decime tu email:')
  end

  def pedir_nombre
    mandar_mensaje('Decime tu nombre:')
  end

  def mostrar_registro_exitoso
    mandar_mensaje('Registro exitoso!')
  end

  def mostrar_email_ya_tomado
    mandar_mensaje('❌ El email ya está registrado. Por favor, usá otro email.')
  end

  def mostrar_username_ya_tomado
    mandar_mensaje('❌ Este usuario de Telegram ya está registrado.')
  end

  def mostrar_email_invalido
    mandar_mensaje('❌ El formato del email es inválido. Por favor, ingresá un email válido.')
  end

  def mostrar_nombre_invalido
    mandar_mensaje('❌ El nombre solo puede contener letras y espacios.')
  end

  def mostrar_campos_requeridos
    mandar_mensaje('❌ Todos los campos son requeridos. Intentemos de nuevo.')
  end

  def mostrar_error_generico(mensaje)
    mandar_mensaje("❌ #{mensaje}")
  end

  def mostrar_error_inesperado
    mandar_mensaje('❌ Hubo un error inesperado. Por favor, intentá nuevamente más tarde.')
  end
end
