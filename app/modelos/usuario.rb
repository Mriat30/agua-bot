class Usuario
  attr_reader :id, :username, :nombre, :email

  def initialize(id:, username:, nombre:, email:)
    @id = id
    @username = username
    @nombre = nombre
    @email = email
  end
end
