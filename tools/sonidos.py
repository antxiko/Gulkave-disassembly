#!/usr/bin/env python3
"""Los 22 sonidos, sacados ejecutando el motor del cartucho: la peticion (0xB68A) y la rutina de cada interrupcion (0xB3C9), sesenta veces por
segundo. Lo que escribe en el PSG va a tools/psg_sintesis.py.   Uso: sonidos.py <carpeta_mp3>"""
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import formatos as F  # noqa: E402
from bios import Msx  # noqa: E402

# numero: (fichero, cuando suena, desde donde se pide)
SONIDOS = {1: ("entrada", "la nave entra, DESTROY THE 8 FORTRESSES", "0x839B"), 2: ("game_over", "GAME OVER", "0x9285"),
           3: ("no_se_pide_3", "nadie lo pide: solo en SOUND TEST", None), 4: ("musica_4", "escenarios 0, 2 y 6", "0x86EA"),
           5: ("musica_5", "escenarios 3 y 5", "0x86EA"), 6: ("musica_6", "escenarios 1 y 4", "0x86EA, 0x8750"), 7: ("fuerte", "los fuertes", "0x91D0"),
           8: ("golpe", "la nave recibe", "0x6446"), 9: ("no_se_pide_9", "nadie lo pide: solo en SOUND TEST", None),
           10: ("tiro_que_no_rompe", "un disparo da y no rompe", "0x725F y otros"), 11: ("explosion", "un enemigo revienta", "0x659A"),
           12: ("arma_0_1", "disparo de las armas 0 y 1", "0x605F, 0x6098"), 13: ("arma_2_3", "armas 2 y 3", "0x60B8, 0x60D2"),
           14: ("arma_4", "arma 4", "0x60ED"), 15: ("arma_5", "arma 5", "0x614C"), 16: ("arma_6", "arma 6", "0x6197"), 17: ("arma_7", "arma 7", "0x625C"),
           18: ("arma_8_y_especial", "arma 8 y la especial", "0x62D1, 0x844C"), 19: ("clasificacion", "se escriben las tres letras", "0x9389"),
           20: ("no_se_pide_20", "nadie lo pide: solo en SOUND TEST", None), 21: ("premio", "premio cogido y cara abierta", "0x6FE5, 0x850B"),
           22: ("vida", "una vida mas", "0x4EAA")}
CALLA = [(8, 0), (9, 0), (10, 0)]


class Motor(Msx):
    def __init__(self):
        super().__init__(F.BUENA, 0x4000)
        self.escr = []
        self.llama(0xB642)

    def _bios(self):
        if self.pc == 0x0093:
            self.escr.append((self.a & 15, self.e))
        super()._bios()

    def pide(self, n):
        self.a = n
        self.llama(0xB68A)

    def cuadro(self):
        self.escr = []
        self.llama(0xB3C9)
        return self.escr

    def voces(self):
        return bytes(self.mem[0xF010:0xF010 + 120])


def suena(n):
    """(cuadros, vuelta): los cuadros hasta que callan sus voces, o hasta que todo vuelve a estar igual que en el cuadro `vuelta`."""
    m = Motor()
    m.pide(n)
    out, vistos = [], {}
    a = F.W(0xB741 + 2 * n)
    suyas = [F.B(a + 1 + 11 * i) for i in range(F.B(a))]                # el 1 y el 3 piden al acabar el 4 (orden 0x88): eso ya no es suyo
    while True:
        out.append(m.cuadro())
        v = m.voces()
        if not any(v[24 * i] for i in suyas):
            return out, None
        if v in vistos:
            return out[:-1], vistos[v] + 1 if vistos[v] + 1 < len(out) - 1 else vistos[v]
        vistos[v] = len(out) - 1
        assert len(out) < 30000, n


def mp3s(carpeta):
    import psg_sintesis as ps
    os.makedirs(carpeta, exist_ok=True)
    for n, (f, que, donde) in SONIDOS.items():
        c, k = suena(n)
        assert not ps.sonido_mudo(c), n
        print("%2d %-20s 0x%04X %5d cuadros %5.1f s%s" % (n, f, F.W(0xB741 + 2 * n), len(c), len(c) / 60, "" if k is None else ", vuelve al %d" % k), flush=True)
        c, z = ps.desarrolla(c, k)
        ps.a_mp3(ps.sintetiza(c + [CALLA] * (0 if z else 8), 60, {7: 0xB8}), os.path.join(carpeta, "%02d_%s.mp3" % (n, f)), z)


if __name__ == "__main__":
    mp3s(sys.argv[1] if len(sys.argv) > 1 else "work/web")
