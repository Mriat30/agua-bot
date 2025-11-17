# app/parsers/callback_data_parser.rb
class ReservasCallbackParser
  attr_reader :raw_data

  def initialize(callback_data)
    @raw_data = callback_data
    @parts = callback_data.to_s.split(':')
  end

  def tipo
    @parts[0]
  end

  def deporte
    @parts[1]
  end

  def cancha_id
    @parts[2]
  end

  def dia
    @parts[3]
  end

  def offset
    @parts[3]&.to_i || 0
  end

  def hora
    return nil unless @parts[4] && @parts[5]

    "#{@parts[4]}:#{@parts[5]}"
  end

  def reserva_id
    @parts[1]
  end

  def valido?
    @parts.any? && !tipo.nil? && !tipo.empty?
  end

  def tipo?(expected_type)
    tipo == expected_type
  end

  def empieza_con?(prefix)
    raw_data.start_with?(prefix)
  end

  def to_h
    {
      raw: raw_data,
      tipo:,
      parts: @parts
    }
  end
end
