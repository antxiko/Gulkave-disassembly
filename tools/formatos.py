#!/usr/bin/env python3
"""Los formatos de Gulkave leidos de la ROM: graficos comprimidos, listas de carga, oleadas, fuertes y tablas. Aqui no se ejecuta nada.

La ROM del taller trae un byte estropeado, el 0x7FFF (F0 donde el programa pide CB): ROM es la del taller y BUENA la misma con ese byte
arreglado, que es como estan los otros volcados. Los dibujos salen iguales de las dos; cambia una de las bocas de los fuertes."""
import os

RAIZ = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
with open(os.path.join(RAIZ, "gulkave.rom"), "rb") as _f:
    ROM = _f.read()
BUENA = ROM[:0x3FFF] + b"\xCB" + ROM[0x4000:]


def B(a):
    return BUENA[a - 0x4000]


def W(a):
    return B(a) | B(a + 1) << 8


def trozo(a, n):
    return BUENA[a - 0x4000:a - 0x4000 + n]


def sb(v):
    return v - 256 if v > 127 else v


def texto(a):
    """Un texto: longitud y letras."""
    return trozo(a + 1, B(a))


def desempaqueta(a):
    """0x4378: a tandas, sueltos y repetidos (valor, veces); 0xFA cambia de una a otra y dos seguidos acaban.
    Devuelve (bytes, direccion siguiente)."""
    o, repe = bytearray(), False
    while True:
        while B(a) != 0xFA:
            if repe:
                o += bytes([B(a)]) * (B(a + 1) or 256)
                a += 2
            else:
                o.append(B(a))
                a += 1
        a += 1
        repe = not repe
        if B(a) == 0xFA:
            return bytes(o), a + 1


ESCENARIOS = 7


def lista_de_carga(a):
    """0x5002: [(orden, BC, DE, HL)] hasta una de las que acaban (0, con los dibujos intermedios; 4, sin ellos)."""
    o = []
    while True:
        op, bc, de, hl = B(a), W(a + 1), W(a + 3), W(a + 5)
        if op in (0, 4):
            o.append((op, 0, 0, 0))
            return o
        o.append((op, bc, de, hl))
        a += 7


def oleadas(fase):
    """0xAE4B: lo que va saliendo en una fase, un tipo por turno (0, nada). (juego de dibujos, [tipos])."""
    a = W(0xAE09 + 2 * fase)
    juego, a, o = B(a), a + 1, []
    largo = c9 = veces = c8 = 1
    while True:
        b = B(a)
        if b == 0xFF:
            return juego, o
        if b & 0xC0 == 0xC0:
            if b & 0x20:
                veces = c8 = b & 0x1F
            else:
                largo = c9 = b & 0x1F
            a += 1
            continue
        a += 1
        o.append(b)
        c9 = c9 - 1 & 255
        if c9 == 0:
            c9 = largo
            c8 = c8 - 1 & 255
            if c8 == 0:
                c8 = veces
            else:
                a -= largo


def fuerte(n):
    """0x5278: las piezas del fuerte n, (clase, y, x)."""
    a, o = W(0x52CC + 2 * n), []
    while B(a) != 0xFF:
        o.append((B(a), B(a + 1), B(a + 2)))
        a += 3
    return o


def mapa_fuerte(n):
    """El casco (0x53B0, 21 filas de 11 letras) con las bocas de ese fuerte puestas como en 0x528E."""
    m = bytearray(0x200)
    m[0x16:0x16 + 0xE7] = trozo(0x53B0, 0xE7)
    for c, y, x in fuerte(n):
        d = 11 * ((y >> 3) + 1) + (x >> 3)
        m[d], m[d + 11], m[d + 1], m[d + 12] = 4 * c, 4 * c + 1, 4 * c + 2, 4 * c + 3
    return bytes(m[0x16:0x16 + 0xE7])
