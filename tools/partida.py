#!/usr/bin/env python3
"""La partida completa de Gulkave. Un buscador prueba en una copia de la maquina que pasa con cada direccion y apunta la mejor; lo apuntado
son solo teclas (cursores y barra), y se vuelve a jugar desde el encendido sin tocar la memoria.

    partida.py busca  <fichero.json> [semilla] [hard] [sigue]    la busca y la guarda
    partida.py repite <fichero.json> [rom]               la juega y cuenta como acaba
El fichero: {"nivel", "clave" (si se entra por el modo de prueba), "teclas": [[direccion 0 a 8, barra 0 o 1, vueltas], ...]}; una vuelta es una
pasada por 0x421F."""
import json
import os
import random
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import maquina as M  # noqa: E402

PARTIDAS = os.path.join(os.path.dirname(os.path.abspath(__file__)), "partidas")
FINALES = (M.FINAL, M.FIN, M.MENU)


def clave(m):
    """La clave del modo de prueba en el titulo: derecha, derecha, izquierda, izquierda, arriba, abajo, izquierda, abajo, abajo, abajo."""
    for t in ("derecha", "derecha", "izquierda", "izquierda", "arriba", "abajo", "izquierda", "abajo", "abajo", "abajo"):
        m.pulsa(t)
        m.cuadros(6)
        m.pulsa()
        m.cuadros(40)                                                  # hay que soltar, y a los lados cambia de pantalla


def pon_hard(m):
    """En el modo de prueba: abajo, a GAME LEVEL; la barra, hard; abajo, a EXIT; la barra, al titulo."""
    assert m.hasta(M.PRUEBA) is not None
    for t in ("abajo", "espacio", "abajo", "espacio"):
        m.pulsa(t)
        m.cuadros(6)
        m.pulsa()
        m.cuadros(6)
    assert m.hasta(M.MENU) is not None
    m.cuadros(10)                                                      # y el boton suelto, para que el siguiente valga


def arranca(m, nivel="easy"):
    m.enciende()
    m.al_menu()
    if nivel == "hard":
        clave(m)
        pon_hard(m)
    m.empieza()


def malos(m):
    """Lo que les queda por aguantar a las bocas y a las naves grandes: baja con cada disparo que da."""
    s = 0
    for i, f in m.fichas():
        t = f[4]
        if 0x73 <= t <= 0x78:
            s += 3 * f[0x19] + 30
        elif t in (0x2B, 0x3A, 0x4C, 0x51, 0x54, 0x34):
            s += 3 * f[0x1A] + 20
        elif t in (0x23, 0x24, 0x8B, 0x8D):
            s += 2 * min(f[0x19], 9)
    return s


def valor(m, donde, v0):
    vidas, barrera, puntos, quedan = v0
    if donde in (M.FIN,):
        return -1e9
    v = 0.0
    if m.mem[M.VIDAS] < vidas or m.mem[M.PASADO] & 1 or m.mem[M.TIPO] == 0x0C:
        v -= 6000
    v += 1500 * max(0, m.mem[M.VIDAS] - vidas)
    b = m.mem[M.BARRERA]
    v += (b - barrera) * (30 if b > 16 else 45)
    v += min(m.puntos() - puntos, 60000) * 0.02
    v += (quedan - malos(m)) * 1.5
    v += 0.4 * min(m.mem[M.PROTEGIDA], 100)
    y, x = m.mem[M.Y], m.mem[M.X]
    v -= abs(y - 92) * 0.12 + abs(x - 48) * 0.16
    if x > 120:
        v -= (x - 120) * 0.5
    for i, f in m.fichas():
        if 0x10 <= f[4] <= 0x13:                                       # un premio a la vista: acercarse
            v += 25 - 0.1 * (abs(f[0] - y) + abs(f[1] - x))
    bocas = [abs(f[0] - y) for i, f in m.fichas() if 0x73 <= f[4] <= 0x78 and f[7] & 128]
    if bocas:                                                          # ponerse a la altura de la boca mas a mano
        v += 0.12 * abs(y - 92) - 0.8 * min(bocas)
    return v


