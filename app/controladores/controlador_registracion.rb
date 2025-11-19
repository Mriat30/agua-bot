require_relative 'controlador_base'
require "#{File.dirname(__FILE__)}/../../app/casos_de_uso/registracion_caso_de_uso"
require "#{File.dirname(__FILE__)}/../../lib/conector_api/errores_usuarios"
require_relative '../vistas/vista_registracion'

# rubocop:disable Metrics/ClassLength
class ControladorRegistracion < ControladorBase
  include Routing
  include ErroresUsuarios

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
    vista.mostrar_formulario_registro
  end

  def iniciar_registracion
    pedir_email
  end

  def pedir_email
    self.class.set_pending(user_id, { step: :waiting_email })
    vista.pedir_email
  end

  def procesar_mail(email)
    self.class.set_pending(user_id, { step: :waiting_name, email: })
    vista.pedir_nombre
  end

  def procesar_nombre(nombre)
    stored = self.class.clear_pending(user_id) || {}
    email = stored[:email] || ''

    registrar_usuario_y_notificar(nombre, email)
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

  private

  def registrar_usuario_y_notificar(nombre, email)
    self.class.sistema.registrar(nombre, email, user_id.to_s)
    vista.mostrar_registro_exitoso
    self.class.marcar_registrado(user_id)
  rescue StandardError => e
    manejar_error_registro(e, email)
  end

  def manejar_error_registro(error, email) # rubocop:disable Metrics/AbcSize
    case error
    when ErroresUsuarios::EmailYaTomadoError
      vista.mostrar_email_ya_tomado
      pedir_email
    when ErroresUsuarios::UsernameYaTomadoError
      vista.mostrar_username_ya_tomado
    when ErroresUsuarios::EmailFormatoInvalidoError
      vista.mostrar_email_invalido
      pedir_email
    when ErroresUsuarios::NombreSoloLetrasYEspaciosError
      vista.mostrar_nombre_invalido
      procesar_mail(email)
    when ErroresUsuarios::EmailRequeridoError, ErroresUsuarios::NombreRequeridoError, ErroresUsuarios::UsernameRequeridoError
      vista.mostrar_campos_requeridos
      iniciar_registracion
    when ErroresUsuarios::ErrorRegistroGenerico
      vista.mostrar_error_generico(error.message)
    else
      vista.mostrar_error_inesperado
    end
  end

  def vista
    @vista ||= VistaRegistracion.new(bot, message)
  end
end
# rubocop:enable Metrics/ClassLength
