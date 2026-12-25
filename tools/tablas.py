#!/usr/bin/env python3
"""Las tablas de reglas sacadas de la ROM, en Markdown: enemigos, fases, premios y armas. No ejecuta nada."""
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import formatos as F  # noqa: E402
from escenas import NOMBRE, tipos_usados  # noqa: E402
from imagenes import ESCENARIO  # noqa: E402

# los tipos que hacen de cuerpo de cada uno cuando no es el mismo que sale en la lista
CUERPO = {0x2A: 0x2B, 0x39: 0x3A, 0x4B: 0x4C, 0x50: 0x51, 0x4F: 0x16, 0x7D: 0x62, 0x7E: 0x5F, 0x71: 0x55, 0x70: 0x70, 0x8A: 0x8B}
CUERPO.update({t: 0x3F for t in range(0x40, 0x48)})
AGUANTE = {0x23: "8", 0x24: "8", 0x2B: "16 (entre los cuatro sprites)", 0x3A: "16 (idem)", 0x4C: "16 (idem)", 0x51: "16 (idem)", 0x3F: "2", 0x60: "3",
           0x55: "no se rompe", 0x59: "1, solo con el primer dibujo", 0x7C: "no se rompe", 0x79: "256", 0x7F: "3", 0x8B: "8 (la buena)", 0x70: "1"}


def puntos_clase(c):
    a = 0x473C + 3 * c
    return int("%02X%02X%02X" % (F.B(a + 2), F.B(a + 1), F.B(a))) * 10


def puntos(t):
    """Lo que da al reventar (0x65D1), por el tipo que era: solo hay clase del 0x10 al 0x85."""
    return puntos_clase(F.B(0x672D + t - 0x10)) if 0x10 <= t <= 0x85 else 0


def danio(t):
    return F.B(0x67A3 + t - 0x0E) if 0x0E <= t <= 0x85 else 0


def enemigos():
    o = ["| tipo | nombre nuestro | primera fase | juego | puntos | quita de barrera (de 32) | aguanta | lo revienta la C |", "|---|---|---|---|---|---|---|---|"]
    for t, (f, j) in sorted(tipos_usados().items()):
        if t in (0x84, 0x87, 0x88):
            continue
        c = CUERPO.get(t, t)
        rompe = c not in (0x55, 0x7C)
        o.append("| 0x%02X | %s | %d | %d | %s | %d | %s | %s |" % (t, NOMBRE[t], f + 1, j, "-" if not rompe else "1.000" if c in (0x2B, 0x3A, 0x4C, 0x51) else "100, y 1.000 el ultimo si cae el grupo entero" if c == 0x3F else "50.000 la buena" if c == 0x8B else 0 if c == 0x7F else puntos(c), danio(c), AGUANTE.get(c, "1"), "si" if F.B(0x66A6 + c) & 1 else "no"))
    return o


def fases():
    o = ["| fase | escenario | juego | turnos | easy, s | hard, s | lo que sale (veces) | al final |", "|---|---|---|---|---|---|---|---|"]
    for f in range(32):
        j, l = F.oleadas(f)
        c = {}
        for t in l:
            if t:
                c[t] = c.get(t, 0) + 1
        o.append("| %d | %d %s | %d | %d | %d | %d | %s | %s |" % (f + 1, F.B(0x429D + f), ESCENARIO[F.B(0x429D + f)], j, len(l), len(l) * 36 // 60, len(l) * 20 // 60,
                 ", ".join("%02X x%d" % (t, n) for t, n in c.items()), "fuerte %d" % (f // 4 + 1) if f % 4 == 3 else "recuento"))
    return o


if __name__ == "__main__":
    print("\n".join(enemigos() + [""] + fases()))
    print("bala 0x0E", danio(0x0E), "apuntada", danio(0x0F), "bocas", [(puntos(t), danio(t)) for t in range(0x73, 0x78)], "caja", danio(0x2E), "clases", [puntos_clase(i) for i in range(18)])
    print("bola 2C", puntos(0x2C), danio(0x2C), "cohete 3C", danio(0x3C), "3D", danio(0x3D), "4E", danio(0x4E), "62", puntos(0x62), danio(0x62), "82", puntos(0x82), danio(0x82), "6F", puntos(0x6F), danio(0x6F), "14/17", puntos(0x14), danio(0x14))
