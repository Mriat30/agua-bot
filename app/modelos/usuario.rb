class Usuario
  attr_reader :id, :username, :nombre, :email

  def initialize(username, nombre = nil, email = nil)
    @username = username
    @nombre = nombre
    @email = email
  end
end
