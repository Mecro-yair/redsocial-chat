# Diccionario de datos

Base de datos `redsocial` · motor MariaDB 10.11.14 · generado a partir de la base real (`INFORMATION_SCHEMA`), por lo que coincide con `sql/01_schema.sql`.

Todas las columnas siguen el estándar `<tabla>_<atributo>` (ver [01_estandar_de_nombres.md](01_estandar_de_nombres.md)). Los tipos se muestran como los reporta MariaDB; en MySQL 8 algunos se escriben distinto (por ejemplo `int unsigned` en vez de `int(10) unsigned`).

**Resumen:** `usuarios` (8 columnas), `conversaciones` (6 columnas), `participantes` (5 columnas), `mensajes` (7 columnas).


## Tabla `usuarios`

Personas registradas en la red social. Es la entidad central: participan en conversaciones y envían mensajes. Los usuarios no se borran, se desactivan (`usuarios_activo`).

| # | Columna | Tipo | ¿Nulo? | Por defecto | Clave | Descripción |
|---|---|---|---|---|---|---|
| 1 | `usuarios_id` | `int(10) unsigned` | No | AUTO_INCREMENT | PK | Identificador único del usuario (autoincremental). |
| 2 | `usuarios_nombre_usuario` | `varchar(30)` | No | — | UNIQUE | Nombre de usuario público. Único. Mínimo 3 caracteres. |
| 3 | `usuarios_correo` | `varchar(200)` | No | — | UNIQUE | Correo electrónico. Único. Debe contener «@». |
| 4 | `usuarios_clave_hash` | `varchar(255)` | No | — | — | Hash de la contraseña (bcrypt o argon2; resumen cifrado de una sola vía). Nunca se guarda la contraseña en texto plano. |
| 5 | `usuarios_nombre_visible` | `varchar(100)` | No | — | — | Nombre que ven los demás usuarios. |
| 6 | `usuarios_activo` | `tinyint(1)` | No | 1 | — | 1 = cuenta activa, 0 = desactivada. Reemplaza al borrado físico. |
| 7 | `usuarios_fecha_creacion` | `datetime` | No | current_timestamp() | — | Fecha y hora de registro. |
| 8 | `usuarios_fecha_actualizacion` | `datetime` | No | current_timestamp() (se actualiza sola) | — | Fecha y hora de la última modificación de la fila (se actualiza sola). |

**Restricciones**

| Nombre | Tipo | Definición | Qué garantiza |
|---|---|---|---|
| `pk_usuarios` | PK | `(usuarios_id)` | Clave primaria. |
| `uq_usuarios_nombre_usuario` | UNIQUE | `(usuarios_nombre_usuario)` | No puede haber dos usuarios con el mismo nombre de usuario. |
| `uq_usuarios_correo` | UNIQUE | `(usuarios_correo)` | No puede haber dos usuarios con el mismo correo. |
| `ck_usuarios_nombre_usuario` | CHECK | `char_length(usuarios_nombre_usuario) >= 3` | El nombre de usuario tiene al menos 3 caracteres. |
| `ck_usuarios_correo` | CHECK | `usuarios_correo like '%_@_%'` | El correo debe contener «@» con texto a ambos lados. |

## Tabla `conversaciones`

Conversaciones de chat, de dos personas (`directa`) o de grupo (`grupo`).

| # | Columna | Tipo | ¿Nulo? | Por defecto | Clave | Descripción |
|---|---|---|---|---|---|---|
| 1 | `conversaciones_id` | `int(10) unsigned` | No | AUTO_INCREMENT | PK | Identificador único de la conversación (autoincremental). |
| 2 | `conversaciones_tipo` | `enum('directa','grupo')` | No | 'directa' | — | `directa` = chat entre dos personas, `grupo` = chat de grupo. |
| 3 | `conversaciones_titulo` | `varchar(100)` | Sí | NULL | — | Título del grupo. Obligatorio en grupos; NULL en chats directos. |
| 4 | `conversaciones_clave_directa` | `varchar(25)` | Sí | NULL | UNIQUE | Clave `idMenor-idMayor` de los dos participantes (ej. `1-2`). Evita chats directos duplicados. NULL en grupos. |
| 5 | `conversaciones_creador_id` | `int(10) unsigned` | No | — | FK → usuarios.usuarios_id | Usuario que creó la conversación. |
| 6 | `conversaciones_fecha_creacion` | `datetime` | No | current_timestamp() | — | Fecha y hora de creación. |

**Restricciones**

