class VistaReputacion < VistaBase
  def mostrar_reputacion(datos_reputacion)
    reputacion = datos_reputacion['reputacion']
    restringido = datos_reputacion['restringido']

    porcentaje = (reputacion * 100).round(0)

    if restringido
      icono = '⚠️'
      estado = 'Estás restringido temporalmente'
    else
      icono = '✅'
      estado = 'Tu cuenta está en buen estado'
    end

    mensaje = "#{icono} Tu reputación es del #{porcentaje}%\n #{estado}"

    mandar_mensaje(mensaje)
  end
end
