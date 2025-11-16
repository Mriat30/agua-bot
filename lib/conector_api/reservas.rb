require 'json'
require 'ostruct'
require 'date'
require 'faraday'
require_relative '../../app/modelos/reserva'

class ConectorApiReservas
  def initialize(api_url)
    @api_url = api_url
  end

  # obtener reservas de un usuario
  def reservas_usuario(username)
    respuesta = Faraday.get("#{@api_url}/usuarios/#{username}/reservas") do |req|
      req.headers['Content-Type'] = 'application/json'
    end

    return [] unless respuesta.status == 200

    parseado = JSON.parse(respuesta.body)
    Array(parseado)
  rescue StandardError
    []
  end

  def construir_reserva(parseado)
    fecha_str = parseado['fecha_hora']
    fecha_y_hora = begin
      if fecha_str =~ /\A\d{2}-\d{2}-\d{4} \d{2}:\d{2}\z/
        DateTime.strptime(fecha_str, '%d-%m-%Y %H:%M')
      else
        DateTime.parse(fecha_str.to_s)
      end
    rescue ArgumentError, TypeError
      nil
    end

    OpenStruct.new(
      id: parseado['id'],
      cancha_id: parseado['cancha_id'] || parseado['cancha'],
      usuario: parseado['usuario'],
      deporte: parseado['deporte'],
      fecha_y_hora:,
      mensaje: parseado['mensaje']
    )
  end

  def registrar_reserva(username, deporte, fecha, horario, cancha)
    body = { 'username' => username, 'deporte' => deporte, 'fecha' => fecha, 'hora' => horario, 'cancha' => cancha }
    respuesta = Faraday.post("#{@api_url}/reservas") do |req|
      req.headers['Content-Type'] = 'application/json'
      req.body = body.to_json
    end
    if respuesta.status == 201
      parseado = JSON.parse(respuesta.body)
      construir_reserva(parseado)
    elsif respuesta.status == 409
      false
    else
      raise StandardError
    end
  end

  def actualizar_estado_reserva(reserva)
    body = { 'estado' => reserva.estado, 'username' => reserva.username }
    respuesta = Faraday.patch("#{@api_url}/reservas/#{reserva.id}") do |req|
      req.headers['Content-Type'] = 'application/json'
      req.body = body.to_json
    end
    respuesta.status == 200
  end

  def cancelar_reserva(username, reserva_id)
    respuesta = Faraday.patch("#{@api_url}/reservas/#{reserva_id}") do |req|
      req.headers['Content-Type'] = 'application/json'
      req.body = { username:, estado: 'cancelada' }.to_json
    end

    case respuesta.status
    when 200
      true
    when 409
      raise Reserva::ReservaNoCancelableError
    else
      false
    end
  end
end
