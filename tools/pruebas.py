#!/usr/bin/env python3
"""Las afirmaciones de la web que no son dibujos, comprobadas en el cartucho ejecutado. Cada una sale del listado; aqui se fuerza el estado y se mira.

    python tools/pruebas.py      las corre todas y dice que ha pasado
"""
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import formatos as F  # noqa: E402
from maquina import EMPIEZA_NIVEL, NIVEL, ORO, PIDE_CLAVE, VIDAS, VUELTA, Maquina  # noqa: E402

M = Maquina()
M.enciende()
E0 = M.guarda()


def nuevo(nivel=None, clave="", espera=True):
    M.recupera(E0)
    M.empieza(nivel, clave, espera)
    return M


def en_marcha(nivel):
    """El nivel ya empezado, con las teclas quietas."""
    m = nuevo(nivel)
    m.pulsa("espacio")
    assert m.hasta(VUELTA) is not None
    m.pulsa()
    return m


def al_menu(m):
    """ESC, apretada y soltada, hasta el menu."""
    m.pulsa("esc")
    assert m.hasta(0x6919) is not None
    m.pulsa()
    assert m.hasta(0x6967) is not None


def nivel_de_clave(clave):
    """El nivel que abre esa clave, escrita con las teclas."""
    return nuevo(clave=clave.replace("@", ""), espera=False).mem[NIVEL]


def mando_en_la_clave():
    """(sigue esperando con los dos botones del mando apretados, y sale con el espacio)"""
    M.recupera(E0)
    M.a_la_clave()
    M.mando("boton1", "boton2")
    con_mando = M.hasta(0x5800, tope=120) is None
    M.mando()
    M.pulsa("espacio")
    con_tecla = M.hasta(0x5800, tope=120) is not None
    return con_mando, con_tecla


def cava(como):
    """La casilla que se abre en el nivel 1 con ese boton o esa tecla."""
    m = en_marcha(1)
    m.quita_guardias()
    m.pon_corredor(15, 14)
    if como.startswith("boton"):
        m.mando(como)
    else:
        m.pulsa(como)
    m.pasos(3)
    m.mando()
    m.pulsa()
    m.pasos(12)
    return [(c, f) for f in range(16) for c in range(32) if m.casilla(c, f) == 0xFF]


def abandona(lingotes):
    """Nivel 8, con cinco guardias: ESC y A. `lingotes`: cada guardia lleva uno o no. Devuelve si muere y cuantas veces ha mirado un guardia que no lo es."""
    m = en_marcha(8)
    m.pasos(4)
    for i in range(5):
        m.mem[0xE726 + i] = int(lingotes)
    m.pasos(2)
    al_menu(m)
    m.vueltas(10)
    m.pulsa("A")
    assert m.hasta(0x4399) is not None
    m.pulsa()
    n = 0
    while True:
        r = m.hasta(0x43D5, VUELTA, 0x437F, tope=2000)
        if r != 0x437F:
            return {0x43D5: "muere", VUELTA: "sigue"}[r], n
        n += 1


def pila_del_color(veces):
    """Lo que baja la pila al pulsar C tantas veces en el menu de ESC."""
    m = en_marcha(1)
    al_menu(m)
    m.vueltas(10)
    m.hasta(0x6967)
    sp, colores = m.z.sp, [m.mem[0xE947]]
    for _ in range(veces):
        m.pulsa("C")
        assert m.hasta(0x6AA9) is not None
        m.hasta(0x6AD9, 0x7073)
        m.pulsa()
        assert m.hasta(0x6967) is not None
        colores.append(m.mem[0xE947])
    return sp - m.z.sp, colores


def cava_en_el_fondo():
    """Un agujero abierto en la fila 2 y el corredor cavando en la fila 15 del nivel 22: el "ladrillo" de debajo es la lista de agujeros.
    Devuelve la ficha del primer agujero, antes y despues, y cuantas vueltas despues sigue abierto."""
    n, col = next((n, c) for n in range(1, 61) for c in (3, 6, 9, 12, 15, 18, 21, 24) if F.nivel(n)[480 + c] == F.nivel(n)[481 + c] == 0)
    m = en_marcha(n)
    m.quita_guardias()
    i = col // 3                                                       # la ficha cuya fila cae en la columna de al lado: 3 * i + 1 = col + 1
    m.pon_corredor(col, 15)
    for k, v in enumerate((100, 2, 5)):
        m.mem[0xE600 + 3 * i + k] = v
    m.mem[0xE400 + 2 * 32 + 5] = 0xFF
    antes = bytes(m.mem[0xE600 + 3 * i:0xE603 + 3 * i])
    m.pulsa("X")
    m.pasos(3)
    m.pulsa()
    m.pasos(9)
    despues = bytes(m.mem[0xE600 + 3 * i:0xE603 + 3 * i])
    m.pasos(300)
    return n, col, antes, despues, m.casilla(5, 2)


