"""El cartucho en marcha en nuestro emulador (tools/maquina.c). Hace falta la BIOS de un MSX1 japones: sin ella, falla.
Los que ponen algo en la memoria lo dicen en su nombre o en su comentario."""
import os
import random
import sys
import unittest

RAIZ = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
sys.path.insert(0, os.path.join(RAIZ, "tools"))
import escenas as X  # noqa: E402
import espejo as E  # noqa: E402
import formatos as F  # noqa: E402
import maquina as M  # noqa: E402
import partida as Q  # noqa: E402
import pinta as P  # noqa: E402
import sonidos  # noqa: E402

m = M.Maquina()
m.enciende()
EMBLEMA = m.guarda()
m.al_menu()
m.cuadros(5)
MENU = m.guarda()


def oido(s):
    """Los registros sin el tono de los canales a volumen cero, que se queda con lo del sonido anterior."""
    r = dict(s)
    return [r[7]] + [(r[8 + c], r[2 * c], r[2 * c + 1]) if r[8 + c] else 0 for c in range(3)]


def distintos(v, a, b):
    return [hex(i) for i in range(a, b) if v[i] != m.vram[i]]


class Pantallas(unittest.TestCase):
    def test_emblema_titulo_y_clasificacion(self):
        m.recupera(EMBLEMA)
        m.hasta(M.EMBLEMA)
        m.hasta(M.EMBLEMA)
        v = P.Vram()
        v.presentacion(1)
        self.assertEqual(distintos(v, 0x3800, 0x3B00) + distintos(v, 0x0C00, 0x0CC0) + distintos(v, 0x2C00, 0x2CC0), [])
        m.recupera(MENU)
        v = P.Vram()
        v.menu()
        self.assertEqual(distintos(v, 0, 0x3B00), [])
        self.assertEqual(m.hasta(M.CLASIFICACION), M.CLASIFICACION)
        v.clasificacion()
        self.assertEqual(distintos(v, 0x3840, 0x3AE0), [])

    def test_modo_de_prueba(self):
        m.recupera(MENU)
        Q.clave(m)
        self.assertEqual(m.hasta(M.PRUEBA), M.PRUEBA)
        v = P.Vram()
        v.menu()
        v.prueba()
        self.assertEqual(distintos(v, 0x3840, 0x3AE0), [])

    def test_las_32_fases_cuadro_a_cuadro(self):
        """Cada fase por el camino de CONTINUE (memoria: la fase), 240 cuadros jugando: la pantalla dibujada desde la ROM, igual que la VRAM."""
        malas = 0
        for f in range(32):
            m.recupera(MENU)
            m.en_fase(f)
            self.assertEqual(m.mem[M.ESCENARIO], F.B(0x429D + f))
            e, r = E.Espejo(m, m.estrellas), random.Random(f)
            for k in range(240):
                if k % 16 == 0:
                    m.dir(r.randrange(9), True)
                if m.vueltas(1, M.FIN) != M.BUCLE:
                    break
                e.toca()
                malas += any(e.distintos())
        self.assertEqual(malas, 0)

    def test_los_ocho_fuertes(self):
        """La lista de la fase, puesta al final (memoria): entra el fuerte."""
        for n in range(8):
            m.recupera(MENU)
            m.en_fase(4 * n + 3)
            e, malas = E.Espejo(m, m.estrellas), 0
            a = F.W(0xAE09 + 2 * (4 * n + 3)) + 1
            while F.B(a) != 0xFF:
                a += 1
            m.pw(0xE2CE, a)
            for k in range(480):
                m.mem[M.PROTEGIDA] = 9
                m.vueltas(1)
                e.toca()
                malas += any(e.distintos())
            self.assertEqual((malas, e.casco, m.mem[M.BOCAS]), (0, 11, len(F.fuerte(n))))


