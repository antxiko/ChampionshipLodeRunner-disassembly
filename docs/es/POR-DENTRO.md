# Por dentro

## Rehacer la ROM

La imagen no se distribuye. Con la tuya en la raíz como `champloderunner.rom` (32.768 bytes, sha1 `650381b96f36e74a4eaf5ae3f924f6f8deac7100`):

    make comprueba    # el sha256 del volcado
    make              # trazado, listado, reensamblado byte a byte y comprobaciones
    make test         # las pruebas (las del juego necesitan gcc y una BIOS de MSX)
    make web          # las páginas, con Jekyll

## Las cifras

| | |
|---|---|
| bytes del cartucho | 32.768 |
| de ellos, código | 11.086 |
| y datos, con nombre | 21.682 |
| bytes sin identificar | 0 |
| instrucciones | 5.673 |
| instrucciones comentadas | 2.340 (41,2 %) |
| rutinas y etiquetas | 677 |

De esos comentarios, 1.363 están escritos a mano. Los demás salen de una tabla con el nombre de cada variable, de cada casilla y de cada rutina de la BIOS.

## Un nivel en 256 bytes

Cada nivel son 16 filas de 32 casillas, **dos casillas por byte**, primero la mitad baja. No hay compresión: el nivel *n* está en 0x8200 + *n* x 256 (`desempaqueta`, 0x702E). Los 61 ocupan 15.616 bytes, casi la mitad del cartucho.

| Valor | Casilla |
|---|---|
| 0 | aire |
| 1 | ladrillo trampa |
| 2 | ladrillo |
| 3 | piedra |
| 4 | cuerda |
| 5 | escalera |
| 6 | escalera escondida |
| 7 | lingote |
| 8 | guardia |
| 9 | corredor |

En el mapa de trabajo hay un valor más, 255: un agujero abierto.

## Piezas de 10 puntos de alto

La pantalla del MSX va en piezas de 8 x 8. Aquí las 768 van numeradas en orden, así que la pantalla funciona como un dibujo, y `loseta` (0x50CB) reparte los diez puntos de cada pieza entre dos filas (`pinta_mitad`, 0x4FFC). Así caben 16 filas de nivel y tres de marcador.

La espiral aprovecha lo mismo: el nivel **ya está dibujado entero**, pero todas las piezas apuntan a una vacía, y `abre_espiral` (0x533C) las va poniendo en su sitio.

## Un movimiento

`vuelta_juego` (0x418A) hace siempre lo mismo:

1. `gravedad` (0x477B): ¿se cae el corredor? Si cae, baja dos puntos y no lee los mandos.
2. `lee_mandos` (0x4D89) y `mueve_corredor` (0x4535).
3. `mueve_guardias` (0x5D71), tres o dos según el turno.
4. `cierra_agujeros` (0x4B69).
5. `mira_muerte` (0x434B).

Luego espera a la interrupción. La velocidad del menú son los cuadros que tarda cada vuelta: E861 y uno más.

## Seis sprites donde caben cuatro

El MSX solo pinta cuatro sprites en cada línea. `sprites` (0x4452) empieza cada cuadro por uno distinto, así que cuando hay más de cuatro parpadean todos un poco en vez de faltar siempre los mismos.

## El azar

Es el registro R del Z80, que cambia con cada instrucción. Decide en qué columna vuelve un guardia (`columna_libre`, 0x5423), si coge un lingote (`guardia_coge`, 0x5EE5) y si lo suelta (`suelta_lingote`, 0x6310).

## La demostración

Es una lista de 117 mandos con las vueltas que dura cada uno (`demo_mando`, 0x5685). No es una grabación de lo que pasa en la pantalla: la partida se juega de verdad.

## La memoria

| Zona | Qué hay |
|---|---|
| 0xE000 | las escaleras escondidas, fila y columna |
| 0xE400 | el mapa |
| 0xE600 | los agujeros abiertos: 27 sitios de tres bytes |
| 0xE700 | el guardia que se está moviendo |
| 0xE800 | el corredor |
| 0xE810 | los cinco guardias |
| 0xE861 | la velocidad |
| 0xE862 | los puntos |
| 0xE866, 0xE868 | el nivel y las vidas |
| 0xE8A3 | el sonido pedido |
| 0xE941 | los lingotes que quedan |
| 0xE9E0 | la clave o el nombre |

La pila empieza en 0xF000. El juego cuelga su rutina de cada cuadro en H.KEYI (0xFD9A) y no deja volver a la BIOS: saca él mismo los registros.
