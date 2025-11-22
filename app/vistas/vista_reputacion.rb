class VistaReputacion < VistaBase
  def mostrar_reputacion(datos_reputacion)
    reputacion = datos_reputacion['reputacion']
    restringido = datos_reputacion['restringido']

    porcentaje = (reputacion * 100).round(0)

    if restringido
      icono = '⚠️'
      estado = "Estás restringido: tu reputación es menor o igual al 50% requerido. \n Actualmente no podés realizar reservas recurrentes y solo podés hacer una reserva única a la vez. \n Para poder aumentar tu reputación, tenés que asistir a tus reservas."
    else
      icono = '✅'
      estado = 'Tu cuenta está en buen estado'
    end

    mensaje = "#{icono} Tu reputación es del #{porcentaje}%\n\n #{estado}"

    mandar_mensaje(mensaje)
  end
end
