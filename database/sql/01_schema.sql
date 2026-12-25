-- ============================================================
-- redsocial: esquema de chat (usuarios, conversaciones, participantes, mensajes)
-- Motor: MariaDB 10.11 (el de XAMPP). Compatible con MySQL 8.
-- Estándar de nombres: ver docs/01_estandar_de_nombres.md
--   columnas:     <tabla>_<atributo>        (usuarios_correo, mensajes_texto)
--   restricciones: pk_ fk_ uq_ ck_ idx_ + <tabla>_<detalle>
-- ADVERTENCIA: este script borra la base "redsocial" si ya existe.
-- ============================================================
DROP DATABASE IF EXISTS redsocial;
CREATE DATABASE redsocial CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
USE redsocial;

-- ------------------------------------------------------------
-- usuarios: las personas que usan la red social
-- ------------------------------------------------------------
CREATE TABLE usuarios (
  usuarios_id            INT UNSIGNED  NOT NULL AUTO_INCREMENT,
  usuarios_nombre_usuario      VARCHAR(30)   NOT NULL,
  usuarios_correo         VARCHAR(200)  NOT NULL,
  usuarios_clave_hash VARCHAR(255)  NOT NULL,
  usuarios_nombre_visible  VARCHAR(100)  NOT NULL,
  usuarios_activo     BOOLEAN       NOT NULL DEFAULT TRUE,
  usuarios_fecha_creacion    DATETIME      NOT NULL DEFAULT CURRENT_TIMESTAMP,
  usuarios_fecha_actualizacion    DATETIME      NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (usuarios_id),
  CONSTRAINT uq_usuarios_nombre_usuario UNIQUE (usuarios_nombre_usuario),
  CONSTRAINT uq_usuarios_correo    UNIQUE (usuarios_correo),
  CONSTRAINT ck_usuarios_nombre_usuario CHECK (CHAR_LENGTH(usuarios_nombre_usuario) >= 3),
  CONSTRAINT ck_usuarios_correo    CHECK (usuarios_correo LIKE '%_@_%')
) ENGINE=InnoDB;

-- ------------------------------------------------------------
-- conversaciones: una conversación, directa (2 personas) o de grupo
-- clave_directa = "idMenor-idMayor" (ej. "1-2") y evita duplicar el chat directo.
-- ------------------------------------------------------------
CREATE TABLE conversaciones (
  conversaciones_id         INT UNSIGNED           NOT NULL AUTO_INCREMENT,
  conversaciones_tipo       ENUM('directa','grupo') NOT NULL DEFAULT 'directa',
  conversaciones_titulo      VARCHAR(100)           NULL DEFAULT NULL,
  conversaciones_clave_directa VARCHAR(25)            NULL DEFAULT NULL,
  conversaciones_creador_id INT UNSIGNED           NOT NULL,
  conversaciones_fecha_creacion DATETIME               NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (conversaciones_id),
  CONSTRAINT uq_conversaciones_clave_directa UNIQUE (conversaciones_clave_directa),
  KEY idx_conversaciones_creador_id (conversaciones_creador_id),
  CONSTRAINT fk_conversaciones_usuarios FOREIGN KEY (conversaciones_creador_id)
    REFERENCES usuarios (usuarios_id),
  CONSTRAINT ck_conversaciones_campos_por_tipo CHECK (
    (conversaciones_tipo = 'directa' AND conversaciones_clave_directa IS NOT NULL AND conversaciones_titulo IS NULL) OR
    (conversaciones_tipo = 'grupo'  AND conversaciones_clave_directa IS NULL     AND conversaciones_titulo IS NOT NULL)
  )
) ENGINE=InnoDB;

-- ------------------------------------------------------------
-- participantes: quién está en cada conversación (relación N a N)
-- Quien sale NO se borra: se marca participantes_fecha_salida.
-- ------------------------------------------------------------
CREATE TABLE participantes (
  participantes_conversacion_id INT UNSIGNED NOT NULL,
  participantes_usuario_id         INT UNSIGNED NOT NULL,
  participantes_fecha_union       DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP,
  participantes_fecha_ultima_lectura    DATETIME     NULL DEFAULT NULL,
  participantes_fecha_salida         DATETIME     NULL DEFAULT NULL,
  PRIMARY KEY (participantes_conversacion_id, participantes_usuario_id),
  KEY idx_participantes_usuario_id (participantes_usuario_id),
  CONSTRAINT fk_participantes_conversaciones FOREIGN KEY (participantes_conversacion_id)
    REFERENCES conversaciones (conversaciones_id) ON DELETE CASCADE,
  CONSTRAINT fk_participantes_usuarios FOREIGN KEY (participantes_usuario_id)
    REFERENCES usuarios (usuarios_id),
  CONSTRAINT ck_participantes_salida_posterior_a_union CHECK (
    participantes_fecha_salida IS NULL OR participantes_fecha_salida >= participantes_fecha_union)
) ENGINE=InnoDB;

-- ------------------------------------------------------------
-- mensajes: los mensajes
-- La clave foránea compuesta obliga a que quien envía sea participante.
-- ON DELETE CASCADE: borrar una conversación borra sus mensajes. Por eso NUNCA se
-- borra un participante suelto (se usa participantes_fecha_salida).
-- ------------------------------------------------------------
CREATE TABLE mensajes (
  mensajes_id              BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  mensajes_conversacion_id INT UNSIGNED    NOT NULL,
  mensajes_remitente_id       INT UNSIGNED    NOT NULL,
  mensajes_texto            TEXT            NOT NULL,
  mensajes_fecha_creacion      DATETIME        NOT NULL DEFAULT CURRENT_TIMESTAMP,
  mensajes_fecha_edicion       DATETIME        NULL DEFAULT NULL,
  mensajes_fecha_eliminacion      DATETIME        NULL DEFAULT NULL,
  PRIMARY KEY (mensajes_id),
  KEY idx_mensajes_conversacion_id_id (mensajes_conversacion_id, mensajes_id),
  CONSTRAINT fk_mensajes_participantes FOREIGN KEY (mensajes_conversacion_id, mensajes_remitente_id)
    REFERENCES participantes (participantes_conversacion_id, participantes_usuario_id) ON DELETE CASCADE,
  CONSTRAINT ck_mensajes_texto_longitud CHECK (CHAR_LENGTH(mensajes_texto) BETWEEN 1 AND 4000)
) ENGINE=InnoDB;