| Nombre | Tipo | Definición | Qué garantiza |
|---|---|---|---|
| `pk_conversaciones` | PK | `(conversaciones_id)` | Clave primaria. |
| `uq_conversaciones_clave_directa` | UNIQUE | `(conversaciones_clave_directa)` | Solo un chat directo por pareja de usuarios (NULL se puede repetir: los grupos). |
| `ck_conversaciones_campos_por_tipo` | CHECK | `conversaciones_tipo = 'directa' and conversaciones_clave_directa is not null and conversaciones_titulo is null or conversaciones_tipo = 'grupo' and conversaciones_clave_directa is null and conversaciones_titulo is not null` | Directo: con clave_directa y sin título. Grupo: con título y sin clave_directa. |
| `fk_conversaciones_usuarios` | FK | `(conversaciones_creador_id) → usuarios(usuarios_id) · ON DELETE RESTRICT` | El creador debe ser un usuario existente. |

## Tabla `participantes`

Tabla puente N:M entre `usuarios` y `conversaciones`: dice quién pertenece a cada conversación, cuándo leyó por última vez y si ya salió.

| # | Columna | Tipo | ¿Nulo? | Por defecto | Clave | Descripción |
|---|---|---|---|---|---|---|
| 1 | `participantes_conversacion_id` | `int(10) unsigned` | No | — | PK, FK → conversaciones.conversaciones_id | Conversación a la que pertenece el participante. |
| 2 | `participantes_usuario_id` | `int(10) unsigned` | No | — | PK, FK → usuarios.usuarios_id | Usuario que participa en la conversación. |
| 3 | `participantes_fecha_union` | `datetime` | No | current_timestamp() | — | Fecha y hora en que entró a la conversación. |
| 4 | `participantes_fecha_ultima_lectura` | `datetime` | Sí | NULL | — | Última vez que el usuario leyó esta conversación. NULL = nunca. Sirve para contar mensajes no leídos. |
| 5 | `participantes_fecha_salida` | `datetime` | Sí | NULL | — | Fecha y hora en que salió. NULL = sigue dentro. La fila no se borra para conservar el historial. |

**Restricciones**

| Nombre | Tipo | Definición | Qué garantiza |
|---|---|---|---|
| `pk_participantes` | PK | `(participantes_conversacion_id, participantes_usuario_id)` | Clave primaria. |
| `ck_participantes_salida_posterior_a_union` | CHECK | `participantes_fecha_salida is null or participantes_fecha_salida >= participantes_fecha_union` | No se puede salir antes de haber entrado. |
| `fk_participantes_conversaciones` | FK | `(participantes_conversacion_id) → conversaciones(conversaciones_id) · ON DELETE CASCADE` | La conversación debe existir. Al borrar la conversación se borran sus participantes. |
| `fk_participantes_usuarios` | FK | `(participantes_usuario_id) → usuarios(usuarios_id) · ON DELETE RESTRICT` | El usuario debe existir. No se puede borrar un usuario que participa en conversaciones. |

## Tabla `mensajes`

Mensajes enviados dentro de una conversación por uno de sus participantes.

| # | Columna | Tipo | ¿Nulo? | Por defecto | Clave | Descripción |
|---|---|---|---|---|---|---|
| 1 | `mensajes_id` | `bigint(20) unsigned` | No | AUTO_INCREMENT | PK | Identificador único del mensaje (autoincremental). También define el orden dentro de la conversación. |
| 2 | `mensajes_conversacion_id` | `int(10) unsigned` | No | — | FK → participantes.participantes_conversacion_id | Conversación donde se envió el mensaje. |
| 3 | `mensajes_remitente_id` | `int(10) unsigned` | No | — | FK → participantes.participantes_usuario_id | Usuario que lo envió. Debe ser participante de esa conversación. |
| 4 | `mensajes_texto` | `text` | No | — | — | Texto del mensaje. Entre 1 y 4000 caracteres. |
| 5 | `mensajes_fecha_creacion` | `datetime` | No | current_timestamp() | — | Fecha y hora de envío. |
| 6 | `mensajes_fecha_edicion` | `datetime` | Sí | NULL | — | Fecha y hora de la última edición. NULL = nunca se editó. |
| 7 | `mensajes_fecha_eliminacion` | `datetime` | Sí | NULL | — | Borrado lógico («borrar para todos»). NULL = visible. |

**Restricciones**

| Nombre | Tipo | Definición | Qué garantiza |
|---|---|---|---|
| `pk_mensajes` | PK | `(mensajes_id)` | Clave primaria. |
| `ck_mensajes_texto_longitud` | CHECK | `char_length(mensajes_texto) between 1 and 4000` | El mensaje no puede estar vacío ni pasar de 4000 caracteres. |
| `fk_mensajes_participantes` | FK | `(mensajes_conversacion_id, mensajes_remitente_id) → participantes(participantes_conversacion_id, participantes_usuario_id) · ON DELETE CASCADE` | Quien envía debe ser participante de esa conversación. Al borrar la conversación se borran sus mensajes. |

## Dominios (valores permitidos)

| Campo | Valores |
|---|---|
| `conversaciones_tipo` | `directa`, `grupo` |
| `usuarios_activo` | `0` (inactivo), `1` (activo) |
