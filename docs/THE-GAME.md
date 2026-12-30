# The game

*Championship Lode Runner* is a platform game and a puzzle. Each level is one fixed screen full of gold and guards. You have to take **every gold bar** and leave **through the top of the screen**.

The runner does not jump or shoot. All he can do is **dig a hole** to his left or to his right.

![playing](imagenes/demostracion.gif)

*The game's own demo, whole: a minute and a half, two frames per move.*

## Starting

After the title, the game asks for a password. **Press the space bar without typing anything and you start at level 1**, with five lives. Every level from 2 to 60 has its own: they are all in [THE LEVELS](THE-LEVELS.html).

![the password](imagenes/clave.gif)

*COMPILE, typed on the keyboard, opens level 37.*

When a level appears the runner blinks, and nothing moves until you press something.

## The controls

| | Keyboard | Joystick |
|---|---|---|
| move | the cursor keys | the stick |
| dig to the left | Z | button A |
| dig to the right | X | button B |
| stop | the space bar, even with a cursor key held down | let go of the stick |
| the menu | ESC | |

The password and the wait between levels **only work from the keyboard**: [here is why](SECRETS-AND-BUGS.html).

## Moving

| | |
|---|---|
| He runs | ![running](imagenes/corre.gif) |
| He climbs up and down ladders | ![ladder](imagenes/escalera.gif) |
| He hangs from the ropes, and lets go with down | ![rope](imagenes/cuerda.gif) |

A fall does no harm, however high, but **you cannot move while you are falling**.

## Digging

![digging](imagenes/cava.gif)

*Both holes, left and right. In the picture they close early: their countdown was changed in memory.*

Only **bricks** can be dug, and only with nothing on top of them. Smooth stone cannot. At the standard speed the hole stays open for about **fifteen seconds**. If it closes with you inside, you die.

## What there is in a level

![the pieces](imagenes/losetas_nivel.png)

*From left to right: air, trap brick, brick, stone, rope, ladder, hidden ladder, gold bar, the hole closing (two drawings) and the hole opening (seven).*

- The **trap brick** looks just like the others, but holds nobody: you fall through it.
- The **hidden ladder** cannot be seen. It appears when you take the last gold bar, and it is usually the one that leads out.

![a trap](imagenes/trampa.gif)

*A trap brick in level 22.*

![the hidden ladders](imagenes/escaleras_escondidas.gif)

*The last gold bar of level 1 brings out the ladders, and in them you can read GOOD. The other bars and the guards were removed from memory, and the runner was taken to the top.*

There is a drawing of the hidden ladder in the cartridge, but the game never shows it.

## Clearing a level

With all the gold taken, reach the **very top row**. The game shows the password of the next level and waits for the space bar, X, Z or DEL.

## Points

| | |
|---|---|
| a gold bar | 250 |
| a guard falls into a hole | 75 |
| a crushed guard, when he comes back | 75 |
| a level cleared | 2,200 and **one more life** |

The score stops at 9,999,999 and the lives at 99.

## Dying

You die if a guard touches you or a hole closes with you inside. The level starts again from the beginning.

![dying](imagenes/muere.gif)

With no lives left, a sign turns round nine times. Any key ends it on that same turn.

![GAME OVER](imagenes/game_over.gif)

## The ESC menu

In the middle of play, ESC stops the game and shows three lines:

![the menu](imagenes/menu.gif)

| | |
|---|---|
| A | you give up: one life less and the level from the start |
| L | slower, down to seven frames per move |
| H | faster, up to three |
| C | another colour for the bricks: there are thirteen |
| S | sound on or off |
| ESC | carry on |

The standard speed is five frames per move: twelve moves a second.
