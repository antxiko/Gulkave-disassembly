# Por dentro

## Rehacer la ROM

La imagen no se distribuye. Con la tuya en la raíz como `gulkave.rom` (32.768 bytes, sha1 `e90b579ac64798343abb635fcbf929e83714312a`):

    make comprueba    # el sha256 del volcado
    make              # el listado, el reensamblado byte a byte y las comprobaciones
    make test         # las pruebas (las del juego necesitan gcc y una BIOS de MSX)
    make web          # las páginas, con Jekyll

## Las cifras

| | |
|---|---|
| bytes | 32.768 |
| de ellos, código | 16.285 |
| y datos, con nombre | 16.483 |
| bytes sin identificar | 0 |
| instrucciones | 6.956 |
| instrucciones comentadas | 3.784 (54,4 %) |
| rutinas y etiquetas | 802 |

Cerca de la mitad de los comentarios los pone un programa nuestro, que dice qué variable toca cada instrucción; los demás están escritos a mano.

**10.468 cuadros** de la partida, pintados desde la ROM y comparados con el cartucho ejecutado: 0 distintos. Todo está medido en nuestro emulador, no en un MSX. En los GIF se ven todos los sprites; en un MSX, si hay más de cuatro en una línea, parpadean.

## El byte estropeado

![bien, y con el byte estropeado](../imagenes/byte_7fff_bien_y_mal.png)

El volcado más extendido **trae un byte cambiado**: en 0x7FFF hay un F0 donde va un CB. Está en medio de una instrucción. Las otras cuatro bocas de los fuertes llevan esa misma instrucción, y en ellas está bien. **Hemos desensamblado otro, que lo trae bien.**

No se cuelga, pero la boca verde sale con **el dibujo de la punta de tu nave**. A la izquierda, como debe ser; a la derecha, con ese volcado. Pasa en los fuertes 3 a 8. Si el tuyo es ese (sha1 `ca5f1492...`), basta con cambiar ese byte.

## Cómo se mueve el fondo

El MSX mueve los dibujos del fondo de ocho en ocho puntos. Gulkave lo hace **de dos en dos** (`intermedios`, 0x4EB2): al empezar la fase coge cada pareja de losetas que van seguidas y calcula cómo se verían a medio camino. Después, mover el fondo es solo cambiar los números de una fila.

En cada cuadro mueve una sola franja, y se van turnando.

## Las oleadas

Un byte por turno dice qué enemigo sale (`saca_oleada`, 0xAE4B). Las listas de las 32 fases y la de la demostración ocupan 1.298 bytes.

## Los otros volcados

| | |
|---|---|
| El más extendido | el byte de 0x7FFF estropeado; igual en todo lo demás |
| Prosoft, Sammi, Crack Fm, Drake | copias que cambian la línea de Sega por su nombre |
| Dos cintas italianas | lo rebautizan **Guardic** y lo traducen. Les quitan la bronca, los créditos y la clave |

El verdadero Guardic, también de Compile, es otro juego: solo comparten 7 trozos de 32 bytes de 1.024.
