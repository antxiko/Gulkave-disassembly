# Secretos y fallos

## La bronca

Justo detrás de la cabecera, lo primero que ve quien abre el cartucho por dentro es esto (`DATA_mensaje`, 0x4004):

    GULKAVE KONOMAE ROM O COPY SHITA YATSUGADENWA SHITE KITA
    KEDOCOPY SHITA YATSUO YOROKOBUSOFT MAKER GA DOKONIARUTOIUNDA
    BAKATARE.SOUIU YATSUO MIRUTO NAGURITAKU NARUZE.KOREMITA YATSUMO
    COPY WA SURUNAYO.NANIKANGAETE IKITEYANDA.COPY SURUYATSUWA.BY PAC
    FIREE.G.K.

> GULKAVE. El otro día llamó por teléfono uno que había copiado la ROM, pero ¿dónde va a haber una casa de programas que se alegre de que la copien, imbécil? A esos, en cuanto los veo, me dan ganas de darles un puñetazo. Tú, que estás viendo esto, no copies tampoco. Pero ¿en qué estarán pensando, los que copian? BY PAC FIREE.G.K.

Son 257 letras de japonés en alfabeto latino, y **el juego no las enseña nunca**. Firma Pac, el programador.

## El modo de prueba

![el modo de prueba](../imagenes/modo_de_prueba.png)

En el título, la clasificación o la demostración, con las flechas o el mando, soltando entre una y otra:

**derecha, derecha, izquierda, izquierda, arriba, abajo, izquierda, abajo, abajo, abajo** (`DATA_clave`, 0x8D80)

En el título, cada derecha o izquierda cambia de pantalla: espera a que cambie. Aquí se eligen fácil o difícil y se oyen los 22 sonidos. El juego lo cuenta en su final fácil.

Hay un tercer nivel escrito, **crazy!**, «¡una locura!», y no hay manera de ponerlo. Así se vería:

![el nivel que no existe](../imagenes/modo_de_prueba_crazy.png)

## La vida escondida

![la vida escondida](../imagenes/vida_escondida.gif)

Deja una caja de premio **sin abrir** cuatro segundos. Si tienes la **barrera a cero** y tu arma es la que toca, en vez de irse se convierte en una cara que ríe: una vida.

La que toca es la que tenga el mismo número que **la cifra de las decenas de tus puntos** al acabar la fase anterior, contando desde cero en el orden de [LAS ARMAS](LAS-ARMAS.html): 0 el sencillo, 8 el grande. Solo una por fase. *El GIF está hecho cambiando la memoria.*

## Las dos cajas

En diez fases salen dos cajas iguales, arriba y abajo. **Una se abre con ocho disparos; la otra no se abre nunca.** Tus puntos deciden cuál: mira los que tenías al acabar la fase anterior. Si la cifra de las centenas es menor que la de las decenas, la de abajo. Si no, la de arriba.

![vale la de arriba](../imagenes/dos_cajas_arriba.gif)

![vale la de abajo](../imagenes/dos_cajas_abajo.gif)

El letrero dice 5000 y **da 50.000**: se les escapó un cero.

## El nombre en clave

`CZ QSPHSBNNFS QBD GVKJTIJNB`. Cambia cada letra por la anterior del alfabeto:

**BY PROGRAMMER PAC FUJISHIMA**: «por el programador Pac Fujishima».

## Un trozo de otro juego

Casi al final del cartucho hay **494 bytes** que son, uno a uno, los que lleva **Zanac** en ese mismo sitio. También es de 1986 y de Pony Canyon. Gulkave no los lee. Suponemos que los dos se montaron con las mismas herramientas y ahí quedó lo que había en la memoria.

## Restos

- Tres sonidos que [no usa nadie](EL-SONIDO.html).
- Una multiplicación que funciona y no llama nadie, y otros cuatro trozos sueltos.
- Al encender mira si tienes el disparo apretado... y hace lo mismo en los dos casos.
