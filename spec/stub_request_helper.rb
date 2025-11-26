require 'spec_helper'
require 'webmock/rspec'

class StubRequestHelper # rubocop:disable Metrics/ClassLength
  include WebMock::API
  def initialize(api_url = 'http://fake_url.com', fake_token = 'fake_token')
    @api_url = api_url
    @fake_token = fake_token
  end

  def stub_horarios_disponibles_cancha(cancha_id, fecha, horarios = ['09:00', '10:00', '11:00'])
    fecha_param = fecha.respond_to?(:strftime) ? fecha.strftime('%Y-%m-%d') : fecha.to_s

    stub_request(:get, "#{@api_url}/canchas/#{cancha_id}/disponibles")
      .with(query: { 'fecha' => fecha_param })
      .to_return(
        status: 200,
        body: { horarios_disponibles: horarios }.to_json,
        headers: { 'Content-Type' => 'application/json' }
      )
  end

  def stub_request_telegram_llamadas_genericas
    stub_request(:any, "https://api.telegram.org/bot#{@fake_token}/getUpdates")
      .to_return(status: 200, body: '{}', headers: {})
    stub_request(:post, "https://api.telegram.org/bot#{@fake_token}/sendMessage")
      .to_return(status: 200, body: '{}', headers: {})
  end

  def stub_notificacion_telegram(user_ids)
    Array(user_ids).each do |user_id|
      stub_request(:post, "https://api.telegram.org/bot#{@fake_token}/sendMessage")
        .with(body: hash_including('chat_id' => user_id, 'text' => /La reserva abierta está completa/i))
        .to_return(status: 200, body: { ok: true }.to_json, headers: { 'Content-Type' => 'application/json' })
    end
  end

  def stub_reserva_abierta_disponible(reserva_id, cancha_id, fecha, hora = '18:00')
    stub_request(:get, "#{@api_url}/reservas/abiertas?cancha_id=#{cancha_id}&fecha=#{fecha}")
      .to_return(
        status: 200,
        body: {
          'horarios_disponibles' => [{
            'reserva_id' => reserva_id,
            'hora' => hora
          }]
        }.to_json,
        headers: { 'Content-Type' => 'application/json' }
      )
  end

  def stub_inscripcion_reserva_abierta_exitosa(user_id, reserva_id, fecha_hora, usuarios_inscriptos, completa: true)
    stub_request(:post, "#{@api_url}/reservas")
      .with(body: hash_including('tipo' => 'inscribir_abierta', 'username' => user_id))
      .to_return(
        status: 201,
        body: {
          reserva_id:,
          mensaje: 'Inscripción en reserva abierta exitosa',
          cancha_id: '1',
          deporte: 'Futbol',
          fecha: fecha_hora.split(' ').first,
          hora: fecha_hora.split(' ').last,
          descripcion_cancha: 'Cancha Principal',
          completa:,
          usuarios_inscriptos:
        }.to_json,
        headers: { 'Content-Type' => 'application/json' }
      )
  end

  def stub_request_post_usuarios_exito
    stub_request(:post, "#{@api_url}/usuarios").with(
      headers: { 'Content-Type' => 'application/json' },
      body: hash_including(mail: String, nombre: String, username: String)
    ).to_return(
      status: 201,
      body: { id: 1, mail: 'usuario_nuevo@gmail.com', nombre: 'Usuario Nuevo' }.to_json,
      headers: { 'Content-Type' => 'application/json' }
    )
  end

  def stub_deportes_disponibles(_api_url, deportes = %w[Fútbol Tenis Básquet])
    body = { deportes: deportes.map { |d| { nombre: d, activo: true } } }.to_json
    stub_request(:get, "#{@api_url}/deportes").to_return(status: 200, body:, headers: { 'Content-Type' => 'application/json' })
  end

  def stub_request_post_usuarios_falla
    stub_request(:post, "#{@api_url}/usuarios").with(headers: { 'Content-Type' => 'application/json' }).to_return(
      status: 500,
      body: { error: 'internal' }.to_json,
      headers: { 'Content-Type' => 'application/json' }
    )
  end

  def stub_request_get_deportes_exito
    stub_request(:get, "#{@api_url}/deportes").with(headers: { 'Content-Type' => 'application/json' }).to_return(
      status: 200,
      body: { deportes: %w[Futbol Basquet Tennis].map { |d| { nombre: d, activo: true } } }.to_json,
      headers: { 'Content-Type' => 'application/json' }
    )
  end

  def stub_request_post_reserva_exito_simple
    stub_request(:post, "#{@api_url}/reservas")
      .to_return(status: 201, body: { success: true }.to_json, headers: {})
  end

  def stub_request_post_reserva_exito
    stub_request(:post, "#{@api_url}/reservas").with(
      headers: { 'Content-Type' => 'application/json' },
      body: hash_including(tipo: 'unica', cancha_id: String, username: String, deporte: String, fecha: String, hora: String)
    ).to_return(
      status: 201,
      body: {
        id: 123,
        cancha: 5,
        usuario: '0000000000',
        deporte: 'Futbol',
        fecha_y_hora: '2023-09-01T10:00:00Z',
        mensaje: 'Reserva registrada con éxito'
      }.to_json,
      headers: { 'Content-Type' => 'application/json' }
    )
  end

  def stub_request_post_reserva_abierta_exito
    stub_request(:post, "#{@api_url}/reservas").with(
      headers: { 'Content-Type' => 'application/json' },
      body: hash_including(tipo: 'abierta', cancha_id: String, username: String, deporte: String, fecha: String, hora: String)
    ).to_return(
      status: 201,
      body: {
        id: 123,
        cancha: 5,
        usuario: '0000000000',
        deporte: 'Futbol',
        fecha_y_hora: '2023-09-01T10:00:00Z',
        mensaje: 'Reserva registrada con éxito'
      }.to_json,
      headers: { 'Content-Type' => 'application/json' }
    )
  end

  def stub_request_post_reserva_abierta_exito_dos
    stub_request(:post, "#{@api_url}/reservas").with(
      headers: { 'Content-Type' => 'application/json' },
      body: hash_including(tipo: 'abierta', cancha_id: String, username: String, deporte: String, fecha: String, hora: String)
    ).to_return(
      status: 201,
      body: {
        id: 123,
        cancha: 5,
        cancha_id: 5,
        usuario: '0000000000',
        deporte: 'Futbol',
        fecha_y_hora: '2023-09-01T10:00:00Z',
        descripcion_cancha: 'Cancha de Futbol 1', # ← AGREGAR ESTA LÍNEA
        mensaje: 'Reserva registrada con éxito'
      }.to_json,
      headers: { 'Content-Type' => 'application/json' }
    )
  end

  def stub_request_post_reserva_abierta_con_usuarios_inscriptos_exito
    stub_request(:post, "#{@api_url}/reservas").with(
      headers: { 'Content-Type' => 'application/json' },
      body: hash_including(tipo: 'abierta', cancha_id: String, username: String, deporte: String, fecha: String, hora: String)
    ).to_return(
      status: 201,
      body: {
        id: 123,
        cancha: 5,
        usuario: '0000000000',
        deporte: 'Futbol',
        fecha_y_hora: '2023-09-01T10:00:00Z',
        mensaje: 'Reserva registrada con éxito',
        usuarios_inscriptos: %w[user1 user2]
      }.to_json,
      headers: { 'Content-Type' => 'application/json' }
    )
  end

  def stub_request_get_usuario_registrado_exito(username = nil)
    if username
      stub_request(:get, "#{@api_url}/usuarios/#{username}").with(headers: {
                                                                    'Accept' => '*/*',
                                                                    'Accept-Encoding' => 'gzip;q=1.0,deflate;q=0.6,identity;q=0.3',
                                                                    'Content-Type' => 'application/json',
                                                                    'User-Agent' => 'Faraday v2.7.4'
                                                                  })
                                                            .to_return(
                                                              status: 200,
                                                              body: { id: 1, username:, mail: 'test@test.com', nombre: 'Test User' }.to_json,
                                                              headers: { 'Content-Type' => 'application/json' }
                                                            )
    else
      stub_request(:get, %r{#{@api_url}/usuarios/\w+}).with(headers: {
                                                              'Accept' => '*/*',
                                                              'Accept-Encoding' => 'gzip;q=1.0,deflate;q=0.6,identity;q=0.3',
                                                              'Content-Type' => 'application/json',
                                                              'User-Agent' => 'Faraday v2.7.4'
                                                            })
                                                      .to_return(
                                                        status: 200,
                                                        body: { id: 1, username: '141733544', mail: 'test@test.com', nombre: 'Test User' }.to_json,
                                                        headers: { 'Content-Type' => 'application/json' }
                                                      )
    end
  end

  def stub_request_get_usuario_registrado_falla(username = nil)
    if username
      stub_request(:get, "#{@api_url}/usuarios/#{username}").with(headers: {
                                                                    'Accept' => '*/*',
                                                                    'Accept-Encoding' => 'gzip;q=1.0,deflate;q=0.6,identity;q=0.3',
                                                                    'Content-Type' => 'application/json',
                                                                    'User-Agent' => 'Faraday v2.7.4'
                                                                  })
                                                            .to_return(
                                                              status: 404,
                                                              body: { error: 'User not found' }.to_json,
                                                              headers: { 'Content-Type' => 'application/json' }
                                                            )
    else
      stub_request(:get, %r{#{@api_url}/usuarios/\w+}).with(headers: {
                                                              'Accept' => '*/*',
                                                              'Accept-Encoding' => 'gzip;q=1.0,deflate;q=0.6,identity;q=0.3',
                                                              'Content-Type' => 'application/json',
                                                              'User-Agent' => 'Faraday v2.7.4'
                                                            })
                                                      .to_return(
                                                        status: 404,
                                                        body: { error: 'User not found' }.to_json,
                                                        headers: { 'Content-Type' => 'application/json' }
                                                      )
    end
  end

  def stub_request_get_horarios_disponibles_exito
    stub_request(:get, 'http://fake_url.com/deportes/Futbol/disponibilidad?fecha=2023-09-01')
      .with(
        headers: {
          'Accept' => '*/*',
          'Accept-Encoding' => 'gzip;q=1.0,deflate;q=0.6,identity;q=0.3',
          'Content-Type' => 'application/json',
          'User-Agent' => 'Faraday v2.7.4'
        }
      )
      .to_return(
        status: 200,
        body: {
          deporte: 'Futbol',
          fecha: '2023-09-01',
          turno_minutos: 60,
          hora_inicio_default: '09:00',
          hora_fin_default: '21:00',
          horarios: [
            { hora: '09:00', canchas_disponibles: 1, cancha_ids: [1] },
            { hora: '10:00', canchas_disponibles: 1, cancha_ids: [1] },
            { hora: '11:00', canchas_disponibles: 1, cancha_ids: [1] },
            { hora: '12:00', canchas_disponibles: 1, cancha_ids: [1] }
          ]
        }.to_json,
        headers: { 'Content-Type' => 'application/json' }
      )
  end

  def stub_request_post_reserva_falla
    stub_request(:post, "#{@api_url}/reservas").with(
      headers: { 'Content-Type' => 'application/json' },
      body: hash_including(tipo: 'unica', cancha_id: String, username: String, deporte: String, fecha: String, hora: String)
    ).to_return(
      status: 409,
      body: {
        error: 'El slot ya está ocupado'
      }.to_json,
      headers: { 'Content-Type' => 'application/json' }
    )
  end

  def stub_request_post_reserva_abierta_falla
    stub_request(:post, "#{@api_url}/reservas").with(
      headers: { 'Content-Type' => 'application/json' },
      body: hash_including(tipo: 'abierta', cancha_id: String, username: String, deporte: String, fecha: String, hora: String)
    ).to_return(
      status: 409,
      body: {
        error: 'El slot ya está ocupado'
      }.to_json,
      headers: { 'Content-Type' => 'application/json' }
    )
  end

  def stub_canchas_por_deporte(deporte, canchas)
    stub_request(
      :get,
      "#{@api_url}/canchas?deporte=#{deporte}&activa=true"
    ).to_return(
      status: 200,
      body: { canchas: }.to_json,
      headers: { 'Content-Type' => 'application/json' }
    )
  end

  def stub_request_get_reservas_usuario_exito(api_url, username, reservas = [])
    stub_request(:get, "#{api_url}/usuarios/#{username}/reservas")
      .to_return(
        status: 200,
        body: reservas.to_json,
        headers: { 'Content-Type' => 'application/json' }
      )
  end

  def stub_request_patch_reserva_exito(api_url, reserva_id)
    stub_request(:patch, "#{api_url}/reservas/#{reserva_id}")
      .to_return(
        status: 200,
        body: { success: true }.to_json,
        headers: { 'Content-Type' => 'application/json' }
      )
  end

  def stub_request_patch_reserva_falla(reserva_id)
    stub_request(:patch, "#{@api_url}/reservas/#{reserva_id}")
      .to_return(
        status: 409,
        body: { error: 'No se puede cancelar con menos de 24 horas de anticipación' }.to_json,
        headers: { 'Content-Type' => 'application/json' }
      )
  end

  def stub_request_patch_cancelar_reserva_con_exito(reserva)
    stub_request(:patch, "#{@api_url}/reservas/#{reserva.id}")
      .with(
        body: "{\"estado\":\"#{reserva.estado}\",\"username\":\"#{reserva.username}\"}",
        headers: {
          'Accept' => '*/*',
          'Accept-Encoding' => 'gzip;q=1.0,deflate;q=0.6,identity;q=0.3',
          'Content-Type' => 'application/json',
          'User-Agent' => 'Faraday v2.7.4'
        }
      )
      .to_return(status: 200, body: '', headers: {})
  end

  def stub_request_get_usuario_registrado_exito_por_username(username)
    stub_request(:get, "#{@api_url}/usuarios/#{username}")
      .with(
        headers: {
          'Accept' => '*/*',
          'Accept-Encoding' => 'gzip;q=1.0,deflate;q=0.6,identity;q=0.3',
          'Content-Type' => 'application/json',
          'User-Agent' => 'Faraday v2.7.4'
        }
      )
      .to_return(
        status: 200,
        body: {
          id: 1,
          username:,
          mail: 'test@test.com',
          nombre: 'Test User'
        }.to_json,
        headers: { 'Content-Type' => 'application/json' }
      )
  end

  def stub_request_get_reservas_usuario_exito_con_datos(api_url, username, reservas)
    stub_request(:get, "#{api_url}/usuarios/#{username}/reservas")
      .with(
        headers: {
          'Accept' => '*/*',
          'Accept-Encoding' => 'gzip;q=1.0,deflate;q=0.6,identity;q=0.3',
          'Content-Type' => 'application/json',
          'User-Agent' => 'Faraday v2.7.4'
        }
      )
      .to_return(
        status: 200,
        body: reservas.to_json,
        headers: { 'Content-Type' => 'application/json' }
      )
  end

  def stub_request_patch_reserva_exito_con_body(api_url, reserva_id)
    stub_request(:patch, "#{api_url}/reservas/#{reserva_id}")
      .with(
        body: hash_including('estado' => 'cancelada'),
        headers: {
          'Accept' => '*/*',
          'Accept-Encoding' => 'gzip;q=1.0,deflate;q=0.6,identity;q=0.3',
          'Content-Type' => 'application/json',
          'User-Agent' => 'Faraday v2.7.4'
        }
      )
      .to_return(
        status: 200,
        body: { success: true, mensaje: 'Reserva cancelada con éxito' }.to_json,
        headers: { 'Content-Type' => 'application/json' }
      )
  end

  def stub_request_get_reservas_usuario_exito_por_username(username)
    stub_request(:get, "#{@api_url}/usuarios/#{username}/reservas")
      .with(
        headers: {
          'Accept' => '*/*',
          'Accept-Encoding' => 'gzip;q=1.0,deflate;q=0.6,identity;q=0.3',
          'Content-Type' => 'application/json',
          'User-Agent' => 'Faraday v2.7.4'
        }
      )
      .to_return(
        status: 200,
        body: [
          {
            id: 1,
            fecha: '2024-01-15',
            hora_inicio: '10:00',
            hora_fin: '11:00',
            cancha: 'Cancha 1',
            deporte: 'Fútbol'
          }
        ].to_json,
        headers: { 'Content-Type' => 'application/json' }
      )
  end

  def stub_request_patch_cancelar_reserva_falla_con_body(reserva_id)
    stub_request(:patch, "#{@api_url}/reservas/#{reserva_id}")
      .with(
        body: hash_including('estado' => 'cancelada'),
        headers: {
          'Accept' => '*/*',
          'Accept-Encoding' => 'gzip;q=1.0,deflate;q=0.6,identity;q=0.3',
          'Content-Type' => 'application/json',
          'User-Agent' => 'Faraday v2.7.4'
        }
      )
      .to_return(
        status: 409,
        body: { error: 'No se puede cancelar la reserva' }.to_json,
        headers: { 'Content-Type' => 'application/json' }
      )
  end

  def stub_request_get_reservas_cancelables_usuario_exito(username, reservas = [])
    stub_request(:get, "#{@api_url}/usuarios/#{username}/reservas?cancelable=true")
      .to_return(
        status: 200,
        body: reservas.to_json,
        headers: { 'Content-Type' => 'application/json' }
      )
  end

  def stub_horarios(api_url, cancha_id, fecha, horarios)
    stub_request(:get, "#{api_url}/canchas/#{cancha_id}/disponibles?fecha=#{fecha}")
      .to_return(
        status: 200,
        body: { horarios_disponibles: horarios }.to_json,
        headers: { 'Content-Type' => 'application/json' }
      )
  end

  def stub_request_patch_cancelar_reserva_exito(reserva_id, username)
    stub_request(:patch, "#{@api_url}/reservas/#{reserva_id}")
      .with(
        body: { username:, estado: 'cancelada' }.to_json,
        headers: { 'Content-Type' => 'application/json' }
      )
      .to_return(status: 200, body: '', headers: {})
  end

  def stub_request_patch_cancelar_reserva_falla(reserva_id, username)
    stub_request(:patch, "#{@api_url}/reservas/#{reserva_id}")
      .with(
        body: { username:, estado: 'cancelada' }.to_json,
        headers: { 'Content-Type' => 'application/json' }
      )
      .to_return(status: 409, body: { error: 'No se puede cancelar la reserva' }.to_json, headers: { 'Content-Type' => 'application/json' })
  end

  def stub_request_patch_cancelar_reserva_recurrente_exito(api_url, id_reserva, username)
    stub_request(:patch, "#{api_url}/reservas/recurrentes/#{id_reserva}")
      .with(
        body: { username: }.to_json,
        headers: {
          'Content-Type' => 'application/json'
        }
      )
      .to_return(
        status: 200,
        body: { success: true, mensaje: 'Serie reserva recurrente cancelada con éxito', id: id_reserva }.to_json,
        headers: { 'Content-Type' => 'application/json' }
      )
  end

  def stub_request_patch_cancelar_reserva_recurrente_devuele_exito(api_url, id_reserva, username)
    stub_request(:patch, "#{api_url}/reservas/#{id_reserva}")
      .with(
        query: { 'recurrente' => 'true' },
        body: { username:, estado: 'cancelada' }.to_json,
        headers: {
          'Content-Type' => 'application/json'
        }
      )
      .to_return(
        status: 200,
        body: {
          success: true,
          mensaje: 'Serie reserva recurrente cancelada con éxito',
          id: id_reserva
        }.to_json,
        headers: { 'Content-Type' => 'application/json' }
      )
  end

  def stub_request_post_reserva_recurrente_exito(api_url, params)
    stub_request(:post, "#{api_url}/reservas")
      .with(
        headers: { 'Content-Type' => 'application/json' },
        body: hash_including(
          'tipo' => 'recurrente',
          username: params[:username],
          deporte: params[:deporte],
          dia_semana: params[:dia_semana],
          hora: params[:hora],
          cancha_id: params[:cancha_id]
        )
      )
      .to_return(
        status: 201,
        body: {
          mensaje: 'Reserva recurrente registrada con éxito',
          id: 1,
          cancha_id: params[:cancha_id],
          usuario: params[:username],
          deporte: params[:deporte],
          dia_semana: params[:dia_semana],
          hora: params[:hora]
        }.to_json,
        headers: { 'Content-Type' => 'application/json' }
      )
  end

  def stub_request_post_reserva_recurrente_falla_conflicto(api_url)
    stub_request(:post, "#{api_url}/reservas")
      .with(
        headers: { 'Content-Type' => 'application/json' },
        body: hash_including(tipo: 'recurrente', username: String, deporte: String)
      )
      .to_return(
        status: 409,
        body: { error: 'El slot ya está ocupado' }.to_json,
        headers: { 'Content-Type' => 'application/json' }
      )
  end

  # Agregar estos métodos a la clase StubRequestHelper en stub_request_helper.rb

  def stub_horarios_disponibles_cancha_recurrente(cancha_id, dia_semana, horarios = ['09:00', '10:00', '11:00'])
    stub_request(:get, "#{@api_url}/canchas/#{cancha_id}/disponibles_recurrentes")
      .with(
        query: { 'dia_semana' => dia_semana },
        headers: {
          'Accept' => '*/*',
          'Accept-Encoding' => 'gzip;q=1.0,deflate;q=0.6,identity;q=0.3',
          'Content-Type' => 'application/json',
          'User-Agent' => 'Faraday v2.7.4'
        }
      )
      .to_return(
        status: 200,
        body: { horarios_disponibles: horarios }.to_json,
        headers: { 'Content-Type' => 'application/json' }
      )
  end

  def stub_horarios_disponibles_cancha_abierta(cancha_id, fecha, horarios = ['09:00', '10:00', '11:00'])
    fecha_param = fecha.respond_to?(:strftime) ? fecha.strftime('%Y-%m-%d') : fecha.to_s

    stub_request(:get, "#{@api_url}/canchas/#{cancha_id}/disponibles_abiertas")
      .with(query: { 'fecha' => fecha_param })
      .to_return(
        status: 200,
        body: { horarios_disponibles: horarios }.to_json,
        headers: { 'Content-Type' => 'application/json' }
      )
  end

  def stub_request_get_reservas_recurrentes_usuario_exito(username, reservas = [])
    stub_request(:get, "#{@api_url}/usuarios/#{username}/reservas/recurrentes?cancelable=true")
      .with(
        headers: {
          'Accept' => '*/*',
          'Accept-Encoding' => 'gzip;q=1.0,deflate;q=0.6,identity;q=0.3',
          'Content-Type' => 'application/json',
          'User-Agent' => 'Faraday v2.7.4'
        }
      )
      .to_return(
        status: 200,
        body: reservas.to_json,
        headers: { 'Content-Type' => 'application/json' }
      )
  end

  def stub_request_get_reservas_recurrentes_cancelables_exito(api_url, _username)
    stub_request(:get, %r{#{Regexp.escape(api_url)}/usuarios/\w+/reservas})
      .with(
        query: { 'cancelable' => 'false', 'recurrente' => 'true' },
        headers: {
          'Accept' => '*/*',
          'Accept-Encoding' => 'gzip;q=1.0,deflate;q=0.6,identity;q=0.3',
          'Content-Type' => 'application/json',
          'User-Agent' => 'Faraday v2.7.4'
        }
      )
      .to_return(status: 200, body: [
        { 'id' => 1, 'deporte' => 'Futbol', 'cancha_id' => 1, 'dia_semana' => 'Lunes', 'hora' => '10:00' },
        { 'id' => 2, 'deporte' => 'Tenis', 'cancha_id' => 2, 'dia_semana' => 'Martes', 'hora' => '11:00' }
      ].to_json, headers: { 'Content-Type' => 'application/json' })
  end

  def stub_request_get_reservas_recurrentes_cancelables(api_url, username, reservas = [])
    stub_request(:get, "#{api_url}/usuarios/#{username}/reservas")
      .with(
        query: { 'cancelable' => 'false', 'recurrente' => 'true' }, # ✅ false es correcto
        headers: {
          'Accept' => '*/*',
          'Accept-Encoding' => 'gzip;q=1.0,deflate;q=0.6,identity;q=0.3',
          'Content-Type' => 'application/json',
          'User-Agent' => 'Faraday v2.7.4'
        }
      )
      .to_return(
        status: 200,
        body: reservas.to_json,
        headers: { 'Content-Type' => 'application/json' }
      )
  end

  def stub_usuario_no_registrado(username)
    stub_request(:get, "#{@api_url}/usuarios/#{username}")
      .to_return(
        status: 404,
        body: { error: 'User not found' }.to_json,
        headers: { 'Content-Type' => 'application/json' }
      )
  end

  def stub_registro_usuario_exito(email, nombre, username)
    stub_request(:post, "#{@api_url}/usuarios")
      .with(body: hash_including('mail' => email, 'nombre' => nombre, 'username' => username))
      .to_return(status: 201, body: { id: 1 }.to_json)
  end

  def stub_registro_usuario_falla_email_tomado(email, nombre, username)
    stub_request(:post, "#{@api_url}/usuarios")
      .with(body: hash_including('mail' => email, 'nombre' => nombre, 'username' => username))
      .to_return(
        status: 409,
        body: { mensaje: 'Email ya tomado' }.to_json,
        headers: { 'Content-Type' => 'application/json' }
      )
  end

  def stub_registro_usuario_falla_username_tomado(email, nombre, username)
    stub_request(:post, "#{@api_url}/usuarios")
      .with(
        body: hash_including('mail' => email, 'nombre' => nombre, 'username' => username),
        headers: { 'Content-Type' => 'application/json' }
      )
      .to_return(
        status: 409,
        body: { mensaje: 'Username ya tomado' }.to_json,
        headers: { 'Content-Type' => 'application/json' }
      )
  end

  def stub_registro_usuario_falla_formato_email(email, _nombre, _username)
    stub_request(:post, "#{@api_url}/usuarios")
      .with(body: hash_including('mail' => email))
      .to_return(
        status: 400,
        body: { mensaje: 'El email tiene un formato incorrecto' }.to_json,
        headers: { 'Content-Type' => 'application/json' }
      )
  end

  def stub_registro_usuario_falla_nombre_invalido(_email, nombre, _username)
    stub_request(:post, "#{@api_url}/usuarios")
      .with(body: hash_including('nombre' => nombre))
      .to_return(
        status: 400,
        body: { mensaje: 'El nombre solo permite letras y espacios' }.to_json,
        headers: { 'Content-Type' => 'application/json' }
      )
  end

  def stub_registro_usuario_error_servidor
    stub_request(:post, "#{@api_url}/usuarios")
      .to_return(
        status: 500,
        body: { error: 'Internal Server Error' }.to_json,
        headers: { 'Content-Type' => 'application/json' }
      )
  end

  def stub_request_patch_cancelar_reserva_abierta_exito(api_url, reserva_id, username)
    stub_request(:patch, "#{api_url}/reservas/abiertas/#{reserva_id}")
      .with(
        body: { username: }.to_json,
        headers: {
          'Content-Type' => 'application/json'
        }
      )
      .to_return(
        status: 200,
        body: { success: true, mensaje: 'Reserva abierta cancelada con éxito', id: reserva_id }.to_json,
        headers: { 'Content-Type' => 'application/json' }
      )
  end

  def stub_request_get_reservas_abiertas_cancelables_exito(api_url, username, reservas = [])
    reservas_default = [
      { 'id' => 1, 'deporte' => 'Futbol', 'cancha_id' => 1, 'fecha_hora' => '26-11-2025 18:00' },
      { 'id' => 2, 'deporte' => 'Tenis', 'cancha_id' => 2, 'fecha_hora' => '27-11-2025 19:00' }
    ]

    stub_request(:get, "#{api_url}/usuarios/#{username}/reservas")
      .with(query: { 'abierta' => 'true', 'cancelable' => 'true' })
      .to_return(status: 200, body: (reservas.empty? ? reservas_default : reservas).to_json, headers: { 'Content-Type' => 'application/json' })
  end

  def stub_request_patch_cancelar_reserva_abierta_exito_con_id(api_url, reserva_id, username)
    stub_request(:patch, "#{api_url}/reservas/abiertas/#{reserva_id}")
      .with(body: { username: }.to_json)
      .to_return(status: 200, body: { mensaje: 'Reserva cancelada con éxito' }.to_json)
  end
end
