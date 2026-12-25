# Secrets and bugs

## The telling-off

Right behind the header, the first thing you see on opening up the cartridge is this (`DATA_mensaje`, 0x4004):

    GULKAVE KONOMAE ROM O COPY SHITA YATSUGADENWA SHITE KITA
    KEDOCOPY SHITA YATSUO YOROKOBUSOFT MAKER GA DOKONIARUTOIUNDA
    BAKATARE.SOUIU YATSUO MIRUTO NAGURITAKU NARUZE.KOREMITA YATSUMO
    COPY WA SURUNAYO.NANIKANGAETE IKITEYANDA.COPY SURUYATSUWA.BY PAC
    FIREE.G.K.

> GULKAVE. The other day somebody who had copied the ROM phoned us, but where on earth is there a software maker who is pleased with people who copy, you idiot? When I see that sort I feel like punching them. You who are looking at this, don't you copy either. What the hell are they thinking, the ones who copy? BY PAC FIREE.G.K.

It is 257 letters of Japanese in the Latin alphabet, and **the game never shows them**. Signed by Pac, the programmer.

## The test mode

![the test mode](imagenes/modo_de_prueba.png)

On the title, the ranking or the demonstration, with the arrows or the joystick, letting go between one and the next:

**right, right, left, left, up, down, left, down, down, down** (`DATA_clave`, 0x8D80)

On the title, each right or left changes the screen: wait for it to change. Here you choose easy or hard and can hear all 22 sounds. The game tells you about it in its easy ending.

There is a third level written, **crazy!**, and no way to set it. This is how it would look:

![the level that does not exist](imagenes/modo_de_prueba_crazy.png)

## The hidden life

![the hidden life](imagenes/vida_escondida.gif)

Leave a prize box **unopened** for four seconds. If your **barrier is at zero** and your weapon is the right one, instead of leaving it turns into a laughing face: one life.

The right one is that whose number matches **the tens digit of your score** when you finished the previous act, counting from zero in the order of [THE WEAPONS](THE-WEAPONS.html): 0 is the single, 8 the big one. Only one per act. *The GIF was made by changing the memory.*

## The two boxes

In ten acts two identical boxes come out, top and bottom. **One opens with eight shots; the other never opens.** Your score decides which: look at what you had on finishing the previous act. If the hundreds digit is lower than the tens digit, the bottom one. If not, the top one.

![the top one is good](imagenes/dos_cajas_arriba.gif)

![the bottom one is good](imagenes/dos_cajas_abajo.gif)

The sign says 5000 and **it gives 50,000**: a zero got away from them.

## The name in cipher

`CZ QSPHSBNNFS QBD GVKJTIJNB`. Replace each letter with the one before it in the alphabet:

**BY PROGRAMMER PAC FUJISHIMA**.

## A piece of another game

Almost at the end of the cartridge there are **494 bytes** that are, one by one, those that **Zanac** has in that very place. It is also from 1986 and from Pony Canyon. Gulkave never reads them. We suppose both were put together with the same tools and whatever was in memory stayed there.

## Leftovers

- Three sounds that [nobody uses](THE-SOUND.html).
- A multiplication that works and nobody calls, and four other loose pieces.
- At power-on it checks whether you are holding fire... and does the same either way.
