# Volumetría y crecimiento estimado

> **Es una estimación basada en supuestos, no una medición con datos reales.** Sirve para tener un orden de magnitud y decidir cuándo planificar archivado o crecimiento del servidor.

## Supuestos

- Cada usuario participa en **5 conversaciones** (todas directas, por lo que hay `usuarios × 5 / 2` conversaciones y `usuarios × 5` participantes).
- Cada usuario envía **20 mensajes por día**.
- Tamaño medio por fila, incluyendo índices: **mensaje ≈ 180 bytes** (texto de unos 100 bytes más columnas e índices), **usuario ≈ 250 bytes**, conversación ≈ 80 bytes, participante ≈ 50 bytes. Son cifras supuestas; el tamaño real depende del largo de los mensajes.

## Resultado

| Escenario | Usuarios | Conversaciones | Participantes | Mensajes por día | Mensajes en 1 año | Tamaño de `mensajes` en 1 año | Tamaño total aprox. en 1 año |
|---|---|---|---|---|---|---|---|
| Pequeño (MVP) | 1,000 | 2,500 | 5,000 | 20,000 | 7,300,000 | 1.2 GB | 1.2 GB |
| Mediano | 10,000 | 25,000 | 50,000 | 200,000 | 73,000,000 | 12.2 GB | 12.2 GB |
| Grande | 100,000 | 250,000 | 500,000 | 2,000,000 | 730,000,000 | 122.4 GB | 122.4 GB |

La tabla `mensajes` concentra casi todo el espacio. Las demás son despreciables al lado.

## Qué implica

- Con un MVP de pocos miles de usuarios, **cualquier computadora o servidor pequeño alcanza**.
- Con decenas de millones de mensajes, conviene **archivar** (mover mensajes antiguos a otra tabla o base) y vigilar el tamaño de los índices.
- **Particionar `mensajes` por fecha tiene un obstáculo:** según tengo entendido, las tablas particionadas de InnoDB no admiten claves foráneas, y `mensajes` tiene una. Habría que renunciar a esa clave o archivar por otra vía. Confírmalo en la documentación de tu versión antes de decidir.
