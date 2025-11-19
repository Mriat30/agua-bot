# app/parsers/reservas_callback_parser.rb
class ReservasCallbackParser
  attr_reader :raw_data

  def initialize(callback_data)
    @raw_data = callback_data
    @parts = callback_data.to_s.split(':')
  end

  def tipo
    @parts[0]
  end

  # El tipo de reserva ahora está en la posición 1
  def tipo_reserva
    @parts[1]
  end

  def deporte
    # Para callbacks con tipo_reserva: posición 2
    # Para callbacks sin tipo_reserva: posición 1
    tiene_tipo_reserva? ? @parts[2] : @parts[1]
  end

  def cancha_id
    # Para callbacks con tipo_reserva: posición 3
    # Para callbacks sin tipo_reserva: posición 2
    indice = tiene_tipo_reserva? ? 3 : 2
    @parts[indice]&.to_i
  end

  def dia
    # Para callbacks con tipo_reserva: posición 4
    # Para callbacks sin tipo_reserva: posición 3
    tiene_tipo_reserva? ? @parts[4] : @parts[3]
  end

  def offset
    dia&.to_i || 0
  end

  def hora
    # Para reservas con tipo: "hora:recurrente:Futbol:1:Lunes:10:00"
    # Para reservas sin tipo: "hora:Futbol:1:01-01-2024:10:00"
    base_index = tiene_tipo_reserva? ? 5 : 4
    return nil unless @parts[base_index] && @parts[base_index + 1]

    "#{@parts[base_index]}:#{@parts[base_index + 1]}"
  end

  def reserva_id
    @parts[1]&.to_i
  end

  def valido?
    @parts.any? && !tipo.nil? && !tipo.empty?
  end

  def tipo?(expected_type)
    puts "Comparando tipo '#{tipo}' con esperado '#{expected_type}'"
    tipo == expected_type
  end

  def empieza_con?(prefix)
    puts "Verificando si '#{raw_data}' empieza con '#{prefix}'"
    raw_data.start_with?(prefix)
  end

  def recurrente?
    tipo_reserva == 'recurrente'
  end

  def unica?
    tipo_reserva == 'unica'
  end

  private

  def tiene_tipo_reserva?
    # Verificar si el callback tiene formato con tipo_reserva
    # Los tipos válidos son: deporte, cancha, dia, dia_semana, hora, dias
    tipos_con_reserva = %w[deporte cancha dia dia_semana hora dias]
    tipos_con_reserva.include?(tipo) && %w[unica recurrente].include?(@parts[1])
  end

  def to_h
    {
      raw: raw_data,
      tipo:,
      tipo_reserva:,
      parts: @parts,
      recurrente: recurrente?
    }
  end
end
