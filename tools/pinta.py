#!/usr/bin/env python3
"""La pantalla de Gulkave dibujada desde la ROM: transcribe las rutinas que llenan la VRAM. Aqui no se ejecuta el juego."""
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import formatos as F  # noqa: E402
from formatos import B, W, trozo  # noqa: E402

REGS = trozo(0x43D8, 8)


class Vram(bytearray):
    def __init__(self):
        """0x42D2: letras, colores, sprites y pantalla en blanco."""
        super().__init__(0x4000)
        self.bajo = 0                                                   # 0xE2AF
        self.cuenta = 0                                                 # 0xE2B0
        self.copia(0x0000, F.desempaqueta(0x9513)[0])
        self.copia(0x2000, F.desempaqueta(0x9AC7)[0])
        self.vv(0x0200, 0x0300, 0x100)                                  # las minusculas son las mayusculas con otro color
        self.repite(0x2180, 0x4368, 0x10)
        self.repite(0x2200, 0x4370, 0x20)
        self.vv(0x0000, 0x0800, 0x1000)
        self.vv(0x2000, 0x2800, 0x1000)
        self.copia(0x1800, trozo(0x9EF1, 0x800))
        self.rellena(0x3B00, 0, 0x80)
        self.rellena(0x3800, 0x20, 0x300)

    def copia(self, d, x):
        self[d:d + len(x)] = x

    def rellena(self, d, v, n):
        self[d:d + n] = bytes([v]) * n

    def vv(self, o, d, n):                                              # 0x4E4C
        for i in range(n):
            self[d + i] = self[o + i]

    def repite(self, d, a, veces):                                      # 0x4E1B
        self.copia(d, trozo(a, 8) * veces)

    def texto(self, d, a):                                              # 0x43B4
        self.copia(d, F.texto(a))

    def a_los_tercios(self):                                            # 0x4E2F
        for d in (0x400, 0xC00, 0x2400, 0x2C00):
            self.vv(d, d + 0x800, 0x280)

    def intermedios(self):
        """0x4EB2: de cada pareja de losetas, las que se ven al pasar de una a otra de dos en dos y de cuatro en cuatro puntos."""
        d = 0x490
        for i in range(3):
            for j in range(3):
                for k in range(8):
                    w = self[0x400 + 8 * i + k] << 8 | self[0x400 + 8 * j + k]
                    for n in range(3):
                        self[d + 8 * n + k] = w >> 6 - 2 * n & 255
                d += 0x18
        d = 0x568
        for i in range(3):
            for j in range(3):
                for k in range(8):
                    self[d + k] = (self[0x418 + 8 * i + k] << 8 | self[0x418 + 8 * j + k]) >> 4 & 255
                d += 8

    def carga(self, a):
        """0x5002: una lista de carga."""
        for op, bc, de, hl in F.lista_de_carga(a):
            if op == 1:
                self.copia(de, trozo(hl, bc))
            elif op == 2:
                self.rellena(hl, de & 255, bc)
            elif op == 3:
                self.repite(de, hl, bc >> 8)
        if op == 0:
            self.intermedios()
            self.a_los_tercios()

    # ------------------------------------------------------------ los escenarios
    def fila(self, d, a):                                               # 0x863A
        self.copia(d, trozo(a, 32))

    def f2(self, d):                                                    # 0x8640: cuatro pasos de dos puntos por loseta
        self.fila(d, 0x87B8 + 64 * (self.bajo & 3) + (self.bajo >> 2 & 31))

    def f4(self, d):                                                    # 0x8663: dos pasos de cuatro puntos
        self.fila(d, 0x88B8 + 64 * (self.bajo & 1) + (self.bajo >> 1 & 31))

    def f8(self, d):                                                    # 0x8685: dos filas, loseta a loseta
        self.fila(d, 0x8938 + (self.bajo & 31))
        self.fila(d + 32, 0x8978 + (self.bajo & 31))

    def f8b(self, d):                                                   # 0x86A6
        self.fila(d, 0x89F8 + (self.bajo & 3))

    def avanza(self, e):
        """0x8513: un cuadro del fondo del escenario e; cada cuatro cuadros se han movido todas sus capas."""
        self.cuenta = self.cuenta + 1 & 255
        k = self.cuenta & 3
        if e == 4:
            return
        if k == 0:
            self.bajo = self.bajo + 1 & 255
        self._capas(e, k)

    def _capas(self, e, k):
        c = {0: (None, (self.f2, 0x38C0), (self.f4, 0x3AA0), (self.f8, 0x3860)),
             1: ((self.f2, 0x38A0), (self.f2, 0x3A60), (self.f8b, 0x3860), ("4", 0x3AA0)),
             2: (None, (self.f2, 0x3A20), (self.f4, 0x3A40), (self.f8, 0x3A80)),
             3: ((self.f2, 0x38C0), (self.f2, 0x3A40), ("32", 0x3860), ("32", 0x3AA0)),
             5: ((self.f2, 0x3920), (self.f4, 0x39E0), (self.f8b, 0x39A0), (self.f8b, 0x3960)),
             6: (None, (self.f2, 0x3A40), (self.f4, 0x3A60), (self.f8, 0x3A80))}[e][k]
        if c is None:
            return
        f, d = c
        if f == "4":
            self.fila(d, 0x8A1C + (self.bajo & 3))
        elif f == "32":
            self.fila(d, 0x89B8 + (self.bajo & 31))
        else:
            f(d)

    def prepara_escenario(self, e, azar=None):
        """Los dibujos (0x427D) y las filas quietas (0x426F) del escenario, y cuatro cuadros de avance. azar: [(direccion, loseta)] de las
        50 estrellas del 2, que el juego sortea en 0x4E5C."""
        self.carga(W(0x427D + 2 * e))
        for d, v, n in {0: ((0x3840, 0xB6, 32), (0x38A0, 0xB6, 32), (0x38E0, 0xB6, 32), (0x3AC0, 0xB6, 32)),
                        1: ((0x3840, 0x88, 32), (0x38C0, 0x88, 32), (0x3900, 0x88, 32), (0x3AC0, 0x8B, 32), (0x3A40, 0x8B, 32), (0x3A00, 0x8B, 32)),
                        2: ((0x3A60, 0xB6, 32), (0x3AC0, 0xB7, 32)),
                        3: ((0x3840, 0x86, 96), (0x3A80, 0x86, 96), (0x38A0, 0x8A, 32), (0x3A60, 0x8B, 32), (0x38E0, 0x83, 32), (0x3900, 0x84, 32),
                            (0x3A20, 0x83, 32), (0x3A00, 0x85, 32)),
                        4: (), 5: ((0x3980, 0x89, 32), (0x3940, 0x8A, 32), (0x39C0, 0x88, 32)), 6: ((0x3AC0, 0xB6, 32),)}[e]:
            self.rellena(d, v, n)
        if e == 2 and azar:
            for d, t in azar:
                self[d] = t
        for _ in range(4):
            self.avanza(e)

    # ------------------------------------------------------------ marcadores y textos
    def numero(self, d, bcd):
        """0x46A6: tres bytes BCD, el alto primero, con blancos delante."""
        t, ya = "%02X%02X%02X" % tuple(bcd), False
        for i, c in enumerate(t):
            ya = ya or c != "0"
            self[d + i] = ord(c) if ya else 0x20

    def dos_cifras(self, d, n):                                         # 0x4520
        if n == 0xFF:
            self.copia(d, b"\x3A\x3B\x3C")
            return
        self[d] = 0x30 + n // 10 if n > 9 else 0x20
        self[d + 1] = 0x30 + n % 10

    def barrera(self, v):                                               # 0x4886
        for i in range(4):
            self[0x381A + i] = 255 - min(8, max(0, v - 8 * i))

    def vidas(self, n):                                                 # 0x48A8
        self.rellena(0x3832, 0x20, 14)
        for i in range(max(0, min(n, 7) - 1)):
            self[0x3833 + 2 * i], self[0x3834 + 2 * i] = 0xF5, 0xF6

    def marcador(self, fase, puntos=(0, 0, 0), record=(0, 0x30, 0), vidas=3, potencia=0, barrera=32, jugador=0):
        """0x4787: las dos lineas de arriba y la de abajo."""
        self.texto(0x380A, 0x482E)
        self.texto(0x3805, 0x482A if jugador else 0x4826)
        self[0x3828] = self[0x3831] = 0x30
        self.texto(0x3AE2, 0x486C)
        self[0x3AE7 + potencia] = 0xEE
        self.dos_cifras(0x3AFB, fase + 1 & 255)
        self.vidas(vidas)
        self.numero(0x3822, puntos)
        self.numero(0x382B, record)
        self.barrera(barrera)

    def presentacion(self, paso=0):
        """0x552E: el emblema de Compile y su barrido de colores."""
        self.rellena(0x3800, 0x20, 0x300)
        self.copia(0x0C00, F.texto(0x5617))
        for d, a in ((0x394C, 0x5588), (0x396C, 0x5591), (0x398C, 0x559A)):
            self.texto(d, a)
        for i in range(8):
            self.copia(0x2C00 + 24 * i, trozo(0x55E7 + paso, 24))

    def titulo(self):                                                   # 0x51BB
        self.copia(0x0400, F.desempaqueta(0x9789)[0])
        for i in range(13):
            self.copia(0x428 + 8 * i, bytes(6) + trozo(0x9A85 + 2 * i, 2))
        self.carga(0x5197)
        for i in range(12):
            self[W(0x5202 + 3 * i)] = B(0x5204 + 3 * i)
        self.a_los_tercios()

    def menu(self, opcion=0, puntos=(0, 0, 0), record=(0, 0x30, 0), fases=(0, 0)):
        """0x8A40: el titulo con las dos opciones."""
        self.titulo()
        self.rellena(0x3840, 0x20, 0x2C0)
        self.texto(0x3804, 0x483F)
        self[0x3828] = self[0x3831] = self[0x383A] = 0x30
        self.texto(0x3844, 0x4856)
        self.numero(0x3822, puntos)
        self.numero(0x382B, record)
        self.numero(0x3834, (0, 0, 0))
        self.dos_cifras(0x3847, fases[0] + 1)
        self.dos_cifras(0x3859, fases[1] + 1)
        for d, a in ((0x3AE4, 0x8C8A), (0x38A8, 0x8CA5), (0x38C8, 0x8CBB), (0x38E7, 0x8CD0), (0x3907, 0x8CE6), (0x3927, 0x8CFC), (0x398B, 0x8C75),
                     (0x39CB, 0x8C80), (0x3A24, 0x8D10), (0x3A4F, 0x8D3A), (0x3A64, 0x8D25)):
            self.texto(d, a)
        self.copia(0x3989 + 64 * opcion, b"\xF5\xF6")

    def clasificacion(self, tabla=None):                                # 0x944A
        self.rellena(0x3840, 0x20, 0x2A0)
        t = tabla or trozo(0x4678, 40)
        for d, a in ((0x3867, 0x94C9), (0x38AC, 0x94DD), (0x38E6, 0x94E5)):
            self.texto(d, a)
        for i in range(5):
            self.texto(0x3927 + 64 * i, 0x94FB + 4 * i)
            f = t[8 * i:8 * i + 8]
            self.numero(0x392B + 64 * i, f[2::-1])
            self[0x3931 + 64 * i] = 0x30
            self.dos_cifras(0x3938 + 64 * i, f[3])
            self.copia(0x3934 + 64 * i, f[5:8])

    def prueba(self, sonido=1, nivel=0x58E3, flecha=0x38E8):            # 0x56D8
        self.rellena(0x3840, 0x20, 0x2A0)
        for d, a in ((0x386B, 0x58C3), (0x38EA, 0x58D8), (0x392A, 0x58CD), (0x396A, 0x58F1), (0x3935, nivel), (flecha, 0x58C0)):
            self.texto(d, a)
        self.dos_cifras(0x38F5, sonido)

    def fin_de_partida(self, color):                                    # 0x9251
        self.texto(0x396B, 0x92C6)
        self.rellena(0x2F00, color, 0x38)

    def premio(self, barrera):                                          # 0x5497
        self.texto(0x38C9, 0x54F5)
        if barrera == 0:
            self.texto(0x3908, 0x551D)
        elif barrera == 32:
            self.texto(0x3907, 0x5503)
        else:
            self.dos_cifras(0x390C, barrera)
            self.texto(0x390E, 0x5516)

    # ------------------------------------------------------------ los sprites
    def dibujos(self, juego):
        """0x428B: 0, 0xA2F1; 1, 0xA6F1; "fuerte", el juego 1 con las piezas del fuerte delante (0x4FE1)."""
        self.copia(0x1C00, trozo(0xA2F1 if juego == 0 else 0xA6F1, 0x400))
        if juego == "fuerte":
            self.copia(0x1C00, trozo(0xAAF1, 0xA0))

    def fuerte(self, n, columnas=11):
        """0x7F23: el casco entrando por la derecha."""
        m = F.mapa_fuerte(n)
        for f in range(21):
            self.copia(0x3860 + 32 * f - columnas, m[11 * f:11 * f + columnas])


