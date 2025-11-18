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
    @parts[2]&.to_i
  end

  def dia
    @parts[3]
  end

  def offset
    @parts[3]&.to_i || 0
  end

  def hora
    # Para reservas recurrentes: "hora_rec:Futbol:1:Lunes:10:00"
    # Para reservas únicas: "hora:Futbol:1:01-01-2024:10:00"
    return nil unless @parts[4] && @parts[5]

    "#{@parts[4]}:#{@parts[5]}"
  end

  def reserva_id
    @parts[1]&.to_i
  end

  def valido?
    @parts.any? && !tipo.nil? && !tipo.empty?
  end

  def tipo?(expected_type)
    tipo == expected_type
  end

  def empieza_con?(prefix)
    puts "Checking if '#{raw_data}' starts with '#{prefix}'"
    raw_data.start_with?(prefix)
  end

  def recurrente?
    tipo&.end_with?('_rec')
  end

  def to_h
    {
      raw: raw_data,
      tipo:,
      parts: @parts,
      recurrente: recurrente?
    }
  end
end
