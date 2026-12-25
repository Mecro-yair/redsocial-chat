-- Usuarios de base de datos con el mínimo permiso necesario (principio de mínimo privilegio).
-- CAMBIA las contraseñas antes de usarlo fuera de tu computadora y nunca las subas a GitHub.
-- Probado en MariaDB 10.11. Es sintaxis estándar y también corre en MySQL 8.

-- usr_app: la API. Lee, inserta y actualiza, pero NO borra.
CREATE USER IF NOT EXISTS 'usr_app'@'localhost' IDENTIFIED BY 'CAMBIAR_CLAVE_APP';
GRANT SELECT, INSERT, UPDATE ON redsocial.usuarios         TO 'usr_app'@'localhost';
GRANT SELECT, INSERT, UPDATE ON redsocial.conversaciones TO 'usr_app'@'localhost';
GRANT SELECT, INSERT, UPDATE ON redsocial.participantes  TO 'usr_app'@'localhost';
GRANT SELECT, INSERT, UPDATE ON redsocial.mensajes      TO 'usr_app'@'localhost';

-- usr_reportes: análisis. Solo lectura y SIN acceso a datos sensibles
-- (ni la clave cifrada, ni el correo, ni el texto de los mensajes).
CREATE USER IF NOT EXISTS 'usr_reportes'@'localhost' IDENTIFIED BY 'CAMBIAR_CLAVE_REPORTES';
GRANT SELECT (usuarios_id, usuarios_nombre_usuario, usuarios_nombre_visible, usuarios_activo, usuarios_fecha_creacion)
  ON redsocial.usuarios TO 'usr_reportes'@'localhost';
GRANT SELECT ON redsocial.conversaciones TO 'usr_reportes'@'localhost';
GRANT SELECT ON redsocial.participantes  TO 'usr_reportes'@'localhost';
GRANT SELECT (mensajes_id, mensajes_conversacion_id, mensajes_remitente_id,
              mensajes_fecha_creacion, mensajes_fecha_edicion, mensajes_fecha_eliminacion)
  ON redsocial.mensajes TO 'usr_reportes'@'localhost';

-- usr_admin: administración de esta base (incluye borrar).
CREATE USER IF NOT EXISTS 'usr_admin'@'localhost' IDENTIFIED BY 'CAMBIAR_CLAVE_ADMIN';
GRANT ALL PRIVILEGES ON redsocial.* TO 'usr_admin'@'localhost';

FLUSH PRIVILEGES;
