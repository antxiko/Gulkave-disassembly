#!/usr/bin/env python3
"""EL CONTENIDO de la web de este juego: lo unico que es de este juego. Las cifras las comprueba tests/test_web.py."""

NOMBRE = 'Gulkave'
EDITOR = 'Sega'
ANIO = 1986
REPOSITORIO = 'https://github.com/antxiko/Gulkave-disassembly'
SHA1 = 'e90b579ac64798343abb635fcbf929e83714312a'
TAM = 32768
CODIGO = 16285
DATOS = 16483
RUTINAS = 802
INSTRUCCIONES = 6956
COMENTARIOS = 3784


def densidad(idioma):
    """El porcentaje comentado, con la coma o el punto de cada idioma."""
    d = "%.1f" % (100.0 * COMENTARIOS / INSTRUCCIONES)
    return d.replace(".", ",") if idioma == "es" else d


PIE_LEGAL = {'es': '<em>Gulkave</em> es un juego de Sega de 1986, hecho por Compile y publicado por Pony Canyon, para MSX. Todos los '
       'derechos sobre el juego siguen siendo de sus titulares. Este trabajo es de preservaci&oacute;n, estudio y '
       'documentaci&oacute;n, y la imagen del original no se distribuye.',
 'en': '<em>Gulkave</em> is a 1986 Sega (made by Compile, published by Pony Canyon) game for the MSX. All rights in the game '
       'remain with their holders. This is preservation, study and documentation work, and the image of the original is not '
       'distributed.'}

PORTADA = {'es': {'titulo': 'Gulkave - desensamblado comentado',
        'claim': 'Naves de lado: 32 fases y ocho fortalezas. Aqu&iacute; est&aacute;n <b>los 46 enemigos con su ruta</b>, los '
                 'siete escenarios, las diez armas y el juego acabado en f&aacute;cil y en dif&iacute;cil. Y sus secretos: '
                 '<b>una bronca al que copie la ROM</b> que nunca se ve, la clave del modo de prueba, <b>una vida escondida en '
                 'tus puntos</b> y el nombre del programador en clave.',
        'ficha': ['&copy; <b>Sega 1986</b>',
                  'programa de <b>Pac</b>',
                  'publicado por <b>Pony Canyon</b>',
                  '<b>32 KB</b>',
                  'Volcado <b>e90b579a...</b>'],
        'aviso': '<b>Aqu&iacute; no hay capturas de otro emulador.</b> Cada imagen sale de <b>los datos de la ROM</b> o de '
                 '<b>ejecutarla</b> en un emulador nuestro. Donde hemos tocado algo para ense&ntilde;arlo, est&aacute; dicho.'},
 'en': {'titulo': 'Gulkave - commented disassembly',
        'claim': 'A side-scrolling shooter: 32 acts and eight fortresses. Here are <b>the 46 enemies with their paths</b>, the '
                 'seven backgrounds, the ten weapons and the game finished on easy and on hard. And its secrets: <b>a '
                 'telling-off for whoever copies the ROM</b> that is never shown, the test mode code, <b>a life hidden in your '
                 "score</b> and the programmer's name in cipher.",
        'ficha': ['&copy; <b>Sega 1986</b>',
                  'program by <b>Pac</b>',
                  'published by <b>Pony Canyon</b>',
                  '<b>32 KB</b>',
                  'Dump <b>e90b579a...</b>'],
        'aviso': "<b>There are no screenshots from another emulator here.</b> Every picture comes from <b>the ROM's own data</b> "
                 'or from <b>running it</b> on an emulator of ours. Where we changed something to show it, it says so.'}}

PAGINAS = [[('THE-GAME.html',
   'EL-JUEGO.html',
   'The game',
   'El juego',
   'the barrier, the prizes, the lives and the controls',
   'la barrera, los premios, las vidas y los controles'),
  ('THE-WEAPONS.html',
   'LAS-ARMAS.html',
   'The weapons',
   'Las armas',
   'the ten, and how the FIRE bar works',
   'las diez, y c&oacute;mo va la barra FIRE'),
  ('THE-ACTS.html',
   'LAS-FASES.html',
   'The acts',
   'Las fases',
   'all 32, and the seven backgrounds',
   'las 32, y los siete escenarios'),
  ('THE-FORTRESSES.html',
   'LOS-FUERTES.html',
   'The fortresses',
   'Los fuertes',
   'all eight, with their guns',
   'los ocho, con sus bocas'),
  ('THE-ENEMIES.html',
   'LOS-ENEMIGOS.html',
   'The enemies',
   'Los enemigos',
   'all 46, with their path and what they are worth',
   'los 46, con su ruta y lo que valen'),
  ('THE-ENDINGS.html',
   'LOS-FINALES.html',
   'The endings',
   'Los finales',
   'easy, hard and the credits',
   'el f&aacute;cil, el dif&iacute;cil y los cr&eacute;ditos'),
  ('THE-PICTURES.html',
   'LOS-DIBUJOS.html',
   'The pictures',
   'Los dibujos',
   'the title, the screens and the sprites',
   'el t&iacute;tulo, las pantallas y los sprites'),
  ('THE-SOUND.html', 'EL-SONIDO.html', 'The sound', 'El sonido', 'all 22 of the sound test', 'los 22 de la prueba de sonido'),
  ('THE-TEXTS.html', 'LOS-TEXTOS.html', 'The texts', 'Los textos', 'all of them, translated', 'todos, traducidos')],
 [('SECRETS-AND-BUGS.html',
   'SECRETOS-Y-FALLOS.html',
   'Secrets and bugs',
   'Secretos y fallos',
   'the test mode, the hidden life, the scolding and the cipher',
   'el modo de prueba, la vida escondida, la bronca y el cifrado')],
 [('UNDER-THE-HOOD.html',
   'POR-DENTRO.html',
   'Under the hood',
   'Por dentro',
   'the figures, the damaged byte and the other dumps',
   'las cifras, el byte estropeado y los otros volcados')]]

VIEJAS = {}

LOGOTIPO = 'titulo.png'
