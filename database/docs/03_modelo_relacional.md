# Modelo relacional (esquema lógico)

Notación: **PK** clave primaria · *FK* clave foránea · UK único.

```
usuarios (
  usuarios_id PK,
  usuarios_nombre_usuario UK, usuarios_correo UK, usuarios_clave_hash,
  usuarios_nombre_visible, usuarios_activo, usuarios_fecha_creacion, usuarios_fecha_actualizacion
)

conversaciones (
  conversaciones_id PK,
  conversaciones_tipo, conversaciones_titulo, conversaciones_clave_directa UK,
  conversaciones_creador_id FK → usuarios(usuarios_id),
  conversaciones_fecha_creacion
)

participantes (
  participantes_conversacion_id PK FK → conversaciones(conversaciones_id),
  participantes_usuario_id         PK FK → usuarios(usuarios_id),
  participantes_fecha_union, participantes_fecha_ultima_lectura, participantes_fecha_salida
)

mensajes (
  mensajes_id PK,
  mensajes_conversacion_id, mensajes_remitente_id,
  mensajes_texto, mensajes_fecha_creacion, mensajes_fecha_edicion, mensajes_fecha_eliminacion,
  FK (mensajes_conversacion_id, mensajes_remitente_id)
     → participantes(participantes_conversacion_id, participantes_usuario_id)
)
```

Los tipos, longitudes y restricciones de cada columna están en el [diccionario de datos](04_diccionario_de_datos.md).

## Normalización

**Primera forma normal (1FN):** todos los valores son atómicos. La lista de participantes no se guarda en una columna de `conversaciones`, sino en filas de `participantes`.

**Segunda forma normal (2FN):** en `participantes`, la clave es compuesta (conversación, usuario), y todas las demás columnas dependen de **ambas** a la vez (cuándo entró, cuándo leyó y cuándo salió *ese usuario en esa conversación*). En las demás tablas la clave tiene una sola columna, así que no hay dependencias parciales.

**Tercera forma normal (3FN):** no hay dependencias transitivas. Por ejemplo, `mensajes` no guarda el nombre de quien envía: se obtiene con un `JOIN` a `usuarios`. Si el usuario cambia su nombre, se cambia en un solo lugar.

## Redundancia deliberada

`conversaciones_clave_directa` (por ejemplo `1-2`) es un dato **derivado**: se calcula a partir de los dos usuarios de un chat directo. Se guarda a propósito para que la base de datos pueda garantizar con un `UNIQUE` que no existan dos chats directos entre las mismas personas. Es una decisión consciente de diseño y no un descuido de normalización. A cambio, la aplicación debe construir la clave siempre como `idMenor-idMayor`.
