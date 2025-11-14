require 'json'
require 'ostruct'
require 'date'
require 'faraday'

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
end
