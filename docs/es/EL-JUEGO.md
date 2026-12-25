# El juego

![la entrada](../imagenes/entrada.gif)

Naves, de izquierda a derecha, en **32 fases** (la pantalla las llama ACT). Hay que destruir **ocho fortalezas**, una cada cuatro fases. Con eso cae GULBAS; quién o qué es GULBAS, el cartucho no lo explica.

![la demostración](../imagenes/demostracion.gif)

## Los controles

| | Jugador 1 | Jugador 2 |
|---|---|---|
| Mover | flechas o mando 1 | E, S, X, F o mando 2 |
| Disparar, se puede dejar apretado | barra, GRAPH o un botón | TAB, CTRL o un botón |
| Pausa | STOP | STOP |

Dos jugadores van por turnos: se cambia en cada muerte.

## La barrera

Es tu energía: **32 rayas**. Una bala quita 7; un enemigo, entre 5 y 32. Después de cada golpe hay segundo y medio en que no te pasa nada. Cuando llega a cero, el rótulo BARRIER parpadea y **el golpe siguiente te mata** (`sin_barrera`).

El fondo no hace daño, y no hay límite de tiempo.

![la nave revienta](../imagenes/nave_revienta.gif)

## Los premios

![los premios](../imagenes/premios.png)

Cada **20 derribos**, el enemigo se convierte en una caja. **Ábrela de un tiro**: si la tocas también se abre, pero te quita 14 rayas.

- **1, 3 y 5** mueven la casilla encendida de la barra FIRE ese número de sitios, y cambia [tu arma](LAS-ARMAS.html).

![un 1](../imagenes/premio_1.gif)

![un 3](../imagenes/premio_3.gif)

![un 5](../imagenes/premio_5.gif)

- **C** revienta casi todo lo que hay en pantalla: 1.000 puntos cada uno.

![una C](../imagenes/premio_c.gif)

Todos dan además 2.000 puntos, cuatro rayas de barrera y dos segundos de protección.

*En estos GIF hemos cambiado la memoria para que salga el premio que toca.*

## Las vidas

Tres al empezar. Una más a los 30.000 puntos, otra a los 80.000 y luego cada 80.000.

Al morir sigues por donde ibas, con la barrera llena y el arma del principio. **Menos en la última fase**: ahí vuelves al comienzo.

![vuelta al principio de la 32](../imagenes/zap_to_start_of_act_32.png)

CONTINUE, en el menú, empieza en la fase donde lo dejaste.

## Al acabar una fase

![la fase, hecha](../imagenes/fase_hecha.gif)

100 puntos por raya de barrera. Entera, 10.000. A cero, nada: SORRY NO BONUS!!

![entera](../imagenes/recuento_barrera_entera.png)

![a medias](../imagenes/recuento_barrera_a_medias.png)

![a cero](../imagenes/recuento_barrera_a_cero.png)

## Fácil y difícil

Se elige en [el modo de prueba](SECRETOS-Y-FALLOS.html), que está escondido. En difícil:

- los enemigos salen casi el doble de deprisa: cada 20 cuadros en vez de cada 36;
- las balas van a 3 puntos por cuadro en vez de a 2;
- el final es otro.

## Las partidas

Está acabado dos veces, desde que se enciende y solo con teclas: en **fácil**, 1.186.010 puntos en 90 minutos y 53 segundos; en **difícil**, 1.100.790 en 61 y 30. Las encontró un programa nuestro probando en una copia de la máquina.
