require 'ostruct'
require 'json'
require 'date'
require 'faraday'
require 'semantic_logger'
require_relative 'conector_api/reservas'
require_relative '../app/modelos/deporte'
require_relative 'conector_api/usuarios'
require_relative 'conector_api/deportes'

class ConectorApi
  def initialize(api_url, logger = nil)
    @api_url = api_url
    @logger = logger || SemanticLogger['ConectorApi']
    @reservas = ConectorApiReservas.new(api_url, @logger)
    @usuarios = ConectorApiUsuarios.new(api_url, @logger)
    @deportes = ConectorApiDeportes.new(api_url, @logger)
  end

  def reservas_usuario(username)
    @reservas.reservas_usuario(username)
  end

  def registrar_usuario(mail, nombre, username)
    @usuarios.registrar_usuario(mail, nombre, username)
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

  def horarios_disponibles_cancha_recurrente(cancha_id, dia)
    @deportes.horarios_disponibles_cancha_recurrente(cancha_id, dia)
  end

  def horarios_disponibles_cancha_abierta(cancha_id, fecha)
    @deportes.horarios_disponibles_cancha_abierta(cancha_id, fecha)
  end

  def registrar_reserva(username, deporte, fecha, horario, cancha)
    @reservas.registrar_reserva(username, deporte, fecha, horario, cancha)
  end

  def cancelar_reserva(reserva_id, username)
    @reservas.cancelar_reserva(username, reserva_id)
  end

  def reservas_cancelables_por_usuario(username)
    @reservas.reservas_cancelables_por_usuario(username)
  end

  def registrar_reserva_recurrente(username, deporte, dia_semana, hora, cancha_id)
    @reservas.registrar_reserva_recurrente(username, deporte, dia_semana, hora, cancha_id)
  end

  def reservas_recurrentes_usuario(username)
    @reservas.reservas_recurrentes_usuario(username)
  end

  def reservas_abiertas_cancelables_por_usuario(username)
    @reservas.reservas_abiertas_cancelables_por_usuario(username)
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
