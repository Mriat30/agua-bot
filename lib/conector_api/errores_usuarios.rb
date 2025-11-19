# Excepciones específicas para el registro de usuarios
module ErroresUsuarios
  class EmailYaTomadoError < StandardError; end
  class UsernameYaTomadoError < StandardError; end
  class EmailRequeridoError < StandardError; end
  class EmailFormatoInvalidoError < StandardError; end
  class NombreRequeridoError < StandardError; end
  class NombreSoloLetrasYEspaciosError < StandardError; end
  class UsernameRequeridoError < StandardError; end
  class ErrorRegistroGenerico < StandardError; end
end
