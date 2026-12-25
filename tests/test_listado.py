"""Lo que el reensamblado no puede cazar. Sin numpy ni PIL ni BIOS: solo la ROM y el listado."""
import hashlib
import os
import re
import sys
import unittest

RAIZ = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
sys.path.insert(0, os.path.join(RAIZ, "tools"))
import formatos as F  # noqa: E402
import sonidos  # noqa: E402
import tablas  # noqa: E402
from bios import Msx  # noqa: E402


def lee(*r):
    with open(os.path.join(RAIZ, *r), encoding="utf-8") as f:
        return f.read()


ASM, NOTAS = lee("src", "gulkave.asm"), lee("src", "gulkave.notes")
INS = [(int(m.group(2), 16), re.sub(r"\s+", " ", m.group(1).strip()), "; " in m.group(3))
       for m in re.finditer(r"^\t(?!def[bwms])([^;\n]+?)\s*;([0-9a-f]{4})(.*)$", ASM, re.M)]
DIR = {a: t for a, t, _ in INS}
DATOS = [(int(a, 16), int(b, 16)) for a, b in re.findall(r"^D 0x([0-9A-F]{4}) 0x([0-9A-F]{4})", NOTAS, re.M)]


class Listado(unittest.TestCase):
    def test_la_rom(self):
        self.assertEqual(hashlib.sha256(F.ROM).hexdigest(), "2408610212bead330b3f5451b9924dfdc9c912bdf0e338b95eb1c4a9d7300c2c")
        self.assertEqual((F.ROM[:2], F.W(0x4002)), (b"AB", 0x4105))

    def test_mitad_comentada(self):
        self.assertGreater(len(INS), 6950)
        self.assertGreaterEqual(sum(c for _, _, c in INS), len(INS) // 2)

    def test_las_llamadas_tienen_nombre(self):
        self.assertEqual(re.findall(r"call (?:n?[zc],)?L_[0-9A-F]{4}", ASM), [])

    def test_notas_en_su_sitio(self):
        self.assertEqual([a for a in re.findall(r"^[CL] 0x([0-9A-F]{4})", NOTAS, re.M) if int(a, 16) not in DIR and int(a, 16) != 0x7FFE], [])

    def test_los_datos_no_se_pisan(self):
        d = sorted(DATOS)
        self.assertTrue(all(b <= c for (_, b), (c, _) in zip(d, d[1:])))
        self.assertFalse([a for a in DIR for x, y in d if x <= a < y])

    def test_ni_rastro_del_molde(self):
        for t in [ASM, NOTAS] + [lee("tools", n) for n in ("formatos.py", "pinta.py", "partida.py", "escenas.py", "maquina.py", "espejo.py", "imagenes.py", "sonidos.py")]:
            self.assertIsNone(re.search(r"alpha ?roid|zoom ?909|kendo|balgos|butamaru|portada del juego|robot|consola", t, re.I))


class Datos(unittest.TestCase):
    def test_los_comprimidos_encajan(self):
        self.assertEqual([(len(F.desempaqueta(a)[0]), F.desempaqueta(a)[1]) for a in (0x9513, 0x9789, 0x9AC7)], [(0x800, 0x9A85), (0x400, 0x9A85), (0x800, 0x9B61)])

    def test_las_33_listas(self):
        self.assertEqual([F.oleadas(f)[0] for f in range(33)], [0, 0, 0, 0, 0, 1, 0, 1, 1, 0, 0, 1, 1, 0, 1, 0, 0, 0, 1, 0, 1, 1, 0, 0, 1, 1, 0, 0, 1, 1, 1, 1, 0])
        self.assertEqual([len(F.oleadas(f)[1]) for f in (0, 1, 21, 31)], [180, 304, 662, 142])

    def test_los_ocho_fuertes(self):
        self.assertEqual([len(F.fuerte(n)) for n in range(8)], [4, 6, 8, 10, 8, 10, 10, 12])

    def test_traducciones(self):
        """Cada texto traducido esta en la ROM, letra a letra."""
        n = 0
        for l in lee("tools", "traducciones.tsv").splitlines()[1:]:
            a, t, es, en = l.split("\t")
            a, n = int(a, 16), n + 1
            self.assertEqual(F.trozo(a, 0x101) if a == 0x4004 else F.texto(a)[:len(t)], t.encode("latin1"), hex(a))
            self.assertTrue(es and en)
        self.assertGreater(n, 60)

    def test_el_cifrado(self):
        t = F.texto(0x4D81).decode()
        self.assertEqual(t, "CZ QSPHSBNNFS QBD GVKJTIJNB")
        self.assertEqual("".join(chr(ord(c) - 1) if c != " " else c for c in t), "BY PROGRAMMER PAC FUJISHIMA")

    def test_la_clave_y_las_flechas_del_final(self):
        """Las flechas del final (0x4CB4) son la clave de 0x8D80: 7 derecha, 1 izquierda, 5 arriba, 3 abajo."""
        f = {0xED: 7, 0xEC: 1, 0xEA: 5, 0xEB: 3}
        self.assertEqual([f[c] for c in F.texto(0x4CB3) if c != 0x20], list(F.trozo(0x8D80, 10)))
        self.assertEqual(list(F.trozo(0x8D80, 10)), [7, 7, 1, 1, 5, 3, 1, 3, 3, 3])

    def test_el_uno_no_es_del_mensaje(self):
        self.assertEqual((F.trozo(0x40F4, 17), F.B(0x4105), DIR[0x4105]), (b"BY PAC FIREE.G.K.", 0x31, "ld sp,0e400h"))

    def test_puntos(self):
        self.assertEqual([tablas.puntos_clase(c) for c in (11, 12, 14, 17)], [2000, 1000, 10000, 50000])
        self.assertEqual((tablas.puntos(0x18), tablas.puntos(0x24), tablas.danio(0x0E), tablas.danio(0x2E)), (90, 600, 7, 14))


class Codigo(unittest.TestCase):
    def test_rutinas_que_nadie_llama(self):
        """Ninguna instruccion las nombra ni hay tabla que las tenga."""
        for a in (0x4400, 0x4567, 0x5900, 0x5ACA, 0x91D5):
            self.assertIn(a, DIR)
            n = re.search(r"^L 0x%04X (\S+)" % a, NOTAS, re.M).group(1)
            self.assertEqual(re.findall(r"^\t[^;\n]*\b%s\b" % n, ASM, re.M), [])

    def test_sonidos_que_nadie_pide(self):
        """Los numeros que se cargan en A justo antes de cada call o jp a pide_sonido, y los tres de la tabla 0x86ED."""
        L = [t for _, t, _ in INS]
        p = {int(L[i - 1][5:-1], 16) for i, t in enumerate(L) if t.endswith("pide_sonido") and re.match(r"ld a,0[0-9a-f]{2}h", L[i - 1])}
        p |= set(F.trozo(0x86ED, 7))
        self.assertEqual(set(range(1, 23)) - p, {3, 9, 20})
        self.assertEqual({n for n, s in sonidos.SONIDOS.items() if s[2] is None}, {3, 9, 20})

    def test_la_multiplicacion_suelta(self):
        m = Msx(F.ROM, 0x4000)
        m.a, m.e = 37, 91
        m.llama(0x4567)
        self.assertEqual(m.hl, 37 * 91)

    def test_vidas_extra(self):
        """0x48D2: a los 30.000, a los 80.000 y cada 80.000."""
        m, o = Msx(F.ROM, 0x4000), []
        m.mem[0xE2CB], m.mem[0xE2C5] = 0x30, 3
        for p in range(0, 40000, 500):
            antes = m.mem[0xE2C5]
            t = "%06d" % p
            m.mem[0xE2C0], m.mem[0xE2C1], m.mem[0xE2C2] = int(t[4:], 16), int(t[2:4], 16), int(t[:2], 16)
            m.llama(0x48D2)
            if m.mem[0xE2C5] > antes:
                o.append(p * 10)
        self.assertEqual(o, [30000, 80000, 160000, 240000, 320000])

    def test_el_byte_estropeado(self):
        """0x7FFF en el otro volcado, que trae F0: con CB, set 3,(ix+7) y despues el dibujo 0x90, como en las otras cuatro bocas; con F0 se pierden las dos cosas."""
        self.assertEqual((F.MALA[0x3FFF], F.ROM[0x3FFF]), (0xF0, 0xCB))
        self.assertEqual(F.ROM[0x3FFE:0x4006].hex(), "ddcb07dedd360290")
        for rom, q in ((F.ROM, (0x90, 0x88)), (F.MALA, (0, 0x80))):
            m = Msx(rom, 0x4000)
            m.mem[0xE071], m.ix = 200, 0xE200
            m.mem[0xE205], m.mem[0xE206] = 71, 8
            m.hl = 0x7FE5
            m.llama(0x7FE5)
            self.assertEqual((m.mem[0xE202], m.mem[0xE207]), q)
            self.assertEqual((m.mem[0xE200], m.mem[0xE203], m.mem[0xE219]), (71, 3, 10))


if __name__ == "__main__":
    unittest.main()
