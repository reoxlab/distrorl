/* Trazador minimo: 64x64, 3 esferas, sombreado Lambert. Determinista. */
#include <stdint.h>
#include <math.h>
#include "ray.h"

typedef struct { double x, y, z, r; double cr, cg, cb; } Sphere;

static const Sphere SPH[3] = {
    { 0.0, 0.0, -5.0, 1.0, 0.9, 0.2, 0.2 },
    { -1.8, -0.6, -4.0, 0.6, 0.2, 0.9, 0.2 },
    { 1.8, -0.6, -4.0, 0.6, 0.2, 0.2, 0.9 },
};

/* Interseccion rayo-esfera.
   Parametros: s (esfera), o (origen del rayo), d (direccion, normalizada).
   Devuelve: la distancia t > 0 al punto de impacto, o -1.0 si no hay
   impacto (discriminante negativo o impacto detras del origen).
   Supuesto: la direccion debe estar normalizada; si no, t no es distancia. */
static double hit(const Sphere *s, double ox, double oy, double oz,
                  double dx, double dy, double dz) {
    double ocx = ox - s->x, ocy = oy - s->y, ocz = oz - s->z;
    double b = ocx * dx + ocy * dy + ocz * dz;
    double c = ocx * ocx + ocy * ocy + ocz * ocz - s->r * s->r;
    double d = b * b - c;
    if (d < 0.0) return -1.0;
    double t = -b - sqrt(d);
    return t > 0.0 ? t : -1.0;
}

/* Renderiza una imagen fija de 64x64 con 3 esferas y sombreado Lambert,
   y devuelve un checksum acumulativo de los valores de pixel.
   Sin parametros. Devuelve: un entero de 64 bits determinista (misma
   escena, mismo checksum). No escribe ficheros: solo sirve para que el
   compilador no elimine el calculo y para validar la compilacion. */
uint64_t ray_checksum(void) {
    uint64_t acc = 0;
    const double lx = 0.5, ly = 0.8, lz = 0.3; /* direccion de luz */
    double il = 1.0 / sqrt(lx * lx + ly * ly + lz * lz);
    for (int py = 0; py < 64; py++) {
        for (int px = 0; px < 64; px++) {
            double dx = (px - 32.0) / 32.0, dy = (32.0 - py) / 32.0, dz = -1.0;
            double il2 = 1.0 / sqrt(dx * dx + dy * dy + dz * dz);
            dx *= il2; dy *= il2; dz *= il2;
            double best = -1.0;
            int bi = -1;
            for (int i = 0; i < 3; i++) {
                double t = hit(&SPH[i], 0, 0, 0, dx, dy, dz);
                if (t > 0.0 && (best < 0.0 || t < best)) { best = t; bi = i; }
            }
            uint64_t v = 0;
            if (bi >= 0) {
                double hx = dx * best, hy = dy * best, hz = dz * best;
                double nx = (hx - SPH[bi].x) / SPH[bi].r;
                double ny = (hy - SPH[bi].y) / SPH[bi].r;
                double nz = (hz - SPH[bi].z) / SPH[bi].r;
                double dif = nx * lx * il + ny * ly * il + nz * lz * il;
                if (dif < 0.0) dif = 0.0;
                v = (uint64_t)(dif * 1000000.0 * (SPH[bi].cr + SPH[bi].cg + SPH[bi].cb));
            }
            acc = acc * 31 + v + 1;
        }
    }
    return acc;
}
