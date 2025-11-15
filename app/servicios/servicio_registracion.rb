require_relative '../repositorios/repositorio_usuarios'

class ServicioRegistracion
  attr_reader :repositorio_usuarios

  def initialize(repositorio_usuarios)
    @repositorio_usuarios = repositorio_usuarios
    @registraciones_pendientes = {}
  end

  def registrado?(telegram_id)
    repositorio_usuarios.existe?(telegram_id.to_s)
  end

  def iniciar_registro(telegram_id)
    @registraciones_pendientes[telegram_id] = { step: :waiting_email }
  end

  def guardar_email(telegram_id, email)
    @registraciones_pendientes[telegram_id] = { step: :waiting_name, email: }
  end

  def completar_registro(telegram_id, nombre)
    pending = @registraciones_pendientes.delete(telegram_id)
    return false unless pending

    email = pending[:email]
    repositorio_usuarios.registrar(
      nombre:,
      email:,
      telegram_id: telegram_id.to_s
    )
  end

  def pendiente_para(telegram_id)
    @registraciones_pendientes[telegram_id]
  end
end
