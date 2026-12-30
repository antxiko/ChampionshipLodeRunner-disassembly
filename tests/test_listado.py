"""Lo que dice el listado, comprobado contra la ROM. Sin numpy ni PIL ni emulador."""
import os
import re
import sys
import unittest

RAIZ = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
sys.path.insert(0, os.path.join(RAIZ, "tools"))
import formatos as F  # noqa: E402

with open(os.path.join(RAIZ, "src", "champloderunner.asm"), encoding="utf-8") as _f:
    ASM = _f.read()


class LosNiveles(unittest.TestCase):
    def test_son_61_y_llenan_la_rom(self):
        self.assertEqual(0x8200 + 256 * 62, 0xC000)
        self.assertEqual(F.ROM[-256:], F.B(0xBF00, 256))

    def test_cada_uno_lleva_un_corredor_y_de_uno_a_cinco_guardias(self):
        for n in range(1, 62):
            c = F.cuenta(n)
            self.assertEqual(c[F.HEROE], 1, n)
            self.assertIn(c[F.GUARDIA], range(1, 6), n)
            self.assertGreaterEqual(c[F.LINGOTE], 1, n)
            self.assertLessEqual(max(c), 9, n)

    def test_las_dos_columnas_de_cada_lado_van_vacias(self):
        for n in range(1, 62):
            m = F.nivel(n)
            for f in range(16):
                self.assertEqual([m[32 * f + c] for c in (0, 1, 30, 31)], [0] * 4, (n, f))

    def test_un_lingote_en_el_25_y_el_42(self):
        self.assertEqual([n for n in range(1, 62) if F.cuenta(n)[F.LINGOTE] == 1], [25, 42])
        self.assertEqual(max(range(1, 62), key=lambda n: F.cuenta(n).get(F.TRAMPA, 0)), 25)
        self.assertEqual(F.cuenta(25)[F.TRAMPA], 73)

    def test_ninguna_primera_fila_libre_pasa_de_26_columnas(self):
        mas = 0
        for n in range(1, 62):
            m = F.nivel(n)
            libres = next(k for k in (m[32 * f + 2:32 * f + 30].count(0) for f in range(1, 16)) if k)
            mas = max(mas, libres)
        self.assertEqual(mas, 26)


class LasClaves(unittest.TestCase):
    def test_sesenta_de_ocho_letras(self):
        for n in range(2, 62):
            self.assertRegex(F.clave(n), r"^[@A-Z]{8}$")
            self.assertEqual(F.b(0x5AB8 + 9 * (n - 2) + 8), 0xFF)
        self.assertEqual(len({F.clave(n) for n in range(2, 62)}), 60)

    def test_las_que_cita_la_web(self):
        self.assertEqual({n: F.clave(n) for n in (20, 37, 42, 59, 60, 61)},
                         {20: "MNIITANI", 37: "COMPILE@", 42: "COLLYBIA", 59: "AGARICUS", 60: "SEFMECSI", 61: "TPOZ@@@@"})

    def test_busca_en_59(self):
        self.assertEqual(F.B(0x593F, 2), b"\xFE\x3B")                  # cp 3B: 59


class LosDatos(unittest.TestCase):
    def test_la_demostracion_son_117_mandos(self):
        self.assertEqual(len(F.DEMO_MANDOS), 117)
        self.assertEqual(F.B(0x5796, 2), b"\0\0")

    def test_el_mando_se_borra_en_la_clave(self):
        self.assertEqual(F.B(0x5CD4, 2), b"\x0E\xFF")                  # ld c,FF
        self.assertEqual(F.B(0x5CE2, 1), b"\xB1")                      # or c

    def test_el_final_es_un_salto_a_si_mismo(self):
        self.assertEqual(F.B(0x42E1, 3), b"\xC3\xE1\x42")

    def test_el_menu_dice_ocho_teclas_y_hay_seis(self):
        self.assertEqual(F.B(0x6970, 2), b"\x3E\x08")
        self.assertEqual((0x6AA3 - 0x6A8B) // 4, 6)

    def test_quien_firma(self):
        for t in (b"SONY", b"ASCII", b"HAL "):
            self.assertNotIn(t, F.ROM)
        self.assertEqual(F.ROM.count(b"COMPILE"), 1)
        self.assertIn(b"DOUG_SMITH_1983_1985", F.ROM)
        self.assertIn(b"NISHIMOTO", F.B(0x7128, 55))

    def test_el_trozo_ajeno_se_corta_en_el_nivel_1(self):
        self.assertEqual(0x8300 - 0x8217, 233)
        self.assertEqual(F.B(0x82FE, 2), b"\xDD\x7E")                  # ld a,(ix+...), sin el desplazamiento
        for a in (0x4557, 0x456B, 0x492B, 0x4BD5, 0x7134):             # aqui no empieza ninguna rutina en esas direcciones
            self.assertNotRegex(ASM, r"(?m)^[a-z_]\w*:[^\n]*\n(?:[^\n]*\n){0,1}[^\n]*;%04x\b" % a)


class ElCodigoQueNadieLlama(unittest.TestCase):
    SUELTAS = (0x50E9, 0x58F4, 0x6DF4, 0x6E00, 0x6E0F, 0x6E8B, 0x6F57, 0x6F66, 0x6F72, 0x6FFD, 0x7003, 0x7028, 0x7057)
    # 6DF4 la llaman 6E0F y 6E25, que tampoco llama nadie; "E9 50" en 62F6 es un jp (hl) y el principio de la tabla que va detras
    SE_VEN_EN = {0x6DF4: [0x6E16, 0x6E2C], 0x6E8B: [0x6E92], 0x50E9: [0x62F6]}

    def test_ningun_salto_ni_tabla_va_a_ellas(self):
        fin = 0x70C8 - 0x4000                                          # los dibujos y los niveles no llevan direcciones
        for a in self.SUELTAS:
            p = bytes([a & 255, a >> 8])
            n = [0x4000 + i for i in range(fin) if F.ROM[i:i + 2] == p]
            self.assertEqual(n, self.SE_VEN_EN.get(a, []), (hex(a), [hex(x) for x in n]))
            for i in range(fin):                                       # ni con un jr
                if F.ROM[i] in (0x18, 0x20, 0x28, 0x30, 0x38, 0x10):
                    d = F.ROM[i + 1]
                    if 0x4000 + i + 2 + (d - 256 if d > 127 else d) == a:
                        propio = 0 < 0x4000 + i - a < 16               # el bucle de la propia rutina
                        self.assertTrue(propio or not re.search(r"(?m)^\t(?:jr|djnz) [^\n]*;%04x\b" % (0x4000 + i), ASM), (hex(a), hex(0x4000 + i)))


class LosComentarios(unittest.TestCase):
    def test_al_menos_el_40_por_ciento(self):
        ins = com = 0
        for ln in ASM.splitlines():
            m = re.match(r"^\t(?!def)[^;]+;([0-9a-f]{4})(.*)$", ln)
            if m:
                ins += 1
                com += ";" in m.group(2)
        self.assertGreater(com / ins, 0.40)

    def test_ninguna_rutina_llamada_sin_nombre(self):
        self.assertNotRegex(ASM, r"(?m)^\tcall (?:[a-z]+,)?L_[0-9A-F]{4}")


if __name__ == "__main__":
    unittest.main()
