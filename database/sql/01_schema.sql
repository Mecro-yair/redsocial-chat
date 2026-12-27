-- ============================================================
-- redsocial: esquema de chat simple (1 a 1 y grupos)
-- Probado en MariaDB 10.11 (el motor de XAMPP). No probado en MySQL 8.
-- Estándar de nombres: docs/01_estandar_de_nombres.md
-- ADVERTENCIA: este script borra la base "redsocial" si ya existe.
-- ============================================================
DROP DATABASE IF EXISTS redsocial;
CREATE DATABASE redsocial CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
USE redsocial;

-- ------------------------------------------------------------
-- 1. usuarios: las personas de la red social
-- Los usuarios no se borran: se desactivan con usuarios_activo = 0.
-- ------------------------------------------------------------
CREATE TABLE usuarios (
  usuarios_id                  INT UNSIGNED NOT NULL AUTO_INCREMENT,
  usuarios_nombre_usuario      VARCHAR(30)  NOT NULL,
  usuarios_correo              VARCHAR(200) NOT NULL,
  usuarios_clave_hash          VARCHAR(255) NOT NULL,
  usuarios_nombre_visible      VARCHAR(100) NOT NULL,
  usuarios_activo              BOOLEAN      NOT NULL DEFAULT TRUE,
  usuarios_fecha_creacion      DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP,
  usuarios_fecha_actualizacion DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (usuarios_id),
  CONSTRAINT uq_usuarios_nombre_usuario UNIQUE (usuarios_nombre_usuario),
  CONSTRAINT uq_usuarios_correo         UNIQUE (usuarios_correo),
  CONSTRAINT ck_usuarios_nombre_usuario CHECK (CHAR_LENGTH(usuarios_nombre_usuario) >= 3),
  CONSTRAINT ck_usuarios_correo         CHECK (usuarios_correo LIKE '%_@_%')
) ENGINE=InnoDB;

-- ------------------------------------------------------------
-- 2. conversaciones: chat directo (1 a 1) o grupo
-- clave_directa = "idMenor-idMayor" (ej. "1-2") para no duplicar chats 1 a 1.
-- La aplicación debe construir esa clave siempre con el id menor primero.
-- ------------------------------------------------------------
CREATE TABLE conversaciones (
  conversaciones_id             INT UNSIGNED            NOT NULL AUTO_INCREMENT,
  conversaciones_tipo           ENUM('directa','grupo') NOT NULL DEFAULT 'directa',
  conversaciones_titulo         VARCHAR(100)            NULL DEFAULT NULL,
  conversaciones_clave_directa  VARCHAR(25)             NULL DEFAULT NULL,
  conversaciones_fecha_creacion DATETIME                NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (conversaciones_id),
  CONSTRAINT uq_conversaciones_clave_directa UNIQUE (conversaciones_clave_directa),
  CONSTRAINT ck_conversaciones_campos_por_tipo CHECK (
    (conversaciones_tipo = 'directa' AND conversaciones_clave_directa IS NOT NULL AND conversaciones_titulo IS NULL) OR
    (conversaciones_tipo = 'grupo'   AND conversaciones_clave_directa IS NULL     AND conversaciones_titulo IS NOT NULL)
  )
) ENGINE=InnoDB;

-- ------------------------------------------------------------
-- 3. participantes: une usuarios con conversaciones (N a N)
-- Sirve tanto para chats 1 a 1 (2 filas) como para grupos (N filas).
-- participantes_rol: 'admin' administra el grupo; en chats directos todos son 'miembro'.
-- Quien sale NO se borra: se marca participantes_fecha_salida.
-- ------------------------------------------------------------
CREATE TABLE participantes (
  participantes_conversacion_id      INT UNSIGNED            NOT NULL,
  participantes_usuario_id           INT UNSIGNED            NOT NULL,
  participantes_rol                  ENUM('miembro','admin') NOT NULL DEFAULT 'miembro',
  participantes_fecha_union          DATETIME                NOT NULL DEFAULT CURRENT_TIMESTAMP,
  participantes_fecha_ultima_lectura DATETIME                NULL DEFAULT NULL,
  participantes_fecha_salida         DATETIME                NULL DEFAULT NULL,
  PRIMARY KEY (participantes_conversacion_id, participantes_usuario_id),
  KEY idx_participantes_usuario_id (participantes_usuario_id),
  CONSTRAINT fk_participantes_conversaciones FOREIGN KEY (participantes_conversacion_id)
    REFERENCES conversaciones (conversaciones_id) ON DELETE CASCADE,
  CONSTRAINT fk_participantes_usuarios FOREIGN KEY (participantes_usuario_id)
    REFERENCES usuarios (usuarios_id),
  CONSTRAINT ck_participantes_salida_posterior_a_union CHECK (
    participantes_fecha_salida IS NULL OR participantes_fecha_salida >= participantes_fecha_union
  )
) ENGINE=InnoDB;

-- ------------------------------------------------------------
-- 4. mensajes: historial de mensajes
-- La FK compuesta obliga a que solo pueda escribir alguien que esté en el chat.
-- ON DELETE CASCADE: borrar una conversación borra sus mensajes. Por eso NUNCA se
-- borra una fila de participantes suelta (se usa participantes_fecha_salida):
-- borrarla eliminaría también los mensajes de esa persona.
-- ------------------------------------------------------------
CREATE TABLE mensajes (
  mensajes_id                BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  mensajes_conversacion_id   INT UNSIGNED    NOT NULL,
  mensajes_remitente_id      INT UNSIGNED    NOT NULL,
  mensajes_texto             TEXT            NOT NULL,
  mensajes_fecha_creacion    DATETIME        NOT NULL DEFAULT CURRENT_TIMESTAMP,
  mensajes_fecha_edicion     DATETIME        NULL DEFAULT NULL,
  mensajes_fecha_eliminacion DATETIME        NULL DEFAULT NULL,
  PRIMARY KEY (mensajes_id),
  KEY idx_mensajes_conversacion_id_id (mensajes_conversacion_id, mensajes_id),
  CONSTRAINT fk_mensajes_participantes FOREIGN KEY (mensajes_conversacion_id, mensajes_remitente_id)
    REFERENCES participantes (participantes_conversacion_id, participantes_usuario_id) ON DELETE CASCADE,
  CONSTRAINT ck_mensajes_texto_longitud CHECK (CHAR_LENGTH(mensajes_texto) BETWEEN 1 AND 4000)
) ENGINE=InnoDB;
