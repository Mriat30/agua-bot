require 'ostruct'

class ConectorApi
  def initialize(api_url)
    @api_url = api_url
  end

  def registrar_cliente(mail, nombre, username)
    body = { mail:, nombre:, username: }
    respuesta = Faraday.post("#{@api_url}/usuarios") do |req|
      req.headers['Content-Type'] = 'application/json'
      req.body = body.to_json
    end
    return true if respuesta.status == 201

    raise StandardError
  end

  def registrar_usuario(email:, nombre:, username: nil)
    registrar_cliente(email, nombre, username || email)
  end

  def usuario_registrado?(username)
    respuesta = Faraday.get("#{@api_url}/usuarios/#{username}") do |req|
      req.headers['Content-Type'] = 'application/json'
    end
    respuesta.status == 200
  rescue StandardError
    false
  end

  def deportes_disponibles
    respuesta = Faraday.get("#{@api_url}/deportes") do |req|
      req.headers['Content-Type'] = 'application/json'
    end
    if respuesta.status == 200
      parseado = JSON.parse(respuesta.body)
      Array(parseado['deportes'] || [])
    else
      raise StandardError
    end
  rescue StandardError
    []
  end

  def registrar_reserva(username, deporte, fecha, horario)
    respuesta = Faraday.post("#{@api_url}/reservas") do |req|
      req.headers['Content-Type'] = 'application/json'
      req.body = { username:, deporte:, fecha:, hora: horario }.to_json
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

  def horarios_disponibles(deporte, fecha)
    fecha_param = format_fecha(fecha)

    respuesta = Faraday.get("#{@api_url}/deportes/#{deporte}/disponibilidad") do |req|
      req.headers['Content-Type'] = 'application/json'
      req.params['fecha'] = fecha_param
    end

    return [] unless respuesta.status == 200

    parseado = JSON.parse(respuesta.body)
    extract_horarios(parseado)
  rescue StandardError
    []
  end

  private

  def format_fecha(fecha)
    fecha.respond_to?(:strftime) ? fecha.strftime('%Y-%m-%d') : fecha.to_s
  end

  def extract_horarios(parseado)
    horarios = Array(parseado['horarios'] || [])
    horarios.map { |h| h.is_a?(Hash) ? h['hora'] : h }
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
