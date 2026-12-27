-- Consultas de práctica (no forman parte de la base). Requiere 01_schema.sql y 02_seed.sql.
USE redsocial;

-- 1) Historial de una conversación: últimos 20 mensajes (paginación por id)
SELECT m.mensajes_id, u.usuarios_nombre_usuario, m.mensajes_texto, m.mensajes_fecha_creacion
FROM mensajes m
JOIN usuarios u ON u.usuarios_id = m.mensajes_remitente_id
WHERE m.mensajes_conversacion_id = 1
  AND m.mensajes_fecha_eliminacion IS NULL
ORDER BY m.mensajes_id DESC
LIMIT 20;

-- 2) Conversaciones de un usuario (id 2 = Sam): último mensaje y mensajes no leídos
SELECT c.conversaciones_id,
       c.conversaciones_tipo,
       COALESCE(c.conversaciones_titulo, 'Chat directo') AS titulo,
       lm.mensajes_texto       AS ultimo_mensaje,
       lm.mensajes_fecha_creacion AS fecha_ultimo,
       (SELECT COUNT(*)
          FROM mensajes mu
         WHERE mu.mensajes_conversacion_id = c.conversaciones_id
           AND mu.mensajes_remitente_id <> p.participantes_usuario_id
           AND mu.mensajes_fecha_eliminacion IS NULL
           AND mu.mensajes_fecha_creacion > COALESCE(p.participantes_fecha_ultima_lectura, '1970-01-01')) AS no_leidos
FROM participantes p
JOIN conversaciones c ON c.conversaciones_id = p.participantes_conversacion_id
LEFT JOIN mensajes lm ON lm.mensajes_id = (SELECT MAX(mensajes_id) FROM mensajes
                                            WHERE mensajes_conversacion_id = c.conversaciones_id
                                              AND mensajes_fecha_eliminacion IS NULL)
WHERE p.participantes_usuario_id = 2
  AND p.participantes_fecha_salida IS NULL
ORDER BY lm.mensajes_fecha_creacion DESC;

-- 3) ¿Existe ya el chat directo entre Alex (1) y Sam (2)? La clave es idMenor-idMayor.
SELECT conversaciones_id FROM conversaciones WHERE conversaciones_clave_directa = '1-2';

-- 4) Crear un chat directo entre Sam (2) y Lucía (3), todo o nada
START TRANSACTION;
  INSERT INTO conversaciones (conversaciones_tipo, conversaciones_clave_directa)
  VALUES ('directa', '2-3');
  SET @nueva = LAST_INSERT_ID();
  INSERT INTO participantes (participantes_conversacion_id, participantes_usuario_id)
  VALUES (@nueva, 2), (@nueva, 3);
COMMIT;

-- 5) Enviar un mensaje
INSERT INTO mensajes (mensajes_conversacion_id, mensajes_remitente_id, mensajes_texto)
VALUES (1, 2, 'Te lo mando en un rato');

-- 6) Marcar como leída una conversación (Sam abre el chat 1)
UPDATE participantes
   SET participantes_fecha_ultima_lectura = NOW()
 WHERE participantes_conversacion_id = 1 AND participantes_usuario_id = 2;

-- 7) "Borrar para todos" un mensaje (no se elimina la fila)
UPDATE mensajes SET mensajes_fecha_eliminacion = NOW() WHERE mensajes_id = 1;

-- 8) Participantes activos de un grupo
SELECT u.usuarios_nombre_usuario, p.participantes_fecha_union
FROM participantes p
JOIN usuarios u ON u.usuarios_id = p.participantes_usuario_id
WHERE p.participantes_conversacion_id = 2 AND p.participantes_fecha_salida IS NULL;

-- 9) Administradores activos de un grupo
SELECT u.usuarios_nombre_usuario
FROM participantes p
JOIN usuarios u ON u.usuarios_id = p.participantes_usuario_id
WHERE p.participantes_conversacion_id = 2
  AND p.participantes_rol = 'admin'
  AND p.participantes_fecha_salida IS NULL;
