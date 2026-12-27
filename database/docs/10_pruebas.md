# Pruebas de la base de datos

## Cómo ejecutarlas

Con MySQL de XAMPP encendido:

```bash
pip install pymysql
python tests/run_tests.py
```

El programa crea una base temporal `redsocial_test` (**no toca tu base `redsocial`**), ejecuta cada prueba dentro de una transacción que se deshace, y borra la base temporal al terminar. Por defecto se conecta a `127.0.0.1:3306` con el usuario `root` sin contraseña, como XAMPP. Se puede cambiar con las variables `DB_HOST`, `DB_PORT`, `DB_USER` y `DB_PASSWORD`.

## Resultado verificado

En MariaDB 10.11: **23 pruebas, 23 aprobadas**.

Para comprobar que las pruebas realmente detectan errores, se ejecutaron contra una copia del esquema **sin** `ck_mensajes_texto_longitud` y sin `uq_conversaciones_clave_directa`: fallaron exactamente T05, T10 y T11, que dependen de esas reglas.

También se probó una copia donde `participantes_rol` es texto libre (`VARCHAR`) en vez de `ENUM`: falló exactamente T18.

## Checklist

### Reglas que deben ser rechazadas

| ID | Prueba | Protege |
|---|---|---|
| T01 | nombre de usuario de 2 letras | `ck_usuarios_nombre_usuario` |
| T02 | correo repetido | `uq_usuarios_correo` |
| T03 | nombre de usuario repetido | `uq_usuarios_nombre_usuario` |
| T04 | correo sin «@» | `ck_usuarios_correo` |
| T05 | segundo chat directo entre los mismos usuarios | `uq_conversaciones_clave_directa` |
| T06 | chat directo sin `clave_directa` | `ck_conversaciones_campos_por_tipo` |
| T07 | grupo con `clave_directa` | `ck_conversaciones_campos_por_tipo` |
| T08 | grupo sin título | `ck_conversaciones_campos_por_tipo` |
| T09 | chat directo con título | `ck_conversaciones_campos_por_tipo` |
| T10 | mensaje vacío | `ck_mensajes_texto_longitud` |
| T11 | mensaje de más de 4000 caracteres | `ck_mensajes_texto_longitud` |
| T12 | mensaje de quien no es participante | `fk_mensajes_participantes` |
| T13 | mensaje en una conversación inexistente | `fk_mensajes_participantes` |
| T14 | participante con usuario inexistente | `fk_participantes_usuarios` |
| T15 | participante repetido | clave primaria de `participantes` |
| T16 | `fecha_salida` anterior a `fecha_union` | `ck_participantes_salida_posterior_a_union` |
| T17 | borrar un usuario con historial | `fk_participantes_usuarios` |
| T18 | rol inválido en `participantes` (no existe `dueno`) | `ENUM` de `participantes_rol` |

### Casos que deben funcionar

| ID | Prueba |
|---|---|
| T19 | Guardar y leer emojis y acentos (`utf8mb4`) |
| T20 | Crear varios grupos (el `clave_directa` en `NULL` se puede repetir) |
| T21 | Borrar una conversación borra sus participantes y mensajes (cascada) |
| T22 | El seed deja a Alex como `admin` del grupo y a los demás como `miembro` |
| T23 | El rol por defecto es `miembro` (el seed no lo indica en el chat directo) |

## Pruebas manuales

- Ejecutar completo `examples/queries.sql` y revisar el resultado de cada consulta.
- Comprobar los permisos con las pruebas de [07_seguridad_y_roles.md](07_seguridad_y_roles.md).
- Hacer una copia y restaurarla ([09_respaldo_y_recuperacion.md](09_respaldo_y_recuperacion.md)).

## Qué no se prueba

El rendimiento con mucho volumen (solo se comprobó qué índice se elige) y las reglas marcadas **App** en [05_reglas_de_negocio.md](05_reglas_de_negocio.md).
