require 'ostruct'
require 'json'
require 'date'
require 'faraday'
require_relative 'conector_api/reservas'
require_relative '../app/dominio/deporte'
require_relative 'conector_api/usuarios'
require_relative 'conector_api/deportes'

class ConectorApi
  def initialize(api_url)
    @api_url = api_url
    @reservas = ConectorApiReservas.new(api_url)
    @usuarios = ConectorApiUsuarios.new(api_url)
    @deportes = ConectorApiDeportes.new(api_url)
  end

  def reservas_usuario(username)
    @reservas.reservas_usuario(username)
  end

  def registrar_cliente(mail, nombre, username)
    @usuarios.registrar_cliente(mail, nombre, username)
  end

  def registrar_usuario(email:, nombre:, username: nil)
    registrar_cliente(email:, nombre:, username:)
  end

  def usuario_registrado?(username)
    @usuarios.usuario_registrado?(username)
  end

  def deportes_disponibles
    @deportes.deportes_disponibles
  end

  def canchas_por_deporte(deporte)
    @deportes.canchas_por_deporte(deporte)
  end

  def horarios_disponibles(deporte, fecha)
    @deportes.horarios_disponibles(deporte, fecha)
  end

  def horarios_disponibles_cancha(cancha_id, fecha)
    @deportes.horarios_disponibles_cancha(cancha_id, fecha)
  end

  def registrar_reserva(username, deporte, fecha, horario, cancha)
    @reservas.registrar_reserva(username, deporte, fecha, horario, cancha)
  end

  def cancelar_reserva(username, reserva_id)
    @reservas.cancelar_reserva(username, reserva_id)
  end

  private

  def format_fecha(fecha)
    fecha.respond_to?(:strftime) ? fecha.strftime('%Y-%m-%d') : fecha.to_s
  end

  def extract_horarios_disponibles(parseado)
    horarios = Array(parseado['horarios_disponibles'] || [])
    horarios.map { |h| h.is_a?(Hash) ? h['hora'] : h }
  end

  def extract_horarios(parseado)
    horarios = Array(parseado['horarios'] || [])
    horarios.map { |h| h.is_a?(Hash) ? h['hora'] : h }
  end
end
