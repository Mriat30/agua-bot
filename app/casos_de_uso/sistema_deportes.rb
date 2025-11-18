class SistemaDeportes
  def initialize(conector)
    @conector = conector
  end

  def deportes_disponibles
    deportes = @conector.deportes_disponibles
    deportes.select(&:activo)
  end
end
