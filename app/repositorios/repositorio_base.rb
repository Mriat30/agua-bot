class RepositorioBase
  attr_reader :conector_api

  def initialize(conector_api)
    @conector_api = conector_api
  end
end
