#!/usr/bin/env python3
"""El cartucho ejecutado: un MSX1 (tools/maquina.c, compilado y manejado con ctypes) con la BIOS de un ordenador japones de verdad, 32 KB
que no se distribuyen (variable MSX_BIOS, o la de la carpeta de abajo).

    m = Maquina(); m.enciende()      hasta el emblema de SEGA; m.al_menu(), al titulo; m.empieza(), a la primera vuelta de la fase 1
    Maquina(F.ROM) usa el volcado del taller tal cual; sin nada, el del byte arreglado (formatos.py)
"""
import ctypes as ct
import hashlib
import os
import subprocess
import sys

AQUI = os.path.dirname(os.path.abspath(__file__))
RAIZ = os.path.dirname(AQUI)
sys.path.insert(0, AQUI)
import formatos as F  # noqa: E402

FUENTE = os.path.join(AQUI, "maquina.c")
with open(FUENTE, "rb") as _f:                                         # una por version: puede haber otra en marcha
    DLL = os.path.join(RAIZ, "work", "maquina_%s.dll" % hashlib.md5(_f.read()).hexdigest()[:8])
GCC = r"C:\msys64\mingw64\bin\gcc.exe"
JAPONESA = "FERPECT/FERPECT MSX1/MSX MSX - Firmware/National Matsushita CF-3300 MSX BIOS + BASIC v1.0 (1984)(Matsushita Electric Industrial)(JP)[MSX1.rom].rom"
CICLOS_CUADRO = 228 * 262
TECLAS = {"shift": (6, 0), "ctrl": (6, 1), "graph": (6, 2), "caps": (6, 3), "code": (6, 4), "f1": (6, 5), "f2": (6, 6), "f3": (6, 7), "esc": (7, 2),
          "return": (7, 7), "espacio": (8, 0), "izquierda": (8, 4), "arriba": (8, 5), "abajo": (8, 6), "derecha": (8, 7), "1": (0, 1), "2": (0, 2), "tab": (7, 3), "stop": (7, 4),
          "e": (3, 2), "f": (3, 3), "s": (5, 0), "x": (5, 5)}
# las nueve direcciones del mando, 0 quieto y 1 arriba en el sentido del reloj, con los cursores
DIR = [(), ("arriba",), ("arriba", "derecha"), ("derecha",), ("abajo", "derecha"), ("abajo",), ("abajo", "izquierda"), ("izquierda",), ("arriba", "izquierda")]

# las paradas: principio de una vuelta de cada bucle
BUCLE, EMBLEMA, MENU, CLASIFICACION, DEMO, PRUEBA, FINAL, FIN = 0x421F, 0x5565, 0x8AD7, 0x8B4F, 0x8BA4, 0x574F, 0x49E2, 0x9251
# las variables que miran las pruebas
Y, X, TIPO, DISPAROS, ARMA, DIRECCION, CASILLA, SEGUIDOS, DERRIBOS, PROTEGIDA, BARRERA, NIVEL, RECORD, ESCENARIO, PUNTOS, CIFRAS, VIDAS, LISTA, PASADO, ARMA_VIDA, \
    PREMIO, FASE, JUEGO, OPCION, BOCAS, CLAVE, CUANTOS, TURNO = (
        0xE000, 0xE001, 0xE004, 0xE290, 0xE291, 0xE28D, 0xE2A7, 0xE29C, 0xE2AB, 0xE2AC, 0xE2AD, 0xE2B2, 0xE2B5, 0xE2BB, 0xE2C0, 0xE2C3, 0xE2C5, 0xE2CE, 0xE2D0, 0xE2D1,
        0xE2D2, 0xE2D4, 0xE2D5, 0xE2E6, 0xE2E7, 0xE2A8, 0xE29B, 0xE29A)


