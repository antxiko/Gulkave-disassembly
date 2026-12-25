#!/usr/bin/env python3
"""Las imagenes que no son partida, dibujadas desde la ROM con tools/pinta.py: aqui no se ejecuta el cartucho.   Uso: imagenes.py <carpeta>"""
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import formatos as F  # noqa: E402
import pinta as P  # noqa: E402
from escenas import gif  # noqa: E402

GRIS = (56, 56, 56)
ESCENARIO = ["tubos", "lineas", "llanura", "corredor", "vacio", "banda", "suelo_rojo"]


def limpia():
    v = P.Vram()
    v.titulo()
    return v


def con_escenario(e, estrellas=()):
    """Con las losetas del titulo debajo, como en el juego: la fase se prepara despues del menu."""
    v = limpia()
    v.bajo = v.cuenta = 0
    v.prepara_escenario(e, estrellas)
    return v


def tapa(im):
    from PIL import Image
    return Image.frombytes("L", im.size, bytes(255 if x else 0 for x in im.tobytes()))


def rejilla(ims, cols, sep=2, fondo=GRIS):
    from PIL import Image
    w, h = ims[0].size
    o = Image.new("RGB", (cols * (w + sep) + sep, -(-len(ims) // cols) * (h + sep) + sep), fondo)
    for i, im in enumerate(ims):
        o.paste(im.convert("RGB"), (sep + i % cols * (w + sep), sep + i // cols * (h + sep)))
    return o


def grande(v, a, color):
    """Los cuatro sprites 0x60 a 0x6F montados como en 0x6E68: 0x60 arriba, 0x68 abajo, 0x64 y 0x6C a su derecha."""
    from PIL import Image
    o = Image.new("RGB", (32, 32))
    for d, x, y in ((0x60, 0, 0), (0x64, 16, 0), (0x68, 0, 16), (0x6C, 16, 16)):
        o.paste(P.sprite(v, d, color).convert("RGB"), (x, y))
    return o


def lineas_final(tabla):
    """[(columna, letras)] de la lista de lineas del final (0x4A29)."""
    o, a = [], tabla
    while F.W(a) != 0xFFFF:
        d = F.W(a)
        o.append((F.B(d), F.texto(d + 1)))
        a += 2
    return o


def final_entero(tabla):
    """Todas las lineas del final, una debajo de otra."""
    from PIL import Image
    v, ls = limpia(), lineas_final(tabla)
    o = Image.new("RGB", (256, 8 * len(ls)))
    for i in range(0, len(ls), 16):
        v.rellena(0x3800, 0x20, 0x300)
        for k, (c, t) in enumerate(ls[i:i + 16]):
            v.copia(0x3900 + 32 * k + c, t)
        o.paste(P.imagen(v).convert("RGB").crop((0, 64, 256, 192)), (0, 8 * i))
    return o


def fuerte(n):
    """El fuerte n con sus bocas, 88 x 168."""
    v = limpia()
    v.carga(F.W(0x427D + 2 * F.B(0x429D + 4 * n + 3)))
    v.dibujos("fuerte")
    v.rellena(0x3800, 0x20, 0x300)
    v.fuerte(n)
    b = {0: (0x8C, 13), 1: (0x88, 15), 2: (0x90, 3), 3: (0x80, 11), 4: (0x84, 9)}
    s = [(y, 168 + x, *b[c]) for c, y, x in F.fuerte(n)]
    return P.imagen(v, s).crop((168, 24, 256, 192))


def todo(sale):
    from PIL import Image
    os.makedirs(sale, exist_ok=True)

    def g(im, nombre, por=1):
        im = im.convert("RGB")
        if por > 1:
            im = im.resize((im.width * por, im.height * por), Image.NEAREST)
        im.save(os.path.join(sale, nombre))
        print(nombre, im.size, flush=True)

    # ------------------------------------------------------------ pantallas
    v = P.Vram()
    ims = []
    for k in range(48):
        v.presentacion(k % 24)
        ims.append(P.imagen(v))
    g(ims[12], "emblema_sega.png")
    gif(ims, os.path.join(sale, "emblema_sega.gif"), 1, cola=0)
    v = P.Vram()
    v.menu()
    g(P.imagen(v), "titulo.png")
    v.clasificacion()
    g(P.imagen(v), "clasificacion.png")
    v = P.Vram()
    v.menu()
    v.prueba(22, 0x58EA, 0x3928)
    g(P.imagen(v), "modo_de_prueba.png")
    v = P.Vram()
    v.prueba(1, 0x58F6, 0x3928)
    g(P.imagen(v), "modo_de_prueba_crazy.png")
    for b, n in ((32, "entera"), (17, "a_medias"), (0, "a_cero")):
        v = con_escenario(6)
        v.marcador(0, barrera=b)
        v.premio(b)
        g(P.imagen(v), "recuento_barrera_%s.png" % n)
    v = con_escenario(4)
    ims, d = [], []
    for i in range(6):
        v.marcador(0, vidas=0)
        v.fin_de_partida(F.B(0x92D0 + i))
        ims.append(P.imagen(v))
        d.append(8)
    gif(ims, os.path.join(sale, "game_over.gif"), d, cola=60)
    v.rellena(0x3840, 0x20, 0x2A0)
    v.texto(0x3984, 0x92D6)
    v.marcador(31, vidas=2)
    g(P.imagen(v), "zap_to_start_of_act_32.png")
    g(final_entero(0x4A9D), "final_easy_entero.png")
    g(final_entero(0x4B2F), "final_hard_entero.png")

    # ------------------------------------------------------------ escenarios: la vuelta entera, 512 cuadros
    for e, n in enumerate(ESCENARIO):
        est = [(0x3840 + (i * 211 + 37 * (i % 7)) % 0x200, 0xF0 + i % 4) for i in range(50)] if e == 2 else ()
        v = con_escenario(e, est)
        v.marcador([i for i in range(32) if F.B(0x429D + i) == e][0])
        g(P.imagen(v), "escenario_%d_%s.png" % (e, n))
        if e == 4:
            continue
        ims = []
        for _ in range(128):
            ims.append(P.imagen(v).crop((0, 16, 256, 184)))
            for _ in range(4):
                v.avanza(e)
        gif(ims, os.path.join(sale, "escenario_%d_%s.gif" % (e, n)), 4, cola=0)

    # ------------------------------------------------------------ fuertes
    fs = [fuerte(n) for n in range(8)]
    for n, im in enumerate(fs):
        g(im, "fuerte_%d.png" % (n + 1), 2)
    g(rejilla(fs, 8, 6), "fuertes.png")
    v = limpia()
    v.dibujos("fuerte")
    g(rejilla([P.sprite(v, d, c) for d, c in ((0x8C, 13), (0x88, 15), (0x90, 3), (0x80, 11), (0x84, 9))], 5), "bocas.png", 3)

    # ------------------------------------------------------------ dibujos de sprite
    v = limpia()
    g(rejilla([P.sprite(v, d, 15) for d in range(0, 128, 4)], 16), "sprites_comunes.png", 2)
    for j in (0, 1):
        v.dibujos(j)
        g(rejilla([P.sprite(v, d, 15) for d in range(128, 256, 4)], 16), "sprites_enemigos_%d.png" % j, 2)
    v = limpia()
    ims = []
    for l, c in ((0, 5), (1, 10), (2, 12), (3, 6)):
        v.copia(0x1B00, F.trozo(0xAB91 + 128 * l, 128))
        ims.append(grande(v, l, c))
    g(rejilla(ims, 4, 4), "naves_grandes.png", 3)
    v = limpia()
    g(rejilla([P.sprite(v, d, c) for d, c in ((0x5C, 11), (0x08, 6), (0x0C, 10), (0x10, 5), (0x14, 15), (0x48, 7))], 6), "premios.png", 3)
    g(rejilla([P.sprite(v, d, c) for d, c in ((0x18, 15), (0x50, 10), (0x58, 7))], 3), "letreros.png", 3)
    ims = []
    for i in range(5):
        d, c = F.B(0x6047 + 2 * i), F.B(0x6048 + 2 * i)
        o = Image.new("P", (32, 24))
        o.putpalette(P.sprite(v, d, c).getpalette())
        n = P.sprite(v, d, c)
        q = P.sprite(v, 0, 5)
        o.paste(n, (6, 4), tapa(n))
        m = Image.new("P", (32, 24))
        m.putpalette(o.getpalette())
        m.paste(q, (10, 4))
        m.paste(n, (6, 4), tapa(n))
        ims.append(m.resize((128, 96), Image.NEAREST))
    gif(ims * 3, os.path.join(sale, "nave_protegida.gif"), 3, cola=0)
    v = P.Vram()
    v.rellena(0x3800, 0x20, 0x300)
    for i in range(256):
        v[0x3800 + 32 * (i // 16) + i % 16] = i
    g(P.imagen(v).crop((0, 0, 128, 128)), "letras.png", 3)


if __name__ == "__main__":
    todo(sys.argv[1] if len(sys.argv) > 1 else "work/web")
