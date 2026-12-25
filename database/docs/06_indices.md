# Estrategia de indexación

## Criterio

Un índice acelera las lecturas pero hace más lentas las escrituras (cada `INSERT` debe actualizarlo) y ocupa espacio. Por eso solo hay índices que sirven a una consulta concreta o a una restricción.

## Índices de la base

| Tabla | Índice | Columnas | Único | Para qué sirve |
|---|---|---|---|---|
| `conversaciones` | `idx_conversaciones_creador_id` | `conversaciones_creador_id` | No | Necesario para la clave foránea del creador y para «conversaciones creadas por X». |
| `conversaciones` | `PRIMARY` | `conversaciones_id` | Sí | Búsqueda por identificador y orden natural de las filas. |
| `conversaciones` | `uq_conversaciones_clave_directa` | `conversaciones_clave_directa` | Sí | Garantiza un solo chat directo por pareja y busca «¿ya existe el chat entre A y B?». |
| `mensajes` | `fk_mensajes_participantes` | `mensajes_conversacion_id`, `mensajes_remitente_id` | No | Lo crea MariaDB automáticamente para la clave foránea compuesta (conversación, remitente). |
| `mensajes` | `idx_mensajes_conversacion_id_id` | `mensajes_conversacion_id`, `mensajes_id` | No | Historial de una conversación ordenado por id y paginado. |
| `mensajes` | `PRIMARY` | `mensajes_id` | Sí | Búsqueda por identificador y orden natural de las filas. |
| `participantes` | `idx_participantes_usuario_id` | `participantes_usuario_id` | No | «Mis conversaciones»: buscar por usuario (la clave primaria empieza por la conversación). |
| `participantes` | `PRIMARY` | `participantes_conversacion_id`, `participantes_usuario_id` | Sí | Búsqueda por identificador y orden natural de las filas. |
| `usuarios` | `PRIMARY` | `usuarios_id` | Sí | Búsqueda por identificador y orden natural de las filas. |
| `usuarios` | `uq_usuarios_correo` | `usuarios_correo` | Sí | Garantiza unicidad y acelera el inicio de sesión por correo. |
| `usuarios` | `uq_usuarios_nombre_usuario` | `usuarios_nombre_usuario` | Sí | Garantiza unicidad y acelera el inicio de sesión por nombre de usuario. |

## Consultas críticas y el índice que usan

| Consulta (`examples/queries.sql`) | Índice |
|---|---|
| Historial de una conversación, últimos 20 mensajes | `idx_mensajes_conversacion_id_id` |
| «Mis conversaciones» | `idx_participantes_usuario_id` |
| ¿Existe el chat directo entre A y B? | `uq_conversaciones_clave_directa` |
| Iniciar sesión por nombre de usuario o correo | `uq_usuarios_nombre_usuario`, `uq_usuarios_correo` |

## Comprobación

Con una base temporal de **1 000 usuarios, 1 000 conversaciones y 200 000 mensajes**, `EXPLAIN` mostró:

- **Historial de la conversación 500:** usa `idx_mensajes_conversacion_id_id` (tipo `range`, unas 200 filas estimadas: las de esa conversación).
- **Conversaciones del usuario 500:** usa `idx_participantes_usuario_id` (tipo `ref`, 1 fila).

**Qué no se midió:** no se midieron tiempos de ejecución, y la comparación con el índice desactivado (`IGNORE INDEX`) no fue concluyente, porque el optimizador estima mal ese caso. Estos resultados confirman *qué índice se elige*, no *cuánto más rápido* es.

## Posibles índices a futuro

| Índice | Cuándo |
|---|---|
| `FULLTEXT (mensajes_texto)` | Si se agrega búsqueda de texto en mensajes. |
| `(mensajes_fecha_creacion)` | Si se hacen reportes por rango de fechas. |

No se crean ahora: ninguna consulta actual los necesita.
