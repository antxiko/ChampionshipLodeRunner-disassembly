#!/usr/bin/env python3
"""EL CONTENIDO de la web de este juego: lo unico que es de este juego. Las cifras las comprueba tests/test_web.py."""

NOMBRE = 'Championship Lode Runner'
EDITOR = 'Compile'
ANIO = 1985
REPOSITORIO = 'https://github.com/antxiko/ChampionshipLodeRunner-disassembly'
SHA1 = '650381b96f36e74a4eaf5ae3f924f6f8deac7100'
TAM = 32768
CODIGO = 11086
DATOS = 21682
RUTINAS = 677
INSTRUCCIONES = 5673
COMENTARIOS = 2340


def densidad(idioma):
    """El porcentaje comentado, con la coma o el punto de cada idioma."""
    d = "%.1f" % (100.0 * COMENTARIOS / INSTRUCCIONES)
    return d.replace(".", ",") if idioma == "es" else d


PIE_LEGAL = {'es': '<em>Championship Lode Runner</em> es un juego de Doug Smith y Broderbund en su versi&oacute;n de 1985 para MSX. Todos '
       'los derechos sobre el juego siguen siendo de sus titulares. Este trabajo es de preservaci&oacute;n, estudio y '
       'documentaci&oacute;n, y la imagen del original no se distribuye.',
 'en': '<em>Championship Lode Runner</em> is a Doug Smith and Broderbund (1985 version) game for the MSX. All rights in the game '
       'remain with their holders. This is preservation, study and documentation work, and the image of the original is not '
       'distributed.'}

PORTADA = {'es': {'titulo': 'Championship Lode Runner - desensamblado comentado',
        'claim': 'Coge todo el oro, cava agujeros para los guardias y sal por arriba. Aqu&iacute; est&aacute;n <b>los 61 niveles '
                 'enteros</b>, con las trampas y las escaleras escondidas a la vista, y <b>las 59 claves</b> que los abren. Y lo '
                 'que nadie ve jugando: <b>un nivel que solo sale en la demostraci&oacute;n</b>, una &uacute;ltima clave que no '
                 'abre nada y <b>un trozo del c&oacute;digo de otro juego</b> olvidado en el cartucho.',
        'ficha': ['<b>Doug Smith</b>, bajo licencia de <b>Broderbund</b>',
                  'versi&oacute;n para MSX, <b>1985</b>',
                  '<b>32 KB</b>',
                  '<b>MSX</b>',
                  'Volcado <b>650381b9...</b>'],
        'aviso': '<b>Aqu&iacute; no hay capturas de otro emulador.</b> Cada imagen sale de <b>leer la ROM</b> o de '
                 '<b>ejecutarla</b> en un emulador nuestro.'},
 'en': {'titulo': 'Championship Lode Runner - commented disassembly',
        'claim': 'Take all the gold, dig holes for the guards and leave through the top. Here are <b>the 61 whole levels</b>, '
                 'with their traps and hidden ladders in plain sight, and <b>the 59 passwords</b> that open them. And what you '
                 'never see while playing: <b>a level that only appears in the demo</b>, a last password that opens nothing and '
                 "<b>a piece of another game's code</b> left behind in the cartridge.",
        'ficha': ['<b>Doug Smith</b>, licensed from <b>Broderbund</b>',
                  'MSX version, <b>1985</b>',
                  '<b>32 KB</b>',
                  '<b>MSX</b>',
                  'Dump <b>650381b9...</b>'],
        'aviso': '<b>There are no screenshots from another emulator here.</b> Every picture comes from <b>reading the ROM</b> or '
                 '<b>running it</b> on an emulator of ours.'}}

PAGINAS = [[('THE-GAME.html',
   'EL-JUEGO.html',
   'The game',
   'El juego',
   'how it is played, the controls and the points',
   'c&oacute;mo se juega, los mandos y los puntos'),
  ('THE-LEVELS.html',
   'LOS-NIVELES.html',
   'The levels',
   'Los niveles',
   'all 61, whole, with what they hide and their passwords',
   'los 61, enteros, con lo que esconden y sus claves'),
  ('THE-GUARDS.html',
   'LOS-GUARDIAS.html',
   'The guards',
   'Los guardias',
   'how they decide where to go, and what happens in a hole',
   'c&oacute;mo deciden a d&oacute;nde ir, y qu&eacute; pasa en un agujero'),
  ('THE-PICTURES.html',
   'LOS-DIBUJOS.html',
   'The pictures',
   'Los dibujos',
   'the figures, the tiles, the colours and the screens',
   'las figuras, las piezas, los colores y las pantallas'),
  ('THE-SOUND.html', 'EL-SONIDO.html', 'The sound', 'El sonido', 'its six effects, in MP3', 'sus seis efectos, en MP3'),
  ('THE-TEXTS.html',
   'LOS-TEXTOS.html',
   'The texts',
   'Los textos',
   'everything it says, translated',
   'todo lo que dice, traducido')],
 [('SECRETS-AND-BUGS.html',
   'SECRETOS-Y-FALLOS.html',
   'Secrets and bugs',
   'Secretos y fallos',
   'the ending, what was left inside, the bugs and the dumps',
   'el final, lo que se qued&oacute; dentro, los fallos y los volcados')],
 [('UNDER-THE-HOOD.html',
   'POR-DENTRO.html',
   'Under the hood',
   'Por dentro',
   'rebuilding the ROM, a level in 256 bytes and the memory',
   'rehacer la ROM, un nivel en 256 bytes y la memoria')]]

VIEJAS = {}

LOGOTIPO = 'logotipo.png'