class Mandos(unittest.TestCase):
    def test_las_teclas_de_los_dos(self):
        """Cada tecla en su sitio, con la rutina de cada jugador."""
        for turno, t in ((0, {"arriba": 5, "abajo": 3, "izquierda": 1, "derecha": 7}), (1, {"e": 5, "x": 3, "s": 1, "f": 7})):
            m.recupera(MENU)
            m.en_fase(16)
            for k, d in t.items():
                m.mem[M.TURNO] = turno
                m.pulsa(k)
                m.vueltas(2)
                self.assertEqual(m.mem[M.DIRECCION], d, k)
            for k in (("espacio", "graph") if not turno else ("tab", "ctrl")):
                m.pulsa(k)
                m.vueltas(2)
                self.assertEqual(m.mem[0xE293] & 16, 0, k)
            m.pulsa()
            m.vueltas(2)
            self.assertEqual((m.mem[0xE293] & 16, m.mem[M.DIRECCION]), (16, 4))

    def test_el_mando_y_sus_dos_botones(self):
        m.recupera(MENU)
        m.en_fase(16)
        for q, d in (("arriba", 5), ("abajo", 3), ("izquierda", 1), ("derecha", 7)):
            m.mando(q)
            m.vueltas(2)
            self.assertEqual(m.mem[M.DIRECCION], d)
        for b in ("boton1", "boton2"):
            m.mando(b)
            m.vueltas(2)
            self.assertEqual(m.mem[0xE293] & 16, 0)
        m.mando()

    def test_stop_para_el_juego(self):
        m.recupera(MENU)
        m.en_fase(0)
        m.vueltas(20)
        m.pulsa("stop")
        m.cuadros(5)
        m.pulsa()
        self.assertIsNone(m.hasta(M.BUCLE, tope=300))
        m.pulsa("stop")
        m.cuadros(5)
        m.pulsa()
        self.assertEqual(m.hasta(M.BUCLE, tope=300), M.BUCLE)

    def test_dos_jugadores(self):
        m.recupera(MENU)
        m.pulsa("2")
        self.assertEqual(m.hasta(0x41DF), 0x41DF)
        self.assertEqual(bytes(m.vram[0x396B:0x3973]), b"player=1")
        m.pulsa()
        self.assertEqual(m.hasta(M.BUCLE), M.BUCLE)
        self.assertEqual(m.mem[M.TURNO], 2)
        m.mem[M.BARRERA], m.mem[M.PROTEGIDA], m.mem[0xE074] = 0, 0, 0x21   # memoria: sin barrera y con uno delante
        m.vueltas(1)
        m.mem[0xE070] = m.mem[M.Y]
        self.assertEqual(m.hasta(0x41DF), 0x41DF)
        self.assertEqual((m.mem[M.TURNO], bytes(m.vram[0x396B:0x3973])), (3, b"player=2"))


