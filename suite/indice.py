"""Cálculo común para las corridas y la publicación de DistroRL."""
import json
import math
import re
import statistics

REFERENCIA = "debian"
EXTRAS = {"omarchy": "Extra con desbloqueo manual LUKS incluido en el arranque",
          "clear-linux-os": "Extra fuera de la campaña"}
ORDER = [
    ("cpu-7zip-1t", "7-zip 1 hilo"),
    ("cpu-7zip-mt", "7-zip multi"),
    ("cpu-build", "Compilación C"),
    ("cpu-openssl", "OpenSSL AES-256-GCM"),
    ("cpu-nbody", "N-cuerpos C"),
    ("mem-bandwidth", "Memoria BW"),
    ("mem-latency", "Memoria latencia"),
    ("disk-seq-read", "Disco seq lectura"),
    ("disk-seq-write", "Disco seq escritura"),
    ("disk-rand-read-4k", "Disco rand 4k lectura"),
    ("disk-rand-write-4k", "Disco rand 4k escritura"),
    ("db-sqlite", "SQLite"),
    ("sys-boot-kernel", "Arranque kernel"),
    ("sys-boot-userspace", "Arranque userspace"),
    ("sys-boot-graphical", "Arranque gráfico"),
]
PRUEBAS = dict(ORDER)


def resumir(tests):
    """Añade la desviación muestral en la unidad de cada prueba y devuelve los identificadores válidos de tests. Con menos de dos datos se deja nula."""
    validas = []
    for clave in PRUEBAS:
        if clave not in tests:
            continue
        t = tests[clave]
        v = t.get("median")
        t["stdev"] = None
        if (t.get("status") == "ok" and type(v) in (int, float)
                and math.isfinite(v) and v > 0 and type(t.get("higher_is_better")) is bool
                and t.get("unit")):
            validas.append(clave)
            if len(t.get("reps", [])) >= 2:
                t["stdev"] = statistics.stdev(t["reps"])
    return validas


def clasificar(datos, referencia=REFERENCIA):
    """Actualiza los resúmenes por nombre y devuelve dos listas de nombres. La referencia debe pertenecer al grupo completo. Se ordena sin redondear."""
    validas = {n: resumir(r["tests"]) for n, r in datos.items()}
    if referencia in EXTRAS or len(validas.get(referencia, [])) != len(PRUEBAS):
        raise ValueError(f"Referencia ausente o fuera del grupo 15/15: {referencia}")
    base = datos[referencia]["tests"]
    ranking, especiales = [], []
    for nombre, run in sorted(datos.items()):
        claves = validas[nombre]
        faltan = [k for k in PRUEBAS if k not in claves]
        motivo = EXTRAS.get(nombre, "")
        indice = None
        if faltan or motivo:
            especiales.append(nombre)
        else:
            logaritmos = []
            for k in claves:
                t, b = run["tests"][k], base[k]
                if t["unit"] != b["unit"] or t["higher_is_better"] != b["higher_is_better"]:
                    raise ValueError(f"{nombre}, {k}: unidad o sentido incompatible")
                razon = t["median"] / b["median"]
                logaritmos.append(math.log(razon) * (1 if b["higher_is_better"] else -1))
            indice = 100 * math.exp(statistics.mean(logaritmos))
            ranking.append(nombre)
        run["summary"] = dict(media_geometrica=indice, referencia=referencia,
                              n_pruebas=len(claves), pruebas=claves, faltantes=faltan,
                              motivo=motivo or ("Cobertura parcial" if faltan else ""),
                              formula="100 × media geométrica de rendimientos relativos")
    ranking.sort(key=lambda n: -datos[n]["summary"]["media_geometrica"])
    return ranking, especiales


def cargar(carpeta):
    """Lee solo los JSON directos de la carpeta y devuelve rutas y corridas por variante. Ante duplicados se exige seleccionar una corrida."""
    rutas = {}
    for ruta in sorted(carpeta.glob("*.json")):
        nombre = re.sub(r"-[0-9]{8}(-hal)?$", "", ruta.stem)
        if nombre in rutas:
            raise ValueError(f"Corridas duplicadas para {nombre}: {rutas[nombre]}, {ruta}")
        rutas[nombre] = ruta
    return rutas, {n: json.loads(p.read_text()) for n, p in rutas.items()}
