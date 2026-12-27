# Reglas de negocio, borrado y auditoría

## Reglas de negocio

**BD** = la base de datos la hace cumplir con una restricción. **App** = depende del código de la aplicación (la base no la protege).

| ID | Regla | ¿Quién la hace cumplir? |
|---|---|---|
| RN-01 | El nombre de usuario es único y tiene al menos 3 caracteres. | **BD**: `uq_usuarios_nombre_usuario`, `ck_usuarios_nombre_usuario` |
| RN-02 | El correo es único y debe contener «@». | **BD**: `uq_usuarios_correo`, `ck_usuarios_correo` (validación básica) |
| RN-03 | La contraseña nunca se guarda en texto plano, solo su hash (resumen cifrado de una sola vía). | **App** (la columna se llama `usuarios_clave_hash`, pero la base no puede comprobar qué se guarda) |
| RN-04 | Los usuarios no se borran: se desactivan con `usuarios_activo = 0`. | **BD** impide borrar usuarios con historial (`fk_participantes_usuarios`); **App** debe usar la desactivación |
| RN-05 | Un usuario desactivado no puede iniciar sesión. | **App** |
| RN-06 | Solo existe un chat directo por pareja de usuarios. | **BD**: `uq_conversaciones_clave_directa` evita claves repetidas · **App**: construir la clave como `idMenor-idMayor` y no permitir un chat con uno mismo. La base acepta `1-1` y también `2-1` junto a `1-2` (comprobado). Un `CHECK` opcional lo evitaría; se probó y **no está aplicado**. |
| RN-07 | Un chat directo tiene clave y no tiene título. Un grupo tiene título y no tiene clave. | **BD**: `ck_conversaciones_campos_por_tipo` |
| RN-08 | Un chat directo tiene exactamente 2 participantes. | **App** (la base no cuenta participantes) |
| RN-09 | Solo un participante puede enviar mensajes a una conversación. | **BD**: `fk_mensajes_participantes` |
| RN-10 | Quien ya salió de una conversación (`participantes_fecha_salida` con valor) no puede enviar mensajes nuevos. | **App** (la clave foránea no mira `fecha_salida`) |
| RN-11 | Un mensaje tiene entre 1 y 4000 caracteres. | **BD**: `ck_mensajes_texto_longitud` |
| RN-12 | Solo el autor puede editar o borrar su mensaje. | **App** |
| RN-13 | Un mensaje no se borra: se marca con `mensajes_fecha_eliminacion` («borrar para todos»). | **App** (convención) |
| RN-14 | Quien sale de una conversación se marca con `participantes_fecha_salida`. Nunca se borra la fila del participante. | **App** (convención). Borrarla eliminaría también sus mensajes por la cascada. |
| RN-15 | `participantes_fecha_salida` no puede ser anterior a `participantes_fecha_union`. | **BD**: `ck_participantes_salida_posterior_a_union` |
| RN-16 | Mensajes no leídos = mensajes de otras personas posteriores a `participantes_fecha_ultima_lectura`. | **App** (consulta 2 de `examples/queries.sql`) |
| RN-17 | Borrar una conversación borra sus participantes y mensajes. Solo lo hace el rol administrador. | **BD**: `ON DELETE CASCADE` · permisos: [07_seguridad_y_roles.md](07_seguridad_y_roles.md) |
| RN-18 | Todo grupo debe tener al menos un participante con rol `admin`. Puede haber varios. | **App** (la base acepta grupos con 0 o varios admins; comprobado) |
| RN-19 | En un chat directo todos los participantes tienen rol `miembro`. | **App** |

Las reglas marcadas **App** no están protegidas por la base de datos. Si se quisiera, RN-08, RN-10, RN-18 y RN-19 se podrían reforzar con *triggers*. No están implementados.

## Borrado lógico y físico

| Dato | Se borra físicamente | Cómo se «elimina» |
|---|---|---|
| Usuario | No (la base lo impide si tiene historial) | `usuarios_activo = 0` |
| Mensaje | No | `mensajes_fecha_eliminacion = NOW()` |
| Participante | No | `participantes_fecha_salida = NOW()` |
| Conversación | Solo el administrador (cascada a participantes y mensajes) | — |

## Auditoría y trazabilidad

| Tabla | Campos de auditoría |
|---|---|
| `usuarios` | `usuarios_fecha_creacion`, `usuarios_fecha_actualizacion` (se actualiza sola), `usuarios_activo` |
| `conversaciones` | `conversaciones_fecha_creacion` |
| `participantes` | `participantes_fecha_union`, `participantes_fecha_salida`, `participantes_fecha_ultima_lectura` |
| `mensajes` | `mensajes_fecha_creacion`, `mensajes_fecha_edicion`, `mensajes_fecha_eliminacion` |

**Lo que no cubre:** no hay una tabla de historial. Si un mensaje se edita, no se conserva su texto anterior, y no se sabe *quién* borró o editó algo ni quién cambió un usuario. Para eso haría falta una tabla de historial (por ejemplo `messages_history`) o `*_updated_by`.
