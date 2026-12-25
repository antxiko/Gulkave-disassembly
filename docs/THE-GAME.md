# The game

![the start](imagenes/entrada.gif)

Spaceships, left to right, over **32 stages** (the screen calls them ACT). You must destroy **eight fortresses**, one every four acts. With that, GULBAS falls; who or what GULBAS is, the cartridge does not explain.

![the demonstration](imagenes/demostracion.gif)

## The controls

| | Player 1 | Player 2 |
|---|---|---|
| Move | arrows or joystick 1 | E, S, X, F or joystick 2 |
| Fire, can be held down | space bar, GRAPH or a button | TAB, CTRL or a button |
| Pause | STOP | STOP |

Two players take turns: they swap at each death.

## The barrier

It is your energy: **32 bars**. A bullet takes 7; an enemy, between 5 and 32. After each hit there is a second and a half when nothing can happen to you. When it reaches zero, the word BARRIER blinks and **the next hit kills you** (`sin_barrera`).

The background does no harm, and there is no time limit.

![the ship blows up](imagenes/nave_revienta.gif)

## The prizes

![the prizes](imagenes/premios.png)

Every **20 kills**, the enemy turns into a box. **Open it with a shot**: touching it opens it too, but costs you 14 bars.

- **1, 3 and 5** move the lit square of the FIRE bar that many places, and [your weapon](THE-WEAPONS.html) changes.

![a 1](imagenes/premio_1.gif)

![a 3](imagenes/premio_3.gif)

![a 5](imagenes/premio_5.gif)

- **C** blows up nearly everything on screen: 1,000 points each.

![a C](imagenes/premio_c.gif)

They all also give 2,000 points, four barrier bars and two seconds of protection.

*In these GIFs we changed the memory so that the right prize comes out.*

## The lives

Three at the start. One more at 30,000 points, another at 80,000 and then every 80,000.

When you die you go on from where you were, with a full barrier and the first weapon. **Except in the last act**: there you go back to the beginning.

![back to the start of 32](imagenes/zap_to_start_of_act_32.png)

CONTINUE, on the menu, starts at the act where you left off.

## At the end of an act

![the act, done](imagenes/fase_hecha.gif)

100 points per barrier bar. Full, 10,000. At zero, nothing: SORRY NO BONUS!!

![full](imagenes/recuento_barrera_entera.png)

![halfway](imagenes/recuento_barrera_a_medias.png)

![at zero](imagenes/recuento_barrera_a_cero.png)

## Easy and hard

You choose in [the test mode](SECRETS-AND-BUGS.html), which is hidden. On hard:

- enemies come out almost twice as fast: every 20 frames instead of every 36;
- bullets move at 3 pixels per frame instead of 2;
- the ending is another.

## The games

It is finished twice, from power-on and with keys alone: on **easy**, 1,186,010 points in 90 minutes 53 seconds; on **hard**, 1,100,790 in 61 minutes 30. A program of ours found them by trying things out on a copy of the machine.
