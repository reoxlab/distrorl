#!/usr/bin/env python3
"""DistroRL db-sqlite.py: carga de base de datos pequena, stdlib python3.
50 000 filas en una transaccion, 5 000 consultas puntuales por indice,
1 000 consultas de rango. Semilla fija 12345. Imprime un JSON.
Uso: python3 db-sqlite.py <db_path>"""
import json, random, sqlite3, sys, time

DB = sys.argv[1] if len(sys.argv) > 1 else "/tmp/distrorl-sqlite.db"
N, Q_POINT, Q_RANGE = 50000, 5000, 1000
rng = random.Random(12345)
rows = [(i, rng.randint(0, 10**6), rng.random() * 1000.0,
         "item-%06d" % rng.randint(0, 999999)) for i in range(N)]
expected_sum = sum(r[1] for r in rows)

t0 = time.monotonic()
con = sqlite3.connect(DB)
cur = con.cursor()
cur.execute("DROP TABLE IF EXISTS bench")
cur.execute("CREATE TABLE bench (id INTEGER PRIMARY KEY, v INTEGER, x REAL, s TEXT)")
cur.execute("CREATE INDEX idx_v ON bench(v)")
cur.executemany("INSERT INTO bench VALUES (?,?,?,?)", rows)
con.commit()
cur.execute("SELECT COUNT(*), SUM(v) FROM bench")
count, db_sum = cur.fetchone()
for _ in range(Q_POINT):
    cur.execute("SELECT x FROM bench WHERE v = ?", (rng.randint(0, 10**6),))
    cur.fetchone()
for _ in range(Q_RANGE):
    lo = rng.randint(0, 10**6 - 1000)
    cur.execute("SELECT COUNT(*) FROM bench WHERE v BETWEEN ? AND ?",
                (lo, lo + 1000))
    cur.fetchone()
con.close()
el = time.monotonic() - t0
ok = (count == N and db_sum == expected_sum)
print(json.dumps({"seconds": round(el, 3), "rows": count,
                  "checksum_ok": ok, "expected_sum": expected_sum,
                  "db_sum": db_sum}))
sys.exit(0 if ok else 3)
