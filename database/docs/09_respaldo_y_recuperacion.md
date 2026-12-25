# Plan de respaldo y recuperación

## Copia de seguridad

Con `mysqldump`, que viene con XAMPP (`C:\xampp\mysql\bin\mysqldump.exe`).

**Linux / macOS:**

```bash
mysqldump -u root --single-transaction --routines --triggers --databases redsocial > backup_redsocial_2026-12-24.sql
```

**Windows (PowerShell o cmd)** — usa `--result-file` en vez de `>`:

```
C:\xampp\mysql\bin\mysqldump.exe -u root --single-transaction --routines --triggers --databases redsocial --result-file=backup_redsocial_2026-12-24.sql
```

En Windows PowerShell 5.1, el operador `>` puede guardar el archivo en UTF-16 y estropear la restauración (no lo probé en Windows; por eso la recomendación de `--result-file`, que se comprobó en Linux).

`--single-transaction` hace la copia sin bloquear la base, y `--databases` incluye el `CREATE DATABASE`.

## Restauración

```bash
mysql -u root < backup_redsocial_2026-12-24.sql
```

Si la base existe, la copia la reemplaza (el dump incluye `DROP TABLE` de cada tabla).

## Qué se comprobó

En MariaDB 10.11: copia → **borrar la base completa** → restaurar. Después de restaurar volvían los mismos datos (mismo número de usuarios y mensajes) y las 16 restricciones (claves, `UNIQUE`, claves foráneas y `CHECK`).

## Los usuarios y permisos no van en la copia

Los usuarios `usr_app`, `usr_reportes` y `usr_admin` viven en la base de sistema `mysql`. En un servidor nuevo hay que volver a ejecutar `sql/03_usuarios_y_permisos.sql`. No lo probé restaurando en un servidor limpio.

## Plan propuesto (valores de ejemplo, no medidos)

| Concepto | Propuesta |
|---|---|
| Frecuencia | Copia completa diaria |
| Retención | 7 copias diarias y 4 semanales |
| **RPO** (cuántos datos se aceptan perder) | Hasta 24 horas |
| **RTO** (cuánto tiempo puede estar caída) | Menos de 30 minutos |
| Prueba de restauración | Una vez al mes, en una base de prueba |

## Precauciones

- Guarda las copias **en otro disco o equipo**, no solo junto a la base.
- Contienen mensajes privados y hashes: **no las subas a GitHub** (el `.gitignore` ya excluye `backup_*.sql`) y protégelas.
- Una copia que nunca se restauró no está comprobada.
