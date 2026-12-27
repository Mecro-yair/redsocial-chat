# Modelo entidad-relación (MER)

```mermaid
erDiagram
    usuarios ||--o{ participantes : "participa"
    conversaciones ||--o{ participantes : "tiene"
    participantes ||--o{ mensajes : "envía"

    usuarios {
        int usuarios_id PK
        varchar usuarios_nombre_usuario UK
        varchar usuarios_correo UK
        varchar usuarios_clave_hash
        varchar usuarios_nombre_visible
        boolean usuarios_activo
        datetime usuarios_fecha_creacion
        datetime usuarios_fecha_actualizacion
    }
    conversaciones {
        int conversaciones_id PK
        enum conversaciones_tipo
        varchar conversaciones_titulo
        varchar conversaciones_clave_directa UK
        datetime conversaciones_fecha_creacion
    }
    participantes {
        int participantes_conversacion_id PK, FK
        int participantes_usuario_id PK, FK
        enum participantes_rol
        datetime participantes_fecha_union
        datetime participantes_fecha_ultima_lectura
        datetime participantes_fecha_salida
    }
    mensajes {
        bigint mensajes_id PK
        int mensajes_conversacion_id FK
        int mensajes_remitente_id FK
        text mensajes_texto
        datetime mensajes_fecha_creacion
        datetime mensajes_fecha_edicion
        datetime mensajes_fecha_eliminacion
    }
```

`PK` clave primaria · `FK` clave foránea · `UK` valor único.

# Modelo entidad-relación (MER) EN WORKBENCH

<img width="1367" height="757" alt="Captura de pantalla 2026-12-26 220027" src="https://github.com/user-attachments/assets/f1900ed6-fea6-4e27-a083-c7399c8c5fdb" />


## Entidades

| Entidad | Qué representa |
|---|---|
| `usuarios` | Una persona registrada. |
| `conversaciones` | Un chat, de dos personas o de grupo. |
| `participantes` | La pertenencia de un usuario a una conversación (resuelve la relación N:M). |
| `mensajes` | Un mensaje enviado por un participante dentro de su conversación. |

## Relaciones y cardinalidades

| Relación | Cardinalidad | Lectura |
|---|---|---|
| `usuarios` – `participantes` | 1:N | Un usuario puede participar en 0 o más conversaciones. |
| `conversaciones` – `participantes` | 1:N | Una conversación tiene varios participantes (exactamente 2 en un chat directo). |
| `participantes` – `mensajes` | 1:N | Un participante envía 0 o más mensajes. Cada mensaje lo envía exactamente un participante. |
| `usuarios` – `conversaciones` (participan) | **N:M** | Un usuario está en muchas conversaciones y una conversación tiene muchos usuarios. Se resuelve con la tabla `participantes`. |

## Decisión importante

`mensajes` se relaciona con `participantes` y **no directamente con `usuarios`**. Así la clave foránea compuesta `(mensajes_conversacion_id, mensajes_remitente_id)` impide que alguien envíe un mensaje a una conversación en la que no participa.

## Relaciones (claves foráneas)

La base tiene **exactamente 3 relaciones**, y cada una cumple una función distinta:

| Relación | Para qué existe |
|---|---|
| `participantes` → `conversaciones` | Un participante pertenece a una conversación que existe. Al borrarla se borran sus participantes. |
| `participantes` → `usuarios` | Un participante es un usuario que existe. Impide borrar un usuario con historial. |
| `mensajes` → `participantes` (compuesta: conversación + remitente) | Un mensaje lo envía alguien que participa en **esa** conversación. |

### Relaciones que NO existen a propósito

| Relación que no hay | Por qué sobraría |
|---|---|
| `mensajes` → `conversaciones` | Ya está incluida en la clave compuesta hacia `participantes`, que contiene la conversación. |
| `mensajes` → `usuarios` | El remitente ya se relaciona con `usuarios` a través de `participantes`. Otra relación directa diría lo mismo dos veces. |
| `conversaciones` → `usuarios` (quién creó la conversación) | No es necesaria para el funcionamiento del chat. Se quitó. |

> Diagrama generado por Workbench: **Database → Reverse Engineer**. Si lo exportas (File → Export → Export as PNG), guárdalo en `docs/img/` y enlázalo aquí.
