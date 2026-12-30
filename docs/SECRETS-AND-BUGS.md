# Secrets and bugs

Everything on this page was read in the listing, and whatever is marked **Checked** was also run on our emulator.

## Level 61

The ROM holds 61 levels, but the game ends at 60. [Number 61](THE-LEVELS.html) is played by the computer alone if you touch nothing on the title for about four seconds (`demostracion`, 0x40BB). It runs at two frames per move, faster than the menu allows.

**Checked:** the demo takes all the gold, reaches the top with 6,500 points and goes back to the title.

## The ending

![the ending](imagenes/final.gif)

*With level 60 marked as cleared in memory.*

When you clear level 60 it shows one more password, **TPOZ**. Then CONGRATULATION, and it asks for your name. You type it, press the space bar and **that is the end of everything**: the next instruction is a jump to itself (`final_parado`, 0x42E1). The name is not stored or used, and to go on you have to switch off or RESET.

In this version there is **no code or certificate** to work out: what remains is the screen with your name. That it was meant to be photographed is a guess of ours.

**Checked**, with the name typed on the keys.

## TPOZ opens nothing

There are sixty passwords in the list, but the game only searches the first 59 (`busca_clave`, 0x591E). The last one, TPOZ, would be the one for level 61. If you type it, you start at level 1.

**Checked:** the first 59, typed one by one on the keys, each open their level. We have found no hidden password outside that list.

## Another game's code

Between the drawings and level 1 there are **233 bytes nobody uses** (0x8217). Almost all are instructions, but **from another program**: they move objects and call routines that do not exist in this cartridge. They are cut off in the middle of an instruction right where level 1 begins.

It is **the engine of [Zanac](https://antxiko.github.io/Zanac-disassembly/)**, Compile's shooter, which came out a year later. We confirmed it with our own listings of that game:

- The fourth routine does the same things in the same order as one of the enemies in [Zanac's second version](https://antxiko.github.io/Zanac2-disassembly/), its number 2C: it comes in from the top, picks a speed, aims, turns white and starts flashing. Even the number that makes it flash is the same.
- We looked for three of its habits in almost 8,000 cartridge and disk images. Apart from this cartridge and the compilations, **only the two Zanacs for the first MSX have all three**.

But **it is not any Zanac that was published**: its drawings and speeds do not match any enemy in those two, in the MSX2 one or in the dump known as "Beta". The likeliest thing is that it is a piece of **Zanac still in the making**, left in memory when this ROM was put together. Whether it already had that name, we cannot know.

## Leftovers from Lode Runner II

![NISHIMOTO](imagenes/nishimoto.png)

At 0x7128 there is a high-score line that is never seen: LODE RUNNER, HI-SCORE and **NISHIMOTO**. It is in *Lode Runner II* as well. Who Nishimoto was, it does not say.

From that game, which had a level editor, there are also some **forty routines here that nobody calls**, many of them two instructions long: reading the editor's keys, writing where the cursor is, moving to another level... And a check whose content was removed: `siempre_42` (0x6FFA) answers 42, and its caller asks whether it said 42.

## Bugs

### The joystick does not work for the password

`lee_mandos_clave` (0x5CD4) reads the stick and the buttons, and in the next instruction **wipes them**: it ORs them with 255. So the password, the wait after each level and the name at the end only work from the keyboard.

**Checked:** with both buttons held down it goes on waiting; with the space bar, it moves on.

### A gold bar that wipes out a rope

A trapped guard leaves his gold bar on the square above **without looking at what is there** (`guardia_deja_lingote`, 0x6101). If there was a rope or a ladder, it disappears, and once you take the gold there is only air. In a level where that rope is needed, you can be left stranded.

**Checked**, placing the guard, the hole and the rope in memory.

### Digging on the bottom row

To dig, the game looks at the square below without checking whether you are already on the last row. In that case it reads **the list of open holes** as if it were the map. If there happens to be a 2 just there, it takes it for a brick and spoils it: that other hole **never closes**.

**Checked**, placing the hole in memory; in real play it takes a lot of luck.

### A gold bar in mid-air cannot be taken from the side

In level 1 there are two gold bars with no floor below. If you walk in from the ladder beside them, **you fall before taking them**: it first looks at whether you fall and only then at whether there is gold. You have to pass through them falling from above.

**Checked** with one of the two.

### Changing colour uses up memory

Every time you press C in the menu, **two bytes of stack** are lost, because the game starts the menu again instead of returning.

**Checked:** twenty changes, forty bytes. There is room for hundreds, so you will not notice it while playing.

### From 97 lives to 99

If you win a life when you have 97 you go to 99, not to 98. **Checked.**

## The dumps in circulation

The one on this site is marked as good in the collections (sha1 `650381b9...`). Compared with the others we have seen:

- **Two disks** carry the same program, byte for byte, with a loader from 1990. One of them lacks the two letters by which the MSX recognises a cartridge, which are not needed there.
- **One with the joystick buttons swapped**: it digs the other way round. It is two bytes.
- **One that removes Doug Smith** from the title and puts PROSOFT and some initials.
- **Two broken ones from Prosoft**: they have an extra byte at 0x8000 and everything is shifted from there on, levels included. Nor do they switch in the second half of the cartridge, which only works if it is already copied in memory.
- **A Spanish translation**: it only changes the texts.
- **Four 48 KB ones that are another game.** They have the same name, but inside it says REPROGRAMMED GAME @SEGA 1985, the levels have titles (NEW YORK CITY, TAKOYAKI, COMPILE...) and there is an editor.
