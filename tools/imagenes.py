#!/usr/bin/env python3
"""Los dibujos de la web que salen directamente de la ROM: los 61 niveles, el mosaico, las losetas y los moviles.
Uso: imagenes.py CARPETA"""
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import formatos as F  # noqa: E402
import vdp  # noqa: E402
from PIL import Image  # noqa: E402

P = vdp.PALETA
FONDO = (40, 40, 52)
VISTA = {F.TRAMPA: F.LADRILLO, F.OCULTA: F.VACIO, F.GUARDIA: F.VACIO, F.HEROE: F.VACIO}


def pega(px, x, y, d, color=None):
    for j, f in enumerate(d):
        for i, c in enumerate(f):
            if color is None:
                px[x + i, y + j] = P[c]
            elif c:
                px[x + i, y + j] = color


def nivel(n, secretos=False):
    """El nivel como sale en la pantalla, 256 x 160. Con `secretos`, las trampas y las escaleras escondidas a la vista."""
    im = Image.new("RGB", (256, 160))
    px = im.load()
    a = F.nivel(n)
    for i, t in enumerate(a):
        x, y = i % 32 * 8, i // 32 * 10
        pega(px, x, y, F.dibujo(VISTA.get(t, t)))
        if secretos and t == F.TRAMPA:
            for k in range(8):
                px[x + k, y + 1 + k] = px[x + 7 - k, y + 1 + k] = P[11]
        if secretos and t == F.OCULTA:
            for j, f in enumerate(F.dibujo(F.ESCALERA)):
                for k, c in enumerate(f):
                    if c == 15:
                        px[x + k, y + j] = P[3]
    for i, t in enumerate(a):                                          # los sprites van una linea mas abajo de su Y
        if t in (F.GUARDIA, F.HEROE):
            pega(px, i % 32 * 8, i // 32 * 10, F.objeto(5 if t == F.GUARDIA else 2), P[8] if t == F.GUARDIA else P[15])
    return im


def doble(n):
    """Arriba, como se ve; abajo, lo que esconde."""
    o = Image.new("RGB", (512, 648), FONDO)
    o.paste(nivel(n).resize((512, 320), Image.NEAREST), (0, 0))
    o.paste(nivel(n, True).resize((512, 320), Image.NEAREST), (0, 328))
    return o


def mosaico():
    o = Image.new("RGB", (10 * 260 + 4, 7 * 164 + 4), FONDO)
    for n in range(1, 62):
        o.paste(nivel(n), (4 + (n - 1) % 10 * 260, 4 + (n - 1) // 10 * 164))
    return o


def losetas(cuales, por_fila, esc=4, ladrillo=0x50):
    f = (len(cuales) + por_fila - 1) // por_fila
    o = Image.new("RGB", (por_fila * 10 + 2, f * 12 + 2), FONDO)
    px = o.load()
    for k, n in enumerate(cuales):
        pega(px, 2 + k % por_fila * 10, 2 + k // por_fila * 12, F.dibujo(n, ladrillo))
    return o.resize((o.width * esc, o.height * esc), Image.NEAREST)


def moviles(esc=5):
    o = Image.new("RGB", (10 * 12 + 2, 4 * 13 + 2), FONDO)
    px = o.load()
    for k in range(20):
        for fila, c in ((0, 15), (2, 8)):
            x, y = 2 + k % 10 * 12, 2 + (fila + k // 10) * 13
            for j in range(10):
                for i in range(8):
                    px[x + i, y + j] = (0, 0, 0)
            pega(px, x, y, F.objeto(k), P[c])
    return o.resize((o.width * esc, o.height * esc), Image.NEAREST)


def colores(esc=4):
    """Los ladrillos en los trece colores del menu, del 2 al 14."""
    o = Image.new("RGB", (13 * 20 + 4, 24), FONDO)
    for k in range(13):
        for i in range(2):
            for j in range(2):
                pega(o.load(), 4 + k * 20 + 8 * i, 2 + 10 * j, F.dibujo(F.LADRILLO, 0x20 + 16 * k))
    return o.resize((o.width * esc, o.height * esc), Image.NEAREST)


def texto(filas, esc=2):
    """Filas de losetas."""
    o = Image.new("RGB", (8 * max(map(len, filas)), 10 * len(filas)))
    for j, f in enumerate(filas):
        for i, n in enumerate(f):
            pega(o.load(), 8 * i, 10 * j, F.dibujo(n))
    return o.resize((o.width * esc, o.height * esc), Image.NEAREST)


def main(d):
    os.makedirs(d, exist_ok=True)

    def g(n, im):
        im.convert("P", palette=Image.ADAPTIVE, colors=32).save(os.path.join(d, n + ".png"), optimize=True)
    for n in range(1, 62):
        g("nivel_%02d" % n, doble(n))
        g("nivel_%02d_peq" % n, nivel(n))
    m = mosaico()
    g("niveles", m)
    g("niveles_peq", m.resize((m.width // 2, m.height // 2), Image.BOX))
    g("losetas_nivel", losetas([0, 1, 2, 3, 4, 5, 6, 7, 0x0A, 0x0B, 0x25, 0x26, 0x27, 0x28, 0x29, 0x2A, 0x2B], 17))
    g("letras", losetas(range(0x30, 0x60), 16, 3))
    g("moviles", moviles())
    g("colores", colores())
    g("placa", texto([F.B(0x715F + 10 * k, 10) for k in range(12)], 3))
    letras = [c if 0x2C <= c < 0x5B else 0 for c in F.B(0x7128, 55)]     # tres losetas de adorno que aqui son trozos del titulo, fuera
    g("nishimoto", texto([letras[0:14], letras[29:43], letras[43:55]], 3))


if __name__ == "__main__":
    main(sys.argv[1])
