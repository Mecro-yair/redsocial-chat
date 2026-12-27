"""Pruebas de la base de datos (integridad, restricciones y casos límite).

Crea una base TEMPORAL llamada redsocial_test (no toca tu base "redsocial"),
ejecuta cada prueba dentro de una transacción y la deshace al terminar.

Requisitos:  pip install pymysql
Uso:         python run_tests.py
Variables opcionales: DB_HOST (127.0.0.1), DB_PORT (3306), DB_USER (root), DB_PASSWORD (vacía)
"""
import os
import re
import sys
from pathlib import Path

import pymysql
from pymysql.constants import CLIENT

SQL_DIR = Path(__file__).resolve().parent.parent / "sql"
TEST_DB = "redsocial_test"

# Códigos de error: 1062 duplicado, 1451/1452 clave foránea,
# 4025 CHECK (MariaDB) y 3819 CHECK (MySQL 8).
DUP, FK_PARENT, FK_CHILD, CHECK, ENUM_INVALIDO = {1062}, {1451}, {1452}, {4025, 3819}, {1265}

# (id, descripción, sql, esperado). esperado = None si debe funcionar, o un conjunto de códigos.
TESTS = [
    ("T01", "nombre de usuario de 2 letras",                  "INSERT INTO usuarios (usuarios_nombre_usuario,usuarios_correo,usuarios_clave_hash,usuarios_nombre_visible) VALUES ('ab','x@mail.com','h','X')", CHECK),
    ("T02", "correo repetido",                        "INSERT INTO usuarios (usuarios_nombre_usuario,usuarios_correo,usuarios_clave_hash,usuarios_nombre_visible) VALUES ('otro','alex@mail.com','h','X')", DUP),
    ("T03", "nombre de usuario repetido",                     "INSERT INTO usuarios (usuarios_nombre_usuario,usuarios_correo,usuarios_clave_hash,usuarios_nombre_visible) VALUES ('alex','nuevo@mail.com','h','X')", DUP),
    ("T04", "correo sin @",                           "INSERT INTO usuarios (usuarios_nombre_usuario,usuarios_correo,usuarios_clave_hash,usuarios_nombre_visible) VALUES ('nuevo','sin-arroba','h','X')", CHECK),
    ("T05", "segundo chat directo entre los mismos (1-2)", "INSERT INTO conversaciones (conversaciones_tipo,conversaciones_clave_directa) VALUES ('directa','1-2')", DUP),
    ("T06", "chat directo sin clave_directa",           "INSERT INTO conversaciones (conversaciones_tipo) VALUES ('directa')", CHECK),
    ("T07", "grupo con clave_directa",                  "INSERT INTO conversaciones (conversaciones_tipo,conversaciones_titulo,conversaciones_clave_directa) VALUES ('grupo','G','9-9')", CHECK),
    ("T08", "grupo sin título",                      "INSERT INTO conversaciones (conversaciones_tipo) VALUES ('grupo')", CHECK),
    ("T09", "chat directo con título",               "INSERT INTO conversaciones (conversaciones_tipo,conversaciones_titulo,conversaciones_clave_directa) VALUES ('directa','T','5-6')", CHECK),
    ("T10", "mensaje vacío",                         "INSERT INTO mensajes (mensajes_conversacion_id,mensajes_remitente_id,mensajes_texto) VALUES (1,1,'')", CHECK),
    ("T11", "mensaje de más de 4000 caracteres",     "INSERT INTO mensajes (mensajes_conversacion_id,mensajes_remitente_id,mensajes_texto) VALUES (1,1,REPEAT('a',4001))", CHECK),
    ("T12", "mensaje de quien NO es participante",   "INSERT INTO mensajes (mensajes_conversacion_id,mensajes_remitente_id,mensajes_texto) VALUES (1,3,'intruso')", FK_CHILD),
    ("T13", "mensaje en conversación inexistente",   "INSERT INTO mensajes (mensajes_conversacion_id,mensajes_remitente_id,mensajes_texto) VALUES (99,1,'hola')", FK_CHILD),
    ("T14", "participante con usuario inexistente",  "INSERT INTO participantes (participantes_conversacion_id,participantes_usuario_id) VALUES (1,99)", FK_CHILD),
    ("T15", "participante repetido en la conversación", "INSERT INTO participantes (participantes_conversacion_id,participantes_usuario_id) VALUES (1,1)", DUP),
    ("T16", "salir antes de haber entrado (fecha_salida < fecha_union)", "UPDATE participantes SET participantes_fecha_salida = '2000-01-01' WHERE participantes_conversacion_id=1 AND participantes_usuario_id=1", CHECK),
    ("T17", "borrar un usuario que ya tiene historial", "DELETE FROM usuarios WHERE usuarios_id = 1", FK_PARENT),
    ("T18", "rol inválido en participantes (no existe 'dueno')", "UPDATE participantes SET participantes_rol = 'dueno' WHERE participantes_conversacion_id = 2 AND participantes_usuario_id = 1", ENUM_INVALIDO),
    ("T19", "emojis y acentos en un mensaje (utf8mb4)", "INSERT INTO mensajes (mensajes_conversacion_id,mensajes_remitente_id,mensajes_texto) VALUES (1,1,'Prueba 😀🔥 ñandú')", None),
    ("T20", "dos grupos (clave_directa NULL se puede repetir)", "INSERT INTO conversaciones (conversaciones_tipo,conversaciones_titulo) VALUES ('grupo','Otro')", None),
    ("T21", "borrar una conversación borra sus participantes y mensajes",
        "DELETE FROM conversaciones WHERE conversaciones_id = 2", None),
    ("T22", "el seed deja a Alex como admin del grupo y a los demás como miembro", "SELECT 1", None),
    ("T23", "el rol por defecto es miembro (el seed no lo indica en el chat directo)", "SELECT 1", None),
]
# Verificaciones extra tras una prueba que debe funcionar: (id, sql, valor_esperado)
VERIFY = {
    "T22": ("SELECT GROUP_CONCAT(participantes_usuario_id, ':', participantes_rol ORDER BY participantes_usuario_id) FROM participantes WHERE participantes_conversacion_id = 2", "1:admin,2:miembro,3:miembro"),
    "T23": ("SELECT GROUP_CONCAT(participantes_rol) FROM participantes WHERE participantes_conversacion_id = 1", "miembro,miembro"),
    "T21": ("SELECT (SELECT COUNT(*) FROM mensajes WHERE mensajes_conversacion_id=2) + "
            "(SELECT COUNT(*) FROM participantes WHERE participantes_conversacion_id=2)", 0),
    "T19": ("SELECT mensajes_texto FROM mensajes ORDER BY mensajes_id DESC LIMIT 1", "Prueba 😀🔥 ñandú"),
}


