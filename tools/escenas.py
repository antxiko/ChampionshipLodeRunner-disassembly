#!/usr/bin/env python3
"""Los GIF y las pantallas de la web: el cartucho ejecutado, con el estado puesto en la memoria para llegar antes a cada escena.
Uso: escenas.py CARPETA_GIF CARPETA_IMAGENES [nombre...]"""
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import pruebas as Q  # noqa: E402
from maquina import CUADRO, CUADRO_MENU, ESPERA_MANDO, NIVEL, ORO, VUELTA, imagen  # noqa: E402

M = Q.M
MS = 1000 / 59.92                                                      # el cuadro del MSX japones


def pantalla(ruta):
    imagen(M.indices()).resize((512, 384), 0).save(ruta)


class Graba:
    def __init__(self, nombre, recorte=None, esc=2, cada=5, sprites=True):
        self.n, self.r, self.e, self.c, self.s, self.t = nombre, recorte, esc, cada, sprites, []

    def foto(self):
        im = imagen(M.indices(self.s))
        if self.r:
            im = im.crop(self.r)
        im = im.resize((im.width * self.e, im.height * self.e), 0)
        if self.t and self.t[-1][1].tobytes() == im.tobytes():
            return
        self.t.append((M.cuadro, im))

    def cuadros(self, n, *finales):
        """n cuadros, una foto cada `cada`. Si pasa por una de `finales`, lo devuelve."""
        fin = M.cuadro + n
        while M.cuadro < fin:
            self.foto()
            q = M.hasta(*finales, tope=self.c) if finales else M.cuadros(self.c)
            if q is not None:
                return q
        return None

    def pulsa(self, n, *t):
        M.pulsa(*t)
        q = self.cuadros(n)
        M.pulsa()
        return q

    def guarda(self, carpeta, pausa=60):
        fin = M.cuadro + pausa
        cs = [round(t * MS / 10) for t, _ in self.t] + [round(fin * MS / 10)]
        d = [max(2, b - a) * 10 for a, b in zip(cs, cs[1:])]
        ims = [i for _, i in self.t]
        ims[0].save(os.path.join(carpeta, self.n + ".gif"), save_all=True, append_images=ims[1:], duration=d, loop=0, optimize=False, disposal=1)
        print(self.n, len(ims), "fotos", sum(d) / 1000, "s", os.path.getsize(os.path.join(carpeta, self.n + ".gif")) // 1024, "KB", flush=True)


ZONA = (56, 100, 216, 160)                                             # el suelo del nivel 1


def suelo(col, fila=14, **k):
    m = Q.en_marcha(1)
    m.quita_guardias(*k.get("deja", ()))
    m.pon_corredor(col, fila)
    m.pasos(2)
    return m


def clave(c, d):
    M.recupera(Q.E0)
    M.a_la_clave()
    g = Graba("clave", cada=3)
    g.cuadros(30)
    for x in "COMPILE":
        g.pulsa(4, x)
        g.cuadros(18)
    g.pulsa(6, "espacio")
    g.cuadros(260, ESPERA_MANDO)
    g.cuadros(60)
    g.guarda(c)


def espiral(c, d):
    Q.nuevo(2, espera=False)
    g = Graba("espiral", cada=2)
    M.hasta(0x533C)
    g.cuadros(400, ESPERA_MANDO)
    g.cuadros(40)
    M.pulsa("espacio")
    M.hasta(VUELTA)
    M.pulsa()
    M.mem[0xE8A9] = 1
    M.hasta(0x538A)
    g.cuadros(400, 0x4130)
    g.guarda(c, 20)


def demo(c, d):
    M.recupera(Q.E0)
    M.hasta(0x563A)
    g = Graba("demostracion", cada=6)
    g.cuadros(6000, 0x40D9)
    g.cuadros(120)
    g.guarda(c)


def corre(c, d):
    suelo(10)
    g = Graba("corre", ZONA, 3)
    g.pulsa(130, "derecha")
    g.pulsa(130, "izquierda")
    g.guarda(c, 5)


def escalera(c, d):
    suelo(2, 12)
    g = Graba("escalera", (8, 60, 72, 160), 3)
    g.pulsa(100, "arriba")
    g.pulsa(100, "abajo")
    g.guarda(c, 5)


def cuerda(c, d):
    suelo(4, 8)
    g = Graba("cuerda", (16, 60, 144, 120), 3)
    g.pulsa(200, "derecha")
    g.pulsa(70, "izquierda")
    g.cuadros(20)
    g.pulsa(6, "abajo")
    g.cuadros(110)
    g.guarda(c)


def cava(c, d):
    suelo(15)
    g = Graba("cava", ZONA, 3)
    g.cuadros(10)
    g.pulsa(6, "Z")
    g.cuadros(70)
    g.pulsa(6, "X")
    g.cuadros(70)
    M.mem[0xE600] = M.mem[0xE603] = 26                                 # que se cierren antes
    g.cuadros(150)
    g.guarda(c)


def trampa(c, d):
    m = Q.en_marcha(22)
    m.quita_guardias()
    x, y = 22, 5                                                       # un ladrillo trampa con sitio para llegar andando y aire debajo
    assert m.casilla(x, y) == 1
    m.pon_corredor(x - 2, y - 1)
    m.pasos(1)
    g = Graba("trampa", (max(0, 8 * x - 60), max(0, 10 * y - 40), max(0, 8 * x - 60) + 128, max(0, 10 * y - 40) + 70), 3)
    g.cuadros(20)
    g.pulsa(50, "derecha")
    g.cuadros(60)
    g.guarda(c)


def atrapa(nombre, aplasta, c):
    m = suelo(12, deja=(0,))
    m.pon_guardia(0, 24, 14, 1)
    m.azar.value = 0x7F                                                # que no suelte el lingote antes
    g = Graba(nombre, (0, 0, 256, 192) if aplasta else ZONA, 2 if aplasta else 3)
    g.pulsa(6, "X")
    g.cuadros(90)
    q = None
    for _ in range(80):
        if m.mem[0xE717] > 1:
            break
        q = g.cuadros(5)
    assert m.mem[0xE717] > 1, q
    if aplasta:
        m.mem[0xE600] = 40
        g.cuadros(230)
        m.azar.value = 5
        g.cuadros(330)
    else:
        g.cuadros(60)
        g.pulsa(150, "derecha")                                        # por encima de su cabeza
        g.cuadros(330)
    m.azar.value = -1
    g.guarda(c)


def atrapado(c, d):
    atrapa("guardia_atrapado", False, c)


def aplastado(c, d):
    atrapa("guardia_aplastado", True, c)


def ultimo_lingote(c, d):
    m = Q.en_marcha(1)
    m.quita_guardias()
    m.pon_corredor(16, 10)                                             # cae sobre el
    a = 0xE400
    for i in range(512):                                               # queda un solo lingote
        if m.mem[a + i] == 7 and i != 13 * 32 + 16:
            m.mem[a + i] = 0
    m.mem[ORO], m.mem[ORO + 1] = 1, 0
    import formatos as F
    casi = [(i % 32, i // 32) for i, t in enumerate(F.nivel(1)) if t == 7 and i != 13 * 32 + 16]
    for x, y in casi:                                                  # y se borran tambien de la pantalla
        for k in range(10):
            yy = 10 * y + k
            for b in (0, 0x2000):
                m.vram[b + (yy // 8) * 256 + 8 * x + yy % 8] = 0
    m.pasos(1)
    return m


def escondidas(c, d):
    m = ultimo_lingote(c, d)
    g = Graba("escaleras_escondidas", cada=5)
    g.cuadros(20)
    g.cuadros(90)
    assert m.w(ORO) == 0xFFFF
    m.pon_corredor(2, 2)                                               # y ahora, arriba del todo
    m.pasos(1)
    M.pulsa("arriba")
    assert g.cuadros(900, 0x421E) is not None
    M.pulsa()
    g.cuadros(60)
    g.guarda(c)
    pantalla(os.path.join(d, "clave_siguiente.png"))


def muere(c, d):
    m = suelo(10, deja=(0,))
    m.pon_guardia(0, 18, 14)
    g = Graba("muere", cada=4)
    g.cuadros(300, 0x43D2)
    g.cuadros(300, ESPERA_MANDO)
    g.guarda(c)


def game_over(c, d):
    m = suelo(10, deja=(0,))
    m.mem[0xE868] = 1
    m.pon_guardia(0, 13, 14)
    m.hasta(0x42E4, tope=600)
    g = Graba("game_over", cada=6)
    g.cuadros(6 * 26)
    g.guarda(c, 6)


def menu(c, d):
    Q.en_marcha(2)
    M.pasos(5)
    Q.al_menu(M)
    M.vueltas(12)
    g = Graba("menu", cada=4)
    g.cuadros(60)
    pantalla(os.path.join(d, "menu.png"))
    for _ in range(4):
        g.pulsa(50, "C")
        g.cuadros(20)
    M.pulsa("esc")
    g.cuadros(60)
    M.pulsa()
    g.cuadros(60)
    g.guarda(c)


def final(c, d):
    m = Q.llega_arriba(60)
    assert m.hasta(0x4258, tope=4000) is not None
    g = Graba("final", cada=4)
    g.cuadros(90)
    pantalla(os.path.join(d, "clave_tpoz.png"))
    M.pulsa("espacio")
    g.cuadros(20)
    M.pulsa()
    g.cuadros(60)
    for x in "RUNNER":
        g.pulsa(4, x)
        g.cuadros(18)
    g.pulsa(6, "espacio")
    g.cuadros(60)
    assert M.hasta(0x42E1, tope=5) is not None
    g.guarda(c, 180)
    pantalla(os.path.join(d, "final.png"))


def titulo(c, d):
    M.recupera(Q.E0)
    M.vueltas(2)
    im = imagen(M.indices())
    im.resize((512, 384), 0).save(os.path.join(d, "titulo.png"))
    im.crop((0, 0, 256, 80)).resize((512, 160), 0).save(os.path.join(d, "logotipo.png"))


ESCENAS = (titulo, clave, espiral, demo, corre, escalera, cuerda, cava, trampa, atrapado, aplastado, escondidas, muere, game_over, menu, final)

if __name__ == "__main__":
    for e in ESCENAS:
        if len(sys.argv) < 4 or e.__name__ in sys.argv[3:]:
            e(sys.argv[1], sys.argv[2])