def imagen(v, sprites=(), franja=None):
    """La pantalla, 256 x 192 con los colores del TMS9918. sprites: [(y, x, dibujo, color)], de delante a atras, sin el limite de cuatro."""
    import vdp
    from PIL import Image
    o = bytearray(256 * 192)
    for y in range(192):
        for c in range(32):
            t = v[0x3800 + y // 8 * 32 + c]
            q = y // 64 << 8 | t
            p, col = v[q * 8 + y % 8], v[0x2000 + q * 8 + y % 8]
            for b in range(8):
                o[256 * y + 8 * c + b] = col >> 4 if p >> 7 - b & 1 else col & 15
    for y, x, d, c in reversed(list(sprites)):
        if c & 15:
            for f in range(16):
                w = v[0x1800 + 8 * (d & 0xFC) + f] << 8 | v[0x1800 + 8 * (d & 0xFC) + 16 + f]
                yy = (y + 1 & 255) + f
                for b in range(16):
                    xx = x - (32 if c & 0x80 else 0) + b
                    if w >> 15 - b & 1 and yy < 192 and 0 <= xx < 256:
                        o[256 * yy + xx] = c & 15
    im = Image.frombytes("P", (256, 192), bytes(o))
    im.putpalette([n for c in vdp.PALETA for n in c] + [0] * (768 - 48))
    return im


def sprite(v, d, c, fondo=0):
    """Un dibujo de 16 x 16 suelto."""
    import vdp
    from PIL import Image
    o = bytearray([fondo]) * 256
    for f in range(16):
        w = v[0x1800 + 8 * (d & 0xFC) + f] << 8 | v[0x1800 + 8 * (d & 0xFC) + 16 + f]
        for b in range(16):
            if w >> 15 - b & 1:
                o[16 * f + b] = c
    im = Image.frombytes("P", (16, 16), bytes(o))
    im.putpalette([n for q in vdp.PALETA for n in q] + [0] * (768 - 48))
    return im
