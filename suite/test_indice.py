"""Pruebas sintéticas de normalización, cobertura y dispersión."""
import unittest
from indice import PRUEBAS, clasificar, resumir


def corrida():
    """Sin argumentos, devuelve una corrida independiente con una latencia y catorce tasas ficticias."""
    return {"tests": {k: dict(status="ok", median=2, reps=[1, 2, 3],
                              unit="ns" if k == "mem-latency" else "MIPS",
                              higher_is_better=k != "mem-latency") for k in PRUEBAS}}


class Indice(unittest.TestCase):
    """Casos con solución analítica."""

    def test_sentidos(self):
        """Sin argumentos externos ni retorno, comprueba ambos sentidos y el cambio de base."""
        datos = {"a": corrida(), "b": corrida()}
        for t in datos["b"]["tests"].values():
            t["median"] = 4 if t["higher_is_better"] else 1
        for ref, esperado in [("a", 200), ("b", 100)]:
            self.assertEqual(clasificar(datos, ref), (["b", "a"], []))
            self.assertAlmostEqual(datos["b"]["summary"]["media_geometrica"], esperado)
            self.assertAlmostEqual(datos["a"]["summary"]["media_geometrica"], esperado/2)

    def test_geometrica(self):
        """Sin argumentos externos ni retorno, comprueba que una sola razón de 2 aporta la raíz decimoquinta."""
        datos = {"a": corrida(), "b": corrida()}
        datos["b"]["tests"]["mem-latency"]["median"] = 1
        clasificar(datos, "a")
        self.assertAlmostEqual(datos["b"]["summary"]["media_geometrica"], 100*2**(1/15))

    def test_exclusion(self):
        """Sin argumentos externos ni retorno, excluye extras y pruebas faltantes aun si hay claves adicionales."""
        datos = {n: corrida() for n in ("debian", "omarchy", "parcial")}
        t = datos["parcial"]["tests"]
        t["extra"] = t.pop("cpu-build")
        self.assertEqual(clasificar(datos), (["debian"], ["omarchy", "parcial"]))
        for n in ("omarchy", "parcial", "ausente"):
            with self.assertRaises(ValueError):
                clasificar(datos, n)

    def test_invalidas(self):
        """Sin argumentos externos ni retorno, comprueba estados y valores que impiden formar cocientes."""
        for cambio in [dict(status="invalid"), dict(median=0), dict(median=-1),
                       dict(median=float("nan")), dict(median=float("inf"))]:
            r = corrida()
            r["tests"]["cpu-build"].update(cambio)
            self.assertEqual(clasificar({"debian": corrida(), "x": r})[1], ["x"])
            self.assertIsNone(r["summary"]["media_geometrica"])

    def test_dispersion(self):
        """Sin argumentos externos ni retorno, distingue dispersión nula, desconocida y unitaria."""
        t = corrida()["tests"]
        for reps, d in [([1, 2, 3], 1), ([2, 2], 0), ([2], None)]:
            t["cpu-build"]["reps"] = reps
            resumir(t)
            self.assertEqual(t["cpu-build"]["stdev"], d)

    def test_incompatibles(self):
        """Sin argumentos externos ni retorno, rechaza cambios de unidad o sentido entre corridas."""
        for cambio in [dict(unit="s"), dict(higher_is_better=False)]:
            r = corrida()
            r["tests"]["cpu-build"].update(cambio)
            with self.assertRaises(ValueError):
                clasificar({"debian": corrida(), "x": r})
