# Seguridad y control de acceso

Script: [`sql/03_usuarios_y_permisos.sql`](../sql/03_usuarios_y_permisos.sql). Usa el principio de **mínimo privilegio**: cada usuario de base de datos puede hacer solo lo que necesita.

## Usuarios y permisos

| Usuario | Para quién | Puede | No puede |
|---|---|---|---|
| `usr_app` | La API | `SELECT`, `INSERT`, `UPDATE` en las 4 tablas | `DELETE`, modificar la estructura |
| `usr_reportes` | Análisis y reportes | `SELECT` en `conversaciones` y `participantes`, y en columnas **no sensibles** de `usuarios` y `mensajes` | Leer `usuarios_clave_hash`, `usuarios_correo` ni `mensajes_texto`; escribir |
| `usr_admin` | Administración de esta base | Todo sobre `redsocial.*`, incluido borrar | — |

## Datos sensibles

| Dato | Por qué es sensible | Protección actual |
|---|---|---|
| `usuarios_clave_hash` | Permite intentar descifrar contraseñas | Solo se guarda su hash; `usr_reportes` no lo puede leer |
| `usuarios_correo` | Dato personal | `usr_reportes` no lo puede leer |
| `mensajes_texto` | Conversaciones privadas | `usr_reportes` no lo puede leer |

## Qué se comprobó

Probado en MariaDB 10.11:

| Prueba | Resultado |
|---|---|
| `usr_app` lee usuarios, inserta un mensaje | Permitido |
| `usr_app` borra un mensaje | **Denegado** (error 1142) |
| `usr_reportes` cuenta mensajes | Permitido |
| `usr_reportes` lee la clave cifrada, el correo o el texto de mensajes | **Denegado** (error 1143) |
| `usr_reportes` inserta un usuario | **Denegado** (error 1142) |
| `usr_admin` borra un mensaje | Permitido |

## Lo que NO cubre

- **Las contraseñas del script son marcadores** (`CAMBIAR_CLAVE_...`). Cámbialas y no las subas a GitHub.
- Los usuarios están creados para `localhost`. Con una base en otro servidor hay que ajustar el host.
- **XAMPP deja a `root` sin contraseña.** Es aceptable en tu computadora y peligroso en cualquier servidor accesible desde fuera.
- No hay conexión cifrada (TLS) ni cifrado de la base en disco.
- Los mensajes **no** tienen cifrado de extremo a extremo: quien administra la base puede leerlos.
- MariaDB y MySQL no tienen seguridad por fila: que un usuario solo vea **sus** conversaciones lo debe garantizar la API.
- No hay registro de auditoría de quién consultó qué.
