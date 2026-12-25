# Gulkave - desensamblado comentado

*(Also [in English](README.md).)*

El desensamblado comentado de **Gulkave** (Sega / Compile / Pony Canyon, 1986) para MSX, un cartucho de 32 KB.

- **100 %** del binario explicado: 16.285 bytes de código y 16.483 de datos con nombre; ni un byte sin asignar.
- **54,4 %** de las instrucciones comentadas, 802 rutinas y etiquetas.
- El listado reensambla en el volcado **byte a byte** (`make verify`).
- Los 46 enemigos, con su ruta: [LOS ENEMIGOS](docs/es/LOS-ENEMIGOS.md). Las 32 fases y los ocho fuertes: [LAS FASES](docs/es/LAS-FASES.md).
- La clave del modo de prueba, la vida escondida y el mensaje a quien copie la ROM: [SECRETOS Y FALLOS](docs/es/SECRETOS-Y-FALLOS.md).
- Cada imagen y cada sonido sale de leer la ROM o de ejecutarla en un MSX emulado por nosotros.

La web: <https://antxiko.github.io/Gulkave-disassembly/es/>
(en inglés: <https://antxiko.github.io/Gulkave-disassembly/>).

## Rehacerlo

La imagen del original no se distribuye. Pon la tuya en la raíz como `gulkave.rom` (sha1 `e90b579a...`) y ejecuta `make`. Los detalles están en [POR DENTRO](docs/es/POR-DENTRO.md).

## Legal

El juego es de sus titulares. La licencia de `LICENSE` cubre solo las herramientas, los comentarios, el análisis y la documentación. Lee [AVISO-LEGAL.md](AVISO-LEGAL.md).
