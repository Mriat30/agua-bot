# app/controladores/controlador_mis_reservas.rb
require_relative '../controlador_base'
require_relative '../../vistas/vista_mis_reservas'
require_relative '../../casos_de_uso/reservas_caso_de_uso'

class ControladorMisReservas < ControladorBase
  include Routing

  def initialize(bot, mensaje)
    super(bot, mensaje)
    @caso_de_uso = ReservasCasoDeUso.new(conector_api_reservas)
  end

  def vista
    @vista = VistaMisReservas.new(@bot, @message)
  end

  def mostrar_reservas
    vista.mostrar_menu_reservas
  end

  # Reservas únicas
  def mostrar_reservas_unicas
    reservas = @caso_de_uso.obtener_reservas_usuario(user_id.to_s)
    vista.mostrar_reservas(reservas)
  end

  # Reservas recurrentes
  def mostrar_reservas_recurrentes
    reservas = @caso_de_uso.obtener_reservas_recurrentes_usuario(user_id.to_s)
    vista.mostrar_reservas(reservas)
  end

  def mostrar_reservas_abiertas
    reservas = @caso_de_uso.obtener_reservas_abiertas_usuario(user_id.to_s)
    vista.mostrar_reservas_abiertas(reservas)
  end
end
