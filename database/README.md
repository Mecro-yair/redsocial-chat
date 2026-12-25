# Base de datos: red social con chat

Base de datos relacional para una red social donde las personas chatean de a dos o en grupo. Motor: MariaDB (XAMPP) o MySQL 8.

## Estructura

```
database/
├── sql/
│   ├── 01_schema.sql                 # crea la base y las tablas (DDL)
│   ├── 02_seed.sql                   # datos de ejemplo
│   └── 03_usuarios_y_permisos.sql    # usuarios de BD con mínimo privilegio
├── examples/
│   └── queries.sql                   # consultas de práctica
├── tests/
│   └── run_tests.py                  # 21 pruebas automáticas
└── docs/
    ├── 01_estandar_de_nombres.md
    ├── 02_modelo_entidad_relacion.md
    ├── 03_modelo_relacional.md
    ├── 04_diccionario_de_datos.md
    ├── 05_reglas_de_negocio.md       # incluye borrado y auditoría
    ├── 06_indices.md
    ├── 07_seguridad_y_roles.md
    ├── 08_volumetria.md
    ├── 09_respaldo_y_recuperacion.md
    └── 10_pruebas.md
```

## Cómo ejecutarlo

Con MySQL encendido en XAMPP, abre MySQL Workbench (o DBeaver o phpMyAdmin) y ejecuta en orden:

1. `sql/01_schema.sql`: **borra la base `redsocial` si ya existe** y la crea de nuevo.
2. `sql/02_seed.sql`: inserta 3 usuarios, un chat directo y un grupo.
3. `sql/03_usuarios_y_permisos.sql` *(opcional)*: crea los usuarios de BD. Cambia antes las contraseñas.
4. Practica con `examples/queries.sql`.

Para correr las pruebas: `pip install pymysql` y `python tests/run_tests.py`.

## Qué incluye la documentación

| Entregable | Archivo |
|---|---|
| Estándar de nombres (`tabla_atributo`) | [01](docs/01_estandar_de_nombres.md) |
| Modelo entidad-relación | [02](docs/02_modelo_entidad_relacion.md) |
| Modelo relacional y normalización | [03](docs/03_modelo_relacional.md) |
| Diccionario de datos | [04](docs/04_diccionario_de_datos.md) |
| Reglas de negocio, borrado y auditoría | [05](docs/05_reglas_de_negocio.md) |
| Estrategia de indexación | [06](docs/06_indices.md) |
| Seguridad y roles | [07](docs/07_seguridad_y_roles.md) |
| Volumetría | [08](docs/08_volumetria.md) |
| Respaldo y recuperación | [09](docs/09_respaldo_y_recuperacion.md) |
| Pruebas | [10](docs/10_pruebas.md) |
| Scripts DDL y datos semilla | [`sql/`](sql/) |

## Qué se verificó

Todo se ejecutó en **MariaDB 10.11**: el esquema y los datos, las consultas de práctica, las 21 pruebas (21 aprobadas), los permisos de cada usuario, la elección de índices con 200 000 mensajes y la copia y restauración. El diccionario de datos se generó desde la base real.

## Pendiente

- **Migraciones versionadas** (Alembic o Flyway) en lugar de un solo script con `DROP DATABASE`.
- Diagrama de flujo o casos de uso.
- *Triggers* para las reglas que hoy dependen de la aplicación (ver [05](docs/05_reglas_de_negocio.md)).
- Historial de cambios de mensajes y usuarios.
- Probar los scripts en MySQL 8 (solo se probaron en MariaDB).
