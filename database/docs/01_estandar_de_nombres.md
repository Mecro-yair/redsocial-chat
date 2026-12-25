# Estándar de nombres

## Regla principal

> **Cada columna se llama `<tabla>_<atributo>`**, usando el nombre exacto de su tabla. Todo está en **español, en minúsculas, con `snake_case` y sin tildes ni «ñ»** (`conversaciones`, no `conversaciónes`).

| Tabla | Ejemplos de columnas |
|---|---|
| `usuarios` | `usuarios_id`, `usuarios_nombre_usuario`, `usuarios_correo`, `usuarios_fecha_creacion` |
| `conversaciones` | `conversaciones_id`, `conversaciones_tipo`, `conversaciones_creador_id` |
| `participantes` | `participantes_conversacion_id`, `participantes_usuario_id`, `participantes_fecha_salida` |
| `mensajes` | `mensajes_id`, `mensajes_texto`, `mensajes_remitente_id` |

## Claves foráneas

Una clave foránea **lleva el prefijo de la tabla donde está**, no el de la tabla a la que apunta:

| Columna | Pertenece a | Apunta a |
|---|---|---|
| `mensajes_remitente_id` | `mensajes` | `participantes.participantes_usuario_id` |
| `conversaciones_creador_id` | `conversaciones` | `usuarios.usuarios_id` |
| `participantes_usuario_id` | `participantes` | `usuarios.usuarios_id` |

La relación no se deduce del nombre de la columna sino de la restricción `fk_...` (ver abajo).

## Reglas generales

- **Tablas:** plural, minúsculas, `snake_case`, en español (`usuarios`, `mensajes`). Las tablas puente se nombran por la relación (`participantes`).
- **Columnas:** minúsculas y `snake_case`, sin tildes ni espacios (`fecha_union`, `conversacion_id`).
- **Valores de tipo lista (`ENUM`):** minúsculas y en español (`directa`, `grupo`).
- **Usuarios de la base de datos:** prefijo `usr_` (`usr_app`, `usr_reportes`, `usr_admin`).
- **Sufijos con significado fijo:**

| Sufijo | Significa | Ejemplo |
|---|---|---|
| `_id` | Identificador o clave foránea | `usuarios_id`, `mensajes_remitente_id` |
| `_fecha_...` | Fecha y hora de un evento | `mensajes_fecha_creacion`, `participantes_fecha_salida` |
| `_creador_id` | Usuario que creó el registro | `conversaciones_creador_id` |
| `_activo` | Valor sí/no | `usuarios_activo` |
| `_hash` | Valor cifrado de una sola vía | `usuarios_clave_hash` |
| `_clave_...` | Clave calculada | `conversaciones_clave_directa` |

Los sufijos de fecha se escriben `_fecha_<evento>` y no `_creado_en` para no depender del género de la palabra (la conversación *creada*, el mensaje *creado*).

## Restricciones e índices

| Prefijo | Qué es | Formato | Ejemplo |
|---|---|---|---|
| `pk_` | Clave primaria | `pk_<tabla>` | MySQL y MariaDB siempre la llaman `PRIMARY` |
| `fk_` | Clave foránea | `fk_<tabla>_<tabla_referenciada>` | `fk_mensajes_participantes` |
| `uq_` | Único | `uq_<tabla>_<columna>` | `uq_usuarios_correo` |
| `ck_` | Regla `CHECK` | `ck_<tabla>_<regla>` | `ck_mensajes_texto_longitud` |
| `idx_` | Índice | `idx_<tabla>_<columnas>` | `idx_participantes_usuario_id` |

## Glosario (nombre anterior en inglés → nombre actual)

| Antes | Ahora |
|---|---|
| `users` / `users_username` / `users_email` | `usuarios` / `usuarios_nombre_usuario` / `usuarios_correo` |
| `users_password_hash` / `users_display_name` / `users_is_active` | `usuarios_clave_hash` / `usuarios_nombre_visible` / `usuarios_activo` |
| `conversations` / `..._type` / `..._title` | `conversaciones` / `..._tipo` / `..._titulo` |
| `conversations_direct_key` / `..._created_by` | `conversaciones_clave_directa` / `..._creador_id` |
| `participants` (antes `conversation_participants`) | `participantes` |
| `..._joined_at` / `..._last_read_at` / `..._left_at` | `..._fecha_union` / `..._fecha_ultima_lectura` / `..._fecha_salida` |
| `messages` / `..._sender_id` / `..._body` | `mensajes` / `..._remitente_id` / `..._texto` |
| `..._created_at` / `..._edited_at` / `..._deleted_at` / `..._updated_at` | `..._fecha_creacion` / `..._fecha_edicion` / `..._fecha_eliminacion` / `..._fecha_actualizacion` |
| valores `direct` / `group` | `directa` / `grupo` |

## Decisión sobre la tabla puente

Con este estándar, una tabla llamada `conversacion_participantes` tendría columnas como `conversacion_participantes_fecha_ultima_lectura` (47 caracteres). Por eso la tabla puente se llama **`participantes`**. Si prefieres el nombre largo, hay que cambiarlo también en todas sus columnas, restricciones y consultas.

## Ventajas y costos del estándar

- ✅ **Sin ambigüedad en los `JOIN`:** no hace falta poner alias en los `SELECT` porque ninguna columna se repite entre tablas.
- ✅ Se sabe de qué tabla viene una columna con solo leer su nombre.
- ⚠️ **Nombres más largos.**
- ⚠️ **No es la convención más extendida.** Muchos equipos usan `id` y `usuario_id`, y muchos frameworks (ORMs) esperan una columna `id`. Con este estándar hay que indicarle al ORM el nombre de cada clave primaria. Es válido mientras se aplique en todas las tablas y se documente.
