USE redsocial;

-- Los hashes son de mentira. En una app real los genera bcrypt o argon2.
INSERT INTO usuarios (usuarios_nombre_usuario, usuarios_correo, usuarios_clave_hash, usuarios_nombre_visible) VALUES
  ('alex',  'alex@mail.com',  'hash_de_ejemplo_1', 'Alex'),
  ('sam',   'sam@mail.com',   'hash_de_ejemplo_2', 'Sam'),
  ('lucia', 'lucia@mail.com', 'hash_de_ejemplo_3', 'Lu');

-- Chat directo Alex (1) <-> Sam (2)
INSERT INTO conversaciones (conversaciones_tipo, conversaciones_clave_directa)
VALUES ('directa', '1-2');                                              -- id 1
INSERT INTO participantes (participantes_conversacion_id, participantes_usuario_id) VALUES (1, 1), (1, 2);

INSERT INTO mensajes (mensajes_conversacion_id, mensajes_remitente_id, mensajes_texto, mensajes_fecha_creacion) VALUES
  (1, 1, 'Hola Sam, ¿cómo vas con el proyecto?',        '2026-12-23 09:00:00'),
  (1, 2, 'Hola Alex, bien. Ya diseñé la base de datos', '2026-12-23 09:01:00'),
  (1, 1, 'Genial 🔥 mándame el esquema',                '2026-12-23 09:02:00');

UPDATE participantes SET participantes_fecha_ultima_lectura = '2026-12-23 09:01:30'
 WHERE participantes_conversacion_id = 1 AND participantes_usuario_id = 2;
UPDATE participantes SET participantes_fecha_ultima_lectura = '2026-12-23 09:02:30'
 WHERE participantes_conversacion_id = 1 AND participantes_usuario_id = 1;

-- Grupo con los tres
INSERT INTO conversaciones (conversaciones_tipo, conversaciones_titulo)
VALUES ('grupo', 'Proyecto APIs');                                     -- id 2
-- Alex crea el grupo y queda como admin; los demás entran como miembro
INSERT INTO participantes (participantes_conversacion_id, participantes_usuario_id, participantes_rol)
VALUES (2, 1, 'admin'), (2, 2, 'miembro'), (2, 3, 'miembro');
INSERT INTO mensajes (mensajes_conversacion_id, mensajes_remitente_id, mensajes_texto, mensajes_fecha_creacion) VALUES
  (2, 3, 'Bienvenidos al grupo', '2026-12-23 10:00:00');