class Reglas(unittest.TestCase):
    def solo(self, juego=0):
        m.recupera(MENU)
        return X.quieto(m, juego)

    def test_la_clave_tambien_desde_la_demostracion_y_el_emblema(self):
        m.recupera(MENU)
        self.assertEqual(m.hasta(M.DEMO), M.DEMO)
        m.cuadros(100)
        Q.clave(m)
        self.assertEqual(m.hasta(M.PRUEBA, tope=300), M.PRUEBA)
        m.recupera(EMBLEMA)
        m.cuadros(5)
        m.pulsa("derecha")
        m.cuadros(6)
        m.pulsa()
        m.cuadros(60)
        self.assertEqual(m.mem[M.CLAVE], 1)

    def test_hard(self):
        """Una oleada cada 20 cuadros en vez de cada 36, y las balas a tres puntos en vez de a dos."""
        m.recupera(MENU)
        Q.clave(m)
        Q.pon_hard(m)
        self.assertEqual(m.mem[M.NIVEL], 20)
        for n, v in ((36, 2), (20, 3)):
            self.solo()
            m.mem[M.NIVEL] = n
            m.mem[0xE074], m.mem[0xE089], m.mem[0xE070], m.mem[0xE071] = 0x0E, 0x80, 100, 100
            m.vueltas(2)
            a = m.mem[0xE071]
            m.vueltas(5)
            self.assertEqual(m.mem[0xE071] - a, 5 * v)

    def test_un_premio_cada_veinte(self):
        """Memoria: 19 derribos hechos y un enemigo delante. El que hace veinte deja la caja; con la nave protegida no cuentan."""
        for prot, d in ((0, 0), (200, 19)):
            self.solo()
            m.mem[M.DERRIBOS], m.mem[0xE074] = 19, 0x21
            m.vueltas(1)
            m.mem[0xE070] = m.mem[M.Y]
            m.dir(0, True)
            for _ in range(60):
                m.mem[M.PROTEGIDA] = prot
                m.vueltas(1)
                if m.mem[0xE074] in (0x2E, 0x0D) or not m.mem[0xE074]:
                    break
            self.assertEqual((m.mem[0xE074] == 0x2E, m.mem[M.DERRIBOS]), (not prot, d))

    def test_los_premios(self):
        """Memoria: el premio, encima de la nave. 1, 3 y 5 casillas; 2.000 puntos y cuatro rayas; la C no mueve la casilla."""
        for t, c in ((0x10, 1), (0x11, 3), (0x12, 5), (0x13, 0)):
            self.solo()
            m.mem[M.BARRERA], m.mem[M.PROTEGIDA] = 10, 0
            m.mem[0xE070], m.mem[0xE071], m.mem[0xE074] = m.mem[M.Y], m.mem[M.X] + 4, t
            m.vueltas(6)
            self.assertEqual((m.mem[M.CASILLA], m.mem[M.BARRERA], m.puntos()), (c, 14, 2000))

    def test_diez_unos_seguidos(self):
        """El arma especial al decimo 1; otro premio en medio pone la cuenta a cero."""
        self.solo()
        o = []
        for k in range(10):
            m.mem[0xE070], m.mem[0xE071], m.mem[0xE074], m.mem[0xE2D3] = m.mem[M.Y], m.mem[M.X] + 4, 0x10, 200
            m.vueltas(60)
            o.append(m.mem[M.ARMA])
        self.assertEqual((o[-1], m.mem[M.CASILLA] & 128, m.mem[M.SEGUIDOS]), (0x87, 128, 10))
        self.assertNotIn(0x87, o[:-1])

    def test_la_caja_cerrada_quita_catorce(self):
        """Tocar con la nave un premio sin abrir lo abre, pero quita 14 de 32."""
        self.solo()
        m.mem[M.PROTEGIDA], m.mem[0xE074] = 0, 0x2E
        m.mem[0xE070], m.mem[0xE071] = m.mem[M.Y], m.mem[M.X]
        m.vueltas(3)
        self.assertEqual((m.mem[M.BARRERA], m.mem[0xE074] in (0x2F, 0x10)), (18, True))

    def test_la_vida_escondida(self):
        """La caja que se queda 256 cuadros da una vida si la barrera esta a cero y el arma es la que dicen los puntos."""
        for barrera, arma, t in ((0, 0, 0x4A), (1, 0, 0), (0, 3, 0)):
            self.solo()
            m.mem[M.BARRERA], m.mem[M.ARMA_VIDA] = barrera, arma
            m.mem[0xE070], m.mem[0xE071], m.mem[0xE074] = 100, 200, 0x2E
            for _ in range(3):
                m.mem[0xE2D3] = 200                                    # sin oleadas
                m.vueltas(87)
            self.assertEqual(m.mem[0xE074], t)
        self.solo()
        m.mem[0xE074] = 0x4A
        m.mem[0xE07B], m.mem[0xE072] = 0, 0x48
        m.mem[0xE077], m.mem[0xE078] = 128, 0
        m.mem[0xE070], m.mem[0xE071] = m.mem[M.Y], m.mem[M.X]
        v = m.mem[M.VIDAS]
        m.vueltas(3)
        self.assertEqual(m.mem[M.VIDAS], v + 1)

    def test_las_dos_cajas(self):
        """0x8494: vale la de abajo si la cifra de las centenas es menor que la de las decenas; si no, la de arriba."""
        for c in (0x00, 0x12, 0x21, 0x55, 0x09, 0x90):
            self.solo()
            m.mem[M.CIFRAS], m.mem[0xE074] = c, 0x8A
            m.vueltas(1)
            buena = [f[0] for _, f in m.fichas() if f[4] == 0x8B]
            self.assertEqual(buena, [0xA8 if c >> 4 < c & 15 else 0x10], hex(c))

    def test_el_letrero_de_5000_da_50000(self):
        self.solo()
        m.mem[0xE074], m.mem[0xE089] = 0x8D, 1
        m.mem[0xE08B] = 0x8B
        m.vueltas(1)
        self.assertEqual((m.puntos(), m.mem[0xE072]), (50000, 0x58))

    def test_la_barrera_y_la_muerte(self):
        """Una bala quita 7 de 32; sin barrera, cualquier cosa mata."""
        self.solo()
        for q in (25, 18, 11, 4, 0):
            m.mem[M.PROTEGIDA] = 0
            m.mem[0xE074], m.mem[0xE089] = 0x0E, 0x80
            m.mem[0xE070], m.mem[0xE071] = m.mem[M.Y], m.mem[M.X]
            m.vueltas(4)
            self.assertEqual(m.mem[M.BARRERA], q)
        m.mem[M.PROTEGIDA] = 0
        m.mem[0xE074], m.mem[0xE089] = 0x0E, 0x80
        m.mem[0xE070], m.mem[0xE071] = m.mem[M.Y], m.mem[M.X]
        m.vueltas(4)
        self.assertEqual(m.mem[M.TIPO], 0x0C)

    def test_en_la_32_se_empieza_otra_vez(self):
        """Al morir, la lista sigue por donde iba; en la fase 32, desde el principio, con su letrero."""
        for f, vuelve in ((30, False), (31, True)):
            m.recupera(MENU)
            m.en_fase(f)
            m.vueltas(700)
            p = m.w(M.LISTA)
            m.mem[M.TIPO] = 0x0C
            m.mem[0xE007] = 0
            letrero = m.hasta(0x9225, 0x923C) == 0x9225
            self.assertEqual(m.hasta(M.BUCLE), M.BUCLE)
            self.assertEqual((letrero, m.w(M.LISTA) == F.W(0xAE09 + 2 * f) + 1), (vuelve, vuelve))
            self.assertGreaterEqual(m.w(M.LISTA), F.W(0xAE09 + 2 * f) + 1 if vuelve else p)

    def test_los_dos_mudos(self):
        """El mensaje de 0x4004 y la firma: el mensaje no lo lee nadie en toda una vuelta de titulo, clasificacion, demostracion y emblema."""
        m.recupera(EMBLEMA)
        import ctypes
        ctypes.memset(m.leido, 0, 65536)
        self.assertEqual(m.hasta(M.DEMO), M.DEMO)
        self.assertEqual(m.hasta(M.EMBLEMA), M.EMBLEMA)
        self.assertEqual([a for a in range(0x4004, 0x4105) if m.leido[a]], [])
        self.assertEqual([hex(a) for a in range(0xBE10, 0xC000) if m.leido[a]], [])

    def test_los_sonidos_suenan_igual(self):
        """SOUND TEST, los 22: los registros del PSG, cuadro a cuadro, iguales que los que pasan a MP3."""
        m.recupera(MENU)
        Q.clave(m)
        m.hasta(M.PRUEBA)
        for n in range(1, 23):
            m.mem[0xE29B] = n - 1
            for a in range(0xF010, 0xF088):                            # el 3 empieza repitiendo lo que hubiera en su voz: que no haya nada
                m.mem[a] = 0
            m.pulsa()
            m.cuadros(6)
            m.pulsa("espacio")
            self.assertEqual(m.hasta(0xB6B8, tope=60), 0xB6B8)
            m.sonidos()
            q, _ = sonidos.suena(n)
            for k in range(min(len(q), 90)):
                m.hasta(0xB45C)
                s = [(r, v) for _, r, v in m.sonidos() if r < 11]
                self.assertEqual(oido(s[-11:]), oido(q[k][-11:]), (n, k))


class Partidas(unittest.TestCase):
    def test_partida_easy(self):
        self.acaba("easy.json")

    def test_partida_hard(self):
        self.acaba("hard.json")

    def acaba(self, f):
        p = Q.lee(f)
        global m
        Q.arranca(m2 := M.Maquina(), p["nivel"])
        r = Q.juega(m2, p)
        self.assertEqual((r, m2.mem[M.FASE], m2.puntos()), (M.FINAL, 32, p["resultado"]["puntos"]))


if __name__ == "__main__":
    unittest.main()
