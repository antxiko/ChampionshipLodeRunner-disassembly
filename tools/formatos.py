#!/usr/bin/env python3
"""Lo que hay en la ROM de Championship Lode Runner, leido con las mismas reglas que el juego. Sin dependencias."""
import os

RAIZ = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
with open(os.path.join(RAIZ, "champloderunner.rom"), "rb") as _f:
    ROM = _f.read()


def b(a):
    return ROM[a - 0x4000]


def W(a):
    return b(a) | b(a + 1) << 8


def B(a, n):
    return ROM[a - 0x4000:a - 0x4000 + n]


REGS = B(0x4035, 8)
VACIO, TRAMPA, LADRILLO, PIEDRA, CUERDA, ESCALERA, OCULTA, LINGOTE, GUARDIA, HEROE = range(10)
DEMO = 61                                                              # 0x40BB: el nivel que juega solo
NIVELES = 60
ANCHO, ALTO = 32, 16


def nivel(n):
    """0x702E: 256 bytes en 0x8200 + n * 256; dos casillas por byte, primero la mitad baja."""
    o = []
    for v in B(0x8200 + 256 * n, 256):
        o += [v & 15, v >> 4]
    return o


def cuenta(n):
    m = nivel(n)
    return {k: m.count(k) for k in range(16) if m.count(k)}


def clave(n):
    """La que abre el nivel n (2 a 61): 0x5AB8 + 9 * (n - 2). El codigo solo busca hasta la 59 (0x593F)."""
    return B(0x5AB8 + 9 * (n - 2), 8).decode("ascii")


def loseta(n, ladrillo=0x50):
    """0x4FFC: diez lineas de puntos y diez de color. Desde la A0 el color es blanco sobre negro; por debajo de la 30, el rojo
    claro (5) se cambia por el que diga 0xE948."""
    col = []
    for c in B(0x7BD7 + 10 * n, 10) if n < 0xA0 else b"\xF0" * 10:
        col.append(ladrillo if n < 0x30 and c & 0xF0 == 0x50 else c)
    return B(0x71D7 + 10 * n, 10), bytes(col)


def dibujo(n, ladrillo=0x50):
    """La loseta en colores del VDP: diez filas de ocho puntos."""
    p, c = loseta(n, ladrillo)
    return [[(q >> 4 if v >> (7 - i) & 1 else q & 15) or 1 for i in range(8)] for v, q in zip(p, c)]


def objeto(i):
    """0x40B2: dibujo i de los moviles, ocho de ancho por diez de alto."""
    return [[v >> (7 - k) & 1 for k in range(8)] for v in B(0x7263 + 10 * i, 10)]


# (mandos, vueltas) de la demostracion: 0x5685
DEMO_MANDOS = []
_a = 0x56AC
while b(_a + 1):
    DEMO_MANDOS.append((b(_a), b(_a + 1)))
    _a += 2


def legible(t):
    """Los textos del cartucho van en sus propias losetas: 2F y 40 son huecos, 5F un espacio."""
    return "".join(chr(c) if 0x21 <= c < 0x5B and c not in (0x2F, 0x40) or c in (0x3A, 0x5C) else " " for c in t)
