class VistaReputacion < VistaBase
  def mostrar_reputacion(datos_reputacion)
    reputacion = datos_reputacion['reputacion']

    porcentaje = (reputacion * 100).round(0)

    icono = '✅'
    estado = 'Tu cuenta está en buen estado'

    mensaje = "#{icono} Tu reputación es del #{porcentaje}% #{estado}"

    mandar_mensaje(mensaje)
  end
end