def connect(db=None):
    return pymysql.connect(
        host=os.getenv("DB_HOST", "127.0.0.1"), port=int(os.getenv("DB_PORT", "3306")),
        user=os.getenv("DB_USER", "root"), password=os.getenv("DB_PASSWORD", ""),
        database=db, charset="utf8mb4", client_flag=CLIENT.MULTI_STATEMENTS, autocommit=False)


def run_script(conn, path):
    sql = re.sub(r"\bredsocial\b", TEST_DB, path.read_text(encoding="utf-8"))
    with conn.cursor() as cur:
        cur.execute(sql)
        while cur.nextset():
            pass
    conn.commit()


def main():
    conn = connect()
    run_script(conn, SQL_DIR / "01_schema.sql")
    run_script(conn, SQL_DIR / "02_seed.sql")
    conn.select_db(TEST_DB)

    passed = failed = 0
    for tid, desc, sql, expected in TESTS:
        status, detail = "PASS", ""
        try:
            with conn.cursor() as cur:
                cur.execute(sql)
                if tid in VERIFY:
                    cur.execute(VERIFY[tid][0])
                    got = cur.fetchone()[0]
                    if got != VERIFY[tid][1]:
                        status, detail = "FAIL", f"verificación: esperaba {VERIFY[tid][1]!r}, obtuvo {got!r}"
            if expected is not None and status == "PASS":
                status, detail = "FAIL", "debía fallar y la base lo aceptó"
        except pymysql.MySQLError as e:
            code = e.args[0]
            if expected is None:
                status, detail = "FAIL", f"debía funcionar y dio error {code}: {e.args[1][:70]}"
            elif code not in expected:
                status, detail = "FAIL", f"error {code} no esperado (esperaba {sorted(expected)})"
        finally:
            conn.rollback()
        passed += status == "PASS"
        failed += status == "FAIL"
        print(f"[{status}] {tid} {desc}" + (f"  -> {detail}" if detail else ""))

    with conn.cursor() as cur:
        cur.execute(f"DROP DATABASE {TEST_DB}")
    conn.close()
    print(f"\n{passed} pasaron, {failed} fallaron de {len(TESTS)} pruebas")
    sys.exit(1 if failed else 0)


if __name__ == "__main__":
    main()
