class Cancha
  attr_reader :id, :descripcion, :deporte

  def initialize(id, descripcion = nil, deporte = nil)
    @id = id
    @descripcion = descripcion
    @deporte = deporte
  end
end