def bios():
    # bajo make, "~" puede ser otra carpeta: se busca tambien tres por encima del proyecto
    for r in (os.environ.get("MSX_BIOS"), os.path.join(os.path.expanduser("~/Documents"), JAPONESA), os.path.join(RAIZ, "..", "..", "..", JAPONESA)):
        if r and os.path.exists(r):
            with open(r, "rb") as f:
                return f.read()[:0x8000]
    return None


class Z(ct.Structure):
    _fields_ = [(n, ct.c_uint16) for n in ("pc", "sp", "ix", "iy")] + [(n, ct.c_uint8) for n in "a f b c d e h l a2 f2 b2 c2 d2 e2 h2 l2 iff im halt r".split()]
    hl = property(lambda s: s.h << 8 | s.l)
    de = property(lambda s: s.d << 8 | s.e)
    bc = property(lambda s: s.b << 8 | s.c)


class Maquina:
    def __init__(self, rom=None):
        if not os.path.exists(DLL):
            subprocess.check_call([GCC, "-O3", "-march=native", "-shared", "-o", DLL, FUENTE], env=dict(os.environ, PATH=os.path.dirname(GCC) + os.pathsep + os.environ["PATH"]))
        d = self.d = ct.CDLL(DLL)                                      # una maquina por proceso
        v = self._v = lambda n, t: t.in_dll(d, n)                      # noqa: E731
        self.mem, self.vram, self.vr = v("ram", ct.c_uint8 * 65536), v("vram", ct.c_uint8 * 16384), v("vr", ct.c_uint8 * 8)
        self.teclas, self.z, self.psg = v("teclas", ct.c_uint8 * 16), v("z", Z), v("psg", ct.c_uint8 * 16)
        self.visto, self.leido = v("visto", ct.c_uint8 * 65536), v("leido_de", ct.c_uint8 * 65536)
        self._son, self._sont, self._ns = v("sonido", ct.c_uint32 * (1 << 20)), v("sonido_t", ct.c_uint32 * (1 << 20)), v("n_sonido", ct.c_int)
        self._cuadro, self._reloj = v("cuadro", ct.c_int64), v("reloj", ct.c_int64)
        self._para, self._parado = v("para", ct.c_uint8 * 65536), v("parado", ct.c_int)
        self._veces = v("veces", ct.c_int)
        self.rapido = v("rapido", ct.c_int)
        self.palanca = v("palanca", ct.c_uint8)
        b = bios()
        assert b, "hace falta la ROM de una BIOS japonesa de MSX1 (variable MSX_BIOS)"
        ct.memmove(v("bios", ct.c_uint8 * 0x8000), b, 0x8000)
        self.cartucho = v("cartucho", ct.c_uint8 * 0x8000)
        ct.memmove(self.cartucho, (rom or F.BUENA)[:0x8000], 0x8000)
        d.prepara()
        self.palanca.value = 0x3F

    cuadro = property(lambda s: s._cuadro.value)
    reloj = property(lambda s: s._reloj.value)

    def w(self, a):
        return self.mem[a] | self.mem[a + 1] << 8

    def pw(self, a, v):
        self.mem[a], self.mem[a + 1] = v & 255, v >> 8 & 255

    def cuadros(self, n):
        self.d.corre(n)

    def hasta(self, *dirs, tope=20000):
        """Corre hasta que toque ejecutar una de esas direcciones (si ya esta en ella, hasta la proxima vez) y devuelve cual, o None."""
        for n in dirs:
            self._para[n] = 1
        self.d.corre(tope)
        for n in dirs:
            self._para[n] = 0
        return self._parado.value if self._parado.value >= 0 else None

    def vueltas(self, n, *finales, cual=BUCLE):
        """n vueltas de ese bucle, sin parar en medio. Devuelve `cual`, o la de `finales` por la que haya pasado."""
        self._veces.value = n
        self._para[cual] = 2
        for d in finales:
            self._para[d] = 1
        self.d.corre(20 * n + 4000)
        self._para[cual] = 0
        for d in finales:
            self._para[d] = 0
        return self._parado.value if self._parado.value >= 0 else None

    # ------------------------------------------------------------ el teclado y el mando
    def pulsa(self, *que):
        """Esas teclas apretadas, y ninguna mas."""
        for i in range(16):
            self.teclas[i] = 0xFF
        for q in que:
            f, b = TECLAS[q]
            self.teclas[f] &= ~(1 << b) & 0xFF

    def mando(self, *que):
        """El mando del puerto 1."""
        self.palanca.value = 0x3F & ~sum(1 << ("arriba", "abajo", "izquierda", "derecha", "boton1", "boton2").index(q) for q in que)

    def dir(self, d, boton=False):
        """Direccion del mando (0 a 8) con los cursores, y la barra."""
        self.pulsa(*(DIR[d] + (("espacio",) if boton else ())))

    # ------------------------------------------------------------ arrancar
    def enciende(self):
        assert self.hasta(F.W(0x4002)) is not None                     # la BIOS encuentra el cartucho y salta a INIT
        ct.memset(self.leido, 0, 65536)                                # el arranque del MSX lee toda la memoria: no cuenta
        ct.memset(self.visto, 0, 65536)
        self._ns.value = 0
        assert self.hasta(EMBLEMA) is not None                         # el emblema de SEGA, ya pintado

    def al_menu(self):
        """El emblema pasa solo a los 180 cuadros."""
        assert self.hasta(MENU) is not None

    def empieza(self, dos=False):
        """Del menu a la primera vuelta de la fase, con la tecla 1 (o la 2): la entrada de la nave corre sola."""
        self.pulsa("2" if dos else "1")
        assert self.hasta(0x4155) is not None
        self.pulsa()
        assert self.hasta(BUCLE) is not None

    def en_fase(self, n):
        """Empieza en la fase n (de 0 a 31) por el camino de CONTINUE. TOCA LA MEMORIA: pone la fase y la opcion del menu."""
        self.mem[FASE], self.mem[OPCION] = n, 1
        self.pulsa("1")
        self.estrellas = []
        while True:
            r = self.hasta(0x4E72, BUCLE)
            if r != 0x4E72:
                break
            self.pulsa()
            self.estrellas.append((self.z.hl, self.z.a))
        self.pulsa()
        assert r == BUCLE

    def guarda(self):
        """Todo lo que cambia, para volver a este punto."""
        b = (ct.c_uint8 * self.d.estado(None, 1))()
        self.d.estado(b, 1)
        return b

    def guarda_corto(self):
        b = (ct.c_uint8 * self.d.estado_corto(None, 1))()
        self.d.estado_corto(b, 1)
        return b

    def recupera_corto(self, e):
        self.d.estado_corto(e, 0)

    def recupera(self, e):
        self.d.estado(e, 0)

    # ------------------------------------------------------------ lo que se ve y lo que se oye
    def indices(self, sprites=True):
        b = (ct.c_uint8 * (256 * 192))()
        self.d.pantalla(b, int(sprites))
        return bytes(b)

    def puntos(self):
        return int("%02X%02X%02X" % (self.mem[PUNTOS + 2], self.mem[PUNTOS + 1], self.mem[PUNTOS])) * 10

    def ficha(self, i):
        """La ficha i: 0, la nave; 1 a 3, sus disparos; 4 a 22, lo demas."""
        return bytes(self.mem[0xE000 + 28 * i:0xE000 + 28 * i + 28])

    def fichas(self):
        return [(i, self.ficha(i)) for i in range(4, 23) if self.mem[0xE004 + 28 * i]]

    def sonidos(self):
        """[(ciclo, registro, valor)] escritos en el PSG desde la ultima vez."""
        n = self._ns.value
        o = [(self._sont[i], self._son[i] >> 8, self._son[i] & 255) for i in range(n)]
        self._ns.value = 0
        return o


def imagen(indices, ancho=256):
    import vdp
    from PIL import Image
    im = Image.frombytes("P", (ancho, len(indices) // ancho), bytes(indices))
    im.putpalette([v for c in vdp.PALETA for v in c] + [0] * (768 - 48))
    return im
