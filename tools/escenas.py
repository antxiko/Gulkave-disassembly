#!/usr/bin/env python3
"""Los GIF de Gulkave: el cartucho en marcha en nuestro emulador y, cuadro a cuadro, la pantalla vuelta a dibujar desde la ROM (espejo.py),
cotejada con la VRAM. Los de enemigos y armas tocan la memoria: se dice en cada uno.

    escenas.py <carpeta> [enemigos] [armas] [partida <json>] [sueltas]"""
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import espejo as E  # noqa: E402
import formatos as F  # noqa: E402
import maquina as M  # noqa: E402
import partida as Q  # noqa: E402
import pinta as P  # noqa: E402

COTEJO = [0, 0]                                                          # cuadros mirados y cuadros con algo distinto


def gif(ims, ruta, cada=2, hz=60.0, caja=None, cola=60):
    """cada: los cuadros del MSX que dura cada imagen (o la lista). Las duraciones se reparten para que el total sea el del MSX."""
    n = [cada] * len(ims) if isinstance(cada, int) else list(cada)
    o, d = [], []
    for im, k in zip(ims, n):
        im = im.crop(caja) if caja else im
        if o and im.tobytes() == o[-1].tobytes():
            d[-1] += k
        else:
            o.append(im)
            d.append(k)
    d[-1] += cola
    cs, t, a = [], 0, 0
    for k in d:
        t += k
        f = int(round(t * 100 / hz))
        cs.append((f - a) * 10)
        a = f
    o[0].save(ruta, save_all=True, append_images=o[1:], duration=cs, loop=0, disposal=1, optimize=False)
    print("%-34s %4d imagenes %5.1f s %5d KB" % (os.path.basename(ruta), len(o), a / 100, os.path.getsize(ruta) // 1024), flush=True)


def mira(e):
    q = e.distintos()
    COTEJO[0] += 1
    if any(q):
        COTEJO[1] += 1
        if COTEJO[1] < 6:
            print("  DISTINTO", [hex(x) for x in q[0][:6]], q[1:], flush=True)


# ------------------------------------------------------------ enemigos: uno solo, metido en su hueco como hace 0xAE79
def tipos_usados():
    """{tipo: (primera fase en que sale, juego de dibujos)}, contando que el 0x84 cambia de juego a mitad de lista."""
    o = {}
    for f in range(33):
        j, l = F.oleadas(f)
        for t in l:
            if t == 0x84:
                j = 1
            elif t and t not in o:
                o[t] = (f if f < 32 else 32, j)
    return o


NOMBRE = {0x18: "vuelve", 0x1A: "ondas", 0x1B: "persigue", 0x1D: "se_para", 0x1F: "se_alinea", 0x20: "rebota", 0x21: "recto", 0x22: "esquina", 0x23: "aspa",
          0x24: "cruz", 0x28: "abanico", 0x2A: "grande_azul", 0x37: "vuelta", 0x39: "grande_amarilla", 0x40: "grupo_columna", 0x41: "grupo_punta",
          0x42: "grupo_parejas", 0x43: "grupo_zigzag", 0x44: "grupo_escalera", 0x45: "grupo_rombo", 0x46: "grupo_dos_columnas", 0x47: "grupo_tres_filas",
          0x4B: "grande_roja", 0x4F: "pareja", 0x50: "grande_verde", 0x55: "gira_hacia_la_nave", 0x59: "abre_y_cierra", 0x5B: "por_el_suelo", 0x5C: "en_la_columna",
          0x5D: "por_detras", 0x5F: "con_inercia", 0x60: "lanzador", 0x68: "saltador", 0x69: "vuelta_grande", 0x6A: "aparece", 0x6B: "va_y_viene",
          0x6C: "se_parte", 0x70: "pareja_cerrada", 0x71: "columna_de_siete", 0x79: "muro_lento", 0x7B: "entra_y_sale", 0x7C: "bola", 0x7D: "bola_del_lanzador",
          0x7E: "con_inercia_por_detras", 0x7F: "cambia_de_rumbo", 0x80: "convoy", 0x8A: "dos_cajas"}


def quieto(m, juego):
    """La fase 17 o la 32, las del vacio, sin oleadas y con la nave quieta. TOCA LA MEMORIA: la fase, y la espera de oleadas y la proteccion en cada vuelta."""
    m.en_fase(31 if juego else 16)
    e = E.Espejo(m)
    for _ in range(40):
        m.mem[0xE2D3] = 200
        m.vueltas(1)
        e.toca()
    return e


def enemigos(sale, solo=None, tope=520):
    from PIL import Image
    m = M.Maquina()
    m.enciende()
    m.al_menu()
    m.cuadros(5)
    g = m.guarda()
    for t, (fase, juego) in sorted(tipos_usados().items()):
        if t in (0x84, 0x87, 0x88) or solo and t not in solo:
            continue
        m.recupera(g)
        e = quieto(m, juego)
        m.pulsa()
        m.mem[0xE074] = t
        ims, est, vacios = [], Image.new("RGB", (256, 192)), 0
        for k in range(tope):
            m.mem[0xE2D3], m.mem[0xE2B9] = 200, 1                      # ni oleadas ni choques
            m.vueltas(1)
            e.toca()
            if k % 2 == 0:
                mira(e)
                ims.append(e.imagen())
            vacios = 0 if m.fichas() else vacios + 1
            if vacios > 6:
                break
        gif(ims, os.path.join(sale, "enemigo_%02x_%s.gif" % (t, NOMBRE[t])), 2, caja=(0, 16, 256, 184), cola=20)
        ruta(ims, os.path.join(sale, "ruta_%02x_%s.png" % (t, NOMBRE[t])))


def ruta(ims, fichero):
    """Todas las posiciones por las que pasa, una de cada diez cuadros: las de antes, mas oscuras."""
    from PIL import Image, ImageChops
    o = Image.new("RGB", (256, 168))
    fondo = ims[0].convert("RGB").crop((0, 16, 256, 184))
    sel = ims[::5]
    for i, im in enumerate(sel):
        q = im.convert("RGB").crop((0, 16, 256, 184))
        k = 0.35 + 0.65 * i / max(1, len(sel) - 1)
        o = ImageChops.lighter(o, q.point(lambda v: int(v * k)))
    o.save(fichero)


# ------------------------------------------------------------ armas
ARMAS = [(0, 0, "sencillo"), (1, 1, "sencillo_de_tres"), (3, 2, "corchete"), (4, 3, "corchete_de_tres"), (11, 4, "linea"), (2, 5, "bola"), (8, 6, "muro"),
         (5, 7, "cuna"), (15, 8, "grande"), (0x80, 0x87, "especial")]


def armas(sale):
    """TOCA LA MEMORIA: la casilla de FIRE. El arma la elige el juego por su tabla (0x648D)."""
    m = M.Maquina()
    m.enciende()
    m.al_menu()
    m.cuadros(5)
    g = m.guarda()
    for casilla, arma, n in ARMAS:
        m.recupera(g)
        e = quieto(m, 0)
        m.mem[M.CASILLA] = casilla
        m.vram[0x3AE7] = 0xEF                                          # y la casilla encendida, para que el marcador diga lo mismo
        if casilla < 16:
            m.vram[0x3AE7 + casilla] = 0xEE
        ims = []
        for k in range(150):
            m.mem[0xE2D3] = 200
            m.dir(1 if 60 <= k < 84 else 5 if 100 <= k < 124 else 0, True)
            m.vueltas(1)
            e.toca()
            mira(e)
            ims.append(e.imagen())
        assert m.mem[M.ARMA] == arma, (casilla, m.mem[M.ARMA])
        gif(ims[::2], os.path.join(sale, "arma_%s_%s.gif" % ("especial" if arma > 9 else arma, n if arma < 9 else "esfera")), 2, caja=(0, 0, 256, 192), cola=0)


# ------------------------------------------------------------ la partida guardada
def partida(sale, fichero, solo_final=False):
    """Un trozo de cada fase, el final de cada fuerte y el final del juego, jugados con las teclas apuntadas y sin tocar la memoria."""
    p = Q.lee(fichero)
    hard = p["nivel"] == "hard"
    m = M.Maquina()
    Q.arranca(m, p["nivel"])
    marcas, n0 = {}, {}

    def apunta(m, n):
        f = m.mem[M.FASE]
        n0.setdefault(f, n)
        if m.mem[M.BOCAS] not in (0, 255) and m.mem[0xE2E4] == 0:
            marcas.setdefault((f, "fuerte"), n)
        if m.mem[M.PASADO] & 32:
            marcas.setdefault((f, "hecha"), n)
        elif len(m.fichas()) > 9 and n > n0[f] + 700 and m.mem[M.BOCAS] in (0, 255):
            marcas.setdefault((f, "llena"), n)
    if not solo_final:
        Q.juega(m, p, apunta)
        ventanas = {}
        for f in sorted(n0):
            a = marcas.get((f, "llena"), n0[f] + 700)
            ventanas[a, a + 360] = "fase_%02d.gif" % (f + 1)
            if f % 4 == 3 and (f, "hecha") in marcas:
                h = marcas[f, "hecha"]
                ventanas[max(h - 420, marcas[f, "fuerte"]), h + 140] = "fuerte_jugado_%d.gif" % (f // 4 + 1)
            elif f == 0 and (f, "hecha") in marcas:
                h = marcas[f, "hecha"]
                ventanas[h - 30, h + 140] = "fase_hecha.gif"
        m = M.Maquina()
        Q.arranca(m, p["nivel"])
        e, ims = E.Espejo(m), {v: [] for v in ventanas}

        def saca(m, n):
            e.toca()
            if n % 60 == 0:
                mira(e)
            for (a, b), nombre in ventanas.items():
                if a <= n < b and (n - a) % 3 == 0:
                    mira(e)
                    ims[a, b].append(e.imagen())
                elif n == b:
                    gif(ims[a, b], os.path.join(sale, nombre), 3, caja=(0, 0, 256, 192), cola=0)
                    ims[a, b] = []
        r = Q.juega(m, p, saca)
        for v, l in ims.items():                                       # la de la fase 32 la corta el final
            if l:
                gif(l, os.path.join(sale, ventanas[v]), 3, caja=(0, 0, 256, 192), cola=30)
    else:
        r = Q.juega(m, p)
    if r == M.FINAL:
        final(m, os.path.join(sale, "final_%s.gif" % p["nivel"]), hard)


def final(m, ruta, hard):
    """0x49E2: se pagan las vidas y suben las lineas, una cada 16 cuadros."""
    v = P.Vram()
    v.titulo()
    e = E.Espejo.__new__(E.Espejo)
    e.m, e.v, e.fase, ims, d = m, v, 255 - 1, [], []
    tabla, k, a = F.W, 0, 0x4B2F if hard else 0x4A9D
    m.pulsa()
    while True:
        r = m.hasta(0x4A09, 0x4A40, 0x4A52)
        if r == 0x4A52:
            break
        c0 = m.cuadro
        if r == 0x4A09:
            if not ims:
                v.rellena(0x3840, 0x20, 0x2A0)
                v.texto(0x3964, 0x4B55)
            d.append(50)
        else:
            if k:
                v.vv(0x3860, 0x3840, 0x280)
                v.rellena(0x3AC0, 0x20, 32)
            else:                                                      # 0x4A17: vuelve a cargar los dibujos del titulo
                v.vv(0x3860, 0x3840, 0)
            x = tabla(a + 2 * k)
            v.texto(0x3AC0 + F.B(x), x + 1)
            k += 1
            d.append(16)
        e.v = v
        e.fase = 0xFE
        r2 = m.mem[M.FASE]
        v.marcador(r2 if r2 != 0xFE else 0xFE, tuple(m.mem[M.PUNTOS + i] for i in (2, 1, 0)), e.record(), m.mem[M.VIDAS], m.mem[M.CASILLA] & 15, m.mem[M.BARRERA], m.mem[M.TURNO] & 1)
        ims.append((P.imagen(v), [i for i in range(0x3840, 0x3AE0) if v[i] != m.vram[i]]))
        COTEJO[0] += 1
        if ims[-1][1]:
            COTEJO[1] += 1
            print("  DISTINTO", hex(r), k, [hex(i) for i in ims[-1][1][:8]])
    gif([i for i, _ in ims], ruta, d, cola=180)


# ------------------------------------------------------------ escenas sueltas
def al_vacio(m, g, juego=0):
    m.recupera(g)
    return quieto(m, juego)


def corre(m, e, ims, n, pulsa=lambda k: (0, False), antes=lambda k: None, fin=(), cada=2):
    for k in range(n):
        m.mem[0xE2D3] = 200
        antes(k)
        m.dir(*pulsa(k))
        r = m.vueltas(1, *fin)
        if r != M.BUCLE:
            return r
        e.toca()
        if k % cada == 0:
            mira(e)
            ims.append(e.imagen())
    return r


def sueltas(sale):
    m = M.Maquina()
    m.enciende()
    m.al_menu()
    m.cuadros(5)
    g = m.guarda()
    f = lambda n: os.path.join(sale, n)                                # noqa: E731

    # la entrada: sin tocar nada
    m.pulsa("1")
    m.hasta(0x83C2)
    m.pulsa()
    e, ims = E.Espejo(m), []
    while True:
        r = m.hasta(0x83C2, 0x83D1, M.BUCLE)
        if r == M.BUCLE:
            break
        e.toca()
        mira(e)
        ims.append(e.imagen())
    gif(ims[::2], f("entrada.gif"), 2, cola=30)

    # un premio de cada clase. MEMORIA: 19 derribos ya hechos, por donde va la lista de premios, y un enemigo del tipo 0x21 delante
    for orden, n in ((0, "1"), (1, "3"), (2, "5"), (3, "c")):
        e, ims = al_vacio(m, g), []
        m.mem[M.DERRIBOS] = 19
        m.mem[M.PREMIO] = [i for i in range(32) if F.B(0x649E + i) == orden][0] - 1 & 255
        m.mem[0xE074], m.mem[M.PROTEGIDA] = 0x21, 0                    # protegida no cuentan los derribos

        def pon(k):
            if k == 1:
                m.mem[0xE070] = m.mem[M.Y]
            if n == "c" and k in (60, 70, 80, 90):
                m.mem[0xE074 + 28 * (k // 10 - 4)] = 0x23
        corre(m, e, ims, 330, lambda k: (0, k < 110), pon)
        gif(ims, f("premio_%s.gif" % n), 2, cola=0)

    # la vida escondida. MEMORIA: barrera a cero, el arma que la da y un premio sin abrir
    e, ims = al_vacio(m, g), []
    m.mem[M.BARRERA], m.mem[M.ARMA_VIDA] = 0, 0
    m.vram[0x381A], m.vram[0x381B], m.vram[0x381C], m.vram[0x381D] = 255, 255, 255, 255
    m.mem[0xE070], m.mem[0xE071], m.mem[0xE074], m.mem[0xE089] = m.mem[M.Y], 80, 0x2E, 0
    m.mem[M.PROTEGIDA] = 0
    corre(m, e, ims, 420, lambda k: (3 if k > 262 else 0, False))
    gif(ims[110:], f("vida_escondida.gif"), 2, cola=0)

    # las dos cajas. MEMORIA: las cifras guardadas. 21: la de la izquierda, 2, no es menor que la de la derecha, 1, y vale la de arriba; 12, la de abajo
    for c, n in ((0x21, "arriba"), (0x12, "abajo")):
        e, ims = al_vacio(m, g), []
        m.mem[M.CIFRAS], m.mem[0xE074] = c, 0x8A
        y = 0x10 if n == "arriba" else 0xA8
        corre(m, e, ims, 300, lambda k: ((1 if y < m.mem[M.Y] - 2 else 5 if y > m.mem[M.Y] + 2 else 0), True))
        gif(ims, f("dos_cajas_%s.gif" % n), 2, cola=0)
        print("   vale la de", n, "puntos", m.puntos())

    # sin barrera: la nave revienta, GAME OVER y las tres letras. MEMORIA: barrera, vidas y puntos
    e, ims = al_vacio(m, g), []
    m.mem[M.BARRERA], m.mem[M.VIDAS], m.mem[M.PUNTOS + 1], m.mem[M.PROTEGIDA] = 0, 1, 0x35, 0
    e.marcador()
    for a in range(0x3800, 0x3840):                                    # y el marcador, para que diga lo mismo
        m.vram[a] = e.v[a]
    m.mem[0xE074] = 0x21
    r = corre(m, e, ims, 400, antes=lambda k: k == 1 and m.mem.__setitem__(0xE070, m.mem[M.Y]), fin=(0x91FA,))
    assert r == 0x91FA, r
    gif(ims, f("nave_revienta.gif"), 2, cola=40)
    letras(m, f("clasificacion_letras.gif"))

    # la demostracion, sin tocar nada
    m.recupera(g)
    m.hasta(M.CLASIFICACION)
    est = []
    while True:
        r = m.hasta(0x4E72, M.DEMO)
        if r != 0x4E72:
            break
        est.append((m.z.hl, m.z.a))
    e, ims = E.Espejo(m, est), []
    e.v.texto(0x398B, 0x8DC0)
    k = 0
    while m.hasta(M.DEMO, 0x8BE0) == M.DEMO:
        e.toca()
        if k % 3 == 0:
            mira(e)
            ims.append(e.imagen())
        k += 1
    gif(ims, f("demostracion.gif"), 3, cola=0)


def letras(m, ruta):
    """0x934F: las tres letras del puesto. Escribe G, U y L con la palanca y el disparo."""
    assert m.hasta(0x93FB) is not None
    v = P.Vram()
    v.titulo()
    ims, dl, quiero, k = [], [], [7, 21, 12], 0
    tick = 0
    while True:
        x = m.z.hl - 0x3934 & 63
        if tick % 2 == 0:
            v.clasificacion(bytes(m.mem[0xE2E8:0xE310]))
            v.marcador(16, tuple(m.mem[M.PUNTOS + i] for i in (2, 1, 0)), (0, 0x35, 0), 0, 0, 0)
            fila = m.z.hl - x
            v.copia(fila, bytes(m.vram[fila:fila + 3]))
            v[m.z.hl] = m.z.a
            malas = [i for i in range(0x3840, 0x3AE0) if v[i] != m.vram[i] and i != m.z.hl]
            COTEJO[0] += 1
            COTEJO[1] += bool(malas)
            ims.append(P.imagen(v))
        tick += 1
        q = quiero[min(x, 2)]
        if m.mem[0xE298] == q:
            m.pulsa("espacio") if tick % 12 < 3 else m.pulsa()
        else:
            m.pulsa("derecha" if m.mem[0xE298] < q else "izquierda")
        if m.hasta(0x93FB, 0x9423) != 0x93FB:
            break
    m.pulsa()
    v.clasificacion(bytes(m.mem[0xE2E8:0xE310]))
    ims.append(P.imagen(v))
    gif(ims, ruta, 2, cola=90)


if __name__ == "__main__":
    s = sys.argv[1]
    os.makedirs(s, exist_ok=True)
    if "enemigos" in sys.argv:
        enemigos(s, [int(x, 16) for x in sys.argv[3:]] or None)
    if "armas" in sys.argv:
        armas(s)
    if "partida" in sys.argv:
        partida(s, sys.argv[3], "final" in sys.argv)
    if "sueltas" in sys.argv:
        sueltas(s)
    print("cotejo: %d cuadros mirados, %d con algo distinto" % tuple(COTEJO))
