# Under the hood

## Rebuilding the ROM

The image is not distributed. With yours in the root as `champloderunner.rom` (32,768 bytes, sha1 `650381b96f36e74a4eaf5ae3f924f6f8deac7100`):

    make comprueba    # the sha256 of the dump
    make              # tracing, listing, byte-for-byte reassembly and checks
    make test         # the tests (the game ones need gcc and an MSX BIOS)
    make web          # the pages, with Jekyll

## The numbers

| | |
|---|---|
| bytes in the cartridge | 32,768 |
| of them, code | 11,086 |
| and data, with a name | 21,682 |
| unidentified bytes | 0 |
| instructions | 5,673 |
| instructions commented | 2,340 (41.2%) |
| routines and labels | 677 |

Of those comments, 1,363 were written by hand. The rest come from a table with the name of each variable, each kind of square and each BIOS routine. The listing and its comments are in Spanish.

## A level in 256 bytes

Each level is 16 rows of 32 squares, **two squares per byte**, the low half first. There is no compression: level *n* is at 0x8200 + *n* x 256 (`desempaqueta`, 0x702E). The 61 of them take up 15,616 bytes, almost half the cartridge.

| Value | Square |
|---|---|
| 0 | air |
| 1 | trap brick |
| 2 | brick |
| 3 | stone |
| 4 | rope |
| 5 | ladder |
| 6 | hidden ladder |
| 7 | gold bar |
| 8 | guard |
| 9 | runner |

The working map has one more value, 255: an open hole.

## Pieces 10 pixels high

The MSX screen is made of 8 x 8 pieces. Here all 768 are numbered in order, so the screen works like a drawing, and `loseta` (0x50CB) shares out the ten lines of each piece between two rows (`pinta_mitad`, 0x4FFC). That way 16 rows of level and three of score fit.

The spiral uses the same thing: the level **is already fully drawn**, but every piece points to an empty one, and `abre_espiral` (0x533C) puts them in place one by one.

## One move

`vuelta_juego` (0x418A) always does the same:

1. `gravedad` (0x477B): is the runner falling? If so, he drops two pixels and the controls are not read.
2. `lee_mandos` (0x4D89) and `mueve_corredor` (0x4535).
3. `mueve_guardias` (0x5D71), three or two of them depending on the turn.
4. `cierra_agujeros` (0x4B69).
5. `mira_muerte` (0x434B).

Then it waits for the interrupt. The speed in the menu is the number of frames each turn takes: E861 plus one.

## Six sprites where four fit

The MSX only draws four sprites on each line. `sprites` (0x4452) starts each frame with a different one, so when there are more than four they all flicker a little instead of the same ones always missing.

## Chance

It is the Z80's R register, which changes with every instruction. It decides which column a guard comes back in (`columna_libre`, 0x5423), whether he takes a gold bar (`guardia_coge`, 0x5EE5) and whether he drops it (`suelta_lingote`, 0x6310).

## The demo

It is a list of 117 controls with how many turns each one lasts (`demo_mando`, 0x5685). It is not a recording of what happens on screen: the game is really being played.

## The memory

| Area | What is there |
|---|---|
| 0xE000 | the hidden ladders, row and column |
| 0xE400 | the map |
| 0xE600 | the open holes: 27 slots of three bytes |
| 0xE700 | the guard being moved |
| 0xE800 | the runner |
| 0xE810 | the five guards |
| 0xE861 | the speed |
| 0xE862 | the points |
| 0xE866, 0xE868 | the level and the lives |
| 0xE8A3 | the sound requested |
| 0xE941 | the gold bars left |
| 0xE9E0 | the password or the name |

The stack starts at 0xF000. The game hangs its routine for each frame on H.KEYI (0xFD9A) and does not let control go back to the BIOS: it restores the registers itself.