def busca(ruta, semilla=1, nivel="easy", paso=5, sigue=False, rom=None):
    rnd = random.Random(semilla)
    m = M.Maquina(rom)
    arranca(m, nivel)
    teclas, fase = [], -1
    if sigue:                                                          # desde lo ultimo guardado, que se vuelve a jugar
        p = lee(ruta)
        teclas = p["teclas"]
        juega(m, p)
    n = m.cuadro
    while True:
        if m.mem[M.FASE] != fase:
            fase = m.mem[M.FASE]
            print("fase %2d cuadro %6d puntos %7d vidas %d barrera %2d casilla %2d arma %02X" % (
                fase + 1, m.cuadro, m.puntos(), m.mem[M.VIDAS], m.mem[M.BARRERA], m.mem[M.CASILLA], m.mem[M.ARMA]), flush=True)
            guarda(ruta, nivel, teclas, {"acaba": "a medias"})
            guarda("%s.fase%02d" % (ruta, fase + 1), nivel, teclas, {"acaba": "a medias"})
        if m.mem[M.TIPO] == 1:
            e = m.guarda_corto()
            v0 = (m.mem[M.VIDAS], m.mem[M.BARRERA], m.puntos(), malos(m))
            mejor = None
            m.rapido.value = 1
            fuerte = 0 < m.mem[M.BOCAS] < 255
            for d in range(9):
                if fuerte or m.mem[M.BARRERA] < 8:                     # apurado: mas planes y mas largos
                    planes = ((0, 28), (d, 28), ((d + 1) % 8 + 1, 28), ((d + 3) % 8 + 1, 28), ((d + 5) % 8 + 1, 28))
                else:
                    planes = ((0, 20), (d, 20)) if d else ((0, 20), (1, 12), (5, 12))
                for d2, n2 in planes:
                    m.dir(d, True)
                    r = m.vueltas(paso + 2, *FINALES)
                    if r == M.BUCLE:
                        m.dir(d2, True)
                        r = m.vueltas(n2, *FINALES)
                    v = valor(m, r, v0) + rnd.random() * 0.5
                    if mejor is None or v > mejor[0]:
                        mejor = (v, d)
                    m.recupera_corto(e)
            m.rapido.value = 0
            d, k = mejor[1], paso
        else:
            d, k = 0, 8
        m.dir(d, True)
        r = m.vueltas(k, *FINALES)
        if teclas and teclas[-1][:2] == [d, 1]:
            teclas[-1][2] += k
        else:
            teclas.append([d, 1, k])
        if m.cuadro - n > 15000:
            n = m.cuadro
            print("   sigue: cuadro %d puntos %d bocas %d" % (n, m.puntos(), m.mem[M.BOCAS]), flush=True)
        if r in FINALES:
            res = {"acaba": {M.FINAL: "final", M.FIN: "game over", M.MENU: "menu"}[r], "fase": m.mem[M.FASE] + 1, "puntos": m.puntos(), "vidas": m.mem[M.VIDAS], "cuadro": m.cuadro}
            print(res)
            guarda(ruta, nivel, teclas, res)
            return res


def guarda(ruta, nivel, teclas, res):
    with open(ruta, "w", encoding="utf-8", newline="\n") as f:
        json.dump({"nivel": nivel, "resultado": res, "teclas": teclas}, f)


def lee(ruta):
    with open(ruta if os.path.exists(ruta) else os.path.join(PARTIDAS, ruta), encoding="utf-8") as f:
        return json.load(f)


def juega(m, partida, cada=None):
    """Juega lo apuntado en una maquina recien encendida. cada(m, vuelta) se llama en cada vuelta. Devuelve donde ha acabado."""
    n, r = 0, None
    for d, b, k in partida["teclas"]:
        m.dir(d, bool(b))
        if cada is None:
            r = m.vueltas(k, *FINALES)
        else:
            for _ in range(k):
                r = m.vueltas(1, *FINALES)
                n += 1
                if r != M.BUCLE or cada(m, n) is False:
                    return r
        if r != M.BUCLE:
            return r
    return r


def repite(ruta, rom=None):
    p = lee(ruta)
    m = M.Maquina(rom)
    arranca(m, p["nivel"])
    r = juega(m, p)
    return m, {"acaba": {M.FINAL: "final", M.FIN: "game over", M.MENU: "menu"}.get(r, "a medias"), "fase": m.mem[M.FASE] + 1, "puntos": m.puntos(), "vidas": m.mem[M.VIDAS], "cuadro": m.cuadro}


if __name__ == "__main__":
    if sys.argv[1] == "busca":
        busca(sys.argv[2], int(sys.argv[3]) if len(sys.argv) > 3 else 1, "hard" if "hard" in sys.argv else "easy", sigue="sigue" in sys.argv)
    else:
        rom = open(sys.argv[3], "rb").read() if len(sys.argv) > 3 else None
        print(repite(sys.argv[2], rom)[1], lee(sys.argv[2])["resultado"])
