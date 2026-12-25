#!/usr/bin/env python3
"""La pantalla de una partida, vuelta a hacer desde la ROM en cada cuadro: del juego en marcha solo se toman sus variables (fase, puntos,
barrera, cuanto ha avanzado el fondo, las fichas de los objetos). Con eso pinta.py llena una VRAM aparte, que se coteja con la del emulador."""
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import formatos as F  # noqa: E402
import maquina as M  # noqa: E402
import pinta as P  # noqa: E402

GRANDES = {0x2B: 0, 0x34: None, 0x3A: 1, 0x51: 2, 0x54: 2, 0x4C: 3}
ALTURAS_SUELTAS = (0xE284, 0xE2A0, 0xE2BC, 0xE2D8, 0xE2F4)


class Espejo:
    """Se crea parada la maquina en 0x421F, recien preparada la fase; toca() despues de cada vuelta."""

    def __init__(self, m, estrellas=None):
        self.m, self.estrellas = m, estrellas
        self.fase_nueva()

    def fase_nueva(self):
        m = self.m
        self.v = v = P.Vram()
        v.titulo()
        self.fase, self.esc = m.mem[M.FASE], m.mem[M.ESCENARIO]
        v.bajo, v.cuenta = (m.mem[0xE2AF] - (1 if self.esc != 4 else 0)) & 255, m.mem[0xE2B0] - 4 & 255
        if self.esc != 4:
            v.bajo = self._bajo_al_empezar()
        v.prepara_escenario(self.esc, self.estrellas)
        self.juego = None
        self.grande = self.bola = self.casco = None
        self.premio = False
        self.bocas = {}
        self.vidas = m.mem[M.VIDAS]
        self.entrada = False
        self.toca()

    def _bajo_al_empezar(self):
        """0xE2AF antes de las cuatro capas de 0x86D0: sube al pasar 0xE2B0 por un multiplo de cuatro."""
        c, b = self.m.mem[0xE2B0], self.m.mem[0xE2AF]
        return b - sum((c - i) % 4 == 0 for i in range(4)) & 255

    def toca(self):
        m, v = self.m, self.v
        if m.mem[M.FASE] != self.fase or m.mem[M.VIDAS] < self.vidas:
            if m.mem[M.ESCENARIO] == 2:                                 # las estrellas se sortean otra vez: se toman de la pantalla
                self.estrellas = [(i, m.vram[i]) for i in range(0x3840, 0x3A40) if 0xF0 <= m.vram[i] <= 0xF3]
            self.fase_nueva()
            return
        self.vidas = max(self.vidas, m.mem[M.VIDAS])
        while v.cuenta != m.mem[0xE2B0]:
            v.avanza(self.esc)
        tipos = {f[4]: f for i, f in m.fichas()}
        juego = "fuerte" if (0x72 in tipos) else self.juego if self.juego == "fuerte" else m.mem[M.JUEGO]
        if juego != self.juego:
            v.dibujos(juego)
            self.juego = juego
        for t, l in GRANDES.items():
            if t in tipos and l is not None and self.grande != l:
                v.copia(0x1B00, F.trozo(0xAB91 + 128 * l, 128))
                self.grande = l
        for t in (0x07, 0x89):
            if any(m.mem[0xE004 + 28 * i] == t and m.mem[0xE007 + 28 * i] & 128 for i in (1, 2, 3)) and self.bola != t:
                v.copia(0x1A20, F.trozo(0xA111 if t == 7 else 0xADD1, 32))
                self.bola = t
        if m.mem[M.TIPO] in (0x66,) and self.grande != "llama":
            v.copia(0x1B00, F.trozo(0xAD91, 64))
            self.grande = "llama"
        if 0x72 in tipos:
            f = tipos[0x72]
            if m.mem[0xE2E4] < 0x5A and self.casco is None:             # 0x7ED3: el campo, borrado
                v.rellena(0x3840, 0x20, 0x2A0)
                self.casco = 0
            if self.casco is not None and f[0x19] != self.casco:
                self.casco = f[0x19]
                n = self.fase >> 2
                mapa = F.mapa_fuerte(n)
                for k in range(21):
                    v.copia(0x3860 + 32 * k - self.casco, mapa[11 * k:11 * k + self.casco])
            if self.casco:
                self._bocas()
        if m.mem[M.PASADO] & 32 and not self.premio:
            v.premio(m.mem[M.BARRERA])
            self.premio = True
        if m.mem[M.TIPO] == 0x85:
            v.texto(0x38E5, 0x83E7)
            self.entrada = True
        elif self.entrada:
            v.rellena(0x38E4, 0x20, 27)
            self.entrada = False
        self.marcador()
        for k in range(5):                                              # el parpadeo de las estrellas es azar: se toma tal cual
            a = 0x2780 + F.B(0x4E9E + k)
            for t in (0, 0x800, 0x1000):
                v[a + t] = m.vram[a + t]
        a = 0 if m.mem[M.BARRERA] == 0 and m.mem[0xE299] else 255
        v[0x27F8] = v[0x27FF] = a

    def _bocas(self):
        """0x80F1: la boca que cae deja cuatro letras de escombro donde estaba en ese momento; si el casco aun entra, sus letras las pisan."""
        ahora = {i: (f[0], f[1]) for i, f in self.m.fichas() if 0x73 <= f[4] <= 0x78 and f[7] & 128}
        for i, (y, x) in self.bocas.items():
            if i not in ahora:
                d = 0x3820 + 32 * (y >> 3) + (x >> 3)
                self.v[d], self.v[d + 1], self.v[d + 32], self.v[d + 33] = 0x14, 0x16, 0x15, 0x17
        self.bocas = ahora

    def marcador(self):
        m, v = self.m, self.v
        v.rellena(0x3AE7, 0xEF, 16)
        c = m.mem[M.CASILLA]
        v.marcador(self.fase, (m.mem[M.PUNTOS + 2], m.mem[M.PUNTOS + 1], m.mem[M.PUNTOS]), self.record(), m.mem[M.VIDAS], c & 15, m.mem[M.BARRERA], m.mem[M.TURNO] & 1)
        if c & 128:
            v[0x3AE7 + (c & 15)] = 0xEF

    def record(self):
        m = self.m
        p, r = [m.mem[M.PUNTOS + i] for i in (2, 1, 0)], [m.mem[M.RECORD + i] for i in (2, 1, 0)]
        return tuple(max(p, r))

    def sprites(self):
        """Los de este cuadro, de delante a atras: las 28 fichas, tal cual, detras de los cuatro que tapan el marcador."""
        m = self.m
        o = [tuple(m.mem[0xE000 + 28 * i:0xE000 + 28 * i + 4]) for i in range(28)]
        return [(y, x, d, c) for y, x, d, c in o if y < 192 or y > 240]

    def imagen(self):
        return P.imagen(self.v, self.sprites())

    def distintos(self):
        """(nombres, dibujos, colores, sprites) que no coinciden con la VRAM del emulador, contando solo losetas que se ven."""
        v, r = self.v, self.m.vram
        nom = [i for i in range(0x3800, 0x3B00) if v[i] != r[i]]
        dib = col = 0
        malas = set()
        for i in range(0x300):
            q = (i >> 8) * 2048 + 8 * r[0x3800 + i]
            a, b = v[q:q + 8] != bytes(r[q:q + 8]), v[0x2000 + q:0x2008 + q] != bytes(r[0x2000 + q:0x2008 + q])
            dib += a
            col += b
            if a or b:
                malas.add(r[0x3800 + i])
        spr = set()
        for y, x, d, c in self.sprites():
            k = 0x1800 + 8 * (d & 0xFC)
            if v[k:k + 32] != bytes(r[k:k + 32]):
                spr.add(d)
        return nom, dib, col, sorted(spr), sorted(malas)
