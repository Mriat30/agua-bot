class ReservasAbiertasCallbackParser
  def initialize(callback_data)
    @callback_data = callback_data
    @partes = callback_data.to_s.split(':')
  end

  def valido?
    @partes.any?
  end

  def empieza_con?(prefijo)
    @callback_data.to_s.start_with?(prefijo)
  end

  def deporte
    case @partes[0]
    when 'inscripcion_deporte', 'inscripcion_cancha', 'inscripcion_dia', 'inscripcion_dias'
      @partes[1]
    end
  end

  def cancha_id
    case @partes[0]
    when 'inscripcion_cancha', 'inscripcion_dia', 'inscripcion_dias'
      @partes[2]
    when 'inscribir_reserva'
      @partes[2]
    end
  end

  def dia
    case @partes[0]
    when 'inscripcion_dia'
      @partes[3]
    end
  end

  def offset
    case @partes[0]
    when 'inscripcion_dias'
      @partes[3].to_i
    else
      0
    end
  end

  def reserva_id
    @partes[0] == 'inscribir_reserva' ? @partes[1] : nil
  end

  def fecha
    @partes[0] == 'inscribir_reserva' ? @partes[3] : nil
  end

  def hora
    @partes[0] == 'inscribir_reserva' ? @partes[4] : nil
  end
end
