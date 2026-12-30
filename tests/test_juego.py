"""El cartucho ejecutado en nuestro emulador (hace falta gcc y una BIOS de MSX): los niveles dibujados desde la ROM y lo que afirma la web."""
import os
import sys
import unittest

RAIZ = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
sys.path.insert(0, os.path.join(RAIZ, "tools"))
import formatos as F  # noqa: E402
import pruebas as Q  # noqa: E402


class LosNiveles(unittest.TestCase):
    def test_los_61_salen_igual_que_en_la_rom(self):
        for n in range(1, 62):
            m = Q.nuevo(n)
            m.vueltas(3)
            v = bytes(c or 1 for c in m.indices(False)[:256 * 160])
            d, a = bytearray(256 * 160), F.nivel(n)
            for i, t in enumerate(a):
                for y, f in enumerate(F.dibujo({1: 2, 6: 0, 8: 0, 9: 0}.get(t, t))):
                    o = (i // 32 * 10 + y) * 256 + i % 32 * 8
                    d[o:o + 8] = bytes(f)
            self.assertEqual(sum(x != y for x, y in zip(v, d)), 0, n)
            g = [(m.mem[0xE81B + 2 * i], m.mem[0xE81A + 2 * i]) for i in range(m.mem[0xE873] // 2)]
            self.assertEqual(g, [(i % 32, i // 32) for i, t in enumerate(a) if t == F.GUARDIA], n)
            self.assertEqual(32 * m.mem[0xE802] + m.mem[0xE803], a.index(F.HEROE), n)


class LoQueDiceLaWeb(unittest.TestCase):
    def test_las_claves(self):
        for n in range(2, 61):
            self.assertEqual(Q.nivel_de_clave(F.clave(n)), n)
        self.assertEqual(Q.nivel_de_clave("TPOZ"), 1)
        self.assertEqual(Q.nivel_de_clave(""), 1)

    def test_el_mando_no_vale_en_la_clave(self):
        self.assertEqual(Q.mando_en_la_clave(), (True, True))

    def test_con_que_se_cava(self):
        self.assertEqual([Q.cava(k) for k in ("Z", "boton1", "X", "boton2")], [[(14, 15)], [(14, 15)], [(16, 15)], [(16, 15)]])

    def test_rendirse_quita_la_vida_siempre(self):
        self.assertEqual(Q.abandona(0), ("muere", 0))
        q, n = Q.abandona(1)
        self.assertEqual(q, "muere")
        self.assertGreater(n, 5)                                       # buscando guardias en el codigo

    def test_cada_color_gasta_dos_bytes_de_pila(self):
        n, colores = Q.pila_del_color(20)
        self.assertEqual(n, 40)
        self.assertEqual(len(set(colores)), 13)

    def test_cavar_en_la_ultima_fila_deja_un_agujero_abierto(self):
        _, _, antes, despues, casilla = Q.cava_en_el_fondo()
        self.assertEqual((antes[1], despues[1], casilla), (2, 0xFF, 0xFF))

    def test_un_lingote_borra_la_cuerda(self):
        self.assertEqual(Q.lingote_borra_cuerda(), (F.CUERDA, F.LINGOTE, 0))

    def test_el_lingote_en_el_aire(self):
        self.assertEqual((Q.lingote_en_el_aire(True), Q.lingote_en_el_aire(False)), (False, True))

    def test_el_final(self):
        self.assertEqual(Q.el_final("ANA"), (61, "TPOZ@@@@", {0x42E1}, b"ANA@@@@@"))

    def test_la_demostracion_acaba_el_nivel(self):
        donde, cuadros, puntos, portada = Q.la_demostracion()
        self.assertEqual((donde, puntos, portada), ("0x40d9", 6500, True))
        self.assertIn(cuadros, range(4900, 5200))

    def test_las_vidas(self):
        self.assertEqual({v: Q.vidas_tras(v) for v in (5, 96, 97, 98, 99)}, {5: 6, 96: 97, 97: 99, 98: 99, 99: 99})


class ElSonido(unittest.TestCase):
    def test_los_seis_efectos_acaban_y_suenan(self):
        import psg_sintesis as ps
        import sonidos as S
        for n, bit, corte in S.PIEZAS:
            c = S.captura(bit, corte)
            self.assertFalse(ps.sonido_mudo(c), n)


if __name__ == "__main__":
    unittest.main()