def lingote_borra_cuerda():
    """Un guardia con un lingote cae al agujero que hay debajo de una cuerda."""
    m = en_marcha(1)
    m.quita_guardias(0)
    col, fila = 15, 12
    a = 0xE400 + 32 * fila + col
    m.mem[a], m.mem[a + 32], m.mem[a + 64] = 4, 0xFF, 2
    for d in (-1, 1):
        m.mem[a + 32 + d] = 2
    m.pon_guardia(0, col, fila, 1)
    m.pon_corredor(3, 6)
    antes = m.casilla(col, fila)
    m.mem[0xE833] = 0x38
    # bajando: la orden 4, con la cuerda ya por encima del centro
    m.mem[0xE810] += 2
    m.mem[0xE711] = 4
    m.pasos(14)
    return antes, m.casilla(col, fila), m.mem[0xE726]


def llega_arriba(nivel):
    """El nivel dado por hecho: sin lingotes, las escaleras ya fuera y el corredor en la fila 0."""
    m = en_marcha(nivel)
    m.quita_guardias()
    m.pon_corredor(2, 0)
    m.mem[ORO] = m.mem[ORO + 1] = 0xFF
    return m


def el_final(nombre="ANA"):
    """Del nivel 60 al ultimo salto. Devuelve la clave que ensenia y la direccion en la que se queda."""
    m = llega_arriba(60)
    assert m.hasta(0x4258, tope=4000) is not None
    n = m.mem[NIVEL]
    m.vueltas(5, cual=0x4258)
    m.pulsa("espacio")
    assert m.hasta(0x5846, tope=400) is not None
    m.pulsa()
    assert m.hasta(0x42C2) is not None
    m.vueltas(20)
    m.escribe(nombre)
    m.pulsa("espacio")
    assert m.hasta(0x42E1) is not None
    m.pulsa()
    quieto = {m.hasta(0x42E1, tope=2) for _ in range(300)}
    return n, F.clave(n), quieto, bytes(m.mem[0xE9E0:0xE9E8])


def la_demostracion():
    """(vueltas que dura, lingotes al llegar arriba, puntos al acabar, y si vuelve a la portada)"""
    M.recupera(E0)
    assert M.hasta(0x563A) is not None
    t = M.cuadro
    r = M.hasta(0x40D9, 0x4107, 0x4399, tope=20000)
    c = M.cuadro - t
    M.hasta(0x40F2, tope=4000)
    p = M.puntos()
    return hex(r or 0), c, p, M.hasta(0x40B5, tope=4000) is not None


def lingote_en_el_aire(de_lado):
    """El lingote de la columna 16, fila 13 del nivel 1, que no tiene suelo debajo: entrando de lado y cayendo desde arriba. Si lo coge."""
    m = en_marcha(1)
    m.quita_guardias()
    m.pon_corredor(*((17, 13) if de_lado else (16, 10)))
    m.pasos(1)
    if de_lado:
        m.pulsa("izquierda")
    m.pasos(25)
    m.pulsa()
    return m.casilla(16, 13) == 0


def vidas_tras(v):
    m = llega_arriba(1)
    m.mem[VIDAS] = v
    assert m.hasta(0x41F2, tope=100) is not None
    return m.mem[VIDAS]


if __name__ == "__main__":
    print("claves:", [n for n in range(2, 62) if nivel_de_clave(F.clave(n)) != n], "TPOZ abre el", nivel_de_clave("TPOZ"), "| sin clave", nivel_de_clave(""), "| COMPILE", nivel_de_clave("COMPILE"))
    print("mando en la clave (espera, con tecla sale):", mando_en_la_clave())
    print("cava:", {k: cava(k) for k in ("boton1", "boton2", "Z", "X")})
    print("abandona sin lingotes:", abandona(0), "con lingotes:", abandona(1))
    print("pila:", pila_del_color(20))
    print("cava en el fondo:", cava_en_el_fondo())
    print("lingote sobre cuerda:", lingote_borra_cuerda())
    print("final:", el_final())
    print("demostracion:", la_demostracion())
    print("lingote en el aire, de lado y cayendo:", lingote_en_el_aire(True), lingote_en_el_aire(False))
    print("vidas:", {v: vidas_tras(v) for v in (5, 96, 97, 98, 99)})
