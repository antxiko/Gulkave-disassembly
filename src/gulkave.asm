; ==========================================================================
; Gulkave - ROM de 32 KB
; ==========================================================================
; Generado por tools/mkasm.py a partir del trazado de flujo real.
; Los comentarios provienen de tools/../src/*.notes y estan anclados a
; direccion, de modo que sobreviven a un retrazado.
; ==========================================================================

	org 0x04000


; ----------------------------------------------------------------------
; DATOS cabecera: "AB" e INIT, 0x4105
;   0x4000..0x4004  (4 bytes)
DATA_cabecera:
	defb 041h,042h	; 4000
	defw 04105h	; 4002  -> arranque

; ----------------------------------------------------------------------
; DATOS mensaje: Mensaje para quien mire dentro del cartucho, en japones con
;   letras latinas. Va donde la cabecera lleva STATEMENT, DEVICE y TEXT: como
;   INIT no vuelve, la BIOS no llega a mirarlos. No lo lee nadie. El "1" que
;   parece cerrarlo no es suyo: es el 0x31 de ld sp, la primera instruccion
;   del programa
;   0x4004..0x4105  (257 bytes)
DATA_mensaje:
	defb 047h,055h,04ch,04bh,041h,056h,045h,020h,04bh,04fh,04eh,04fh,04dh,041h,045h,020h,052h,04fh,04dh,020h,04fh,020h,043h,04fh,050h,059h,020h,053h,048h,049h,054h,041h	; 4004  GULKAVE KONOMAE ROM O COPY SHITA
	defb 020h,059h,041h,054h,053h,055h,047h,041h,044h,045h,04eh,057h,041h,020h,053h,048h,049h,054h,045h,020h,04bh,049h,054h,041h,020h,04bh,045h,044h,04fh,043h,04fh,050h	; 4024   YATSUGADENWA SHITE KITA KEDOCOP
	defb 059h,020h,053h,048h,049h,054h,041h,020h,059h,041h,054h,053h,055h,04fh,020h,059h,04fh,052h,04fh,04bh,04fh,042h,055h,053h,04fh,046h,054h,020h,04dh,041h,04bh,045h	; 4044  Y SHITA YATSUO YOROKOBUSOFT MAKE
	defb 052h,020h,047h,041h,020h,044h,04fh,04bh,04fh,04eh,049h,041h,052h,055h,054h,04fh,049h,055h,04eh,044h,041h,020h,042h,041h,04bh,041h,054h,041h,052h,045h,02eh,053h	; 4064  R GA DOKONIARUTOIUNDA BAKATARE.S
	defb 04fh,055h,049h,055h,020h,059h,041h,054h,053h,055h,04fh,020h,04dh,049h,052h,055h,054h,04fh,020h,04eh,041h,047h,055h,052h,049h,054h,041h,04bh,055h,020h,04eh,041h	; 4084  OUIU YATSUO MIRUTO NAGURITAKU NA
	defb 052h,055h,05ah,045h,02eh,04bh,04fh,052h,045h,04dh,049h,054h,041h,020h,059h,041h,054h,053h,055h,04dh,04fh,020h,043h,04fh,050h,059h,020h,057h,041h,020h,053h,055h	; 40a4  RUZE.KOREMITA YATSUMO COPY WA SU
	defb 052h,055h,04eh,041h,059h,04fh,02eh,04eh,041h,04eh,049h,04bh,041h,04eh,047h,041h,045h,054h,045h,020h,049h,04bh,049h,054h,045h,059h,041h,04eh,044h,041h,02eh,043h	; 40c4  RUNAYO.NANIKANGAETE IKITEYANDA.C
	defb 04fh,050h,059h,020h,053h,055h,052h,055h,059h,041h,054h,053h,055h,057h,041h,02eh,042h,059h,020h,050h,041h,043h,020h,046h,049h,052h,045h,045h,02eh,047h,02eh,04bh	; 40e4  OPY SURUYATSUWA.BY PAC FIREE.G.K
	defb 02eh	; 4104

; ======================================================================
; CODIGO 0x4105..0x426f  (362 bytes)
; ======================================================================



; ----------------------------------------------------------------------
; ===== ARRANQUE Y BUCLE DEL JUEGO =====
; Gulkave, cartucho de 32 KB de Pony Canyon (1986). La portada pone ORIGINAL GAME (C) SEGA 1986 y la ROM va firmada BY PAC FIREE.G.K.1 (0x40F5).
; Todo lo que se mueve son fichas de 28 bytes desde 0xE000: +0 altura, +1 columna, +2 dibujo, +3 color (esos cuatro van tal cual al VDP), +4 tipo, +5/+6 fracciones, +7 y +8 avisos, +A a +D velocidades, +E a +14 animacion, +19 a +1B cuentas propias y con quien ha chocado.
; La pantalla se apaga mientras corre el programa y se enciende para esperar al cuadro (0x43E0).
; ----------------------------------------------------------------------
arranque:		; INIT: la BIOS salta aqui
	ld sp,0e400h		;4105   ; la pila, debajo de las variables
	di			;4108   ; nada de interrupciones hasta estar listo
	im 1		;4109
	ld a,0c3h		;410b   ; el codigo de jp
	ld (0fd9ah),a		;410d   ; H.KEYI, el gancho de cada interrupcion
	ld hl,08fd8h		;4110   ; a 0x8FD8
	ld (0fd9bh),hl		;4113   ; la direccion, detras del jp
	call 00138h		;4116   ; BIOS RSLREG - Reads the primary slot register | que ranura hay en cada pagina
	and 0cfh		;4119   ; fuera los bits de la pagina 2
	ld c,a			;411b   ; guarda las otras tres
	add a,a			;411c   ; los de la pagina 1, dos sitios a la izquierda
	add a,a			;411d
	and 030h		;411e   ; solo los de la pagina 2
	or c			;4120   ; con las demas como estaban
	call 0013bh		;4121   ; BIOS WSLREG - Writes value to the primary slot register | las dos mitades del cartucho, a la vista
	call apaga_pantalla		;4124   ; la pantalla, apagada
	call prepara_pantalla		;4127   ; sonido, registros del VDP, letras y sprites
	call memoria_a_cero		;412a   ; memoria a cero y clasificacion de fabrica
	call quita_objetos		;412d   ; fuera todos los objetos
	call pinta_sprites		;4130   ; y sus sprites
	call silencio		;4133   ; en silencio
	call 0013eh		;4136   ; BIOS RDVDP - Reads VDP status register | lee el estado del VDP para olvidar la interrupcion pendiente
	call emblema		;4139   ; el emblema de SEGA
otra_partida:
	ld hl,0e29ah		;413c   ; bit 0, juega el segundo; bit 1, son dos jugadores
	bit 0,(hl)		;413f   ; si jugaba el segundo
	call nz,cambia_jugador		;4141   ; cambia los datos de uno por los del otro
al_menu:
	ld hl,03d44h		;4144   ; la copia que hay en la VRAM de la fase del otro jugador
	call 0004ah		;4147   ; BIOS RDVRM - Reads the content of VRAM | un byte de VRAM
	ld (0e29fh),a		;414a   ; la fase del otro jugador
	ld hl,0e2cdh		;414d   ; bit 0, demostracion; bit 7, hay que hacer la entrada
	set 0,(hl)		;4150   ; demostracion: no se suman puntos
	call menu_principal		;4152   ; menu, clasificacion y demostracion; vuelve al empezar una partida
	call sin_interrupcion		;4155   ; apaga la interrupcion mientras prepara
	call borra_campo		;4158   ; borra el campo
	call datos_nuevos		;415b   ; datos nuevos para el primer jugador
	ld hl,0e29ah		;415e   ; bit 0, juega el segundo; bit 1, son dos jugadores
	bit 1,(hl)		;4161   ; dos jugadores
	jr z,mira_entrada		;4163   ; con uno solo no hay mas que preparar
	ld de,03d30h		;4165   ; los del segundo se guardan en la VRAM, en 0x3D30
	ld hl,0e2c0h		;4168   ; los 24 bytes de un jugador
	ld bc,00018h		;416b
	call 0005ch		;416e   ; BIOS LDIRVM - Block transfers to VRAM from memory
mira_entrada:
	ld hl,0e2cdh		;4171   ; bit 0, demostracion; bit 7, hay que hacer la entrada
	ld a,(0e2d4h)		;4174   ; la fase, desde cero
	or a			;4177   ; solo desde la fase 1 hay entrada con el aviso
	jr nz,prepara_segundo		;4178
	set 7,(hl)		;417a   ; la del DESTROY THE 8 FORTRESSES
prepara_segundo:
	ld hl,0e29ah		;417c   ; bit 0, juega el segundo; bit 1, son dos jugadores
	bit 1,(hl)		;417f
	jr z,empieza_turno		;4181   ; un jugador: a jugar
	call cambia_jugador		;4183   ; trae los datos del segundo
	ld a,(0e29fh)		;4186   ; la fase del otro jugador
	ld (0e2d4h),a		;4189   ; si se sigue, desde su fase
	or a			;418c
	jr nz,segundo_listo		;418d   ; empezado en otra fase, sin entrada
	ld hl,0e2cdh		;418f   ; bit 0, demostracion; bit 7, hay que hacer la entrada
	set 7,(hl)		;4192   ; tambien el segundo hace la entrada
segundo_listo:
	call lista_de_la_fase		;4194   ; la lista de su fase
empieza_turno:
	call sin_interrupcion		;4197
nueva_vida:		; Se entra aqui en cada vida: cambia de jugador si toca
	call quita_objetos		;419a
	call pinta_sprites		;419d   ; los sprites, fuera
	call borra_campo		;41a0   ; borra el campo
	ld hl,0e29ah		;41a3   ; bit 0, juega el segundo; bit 1, son dos jugadores
	bit 1,(hl)		;41a6   ; dos jugadores
	jr z,entra_en_fase		;41a8   ; si no, sin letrero
	ld hl,03d35h		;41aa   ; las vidas del otro, guardadas en la VRAM
	call 0004ah		;41ad   ; BIOS RDVRM - Reads the content of VRAM
	or a			;41b0
	jr z,anuncia_jugador		;41b1   ; al otro no le quedan: sigue el mismo
	ld a,(0e29ah)		;41b3   ; bit 0, juega el segundo; bit 1, son dos jugadores
	xor 001h		;41b6   ; cambia el turno
	ld (0e29ah),a		;41b8   ; bit 0, juega el segundo; bit 1, son dos jugadores
	call cambia_jugador		;41bb   ; trae sus datos
anuncia_jugador:
	ld a,(0e2d5h)		;41be   ; el juego de dibujos de los enemigos
	ld hl,0428bh		;41c1   ; las dos rutinas que cargan dibujos de enemigos
	call salta_por_tabla		;41c4   ; la que toque
	call marcador		;41c7   ; los marcadores
	ld hl,0e29ah		;41ca   ; bit 0, juega el segundo; bit 1, son dos jugadores
	bit 0,(hl)		;41cd   ; quien juega
	jr nz,letrero_segundo		;41cf
	ld hl,042c0h		;41d1   ; "player=1"
	jr pone_letrero		;41d4
letrero_segundo:
	ld hl,042c9h		;41d6   ; "player=2"
pone_letrero:
	ld de,0396bh		;41d9   ; en el centro de la pantalla
	call pon_texto		;41dc
	ld b,032h		;41df   ; 50 cuadros
espera_letrero:
	push bc			;41e1
	call cuadro		;41e2   ; un cuadro
	call mira_pausa		;41e5   ; mira la tecla STOP
	pop bc			;41e8
	djnz espera_letrero		;41e9
	call borra_campo		;41eb   ; y fuera el letrero
entra_en_fase:
	call nave_nueva		;41ee   ; la nave llena de barrera y con el arma 0
	jr bucle		;41f1
fase_siguiente:		; Fase hecha: a la siguiente
	call silencio		;41f3   ; calla la musica
	call quita_objetos		;41f6   ; fuera todos los objetos
	ld b,064h		;41f9   ; 100 cuadros
espera_fase:
	push bc			;41fb
	call cuadro		;41fc
	call mira_pausa		;41ff
	pop bc			;4202
	djnz espera_fase		;4203
	call borra_campo		;4205   ; borra el campo
	ld hl,0e2d4h		;4208   ; la fase, desde cero
	inc (hl)			;420b   ; la fase siguiente
	call prepara_fase		;420c   ; sin tocar la barrera ni el arma
	xor a			;420f
	ld (0e2d0h),a		;4210   ; lo que ha pasado: 0, muerto; 1, fin; 2, acabada la lista; 3, fuera la musica; 4, fase hecha; 5, contada la barrera
	ld (0e2c4h),a		;4213   ; vuelve a correr el fondo
	call lista_de_la_fase		;4216   ; su lista de oleadas
	ld hl,0428bh		;4219
	call salta_por_tabla		;421c   ; sus dibujos de enemigos
bucle:		; Una vuelta por cuadro
	call cuadro		;421f   ; espera al cuadro y pinta los sprites
	ld a,(0e2c4h)		;4222   ; con otra cosa que cero, ni fondo ni oleadas
	or a			;4225
	call z,avanza_fondo		;4226   ; el fondo se mueve
	ld a,(0e2b9h)		;4229   ; con otra cosa que cero no hay choques
	or a			;422c
	call z,choques		;422d   ; los choques
	call saca_oleada		;4230   ; sale la oleada que toque
	call lee_mando		;4233   ; el mando
	call mueve_objetos		;4236   ; cada objeto, su rutina
	call mira_pausa		;4239   ; la tecla STOP
	call mira_muerte		;423c   ; si la nave ha muerto
	call mira_fin_de_fase		;423f   ; si se ha acabado la lista: fuerte o premio
	call parpadea_estrellas		;4242   ; el parpadeo de las estrellas
	call avisa_barrera		;4245   ; y el aviso de barrera a cero
	ld hl,0e2d0h		;4248   ; lo que ha pasado: 0, muerto; 1, fin; 2, acabada la lista; 3, fuera la musica; 4, fase hecha; 5, contada la barrera
	bit 4,(hl)		;424b   ; fase hecha
	jp nz,fase_siguiente		;424d   ; a la siguiente
	bit 0,(hl)		;4250   ; muerto, y quedan vidas
	jp nz,nueva_vida		;4252   ; otra vida
	bit 1,(hl)		;4255   ; se acabo
	jp z,bucle		;4257   ; si no, otra vuelta
	ld hl,0e29ah		;425a   ; bit 0, juega el segundo; bit 1, son dos jugadores
	bit 1,(hl)		;425d   ; dos jugadores
	jp z,al_menu		;425f
	ld hl,03d35h		;4262   ; las vidas del otro
	call 0004ah		;4265   ; BIOS RDVRM - Reads the content of VRAM
	or a			;4268
	jp z,otra_partida		;4269   ; ninguno de los dos sigue: al menu
	jp nueva_vida		;426c   ; le toca al otro

; ----------------------------------------------------------------------
; DATOS tabla_preparar: Las siete rutinas que preparan un escenario, por
;   numero
;   0x426f..0x427d  (14 bytes)
DATA_tabla_preparar:
	defw 08754h,0876fh,086b7h,086f4h,0874eh,08796h,087afh	; 426f

; ----------------------------------------------------------------------
; DATOS tabla_dibujos_fondo: Las listas de carga de dibujos de los siete
;   escenarios
;   0x427d..0x428b  (14 bytes)
DATA_tabla_dibujos_fondo:
	defw 0509eh,05101h,0503ah,05073h,042bfh,05117h,0513bh	; 427d

; ----------------------------------------------------------------------
; DATOS tabla_dibujos_enemigos: Las rutinas que cargan los dos juegos de
;   dibujos de enemigos
;   0x428b..0x428f  (4 bytes)
DATA_tabla_dibujos_enemigos:
	defw 04fc4h,04fd6h	; 428b  -> enemigos_0 enemigos_1

; ----------------------------------------------------------------------
; DATOS tabla_avanzar: Las siete rutinas que mueven el fondo un cuadro
;   0x428f..0x429d  (14 bytes)
DATA_tabla_avanzar:
	defw 08589h,085b1h,0851ch,08544h,042beh,085eah,08617h	; 428f

; ----------------------------------------------------------------------
; DATOS escenario_de_fase: El escenario de cada una de las 32 fases; el 33, el
;   del final
;   0x429d..0x42be  (33 bytes)
DATA_escenario_de_fase:
	defb 006h,000h,002h,000h,001h,000h,005h,003h,003h,005h,006h,003h,002h,001h,000h,003h	; 429d  ................
	defb 004h,003h,005h,006h,001h,002h,000h,003h,003h,001h,002h,004h,005h,006h,003h,004h	; 42ad  ................
	defb 002h	; 42bd

; ======================================================================
; CODIGO 0x42be..0x42bf  (1 bytes)
; ======================================================================


escenario_quieto:		; El escenario 4 no se mueve: es el espacio vacio
	ret			;42be

; ----------------------------------------------------------------------
; DATOS sin_dibujos: La lista de carga del escenario 4: un 0, nada que cargar
;   0x42bf..0x42c0  (1 bytes)
DATA_sin_dibujos:
	defb 000h	; 42bf

; ----------------------------------------------------------------------
; DATOS textos_jugador: "player=1" y "player=2": longitud y letras; el = sale
;   como un guion
;   0x42c0..0x42d2  (18 bytes)
DATA_textos_jugador:
	defb 008h,070h,06ch,061h,079h,065h,072h,03dh,031h	; 42c0  .player=1
	defb 008h,070h,06ch,061h,079h,065h,072h,03dh,032h	; 42c9  .player=2

; ======================================================================
; CODIGO 0x42d2..0x4368  (150 bytes)
; ======================================================================



; ----------------------------------------------------------------------
; ===== PANTALLA =====
; ----------------------------------------------------------------------
prepara_pantalla:		; Registros del VDP, letras, colores y sprites
	call prepara_sonido		;42d2   ; el sonido, a cero
	call 0013eh		;42d5   ; BIOS RDVDP - Reads VDP status register | olvida la interrupcion pendiente
	ld hl,043d8h		;42d8   ; los ocho valores
	ld c,000h		;42db   ; desde el registro 0
	ld b,008h		;42dd   ; ocho registros
pon_registros:
	push bc			;42df
	ld b,(hl)			;42e0   ; el valor
	call 00047h		;42e1   ; BIOS WRTVDP - Writes data in the VDP-register | al registro
	pop bc			;42e4
	inc c			;42e5
	inc hl			;42e6
	djnz pon_registros		;42e7
	ld hl,09513h		;42e9   ; los dibujos de las 256 losetas, comprimidos
	ld de,00000h		;42ec   ; al principio de la VRAM
	call descomprime		;42ef   ; los descomprime
	ld de,02000h		;42f2   ; y sus colores
	ld hl,09ac7h		;42f5
	call descomprime		;42f8
	ld hl,00200h		;42fb   ; las letras mayusculas
	ld de,00300h		;42fe   ; se copian donde las minusculas
	ld bc,00100h		;4301   ; 32 letras
	call copia_vram		;4304   ; las mismas letras, para darles otros colores
	ld de,02180h		;4307   ; los colores de las cifras
	ld hl,04368h		;430a
	ld b,010h		;430d   ; de 0x30 a 0x3F
	call repite_ocho		;430f
	ld de,02200h		;4312   ; los de las mayusculas
	ld hl,04370h		;4315
	ld b,020h		;4318   ; de 0x40 a 0x5F
	call repite_ocho		;431a
	ld hl,00000h		;431d   ; el primer tercio de la pantalla
	ld de,00800h		;4320   ; al segundo y al tercero
	ld bc,01000h		;4323
	call copia_vram		;4326   ; dibujos
	ld hl,02000h		;4329
	ld de,02800h		;432c   ; y los colores
	ld bc,01000h		;432f
	call copia_vram		;4332
	ld hl,09ef1h		;4335   ; los 64 dibujos de sprite
	ld de,01800h		;4338   ; la tabla de sprites
	ld bc,00800h		;433b   ; 2 KB
	call 0005ch		;433e   ; BIOS LDIRVM - Block transfers to VRAM from memory
	ld hl,03b00h		;4341   ; los atributos de los sprites
	ld bc,00080h		;4344
	ld a,000h		;4347
	call 00056h		;4349   ; BIOS FILVRM - Fills VRAM with value | a cero
borra_pantalla:
	ld hl,03800h		;434c   ; la tabla de nombres
	ld bc,00300h		;434f   ; las 24 filas
rellena_blanco:
	ld a,020h		;4352   ; un blanco
	call 00056h		;4354   ; BIOS FILVRM - Fills VRAM with value
	ret			;4357
borra_campo:		; El campo de juego: de la fila 2 a la 22
	ld hl,03840h		;4358   ; la fila 2
	ld bc,002a0h		;435b   ; 21 filas
	jr rellena_blanco		;435e
borra_todo_menos_marcador:
	ld hl,03840h		;4360
	ld bc,002c0h		;4363   ; 22 filas
	jr rellena_blanco		;4366

; ----------------------------------------------------------------------
; DATOS colores_cifras: Los colores de las ocho lineas de cada cifra
;   0x4368..0x4370  (8 bytes)
DATA_colores_cifras:
	defb 0f0h,0f0h,070h,070h,050h,050h,050h,000h	; 4368  ..ppPPP.

; ----------------------------------------------------------------------
; DATOS colores_letras: Los colores de las ocho lineas de cada letra
;   0x4370..0x4378  (8 bytes)
DATA_colores_letras:
	defb 0f0h,0f0h,090h,090h,080h,080h,060h,000h	; 4370  ......`.

; ======================================================================
; CODIGO 0x4378..0x43d8  (96 bytes)
; ======================================================================


descomprime:		; De HL a la VRAM en DE. Va a tandas: bytes sueltos y parejas (valor, veces); un 0xFA pasa de una a otra y dos seguidos acaban
	xor a			;4378   ; se empieza por los sueltos
	ld (0e294h),a		;4379   ; con que se empieza a desempaquetar: sueltos
	ld a,(0e294h)		;437c   ; con que se empieza a desempaquetar: sueltos
	ld c,a			;437f
otra_tanda:
	ld a,c			;4380
	or a			;4381   ; C a cero, sueltos
	jr nz,tanda_repetidos		;4382
tanda_sueltos:
	ld a,(hl)			;4384
	inc hl			;4385
	cp 0fah		;4386   ; fin de la tanda
	jr z,cambia_tanda		;4388
	call byte_a_vram		;438a   ; tal cual
	jr tanda_sueltos		;438d
tanda_repetidos:
	ld a,(hl)			;438f
	inc hl			;4390
	cp 0fah		;4391   ; fin de la tanda
	jr z,cambia_tanda		;4393
	ld b,(hl)			;4395   ; las veces
	inc hl			;4396
repite_byte:
	call byte_a_vram		;4397
	djnz repite_byte		;439a
	jr tanda_repetidos		;439c
cambia_tanda:
	ld a,c			;439e
	xor 0ffh		;439f   ; sueltos por repetidos, o al reves
	ld c,a			;43a1
	ld a,(hl)			;43a2
	cp 0fah		;43a3   ; otro 0xFA seguido: se acabo
	jr nz,otra_tanda		;43a5
	ret			;43a7
byte_a_vram:		; A, en la VRAM de DE, y avanza
	push hl			;43a8
	push de			;43a9
	push bc			;43aa
	ex de,hl			;43ab   ; la direccion, donde la quiere la BIOS
	call 0004dh		;43ac   ; BIOS WRTVRM - Writes data in VRAM
	pop bc			;43af
	pop de			;43b0
	pop hl			;43b1
	inc de			;43b2
	ret			;43b3
pon_texto:		; El texto de HL (longitud y letras) en la VRAM de DE
	ld c,(hl)			;43b4   ; la longitud, delante
	inc hl			;43b5
	ld b,000h		;43b6
	jp 0005ch		;43b8   ; BIOS LDIRVM - Block transfers to VRAM from memory
quita_objetos:		; Las 23 fichas en blanco, y los cinco sprites sueltos
	ld hl,0e000h		;43bb   ; la altura de la nave
	ld b,017h		;43be   ; 23 fichas
una_ficha:
	ld a,01bh		;43c0   ; los 27 bytes que siguen a la altura
	ld (hl),0e0h		;43c2   ; altura 224: fuera de la pantalla
limpia_ficha:
	inc hl			;43c4
	ld (hl),000h		;43c5
	dec a			;43c7
	jr nz,limpia_ficha		;43c8
	inc hl			;43ca
	djnz una_ficha		;43cb
	ld de,0001ch		;43cd   ; de ficha en ficha
	ld b,005h		;43d0   ; las cinco de solo sprite, metidas entre variables
esconde_suelto:
	ld (hl),0e0h		;43d2   ; solo la altura: lo demas son variables del juego
	add hl,de			;43d4
	djnz esconde_suelto		;43d5
	ret			;43d7

; ----------------------------------------------------------------------
; DATOS registros_vdp: SCREEN 2, sprites de 16 x 16, nombres en 0x3800,
;   colores en 0x2000, dibujos en 0, atributos en 0x3B00, sprites en 0x1800,
;   fondo negro
;   0x43d8..0x43e0  (8 bytes)
DATA_registros_vdp:
	defb 002h,082h,00eh,0ffh,003h,076h,003h,001h	; 43d8  .....v..

; ======================================================================
; CODIGO 0x43e0..0x4673  (659 bytes)
; ======================================================================


cuadro:		; Enciende la pantalla, espera al cuadro, la apaga de interrupciones y pinta los sprites
	ld bc,0e201h		;43e0   ; registro 1: pantalla e interrupciones
	call 00047h		;43e3   ; BIOS WRTVDP - Writes data in the VDP-register
	halt			;43e6   ; hasta la interrupcion
	call sin_interrupcion		;43e7
	jp pinta_sprites		;43ea   ; y los sprites, mientras dura el borrado
cuadro_sin_sprites:
	ld bc,0e201h		;43ed
	call 00047h		;43f0   ; BIOS WRTVDP - Writes data in the VDP-register
	halt			;43f3   ; hasta la interrupcion
	call sin_interrupcion		;43f4
	jp parpadeo		;43f7
sin_interrupcion:
	ld bc,0c201h		;43fa   ; registro 1: pantalla si, interrupciones no
	jp 00047h		;43fd   ; BIOS WRTVDP - Writes data in the VDP-register
enciende_suelta:		; Enciende la pantalla; nadie la llama
	ld bc,0e201h		;4400   ; registro 1, con las interrupciones
	jp 00047h		;4403   ; BIOS WRTVDP - Writes data in the VDP-register
apaga_pantalla:
	ld bc,08001h		;4406   ; registro 1: ni pantalla ni interrupciones
	jp 00047h		;4409   ; BIOS WRTVDP - Writes data in the VDP-register
espera_a_oscuras:
	ld bc,0a001h		;440c   ; registro 1: interrupciones con la pantalla apagada
	call 00047h		;440f   ; BIOS WRTVDP - Writes data in the VDP-register
	halt			;4412   ; hasta la interrupcion
	jp sin_interrupcion		;4413
espera_e:		; E vueltas de 20.000 pasos
	push af			;4416
	push de			;4417
	ld de,04e20h		;4418   ; 20.000
vacio:
	dec de			;441b
	ld a,e			;441c
	or d			;441d
	jp nz,vacio		;441e
	pop de			;4421
	pop af			;4422
	dec e			;4423
	jp nz,espera_e		;4424
	ret			;4427

; ----------------------------------------------------------------------
; ===== MANDO =====
; ----------------------------------------------------------------------
lee_mando:		; Los botones del que juega, y su direccion
	ld hl,0e29ah		;4428   ; bit 0, juega el segundo; bit 1, son dos jugadores
	bit 0,(hl)		;442b   ; quien juega
	jr nz,mando_segundo		;442d   ; el segundo
	call mando_uno		;442f   ; el primero
	jp direccion_a_numero		;4432
mando_segundo:
	call mando_dos		;4435
	jp direccion_a_numero		;4438
lee_los_dos:		; Los botones de los dos a la vez, para los menus
	call mando_uno		;443b   ; los del primero
	ld a,(0e293h)		;443e   ; los botones: a cero, apretado
	bit 4,a		;4441   ; su disparo
	jr nz,guarda_primero		;4443
	res 6,a		;4445   ; bit 6 a cero: ha sido el primero
guarda_primero:
	ex af,af'			;4447   ; guarda los suyos
	call mando_dos		;4448   ; los del segundo
	ex af,af'			;444b
	ld hl,0e293h		;444c   ; los botones: a cero, apretado
	and (hl)			;444f   ; una direccion vale la de con cualquiera de los dos
	ld (hl),a			;4450
	jp direccion_a_numero		;4451
mando_uno:		; Cursores y mando 1; dispara la barra, GRAPH o cualquiera de los dos botones
	ld a,00fh		;4454   ; el registro 15 del PSG
	ld e,08fh		;4456   ; escoge el mando 1
	call 00093h		;4458   ; BIOS WRTPSG - Writes data to PSG-register
	ld a,00eh		;445b   ; el registro 14
	call 00096h		;445d   ; BIOS RDPSG - Reads value from PSG-register | los seis contactos
	bit 5,a		;4460   ; el segundo boton
	jr nz,guarda_mando1		;4462
	res 4,a		;4464   ; vale por el primero
guarda_mando1:
	ld (0e293h),a		;4466   ; los botones: a cero, apretado
	ld d,0ffh		;4469   ; nada apretado
	ld a,008h		;446b   ; la fila 8 del teclado
	call 00141h		;446d   ; BIOS SNSMAT - Returns the value of the specified line from the keyboard matrix
	bit 0,a		;4470   ; la barra
	jr z,tecla_disparo1		;4472
	ld a,006h		;4474   ; la fila 6
	call 00141h		;4476   ; BIOS SNSMAT - Returns the value of the specified line from the keyboard matrix
	bit 2,a		;4479   ; GRAPH
	jr nz,direccion1		;447b
tecla_disparo1:
	res 4,d		;447d   ; disparo
direccion1:
	ld a,008h		;447f   ; otra vez la fila 8
	call 00141h		;4481   ; BIOS SNSMAT - Returns the value of the specified line from the keyboard matrix
	bit 5,a		;4484   ; cursor arriba
	jr nz,mira_abajo1		;4486
	res 0,d		;4488   ; bit 0, arriba
mira_abajo1:
	bit 6,a		;448a   ; cursor abajo
	jr nz,mira_izquierda1		;448c
	res 1,d		;448e   ; bit 1, abajo
mira_izquierda1:
	bit 4,a		;4490   ; cursor izquierda
	jr nz,mira_derecha1		;4492
	res 2,d		;4494   ; bit 2, izquierda
mira_derecha1:
	bit 7,a		;4496   ; cursor derecha
	jr nz,junta_mando		;4498
	res 3,d		;449a   ; bit 3, derecha
junta_mando:
	ld a,d			;449c   ; lo del teclado
	ld hl,0e293h		;449d   ; los botones: a cero, apretado
	and (hl)			;44a0   ; mas lo del mando
	or 0e0h		;44a1   ; los tres bits altos, sin apretar
	ld (hl),a			;44a3
	ret			;44a4
mando_dos:		; Teclas E, S, F y X y mando 2; disparan TAB, CTRL o cualquiera de los dos botones
	ld a,00fh		;44a5   ; el registro 15 del PSG
	ld e,0cfh		;44a7   ; escoge el mando 2
	call 00093h		;44a9   ; BIOS WRTPSG - Writes data to PSG-register
	ld a,00eh		;44ac   ; el registro 14
	call 00096h		;44ae   ; BIOS RDPSG - Reads value from PSG-register
	bit 5,a		;44b1   ; el segundo boton
	jr nz,guarda_mando2		;44b3
	res 4,a		;44b5   ; vale por el primero
guarda_mando2:
	ld (0e293h),a		;44b7   ; los botones: a cero, apretado
	ld d,0ffh		;44ba   ; nada apretado
	ld a,007h		;44bc   ; la fila 7
	call 00141h		;44be   ; BIOS SNSMAT - Returns the value of the specified line from the keyboard matrix
	bit 3,a		;44c1   ; TAB
	jr z,tecla_disparo2		;44c3
	ld a,006h		;44c5   ; la fila 6
	call 00141h		;44c7   ; BIOS SNSMAT - Returns the value of the specified line from the keyboard matrix
	bit 1,a		;44ca   ; CTRL
	jr nz,direccion2		;44cc
tecla_disparo2:
	res 4,d		;44ce   ; disparo
direccion2:
	ld a,003h		;44d0   ; la fila 3
	call 00141h		;44d2   ; BIOS SNSMAT - Returns the value of the specified line from the keyboard matrix
	bit 2,a		;44d5   ; la E
	jr nz,mira_derecha2		;44d7
	res 0,d		;44d9   ; arriba
mira_derecha2:
	bit 3,a		;44db   ; la F
	jr nz,mira_izquierda2		;44dd
	res 3,d		;44df   ; derecha
mira_izquierda2:
	ld a,005h		;44e1   ; la fila 5
	call 00141h		;44e3   ; BIOS SNSMAT - Returns the value of the specified line from the keyboard matrix
	bit 0,a		;44e6   ; la S
	jr nz,mira_abajo2		;44e8
	res 2,d		;44ea   ; izquierda
mira_abajo2:
	bit 5,a		;44ec   ; la X
	jr nz,junta_mando		;44ee
	res 1,d		;44f0   ; abajo
	jr junta_mando		;44f2
direccion_a_numero:		; De los cuatro contactos a un numero de 0 a 8: 4 es quieto, +1 arriba, -1 abajo, -3 izquierda, +3 derecha
	ld hl,0e293h		;44f4   ; los botones: a cero, apretado
	ld c,(hl)			;44f7
	ld a,004h		;44f8   ; el centro
	bit 0,c		;44fa   ; arriba
	jr nz,resta_abajo		;44fc
	add a,001h		;44fe   ; hacia arriba
resta_abajo:
	bit 1,c		;4500   ; abajo
	jr nz,resta_izquierda		;4502
	sub 001h		;4504   ; hacia abajo
resta_izquierda:
	bit 2,c		;4506   ; izquierda
	jr nz,suma_derecha		;4508
	sub 003h		;450a   ; hacia la izquierda
suma_derecha:
	bit 3,c		;450c   ; derecha
	jr nz,guarda_direccion		;450e
	add a,003h		;4510   ; hacia la derecha
guarda_direccion:
	ld (0e28dh),a		;4512   ; la direccion apretada: 4, ninguna
	ret			;4515

; ----------------------------------------------------------------------
; ===== UTILES =====
; ----------------------------------------------------------------------
salta_por_tabla:		; Salta a la rutina A de la tabla HL
	add a,a			;4516   ; dos bytes por rutina
	ld e,a			;4517
	ld d,000h		;4518
	add hl,de			;451a
	ld e,(hl)			;451b   ; su direccion
	inc hl			;451c
	ld d,(hl)			;451d
	ex de,hl			;451e
	jp (hl)			;451f   ; a ella
dos_cifras:		; Escribe A con dos cifras en la VRAM de HL; con 0xFF escribe FINISH, que son tres letras dobles
	cp 0ffh		;4520   ; despues del final la fase es 0xFF
	jr z,fase_ninguna		;4522
	ld c,0ffh		;4524   ; las decenas, una de menos
	ld b,00ah		;4526
cuenta_decenas:
	sub b			;4528
	inc c			;4529
	jr nc,cuenta_decenas		;452a   ; hasta pasarse
	add a,b			;452c   ; devuelve la ultima
	ld b,a			;452d
	ld a,c			;452e
	or a			;452f   ; sin decenas
	call z,decena_en_blanco		;4530   ; un blanco en su sitio
	add a,030h		;4533   ; el codigo del 0
	call 0004dh		;4535   ; BIOS WRTVRM - Writes data in VRAM
	inc hl			;4538   ; a la derecha, las unidades
	ld a,030h		;4539
	add a,b			;453b
	jp 0004dh		;453c   ; BIOS WRTVRM - Writes data in VRAM
decena_en_blanco:
	ld a,0f0h		;453f   ; 0xF0 + 0x30 = 0x20, el blanco
	ret			;4541
fase_ninguna:
	call 00053h		;4542   ; BIOS SETWRT - Enables VDP to write | donde escribir
	ld a,(00007h)		;4545   ; el puerto del VDP, de la BIOS
	ld c,a			;4548
	ld a,03ah		;4549   ; "FINISH": las letras 0x3A, 0x3B y 0x3C
	out (c),a		;454b
	inc a			;454d
	ex (sp),hl			;454e   ; tiempo para el VDP
	ex (sp),hl			;454f
	out (c),a		;4550
	inc a			;4552
	ex (sp),hl			;4553   ; tiempo para el VDP
	ex (sp),hl			;4554
	out (c),a		;4555
	ret			;4557
blancos:		; B blancos desde HL
	call 00053h		;4558   ; BIOS SETWRT - Enables VDP to write | donde escribir
	ld a,(00007h)		;455b   ; el puerto del VDP, de la BIOS
	ld c,a			;455e
un_blanco:
	ld a,020h		;455f
	nop			;4561   ; tiempo para el VDP
	out (c),a		;4562
	djnz un_blanco		;4564
	ret			;4566
multiplica_suelta:		; HL = A por E; nadie la llama
	ld d,000h		;4567   ; DE, el multiplicando
	ld l,d			;4569
	ld h,a			;456a   ; el multiplicador, arriba
	add hl,hl			;456b   ; un bit cada vez
	jr nc,mult_2		;456c
	add hl,de			;456e   ; suma si salia un uno
mult_2:
	add hl,hl			;456f
	jr nc,mult_3		;4570
	add hl,de			;4572
mult_3:
	add hl,hl			;4573
	jr nc,mult_4		;4574
	add hl,de			;4576
mult_4:
	add hl,hl			;4577
	jr nc,mult_5		;4578
	add hl,de			;457a
mult_5:
	add hl,hl			;457b
	jr nc,mult_6		;457c
	add hl,de			;457e
mult_6:
	add hl,hl			;457f
	jr nc,mult_7		;4580
	add hl,de			;4582
mult_7:
	add hl,hl			;4583
	jr nc,mult_8		;4584
	add hl,de			;4586
mult_8:
	add hl,hl			;4587
	jr nc,mult_fin		;4588
	add hl,de			;458a
mult_fin:
	ret			;458b
divide:		; L = HL entre E, ocho vueltas escritas una detras de otra
	ld a,h			;458c   ; el resto, en A
	sla l		;458d   ; un bit del dividendo
	rl a		;458f   ; al resto
	inc l			;4591   ; cabe, de entrada
	sub e			;4592   ; resta el divisor
	jr nc,div_2		;4593   ; cabia
	add a,e			;4595   ; no cabia: lo devuelve
	dec l			;4596   ; y quita el uno
div_2:
	sla l		;4597
	rl a		;4599
	inc l			;459b
	sub e			;459c
	jr nc,div_3		;459d
	add a,e			;459f
	dec l			;45a0
div_3:
	sla l		;45a1
	rl a		;45a3
	inc l			;45a5
	sub e			;45a6
	jr nc,div_4		;45a7
	add a,e			;45a9
	dec l			;45aa
div_4:
	sla l		;45ab
	rl a		;45ad
	inc l			;45af
	sub e			;45b0
	jr nc,div_5		;45b1
	add a,e			;45b3
	dec l			;45b4
div_5:
	sla l		;45b5
	rl a		;45b7
	inc l			;45b9
	sub e			;45ba
	jr nc,div_6		;45bb
	add a,e			;45bd
	dec l			;45be
div_6:
	sla l		;45bf
	rl a		;45c1
	inc l			;45c3
	sub e			;45c4
	jr nc,div_7		;45c5
	add a,e			;45c7
	dec l			;45c8
div_7:
	sla l		;45c9
	rl a		;45cb
	inc l			;45cd
	sub e			;45ce
	jr nc,div_8		;45cf
	add a,e			;45d1
	dec l			;45d2
div_8:
	sla l		;45d3
	rl a		;45d5
	inc l			;45d7
	sub e			;45d8
	jr nc,div_fin		;45d9
	add a,e			;45db
	dec l			;45dc
div_fin:
	ret			;45dd
sortea_menos_de:		; A = numero al azar menor que A
	push de			;45de
	ld d,a			;45df   ; el tope
	call azar		;45e0   ; dos bytes al azar
	ld a,l			;45e3
recorta:
	cp d			;45e4   ; ya es menor
	jr nc,resta_tope		;45e5
	pop de			;45e7
	ret			;45e8
resta_tope:
	sub d			;45e9
	jr recorta		;45ea
azar:		; Dos bytes al azar en HL, revueltos con el registro R
	ld a,r		;45ec   ; R cambia con cada instruccion
	ld hl,(0e28eh)		;45ee   ; la semilla del sorteo
	add a,h			;45f1   ; mezcla el alto
	ld h,a			;45f2
	add a,l			;45f3   ; y el bajo
	ld l,h			;45f4
	ld h,a			;45f5
	rlc h		;45f6   ; da un giro a cada uno
	rrc l		;45f8
	ld (0e28eh),hl		;45fa   ; la semilla del sorteo
	ret			;45fd
memoria_a_cero:
	ld hl,03b00h		;45fe   ; los atributos de los cuatro primeros sprites
	ld b,008h		;4601   ; ocho parejas
tapa_marcador:		; Cuatro sprites transparentes en la linea 0: gastan los cuatro por linea y nada pisa el marcador
	push bc			;4603
	ld a,0ffh		;4604   ; altura -1, y dibujo
	call 0004dh		;4606   ; BIOS WRTVRM - Writes data in VRAM
	inc hl			;4609
	xor a			;460a   ; columna 0, y color transparente
	call 0004dh		;460b   ; BIOS WRTVRM - Writes data in VRAM
	inc hl			;460e
	pop bc			;460f
	djnz tapa_marcador		;4610
	call lee_los_dos		;4612   ; mira los botones
	ld a,(0e293h)		;4615   ; los botones: a cero, apretado
	bit 4,a		;4618   ; el disparo apretado al encender...
	jr z,sigue_memoria		;461a   ; ...salta a la instruccion siguiente: no hace nada
sigue_memoria:
	ld a,001h		;461c   ; el boton tiene que soltarse antes de valer
	ld (0e2b3h),a		;461e   ; para que un boton apretado valga una vez
	ld hl,0e000h		;4621   ; las variables
	ld de,0e001h		;4624   ; la columna de la nave
	ld bc,003b0h		;4627   ; 945 bytes
	ld (hl),000h		;462a
	ldir		;462c   ; a cero
	ld de,0e3b0h		;462e   ; la firma "PACGK", en 0xE3B0; nadie la lee
	ld hl,04673h		;4631
	ld bc,00005h		;4634
	ldir		;4637
	ld hl,04678h		;4639   ; la clasificacion de fabrica
	ld de,0e2e8h		;463c   ; a su sitio
	ld bc,00028h		;463f   ; cinco puestos de ocho bytes
	ldir		;4642
	ld a,024h		;4644   ; nivel easy: una oleada cada 36 cuadros
	ld (0e2b2h),a		;4646   ; el nivel: 36, easy; 20, hard
	xor a			;4649   ; desde la fase 1
	ld (0e2d4h),a		;464a   ; la fase, desde cero
	ld (0e29fh),a		;464d   ; la fase del otro jugador
	ld de,03d00h		;4650   ; la clasificacion se guarda en la VRAM, en 0x3D00
	ld hl,0e2ebh		;4653   ; desde la fase del primero: los puntos del primero se quedan en 0xE2E8
	ld bc,00025h		;4656   ; 37 bytes
	call 0005ch		;4659   ; BIOS LDIRVM - Block transfers to VRAM from memory
	ld hl,0e2e8h		;465c   ; el record, los puntos del primero
	ld de,0e2b5h		;465f   ; el record
	ld bc,00003h		;4662
	ldir		;4665
	ld de,03d30h		;4667   ; y los datos del segundo jugador
	ld hl,0e2c0h		;466a   ; los puntos
	ld bc,00018h		;466d   ; 24 bytes
	jp 0005ch		;4670   ; BIOS LDIRVM - Block transfers to VRAM from memory

; ----------------------------------------------------------------------
; DATOS firma: "PACGK": se copia a 0xE3B0 y no la lee nadie
;   0x4673..0x4678  (5 bytes)
DATA_firma:
	defb 050h,041h,043h,047h,04bh	; 4673

; ----------------------------------------------------------------------
; DATOS clasificacion_de_fabrica: Cinco puestos: puntos (tres bytes BCD, el
;   bajo primero, sin el ultimo cero), fase, longitud y tres letras. TAF, HIR,
;   OSH, IMA y PAC
;   0x4678..0x46a0  (40 bytes)
DATA_clasificacion_de_fabrica:
	defb 000h,030h,000h,000h,003h,054h,041h,046h	; 4678  .0...TAF
	defb 000h,028h,000h,000h,003h,048h,049h,052h	; 4680  .(...HIR
	defb 000h,020h,000h,000h,003h,04fh,053h,048h	; 4688  . ...OSH
	defb 000h,018h,000h,000h,003h,049h,04dh,041h	; 4690  .....IMA
	defb 000h,010h,000h,000h,003h,050h,041h,043h	; 4698  .....PAC

; ======================================================================
; CODIGO 0x46a0..0x473c  (156 bytes)
; ======================================================================



; ----------------------------------------------------------------------
; ===== PUNTOS, VIDAS Y MARCADORES =====
; ----------------------------------------------------------------------
pinta_puntos:
	ld hl,0e2c2h		;46a0   ; los puntos, cifras altas
	ld de,03822h		;46a3   ; debajo de 1UP
pinta_bcd:		; Tres bytes BCD de HL hacia atras, en la VRAM de DE, con blancos delante
	ex de,hl			;46a6
	call 00053h		;46a7   ; BIOS SETWRT - Enables VDP to write | donde escribir
	ex de,hl			;46aa
	ld b,003h		;46ab   ; tres bytes, seis cifras
	ld a,(00007h)		;46ad   ; el puerto del VDP, de la BIOS
	ld c,a			;46b0
	xor a			;46b1   ; todavia ninguna cifra
	ld (0e28ch),a		;46b2   ; si ya ha salido una cifra que no es cero
dos_cifras_bcd:
	ld a,(hl)			;46b5
	rrca			;46b6   ; la cifra alta
	rrca			;46b7
	rrca			;46b8
	rrca			;46b9
	call una_cifra		;46ba
	ld a,(hl)			;46bd
	call una_cifra		;46be
	dec hl			;46c1   ; del alto al bajo
	djnz dos_cifras_bcd		;46c2
	ret			;46c4
una_cifra:
	and 00fh		;46c5
	jr nz,cifra_normal		;46c7   ; no es cero: se escribe
	ld a,(0e28ch)		;46c9   ; si ya ha salido una cifra que no es cero
	or a			;46cc
	jr nz,cero_dentro		;46cd   ; ya ha salido alguna
	ld a,020h		;46cf   ; si no, un blanco
	jr saca_cifra		;46d1
cero_dentro:
	xor a			;46d3   ; un cero de verdad
cifra_normal:
	add a,030h		;46d4   ; el codigo del 0
	ld (0e28ch),a		;46d6   ; desde ahora los ceros se escriben
saca_cifra:
	out (c),a		;46d9
	ret			;46db
puntos_menos_record:		; Acarreo si los puntos no llegan al record
	ld de,0e2c0h		;46dc   ; los puntos
	ld hl,0e2b5h		;46df   ; el record
	ld b,003h		;46e2   ; tres bytes
	or a			;46e4
compara_record:
	ld a,(de)			;46e5
	sbc a,(hl)			;46e6
	inc hl			;46e7
	inc de			;46e8
	djnz compara_record		;46e9
	ret			;46eb
record_al_marcador:		; Si se ha pasado el record, lo escribe con los puntos
	call puntos_menos_record		;46ec
	ret c			;46ef   ; no llegan
	ld hl,0e2c2h		;46f0   ; los puntos, cifras altas
	ld de,0382bh		;46f3   ; debajo de HI-SCORE
	jp pinta_bcd		;46f6
pinta_record:
	ld de,0382bh		;46f9
	ld hl,0e2b7h		;46fc   ; el record, sus dos cifras altas
	jp pinta_bcd		;46ff
suma_puntos:		; Los puntos de la clase C (tabla 0x473C)
	ld a,(0e2cdh)		;4702   ; bit 0, demostracion; bit 7, hay que hacer la entrada
	cp 001h		;4705   ; en la demostracion no se suman
	ret z			;4707
	ld a,c			;4708   ; tres bytes por clase
	add a,a			;4709
	add a,c			;470a
	ld c,a			;470b
	ld b,000h		;470c
	ld hl,0473ch		;470e   ; la tabla
	add hl,bc			;4711
	ld de,0e2c0h		;4712   ; los puntos
	ld a,(de)			;4715
	add a,(hl)			;4716   ; cifra a cifra, en BCD
	daa			;4717
	ld (de),a			;4718
	inc de			;4719
	inc hl			;471a
	ld a,(de)			;471b
	adc a,(hl)			;471c
	daa			;471d
	ld (de),a			;471e
	inc de			;471f
	inc hl			;4720
	ld a,(de)			;4721
	adc a,(hl)			;4722
	daa			;4723
	ld (de),a			;4724
puntos_al_marcador:
	call c,puntos_al_tope		;4725   ; si se pasa, se queda en 9.999.990
	call pinta_puntos		;4728   ; los puntos
	call mira_vida_extra		;472b   ; mira si hay vida
	jp record_al_marcador		;472e
puntos_al_tope:
	ld hl,0e2c0h		;4731   ; los puntos
	ld a,099h		;4734   ; lleno de nueves
	ld (hl),a			;4736
	inc hl			;4737
	ld (hl),a			;4738
	inc hl			;4739
	ld (hl),a			;473a
	ret			;473b

; ----------------------------------------------------------------------
; DATOS tabla_puntos: Lo que vale cada clase, sin el ultimo cero, en BCD y el
;   bajo primero
;   0x473c..0x4772  (54 bytes)
DATA_tabla_puntos:
	defb 000h,000h,000h	; 473c
	defb 012h,000h,000h	; 473f
	defb 009h,000h,000h	; 4742
	defb 015h,000h,000h	; 4745
	defb 005h,000h,000h	; 4748
	defb 020h,000h,000h	; 474b
	defb 010h,000h,000h	; 474e
	defb 008h,000h,000h	; 4751
	defb 003h,000h,000h	; 4754
	defb 050h,000h,000h	; 4757
	defb 060h,000h,000h	; 475a
	defb 000h,002h,000h	; 475d
	defb 000h,001h,000h	; 4760
	defb 030h,000h,000h	; 4763
	defb 000h,010h,000h	; 4766
	defb 001h,000h,000h	; 4769
	defb 096h,005h,000h	; 476c
	defb 000h,050h,000h	; 476f

; ======================================================================
; CODIGO 0x4772..0x4826  (180 bytes)
; ======================================================================


pinta_1up:		; Que jugador es
	ld a,(0e29ah)		;4772   ; bit 0, juega el segundo; bit 1, son dos jugadores
	bit 0,a		;4775   ; quien juega
	jr nz,es_2up		;4777
	ld hl,04826h		;4779   ; "1UP"
	jr pinta_quien		;477c
es_2up:
	ld hl,0482ah		;477e   ; "2UP"
pinta_quien:
	ld de,03805h		;4781
	jp pon_texto		;4784
marcador:		; Las dos lineas de arriba y la de abajo
	ld de,0380ah		;4787   ; la primera linea
	ld hl,0482eh		;478a   ; "HI-SCORE BARRIER"
	call pon_texto		;478d
	call pinta_1up		;4790
	call ceros_finales		;4793   ; el cero que llevan detras los puntos
	ld de,03ae2h		;4796   ; la linea de abajo
	ld hl,0486ch		;4799   ; "FIRE", las 16 casillas y "act"
	call pon_texto		;479c
	ld a,(0e2a7h)		;479f   ; la casilla encendida de la barra FIRE
	ld e,a			;47a2
	ld d,000h		;47a3
	ld hl,03ae7h		;47a5   ; la primera casilla
	add hl,de			;47a8
	ld a,0eeh		;47a9   ; encendida
	call 0004dh		;47ab   ; BIOS WRTVRM - Writes data in VRAM
	ld a,(0e2d4h)		;47ae   ; la fase
	inc a			;47b1   ; se cuenta desde uno
	cp 0ffh		;47b2   ; la 0xFF no se escribe
	jr z,resto_marcador		;47b4
	ld hl,03afbh		;47b6   ; detras de "act"
	call dos_cifras		;47b9
	ld hl,03afdh		;47bc
	ld a,020h		;47bf
	call 0004dh		;47c1   ; BIOS WRTVRM - Writes data in VRAM
resto_marcador:
	call pinta_vidas		;47c4   ; las vidas
	call pinta_puntos		;47c7   ; los puntos
	call pinta_record		;47ca   ; el record
	jp record_al_marcador		;47cd
ceros_finales:		; Los puntos llevan un cero pintado detras
	ld hl,03828h		;47d0   ; el de los puntos
	ld a,030h		;47d3
	call 0004dh		;47d5   ; BIOS WRTVRM - Writes data in VRAM
	ld hl,03831h		;47d8   ; el del record
	ld a,030h		;47db
	jp 0004dh		;47dd   ; BIOS WRTVRM - Writes data in VRAM
marcador_menu:		; Los puntos de los dos
	ld hl,0483fh		;47e0   ; "1UP HI-SCORE 2UP"
	ld de,03804h		;47e3
	call pon_texto		;47e6
	call ceros_finales		;47e9
	ld hl,04856h		;47ec   ; "act act"
	ld de,03844h		;47ef
	call pon_texto		;47f2
	call pinta_puntos		;47f5
	call pinta_record		;47f8
	ld a,(0e2d4h)		;47fb   ; la fase, desde cero
	inc a			;47fe
	ld hl,03847h		;47ff   ; la fase del primero
	call dos_cifras		;4802
	call cambia_jugador		;4805   ; trae los datos del segundo
	ld hl,0383ah		;4808   ; su cero
	ld a,030h		;480b
	call 0004dh		;480d   ; BIOS WRTVRM - Writes data in VRAM
	ld hl,0e2c2h		;4810   ; sus puntos
	ld de,03834h		;4813
	call pinta_bcd		;4816
	ld a,(0e2d4h)		;4819   ; la fase, desde cero
	inc a			;481c
	ld hl,03859h		;481d   ; su fase
	call dos_cifras		;4820
	jp cambia_jugador		;4823   ; y los devuelve

; ----------------------------------------------------------------------
; DATOS textos_marcador: "1UP", "2UP", "HI-SCORE BARRIER", " 1UP  HI-SCORE
;   2UP", "act  act" y " FIRE" con sus casillas: longitud y letras
;   0x4826..0x4886  (96 bytes)
DATA_textos_marcador:
	defb 003h,031h,055h,050h	; 4826
	defb 003h,032h,055h,050h	; 482a
	defb 010h,048h,049h,03dh,053h,043h,04fh,052h,045h,020h,042h,041h,052h,052h,049h,045h,052h	; 482e  .HI=SCORE BARRIER
	defb 016h,020h,031h,055h,050h,020h,020h,048h,049h,03dh,053h,043h,04fh,052h,045h,020h,020h,020h,020h,020h,032h,055h,050h	; 483f  . 1UP  HI=SCORE     2UP
	defb 015h,061h,063h,074h,020h,020h,020h,020h,020h,020h,020h,020h,020h,020h,020h,020h,020h,020h,020h,061h,063h,074h	; 4856  .act               act
	defb 019h,020h,046h,049h,052h,045h,0efh,0efh,0efh,0efh,0efh,0efh,0efh,0efh,0efh,0efh,0efh,0efh,0efh,0efh,0efh,0efh,020h,061h,063h,074h	; 486c  . FIRE................ act

; ======================================================================
; CODIGO 0x4886..0x4a9d  (535 bytes)
; ======================================================================


pinta_barrera:		; Cuatro letras de ocho rayas
	ld a,(0e2adh)		;4886   ; la barrera, de 0 a 32
	ld b,004h		;4889   ; cuatro letras
	ld c,a			;488b
	ld d,018h		;488c   ; la ultima empieza a contar en 24
	ld hl,0381dh		;488e   ; por la derecha
una_letra_barrera:
	ld a,c			;4891
	sub d			;4892   ; lo que le toca a esta
	jr nc,tope_barrera		;4893
	xor a			;4895   ; nada
tope_barrera:
	cp 008h		;4896   ; como mucho, ocho
	jr c,saca_barrera		;4898
	ld a,008h		;489a
saca_barrera:
	cpl			;489c   ; las letras 0xF7 a 0xFF: de llena a vacia
	call 0004dh		;489d   ; BIOS WRTVRM - Writes data in VRAM
	dec hl			;48a0
	ld a,d			;48a1
	sub 008h		;48a2   ; la de su izquierda
	ld d,a			;48a4
	djnz una_letra_barrera		;48a5
	ret			;48a7
pinta_vidas:		; Las naves de reserva, seis como mucho
	ld b,00eh		;48a8   ; borra las que hubiera
	ld hl,03832h		;48aa
	call blancos		;48ad
	ld a,(0e2c5h)		;48b0   ; las vidas
	or a			;48b3
	ret z			;48b4
	cp 007h		;48b5   ; siete vidas caben
	jr c,naves_reserva		;48b7
	ld a,007h		;48b9
naves_reserva:
	ld hl,03833h		;48bb
una_nave:
	cp 001h		;48be   ; la que se juega no se pinta
	ret z			;48c0
	ld b,a			;48c1
	ld a,0f5h		;48c2   ; una nave son dos letras: 0xF5
	call 0004dh		;48c4   ; BIOS WRTVRM - Writes data in VRAM
	inc hl			;48c7
	ld a,0f6h		;48c8   ; y 0xF6
	call 0004dh		;48ca   ; BIOS WRTVRM - Writes data in VRAM
	inc hl			;48cd
	ld a,b			;48ce
	dec a			;48cf
	jr una_nave		;48d0
mira_vida_extra:		; A los 30.000 puntos, a los 80.000 y cada 80.000
	ld de,0e2c0h		;48d2   ; los puntos
	ld hl,0e2cah		;48d5   ; los puntos de la proxima vida
	or a			;48d8
	ld b,003h		;48d9   ; tres bytes
compara_extra:
	ld a,(de)			;48db
	sbc a,(hl)			;48dc
	inc hl			;48dd
	inc de			;48de
	djnz compara_extra		;48df
	ret c			;48e1   ; aun no llega
	ld hl,0e2cch		;48e2   ; los puntos de la proxima vida, cifras altas
	ld a,(hl)			;48e5
	dec hl			;48e6   ; la primera tiene las cifras altas a cero
	or a			;48e7
	ld a,(hl)			;48e8
	jr nz,extra_siguiente		;48e9
	cp 030h		;48eb   ; y las del medio a 30
	jr nz,extra_siguiente		;48ed
	ld (hl),080h		;48ef   ; la segunda, a los 80.000
	jp vida_mas		;48f1   ; una vida mas
extra_siguiente:
	add a,080h		;48f4   ; 80.000 mas
	daa			;48f6
	ld (hl),a			;48f7
	inc hl			;48f8
	ld a,(hl)			;48f9
	adc a,000h		;48fa   ; con su acarreo
	daa			;48fc
	ld (hl),a			;48fd
	jp vida_mas		;48fe
datos_nuevos:		; Una partida nueva para el que juega
	ld a,003h		;4901   ; tres vidas
	ld (0e2c5h),a		;4903   ; las vidas
	ld a,030h		;4906   ; la primera vida extra, a los 30.000 puntos
	ld (0e2cbh),a		;4908   ; los puntos de la proxima vida, cifras del medio
	xor a			;490b
	ld (0e2d3h),a		;490c   ; a cero lo de la fase
	ld (0e2c0h),a		;490f   ; y los puntos
	ld (0e2c1h),a		;4912   ; los puntos, cifras del medio
	ld (0e2c2h),a		;4915   ; los puntos, cifras altas
	ld (0e2cch),a		;4918   ; los puntos de la proxima vida, cifras altas
	ld (0e2cah),a		;491b   ; los puntos de la proxima vida
	ld (0e2d2h),a		;491e   ; por donde va la lista de premios
	ld (0e2c4h),a		;4921   ; con otra cosa que cero, ni fondo ni oleadas
	ld (0e2d1h),a		;4924   ; el arma que da la vida escondida
	ld (0e2d0h),a		;4927   ; lo que ha pasado: 0, muerto; 1, fin; 2, acabada la lista; 3, fuera la musica; 4, fase hecha; 5, contada la barrera
	ld (0e2c3h),a		;492a   ; las dos cifras de los puntos al acabar la fase anterior
	inc a			;492d   ; y a uno lo que cuenta hacia atras
	ld (0e2c8h),a		;492e   ; las veces que le quedan al grupo
	ld (0e2c9h),a		;4931   ; los que le quedan al grupo
	ld (0e2c6h),a		;4934   ; las veces que se repite cada grupo
	ld (0e2c7h),a		;4937   ; cuantos lleva cada grupo
	ld (0e288h),a		;493a
	ld hl,0e2e8h		;493d   ; el record, el primero de la clasificacion
	ld de,0e2b5h		;4940   ; el record
	ld bc,00003h		;4943
	ldir		;4946
	ld hl,0e2cdh		;4948   ; bit 0, demostracion; bit 7, hay que hacer la entrada
	ld a,(0e2e6h)		;494b   ; CONTINUE
	or a			;494e
	jr nz,sigue_datos		;494f   ; sigue en la fase en la que se quedo
	xor a			;4951
	ld (0e2d4h),a		;4952   ; GAME START: la fase 1
	ld (0e29fh),a		;4955   ; la fase del otro jugador
sigue_datos:
	res 0,(hl)		;4958   ; ya no es demostracion
	call lista_de_la_fase		;495a   ; la lista de la fase
	ld hl,0428bh		;495d
	call salta_por_tabla		;4960
	jp pinta_puntos		;4963
nave_nueva:		; Barrera llena y arma 0
	call quita_objetos		;4966
	ld a,020h		;4969   ; 32
	ld (0e2adh),a		;496b   ; la barrera, de 0 a 32
	call pinta_barrera		;496e
	call pinta_vidas		;4971
	xor a			;4974   ; ningun 1 cogido
	ld (0e29ch),a		;4975   ; los 1 cogidos seguidos
	ld (0e2abh),a		;4978   ; los derribos desde el ultimo premio
	ld (0e291h),a		;497b   ; el arma 0
	ld (0e2a7h),a		;497e   ; la primera casilla
	ld (0e29bh),a		;4981   ; cuantos objetos hay (en el modo de prueba, el sonido elegido)
prepara_fase:		; Escenario, entrada y musica
	ld a,001h		;4984   ; la primera oleada, en el primer cuadro
	ld (0e2d3h),a		;4986   ; los cuadros que faltan para la proxima oleada
	ld a,(0e2d4h)		;4989   ; la fase, desde cero
	ld l,a			;498c
	ld h,000h		;498d
	ld de,0429dh		;498f   ; el escenario de cada fase
	add hl,de			;4992
	ld a,(hl)			;4993
	ld (0e2bbh),a		;4994   ; el escenario
	ld a,(0e2d0h)		;4997   ; lo que ha pasado: 0, muerto; 1, fin; 2, acabada la lista; 3, fuera la musica; 4, fase hecha; 5, contada la barrera
	and 004h		;499a   ; de lo pasado solo queda si se habia acabado la lista
	ld (0e2d0h),a		;499c   ; lo que ha pasado: 0, muerto; 1, fin; 2, acabada la lista; 3, fuera la musica; 4, fase hecha; 5, contada la barrera
	xor a			;499f   ; ningun disparo en el aire
	ld (0e290h),a		;49a0   ; los huecos de disparo ocupados, un bit cada uno
	ld (0e2b9h),a		;49a3   ; con choques
	dec a			;49a6   ; sin bocas de fuerte
	ld (0e2e7h),a		;49a7   ; las bocas del fuerte que quedan
	ld a,(0e2cdh)		;49aa   ; bit 0, demostracion; bit 7, hay que hacer la entrada
	bit 7,a		;49ad   ; hay que hacer la entrada
	jr nz,con_entrada		;49af
	ld a,001h		;49b1   ; la nave, tipo 1
	jr pone_nave		;49b3
con_entrada:
	res 7,a		;49b5   ; solo una vez
	ld (0e2cdh),a		;49b7   ; bit 0, demostracion; bit 7, hay que hacer la entrada
	xor a			;49ba
	ld (0e2d4h),a		;49bb   ; y siempre en la fase 1
	ld a,085h		;49be   ; tipo 0x85, la nave que entra
pone_nave:
	ld (0e004h),a		;49c0   ; el tipo de la nave
	ld a,(0e2d4h)		;49c3   ; la fase, desde cero
	cp 020h		;49c6   ; pasada la 32, el final
	jr z,el_final		;49c8
	call marcador		;49ca   ; los marcadores
	ld a,(0e2bbh)		;49cd   ; el escenario
	call dibujos_del_fondo		;49d0   ; los dibujos del fondo
	ld a,(0e2bbh)		;49d3   ; el escenario
	ld hl,0426fh		;49d6
	call salta_por_tabla		;49d9   ; sus filas, y la musica
	ld hl,0e2e5h		;49dc   ; un aviso que nadie mira
	res 4,(hl)		;49df   ; un aviso que nadie mira
	ret			;49e1

; ----------------------------------------------------------------------
; ===== EL FINAL =====
; ----------------------------------------------------------------------
el_final:		; Se llega al pasar de la fase 32
	pop bc			;49e2   ; no vuelve al que llamo
	call silencio		;49e3   ; calla la musica
	ld a,0feh		;49e6   ; fase 0xFE: al empezar otra, desde la primera
	ld (0e2d4h),a		;49e8   ; la fase, desde cero
	call borra_campo		;49eb
	ld hl,04b55h		;49ee   ; "LEFT FIGHTER AS 10000pts"
	ld de,03964h		;49f1
	call pon_texto		;49f4
paga_vidas:		; 10.000 puntos por cada vida que queda
	ld hl,0e2c5h		;49f7   ; las vidas
	dec (hl)			;49fa   ; una menos
	ld c,00eh		;49fb   ; clase 14: 10.000
	call suma_puntos		;49fd
	ld a,(0e2c5h)		;4a00   ; las vidas
	or a			;4a03
	jr z,empieza_final		;4a04   ; ya no quedan
	call pinta_vidas		;4a06
	ld bc,00032h		;4a09   ; 50 cuadros
	call espera_bc		;4a0c   ; o hasta que se dispare
	jr paga_vidas		;4a0f
empieza_final:
	ld bc,000c8h		;4a11   ; 200 cuadros
	call espera_bc		;4a14
	call dibujos_titulo		;4a17   ; los dibujos del titulo
	ld a,(0e2b2h)		;4a1a   ; el nivel: 36, easy; 20, hard
	cp 014h		;4a1d   ; nivel hard
	jr nz,final_easy		;4a1f
	ld hl,04b2fh		;4a21   ; el texto que solo se ve en hard
	jr linea_final		;4a24
final_easy:
	ld hl,04a9dh		;4a26   ; el de los creditos
linea_final:		; Una linea del final cada 16 cuadros
	ld e,(hl)			;4a29
	inc hl			;4a2a
	ld a,(hl)			;4a2b
	ld d,a			;4a2c
	cp 0ffh		;4a2d   ; 0xFF: se acabo
	jr z,espera_boton_final		;4a2f
	inc hl			;4a31
	push hl			;4a32
	ld a,(de)			;4a33   ; delante, la columna
	ld hl,03ac0h		;4a34   ; la ultima fila
	ld c,a			;4a37
	ld b,000h		;4a38
	add hl,bc			;4a3a
	ex de,hl			;4a3b
	inc hl			;4a3c
	call pon_texto		;4a3d   ; la escribe
	ld b,010h		;4a40   ; 16 cuadros
espera_linea:
	push bc			;4a42
	call cuadro		;4a43
	call mira_pausa		;4a46
	pop bc			;4a49
	djnz espera_linea		;4a4a
	call sube_pantalla		;4a4c   ; y sube todo una fila
	pop hl			;4a4f
	jr linea_final		;4a50
espera_boton_final:
	call lee_mando		;4a52   ; hasta que se toque algo
	ld a,(0e293h)		;4a55   ; los botones: a cero, apretado
	cpl			;4a58   ; apretado es cero
	and 01fh		;4a59   ; las cuatro direcciones y el disparo
	jr z,espera_boton_final		;4a5b
	call borra_campo		;4a5d
	call fin_de_partida		;4a60   ; fin de la partida y clasificacion
	xor a			;4a63
	ld (0e2d4h),a		;4a64   ; la fase, desde cero
	ld hl,0e29ah		;4a67   ; bit 0, juega el segundo; bit 1, son dos jugadores
	bit 1,(hl)		;4a6a   ; dos jugadores
	jp z,otra_partida		;4a6c   ; no: al menu
	ld hl,03d35h		;4a6f   ; las vidas del otro
	call 0004ah		;4a72   ; BIOS RDVRM - Reads the content of VRAM
	or a			;4a75
	jp z,otra_partida		;4a76   ; no le quedan
	jp nueva_vida		;4a79   ; le toca a el
sube_pantalla:		; El campo, una fila hacia arriba, byte a byte por la VRAM
	ld de,03840h		;4a7c   ; a la fila 2
	ld hl,03860h		;4a7f   ; de la 3
	ld bc,00280h		;4a82   ; 20 filas
sube_letra:
	call 0004ah		;4a85   ; BIOS RDVRM - Reads the content of VRAM
	inc hl			;4a88
	ex de,hl			;4a89
	call 0004dh		;4a8a   ; BIOS WRTVRM - Writes data in VRAM
	inc hl			;4a8d
	ex de,hl			;4a8e
	dec bc			;4a8f
	ld a,c			;4a90
	or b			;4a91
	jr nz,sube_letra		;4a92
	ex de,hl			;4a94   ; la ultima
	ld bc,00020h		;4a95   ; 32 letras
	ld a,020h		;4a98   ; en blanco
	jp 00056h		;4a9a   ; BIOS FILVRM - Fills VRAM with value

; ----------------------------------------------------------------------
; DATOS lineas_final: Las lineas del final en easy, una direccion por linea;
;   0xFFFF acaba
;   0x4a9d..0x4b2f  (146 bytes)
DATA_lineas_final:
	defw 04b71h,04b6eh,04b6eh,04b6eh,04ba2h,04b6eh,04bb6h,04b6eh	; 4a9d
	defw 04c48h,04b6eh,04b6eh,04b6eh,04be1h,04b6eh,04be8h,04b84h	; 4aad
	defw 04b6eh,04bf5h,04b84h,04b6eh,04bfeh,04b89h,04b84h,04b6eh	; 4abd
	defw 04c0fh,04b84h,04b6eh,04c1eh,04b90h,04b6eh,04c2dh,04b84h	; 4acd
	defw 04b90h,04b89h,04b98h,04b9dh,04bd2h,04bd7h,04bdch,04b6eh	; 4add
	defw 04c3eh,04b9dh,04b6eh,04b6eh,04b6eh,04b6eh,04b6eh,08ca4h	; 4aed
	defw 08cbah,08ccfh,08ce5h,08cfbh,04b6eh,04b6eh,04b6eh,04c64h	; 4afd
	defw 04b6eh,04c7fh,04b6eh,04c96h,04b6eh,04cb2h,04b6eh,04cc7h	; 4b0d
	defw 04b6eh,04b6eh,04ce3h,04b6eh,04b6eh,08c89h,04b6eh,04b6eh	; 4b1d
	defw 0ffffh	; 4b2d

; ----------------------------------------------------------------------
; DATOS lineas_final_hard: Las del final en hard
;   0x4b2f..0x4b55  (38 bytes)
DATA_lineas_final_hard:
	defw 04d00h,04d1ah,04d31h,04d4ch,04b6eh,04d67h,04b6eh,04d80h	; 4b2f
	defw 04b6eh,04d9dh,04b6eh,04b84h,04b6eh,04b6eh,04ce3h,04b6eh	; 4b3f
	defw 04b6eh,04b6eh,0ffffh	; 4b4f  -> DATA_textos_final DATA_textos_final 0xffff

; ----------------------------------------------------------------------
; DATOS texto_ultimas_vidas: "LEFT FIGHTER AS 10000pts": longitud y letras
;   0x4b55..0x4b6e  (25 bytes)
DATA_texto_ultimas_vidas:
	defb 018h,04ch,045h,046h,054h,020h,046h,049h,047h,048h,054h,045h,052h,020h,041h,053h,020h,031h,030h,030h,030h,030h,070h,074h,073h	; 4b55  .LEFT FIGHTER AS 10000pts

; ----------------------------------------------------------------------
; DATOS textos_final: Los textos del final: columna, longitud y letras. Entre
;   ellos, los de los creditos, la clave del modo de prueba y el cifrado de
;   una letra de mas
;   0x4b6e..0x4db1  (579 bytes)
DATA_textos_final:
	defb 000h,001h,020h,007h,011h,043h,04fh,04eh,047h,052h,041h,054h,055h,04ch,041h,054h	; 4b6e  .. ..CONGRATULAT
	defb 049h,04fh,04eh,053h,03eh,03eh,00ch,003h,070h,061h,063h,00ch,005h,06ah,061h,06eh	; 4b7e  IONS>>..pac..jan
	defb 075h,073h,00ch,006h,06ah,065h,06dh,069h,06eh,069h,00ch,003h,06eh,075h,069h,00ch	; 4b8e  us..jemini..nui.
	defb 003h,06dh,06fh,06fh,002h,012h,079h,06fh,075h,020h,068h,061h,076h,065h,020h,064h	; 4b9e  .moo..you have d
	defb 065h,073h,074h,072h,06fh,079h,065h,064h,002h,01ah,074h,068h,065h,020h,038h,020h	; 4bae  estroyed..the 8 
	defb 066h,06fh,072h,074h,072h,065h,073h,073h,065h,073h,020h,074h,068h,065h,072h,065h	; 4bbe  fortresses there
	defb 066h,06fh,072h,065h,00ch,003h,061h,06eh,067h,00ch,003h,068h,065h,06ch,00ch,003h	; 4bce  fore..ang..hel..
	defb 067h,075h,079h,00dh,005h,053h,054h,041h,046h,046h,00ah,00bh,047h,041h,04dh,045h	; 4bde  guy..STAFF..GAME
	defb 020h,044h,045h,053h,049h,047h,04eh,00ch,007h,050h,052h,04fh,047h,052h,041h,04dh	; 4bee   DESIGN..PROGRAM
	defb 008h,00fh,043h,048h,041h,052h,043h,054h,045h,052h,020h,044h,045h,053h,049h,047h	; 4bfe  ..CHARCTER DESIG
	defb 04eh,009h,00dh,053h,04fh,055h,04eh,044h,020h,043h,04fh,04dh,050h,04fh,053h,045h	; 4c0e  N..SOUND COMPOSE
	defb 009h,00dh,053h,04fh,055h,04eh,044h,020h,050h,052h,04fh,047h,052h,041h,04dh,008h	; 4c1e  ..SOUND PROGRAM.
	defb 00fh,045h,04eh,045h,04dh,059h,020h,043h,048h,041h,052h,043h,054h,045h,052h,053h	; 4c2e  .ENEMY CHARCTERS
	defb 00bh,008h,044h,049h,052h,045h,043h,054h,04fh,052h,004h,01ah,074h,068h,065h,020h	; 4c3e  ..DIRECTOR..the 
	defb 047h,055h,04ch,042h,041h,053h,020h,069h,073h,020h,064h,065h,073h,074h,072h,06fh	; 4c4e  GULBAS is destro
	defb 079h,065h,064h,07bh,07bh,07bh,003h,019h,053h,050h,045h,043h,049h,041h,04ch,020h	; 4c5e  yed{{{..SPECIAL 
	defb 050h,052h,045h,053h,045h,04eh,054h,053h,020h,046h,04fh,052h,020h,059h,04fh,055h	; 4c6e  PRESENTS FOR YOU
	defb 03eh,004h,015h,057h,048h,049h,04ch,045h,020h,044h,049h,053h,050h,04ch,041h,059h	; 4c7e  >..WHILE DISPLAY
	defb 049h,04eh,047h,020h,044h,045h,04dh,04fh,002h,01ah,050h,055h,053h,048h,020h,04bh	; 4c8e  ING DEMO..PUSH K
	defb 045h,059h,020h,04fh,052h,020h,054h,055h,052h,04eh,020h,04ah,04fh,059h,03dh,053h	; 4c9e  EY OR TURN JOY=S
	defb 054h,049h,043h,04bh,006h,013h,0edh,020h,0edh,020h,0ech,020h,0ech,020h,0eah,020h	; 4cae  TICK... . . . . 
	defb 0ebh,020h,0ech,020h,0ebh,020h,0ebh,020h,0ebh,002h,01ah,054h,048h,045h,04eh,020h	; 4cbe  . . . . ...THEN 
	defb 059h,04fh,055h,020h,043h,041h,04eh,020h,055h,053h,045h,020h,054h,045h,053h,054h	; 4cce  YOU CAN USE TEST
	defb 020h,04dh,04fh,044h,045h,002h,01bh,054h,048h,041h,04eh,04bh,020h,059h,04fh,055h	; 4cde   MODE..THANK YOU
	defb 020h,041h,04eh,044h,020h,053h,045h,045h,020h,059h,04fh,055h,020h,041h,047h,041h	; 4cee   AND SEE YOU AGA
	defb 049h,04eh,004h,018h,048h,041h,052h,044h,020h,04dh,04fh,044h,045h,020h,044h,045h	; 4cfe  IN..HARD MODE DE
	defb 020h,033h,032h,04dh,045h,04eh,020h,043h,04ch,045h,041h,052h,004h,015h,044h,045h	; 4d0e   32MEN CLEAR..DE
	defb 04bh,049h,052h,055h,059h,041h,054h,053h,055h,047h,041h,020h,049h,052h,055h,054h	; 4d1e  KIRUYATSUGA IRUT
	defb 04fh,057h,041h,004h,019h,059h,055h,04dh,045h,04eh,049h,04dh,04fh,020h,04fh,04dh	; 4d2e  OWA..YUMENIMO OM
	defb 04fh,049h,04dh,041h,053h,045h,04eh,044h,045h,053h,048h,049h,054h,041h,004h,019h	; 4d3e  OIMASENDESHITA..
	defb 041h,04eh,054h,041h,020h,048h,04fh,04eh,054h,04fh,04eh,049h,020h,04eh,049h,04eh	; 4d4e  ANTA HONTONI NIN
	defb 047h,045h,04eh,020h,04eh,041h,04eh,04fh,03fh,004h,017h,059h,04fh,055h,020h,041h	; 4d5e  GEN NANO?..YOU A
	defb 052h,045h,020h,050h,045h,052h,046h,045h,043h,054h,020h,050h,04ch,041h,059h,045h	; 4d6e  RE PERFECT PLAYE
	defb 052h,03eh,004h,01bh,043h,05ah,020h,051h,053h,050h,048h,053h,042h,04eh,04eh,046h	; 4d7e  R>..CZ QSPHSBNNF
	defb 053h,020h,051h,042h,044h,020h,047h,056h,04bh,04ah,054h,049h,04ah,04eh,042h,005h	; 4d8e  S QBD GVKJTIJNB.
	defb 012h,066h,072h,06fh,06dh,020h,067h,061h,06dh,065h,020h,064h,065h,073h,069h,067h	; 4d9e  .from game desig
	defb 06eh,065h,072h	; 4dae

; ======================================================================
; CODIGO 0x4db1..0x4e9e  (237 bytes)
; ======================================================================


busca_hueco:		; La primera ficha libre de las 19 de los enemigos: HL en su tipo; acarreo si no hay
	ld a,(0e29bh)		;4db1   ; cuantos objetos hay (en el modo de prueba, el sonido elegido)
	cp 013h		;4db4   ; cuentan todos: con 19 no cabe otro
	jr z,no_hay_hueco		;4db6
	ld hl,0e074h		;4db8   ; el tipo de la primera
	ld de,0001ch		;4dbb   ; de ficha en ficha
	ld b,013h		;4dbe   ; 19
un_hueco:
	ld a,(hl)			;4dc0
	or a			;4dc1   ; tipo 0: libre
	jp z,hay_hueco		;4dc2
	add hl,de			;4dc5
	djnz un_hueco		;4dc6
no_hay_hueco:
	scf			;4dc8   ; acarreo: no hay
	ret			;4dc9
hay_hueco:
	or a			;4dca   ; sin acarreo
	ret			;4dcb
dispara_enemigo:		; Una bala desde IX en la direccion C (0 a 15; con el bit 7, tambien la 0)
	call busca_hueco		;4dcc
	ret c			;4dcf   ; sin hueco, no hay bala
	ld de,0fffch		;4dd0   ; del tipo al principio de la ficha
	add hl,de			;4dd3
	push hl			;4dd4
	pop iy		;4dd5
	ld (iy+004h),00eh		;4dd7   ; una bala con direccion
	ld (iy+019h),c		;4ddb   ; hacia donde
	ld a,(ix+000h)		;4dde   ; desde donde esta el
	ld (iy+000h),a		;4de1   ; su altura
	ld a,(ix+001h)		;4de4   ; su columna
	ld (iy+001h),a		;4de7   ; su columna
	ret			;4dea
suelta_bola:		; Un tipo 0x2C desde IX, en la direccion C
	call busca_hueco		;4deb
	ret c			;4dee   ; sin hueco, nada
	push hl			;4def
	pop iy		;4df0
	ld (iy+000h),02ch		;4df2   ; el tipo
	ld (iy+015h),c		;4df6   ; hacia donde
	ld a,(ix+000h)		;4df9   ; desde donde esta el
	ld (iy-004h),a		;4dfc
	ld a,(ix+001h)		;4dff   ; su columna
	ld (iy-003h),a		;4e02
	ret			;4e05
dibujos_nave_grande:		; La nave grande L, en los dibujos 0x60 a 0x6F
	ld h,000h		;4e06
	ld b,007h		;4e08   ; 128 bytes cada una
por_128:
	add hl,hl			;4e0a
	djnz por_128		;4e0b
	ld de,0ab91h		;4e0d   ; las cuatro seguidas
	add hl,de			;4e10
	ld de,01b00h		;4e11   ; los dibujos 0x60 a 0x6F
	ld bc,00080h		;4e14   ; cuatro sprites
	jp 0005ch		;4e17   ; BIOS LDIRVM - Block transfers to VRAM from memory
orden_repetir:		; Orden 3 de las listas de carga: ocho bytes, B veces
	exx			;4e1a   ; los parametros, a la vista
repite_ocho:		; Ocho bytes de HL, B veces seguidas en la VRAM de DE
	push bc			;4e1b
	push hl			;4e1c
	push de			;4e1d
	ld bc,00008h		;4e1e
	call 0005ch		;4e21   ; BIOS LDIRVM - Block transfers to VRAM from memory
	pop hl			;4e24
	ld bc,00008h		;4e25
	add hl,bc			;4e28
	ex de,hl			;4e29
	pop hl			;4e2a
	pop bc			;4e2b
	djnz repite_ocho		;4e2c
	ret			;4e2e
a_los_tercios:		; Las 80 losetas del fondo, a los otros dos tercios
	ld de,00400h		;4e2f   ; las losetas 0x80 a 0xCF
	call al_tercio_siguiente		;4e32   ; al segundo tercio
	ld de,00c00h		;4e35   ; y del segundo
	call al_tercio_siguiente		;4e38   ; al tercero
	ld de,02400h		;4e3b   ; lo mismo con los colores
	call al_tercio_siguiente		;4e3e
	ld de,02c00h		;4e41
al_tercio_siguiente:
	ld hl,00800h		;4e44   ; 2 KB mas alla
	add hl,de			;4e47
	ex de,hl			;4e48
	ld bc,00280h		;4e49   ; 80 losetas
copia_vram:		; BC bytes de VRAM, de HL a DE, uno a uno
	call 0004ah		;4e4c   ; BIOS RDVRM - Reads the content of VRAM
	inc hl			;4e4f
	ex de,hl			;4e50
	call 0004dh		;4e51   ; BIOS WRTVRM - Writes data in VRAM
	inc hl			;4e54
	ex de,hl			;4e55
	dec bc			;4e56
	ld a,b			;4e57
	or c			;4e58
	jr nz,copia_vram		;4e59
	ret			;4e5b
estrellas:		; 50 estrellas al azar en las 16 primeras filas del campo
	ld b,032h		;4e5c   ; 50
una_estrella:
	call azar		;4e5e   ; dos bytes al azar
	ld a,h			;4e61
	and 001h		;4e62   ; el alto, 0 o 1
	ld h,a			;4e64
	ld de,03840h		;4e65   ; desde la fila 2
	add hl,de			;4e68
	push hl			;4e69
	ld a,004h		;4e6a   ; cuatro dibujos
	call sortea_menos_de		;4e6c   ; uno al azar
	add a,0f0h		;4e6f   ; letras 0xF0 a 0xF3
	pop hl			;4e71
	call 0004dh		;4e72   ; BIOS WRTVRM - Writes data in VRAM | donde haya caido
	djnz una_estrella		;4e75
	ret			;4e77
parpadea_estrellas:		; En cinco de cada 16 cuadros, una linea de una letra 0xF0 a 0xF4 cambia de color: el parpadeo de las estrellas
	call azar		;4e78   ; dos bytes al azar
	ld a,h			;4e7b
	and 00fh		;4e7c   ; de 0 a 15
	cp 005h		;4e7e   ; solo de 0 a 4
	ret nc			;4e80
	ld e,a			;4e81
	ld d,000h		;4e82
	ld a,l			;4e84
	ld hl,04e9eh		;4e85   ; la linea de cada una
	add hl,de			;4e88
	ld e,(hl)			;4e89
	ld hl,02780h		;4e8a   ; los colores de las letras 0xF0 en adelante
	add hl,de			;4e8d
	and 0f0h		;4e8e   ; un color cualquiera sobre fondo transparente
	call 0004dh		;4e90   ; BIOS WRTVRM - Writes data in VRAM
	ld de,00800h		;4e93   ; lo mismo en los otros dos tercios
	add hl,de			;4e96
	call 0004dh		;4e97   ; BIOS WRTVRM - Writes data in VRAM
	add hl,de			;4e9a
	jp 0004dh		;4e9b   ; BIOS WRTVRM - Writes data in VRAM

; ----------------------------------------------------------------------
; DATOS linea_estrella: La linea de color de cada estrella, desde la letra
;   0xF0
;   0x4e9e..0x4ea3  (5 bytes)
DATA_linea_estrella:
	defb 003h,00ah,015h,01bh,024h	; 4e9e

; ======================================================================
; CODIGO 0x4ea3..0x501c  (377 bytes)
; ======================================================================


vida_mas:
	ld a,(0e2c5h)		;4ea3   ; las vidas
	inc a			;4ea6
	ld (0e2c5h),a		;4ea7   ; las vidas
	ld a,016h		;4eaa   ; el sonido 22
	call pide_sonido		;4eac
	jp pinta_vidas		;4eaf   ; repinta las reservas
intermedios:		; De cada pareja de losetas del fondo, las que hay entre una y otra al correr dos puntos cada vez
	ld hl,00400h		;4eb2   ; las tres losetas de base, 0x80 a 0x82
	exx			;4eb5
	ld hl,00490h		;4eb6   ; a partir de la 0x92
	ld b,003h		;4eb9   ; tres por la izquierda
otra_izquierda:
	push bc			;4ebb
	ld b,003h		;4ebc   ; tres por la derecha
	exx			;4ebe
	ld de,00400h		;4ebf
	exx			;4ec2
otra_derecha:
	push bc			;4ec3
	exx			;4ec4
	push hl			;4ec5
	push de			;4ec6
	exx			;4ec7
	push hl			;4ec8
	ld b,008h		;4ec9   ; ocho lineas
una_linea:
	push bc			;4ecb
	exx			;4ecc
	ex de,hl			;4ecd
	call 0004ah		;4ece   ; BIOS RDVRM - Reads the content of VRAM | la de la izquierda
	ex de,hl			;4ed1
	exx			;4ed2
	ld c,a			;4ed3   ; la que va entrando
	exx			;4ed4   ; y la de la derecha
	call 0004ah		;4ed5   ; BIOS RDVRM - Reads the content of VRAM
	exx			;4ed8
	push hl			;4ed9
	ld b,003h		;4eda   ; tres pasos: 2, 4 y 6 puntos
dos_puntos:
	sla c		;4edc   ; un punto de la segunda
	rla			;4ede   ; entra en la primera
	sla c		;4edf   ; y otro
	rla			;4ee1
	call 0004dh		;4ee2   ; BIOS WRTVRM - Writes data in VRAM | el dibujo corrido
	ld de,00008h		;4ee5   ; el siguiente paso, una loseta mas alla
	add hl,de			;4ee8
	djnz dos_puntos		;4ee9
	pop hl			;4eeb
	inc hl			;4eec
	exx			;4eed
	inc de			;4eee
	inc hl			;4eef
	exx			;4ef0
	pop bc			;4ef1
	djnz una_linea		;4ef2
	ld bc,00018h		;4ef4
	pop hl			;4ef7
	add hl,bc			;4ef8
	exx			;4ef9
	pop de			;4efa
	pop hl			;4efb
	ex de,hl			;4efc
	ld bc,00008h		;4efd
	add hl,bc			;4f00
	ex de,hl			;4f01
	exx			;4f02
	pop bc			;4f03
	djnz otra_derecha		;4f04
	exx			;4f06
	ld bc,00008h		;4f07
	add hl,bc			;4f0a
	exx			;4f0b
	pop bc			;4f0c
	djnz otra_izquierda		;4f0d
	ld hl,00418h		;4f0f   ; lo mismo con las 0x83 a 0x85, de cuatro en cuatro puntos
	exx			;4f12
	ld hl,00568h		;4f13   ; desde la 0xAD
	ld b,003h		;4f16   ; tres por la izquierda
otra_izquierda4:
	push bc			;4f18
	ld b,003h		;4f19   ; tres por la derecha
	exx			;4f1b
	ld de,00418h		;4f1c
	exx			;4f1f
otra_derecha4:
	push bc			;4f20
	exx			;4f21
	push hl			;4f22
	push de			;4f23
	exx			;4f24
	ld b,008h		;4f25   ; ocho lineas
una_linea4:
	push bc			;4f27
	exx			;4f28
	ex de,hl			;4f29
	call 0004ah		;4f2a   ; BIOS RDVRM - Reads the content of VRAM | la de la izquierda
	ex de,hl			;4f2d
	exx			;4f2e
	ld c,a			;4f2f
	exx			;4f30
	call 0004ah		;4f31   ; BIOS RDVRM - Reads the content of VRAM | y la de la derecha
	exx			;4f34
	ld b,004h		;4f35   ; cuatro puntos
cuatro_puntos:
	sla c		;4f37
	rla			;4f39
	djnz cuatro_puntos		;4f3a
	call 0004dh		;4f3c   ; BIOS WRTVRM - Writes data in VRAM | un solo paso intermedio
	inc hl			;4f3f
	exx			;4f40
	inc de			;4f41
	inc hl			;4f42
	exx			;4f43
	pop bc			;4f44
	djnz una_linea4		;4f45
	exx			;4f47
	pop de			;4f48
	pop hl			;4f49
	ex de,hl			;4f4a
	ld bc,00008h		;4f4b
	add hl,bc			;4f4e
	ex de,hl			;4f4f
	exx			;4f50
	pop bc			;4f51
	djnz otra_derecha4		;4f52
	exx			;4f54
	ld bc,00008h		;4f55
	add hl,bc			;4f58
	exx			;4f59
	pop bc			;4f5a
	djnz otra_izquierda4		;4f5b
	ret			;4f5d
mira_pausa:		; La tecla STOP para el juego hasta que se aprieta otra vez
	call tecla_stop		;4f5e   ; STOP
	jr nz,suelta_pausa		;4f61   ; no esta apretada
	ld a,(0e288h)		;4f63
	or a			;4f66
	ret nz			;4f67   ; sigue apretada de antes
	ld a,081h		;4f68   ; parado, y con la tecla aun abajo
	ld (0e288h),a		;4f6a
	ld a,0f2h		;4f6d   ; para la musica
	call pide_sonido		;4f6f
	call cuadro		;4f72
	jr parado		;4f75
suelta_pausa:
	xor a			;4f77
	ld (0e288h),a		;4f78
	ret			;4f7b
parado:
	ld a,(0e288h)		;4f7c
	bit 0,a		;4f7f   ; hay que soltarla primero
	jr nz,espera_soltar		;4f81
	call tecla_stop		;4f83   ; STOP otra vez
	jr nz,otro_cuadro_parado		;4f86   ; aun no
	ld a,001h		;4f88   ; apretada: no vale hasta soltarla
	ld (0e288h),a		;4f8a
	ld a,0f3h		;4f8d   ; la musica sigue
	jp pide_sonido		;4f8f
espera_soltar:
	call tecla_stop		;4f92
	jr z,otro_cuadro_parado		;4f95
	res 0,a		;4f97   ; ya se ha soltado
	ld (0e288h),a		;4f99
otro_cuadro_parado:
	call cuadro		;4f9c
	jr parado		;4f9f
tecla_stop:
	ld a,007h		;4fa1   ; la fila 7 del teclado
	call 00141h		;4fa3   ; BIOS SNSMAT - Returns the value of the specified line from the keyboard matrix
	bit 4,a		;4fa6   ; STOP
	ret			;4fa8
espera_bc:		; BC cuadros, o hasta que se dispare
	push bc			;4fa9
	call cuadro_sin_sprites		;4faa   ; un cuadro, con los sprites quietos
	call lee_mando		;4fad   ; los botones
	ld a,(0e293h)		;4fb0   ; los botones: a cero, apretado
	bit 4,a		;4fb3   ; el disparo
	pop bc			;4fb5
	jr z,corta_espera		;4fb6
	dec bc			;4fb8   ; un cuadro menos
	ld a,b			;4fb9
	or c			;4fba
	jr nz,espera_bc		;4fbb
	ret			;4fbd
corta_espera:
	ld a,001h		;4fbe   ; y ese disparo ya no vale para otra cosa
	ld (0e2b3h),a		;4fc0   ; para que un boton apretado valga una vez
	ret			;4fc3

; ----------------------------------------------------------------------
; ===== CARGA DE DIBUJOS =====
; ----------------------------------------------------------------------
enemigos_0:		; El primer juego de dibujos de enemigos y sus cajas de choque
	ld hl,05c47h		;4fc4   ; las cajas de choque del primero
	ld (0e2dch),hl		;4fc7   ; la tabla de cajas de choque
	ld hl,0a2f1h		;4fca   ; los dibujos 0x80 a 0xFF
carga_enemigos:
	ld de,01c00h		;4fcd   ; los dibujos 0x80 a 0xFF
	ld bc,00400h		;4fd0   ; 1 KB
	jp 0005ch		;4fd3   ; BIOS LDIRVM - Block transfers to VRAM from memory
enemigos_1:		; El segundo juego
	ld hl,05d47h		;4fd6   ; las cajas del segundo
	ld (0e2dch),hl		;4fd9   ; la tabla de cajas de choque
	ld hl,0a6f1h		;4fdc   ; sus dibujos
	jr carga_enemigos		;4fdf
enemigos_fuerte:		; El segundo juego con las cinco bocas de los fuertes delante
	call enemigos_1		;4fe1
	ld hl,05c47h		;4fe4   ; pero las cajas del primero
	ld (0e2dch),hl		;4fe7   ; la tabla de cajas de choque
	ld de,01c00h		;4fea   ; los dibujos 0x80 a 0x93
	ld hl,0aaf1h		;4fed
	ld bc,000a0h		;4ff0   ; cinco sprites
	jp 0005ch		;4ff3   ; BIOS LDIRVM - Block transfers to VRAM from memory
dibujos_del_fondo:		; La lista de carga del escenario A
	add a,a			;4ff6   ; dos bytes por lista
	ld e,a			;4ff7
	ld d,000h		;4ff8
	ld hl,0427dh		;4ffa
	add hl,de			;4ffd
	ld e,(hl)			;4ffe
	inc hl			;4fff
	ld d,(hl)			;5000
	ex de,hl			;5001
lista_de_carga:		; Ordenes de siete bytes: orden, BC, DE y HL
	ld a,(hl)			;5002   ; la orden
	inc hl			;5003
	ld b,003h		;5004   ; tres parametros
lee_parametro:
	ld e,(hl)			;5006
	inc hl			;5007
	ld d,(hl)			;5008
	inc hl			;5009
	push de			;500a
	djnz lee_parametro		;500b
	exx			;500d   ; van al otro juego de registros
	pop hl			;500e
	pop de			;500f
	pop bc			;5010
	exx			;5011
	push hl			;5012
	ld hl,0501ch		;5013   ; las cinco ordenes
	call salta_por_tabla		;5016
	pop hl			;5019
	jr lista_de_carga		;501a

; ----------------------------------------------------------------------
; DATOS tabla_carga: Las ordenes: 0, acabar haciendo los intermedios; 1,
;   copiar; 2, rellenar; 3, repetir ocho bytes; 4, acabar
;   0x501c..0x5026  (10 bytes)
DATA_tabla_carga:
	defw 0502fh,0502bh,05026h,04e1ah,05037h	; 501c

; ======================================================================
; CODIGO 0x5026..0x503a  (20 bytes)
; ======================================================================


orden_rellenar:
	exx			;5026   ; los parametros, a la vista
	ld a,e			;5027
	jp 00056h		;5028   ; BIOS FILVRM - Fills VRAM with value | BC bytes de E desde HL
orden_copiar:
	exx			;502b   ; los parametros, a la vista
	jp 0005ch		;502c   ; BIOS LDIRVM - Block transfers to VRAM from memory
orden_acabar:
	pop hl			;502f   ; no vuelve al bucle de las ordenes
	pop hl			;5030
	call intermedios		;5031   ; las losetas de en medio
	jp a_los_tercios		;5034   ; y a los tres tercios
orden_acabar_sin_mas:
	pop hl			;5037   ; no vuelve al bucle de las ordenes
	pop hl			;5038
	ret			;5039

; ----------------------------------------------------------------------
; DATOS carga_escenario_2: Lo que se carga para el escenario 2
;   0x503a..0x5073  (57 bytes)
DATA_carga_escenario_2:
	defb 001h,090h,000h,000h,004h,061h,09bh	; 503a
	defb 002h,010h,000h,0ffh,000h,0b0h,005h	; 5041
	defb 001h,010h,000h,0b0h,025h,001h,09ch	; 5048
	defb 003h,000h,003h,000h,024h,0f1h,09bh	; 504f
	defb 003h,000h,003h,018h,024h,0f9h,09bh	; 5056
	defb 003h,000h,01bh,090h,024h,0f1h,09bh	; 505d
	defb 003h,000h,009h,068h,025h,0f9h,09bh	; 5064
	defb 001h,060h,000h,030h,024h,011h,09ch	; 506b
	defb 000h	; 5072

; ----------------------------------------------------------------------
; DATOS carga_escenario_3: El 3
;   0x5073..0x509e  (43 bytes)
DATA_carga_escenario_3:
	defb 001h,060h,000h,000h,004h,071h,09ch	; 5073
	defb 002h,018h,000h,040h,000h,018h,024h	; 507a
	defb 002h,008h,000h,040h,000h,058h,024h	; 5081
	defb 003h,000h,003h,000h,024h,0f9h,09ch	; 5088
	defb 003h,000h,01bh,090h,024h,0f9h,09ch	; 508f
	defb 001h,028h,000h,030h,024h,0d1h,09ch	; 5096
	defb 000h	; 509d

; ----------------------------------------------------------------------
; DATOS carga_escenario_0: El 0
;   0x509e..0x5101  (99 bytes)
DATA_carga_escenario_0:
	defb 001h,050h,000h,000h,004h,009h,09dh	; 509e
	defb 001h,020h,000h,050h,004h,039h,09dh	; 50a5
	defb 001h,020h,000h,070h,004h,039h,09dh	; 50ac
	defb 003h,000h,003h,000h,024h,079h,09dh	; 50b3
	defb 003h,000h,003h,018h,024h,081h,09dh	; 50ba
	defb 003h,000h,008h,030h,024h,069h,09dh	; 50c1
	defb 001h,008h,000h,040h,024h,071h,09dh	; 50c8
	defb 001h,008h,000h,060h,024h,071h,09dh	; 50cf
	defb 003h,000h,01bh,090h,024h,079h,09dh	; 50d6
	defb 003h,000h,009h,068h,025h,081h,09dh	; 50dd
	defb 003h,000h,001h,0b0h,005h,059h,09dh	; 50e4
	defb 003h,000h,004h,070h,004h,059h,09dh	; 50eb
	defb 003h,000h,004h,070h,024h,061h,09dh	; 50f2
	defb 003h,000h,001h,0b0h,025h,061h,09dh	; 50f9
	defb 000h	; 5100

; ----------------------------------------------------------------------
; DATOS carga_escenario_1: El 1
;   0x5101..0x5117  (22 bytes)
DATA_carga_escenario_1:
	defb 001h,018h,000h,000h,004h,089h,09dh	; 5101
	defb 001h,030h,000h,030h,004h,0a1h,09dh	; 5108
	defb 002h,080h,001h,040h,000h,000h,024h	; 510f
	defb 000h	; 5116

; ----------------------------------------------------------------------
; DATOS carga_escenario_5: El 5
;   0x5117..0x513b  (36 bytes)
DATA_carga_escenario_5:
	defb 001h,058h,000h,000h,004h,0d1h,09dh	; 5117
	defb 002h,0b0h,001h,060h,000h,000h,024h	; 511e
	defb 003h,000h,002h,030h,024h,029h,09eh	; 5125
	defb 002h,018h,000h,040h,000h,040h,024h	; 512c
	defb 001h,008h,000h,048h,024h,031h,09eh	; 5133
	defb 000h	; 513a

; ----------------------------------------------------------------------
; DATOS carga_escenario_6: El 6
;   0x513b..0x5197  (92 bytes)
DATA_carga_escenario_6:
	defb 001h,090h,000h,000h,004h,039h,09eh	; 513b
	defb 003h,000h,003h,000h,024h,0c9h,09eh	; 5142
	defb 003h,000h,01bh,090h,024h,0c9h,09eh	; 5149
	defb 003h,000h,003h,018h,024h,0d1h,09eh	; 5150
	defb 003h,000h,009h,068h,025h,0d1h,09eh	; 5157
	defb 001h,010h,000h,030h,024h,0d9h,09eh	; 515e
	defb 001h,010h,000h,040h,024h,0d9h,09eh	; 5165
	defb 001h,010h,000h,050h,024h,0d9h,09eh	; 516c
	defb 001h,010h,000h,060h,024h,0d9h,09eh	; 5173
	defb 001h,010h,000h,070h,024h,0d9h,09eh	; 517a
	defb 001h,010h,000h,080h,024h,0d9h,09eh	; 5181
	defb 002h,008h,000h,0ffh,000h,0b0h,005h	; 5188
	defb 001h,008h,000h,0b0h,025h,0e9h,09eh	; 518f
	defb 000h	; 5196

; ----------------------------------------------------------------------
; DATOS carga_titulo: Los colores del letrero GULKAVE
;   0x5197..0x51bb  (36 bytes)
DATA_carga_titulo:
	defb 003h,000h,003h,000h,024h,09fh,09ah	; 5197
	defb 003h,000h,00fh,018h,024h,0a7h,09ah	; 519e
	defb 003h,000h,014h,090h,024h,0afh,09ah	; 51a5
	defb 003h,000h,012h,030h,025h,0b7h,09ah	; 51ac
	defb 003h,000h,013h,0c0h,025h,0bfh,09ah	; 51b3
	defb 004h	; 51ba

; ======================================================================
; CODIGO 0x51bb..0x5202  (71 bytes)
; ======================================================================


dibujos_titulo:		; El letrero GULKAVE, en las losetas 0x80 a 0xFF del primer tercio
	ld hl,09789h		;51bb   ; comprimido
	ld de,00400h		;51be   ; desde la loseta 0x80
	call descomprime		;51c1
	ld b,00dh		;51c4   ; trece losetas mas
	ld hl,00428h		;51c6   ; desde la 0x85
	ld de,09a85h		;51c9
borde_titulo:		; Seis lineas en blanco y dos de la tabla: el filo de arriba de las letras
	push bc			;51cc
	ld bc,00006h		;51cd   ; seis lineas
	xor a			;51d0
	call 00056h		;51d1   ; BIOS FILVRM - Fills VRAM with value
	ld bc,00006h		;51d4
	add hl,bc			;51d7
	ld a,(de)			;51d8
	call 0004dh		;51d9   ; BIOS WRTVRM - Writes data in VRAM | la septima
	inc de			;51dc
	inc hl			;51dd
	ld a,(de)			;51de
	call 0004dh		;51df   ; BIOS WRTVRM - Writes data in VRAM | la octava
	inc de			;51e2
	inc hl			;51e3
	pop bc			;51e4
	djnz borde_titulo		;51e5
	ld hl,05197h		;51e7   ; los colores
	call lista_de_carga		;51ea
	ld hl,05202h		;51ed   ; y los retoques
	ld b,00ch		;51f0   ; doce
un_retoque:
	ld e,(hl)			;51f2
	inc hl			;51f3
	ld d,(hl)			;51f4
	inc hl			;51f5
	ld a,(hl)			;51f6
	inc hl			;51f7
	ex de,hl			;51f8
	call 0004dh		;51f9   ; BIOS WRTVRM - Writes data in VRAM
	ex de,hl			;51fc
	djnz un_retoque		;51fd
	jp a_los_tercios		;51ff

; ----------------------------------------------------------------------
; DATOS retoques_titulo: Direccion de la VRAM y color: doce lineas del letrero
;   que no van como las demas
;   0x5202..0x5226  (36 bytes)
DATA_retoques_titulo:
	defb 01eh,024h,050h	; 5202
	defb 0a8h,025h,07fh	; 5205
	defb 0b0h,025h,0f0h	; 5208
	defb 0b8h,025h,0f0h	; 520b
	defb 0c2h,025h,05fh	; 520e
	defb 0cah,025h,0f0h	; 5211
	defb 0d2h,025h,05fh	; 5214
	defb 0e2h,025h,05fh	; 5217
	defb 0f2h,025h,05fh	; 521a
	defb 0fah,025h,0f0h	; 521d
	defb 04ah,026h,05fh	; 5220
	defb 052h,026h,0f0h	; 5223

; ======================================================================
; CODIGO 0x5226..0x52cc  (166 bytes)
; ======================================================================


avisa_barrera:		; Con la barrera a cero, el fondo del BARRIER parpadea
	ld a,(0e2adh)		;5226   ; la barrera, de 0 a 32
	or a			;5229
	jr z,parpadeo_barrera		;522a   ; con barrera, quieto
barrera_llena:
	ld hl,027f8h		;522c   ; el color de la letra 0xFF, la primera linea
	ld a,0ffh		;522f   ; blanco
	call 0004dh		;5231   ; BIOS WRTVRM - Writes data in VRAM
	ld hl,027ffh		;5234   ; y la ultima
	ld a,0ffh		;5237
	call 0004dh		;5239   ; BIOS WRTVRM - Writes data in VRAM
	ret			;523c
parpadeo_barrera:
	ld a,(0e299h)		;523d   ; el parpadeo: 0 o 0x20
	or a			;5240
	jr z,barrera_llena		;5241   ; la mitad del tiempo, blanco
	ld hl,027f8h		;5243   ; y la otra mitad, transparente
	xor a			;5246
	call 0004dh		;5247   ; BIOS WRTVRM - Writes data in VRAM
	ld hl,027ffh		;524a
	xor a			;524d
	call 0004dh		;524e   ; BIOS WRTVRM - Writes data in VRAM
	ret			;5251

; ----------------------------------------------------------------------
; ===== FUERTES =====
; ----------------------------------------------------------------------
monta_fuerte:		; El fuerte A, en la memoria: el casco y las bocas de su lista
	ld hl,0e2e7h		;5252   ; las bocas del fuerte que quedan
	ld (hl),000h		;5255   ; sin bocas todavia
	ex af,af'			;5257   ; guarda que fuerte es
	call enemigos_fuerte		;5258   ; los dibujos de las bocas
	ex af,af'			;525b
	ld hl,0e074h		;525c   ; el tipo del primer hueco de los enemigos
	ld (hl),072h		;525f   ; el casco, tipo 0x72
	ld hl,053b0h		;5261   ; el casco vacio
	ld de,0e400h		;5264   ; a 0xE400
	ld bc,000e7h		;5267   ; 21 filas de 11 letras
	ldir		;526a
	add a,a			;526c
	ld e,a			;526d
	ld d,000h		;526e
	ld hl,052cch		;5270   ; las ocho listas
	add hl,de			;5273
	ld e,(hl)			;5274
	inc hl			;5275
	ld d,(hl)			;5276
	ex de,hl			;5277
una_boca:
	push hl			;5278
	call busca_hueco		;5279   ; una ficha para ella
	push hl			;527c
	pop iy		;527d
	pop hl			;527f
	ret c			;5280   ; sin hueco, se acabo
	ld a,(hl)			;5281
	cp 0ffh		;5282   ; fin de la lista
	ret z			;5284
	push hl			;5285
	ld hl,0e2e7h		;5286   ; las bocas del fuerte que quedan
	inc (hl)			;5289   ; una boca mas que destruir
	pop hl			;528a
	push af			;528b
	add a,073h		;528c   ; la clase 0 es el tipo 0x73
	ld (iy+000h),a		;528e   ; su altura
	inc hl			;5291   ; su altura
	ld b,(hl)			;5292
	ld (iy+001h),b		;5293   ; su columna
	inc hl			;5296
	ld c,(hl)			;5297   ; su columna
	ld (iy+002h),c		;5298   ; su dibujo
	inc hl			;529b
	pop af			;529c
	add a,a			;529d   ; cuatro letras por clase
	add a,a			;529e
	push hl			;529f
	ld hl,0e3eah		;52a0   ; dos filas antes del casco
	srl b		;52a3   ; de puntos a letras
	srl b		;52a5
	srl b		;52a7
	srl c		;52a9
	srl c		;52ab
	srl c		;52ad
	inc b			;52af
	ld de,0000bh		;52b0   ; once letras por fila
baja_fila:
	add hl,de			;52b3
	djnz baja_fila		;52b4
	add hl,bc			;52b6
	push hl			;52b7
	pop iy		;52b8
	pop hl			;52ba
	ld (iy+000h),a		;52bb   ; las cuatro letras de la boca
	inc a			;52be
	ld (iy+00bh),a		;52bf   ; la de debajo
	inc a			;52c2
	ld (iy+001h),a		;52c3   ; la de la derecha
	inc a			;52c6
	ld (iy+00ch),a		;52c7   ; y la de debajo de esa
	jr una_boca		;52ca

; ----------------------------------------------------------------------
; DATOS tabla_fuertes: Las listas de los ocho fuertes
;   0x52cc..0x52dc  (16 bytes)
DATA_tabla_fuertes:
	defw 052dch,052e9h,052fch,05315h,05334h,0534dh,0536ch,0538bh	; 52cc

; ----------------------------------------------------------------------
; DATOS fuertes: Las bocas de cada fuerte: clase, altura y columna; 0xFF acaba
;   0x52dc..0x53b0  (212 bytes)
DATA_fuertes:
	defb 001h,037h,008h	; 52dc
	defb 001h,07fh,008h	; 52df
	defb 001h,04fh,038h	; 52e2
	defb 001h,067h,038h	; 52e5
	defb 0ffh,000h,047h	; 52e8
	defb 008h,000h,06fh	; 52eb
	defb 008h,003h,02fh	; 52ee
	defb 008h,003h,087h	; 52f1
	defb 008h,001h,047h	; 52f4
	defb 038h,001h,06fh	; 52f7
	defb 038h,0ffh,000h	; 52fa
	defb 037h,008h,000h	; 52fd
	defb 047h,008h,000h	; 5300
	defb 06fh,008h,000h	; 5303
	defb 07fh,008h,001h	; 5306
	defb 03fh,038h,001h	; 5309
	defb 077h,038h,002h	; 530c
	defb 017h,020h,002h	; 530f
	defb 09fh,020h,0ffh	; 5312
	defb 000h,00fh,028h	; 5315
	defb 000h,01fh,018h	; 5318
	defb 000h,02fh,008h	; 531b
	defb 000h,04fh,040h	; 531e
	defb 000h,067h,040h	; 5321
	defb 000h,087h,008h	; 5324
	defb 000h,097h,018h	; 5327
	defb 000h,0a7h,028h	; 532a
	defb 002h,047h,008h	; 532d
	defb 002h,06fh,008h	; 5330
	defb 0ffh,002h,01fh	; 5333
	defb 018h,002h,047h	; 5336
	defb 008h,002h,06fh	; 5339
	defb 008h,002h,097h	; 533c
	defb 018h,000h,02fh	; 533f
	defb 008h,000h,087h	; 5342
	defb 008h,001h,037h	; 5345
	defb 038h,001h,087h	; 5348
	defb 038h,0ffh,000h	; 534b
	defb 03fh,000h,000h	; 534e
	defb 04fh,000h,000h	; 5351
	defb 067h,000h,000h	; 5354
	defb 077h,000h,002h	; 5357
	defb 047h,010h,002h	; 535a
	defb 06fh,010h,002h	; 535d
	defb 047h,030h,002h	; 5360
	defb 06fh,030h,001h	; 5363
	defb 017h,020h,001h	; 5366
	defb 09fh,020h,0ffh	; 5369
	defb 004h,04fh,000h	; 536c
	defb 004h,067h,000h	; 536f
	defb 003h,047h,010h	; 5372
	defb 003h,06fh,010h	; 5375
	defb 002h,017h,020h	; 5378
	defb 002h,09fh,020h	; 537b
	defb 000h,03fh,030h	; 537e
	defb 000h,077h,030h	; 5381
	defb 001h,04fh,030h	; 5384
	defb 001h,067h,030h	; 5387
	defb 0ffh,002h,00fh	; 538a
	defb 028h,002h,0a7h	; 538d
	defb 028h,002h,037h	; 5390
	defb 000h,002h,07fh	; 5393
	defb 000h,001h,037h	; 5396
	defb 040h,001h,07fh	; 5399
	defb 040h,003h,03fh	; 539c
	defb 010h,003h,077h	; 539f
	defb 010h,004h,04fh	; 53a2
	defb 030h,004h,067h	; 53a5
	defb 030h,000h,047h	; 53a8
	defb 000h,000h,06fh	; 53ab
	defb 000h,0ffh	; 53ae

; ----------------------------------------------------------------------
; DATOS casco: El casco de los fuertes: 21 filas de 11 letras
;   0x53b0..0x5497  (231 bytes)
DATA_casco:
	defb 020h,020h,020h,020h,022h,023h,023h,023h,02ah,020h,022h	; 53b0      "###* "
	defb 020h,020h,020h,022h,023h,025h,023h,02ah,020h,022h,023h	; 53bb     "#%#* "#
	defb 020h,020h,022h,023h,023h,023h,02ah,020h,022h,023h,023h	; 53c6    "###* "##
	defb 020h,022h,023h,023h,023h,02ah,020h,022h,023h,025h,023h	; 53d1   "###* "#%#
	defb 022h,023h,023h,023h,02ah,020h,022h,023h,023h,023h,023h	; 53dc  "###* "####
	defb 025h,028h,028h,028h,026h,026h,028h,028h,028h,028h,028h	; 53e7  %(((&&(((((
	defb 024h,024h,024h,024h,020h,020h,023h,023h,023h,023h,023h	; 53f2  $$$$  #####
	defb 027h,027h,027h,027h,020h,020h,023h,023h,023h,023h,025h	; 53fd  ''''  ####%
	defb 023h,023h,023h,023h,026h,026h,027h,027h,027h,027h,027h	; 5408  ####&&'''''
	defb 023h,023h,023h,023h,020h,020h,023h,023h,023h,023h,023h	; 5413  ####  #####
	defb 024h,024h,024h,024h,020h,020h,023h,023h,023h,023h,025h	; 541e  $$$$  ####%
	defb 023h,023h,023h,023h,020h,020h,027h,027h,027h,027h,027h	; 5429  ####  '''''
	defb 027h,027h,027h,027h,026h,026h,023h,023h,023h,023h,023h	; 5434  ''''&&#####
	defb 023h,023h,023h,023h,020h,020h,023h,023h,023h,023h,025h	; 543f  ####  ####%
	defb 024h,024h,024h,024h,020h,020h,023h,023h,023h,023h,023h	; 544a  $$$$  #####
	defb 025h,027h,027h,027h,026h,026h,027h,027h,027h,027h,027h	; 5455  %'''&&'''''
	defb 021h,023h,023h,023h,029h,020h,021h,023h,023h,023h,023h	; 5460  !###) !####
	defb 020h,021h,023h,023h,023h,029h,020h,021h,023h,023h,023h	; 546b   !###) !###
	defb 020h,020h,021h,023h,023h,023h,029h,020h,021h,025h,023h	; 5476    !###) !%#
	defb 020h,020h,020h,021h,023h,025h,023h,029h,020h,021h,023h	; 5481     !#%#) !#
	defb 020h,020h,020h,020h,021h,023h,023h,023h,029h,020h,021h	; 548c      !###) !

; ======================================================================
; CODIGO 0x5497..0x54f5  (94 bytes)
; ======================================================================


premio_barrera:		; El recuento de la barrera al acabar una fase
	ld de,038c9h		;5497   ; el titulo
	ld hl,054f5h		;549a   ; "BARRIER BONUS"
	call pon_texto		;549d
	ld a,(0e2adh)		;54a0   ; la barrera, de 0 a 32
	or a			;54a3
	jr nz,con_premio		;54a4   ; queda algo
	ld hl,0551dh		;54a6   ; "SORRY NO BONUS"
	ld de,03908h		;54a9
	jp pon_texto		;54ac
con_premio:
	cp 020h		;54af   ; entera
	jr nz,premio_parcial		;54b1
	ld hl,05503h		;54b3   ; "PERFECT 10000 PTS"
	ld de,03907h		;54b6
	call pon_texto		;54b9
	ld c,00eh		;54bc   ; clase 14: 10.000
	jp suma_puntos		;54be
premio_parcial:
	push af			;54c1
	ld hl,0390ch		;54c2
	call dos_cifras		;54c5   ; lo que queda
	ld de,0390eh		;54c8
	ld hl,05516h		;54cb   ; "00 PTS": cien puntos por raya
	call pon_texto		;54ce
	pop af			;54d1
	ld c,000h		;54d2   ; a BCD
saca_decenas:
	cp 00ah		;54d4
	jr c,suma_premio		;54d6
	sub 00ah		;54d8
	inc c			;54da
	jr saca_decenas		;54db
suma_premio:
	ld hl,0e2c0h		;54dd   ; los puntos
	add a,a			;54e0   ; las unidades, a la cifra de las centenas
	add a,a			;54e1
	add a,a			;54e2
	add a,a			;54e3
	add a,(hl)			;54e4
	daa			;54e5
	ld (hl),a			;54e6
	ld a,c			;54e7
	inc hl			;54e8   ; las decenas, a la de los millares
	adc a,(hl)			;54e9
	daa			;54ea
	ld (hl),a			;54eb
	inc hl			;54ec
	ld a,000h		;54ed   ; y el acarreo
	adc a,(hl)			;54ef
	daa			;54f0
	ld (hl),a			;54f1
	jp puntos_al_marcador		;54f2   ; al marcador

; ----------------------------------------------------------------------
; DATOS textos_premio: "BARRIER BONUS", "PERFECT! 10000 PTS", "00 PTS" y
;   "SORRY NO BONUS!!"
;   0x54f5..0x552e  (57 bytes)
DATA_textos_premio:
	defb 00dh,042h,041h,052h,052h,049h,045h,052h,020h,042h,04fh,04eh,055h,053h	; 54f5  .BARRIER BONUS
	defb 012h,050h,045h,052h,046h,045h,043h,054h,03eh,020h,031h,030h,030h,030h,030h,020h,050h,054h,053h	; 5503  .PERFECT> 10000 PTS
	defb 006h,030h,030h,020h,050h,054h,053h	; 5516
	defb 010h,053h,04fh,052h,052h,059h,020h,04eh,04fh,020h,042h,04fh,04eh,055h,053h,03eh,03eh	; 551d  .SORRY NO BONUS>>

; ======================================================================
; CODIGO 0x552e..0x5588  (90 bytes)
; ======================================================================



; ----------------------------------------------------------------------
; ===== EL EMBLEMA DE SEGA =====
; ----------------------------------------------------------------------
emblema:		; El emblema de SEGA con su barrido de colores
	call apaga_pantalla		;552e   ; a oscuras
	call borra_pantalla		;5531   ; pantalla en blanco
	xor a			;5534
	ld (0e29bh),a		;5535   ; cuantos objetos hay (en el modo de prueba, el sonido elegido)
	ld hl,05617h		;5538   ; el dibujo del emblema: longitud y 192 bytes
	ld de,00c00h		;553b   ; en el segundo tercio, desde la loseta 0x80
	call pon_texto		;553e
	ld hl,05588h		;5541   ; sus tres filas
	ld de,0394ch		;5544
	call pon_texto		;5547
	ld hl,05591h		;554a
	ld de,0396ch		;554d
	call pon_texto		;5550
	ld hl,0559ah		;5553
	ld de,0398ch		;5556
	call pon_texto		;5559
	call espera_a_oscuras		;555c   ; espera un cuadro a oscuras
	ld hl,000b4h		;555f   ; 180 cuadros
	ld (0e2e1h),hl		;5562   ; la cuenta larga
cuadro_emblema:
	call cuadro		;5565   ; un cuadro
	call lee_los_dos		;5568   ; los botones
	call mira_clave		;556b   ; la clave del modo de prueba
	call barrido_emblema		;556e   ; un paso del barrido
	call mira_empezar		;5571   ; mira si se empieza
	ret z			;5574   ; si, con lo que se haya pulsado
	ld a,(0e28dh)		;5575   ; la direccion apretada: 4, ninguna
	cp 004h		;5578   ; nada apretado
	ret nz			;557a   ; cualquier direccion lo corta
	ld hl,(0e2e1h)		;557b   ; la cuenta larga
	dec hl			;557e
	ld (0e2e1h),hl		;557f   ; la cuenta larga
	ld a,h			;5582
	or l			;5583
	jp nz,cuadro_emblema		;5584
	ret			;5587

; ----------------------------------------------------------------------
; DATOS filas_emblema: Las tres filas del emblema: longitud y ocho losetas
;   0x5588..0x55a3  (27 bytes)
DATA_filas_emblema:
	defb 008h,080h,083h,086h,089h,08ch,08fh,092h,095h	; 5588  .........
	defb 008h,081h,084h,087h,08ah,08dh,090h,093h,096h	; 5591  .........
	defb 008h,082h,085h,088h,08bh,08eh,091h,094h,097h	; 559a  .........

; ======================================================================
; CODIGO 0x55a3..0x55e7  (68 bytes)
; ======================================================================


barrido_emblema:		; Los colores, una linea mas alla en cada cuadro
	ld hl,055e7h		;55a3
	ld a,(0e29bh)		;55a6   ; cuantos objetos hay (en el modo de prueba, el sonido elegido)
	ld d,000h		;55a9
	ld e,a			;55ab
	add hl,de			;55ac
	ld de,02c00h		;55ad   ; los colores del emblema
	ld b,008h		;55b0   ; ocho losetas de ancho
una_columna:
	push bc			;55b2
	ld bc,00018h		;55b3   ; 24 lineas
	push hl			;55b6
	push de			;55b7
	call 0005ch		;55b8   ; BIOS LDIRVM - Block transfers to VRAM from memory
	pop de			;55bb
	ld hl,00018h		;55bc
	add hl,de			;55bf
	ex de,hl			;55c0
	pop hl			;55c1
	pop bc			;55c2
	djnz una_columna		;55c3
	ld hl,0e29bh		;55c5   ; cuantos objetos hay (en el modo de prueba, el sonido elegido)
	inc (hl)			;55c8   ; la siguiente
	ld a,(hl)			;55c9
	cp 018h		;55ca   ; de 24
	ret c			;55cc
	ld (hl),000h		;55cd   ; y vuelta a empezar
	ret			;55cf
cambia_jugador:		; Los 24 bytes del que juega, por los del otro, que estan en la VRAM
	ld hl,03d30h		;55d0   ; los guardados
	ld de,0e2c0h		;55d3   ; los puntos
	ld b,018h		;55d6   ; 24
cambia_byte:
	ld a,(de)			;55d8
	ld c,a			;55d9
	call 0004ah		;55da   ; BIOS RDVRM - Reads the content of VRAM | el del otro
	ld (de),a			;55dd
	ld a,c			;55de
	call 0004dh		;55df   ; BIOS WRTVRM - Writes data in VRAM | y aqui el de este
	inc hl			;55e2
	inc de			;55e3
	djnz cambia_byte		;55e4
	ret			;55e6

; ----------------------------------------------------------------------
; DATOS colores_emblema: Los colores del barrido: rojo oscuro, rojo, rojo
;   claro y blanco, y vuelta
;   0x55e7..0x5617  (48 bytes)
DATA_colores_emblema:
	defb 060h,060h,060h,060h,080h,080h,080h,080h	; 55e7  ````....
	defb 090h,090h,090h,090h,0f0h,0f0h,0f0h,0f0h	; 55ef  ........
	defb 090h,090h,090h,090h,080h,080h,080h,080h	; 55f7  ........
	defb 060h,060h,060h,060h,080h,080h,080h,080h	; 55ff  ````....
	defb 090h,090h,090h,090h,0f0h,0f0h,0f0h,0f0h	; 5607  ........
	defb 090h,090h,090h,090h,080h,080h,080h,080h	; 560f  ........

; ----------------------------------------------------------------------
; DATOS dibujo_emblema: El emblema de SEGA: longitud y 24 losetas, por
;   columnas
;   0x5617..0x56d8  (193 bytes)
DATA_dibujo_emblema:
	defb 0c0h	; 5617
	defb 000h,00fh,03fh,07fh,078h,0f7h,0efh,0efh	; 5618  ..?.x...
	defb 0eeh,0efh,0efh,0f7h,078h,07fh,03fh,00fh	; 5620  ....x.?.
	defb 000h,0ffh,0ffh,0ffh,000h,0ffh,0ffh,0ffh	; 5628  ........
	defb 000h,0feh,0feh,0feh,000h,0feh,0feh,0feh	; 5630  ........
	defb 000h,0e0h,0f8h,0fch,03ch,0deh,0eeh,0eeh	; 5638  ....<...
	defb 0eeh,0eeh,0eeh,0deh,03ch,0fch,0f8h,0e0h	; 5640  ....<...
	defb 000h,00fh,03fh,07fh,078h,0f7h,0efh,0efh	; 5648  ..?.x...
	defb 0eeh,0efh,0efh,0efh,0e0h,0efh,0efh,0efh	; 5650  ........
	defb 0eeh,0efh,0efh,0f7h,078h,07fh,03fh,00fh	; 5658  ....x.?.
	defb 000h,0f8h,0f8h,0f9h,001h,0fbh,0fbh,0fbh	; 5660  ........
	defb 003h,0f3h,0f3h,0f3h,003h,0f3h,0f3h,0f3h	; 5668  ........
	defb 003h,0fbh,0fbh,0fbh,001h,0f9h,0f8h,0f8h	; 5670  ........
	defb 000h,03fh,0ffh,0ffh,0e0h,0dfh,0bfh,0bfh	; 5678  .?......
	defb 0b8h,0b7h,0b7h,0b7h,0b0h,0b7h,0b7h,0b7h	; 5680  ........
	defb 0b8h,0bfh,0bfh,0dfh,0e0h,0ffh,0ffh,03fh	; 5688  .......?
	defb 000h,0f8h,0f8h,0f8h,000h,0f8h,0f8h,0f8h	; 5690  ........
	defb 000h,0f8h,0f8h,0f8h,018h,0d8h,0d9h,0d9h	; 5698  ........
	defb 0d9h,0dbh,0dbh,0dbh,01fh,0feh,0feh,0feh	; 56a0  ........
	defb 000h,006h,00fh,01fh,01fh,039h,036h,036h	; 56a8  .....966
	defb 076h,06fh,06fh,0efh,0d9h,0d9h,0d9h,0b0h	; 56b0  voo.....
	defb 0b0h,0bfh,06fh,06fh,060h,0cfh,0cfh,0cfh	; 56b8  ..oo`...
	defb 01ch,022h,05dh,05dh,0d9h,0d5h,0e2h,0fch	; 56c0  ."]]....
	defb 0e0h,060h,060h,070h,0b0h,0b0h,0b8h,0d8h	; 56c8  .``p....
	defb 0d8h,0dch,0ech,0ech,00eh,0feh,0feh,0feh	; 56d0  ........

; ======================================================================
; CODIGO 0x56d8..0x58c0  (488 bytes)
; ======================================================================



; ----------------------------------------------------------------------
; ===== MODO DE PRUEBA =====
; ----------------------------------------------------------------------
modo_de_prueba:		; Se llega con la clave de 0x8D80
	xor a			;56d8
	ld (0e2a8h),a		;56d9   ; cuantas direcciones de la clave van bien
	ld (0e29bh),a		;56dc   ; el sonido 1
	ld a,001h		;56df   ; la palanca tiene que soltarse antes de valer
	ld (0e2c5h),a		;56e1   ; las vidas
	pop af			;56e4   ; no vuelve al que llamo
	call borra_campo		;56e5
	call quita_objetos		;56e8
	call pinta_sprites		;56eb
	ld hl,058c3h		;56ee   ; "TEST MODE"
	ld de,0386bh		;56f1
	call pon_texto		;56f4
	ld hl,058d8h		;56f7   ; "SOUND TEST"
	ld de,038eah		;56fa
	call pon_texto		;56fd
	ld hl,038f5h		;5700   ; el numero de sonido
	ld a,001h		;5703
	call dos_cifras		;5705
	ld de,0392ah		;5708
	ld hl,058cdh		;570b   ; "GAME LEVEL"
	call pon_texto		;570e
	ld de,0396ah		;5711
	ld hl,058f1h		;5714   ; "EXIT"
	call pon_texto		;5717
	ld de,03935h		;571a
	ld a,(0e2b2h)		;571d   ; el nivel: 36, easy; 20, hard
	cp 024h		;5720   ; el que hay
	jr z,nivel_easy		;5722
	cp 014h		;5724
	jr nz,nivel_raro		;5726
	ld hl,058eah		;5728   ; "hard"
	jr pinta_nivel		;572b
nivel_raro:
	ld hl,058f6h		;572d   ; "crazy!": solo si el nivel no es ni easy ni hard, y no hay manera de ponerlo
	jr pinta_nivel		;5730
nivel_easy:
	ld hl,058e3h		;5732   ; "easy"
pinta_nivel:
	call pon_texto		;5735
prueba_sonido:		; La flecha en SOUND TEST
	ld de,038e8h		;5738
	ld hl,058c0h		;573b   ; la flecha
	call pon_texto		;573e
	ld hl,03928h		;5741   ; borra la de debajo
	ld a,020h		;5744
	call 0004dh		;5746   ; BIOS WRTVRM - Writes data in VRAM
	inc hl			;5749
	ld a,020h		;574a
	call 0004dh		;574c   ; BIOS WRTVRM - Writes data in VRAM
bucle_sonido:
	xor a			;574f
	ld (0f000h),a		;5750   ; vacia el primer hueco de la cola
	call lee_los_dos		;5753   ; los botones
	ld a,(0e28dh)		;5756   ; la direccion apretada: 4, ninguna
	cp 001h		;5759   ; a la izquierda, el anterior
	jr z,sonido_anterior		;575b
	cp 007h		;575d   ; a la derecha, el siguiente
	jr z,sonido_siguiente		;575f
	cp 003h		;5761   ; abajo
	jr nz,palanca_suelta		;5763
	ld a,(0e2c5h)		;5765   ; las vidas
	or a			;5768   ; hay que soltar la palanca entre una y otra
	jr nz,repeticion_corta		;5769
	inc a			;576b
	ld (0e2c5h),a		;576c   ; las vidas
	jp prueba_nivel		;576f   ; baja a GAME LEVEL
palanca_suelta:
	xor a			;5772
	ld (0e2c5h),a		;5773   ; las vidas
repeticion_corta:
	ld a,001h		;5776   ; el primer paso, sin esperar
	ld (0e291h),a		;5778   ; el arma
mira_disparo_sonido:
	ld a,(0e293h)		;577b   ; el disparo
	bit 4,a		;577e
	jr nz,disparo_suelto		;5780
	ld a,(0e2b3h)		;5782   ; para que un boton apretado valga una vez
	or a			;5785   ; ya estaba apretado
	jr nz,cuadro_sonido		;5786
	inc a			;5788
	ld (0e2b3h),a		;5789   ; para que un boton apretado valga una vez
	call silencio		;578c   ; calla lo que suene
	ld a,(0e29bh)		;578f   ; cuantos objetos hay (en el modo de prueba, el sonido elegido)
	inc a			;5792   ; los sonidos van desde el 1
	call pide_sonido		;5793   ; y toca el elegido
	jr cuadro_sonido		;5796
disparo_suelto:
	xor a			;5798
	ld (0e2b3h),a		;5799   ; para que un boton apretado valga una vez
cuadro_sonido:
	call cuadro		;579c
	jr bucle_sonido		;579f
sonido_anterior:
	ld a,(0e291h)		;57a1   ; el arma
	dec a			;57a4
	ld (0e291h),a		;57a5   ; el arma
	jr z,espera_larga		;57a8
	cp 080h		;57aa   ; a los pocos cuadros
	jr nz,mira_disparo_sonido		;57ac
	ld a,084h		;57ae   ; y luego, cada cuatro
	jr baja_sonido		;57b0
espera_larga:
	ld a,0a0h		;57b2   ; 32 cuadros antes de repetir
baja_sonido:
	ld (0e291h),a		;57b4   ; el arma
	ld a,(0e29bh)		;57b7   ; cuantos objetos hay (en el modo de prueba, el sonido elegido)
	or a			;57ba   ; del primero
	jr z,al_ultimo		;57bb
	dec a			;57bd
	jr pinta_sonido		;57be
al_ultimo:
	ld a,015h		;57c0   ; al 22
pinta_sonido:
	ld (0e29bh),a		;57c2   ; cuantos objetos hay (en el modo de prueba, el sonido elegido)
	ld hl,038f5h		;57c5
	inc a			;57c8   ; su numero, desde el 1
	call dos_cifras		;57c9
	jr mira_disparo_sonido		;57cc
sonido_siguiente:
	ld a,(0e291h)		;57ce   ; el arma
	dec a			;57d1
	ld (0e291h),a		;57d2   ; el arma
	jr z,espera_larga2		;57d5
	cp 080h		;57d7   ; a los pocos cuadros
	jr nz,mira_disparo_sonido		;57d9
	ld a,084h		;57db   ; y luego, cada cuatro
	jr sube_sonido		;57dd
espera_larga2:
	ld a,0a0h		;57df   ; 32 cuadros antes de repetir
sube_sonido:
	ld (0e291h),a		;57e1   ; el arma
	ld a,(0e29bh)		;57e4   ; cuantos objetos hay (en el modo de prueba, el sonido elegido)
	cp 015h		;57e7   ; el 22 es el ultimo
	jr z,al_primero		;57e9
	inc a			;57eb
	jr pinta_sonido		;57ec
al_primero:
	xor a			;57ee
	jr pinta_sonido		;57ef
suelta_palanca:
	xor a			;57f1
	ld (0e2c5h),a		;57f2   ; las vidas
	ret			;57f5
prueba_nivel:		; La flecha en GAME LEVEL
	ld de,03928h		;57f6
	ld hl,058c0h		;57f9   ; la flecha
	call pon_texto		;57fc
	ld de,038e8h		;57ff   ; y borra las otras dos
	ld hl,058fdh		;5802
	call pon_texto		;5805
	ld de,03968h		;5808
	ld hl,058fdh		;580b
	call pon_texto		;580e
	xor a			;5811
	ld (0e2b3h),a		;5812   ; para que un boton apretado valga una vez
bucle_nivel:
	xor a			;5815
	ld (0f000h),a		;5816   ; la cola de sonidos
	call lee_los_dos		;5819   ; los botones
	ld a,(0e28dh)		;581c   ; la direccion apretada: 4, ninguna
	cp 005h		;581f   ; arriba
	jp nz,mira_abajo_nivel		;5821
	ld a,(0e2c5h)		;5824   ; las vidas
	or a			;5827
	jr nz,mira_disparo_nivel		;5828   ; hay que soltar la palanca
	inc a			;582a
	ld (0e2c5h),a		;582b   ; las vidas
	jp prueba_sonido		;582e   ; a SOUND TEST
mira_abajo_nivel:
	cp 003h		;5831   ; abajo
	jp nz,nada_nivel		;5833
	ld a,(0e2c5h)		;5836   ; las vidas
	or a			;5839
	jr nz,mira_disparo_nivel		;583a
	jp prueba_salir		;583c   ; a EXIT
nada_nivel:
	cp 004h		;583f
	call z,suelta_palanca		;5841
mira_disparo_nivel:
	ld a,(0e293h)		;5844   ; el disparo
	bit 4,a		;5847
	jr nz,disparo_suelto_nivel		;5849
	ld a,(0e2b3h)		;584b   ; para que un boton apretado valga una vez
	or a			;584e   ; ya estaba apretado
	jr nz,cuadro_nivel		;584f
	inc a			;5851
	ld (0e2b3h),a		;5852   ; para que un boton apretado valga una vez
	ld a,(0e2b2h)		;5855   ; el nivel: 36, easy; 20, hard
	cp 024h		;5858   ; el que hay
	jr z,pone_hard		;585a
	ld a,024h		;585c   ; de hard a easy: una oleada cada 36 cuadros
	ld (0e2b2h),a		;585e   ; el nivel: 36, easy; 20, hard
	ld de,03935h		;5861
	ld hl,058e3h		;5864
	jr cambia_nivel		;5867
pone_hard:
	ld a,014h		;5869   ; de easy a hard: una cada 20
	ld (0e2b2h),a		;586b   ; el nivel: 36, easy; 20, hard
	ld de,03935h		;586e
	ld hl,058eah		;5871
cambia_nivel:
	call pon_texto		;5874   ; lo escribe
	xor a			;5877   ; y se vuelve a la fase 1
	ld (0e2d4h),a		;5878   ; la fase, desde cero
	jr cuadro_nivel		;587b
disparo_suelto_nivel:
	xor a			;587d
	ld (0e2b3h),a		;587e   ; para que un boton apretado valga una vez
cuadro_nivel:
	call cuadro		;5881
	jr bucle_nivel		;5884
prueba_salir:		; La flecha en EXIT
	ld de,03928h		;5886
	ld hl,058fdh		;5889   ; borra la anterior
	call pon_texto		;588c
	ld de,03968h		;588f
	ld hl,058c0h		;5892   ; la flecha
	call pon_texto		;5895
bucle_salir:
	xor a			;5898
	ld (0f000h),a		;5899   ; la cola de sonidos
	call lee_los_dos		;589c   ; los botones
	ld a,(0e28dh)		;589f   ; la direccion apretada: 4, ninguna
	cp 005h		;58a2   ; arriba
	jr nz,mira_disparo_salir		;58a4
	ld (0e2c5h),a		;58a6   ; las vidas
	jp prueba_nivel		;58a9   ; a GAME LEVEL
mira_disparo_salir:
	ld a,(0e293h)		;58ac   ; el disparo
	bit 4,a		;58af
	jr z,sale_de_prueba		;58b1
	call cuadro		;58b3
	jr bucle_salir		;58b6
sale_de_prueba:
	ld a,001h		;58b8
	ld (0e2b3h),a		;58ba   ; para que un boton apretado valga una vez
	jp menu_principal		;58bd   ; al menu

; ----------------------------------------------------------------------
; DATOS textos_prueba: La flecha y los textos del modo de prueba: "TEST MODE",
;   "GAME LEVEL", "SOUND TEST", "easy", "hard", "EXIT", "crazy!" y dos blancos
;   0x58c0..0x5900  (64 bytes)
DATA_textos_prueba:
	defb 002h,0f5h,0f6h	; 58c0
	defb 009h,054h,045h,053h,054h,020h,04dh,04fh,044h,045h	; 58c3  .TEST MODE
	defb 00ah,047h,041h,04dh,045h,020h,04ch,045h,056h,045h,04ch	; 58cd  .GAME LEVEL
	defb 00ah,053h,04fh,055h,04eh,044h,020h,054h,045h,053h,054h	; 58d8  .SOUND TEST
	defb 004h,065h,061h,073h,079h,020h,020h	; 58e3
	defb 006h,068h,061h,072h,064h,020h,020h	; 58ea
	defb 004h,045h,058h,049h,054h	; 58f1
	defb 006h,063h,072h,061h,07ah,079h,03eh	; 58f6
	defb 002h,020h,020h	; 58fd

; ======================================================================
; CODIGO 0x5900..0x5947  (71 bytes)
; ======================================================================


tecla_stop_suelta:		; Igual que 0x4FA1; nadie la llama
	ld a,007h		;5900   ; la fila 7 del teclado
	call 00141h		;5902   ; BIOS SNSMAT - Returns the value of the specified line from the keyboard matrix
	bit 4,a		;5905   ; STOP
	ret			;5907

; ----------------------------------------------------------------------
; ===== LOS OBJETOS =====
; ----------------------------------------------------------------------
mueve_objetos:		; La rutina de cada ficha segun su tipo, y despues 0x5A64
	xor a			;5908
	ld (0e29bh),a		;5909   ; se cuentan de nuevo
	ld b,017h		;590c   ; 23 fichas
	ld ix,0e000h		;590e   ; la nave es la primera
un_objeto:
	push bc			;5912
	push ix		;5913
	ld a,(ix+004h)		;5915   ; su tipo
	or a			;5918   ; tipo 0: hueco libre
	jp z,siguiente_objeto		;5919
	ld a,b			;591c   ; quedan por mirar
	cp 014h		;591d   ; la nave y sus tres disparos no cuentan
	jr nc,rutina_del_tipo		;591f
	ld hl,0e29bh		;5921   ; un enemigo, una bala o un premio
	inc (hl)			;5924
rutina_del_tipo:
	ld a,(ix+004h)		;5925   ; su tipo
rutina_del_tipo_a:		; Con el tipo en A: se entra aqui desde las rutinas que devuelven el objeto a lo que era
	ld l,a			;5928
	ld h,000h		;5929
	add hl,hl			;592b   ; dos bytes por tipo
	ld de,05947h		;592c   ; la tabla
	add hl,de			;592f
	ld a,(hl)			;5930
	inc hl			;5931
	ld h,(hl)			;5932
	ld l,a			;5933
	ld de,despues_de_la_rutina		;5934   ; al volver, a 0x5939
	push de			;5937
	jp (hl)			;5938   ; a su rutina
despues_de_la_rutina:
	call mueve_objeto		;5939   ; moverlo, animarlo y lo que toque
siguiente_objeto:
	pop ix		;593c
	ld bc,0001ch		;593e   ; de ficha en ficha
	add ix,bc		;5941
	pop bc			;5943
	djnz un_objeto		;5944
	ret			;5946

; ----------------------------------------------------------------------
; DATOS tabla_tipos: Las rutinas de los 142 tipos de objeto, de 0x00 a 0x8D
;   0x5947..0x5a63  (284 bytes)
DATA_tabla_tipos:
	defw 05a63h,05ed7h,06051h,06092h,060abh,060cch,060e6h,06132h	; 5947
	defw 06185h,06245h,062bfh,0636dh,064beh,06594h,06635h,0667bh	; 5957
	defw 0681bh,06838h,0684fh,06866h,0687dh,068a7h,068a8h,068e2h	; 5967
	defw 0690ah,0696dh,06981h,069bbh,069fdh,06a22h,06a73h,06a80h	; 5977
	defw 06abbh,06b37h,06b5ah,06bc2h,06c29h,06c8dh,06ca8h,06d01h	; 5987
	defw 06d06h,06d6fh,06d9ah,06e3bh,06efch,06f24h,06f29h,06f8ah	; 5997
	defw 06fc7h,06fc7h,06fc7h,06fc8h,06fedh,06fffh,06fc7h,0701ah	; 59a7
	defw 06fc7h,070b6h,07140h,071bfh,071c4h,071e2h,0725fh,0726eh	; 59b7
	defw 072cfh,072d4h,072d9h,072deh,072e3h,072e8h,072edh,072f2h	; 59c7
	defw 0736fh,073a1h,073aeh,073b3h,07469h,07512h,07517h,0757dh	; 59d7
	defw 075adh,07673h,076ech,07722h,07758h,077beh,077f0h,0780ah	; 59e7
	defw 0780bh,07839h,0787bh,07892h,078cah,07914h,07960h,07978h	; 59f7
	defw 079b8h,07a54h,07a81h,07a9bh,07aa8h,07b00h,07b4eh,07b5ch	; 5a07
	defw 07b9eh,07be9h,07c4bh,07c9bh,07cebh,07df5h,07df6h,07e24h	; 5a17
	defw 07e2dh,07e51h,07ec9h,07f6bh,07f9eh,07fe5h,08048h,08090h	; 5a27
	defw 080ddh,08132h,0815ah,0817ah,081a8h,081cdh,081deh,081efh	; 5a37
	defw 08231h,0834ch,0833ch,0834dh,08376h,08382h,08400h,08419h	; 5a47
	defw 08427h,08435h,0847fh,084b2h,084b2h,084dah	; 5a57

; ======================================================================
; CODIGO 0x5a63..0x5c47  (484 bytes)
; ======================================================================


tipo_00:		; Hueco libre
	ret			;5a63
mueve_objeto:		; Lo comun a todos, segun los avisos de +8
	bit 3,(ix+008h)		;5a64   ; ¿tira de el hacia una altura?
	call nz,tira_vertical		;5a68   ; +15, la altura a la que tira
	bit 6,(ix+008h)		;5a6b   ; ¿tira de el hacia una columna?
	call nz,tira_horizontal		;5a6f   ; +16, la columna
	ld c,(ix+008h)		;5a72   ; lo que se le mueve
	bit 7,c		;5a75
	jp nz,borra_objeto		;5a77   ; borrarlo
	bit 0,c		;5a7a
	call nz,mueve_vertical		;5a7c   ; lo mueve arriba o abajo
	bit 1,c		;5a7f
	call nz,mueve_horizontal		;5a81   ; y a los lados
	bit 5,c		;5a84
	call nz,suelta_hijo		;5a86   ; suelta lo de +12
	bit 2,c		;5a89
	jp nz,anima		;5a8b   ; el dibujo siguiente
	bit 4,c		;5a8e
	jp nz,primer_dibujo		;5a90   ; o el primero
	ret			;5a93
borra_objeto:
	ld a,(ix+004h)		;5a94   ; su tipo
	dec a			;5a97
	cp 00ah		;5a98   ; los tipos 1 a 10...
	jr c,limpia_objeto		;5a9a   ; ...saltan a la instruccion siguiente: no hace nada
limpia_objeto:
	push ix		;5a9c
	pop hl			;5a9e
	ld (hl),0e0h		;5a9f   ; altura 224: fuera de la pantalla
	ld b,01bh		;5aa1   ; los otros 27 bytes
	xor a			;5aa3
un_cero:
	inc hl			;5aa4
	ld (hl),a			;5aa5
	djnz un_cero		;5aa6
	ld c,000h		;5aa8   ; y ningun aviso para el resto de esta vuelta
	ret			;5aaa
mueve_vertical:
	ld h,(ix+000h)		;5aab   ; su altura
	ld l,(ix+005h)		;5aae   ; la fraccion de la altura
	ld e,(ix+00ah)		;5ab1   ; la velocidad vertical, fraccion
	ld d,(ix+00bh)		;5ab4   ; la velocidad vertical
	add hl,de			;5ab7   ; altura y fraccion, mas la velocidad
	ld (ix+000h),h		;5ab8   ; su altura
	ld (ix+005h),l		;5abb   ; la fraccion de la altura
	ld a,h			;5abe
	cp 0c0h		;5abf   ; 192: fuera por arriba o por abajo
	ret c			;5ac1
	bit 3,(ix+007h)		;5ac2   ; ¿no se borra al salirse?
	ret nz			;5ac6
	jp borra_objeto		;5ac7   ; borrado
ret_suelto:		; Un ret al que nadie llega
	ret			;5aca
mueve_horizontal:
	ld h,(ix+001h)		;5acb   ; su columna
	ld l,(ix+006h)		;5ace   ; la fraccion de la columna
	ld e,(ix+00ch)		;5ad1   ; la velocidad horizontal, fraccion
	ld d,(ix+00dh)		;5ad4   ; la velocidad horizontal
	add hl,de			;5ad7   ; columna y fraccion, mas la velocidad
	ld (ix+001h),h		;5ad8   ; su columna
	ld (ix+006h),l		;5adb   ; la fraccion de la columna
	ld a,h			;5ade
	cp 0f1h		;5adf   ; 241: fuera por un lado
	ret c			;5ae1
	bit 3,(ix+007h)		;5ae2   ; ¿no se borra al salirse?
	ret nz			;5ae6
	jp borra_objeto		;5ae7   ; borrado
anima:
	dec (ix+00eh)		;5aea   ; los cuadros que le quedan al dibujo
	ret nz			;5aed   ; aun le quedan cuadros a este dibujo
	ld a,(ix+00fh)		;5aee   ; los cuadros por dibujo
	ld (ix+00eh),a		;5af1   ; los cuadros que le quedan al dibujo
	ld a,(ix+010h)		;5af4   ; el paso de la animacion
	add a,a			;5af7   ; dos bytes por paso: dibujo y color
	ld e,a			;5af8
pon_dibujo:
	ld d,000h		;5af9
	ld l,(ix+013h)		;5afb   ; la lista de dibujos, byte bajo
	ld h,(ix+014h)		;5afe   ; la lista de dibujos, byte alto
	add hl,de			;5b01
	ld a,(hl)			;5b02
	ld (ix+002h),a		;5b03   ; su dibujo
	inc hl			;5b06
	ld a,(hl)			;5b07
	ld (ix+003h),a		;5b08   ; su color
	ld a,(ix+010h)		;5b0b   ; el paso de la animacion
	inc a			;5b0e   ; el paso siguiente
	ld (ix+010h),a		;5b0f   ; el paso de la animacion
	cp (ix+011h)		;5b12   ; los pasos de la animacion
	ret c			;5b15   ; no era el ultimo
	ld (ix+010h),000h		;5b16   ; vuelta al primero
	ret			;5b1a
primer_dibujo:
	ld e,000h		;5b1b   ; el paso 0
	res 4,(ix+008h)		;5b1d   ; quita: volver al primer dibujo
	jp pon_dibujo		;5b21
pon_ficha:		; Copia los 17 bytes de DE desde +8: avisos, velocidades y animacion
	push ix		;5b24
	pop hl			;5b26
	ld bc,00008h		;5b27   ; desde +8
	add hl,bc			;5b2a
	ex de,hl			;5b2b
	ld bc,00011h		;5b2c   ; hasta +18
	ldir		;5b2f
	set 7,(ix+007h)		;5b31   ; y ya cuenta para los choques
	ret			;5b35
suelta_hijo:
	push bc			;5b36
	call suelta_hijo_2		;5b37
	pop bc			;5b3a
	ret			;5b3b
suelta_hijo_2:		; Un objeto del tipo +12 en el primer hueco libre
	ld hl,0e074h		;5b3c   ; el tipo del primer hueco
	ld de,0001ch		;5b3f   ; de ficha en ficha
	ld b,013h		;5b42   ; 19
busca_hueco_hijo:
	ld a,(hl)			;5b44
	or a			;5b45   ; tipo 0: libre
	jp z,pone_hijo		;5b46
	add hl,de			;5b49
	djnz busca_hueco_hijo		;5b4a
	ret			;5b4c
pone_hijo:
	ld a,(ix+012h)		;5b4d   ; que tipo
	ld (hl),a			;5b50
	dec hl			;5b51
	dec hl			;5b52
	dec hl			;5b53
	ld a,(ix+001h)		;5b54   ; desde la misma columna
	ld (hl),a			;5b57
	dec hl			;5b58
	ld a,(ix+000h)		;5b59   ; y la misma altura
	ld (hl),a			;5b5c
	set 6,(ix+007h)		;5b5d   ; apunta: ya ha soltado
	res 5,(ix+008h)		;5b61   ; ya esta suelto
	ret			;5b65

; ----------------------------------------------------------------------
; ===== CHOQUES =====
; ----------------------------------------------------------------------
choques:		; La nave y sus tres disparos, contra las 19 fichas
	ld ix,0e000h		;5b66   ; la nave
	ld bc,0130dh		;5b6a   ; contra los tipos 0x0E en adelante: balas, premios y enemigos
	call choca_con_todos		;5b6d
	ld ix,0e01ch		;5b70   ; el primer disparo
	bit 7,(ix+007h)		;5b74   ; si hay disparo
	jr z,choca_disparo2		;5b78
	ld bc,01313h		;5b7a   ; contra los 0x14 en adelante: las balas y los premios no se rompen
	call choca_con_todos		;5b7d
choca_disparo2:
	ld ix,0e038h		;5b80   ; el segundo
	bit 7,(ix+007h)		;5b84   ; ¿ya preparado, y se puede chocar con el?
	jr z,choca_disparo3		;5b88
	ld bc,01313h		;5b8a   ; los mismos
	call choca_con_todos		;5b8d
choca_disparo3:
	ld ix,0e054h		;5b90   ; el tercero
	bit 7,(ix+007h)		;5b94   ; ¿ya preparado, y se puede chocar con el?
	ret z			;5b98
	ld bc,01313h		;5b99   ; los mismos
choca_con_todos:
	ld a,c			;5b9c   ; el tipo mas bajo, menos uno
	ld (0e2e3h),a		;5b9d   ; hasta que tipo no se choca
	ld iy,0e070h		;5ba0   ; la primera ficha de enemigo
choca_con_uno:
	push bc			;5ba4
	call hay_choque		;5ba5
	pop bc			;5ba8
	jp c,se_tocan		;5ba9   ; se tocan
	ld de,0001ch		;5bac   ; el siguiente
	add iy,de		;5baf
	djnz choca_con_uno		;5bb1
	ret			;5bb3
se_tocan:		; Cada uno apunta que era el otro y cambia de tipo segun la tabla 0x5E47
	ld e,(iy+004h)		;5bb4   ; lo que era el enemigo
	ld d,(iy+01bh)		;5bb7   ; con quien ha chocado
	ld (iy+01bh),e		;5bba   ; se guarda en su +1B
	ld (ix+01bh),e		;5bbd   ; y en el +1B del que lo ha tocado
	ld c,(ix+004h)		;5bc0   ; el tipo del que ha tocado
	ld b,000h		;5bc3
	ld hl,05e47h		;5bc5   ; en que se convierte
	add hl,bc			;5bc8
	ld a,(hl)			;5bc9
	ld (ix+004h),a		;5bca   ; su tipo
	ld c,(iy+004h)		;5bcd   ; y el tipo del enemigo
	ld hl,05e47h		;5bd0
	add hl,bc			;5bd3
	ld a,(hl)			;5bd4   ; si no cambia...
	cp e			;5bd5
	jr z,no_cambia		;5bd6
	ld (iy+004h),a		;5bd8   ; pasa a ser otra cosa
	ret			;5bdb
no_cambia:
	ld (iy+01bh),d		;5bdc   ; ...se deja como estaba
	ret			;5bdf
hay_choque:		; Acarreo si se tocan las cajas de IX y de IY
	ld a,(0e2e3h)		;5be0   ; hasta que tipo no se choca
	cp (iy+004h)		;5be3   ; ese tipo no choca
	ret nc			;5be6
	or a			;5be7
	bit 7,(ix+007h)		;5be8   ; IX no esta listo
	ret z			;5bec
	bit 7,(iy+007h)		;5bed   ; IY no esta listo
	ret z			;5bf1
	ld hl,(0e2dch)		;5bf2   ; las cajas, por dibujo: principio y largo, en vertical y en horizontal
	ld c,(ix+002h)		;5bf5   ; el dibujo es multiplo de cuatro: cuatro bytes por dibujo
	ld b,000h		;5bf8
	add hl,bc			;5bfa
	ld a,(hl)			;5bfb
	add a,(ix+000h)		;5bfc   ; donde empieza la caja, en alto
	ld d,a			;5bff
	inc hl			;5c00
	add a,(hl)			;5c01   ; y donde acaba
	ld e,a			;5c02
	ld hl,(0e2dch)		;5c03   ; la tabla de cajas de choque
	ld c,(iy+002h)		;5c06   ; la del otro
	ld b,000h		;5c09
	add hl,bc			;5c0b
	ld a,(hl)			;5c0c
	add a,(iy+000h)		;5c0d   ; donde empieza
	ld b,a			;5c10
	inc hl			;5c11
	add a,(hl)			;5c12   ; y donde acaba
	ld c,a			;5c13
	ld a,d			;5c14
	cp b			;5c15   ; cual empieza mas abajo
	jr nc,mira_alto		;5c16
	ld c,e			;5c18   ; el final del de arriba
	ld a,b			;5c19
mira_alto:
	cp c			;5c1a
	ret nc			;5c1b   ; no se cruzan
	ld hl,(0e2dch)		;5c1c   ; lo mismo a los lados
	inc hl			;5c1f   ; dos bytes mas alla
	inc hl			;5c20
	push hl			;5c21
	ld c,(ix+002h)		;5c22   ; su dibujo
	ld b,000h		;5c25
	add hl,bc			;5c27
	ld a,(hl)			;5c28
	add a,(ix+001h)		;5c29   ; donde empieza la caja, a lo ancho
	ld d,a			;5c2c
	inc hl			;5c2d
	add a,(hl)			;5c2e   ; y donde acaba
	ld e,a			;5c2f
	pop hl			;5c30
	ld c,(iy+002h)		;5c31   ; su dibujo
	ld b,000h		;5c34
	add hl,bc			;5c36
	ld a,(hl)			;5c37
	add a,(iy+001h)		;5c38   ; donde empieza la otra
	ld b,a			;5c3b
	inc hl			;5c3c
	add a,(hl)			;5c3d   ; y donde acaba
	ld c,a			;5c3e
	ld a,d			;5c3f
	cp b			;5c40   ; cual empieza mas a la derecha
	jr nc,mira_ancho		;5c41
	ld a,b			;5c43   ; el final del de la izquierda
	ld c,e			;5c44
mira_ancho:
	cp c			;5c45   ; acarreo: se cruzan
	ret			;5c46

; ----------------------------------------------------------------------
; DATOS cajas_0: Las cajas de choque de los 64 dibujos con el primer juego de
;   enemigos: alto (principio y largo) y ancho (principio y largo)
;   0x5c47..0x5d47  (256 bytes)
DATA_cajas_0:
	defb 004h,009h,001h,010h	; 5c47
	defb 004h,009h,001h,010h	; 5c4b
	defb 000h,00fh,000h,00fh	; 5c4f
	defb 000h,00fh,000h,00fh	; 5c53
	defb 000h,00fh,000h,00fh	; 5c57
	defb 000h,00fh,000h,00fh	; 5c5b
	defb 000h,00fh,000h,00fh	; 5c5f
	defb 006h,004h,006h,004h	; 5c63
	defb 006h,005h,000h,00fh	; 5c67
	defb 001h,00eh,000h,00fh	; 5c6b
	defb 008h,001h,000h,00ch	; 5c6f
	defb 004h,028h,000h,00fh	; 5c73
	defb 001h,01eh,001h,01eh	; 5c77
	defb 000h,000h,000h,000h	; 5c7b
	defb 000h,000h,000h,000h	; 5c7f
	defb 000h,000h,000h,000h	; 5c83
	defb 004h,068h,000h,00fh	; 5c87
	defb 000h,00fh,000h,00fh	; 5c8b
	defb 004h,007h,004h,007h	; 5c8f
	defb 002h,00bh,002h,00bh	; 5c93
	defb 000h,00fh,000h,00fh	; 5c97
	defb 005h,006h,006h,005h	; 5c9b
	defb 005h,006h,005h,005h	; 5c9f
	defb 001h,00eh,000h,00fh	; 5ca3
	defb 001h,00eh,001h,00eh	; 5ca7
	defb 001h,00eh,001h,00eh	; 5cab
	defb 001h,00eh,001h,00eh	; 5caf
	defb 001h,00eh,001h,00eh	; 5cb3
	defb 000h,000h,000h,000h	; 5cb7
	defb 000h,000h,000h,000h	; 5cbb
	defb 000h,000h,000h,000h	; 5cbf
	defb 000h,000h,000h,000h	; 5cc3
	defb 000h,00fh,000h,00fh	; 5cc7
	defb 000h,00fh,003h,00ah	; 5ccb
	defb 000h,00fh,000h,00fh	; 5ccf
	defb 003h,00ah,003h,00ah	; 5cd3
	defb 000h,00fh,000h,00fh	; 5cd7
	defb 003h,00ah,001h,00dh	; 5cdb
	defb 000h,00fh,001h,00dh	; 5cdf
	defb 001h,00dh,001h,00dh	; 5ce3
	defb 001h,00dh,000h,00eh	; 5ce7
	defb 001h,00dh,000h,00fh	; 5ceb
	defb 001h,00dh,000h,00fh	; 5cef
	defb 001h,00dh,001h,00dh	; 5cf3
	defb 002h,00eh,002h,00bh	; 5cf7
	defb 000h,00fh,006h,004h	; 5cfb
	defb 002h,00ch,002h,00ch	; 5cff
	defb 002h,00ch,001h,00eh	; 5d03
	defb 002h,00bh,000h,00eh	; 5d07
	defb 000h,00eh,003h,009h	; 5d0b
	defb 000h,00eh,004h,00bh	; 5d0f
	defb 000h,00eh,000h,00eh	; 5d13
	defb 002h,00ch,000h,00fh	; 5d17
	defb 002h,00ch,000h,00fh	; 5d1b
	defb 002h,00ch,000h,00fh	; 5d1f
	defb 005h,005h,004h,007h	; 5d23
	defb 004h,008h,000h,00fh	; 5d27
	defb 004h,008h,000h,00fh	; 5d2b
	defb 003h,009h,000h,00fh	; 5d2f
	defb 003h,009h,003h,009h	; 5d33
	defb 003h,009h,006h,007h	; 5d37
	defb 003h,009h,003h,009h	; 5d3b
	defb 003h,009h,000h,00fh	; 5d3f
	defb 000h,00fh,000h,00fh	; 5d43

; ----------------------------------------------------------------------
; DATOS cajas_1: Las cajas con el segundo juego
;   0x5d47..0x5e47  (256 bytes)
DATA_cajas_1:
	defb 004h,009h,001h,010h	; 5d47
	defb 004h,009h,001h,010h	; 5d4b
	defb 000h,00fh,000h,00fh	; 5d4f
	defb 000h,00fh,000h,00fh	; 5d53
	defb 000h,00fh,000h,00fh	; 5d57
	defb 000h,00fh,000h,00fh	; 5d5b
	defb 000h,00fh,000h,00fh	; 5d5f
	defb 006h,004h,006h,004h	; 5d63
	defb 006h,005h,000h,00fh	; 5d67
	defb 001h,00eh,000h,00fh	; 5d6b
	defb 008h,001h,000h,00ch	; 5d6f
	defb 004h,028h,000h,00fh	; 5d73
	defb 001h,01eh,001h,01eh	; 5d77
	defb 000h,000h,000h,000h	; 5d7b
	defb 000h,000h,000h,000h	; 5d7f
	defb 000h,000h,000h,000h	; 5d83
	defb 004h,068h,000h,00fh	; 5d87
	defb 000h,00fh,000h,00fh	; 5d8b
	defb 004h,007h,004h,007h	; 5d8f
	defb 002h,00bh,002h,00bh	; 5d93
	defb 000h,00fh,000h,00fh	; 5d97
	defb 005h,006h,006h,005h	; 5d9b
	defb 005h,006h,005h,005h	; 5d9f
	defb 001h,00eh,000h,00fh	; 5da3
	defb 001h,00eh,001h,00eh	; 5da7
	defb 001h,00eh,001h,00eh	; 5dab
	defb 001h,00eh,001h,00eh	; 5daf
	defb 001h,00eh,001h,00eh	; 5db3
	defb 000h,000h,000h,000h	; 5db7
	defb 000h,000h,000h,000h	; 5dbb
	defb 000h,000h,000h,000h	; 5dbf
	defb 000h,000h,000h,000h	; 5dc3
	defb 000h,009h,000h,00fh	; 5dc7
	defb 000h,00fh,006h,003h	; 5dcb
	defb 000h,009h,000h,00fh	; 5dcf
	defb 008h,007h,000h,00fh	; 5dd3
	defb 001h,00dh,000h,00fh	; 5dd7
	defb 001h,00dh,001h,00dh	; 5ddb
	defb 003h,009h,001h,00dh	; 5ddf
	defb 005h,005h,000h,00fh	; 5de3
	defb 001h,00dh,001h,00dh	; 5de7
	defb 002h,00bh,002h,00bh	; 5deb
	defb 003h,009h,003h,009h	; 5def
	defb 005h,00ah,002h,00dh	; 5df3
	defb 001h,00dh,001h,00dh	; 5df7
	defb 001h,00dh,001h,00dh	; 5dfb
	defb 001h,00dh,001h,00dh	; 5dff
	defb 001h,00dh,001h,00dh	; 5e03
	defb 001h,00dh,001h,00dh	; 5e07
	defb 005h,005h,005h,005h	; 5e0b
	defb 002h,00bh,002h,00bh	; 5e0f
	defb 002h,00bh,002h,00bh	; 5e13
	defb 000h,000h,000h,000h	; 5e17
	defb 000h,000h,000h,000h	; 5e1b
	defb 003h,009h,003h,009h	; 5e1f
	defb 002h,00bh,002h,00bh	; 5e23
	defb 002h,00ch,001h,00dh	; 5e27
	defb 001h,00dh,001h,00dh	; 5e2b
	defb 003h,00ch,004h,00ch	; 5e2f
	defb 001h,00bh,002h,009h	; 5e33
	defb 003h,00ch,004h,00ch	; 5e37
	defb 001h,00dh,004h,008h	; 5e3b
	defb 003h,00ch,004h,00ch	; 5e3f
	defb 001h,00bh,000h,00dh	; 5e43

; ----------------------------------------------------------------------
; DATOS tabla_al_chocar: En que tipo se convierte cada tipo cuando lo tocan
;   0x5e47..0x5ed7  (144 bytes)
DATA_tabla_al_chocar:
	defb 000h,00bh,026h,026h,026h,026h,026h,026h,026h,026h,00ah,00bh,00ch,00dh,027h,027h	; 5e47  ..&&&&&&&&....''
	defb 033h,033h,033h,033h,00dh,00dh,00dh,00dh,00dh,00dh,00dh,00dh,00dh,00dh,00dh,00dh	; 5e57  3333............
	defb 00dh,00dh,00dh,025h,025h,025h,026h,027h,00dh,00dh,02ah,034h,03eh,035h,02fh,02fh	; 5e67  ...%%%&'..*4>5//
	defb 00dh,00dh,00dh,033h,034h,035h,00dh,00dh,00dh,039h,034h,035h,025h,03eh,03eh,048h	; 5e77  ...345...945%>>H
	defb 040h,041h,042h,043h,044h,045h,046h,047h,048h,049h,027h,04bh,034h,035h,03eh,00dh	; 5e87  @ABCDEFGHI'K45>.
	defb 050h,034h,035h,035h,034h,058h,058h,03eh,058h,05ah,05ah,00dh,00dh,00dh,00dh,00dh	; 5e97  P4554XX>XZZ.....
	defb 025h,025h,062h,03eh,025h,065h,066h,067h,00dh,00dh,00dh,00dh,06eh,06dh,06eh,00dh	; 5ea7  %%b>%efg....nmn.
	defb 00dh,071h,072h,078h,078h,078h,078h,078h,078h,07ah,07ah,00dh,03eh,07dh,07eh,086h	; 5eb7  .qrxxxxxxzz.>}~.
	defb 083h,00dh,082h,083h,084h,085h,086h,087h,088h,089h,08ah,08dh,03eh,08dh,000h,000h	; 5ec7  ............>...

; ======================================================================
; CODIGO 0x5ed7..0x5efb  (36 bytes)
; ======================================================================



; ----------------------------------------------------------------------
; ===== LA NAVE =====
; ----------------------------------------------------------------------
tipo_01_nave:		; La nave del jugador
	bit 7,(ix+007h)		;5ed7   ; ¿ya preparado, y se puede chocar con el?
	jr nz,$+45		;5edb   ; ya preparada
	ld (ix+000h),060h		;5edd   ; altura 96
	ld (ix+001h),020h		;5ee1   ; columna 32
	ld (ix+002h),004h		;5ee5   ; dibujo 0x04
	ld (ix+003h),00fh		;5ee9   ; blanco
	ld a,080h		;5eed   ; 128 cuadros sin recibir danio
	ld (0e2ach),a		;5eef   ; los cuadros que le quedan a la nave de no recibir danio
	ld de,05efbh		;5ef2   ; su ficha
	call pon_ficha		;5ef5
	jp punta_nave		;5ef8   ; el segundo sprite, la punta

; ----------------------------------------------------------------------
; DATOS ficha_nave: La ficha de la nave, desde +8: avisos, multiplicador,
;   velocidades y animacion
;   0x5efb..0x5f08  (13 bytes)
DATA_ficha_nave:
	defb 004h	; 5efb
	defb 002h	; 5efc
	defw 00000h,00000h	; 5efd
	defb 003h	; 5f01
	defb 003h	; 5f02
	defb 000h	; 5f03
	defb 005h	; 5f04
	defb 000h	; 5f05
	defw 06047h	; 5f06  -> DATA_dibujos_nave

; ======================================================================
; CODIGO 0x5f08..0x6035  (301 bytes)
; ======================================================================


nave_en_marcha:
	ld a,(0e2a5h)		;5f08   ; los cuadros que le quedan al destello del fondo
	or a			;5f0b
	jr z,nave_protegida		;5f0c   ; no hay destello
	dec a			;5f0e
	ld (0e2a5h),a		;5f0f   ; los cuadros que le quedan al destello del fondo
	jr nz,nave_protegida		;5f12   ; aun le queda
	ld bc,00007h		;5f14   ; registro 7: fondo negro otra vez
	call 00047h		;5f17   ; BIOS WRTVDP - Writes data in the VDP-register
nave_protegida:
	ld a,(0e2ach)		;5f1a   ; los cuadros que le quedan a la nave de no recibir danio
	or a			;5f1d
	jr z,mueve_nave		;5f1e   ; no esta protegida
	dec a			;5f20
	ld (0e2ach),a		;5f21   ; los cuadros que le quedan a la nave de no recibir danio
	jr nz,mueve_nave		;5f24   ; aun le queda
	res 2,(ix+008h)		;5f26   ; quita: animarlo
	ld (ix+003h),00fh		;5f2a   ; blanca otra vez
mueve_nave:
	ld a,(0e28dh)		;5f2e   ; la direccion apretada: 4, ninguna
	cp 004h		;5f31   ; quieta
	jp z,mira_arma		;5f33   ; a los disparos
	ld e,a			;5f36
	ld d,000h		;5f37
	ld hl,06035h		;5f39   ; de las nueve direcciones a las dieciseis
	add hl,de			;5f3c
	ld e,(hl)			;5f3d
	call velocidad_de_direccion		;5f3e   ; la velocidad, por dos
	ld e,(ix+00ah)		;5f41   ; la velocidad vertical, fraccion
	ld d,(ix+00bh)		;5f44   ; la velocidad vertical
	ld l,(ix+005h)		;5f47   ; la fraccion de la altura
	ld h,(ix+000h)		;5f4a   ; su altura
	add hl,de			;5f4d   ; la altura nueva
	ld a,h			;5f4e
	cp 010h		;5f4f   ; arriba, hasta 16
	jr nc,tope_abajo		;5f51
	ld h,010h		;5f53
	ld l,000h		;5f55
	jr guarda_altura		;5f57
tope_abajo:
	cp 0a8h		;5f59   ; abajo, hasta 168
	jr c,guarda_altura		;5f5b
	ld h,0a8h		;5f5d
	ld l,000h		;5f5f
guarda_altura:
	ld (ix+000h),h		;5f61   ; su altura
	ld (ix+005h),l		;5f64   ; la fraccion de la altura
	ld e,(ix+00ch)		;5f67   ; la velocidad horizontal, fraccion
	ld d,(ix+00dh)		;5f6a   ; la velocidad horizontal
	ld l,(ix+006h)		;5f6d   ; la fraccion de la columna
	ld h,(ix+001h)		;5f70   ; su columna
	add hl,de			;5f73   ; la columna nueva
	ld a,h			;5f74
	cp 008h		;5f75   ; a la izquierda, hasta 8
	jr nc,tope_derecha		;5f77
	ld h,008h		;5f79
	ld l,000h		;5f7b
	jr guarda_columna		;5f7d
tope_derecha:
	cp 0d0h		;5f7f   ; a la derecha, hasta 208
	jr c,guarda_columna		;5f81
	ld h,0d0h		;5f83
	ld l,000h		;5f85
guarda_columna:
	ld (ix+001h),h		;5f87   ; su columna
	ld (ix+006h),l		;5f8a   ; la fraccion de la columna
mira_arma:		; El arma que toca, segun la casilla encendida de FIRE
	ld a,(0e2a7h)		;5f8d   ; la casilla encendida de la barra FIRE
	bit 7,a		;5f90   ; diez 1 seguidos: el arma especial
	jr z,arma_de_la_casilla		;5f92
	ld a,010h		;5f94   ; la ultima de la tabla
arma_de_la_casilla:
	ld e,a			;5f96
	ld d,000h		;5f97
	ld hl,0648dh		;5f99   ; de casillas a armas
	add hl,de			;5f9c
	ld a,(0e291h)		;5f9d   ; el arma
	cp (hl)			;5fa0   ; es la que ya lleva
	jr z,mira_gatillo		;5fa1
	ld a,(0e290h)		;5fa3   ; los huecos de disparo ocupados, un bit cada uno
	or a			;5fa6   ; hasta que no quede ningun disparo en el aire no se cambia
	jr nz,punta_nave		;5fa7
	ld a,(hl)			;5fa9
	ld (0e291h),a		;5faa   ; el arma
mira_gatillo:
	ld a,(0e293h)		;5fad   ; los botones: a cero, apretado
	bit 4,a		;5fb0   ; el disparo
	jr nz,gatillo_suelto		;5fb2
	ld hl,0e292h		;5fb4   ; los cuadros desde el ultimo disparo
	inc (hl)			;5fb7
	ld a,(hl)			;5fb8
	cp 00ah		;5fb9   ; con el boton apretado, un disparo cada diez cuadros
	jr nz,punta_nave		;5fbb
	ld (hl),000h		;5fbd
	ld a,(0e291h)		;5fbf   ; el arma
	cp 006h		;5fc2   ; el arma 6...
	ld l,a			;5fc4
	ld a,(0e290h)		;5fc5   ; los huecos de disparo ocupados, un bit cada uno
	jr nz,busca_hueco_disparo		;5fc8
	or a			;5fca   ; ...no sale mientras quede cualquier disparo
	jr nz,punta_nave		;5fcb
busca_hueco_disparo:
	ld iy,0e01ch		;5fcd   ; el primer hueco
	cp 007h		;5fd1   ; los tres ocupados
	jr z,punta_nave		;5fd3
	or a			;5fd5
	ld h,a			;5fd6
	jr nz,mira_hueco_2		;5fd7
hueco_1:
	ld (iy+019h),006h		;5fd9   ; +19: los bits que quedan al soltar este hueco
	set 0,h		;5fdd   ; ocupado
lanza:
	ld (iy+01ah),l		;5fdf   ; el arma, en +1A
	ld a,h			;5fe2
	ld (0e290h),a		;5fe3   ; los huecos de disparo ocupados, un bit cada uno
	ld a,(ix+000h)		;5fe6   ; desde la altura de la nave
	ld (iy+000h),a		;5fe9   ; su altura
	ld a,(ix+001h)		;5fec   ; y desde su columna
	ld (iy+001h),a		;5fef   ; su columna
	ld a,(0e291h)		;5ff2   ; el arma
	add a,002h		;5ff5   ; los tipos de los disparos van del 2 al 10, y el 0x89
	ld (iy+004h),a		;5ff7   ; su tipo
	jr punta_nave		;5ffa
mira_hueco_2:
	bit 0,h		;5ffc
	jr z,hueco_1		;5ffe
	ld de,0001ch		;6000   ; de ficha en ficha
	add iy,de		;6003
	bit 1,h		;6005   ; el segundo esta ocupado
	jr nz,hueco_3		;6007
	ld (iy+019h),005h		;6009   ; su cuenta: 5
	set 1,h		;600d   ; ocupado
	jr lanza		;600f
hueco_3:
	add iy,de		;6011
	ld (iy+019h),003h		;6013   ; su cuenta: 3
	set 2,h		;6017   ; ocupado
	jr lanza		;6019
gatillo_suelto:
	ld a,009h		;601b   ; al volver a apretar, sale en el acto
	ld (0e292h),a		;601d   ; los cuadros desde el ultimo disparo
punta_nave:		; El segundo sprite: la punta, cuatro columnas mas alla
	ld hl,0e2f4h		;6020   ; el segundo sprite de la nave
	ld de,0e000h		;6023   ; la altura de la nave
	ld a,(de)			;6026
	ld (hl),a			;6027
	inc de			;6028
	inc hl			;6029
	ld a,(de)			;602a
	add a,004h		;602b   ; cuatro columnas a la derecha
	ld (hl),a			;602d
	inc hl			;602e
	ld (hl),000h		;602f   ; el dibujo 0
	inc hl			;6031
	ld (hl),005h		;6032   ; azul claro
	ret			;6034

; ----------------------------------------------------------------------
; DATOS direccion_de_16: De la direccion del mando (0 a 8) a las 16 de la
;   tabla 0x90FC
;   0x6035..0x603e  (9 bytes)
DATA_direccion_de_16:
	defb 006h,008h,00ah,004h,000h,00ch,002h,000h,00eh	; 6035  .........

; ----------------------------------------------------------------------
; DATOS nueve_bytes: Nueve bytes que no lee nadie: entre la tabla de nueve
;   direcciones y los dibujos de la nave
;   0x603e..0x6047  (9 bytes)
DATA_nueve_bytes:
	defb 003h,007h,003h,007h,007h,003h,001h,003h,001h	; 603e  .........

; ----------------------------------------------------------------------
; DATOS dibujos_nave: Los cinco colores de la nave mientras esta protegida:
;   dibujo y color
;   0x6047..0x6051  (10 bytes)
DATA_dibujos_nave:
	defb 004h,00fh	; 6047
	defb 004h,00bh	; 6049
	defb 004h,00ah	; 604b
	defb 004h,008h	; 604d
	defb 004h,00dh	; 604f

; ======================================================================
; CODIGO 0x6051..0x648d  (1084 bytes)
; ======================================================================


tipo_02_disparo:		; Arma 0: el disparo sencillo, dos a la vez
	bit 7,(ix+007h)		;6051   ; ¿ya preparado, y se puede chocar con el?
	jp nz,avanza_disparo		;6055
	bit 2,(ix+019h)		;6058   ; su cuenta
	jp z,no_sale		;605c   ; el tercer hueco no vale para esta arma
	ld a,00ch		;605f   ; el sonido 12
	call pide_sonido		;6061
	ld (ix+002h),020h		;6064   ; dibujo 0x20
	ld (ix+003h),00dh		;6068   ; magenta
	set 7,(ix+007h)		;606c   ; apunta: ya preparado, y se puede chocar con el
avanza_disparo:		; Ocho puntos por cuadro
	ld l,(ix+006h)		;6070   ; la fraccion de la columna
	ld h,(ix+001h)		;6073   ; su columna
	ld de,00800h		;6076   ; ocho puntos
	add hl,de			;6079
	ld (ix+006h),l		;607a   ; la fraccion de la columna
	ld (ix+001h),h		;607d   ; su columna
	ld a,h			;6080
	cp 0e8h		;6081   ; hasta la columna 232
	ret c			;6083
	ld a,(0e290h)		;6084   ; los huecos
	and (ix+019h)		;6087   ; libra el suyo
	ld (0e290h),a		;608a   ; los huecos de disparo ocupados, un bit cada uno
	ld (ix+008h),080h		;608d   ; a borrar
	ret			;6091
tipo_03_disparo:		; Arma 1: igual, y tres a la vez
	bit 7,(ix+007h)		;6092   ; ¿ya preparado, y se puede chocar con el?
	jr nz,avanza_disparo		;6096   ; ya va
	ld a,00ch		;6098   ; el sonido 12
	call pide_sonido		;609a
	ld (ix+002h),020h		;609d   ; dibujo 0x20
	ld (ix+003h),006h		;60a1   ; rojo oscuro
	set 7,(ix+007h)		;60a5   ; apunta: ya preparado, y se puede chocar con el
	jr avanza_disparo		;60a9
tipo_04_disparo:		; Arma 2: el corchete, dos a la vez
	bit 7,(ix+007h)		;60ab   ; ¿ya preparado, y se puede chocar con el?
	jr nz,avanza_disparo		;60af   ; ya va
	bit 2,(ix+019h)		;60b1   ; su cuenta
	jp z,no_sale		;60b5   ; el tercer hueco no vale para esta arma
	ld a,00dh		;60b8   ; el sonido 13
	call pide_sonido		;60ba
	ld (ix+002h),024h		;60bd   ; dibujo 0x24
	ld (ix+003h),00dh		;60c1   ; magenta
	set 7,(ix+007h)		;60c5   ; apunta: ya preparado, y se puede chocar con el
	jp avanza_disparo		;60c9
tipo_05_disparo:		; Arma 3: el corchete, tres a la vez
	bit 7,(ix+007h)		;60cc   ; ¿ya preparado, y se puede chocar con el?
	jr nz,avanza_disparo		;60d0   ; ya va
	ld a,00dh		;60d2   ; el sonido 13
	call pide_sonido		;60d4
	ld (ix+002h),024h		;60d7   ; dibujo 0x24
	ld (ix+003h),006h		;60db   ; rojo oscuro
	set 7,(ix+007h)		;60df   ; apunta: ya preparado, y se puede chocar con el
	jp avanza_disparo		;60e3
tipo_06_disparo:		; Arma 4: la linea, a dieciseis puntos por cuadro y pegada a la altura de la nave
	bit 7,(ix+007h)		;60e6   ; ¿ya preparado, y se puede chocar con el?
	jp nz,sigue_linea		;60ea
	ld a,00eh		;60ed   ; el sonido 14
	call pide_sonido		;60ef
	ld (ix+002h),028h		;60f2   ; dibujo 0x28
	call azar		;60f6   ; un color al azar
	ld a,h			;60f9
	and 007h		;60fa   ; de los ocho
	or 008h		;60fc   ; de arriba
	ld (ix+003h),a		;60fe   ; su color
	set 7,(ix+007h)		;6101   ; apunta: ya preparado, y se puede chocar con el
sigue_linea:
	ld a,009h		;6105   ; con el boton apretado, sale otra en cuanto hay hueco
	ld (0e292h),a		;6107   ; los cuadros desde el ultimo disparo
	ld a,(0e000h)		;610a   ; la altura de la nave
	ld (ix+000h),a		;610d   ; su altura
	ld l,(ix+006h)		;6110   ; la fraccion de la columna
	ld h,(ix+001h)		;6113   ; su columna
	ld de,01000h		;6116   ; dieciseis puntos
	add hl,de			;6119
	ld (ix+006h),l		;611a   ; la fraccion de la columna
	ld (ix+001h),h		;611d   ; su columna
	ld a,h			;6120
	cp 0e8h		;6121   ; hasta la columna 232
	ret c			;6123
	ld a,(0e290h)		;6124   ; los huecos
	and (ix+019h)		;6127   ; libra el suyo
	ld (0e290h),a		;612a   ; los huecos de disparo ocupados, un bit cada uno
	ld (ix+008h),080h		;612d   ; a borrar
	ret			;6131
tipo_07_disparo:		; Arma 5: la bola, que sube y baja con la nave, dos a la vez
	bit 7,(ix+007h)		;6132   ; ¿ya preparado, y se puede chocar con el?
	jp nz,sigue_bola		;6136
	ld hl,0a111h		;6139   ; su dibujo, que comparte sitio con el del arma especial
	ld de,01a20h		;613c   ; en el 0x44
	ld bc,00020h		;613f
	call 0005ch		;6142   ; BIOS LDIRVM - Block transfers to VRAM from memory
	bit 2,(ix+019h)		;6145   ; su cuenta
	jp z,no_sale		;6149   ; el tercer hueco no vale para esta arma
	ld a,00fh		;614c   ; el sonido 15
	call pide_sonido		;614e
	ld (ix+002h),044h		;6151   ; dibujo 0x44
	ld (ix+003h),00bh		;6155   ; amarillo claro
	set 7,(ix+007h)		;6159   ; apunta: ya preparado, y se puede chocar con el
sigue_bola:
	ld l,(ix+006h)		;615d   ; la fraccion de la columna
	ld h,(ix+001h)		;6160   ; su columna
	ld de,00800h		;6163   ; ocho puntos
	add hl,de			;6166
	ld (ix+006h),l		;6167   ; la fraccion de la columna
	ld (ix+001h),h		;616a   ; su columna
	ld a,(0e000h)		;616d   ; la altura de la nave
	ld (ix+000h),a		;6170   ; su altura
	ld a,h			;6173
	cp 0e8h		;6174   ; hasta la columna 232
	ret c			;6176
	ld a,(0e290h)		;6177   ; los huecos
	and (ix+019h)		;617a   ; libra el suyo
	ld (0e290h),a		;617d   ; los huecos de disparo ocupados, un bit cada uno
	ld (ix+008h),080h		;6180   ; a borrar
	ret			;6184
tipo_08_disparo:		; Arma 6: el muro, siete sprites uno encima de otro, de uno en uno
	ld iy,0e2a0h		;6185   ; cuatro de sus sprites van en huecos sueltos entre las variables
	bit 7,(ix+007h)		;6189   ; ¿ya preparado, y se puede chocar con el?
	jp nz,sigue_muro		;618d
	bit 0,(ix+019h)		;6190   ; su cuenta
	jp nz,no_sale		;6194   ; solo vale el primer hueco
	ld a,010h		;6197   ; el sonido 16
	call pide_sonido		;6199
	ld bc,04003h		;619c
	ld (ix+002h),b		;619f   ; su dibujo
	ld (ix+003h),c		;61a2   ; su color
	ld a,(ix+000h)		;61a5   ; empieza 48 puntos por encima de la nave
	add a,0d0h		;61a8
	cp 0c0h		;61aa   ; si se sale por arriba
	jr c,altura_muro		;61ac
	xor a			;61ae   ; desde el borde
altura_muro:
	ld (ix+000h),a		;61af   ; su altura
	add a,010h		;61b2   ; dieciseis puntos mas abajo, el segundo
	ld (iy-01ch),a		;61b4   ; y asi hasta siete
	ld (iy-01ah),b		;61b7
	ld (iy-019h),c		;61ba
	ld (iy+002h),b		;61bd   ; su dibujo
	ld (iy+003h),c		;61c0   ; su color
	ld (iy+01eh),b		;61c3   ; el mismo dibujo y color para todos
	ld (iy+01fh),c		;61c6
	ld (iy+03ah),b		;61c9
	ld (iy+03bh),c		;61cc
	ld (ix+01eh),b		;61cf   ; los dos que faltan, en los huecos de los otros dos disparos
	ld (ix+01fh),c		;61d2
	ld (ix+03ah),b		;61d5
	ld (ix+03bh),c		;61d8
	add a,010h		;61db
	ld (iy+000h),a		;61dd   ; su altura
	add a,010h		;61e0
	ld (iy+01ch),a		;61e2
	add a,010h		;61e5
	ld (iy+038h),a		;61e7
	add a,010h		;61ea
	ld (ix+01ch),a		;61ec
	add a,010h		;61ef
	ld (ix+038h),a		;61f1
	set 7,(ix+007h)		;61f4   ; apunta: ya preparado, y se puede chocar con el
sigue_muro:
	ld l,(ix+006h)		;61f8   ; la fraccion de la columna
	ld h,(ix+001h)		;61fb   ; su columna
	ld de,00800h		;61fe   ; ocho puntos
	add hl,de			;6201
	ld (ix+006h),l		;6202   ; la fraccion de la columna
	ld (ix+001h),h		;6205   ; su columna
	ld a,h			;6208
	cp 0e8h		;6209   ; hasta la columna 232
	jr c,junta_muro		;620b
	ld a,(0e290h)		;620d   ; los huecos
	and (ix+019h)		;6210   ; libra el suyo
	ld (0e290h),a		;6213   ; los huecos de disparo ocupados, un bit cada uno
	ld (ix+008h),080h		;6216   ; a borrar
	ld a,0e0h		;621a   ; los otros seis, fuera de la pantalla
	ld (ix+01ch),a		;621c
	ld (ix+038h),a		;621f
	ld (iy-01ch),a		;6222
	ld (iy+000h),a		;6225   ; su altura
	ld (iy+01ch),a		;6228
	ld (iy+038h),a		;622b
	ret			;622e
junta_muro:
	ld a,(ix+001h)		;622f   ; todos en la misma columna
	ld (ix+01dh),a		;6232
	ld (ix+039h),a		;6235
	ld (iy-01bh),a		;6238
	ld (iy+001h),a		;623b   ; su columna
	ld (iy+01dh),a		;623e
	ld (iy+039h),a		;6241
	ret			;6244
tipo_09_disparo:		; Arma 7: la cuna, tres sprites, dos a la vez
	push ix		;6245
	pop iy		;6247
	ld de,00268h		;6249   ; los otros dos, en huecos sueltos
	add iy,de		;624c
	bit 7,(ix+007h)		;624e   ; ¿ya preparado, y se puede chocar con el?
	jp nz,sigue_cuna		;6252
	bit 2,(ix+019h)		;6255   ; su cuenta
	jp z,no_sale		;6259   ; el tercer hueco no vale para esta arma
	ld a,011h		;625c   ; el sonido 17
	call pide_sonido		;625e
	ld de,02c0eh		;6261   ; dibujo 0x2C, gris
	ld (ix+002h),d		;6264   ; su dibujo
	ld (ix+003h),e		;6267   ; su color
	ld (iy+002h),d		;626a   ; su dibujo
	ld (iy+003h),e		;626d   ; su color
	ld (iy+03ah),d		;6270
	ld (iy+03bh),e		;6273
	ld a,(ix+000h)		;6276   ; su altura
	ld (iy+000h),a		;6279   ; su altura
	add a,0f0h		;627c   ; uno, 16 puntos por encima
	ld (ix+000h),a		;627e   ; su altura
	add a,020h		;6281   ; y otro, 16 por debajo
	ld (iy+038h),a		;6283
	set 7,(ix+007h)		;6286   ; apunta: ya preparado, y se puede chocar con el
sigue_cuna:
	ld l,(ix+006h)		;628a   ; la fraccion de la columna
	ld h,(ix+001h)		;628d   ; su columna
	ld de,00800h		;6290   ; ocho puntos
	add hl,de			;6293
	ld (ix+006h),l		;6294   ; la fraccion de la columna
	ld (ix+001h),h		;6297   ; su columna
	ld a,h			;629a
	cp 0e8h		;629b   ; hasta la columna 232
	jr c,junta_cuna		;629d
	ld a,(0e290h)		;629f   ; los huecos
	and (ix+019h)		;62a2   ; libra el suyo
	ld (0e290h),a		;62a5   ; los huecos de disparo ocupados, un bit cada uno
	ld (ix+008h),080h		;62a8   ; a borrar
	ld a,0e0h		;62ac   ; los otros dos, fuera de la pantalla
	ld (iy+000h),a		;62ae   ; su altura
	ld (iy+038h),a		;62b1
	ret			;62b4
junta_cuna:
	ld a,(ix+001h)		;62b5   ; su columna
	ld (iy+001h),a		;62b8   ; su columna
	ld (iy+039h),a		;62bb
	ret			;62be
tipo_0a_disparo:		; Arma 8: el disparo grande, de 32 x 32, de uno en uno
	ld iy,0e2a0h		;62bf   ; el tercer hueco de solo sprite
	bit 7,(ix+007h)		;62c3   ; ¿ya preparado, y se puede chocar con el?
	jp nz,sigue_grande		;62c7
	bit 0,(ix+019h)		;62ca   ; su cuenta
	jp nz,no_sale		;62ce   ; solo vale el primer hueco
	ld a,012h		;62d1   ; el sonido 18
	call pide_sonido		;62d3
	ld a,006h		;62d6   ; rojo oscuro
	ld (ix+002h),030h		;62d8   ; dibujo 0x30
	ld (iy+002h),038h		;62dc   ; dibujo 0x38
	ld (iy+01eh),034h		;62e0
	ld (iy+03ah),03ch		;62e4
	ld (ix+003h),a		;62e8   ; su color
	ld (iy+003h),a		;62eb   ; su color
	ld (iy+01fh),a		;62ee
	ld (iy+03bh),a		;62f1
	ld a,(ix+000h)		;62f4   ; su altura
	add a,0f8h		;62f7   ; ocho puntos por encima
	ld (ix+000h),a		;62f9   ; su altura
	ld (iy+01ch),a		;62fc
	add a,010h		;62ff   ; y dieciseis mas abajo, la otra fila
	ld (iy+000h),a		;6301   ; su altura
	ld (iy+038h),a		;6304
	ld a,(ix+001h)		;6307   ; su columna
	ld (iy+001h),a		;630a   ; su columna
	add a,010h		;630d   ; y dieciseis mas alla, la otra mitad
	ld (iy+039h),a		;630f
	ld (iy+01dh),a		;6312
	set 7,(ix+007h)		;6315   ; apunta: ya preparado, y se puede chocar con el
sigue_grande:
	ld l,(ix+006h)		;6319   ; la fraccion de la columna
	ld h,(ix+001h)		;631c   ; su columna
	ld de,00800h		;631f   ; ocho puntos
	add hl,de			;6322
	ld (ix+006h),l		;6323   ; la fraccion de la columna
	ld (ix+001h),h		;6326   ; su columna
	ld a,h			;6329
	cp 0e8h		;632a   ; hasta la columna 232
	jr c,junta_grande		;632c
	ld a,(0e290h)		;632e   ; los huecos
	and (ix+019h)		;6331   ; libra el suyo
	ld (0e290h),a		;6334   ; los huecos de disparo ocupados, un bit cada uno
	ld (ix+008h),080h		;6337   ; a borrar
	ld a,0e0h		;633b   ; los otros tres, fuera de la pantalla
	ld (iy+000h),a		;633d   ; su altura
	ld (iy+01ch),a		;6340
	ld (iy+038h),a		;6343
	ret			;6346
junta_grande:
	ld a,(ix+001h)		;6347   ; su columna
	ld (iy+001h),a		;634a   ; su columna
	add a,010h		;634d   ; la mitad de la derecha
	ld (iy+01dh),a		;634f
	ld (iy+039h),a		;6352
	ret			;6355
no_sale:		; Un hueco que no vale para esa arma: lo suelta sin disparar
	ld a,(0e290h)		;6356   ; los huecos de disparo ocupados, un bit cada uno
	and (ix+019h)		;6359   ; libra el suyo
	ld (0e290h),a		;635c   ; los huecos de disparo ocupados, un bit cada uno
	ld (ix+008h),080h		;635f   ; a borrar
	ret			;6363
letrero_puntos:		; Un letrero que se queda un rato en la pantalla
	dec (ix+019h)		;6364   ; su cuenta
	ret nz			;6367   ; aun le queda
	ld (ix+008h),080h		;6368   ; a borrar
	ret			;636c
tipo_0b_tocada:		; La nave, tocada: por un premio o por algo que hace danio
	bit 4,(ix+007h)		;636d   ; los letreros de puntos usan el mismo tipo
	jr nz,letrero_puntos		;6371
	ld a,(ix+01bh)		;6373   ; con quien ha chocado
	cp 04ah		;6376   ; la vida escondida
	jp z,coge_vida		;6378
	cp 014h		;637b   ; los tipos 0x10 a 0x13 son los premios
	jp nc,recibe_danio		;637d
	cp 010h		;6380
	jp c,recibe_danio		;6382   ; lo demas hace danio
	ld (ix+004h),001h		;6385   ; pasa a ser del tipo 0x01
	ld a,(0e2adh)		;6389   ; cuatro rayas mas de barrera
	add a,004h		;638c
	cp 020h		;638e   ; llena
	jr c,barrera_mas		;6390
	ld a,020h		;6392
	ld (0e2adh),a		;6394   ; la barrera, de 0 a 32
	ld a,0ffh		;6397   ; y 255 cuadros de proteccion
	ld (0e2ach),a		;6399   ; los cuadros que le quedan a la nave de no recibir danio
	jr coge_premio		;639c
barrera_mas:
	ld (0e2adh),a		;639e   ; la barrera, de 0 a 32
	ld a,07fh		;63a1   ; 127 cuadros de proteccion
	ld (0e2ach),a		;63a3   ; los cuadros que le quedan a la nave de no recibir danio
coge_premio:
	set 2,(ix+008h)		;63a6   ; apunta: animarlo
	call pinta_barrera		;63aa   ; la barrera, al marcador
	ld a,(0e2a7h)		;63ad   ; la casilla que estaba encendida
	ld e,a			;63b0
	ld d,000h		;63b1
	ld hl,03ae7h		;63b3
	add hl,de			;63b6
	ld a,0efh		;63b7   ; se apaga
	call 0004dh		;63b9   ; BIOS WRTVRM - Writes data in VRAM
	ld a,(ix+01bh)		;63bc   ; con quien ha chocado
	cp 010h		;63bf   ; el 1
	jr z,premio_1		;63c1
	cp 011h		;63c3   ; el 3
	jr z,premio_3		;63c5
	cp 013h		;63c7   ; la C
	jr z,premio_c		;63c9
	xor a			;63cb   ; el 5
	ld (0e29ch),a		;63cc   ; los 1 cogidos seguidos
	ld a,(0e2a7h)		;63cf   ; la casilla encendida de la barra FIRE
	add a,005h		;63d2   ; cinco casillas
	jr suma_casilla		;63d4
premio_c:		; La C: acaba con todo lo que se puede romper
	xor a			;63d6
	ld (0e29ch),a		;63d7   ; los 1 cogidos seguidos
	ld bc,00607h		;63da   ; registro 7: el fondo, rojo oscuro
	call 00047h		;63dd   ; BIOS WRTVDP - Writes data in the VDP-register
	ld a,004h		;63e0   ; cuatro cuadros
	ld (0e2a5h),a		;63e2   ; los cuadros que le quedan al destello del fondo
	ld iy,0e070h		;63e5   ; los 19 huecos
	ld b,013h		;63e9
revienta_uno:
	ld e,(iy+004h)		;63eb   ; su tipo
	ld d,000h		;63ee
	ld hl,066a6h		;63f0   ; la C no puede con todos
	add hl,de			;63f3
	bit 0,(hl)		;63f4
	jr z,siguiente_revienta		;63f6
	ld (iy+004h),00dh		;63f8   ; revienta
	ld (iy+01bh),027h		;63fc   ; y vale 1.000 puntos
siguiente_revienta:
	ld de,0001ch		;6400
	add iy,de		;6403
	djnz revienta_uno		;6405
	ld a,(0e2a7h)		;6407   ; la C no mueve la casilla
	jr enciende_casilla		;640a
premio_1:
	ld hl,0e29ch		;640c   ; los 1 cogidos seguidos
	inc (hl)			;640f
	ld a,(hl)			;6410
	cp 00ah		;6411   ; diez 1 seguidos, sin ningun otro premio en medio
	jr nz,una_casilla		;6413
	ld hl,0e2a7h		;6415   ; la casilla encendida de la barra FIRE
	set 7,(hl)		;6418   ; el arma especial, hasta coger otro
	jp tipo_01_nave		;641a
una_casilla:
	ld a,(0e2a7h)		;641d   ; una casilla
	inc a			;6420
suma_casilla:
	and 00fh		;6421   ; de la 16 se vuelve a la primera
	ld (0e2a7h),a		;6423   ; la casilla encendida de la barra FIRE
enciende_casilla:
	ld e,a			;6426
	ld d,000h		;6427
	ld hl,03ae7h		;6429   ; la casilla
	add hl,de			;642c
	ld a,0eeh		;642d   ; encendida
	call 0004dh		;642f   ; BIOS WRTVRM - Writes data in VRAM
	jp tipo_01_nave		;6432
premio_3:
	xor a			;6435
	ld (0e29ch),a		;6436   ; los 1 cogidos seguidos
	ld a,(0e2a7h)		;6439   ; la casilla encendida de la barra FIRE
	add a,003h		;643c   ; tres casillas
	jr suma_casilla		;643e
recibe_danio:
	ld a,(0e2ach)		;6440   ; los cuadros que le quedan a la nave de no recibir danio
	or a			;6443
	jr nz,sigue_viva		;6444   ; protegida: nada
	ld a,008h		;6446   ; el sonido 8
	call pide_sonido		;6448
	set 2,(ix+008h)		;644b   ; apunta: animarlo
	ld a,05ah		;644f   ; 90 cuadros de proteccion
	ld (0e2ach),a		;6451   ; los cuadros que le quedan a la nave de no recibir danio
	ld a,(ix+01bh)		;6454   ; lo que ha dado
	sub 00eh		;6457
	ld e,a			;6459
	ld d,000h		;645a
	ld hl,067a3h		;645c   ; cuanto quita cada cosa
	add hl,de			;645f
	ld a,(0e2adh)		;6460   ; la barrera, de 0 a 32
	or a			;6463
	jr z,sin_barrera		;6464   ; sin barrera: muerta
	cp (hl)			;6466   ; si no llega, se queda en cero
	jr c,barrera_a_cero		;6467
	sub (hl)			;6469   ; lo que quede
	jr guarda_barrera		;646a
barrera_a_cero:
	xor a			;646c
guarda_barrera:
	ld (0e2adh),a		;646d   ; la barrera, de 0 a 32
	call pinta_barrera		;6470
sigue_viva:
	ld (ix+004h),001h		;6473   ; pasa a ser del tipo 0x01
	jp tipo_01_nave		;6477
sin_barrera:
	ld (ix+004h),00ch		;647a   ; pasa a ser del tipo 0x0C
	res 7,(ix+007h)		;647e   ; quita: ya preparado, y se puede chocar con el
	ret			;6482
coge_vida:		; La vida escondida
	ld (ix+004h),001h		;6483   ; pasa a ser del tipo 0x01
	call vida_mas		;6487
	jp tipo_01_nave		;648a

; ----------------------------------------------------------------------
; DATOS arma_de_casilla: El arma de cada una de las 16 casillas de FIRE y, al
;   final, la especial
;   0x648d..0x649e  (17 bytes)
DATA_arma_de_casilla:
	defb 000h,001h,005h,002h,003h,007h,000h,007h,006h,002h,003h,004h,001h,002h,000h,008h	; 648d  ................
	defb 087h	; 649d

; ----------------------------------------------------------------------
; DATOS lista_premios: El orden en que salen los premios: 0, el 1; 1, el 3; 2,
;   el 5; 3, la C. Da la vuelta a los 32
;   0x649e..0x64be  (32 bytes)
DATA_lista_premios:
	defb 000h,001h,000h,000h,001h,000h,001h,002h,002h,000h,000h,002h,001h,001h,001h,003h	; 649e  ................
	defb 000h,000h,000h,000h,001h,001h,000h,000h,002h,000h,002h,002h,000h,001h,000h,003h	; 64ae  ................

; ======================================================================
; CODIGO 0x64be..0x6587  (201 bytes)
; ======================================================================


tipo_0c_nave_muere:		; La nave revienta en cuatro
	bit 7,(ix+007h)		;64be   ; ¿ya preparado, y se puede chocar con el?
	jr nz,nave_reventando		;64c2
	ld a,0ffh		;64c4   ; la vida escondida, olvidada
	ld (0e2d1h),a		;64c6   ; el arma que da la vida escondida
	ld iy,0e2a0h		;64c9   ; los sprites sueltos de los disparos
	ld (iy+057h),000h		;64cd
	ld a,0e0h		;64d1   ; fuera de la pantalla
	ld (iy-01ch),a		;64d3
	ld (iy+000h),a		;64d6   ; su altura
	ld (iy+01ch),a		;64d9
	ld (iy+038h),a		;64dc
	ld (ix+019h),060h		;64df   ; 96 cuadros
	ld de,06587h		;64e3   ; su ficha
	call pon_ficha		;64e6
	set 3,(ix+007h)		;64e9   ; apunta: no se borra al salirse
	ld hl,0e000h		;64ed   ; la nave
	ld de,0e01ch		;64f0   ; y tres copias, en los huecos de los disparos
	ld bc,00054h		;64f3
	ldir		;64f6
	ld bc,001ffh		;64f8   ; cuatro velocidades, una por esquina
	ld (ix+00bh),b		;64fb   ; la velocidad vertical
	ld (ix+00dh),b		;64fe   ; la velocidad horizontal
	ld (ix+027h),c		;6501
	ld (ix+029h),c		;6504
	ld (ix+043h),b		;6507
	ld (ix+045h),c		;650a
	ld (ix+05fh),c		;650d
	ld (ix+061h),b		;6510
	push ix		;6513   ; las cuatro
	pop hl			;6515
	inc hl			;6516
	inc hl			;6517
	ld b,004h		;6518
un_trozo:
	ld (hl),070h		;651a   ; dibujo de explosion
	inc hl			;651c
	ld (hl),009h		;651d   ; rojo claro
	ld de,0001bh		;651f   ; de ficha en ficha
	add hl,de			;6522
	djnz un_trozo		;6523
	ld a,001h		;6525   ; sin choques
	ld (0e2b9h),a		;6527   ; con otra cosa que cero no hay choques
	ret			;652a
nave_reventando:
	ld a,(ix+001h)		;652b   ; su columna
	cp 0f0h		;652e   ; fuera por un lado
	jr nc,quieta_fuera		;6530
	ld a,(ix+000h)		;6532   ; su altura
	cp 0c0h		;6535   ; o por abajo
	jr c,segundo_trozo		;6537
quieta_fuera:
	ld (ix+000h),0e0h		;6539   ; altura 224
segundo_trozo:		; El quinto trozo, a saltos por alrededor
	push ix		;653d
	pop iy		;653f
	ld de,00284h		;6541   ; el sprite suelto
	add iy,de		;6544
	ld a,(ix+002h)		;6546   ; su dibujo
	ld (iy+002h),a		;6549   ; su dibujo
	ld a,(ix+003h)		;654c   ; su color
	ld (iy+003h),a		;654f   ; su color
	call azar		;6552   ; dos numeros al azar
	ld a,h			;6555
	and 01fh		;6556   ; de 0 a 31
	add a,0f0h		;6558   ; menos 16
	ld h,a			;655a
	ld a,l			;655b
	and 01fh		;655c   ; y el otro
	add a,0f0h		;655e
	ld l,a			;6560
	ld a,(0e2f4h)		;6561   ; el segundo sprite de la nave
	add a,h			;6564
	ld (iy+000h),a		;6565   ; su altura
	ld a,(0e2f5h)		;6568
	cp 010h		;656b   ; cerca del borde de la izquierda
	jr nc,suma_columna		;656d
	ld h,a			;656f
	ld a,l			;6570   ; que no se salga
	cpl			;6571
	cp h			;6572
	ld a,h			;6573
	jr c,suma_columna		;6574
	xor a			;6576   ; si se saldria, en la columna 0
	jr guarda_trozo		;6577
suma_columna:
	add a,l			;6579
guarda_trozo:
	ld (iy+001h),a		;657a   ; su columna
	dec (ix+019h)		;657d   ; su cuenta
	ret nz			;6580   ; los 96 cuadros
	ld hl,0e2d0h		;6581   ; lo que ha pasado: 0, muerto; 1, fin; 2, acabada la lista; 3, fuera la musica; 4, fase hecha; 5, contada la barrera
	set 0,(hl)		;6584   ; muerta: lo mira el bucle
	ret			;6586

; ----------------------------------------------------------------------
; DATOS ficha_nave_muere: Su ficha, desde +8
;   0x6587..0x6594  (13 bytes)
DATA_ficha_nave_muere:
	defb 007h	; 6587
	defb 000h	; 6588
	defw 00000h,00000h	; 6589
	defb 006h	; 658d
	defb 006h	; 658e
	defb 000h	; 658f
	defb 004h	; 6590
	defb 000h	; 6591
	defw 0662dh	; 6592  -> DATA_dibujos_explosion

; ======================================================================
; CODIGO 0x6594..0x6620  (140 bytes)
; ======================================================================


tipo_0d_revienta:		; Un enemigo revienta: puntos, y cada veinte, un premio
	bit 5,(ix+007h)		;6594   ; ¿ya reventando?
	jr nz,reventando		;6598   ; ya esta en ello
	ld a,00bh		;659a   ; el sonido 11
	call pide_sonido		;659c
	ld a,(0e2ach)		;659f   ; los cuadros que le quedan a la nave de no recibir danio
	or a			;65a2   ; con la nave protegida no cuentan para el premio
	jr nz,puntos_del_muerto		;65a3
	ld a,(0e2abh)		;65a5   ; los derribos desde el ultimo premio
	inc a			;65a8
	ld (0e2abh),a		;65a9   ; los derribos desde el ultimo premio
	cp 014h		;65ac   ; veinte
	jr nz,puntos_del_muerto		;65ae
	xor a			;65b0
	ld (0e2abh),a		;65b1   ; los derribos desde el ultimo premio
	ld a,(0e2d2h)		;65b4   ; por donde va la lista de premios
	inc a			;65b7   ; el premio siguiente de la lista
	and 01fh		;65b8   ; 32 en total
	ld (0e2d2h),a		;65ba   ; por donde va la lista de premios
	ld e,a			;65bd
	ld d,000h		;65be
	ld hl,0649eh		;65c0
	add hl,de			;65c3
	ld a,(hl)			;65c4
	ld (ix+019h),a		;65c5   ; cual es, en +19
	ld (ix+004h),02eh		;65c8   ; en vez de reventar, el premio
	res 7,(ix+007h)		;65cc   ; aun no se puede coger
	ret			;65d0
puntos_del_muerto:
	ld a,(ix+01bh)		;65d1   ; lo que era
	sub 010h		;65d4   ; desde el tipo 0x10
	ld e,a			;65d6
	ld d,000h		;65d7
	ld hl,0672dh		;65d9   ; la clase de cada uno
	add hl,de			;65dc
	ld c,(hl)			;65dd
	call suma_puntos		;65de   ; a los puntos
	ld (ix+002h),070h		;65e1   ; dibujo 0x70
	ld (ix+003h),008h		;65e5   ; rojo
	ld de,06620h		;65e9   ; la ficha de la explosion
	set 5,(ix+007h)		;65ec   ; apunta: ya reventando
	jp pon_ficha		;65f0
reventando:
	ld a,(ix+010h)		;65f3   ; el paso de la animacion
	cp 004h		;65f6   ; hasta el quinto dibujo
	ret nz			;65f8
	ld a,(ix+01bh)		;65f9   ; con quien ha chocado
	cp 027h		;65fc   ; los de la C y los grupos enteros
	jr z,letrero_1000		;65fe
	ld (ix+008h),080h		;6600   ; a borrar
	ret			;6604
letrero_1000:		; El letrero de 1000
	ld (ix+002h),050h		;6605   ; dibujo 0x50
	ld (ix+003h),00ah		;6609   ; amarillo oscuro
	ld (ix+019h),040h		;660d   ; su cuenta: 64
	ld (ix+004h),00bh		;6611   ; pasa a ser del tipo 0x0B
	ld (ix+008h),000h		;6615   ; quieto
	set 4,(ix+007h)		;6619   ; apunta: es un letrero de puntos
	jp tipo_0b_tocada		;661d

; ----------------------------------------------------------------------
; DATOS ficha_explosion: Su ficha, desde +8
;   0x6620..0x662d  (13 bytes)
DATA_ficha_explosion:
	defb 007h	; 6620
	defb 000h	; 6621
	defw 00000h,00000h	; 6622
	defb 003h	; 6626
	defb 003h	; 6627
	defb 000h	; 6628
	defb 005h	; 6629
	defb 000h	; 662a
	defw 0662dh	; 662b  -> DATA_dibujos_explosion

; ----------------------------------------------------------------------
; DATOS dibujos_explosion: Cuatro dibujos: dibujo y color
;   0x662d..0x6635  (8 bytes)
DATA_dibujos_explosion:
	defb 070h,006h	; 662d
	defb 074h,008h	; 662f
	defb 078h,00dh	; 6631
	defb 07ch,00ah	; 6633

; ======================================================================
; CODIGO 0x6635..0x666a  (53 bytes)
; ======================================================================


tipo_0e_bala:		; Una bala en la direccion +19
	bit 7,(ix+007h)		;6635   ; ¿ya preparado, y se puede chocar con el?
	ret nz			;6639
	ld (ix+002h),01ch		;663a   ; dibujo 0x1C
	ld (ix+003h),00eh		;663e   ; gris
	ld de,0666ah		;6642
	call pon_ficha		;6645
	ld a,(ix+019h)		;6648   ; su cuenta
	or a			;664b   ; 0: al azar
	jr z,direccion_al_azar		;664c
	res 7,a		;664e   ; el bit 7 marca la direccion 0
	jr pon_direccion		;6650
direccion_al_azar:
	call azar		;6652
	ld a,h			;6655
	and 00fh		;6656   ; dieciseis direcciones
pon_direccion:
	ld e,a			;6658
	ld d,000h		;6659
	ld a,(0e2b2h)		;665b   ; el nivel: 36, easy; 20, hard
	cp 024h		;665e   ; en easy, dos puntos por cuadro
	jp z,velocidad_de_direccion		;6660
	ld (ix+009h),003h		;6663   ; en hard, tres
	jp velocidad_de_direccion		;6667

; ----------------------------------------------------------------------
; DATOS ficha_bala: La ficha de las balas y sus dos dibujos
;   0x666a..0x667b  (17 bytes)
DATA_ficha_bala:
	defb 007h	; 666a
	defb 002h	; 666b
	defw 00000h,00000h	; 666c
	defb 005h	; 6670
	defb 005h	; 6671
	defb 000h	; 6672
	defb 002h	; 6673
	defb 000h	; 6674
	defw 06677h	; 6675
	defb 01ch,00fh	; 6677
	defb 01ch,006h	; 6679

; ======================================================================
; CODIGO 0x667b..0x66a6  (43 bytes)
; ======================================================================


tipo_0f_bala_apuntada:		; Una bala hacia la nave
	bit 7,(ix+007h)		;667b   ; ¿ya preparado, y se puede chocar con el?
	ret nz			;667f
	ld (ix+002h),01ch		;6680   ; dibujo 0x1C
	ld (ix+003h),00eh		;6684   ; gris
	ld de,0666ah		;6688
	call pon_ficha		;668b
	ld a,(0e2b2h)		;668e   ; el nivel: 36, easy; 20, hard
	cp 024h		;6691   ; en easy, dos puntos por cuadro
	jp z,apunta_a_la_nave		;6693
	ld (ix+009h),003h		;6696   ; en hard, tres
	jp apunta_a_la_nave		;669a
altura_al_azar:		; De 32 a 159
	call azar		;669d
	ld a,h			;66a0
	res 7,a		;66a1   ; de 0 a 127
	add a,020h		;66a3   ; mas 32
	ret			;66a5

; ----------------------------------------------------------------------
; DATOS rompe_la_c: Con un 1, los tipos que revienta la C
;   0x66a6..0x672d  (135 bytes)
DATA_rompe_la_c:
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 66a6  ................
	defb 000h,000h,000h,000h,001h,001h,001h,001h,001h,001h,001h,001h,001h,001h,001h,001h	; 66b6  ................
	defb 001h,001h,001h,001h,001h,000h,000h,000h,001h,001h,000h,000h,000h,000h,000h,000h	; 66c6  ................
	defb 001h,001h,001h,000h,000h,000h,001h,001h,001h,000h,000h,000h,000h,000h,000h,001h	; 66d6  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,001h,000h,000h,000h,000h,001h	; 66e6  ................
	defb 000h,000h,000h,000h,000h,001h,001h,001h,001h,001h,001h,001h,001h,001h,001h,001h	; 66f6  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,001h,001h,001h,001h,000h,000h,000h,001h	; 6706  ................
	defb 001h,000h,000h,000h,000h,000h,000h,000h,000h,001h,000h,001h,000h,000h,001h,000h	; 6716  ................
	defb 000h,000h,000h,000h,000h,000h,000h	; 6726

; ----------------------------------------------------------------------
; DATOS clase_de_puntos: La clase de puntos de cada tipo, desde el 0x10
;   0x672d..0x67a3  (118 bytes)
DATA_clase_de_puntos:
	defb 000h,000h,000h,000h,001h,001h,001h,001h,002h,002h,003h,004h,004h,005h,005h,006h	; 672d  ................
	defb 007h,008h,001h,009h,00ah,000h,000h,00ch,005h,005h,000h,000h,000h,000h,000h,000h	; 673d  ................
	defb 005h,007h,005h,000h,000h,000h,004h,001h,001h,000h,000h,000h,000h,000h,000h,006h	; 674d  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,001h	; 675d  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,005h,005h,002h,006h,00dh,00dh,007h	; 676d  ................
	defb 00ah,00ah,00ah,00ah,00ah,000h,000h,000h,00dh,001h,004h,003h,005h,000h,000h,004h	; 677d  ................
	defb 001h,000h,000h,005h,005h,005h,005h,005h,000h,010h,000h,006h,000h,000h,000h,000h	; 678d  ................
	defb 009h,005h,000h,000h,000h,000h	; 679d

; ----------------------------------------------------------------------
; DATOS danio: Lo que quita de barrera cada tipo, desde el 0x0E
;   0x67a3..0x681b  (120 bytes)
DATA_danio:
	defb 007h,007h,000h,000h,000h,000h,014h,014h,014h,014h,012h,012h,018h,010h,010h,020h	; 67a3  ............... 
	defb 020h,015h,013h,00bh,014h,020h,020h,000h,000h,000h,015h,015h,020h,020h,010h,020h	; 67b3   ....  .....  . 
	defb 00eh,000h,020h,013h,015h,000h,000h,000h,010h,012h,012h,020h,020h,020h,00ch,014h	; 67c3  .. ........   ..
	defb 000h,01ah,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,020h,020h,020h	; 67d3  .............   
	defb 010h,014h,020h,020h,020h,020h,020h,005h,005h,005h,005h,015h,015h,010h,012h,013h	; 67e3  ..     .........
	defb 013h,014h,01ah,01ah,01ah,01ah,01ah,000h,000h,000h,013h,010h,00dh,012h,014h,000h	; 67f3  ................
	defb 000h,005h,014h,000h,000h,020h,020h,020h,020h,020h,000h,01dh,000h,010h,010h,010h	; 6803  .....     ......
	defb 000h,020h,011h,011h,020h,000h,000h,000h	; 6813  . .. ...

; ======================================================================
; CODIGO 0x681b..0x6832  (23 bytes)
; ======================================================================


tipo_10_premio_1:		; El premio 1
	bit 7,(ix+007h)		;681b   ; ¿ya preparado, y se puede chocar con el?
	ret nz			;681f
	ld (ix+002h),008h		;6820   ; dibujo 0x08
	ld (ix+003h),006h		;6824   ; rojo oscuro
	res 3,(ix+007h)		;6828   ; quita: no se borra al salirse
	ld de,06832h		;682c   ; su ficha
	jp pon_ficha		;682f

; ----------------------------------------------------------------------
; DATOS ficha_premio: Su ficha: a la izquierda, un punto por cuadro
;   0x6832..0x6838  (6 bytes)
DATA_ficha_premio:
	defb 002h	; 6832
	defb 000h	; 6833
	defw 00000h,0ff00h	; 6834

; ======================================================================
; CODIGO 0x6838..0x68a1  (105 bytes)
; ======================================================================


tipo_11_premio_3:		; El premio 3
	bit 7,(ix+007h)		;6838   ; ¿ya preparado, y se puede chocar con el?
	ret nz			;683c
	ld (ix+002h),00ch		;683d   ; dibujo 0x0C
	ld (ix+003h),00ah		;6841   ; amarillo oscuro
	res 3,(ix+007h)		;6845   ; quita: no se borra al salirse
	ld de,06832h		;6849   ; la misma ficha
	jp pon_ficha		;684c
tipo_12_premio_5:		; El premio 5
	bit 7,(ix+007h)		;684f   ; ¿ya preparado, y se puede chocar con el?
	ret nz			;6853
	ld (ix+002h),010h		;6854   ; dibujo 0x10
	ld (ix+003h),005h		;6858   ; azul claro
	res 3,(ix+007h)		;685c   ; quita: no se borra al salirse
	ld de,06832h		;6860   ; la misma ficha
	jp pon_ficha		;6863
tipo_13_premio_c:		; El premio C
	bit 7,(ix+007h)		;6866   ; ¿ya preparado, y se puede chocar con el?
	ret nz			;686a
	ld (ix+002h),014h		;686b   ; dibujo 0x14
	ld (ix+003h),00fh		;686f   ; blanco
	res 3,(ix+007h)		;6873   ; quita: no se borra al salirse
	ld de,06832h		;6877   ; la misma ficha
	jp pon_ficha		;687a

; ----------------------------------------------------------------------
; ===== LOS ENEMIGOS =====
; ----------------------------------------------------------------------
tipo_14_media_arriba:		; La mitad de arriba de una pareja: va a la izquierda hasta la columna de la nave
	bit 7,(ix+007h)		;687d   ; ¿ya preparado, y se puede chocar con el?
	jr nz,media_arriba_va		;6881
	ld de,068a1h		;6883   ; su ficha
	ld (ix+002h),0e0h		;6886   ; dibujo 0xE0
	ld (ix+003h),00ch		;688a   ; verde oscuro
	jp pon_ficha		;688e
media_arriba_va:
	ld a,(0e001h)		;6891   ; la columna de la nave
	cp (ix+001h)		;6894   ; su columna
	ret c			;6897   ; aun no ha llegado
	ld (ix+004h),016h		;6898   ; y baja, a por la otra mitad
	ld (ix+008h),001h		;689c   ; se mueve: arriba y abajo
	ret			;68a0

; ----------------------------------------------------------------------
; DATOS ficha_media: Su ficha
;   0x68a1..0x68a7  (6 bytes)
DATA_ficha_media:
	defb 002h	; 68a1
	defb 000h	; 68a2
	defw 00200h,0fe00h	; 68a3

; ======================================================================
; CODIGO 0x68a7..0x6956  (175 bytes)
; ======================================================================


tipo_15_nada:		; Sigue como iba
	ret			;68a7
tipo_16_busca_mitad:		; Baja hasta dar con la otra mitad
	ld e,(ix+019h)		;68a8   ; la ficha de la otra
	ld d,(ix+01ah)		;68ab   ; su segunda cuenta
	push de			;68ae
	pop iy		;68af
	ld a,(ix+001h)		;68b1   ; su columna
	sub (iy+001h)		;68b4   ; en la misma columna
	cp 004h		;68b7   ; con cuatro puntos de margen
	ret nc			;68b9
	ld a,(iy+000h)		;68ba   ; su altura
	sub (ix+000h)		;68bd   ; y a la misma altura
	cp 011h		;68c0   ; 17 de margen
	ret nc			;68c2
	ld a,(iy+004h)		;68c3   ; y que este subiendo
	cp 015h		;68c6
	ret nz			;68c8
	ld (ix+002h),0fch		;68c9   ; las dos en un solo dibujo
	ld a,(ix+000h)		;68cd   ; su altura
	add a,004h		;68d0   ; al medio
	ld (ix+000h),a		;68d2   ; su altura
	ld (ix+004h),015h		;68d5   ; pasa a ser del tipo 0x15
	ld (ix+008h),002h		;68d9   ; y las dos hacia la izquierda
	ld (iy+008h),080h		;68dd   ; a borrar
	ret			;68e1
tipo_17_media_abajo:		; La mitad de abajo
	bit 7,(ix+007h)		;68e2   ; ¿ya preparado, y se puede chocar con el?
	jr nz,media_abajo_va		;68e6
	ld de,068a1h		;68e8   ; la misma ficha
	ld (ix+002h),0e4h		;68eb   ; dibujo 0xE4
	ld (ix+003h),00ch		;68ef   ; verde oscuro
	call pon_ficha		;68f3
	ld (ix+00bh),0feh		;68f6   ; velocidad vertical: -2
media_abajo_va:
	ld a,(0e001h)		;68fa   ; la columna de la nave
	cp (ix+001h)		;68fd   ; su columna
	ret c			;6900   ; aun no ha llegado
	ld (ix+004h),015h		;6901   ; pasa a ser del tipo 0x15
	ld (ix+008h),001h		;6905   ; se mueve: arriba y abajo
	ret			;6909
tipo_18:		; Cruza la pantalla, da la vuelta por la izquierda y vuelve en diagonal soltando una bala
	bit 7,(ix+007h)		;690a   ; ¿ya preparado, y se puede chocar con el?
	jr nz,va_18		;690e
	ld (ix+002h),0e8h		;6910   ; dibujo 0xE8
	ld (ix+003h),00ah		;6914   ; amarillo oscuro
	ld (ix+001h),0f0h		;6918   ; columna 240
	ld de,06956h		;691c   ; su ficha
	call pon_ficha		;691f
	ld a,(0e000h)		;6922   ; si la nave esta abajo, por arriba
	cp 068h		;6925
	jr c,por_abajo		;6927
	ld (ix+000h),020h		;6929   ; altura 32
	ld (ix+00bh),002h		;692d   ; velocidad vertical: +2
	ret			;6931
por_abajo:
	ld (ix+000h),0a0h		;6932   ; altura 160
	ld (ix+00bh),0feh		;6936   ; velocidad vertical: -2
	ret			;693a
va_18:
	ld a,(ix+001h)		;693b   ; su columna
	cp 020h		;693e   ; hasta la columna 32
	ret nc			;6940   ; aun no ha llegado
	ld (ix+00dh),002h		;6941   ; velocidad horizontal: +2
	ld (ix+008h),007h		;6945   ; se mueve: arriba y abajo, a los lados, animarlo
	ld (ix+019h),030h		;6949   ; su cuenta: 48
	ld (ix+004h),019h		;694d   ; pasa a ser del tipo 0x19
	set 5,(ix+008h)		;6951   ; apunta: soltar algo
	ret			;6955

; ----------------------------------------------------------------------
; DATOS ficha_18: Su ficha y sus cinco dibujos
;   0x6956..0x696d  (23 bytes)
DATA_ficha_18:
	defb 002h	; 6956
	defb 000h	; 6957
	defw 00000h,0fe00h	; 6958
	defb 005h	; 695c
	defb 005h	; 695d
	defb 000h	; 695e
	defb 006h	; 695f
	defb 00fh	; 6960
	defw 06963h	; 6961
	defb 0e8h,00ah	; 6963
	defb 0ech,00ah	; 6965
	defb 0f0h,00ah	; 6967
	defb 0f4h,00ah	; 6969
	defb 0f8h,00ah	; 696b

; ======================================================================
; CODIGO 0x696d..0x69ab  (62 bytes)
; ======================================================================


tipo_19_vuelve:
	ld a,(ix+010h)		;696d   ; el paso de la animacion
	cp 005h		;6970   ; en el ultimo dibujo se queda
	jr nz,cuenta_19		;6972
	res 2,(ix+008h)		;6974   ; quita: animarlo
cuenta_19:
	dec (ix+019h)		;6978   ; su cuenta
	ret nz			;697b
	res 0,(ix+008h)		;697c   ; a los 48 cuadros deja de subir o bajar
	ret			;6980
tipo_1a:		; Va a la izquierda en ondas, alrededor de la altura 104
	bit 7,(ix+007h)		;6981   ; ¿ya preparado, y se puede chocar con el?
	ret nz			;6985
	ld (ix+000h),068h		;6986   ; altura 104
	ld (ix+001h),0f0h		;698a   ; columna 240
	ld de,069abh		;698e   ; su ficha
	call pon_ficha		;6991
	ld (ix+019h),01ch		;6994   ; su cuenta: 28
	ld (ix+002h),0cch		;6998   ; dibujo 0xCC
	ld (ix+003h),00fh		;699c   ; blanco
	call azar		;69a0   ; empieza hacia abajo o hacia arriba, al azar
	bit 0,h		;69a3
	ret nz			;69a5
	ld (ix+00bh),0fbh		;69a6   ; velocidad vertical: -5
	ret			;69aa

; ----------------------------------------------------------------------
; DATOS ficha_1a: Su ficha: el tiron es hacia la altura 104
;   0x69ab..0x69bb  (16 bytes)
DATA_ficha_1a:
	defb 00bh	; 69ab
	defb 003h	; 69ac
	defw 00500h,0fe00h	; 69ad
	defb 003h	; 69b1
	defb 003h	; 69b2
	defb 000h	; 69b3
	defb 004h	; 69b4
	defb 000h	; 69b5
	defw 0662dh	; 69b6  -> DATA_dibujos_explosion
	defb 068h	; 69b8
	defb 000h	; 69b9
	defb 010h	; 69ba

; ======================================================================
; CODIGO 0x69bb..0x69e8  (45 bytes)
; ======================================================================


tipo_1b:		; Cruza, y desde la columna 32 persigue a la nave
	bit 7,(ix+007h)		;69bb   ; ¿ya preparado, y se puede chocar con el?
	jr nz,va_1b		;69bf
	call altura_al_azar		;69c1   ; altura al azar
	ld (ix+000h),a		;69c4   ; su altura
	ld (ix+001h),0f0h		;69c7   ; columna 240
	ld (ix+003h),009h		;69cb   ; rojo claro
	ld (ix+002h),0d4h		;69cf   ; dibujo 0xD4
	ld de,069e8h		;69d3   ; su ficha
	jp pon_ficha		;69d6
va_1b:
	ld a,(ix+001h)		;69d9   ; su columna
	cp 020h		;69dc   ; hasta la columna 32
	ret nc			;69de   ; aun no ha llegado
	ld (ix+004h),01ch		;69df   ; pasa a ser del tipo 0x1C
	set 2,(ix+008h)		;69e3   ; apunta: animarlo
	ret			;69e7

; ----------------------------------------------------------------------
; DATOS ficha_1b: Su ficha y sus cuatro dibujos
;   0x69e8..0x69fd  (21 bytes)
DATA_ficha_1b:
	defb 003h	; 69e8
	defb 001h	; 69e9
	defw 00000h,0fe00h	; 69ea
	defb 004h	; 69ee
	defb 004h	; 69ef
	defb 000h	; 69f0
	defb 004h	; 69f1
	defb 000h	; 69f2
	defw 069f5h	; 69f3
	defb 0d0h,009h	; 69f5
	defb 0d4h,009h	; 69f7
	defb 0d8h,009h	; 69f9
	defb 0d4h,009h	; 69fb

; ======================================================================
; CODIGO 0x69fd..0x6a62  (101 bytes)
; ======================================================================


tipo_1c_persigue:
	dec (ix+019h)		;69fd   ; su cuenta
	jr z,deja_de_perseguir		;6a00   ; durante 256 cuadros
	ld a,(0e000h)		;6a02   ; hacia la nave
	ld (0e289h),a		;6a05   ; la altura a la que se apunta
	ld a,(0e001h)		;6a08   ; la columna de la nave
	ld (0e28ah),a		;6a0b   ; la columna a la que se apunta
	jp apunta_a		;6a0e   ; a un punto por cuadro
deja_de_perseguir:
	ld (ix+00ch),000h		;6a11   ; la velocidad horizontal, fraccion
	ld (ix+00dh),0fdh		;6a15   ; velocidad horizontal: -3
	ld (ix+008h),062h		;6a19   ; se mueve: a los lados, soltar algo, tira de el hacia una columna
	ld (ix+004h),036h		;6a1d   ; pasa a ser del tipo 0x36
	ret			;6a21
tipo_1d:		; Va hasta cerca de la nave, se para y dispara
	bit 7,(ix+007h)		;6a22   ; ¿ya preparado, y se puede chocar con el?
	jr nz,va_1d		;6a26
	ld (ix+002h),0a0h		;6a28   ; dibujo 0xA0
	ld (ix+003h),00dh		;6a2c   ; magenta
	call altura_al_azar		;6a30   ; altura al azar
	ld (ix+000h),a		;6a33   ; su altura
	ld (ix+001h),0f0h		;6a36   ; columna 240
	ld a,(0e001h)		;6a3a   ; la columna de la nave
	cp 030h		;6a3d   ; 48, como poco
	jr nc,columna_de_parada		;6a3f
	ld a,030h		;6a41
columna_de_parada:
	add a,0e0h		;6a43   ; 32 puntos antes
	ld (ix+019h),a		;6a45   ; su cuenta
	ld (ix+01ah),040h		;6a48   ; su segunda cuenta: 64
	ld de,06a62h		;6a4c   ; su ficha
	jp pon_ficha		;6a4f
va_1d:
	ld a,(ix+001h)		;6a52   ; su columna
	cp (ix+019h)		;6a55   ; su cuenta
	ret nc			;6a58   ; aun no ha llegado
	ld (ix+004h),01eh		;6a59   ; pasa a ser del tipo 0x1E
	ld (ix+008h),004h		;6a5d   ; se mueve: animarlo
	ret			;6a61

; ----------------------------------------------------------------------
; DATOS ficha_1d: Su ficha y sus dos dibujos
;   0x6a62..0x6a73  (17 bytes)
DATA_ficha_1d:
	defb 006h	; 6a62
	defb 000h	; 6a63
	defw 00000h,0fe00h	; 6a64
	defb 006h	; 6a68
	defb 006h	; 6a69
	defb 000h	; 6a6a
	defb 002h	; 6a6b
	defb 00fh	; 6a6c
	defw 06a6fh	; 6a6d
	defb 0a0h,00dh	; 6a6f
	defb 0a4h,00dh	; 6a71

; ======================================================================
; CODIGO 0x6a73..0x6aaa  (55 bytes)
; ======================================================================


tipo_1e_parado:
	dec (ix+01ah)		;6a73   ; su segunda cuenta
	ret nz			;6a76   ; 64 cuadros
	ld (ix+004h),030h		;6a77   ; pasa a ser del tipo 0x30
	ld (ix+008h),026h		;6a7b   ; se mueve: a los lados, animarlo, soltar algo
	ret			;6a7f
tipo_1f:		; Va a la izquierda poniendose a la altura de la nave
	bit 7,(ix+007h)		;6a80   ; ¿ya preparado, y se puede chocar con el?
	jr nz,va_1f		;6a84
	call altura_al_azar		;6a86   ; altura al azar
	ld (ix+000h),a		;6a89   ; su altura
	ld (ix+001h),0f0h		;6a8c   ; columna 240
	ld (ix+002h),0a8h		;6a90   ; dibujo 0xA8
	ld (ix+003h),004h		;6a94   ; azul
	ld de,06aaah		;6a98   ; su ficha
	jp pon_ficha		;6a9b
va_1f:
	call apunta_a_la_nave		;6a9e   ; hacia la nave
	ld (ix+00ch),000h		;6aa1   ; pero a los lados, siempre un punto a la izquierda
	ld (ix+00dh),0ffh		;6aa5   ; velocidad horizontal: -1
	ret			;6aa9

; ----------------------------------------------------------------------
; DATOS ficha_1f: Su ficha y sus dos dibujos
;   0x6aaa..0x6abb  (17 bytes)
DATA_ficha_1f:
	defb 007h	; 6aaa
	defb 002h	; 6aab
	defw 00080h,0ff00h	; 6aac
	defb 003h	; 6ab0
	defb 003h	; 6ab1
	defb 000h	; 6ab2
	defb 002h	; 6ab3
	defb 00fh	; 6ab4
	defw 06ab7h	; 6ab5
	defb 0a8h,004h	; 6ab7
	defb 0a8h,007h	; 6ab9

; ======================================================================
; CODIGO 0x6abb..0x6b26  (107 bytes)
; ======================================================================


tipo_20:		; Rebota en los cuatro bordes, en diagonal, 256 cuadros
	bit 7,(ix+007h)		;6abb   ; ¿ya preparado, y se puede chocar con el?
	jr nz,va_20		;6abf
	ld de,06b26h		;6ac1   ; su ficha
	call pon_ficha		;6ac4
	call azar		;6ac7   ; altura al azar
	ld a,h			;6aca
	and 03fh		;6acb   ; de 48 a 111
	add a,030h		;6acd
	ld (ix+000h),a		;6acf   ; su altura
	ld (ix+001h),0f0h		;6ad2   ; columna 240
	bit 0,l		;6ad6   ; al azar, hacia arriba o hacia abajo
	jr nz,sigue_20		;6ad8
	ld (ix+00bh),0fdh		;6ada   ; velocidad vertical: -3
sigue_20:
	ld (ix+002h),0ach		;6ade   ; dibujo 0xAC
	ld (ix+003h),006h		;6ae2   ; rojo oscuro
	ld (ix+019h),000h		;6ae6   ; su cuenta: 0
	ld (ix+01ah),004h		;6aea   ; su segunda cuenta: 4
	ret			;6aee
va_20:
	dec (ix+01ah)		;6aef   ; su segunda cuenta
	ret nz			;6af2   ; no mira los bordes hasta pasados cuatro cuadros
	ld (ix+01ah),001h		;6af3   ; su segunda cuenta: 1
	ld a,(ix+000h)		;6af7   ; su altura
	cp 018h		;6afa   ; arriba, 24
	jr c,rebota_alto		;6afc
	cp 0a8h		;6afe   ; abajo, 168
	jr c,mira_lados_20		;6b00
rebota_alto:
	ld a,(ix+00bh)		;6b02   ; la velocidad vertical
	neg		;6b05   ; al reves
	ld (ix+00bh),a		;6b07   ; la velocidad vertical
mira_lados_20:
	ld a,(ix+001h)		;6b0a   ; su columna
	cp 020h		;6b0d   ; a la izquierda, 32
	jr c,rebota_lados		;6b0f
	cp 0e8h		;6b11   ; a la derecha, 232
	jr c,cuenta_20		;6b13
rebota_lados:
	ld a,(ix+00dh)		;6b15   ; la velocidad horizontal
	neg		;6b18   ; al reves
	ld (ix+00dh),a		;6b1a   ; la velocidad horizontal
cuenta_20:
	dec (ix+019h)		;6b1d   ; su cuenta
	ret nz			;6b20   ; aun le quedan rebotes
	ld (ix+004h),031h		;6b21   ; pasa a ser del tipo 0x31
	ret			;6b25

; ----------------------------------------------------------------------
; DATOS ficha_20: Su ficha y sus dos dibujos
;   0x6b26..0x6b37  (17 bytes)
DATA_ficha_20:
	defb 007h	; 6b26
	defb 000h	; 6b27
	defw 00300h,0fd00h	; 6b28
	defb 003h	; 6b2c
	defb 003h	; 6b2d
	defb 000h	; 6b2e
	defb 002h	; 6b2f
	defb 000h	; 6b30
	defw 06b33h	; 6b31
	defb 0ach,006h	; 6b33
	defb 0b0h,006h	; 6b35

; ======================================================================
; CODIGO 0x6b37..0x6b54  (29 bytes)
; ======================================================================


tipo_21:		; Recto a la izquierda, cuatro puntos por cuadro
	bit 7,(ix+007h)		;6b37   ; ¿ya preparado, y se puede chocar con el?
	ret nz			;6b3b
	call altura_al_azar		;6b3c   ; altura al azar
	ld (ix+000h),a		;6b3f   ; su altura
	ld (ix+001h),0f0h		;6b42   ; columna 240
	ld (ix+003h),006h		;6b46   ; rojo oscuro
	ld (ix+002h),0dch		;6b4a   ; dibujo 0xDC
	ld de,06b54h		;6b4e   ; su ficha
	jp pon_ficha		;6b51

; ----------------------------------------------------------------------
; DATOS ficha_21: Su ficha
;   0x6b54..0x6b5a  (6 bytes)
DATA_ficha_21:
	defb 002h	; 6b54
	defb 000h	; 6b55
	defw 00000h,0fc00h	; 6b56

; ======================================================================
; CODIGO 0x6b5a..0x6baf  (85 bytes)
; ======================================================================


tipo_22:		; Desde una esquina, en diagonal, soltando balas de frente, y se vuelve
	bit 7,(ix+007h)		;6b5a   ; ¿ya preparado, y se puede chocar con el?
	jr nz,va_22		;6b5e
	ld de,06bafh		;6b60   ; su ficha
	call pon_ficha		;6b63
	ld (ix+000h),0b0h		;6b66   ; altura 176
	ld (ix+001h),0f0h		;6b6a   ; columna 240
	call azar		;6b6e   ; desde abajo o desde arriba, al azar
	bit 0,h		;6b71
	jr z,sigue_22		;6b73
	ld (ix+000h),010h		;6b75   ; altura 16
	ld (ix+00bh),002h		;6b79   ; velocidad vertical: +2
sigue_22:
	ld (ix+019h),005h		;6b7d   ; su cuenta: 5
	ld a,l			;6b81
	and 00fh		;6b82   ; el primer disparo, al azar
	inc a			;6b84
	ld (ix+01ah),a		;6b85   ; su segunda cuenta
	ret			;6b88
va_22:
	dec (ix+01ah)		;6b89   ; su segunda cuenta
	ret nz			;6b8c   ; aun no toca
	ld c,088h		;6b8d   ; a la izquierda
	call dispara_enemigo		;6b8f
	ld (ix+01ah),010h		;6b92   ; su segunda cuenta: 16
	dec (ix+019h)		;6b96   ; su cuenta
	ret nz			;6b99   ; cinco balas
	ld a,(ix+00bh)		;6b9a   ; la velocidad vertical
	neg		;6b9d   ; y media vuelta
	ld (ix+00bh),a		;6b9f   ; la velocidad vertical
	ld a,(ix+00dh)		;6ba2   ; la velocidad horizontal
	neg		;6ba5   ; en los dos sentidos
	ld (ix+00dh),a		;6ba7   ; la velocidad horizontal
	ld (ix+01ah),000h		;6baa   ; su segunda cuenta: 0
	ret			;6bae

; ----------------------------------------------------------------------
; DATOS ficha_22: Su ficha y sus tres dibujos
;   0x6baf..0x6bc2  (19 bytes)
DATA_ficha_22:
	defb 007h	; 6baf
	defb 000h	; 6bb0
	defw 0fe00h,0fe00h	; 6bb1
	defb 003h	; 6bb5
	defb 003h	; 6bb6
	defb 000h	; 6bb7
	defb 003h	; 6bb8
	defb 00eh	; 6bb9
	defw 06bbch	; 6bba
	defb 0b4h,00ah	; 6bbc
	defb 0b8h,00ah	; 6bbe
	defb 0bch,00ah	; 6bc0

; ======================================================================
; CODIGO 0x6bc2..0x6c18  (86 bytes)
; ======================================================================


tipo_23:		; Avanza despacio, se abre y suelta cuatro balas en diagonal; aguanta ocho disparos
	bit 7,(ix+007h)		;6bc2   ; ¿ya preparado, y se puede chocar con el?
	jr nz,va_23		;6bc6
	ld (ix+019h),008h		;6bc8   ; su cuenta: 8
	ld (ix+01ah),030h		;6bcc   ; su segunda cuenta: 48
	call altura_al_azar		;6bd0   ; altura al azar
	ld (ix+002h),084h		;6bd3   ; dibujo 0x84
	ld (ix+003h),00bh		;6bd7   ; amarillo claro
	ld (ix+000h),a		;6bdb   ; su altura
	ld (ix+001h),0f0h		;6bde   ; columna 240
	ld de,06c18h		;6be2   ; su ficha
	jp pon_ficha		;6be5
va_23:
	ld a,(ix+010h)		;6be8   ; el paso de la animacion
	cp 002h		;6beb
	jr nz,cuenta_23		;6bed
	res 2,(ix+008h)		;6bef   ; quita: animarlo
cuenta_23:
	dec (ix+01ah)		;6bf3   ; su segunda cuenta
	ret nz			;6bf6   ; aun no toca
	set 2,(ix+008h)		;6bf7   ; apunta: animarlo
	set 4,(ix+008h)		;6bfb   ; apunta: volver al primer dibujo
	ld (ix+01ah),030h		;6bff   ; su segunda cuenta: 48
	ld c,00ah		;6c03   ; arriba a la izquierda
	call dispara_enemigo		;6c05
	ld c,006h		;6c08   ; abajo a la izquierda
	call dispara_enemigo		;6c0a
	ld c,002h		;6c0d   ; abajo a la derecha
	call dispara_enemigo		;6c0f
	ld c,00eh		;6c12   ; y arriba a la derecha
	call dispara_enemigo		;6c14
	ret			;6c17

; ----------------------------------------------------------------------
; DATOS ficha_23: Su ficha y sus dos dibujos
;   0x6c18..0x6c29  (17 bytes)
DATA_ficha_23:
	defb 002h	; 6c18
	defb 000h	; 6c19
	defw 00000h,0ff00h	; 6c1a
	defb 003h	; 6c1e
	defb 003h	; 6c1f
	defb 000h	; 6c20
	defb 003h	; 6c21
	defb 000h	; 6c22
	defw 06c25h	; 6c23
	defb 088h,00bh	; 6c25
	defb 084h,00bh	; 6c27

; ======================================================================
; CODIGO 0x6c29..0x6c89  (96 bytes)
; ======================================================================


tipo_24:		; Como el 23, con las balas en cruz
	bit 7,(ix+007h)		;6c29   ; ¿ya preparado, y se puede chocar con el?
	jr nz,va_24		;6c2d
	ld (ix+019h),008h		;6c2f   ; su cuenta: 8
	ld (ix+01ah),030h		;6c33   ; su segunda cuenta: 48
	call altura_al_azar		;6c37   ; altura al azar
	ld (ix+002h),08ch		;6c3a   ; dibujo 0x8C
	ld (ix+003h),009h		;6c3e   ; rojo claro
	ld (ix+000h),a		;6c42   ; su altura
	ld (ix+001h),0f0h		;6c45   ; columna 240
	ld de,06c18h		;6c49   ; la misma ficha
	call pon_ficha		;6c4c
	ld de,06c89h		;6c4f   ; y sus propios dibujos
	ld (ix+013h),e		;6c52   ; la lista de dibujos, byte bajo
	ld (ix+014h),d		;6c55   ; la lista de dibujos, byte alto
	ret			;6c58
va_24:
	ld a,(ix+010h)		;6c59   ; el paso de la animacion
	cp 002h		;6c5c
	jr nz,cuenta_24		;6c5e
	res 2,(ix+008h)		;6c60   ; quita: animarlo
cuenta_24:
	dec (ix+01ah)		;6c64   ; su segunda cuenta
	ret nz			;6c67   ; aun no toca
	set 2,(ix+008h)		;6c68   ; apunta: animarlo
	set 4,(ix+008h)		;6c6c   ; apunta: volver al primer dibujo
	ld (ix+01ah),030h		;6c70   ; su segunda cuenta: 48
	ld c,008h		;6c74   ; a la izquierda
	call dispara_enemigo		;6c76
	ld c,00ch		;6c79   ; arriba
	call dispara_enemigo		;6c7b
	ld c,004h		;6c7e   ; abajo
	call dispara_enemigo		;6c80
	ld c,080h		;6c83   ; y a la derecha
	call dispara_enemigo		;6c85
	ret			;6c88

; ----------------------------------------------------------------------
; DATOS dibujos_24: Sus dos dibujos
;   0x6c89..0x6c8d  (4 bytes)
DATA_dibujos_24:
	defb 090h,009h	; 6c89
	defb 08ch,009h	; 6c8b

; ======================================================================
; CODIGO 0x6c8d..0x6d61  (212 bytes)
; ======================================================================


tipo_25_encaja:		; Encaja un disparo de los que aguanta
	ld a,00ah		;6c8d   ; el sonido 10
	call pide_sonido		;6c8f
	dec (ix+019h)		;6c92   ; su cuenta
	jr z,ultimo_disparo		;6c95   ; era el ultimo
	ld a,(ix+01bh)		;6c97   ; con quien ha chocado
	ld (ix+004h),a		;6c9a   ; vuelve a ser lo que era
	pop bc			;6c9d   ; y hace lo suyo en este mismo cuadro
	jp rutina_del_tipo_a		;6c9e
ultimo_disparo:
	ld (ix+004h),00dh		;6ca1   ; pasa a ser del tipo 0x0D
	jp tipo_0d_revienta		;6ca5
tipo_26_disparo_da:		; Un disparo que ha dado en algo: libra su hueco
	ld a,(0e290h)		;6ca8   ; los huecos de disparo ocupados, un bit cada uno
	and (ix+019h)		;6cab   ; su cuenta
	ld (0e290h),a		;6cae   ; los huecos de disparo ocupados, un bit cada uno
	ld (ix+008h),080h		;6cb1   ; a borrar
	ld a,(ix+01ah)		;6cb5   ; su segunda cuenta
	cp 006h		;6cb8   ; las armas 0 a 5, un solo sprite
	ret c			;6cba
	jr z,quita_muro		;6cbb   ; la 6, el muro
	cp 008h		;6cbd   ; la 8, el grande
	jr z,quita_grande		;6cbf   ; la que queda es la 7
	ld de,00268h		;6cc1   ; los otros dos de la cuna
	push ix		;6cc4
	pop iy		;6cc6
	add iy,de		;6cc8
	ld (iy+000h),0e0h		;6cca   ; altura 224
	ld (iy+038h),0e0h		;6cce
	ret			;6cd2
quita_muro:
	ld iy,0e284h		;6cd3   ; los otros seis del muro
	ld (iy+000h),0e0h		;6cd7   ; altura 224
	ld (iy+01ch),0e0h		;6cdb
	ld (iy+038h),0e0h		;6cdf
	ld (iy+054h),0e0h		;6ce3
	ld (ix+01ch),0e0h		;6ce7
	ld (ix+038h),0e0h		;6ceb
	ret			;6cef
quita_grande:
	ld iy,0e2a0h		;6cf0   ; los otros tres del grande
	ld (iy+000h),0e0h		;6cf4   ; altura 224
	ld (iy+01ch),0e0h		;6cf8
	ld (iy+038h),0e0h		;6cfc
	ret			;6d00
tipo_27_desaparece:
	ld (ix+008h),080h		;6d01   ; a borrar
	ret			;6d05
tipo_28:		; Va por un borde hasta la columna de la nave, se para y suelta un abanico de nueve balas
	bit 7,(ix+007h)		;6d06   ; ¿ya preparado, y se puede chocar con el?
	jr nz,va_28		;6d0a
	ld (ix+001h),0f0h		;6d0c   ; columna 240
	ld (ix+002h),094h		;6d10   ; dibujo 0x94
	ld (ix+003h),00eh		;6d14   ; gris
	ld (ix+000h),010h		;6d18   ; altura 16
	ld (ix+019h),009h		;6d1c   ; su cuenta: 9
	ld (ix+01ah),008h		;6d20   ; su segunda cuenta: 8
	ld a,(0e000h)		;6d24   ; si la nave esta abajo, por arriba
	cp 068h		;6d27
	jr nc,pone_28		;6d29
	ld (ix+000h),0b0h		;6d2b   ; altura 176
pone_28:
	ld de,06d61h		;6d2f   ; su ficha
	jp pon_ficha		;6d32
va_28:
	ld a,(ix+010h)		;6d35   ; el paso de la animacion
	inc a			;6d38   ; un color distinto en cada cuadro
	and 007h		;6d39
	ld (ix+010h),a		;6d3b   ; el paso de la animacion
	ld e,a			;6d3e
	ld d,000h		;6d3f
	ld hl,06d67h		;6d41   ; la lista de colores
	add hl,de			;6d44
	ld a,(hl)			;6d45
	ld (ix+003h),a		;6d46   ; su color
	ld a,(0e001h)		;6d49   ; la columna de la nave
	cp (ix+001h)		;6d4c   ; su columna
	ret c			;6d4f   ; aun no ha llegado
	ld (ix+008h),000h		;6d50   ; quieto
	ld (ix+004h),029h		;6d54   ; pasa a ser del tipo 0x29
	ld (ix+002h),098h		;6d58   ; dibujo 0x98
	ld (ix+003h),00fh		;6d5c   ; blanco
	ret			;6d60

; ----------------------------------------------------------------------
; DATOS ficha_28: Su ficha y los ocho colores
;   0x6d61..0x6d6f  (14 bytes)
DATA_ficha_28:
	defb 002h	; 6d61
	defb 000h	; 6d62
	defw 00000h,0fe00h	; 6d63
	defb 00fh,00fh,00fh,00eh,00eh,001h,001h,001h	; 6d67  ........

; ======================================================================
; CODIGO 0x6d6f..0x6f13  (420 bytes)
; ======================================================================


tipo_29_abanico:
	ld c,(ix+01ah)		;6d6f   ; su segunda cuenta
	set 7,c		;6d72   ; el bit 7: que la 0 no salga al azar
	call dispara_enemigo		;6d74   ; una bala
	bit 7,(ix+000h)		;6d77   ; si esta abajo
	jr nz,gira_abanico		;6d7b   ; el abanico gira al reves
	dec (ix+01ah)		;6d7d   ; su segunda cuenta
	jr cuenta_balas		;6d80
gira_abanico:
	inc (ix+01ah)		;6d82   ; su segunda cuenta
cuenta_balas:
	dec (ix+019h)		;6d85   ; su cuenta
	ret nz			;6d88   ; hasta nueve
	ld (ix+002h),094h		;6d89   ; dibujo 0x94
	ld (ix+00dh),003h		;6d8d   ; velocidad horizontal: +3
	ld (ix+008h),002h		;6d91   ; se mueve: a los lados
	ld (ix+004h),032h		;6d95   ; pasa a ser del tipo 0x32
	ret			;6d99
tipo_2a_nave_grande:		; La nave grande azul: cuatro sprites; sube y baja, y suelta cinco bolas
	call tres_piezas		;6d9a   ; las otras tres piezas
	ret c			;6d9d   ; sin sitio, no sale
	ld (ix+004h),02bh		;6d9e   ; pasa a ser del tipo 0x2B
	ld (ix+001h),0efh		;6da2   ; columna 239
	ld (ix+000h),030h		;6da6   ; altura 48
	call azar		;6daa   ; al azar
	bit 0,h		;6dad   ; por arriba o por abajo
	jr nz,dibujos_2a		;6daf
	ld (ix+000h),0a0h		;6db1   ; altura 160
dibujos_2a:
	ld l,000h		;6db5   ; la nave grande 0
	call dibujos_nave_grande		;6db7
	ld (ix+002h),068h		;6dba   ; dibujo 0x68
	ld (ix+003h),005h		;6dbe   ; azul claro
	ld (ix+008h),00bh		;6dc2   ; se mueve: arriba y abajo, a los lados, tira de el hacia una altura
	ld (ix+009h),002h		;6dc6   ; velocidad por 2
	ld (ix+00dh),0ffh		;6dca   ; velocidad horizontal: -1
	ld (ix+00ch),0c0h		;6dce   ; la velocidad horizontal, fraccion
	ld (ix+015h),068h		;6dd2   ; la altura a la que tira: 104
	ld (ix+017h),010h		;6dd6   ; el tiron vertical: 16
	ld a,02dh		;6dda   ; las otras tres piezas, tipo 0x2D
	ld l,(ix+00eh)		;6ddc   ; la pieza de arriba a la izquierda
	ld h,(ix+00fh)		;6ddf   ; su byte alto
	push hl			;6de2
	pop iy		;6de3
	push ix		;6de5
	pop hl			;6de7
	ld (iy+00eh),l		;6de8   ; cada pieza sabe cual es la principal
	ld (iy+00fh),h		;6deb   ; su byte alto
	ld (iy+002h),060h		;6dee   ; dibujo 0x60
	ld (iy+003h),005h		;6df2   ; azul claro
	ld (iy+004h),a		;6df6   ; su tipo
	ld l,(ix+010h)		;6df9   ; la pieza de arriba a la derecha
	ld h,(ix+011h)		;6dfc   ; su byte alto
	push hl			;6dff
	pop iy		;6e00
	push ix		;6e02
	pop hl			;6e04
	ld (iy+00eh),l		;6e05   ; la pieza de arriba a la izquierda
	ld (iy+00fh),h		;6e08   ; su byte alto
	ld (iy+002h),064h		;6e0b   ; dibujo 0x64
	ld (iy+003h),005h		;6e0f   ; azul claro
	ld (iy+004h),a		;6e13   ; su tipo
	ld l,(ix+013h)		;6e16   ; la pieza de abajo a la derecha
	ld h,(ix+014h)		;6e19   ; su byte alto
	push hl			;6e1c
	pop iy		;6e1d
	push ix		;6e1f
	pop hl			;6e21
	ld (iy+00eh),l		;6e22   ; la pieza de arriba a la izquierda
	ld (iy+00fh),h		;6e25   ; su byte alto
	ld (iy+002h),06ch		;6e28   ; dibujo 0x6C
	ld (iy+003h),005h		;6e2c   ; azul claro
	ld (iy+004h),a		;6e30   ; su tipo
	ld (ix+019h),030h		;6e33   ; su cuenta: 48
	ld (ix+01ah),00fh		;6e37   ; su segunda cuenta: 15
tipo_2b:		; Cada 48 cuadros, cinco bolas
	dec (ix+019h)		;6e3b   ; su cuenta
	jr nz,mueve_2b		;6e3e
	ld (ix+019h),030h		;6e40   ; su cuenta: 48
	ld c,006h		;6e44   ; abajo a la izquierda
	call suelta_bola		;6e46
	ld c,007h		;6e49   ; algo menos abajo
	call suelta_bola		;6e4b
	ld c,008h		;6e4e   ; de frente
	call suelta_bola		;6e50
	ld c,009h		;6e53   ; algo hacia arriba
	call suelta_bola		;6e55
	ld c,00ah		;6e58   ; y arriba a la izquierda
	call suelta_bola		;6e5a
mueve_2b:
	ld (ix+008h),00bh		;6e5d   ; se mueve: arriba y abajo, a los lados, tira de el hacia una altura
	call mueve_objeto		;6e61   ; la mueve aqui mismo
	ld (ix+008h),000h		;6e64   ; y que no se mueva otra vez
junta_piezas:		; Pone las otras tres piezas en su sitio
	ld a,(ix+000h)		;6e68   ; su altura
	ld b,a			;6e6b
	add a,0f0h		;6e6c   ; 16 puntos mas arriba
	ld d,a			;6e6e
	ld a,(ix+001h)		;6e6f   ; su columna
	ld c,a			;6e72
	add a,010h		;6e73   ; 16 puntos a la derecha
	ld e,a			;6e75
	ld l,(ix+00eh)		;6e76   ; la pieza de arriba a la izquierda
	ld h,(ix+00fh)		;6e79   ; su byte alto
	push hl			;6e7c
	pop iy		;6e7d
	ld (iy+000h),d		;6e7f   ; su altura
	ld (iy+001h),c		;6e82   ; su columna
	ld l,(ix+010h)		;6e85   ; la pieza de arriba a la derecha
	ld h,(ix+011h)		;6e88   ; su byte alto
	push hl			;6e8b
	pop iy		;6e8c
	ld (iy+000h),d		;6e8e   ; su altura
	ld (iy+001h),e		;6e91   ; su columna
	ld l,(ix+013h)		;6e94   ; la pieza de abajo a la derecha
	ld h,(ix+014h)		;6e97   ; su byte alto
	push hl			;6e9a
	pop iy		;6e9b
	ld (iy+000h),b		;6e9d   ; su altura
	ld (iy+001h),e		;6ea0   ; su columna
mira_nave_grande:		; Si ha llegado a la izquierda o ya no aguanta, revienta
	ld a,(ix+001h)		;6ea3   ; su columna
	cp 020h		;6ea6   ; la columna 32
	jr c,se_ha_escapado		;6ea8
	ld a,(ix+01ah)		;6eaa   ; su segunda cuenta
	cp 0f0h		;6ead   ; los disparos que aguanta, por debajo de cero
	ret c			;6eaf
	ld b,027h		;6eb0   ; los puntos del letrero de 1000
	jr revienta_grande		;6eb2
se_ha_escapado:
	ld b,010h		;6eb4   ; sin puntos
revienta_grande:
	ld a,010h		;6eb6   ; las otras tres, sin puntos
	ld (ix+004h),00dh		;6eb8   ; pasa a ser del tipo 0x0D
	ld (ix+01bh),b		;6ebc   ; con quien ha chocado
	ld l,(ix+00eh)		;6ebf   ; la pieza de arriba a la izquierda
	ld h,(ix+00fh)		;6ec2   ; su byte alto
	push hl			;6ec5
	pop iy		;6ec6
	ld (iy+004h),00dh		;6ec8   ; pasa a ser del tipo 0x0D
	ld (iy+01bh),a		;6ecc   ; con quien ha chocado
	res 3,(iy+007h)		;6ecf   ; quita: no se borra al salirse
	ld l,(ix+010h)		;6ed3   ; la pieza de arriba a la derecha
	ld h,(ix+011h)		;6ed6   ; su byte alto
	push hl			;6ed9
	pop iy		;6eda
	ld (iy+004h),00dh		;6edc   ; pasa a ser del tipo 0x0D
	ld (iy+01bh),a		;6ee0   ; con quien ha chocado
	res 3,(iy+007h)		;6ee3   ; quita: no se borra al salirse
	ld l,(ix+013h)		;6ee7   ; la pieza de abajo a la derecha
	ld h,(ix+014h)		;6eea   ; su byte alto
	push hl			;6eed
	pop iy		;6eee
	ld (iy+004h),00dh		;6ef0   ; pasa a ser del tipo 0x0D
	ld (iy+01bh),a		;6ef4   ; con quien ha chocado
	res 3,(iy+007h)		;6ef7   ; quita: no se borra al salirse
	ret			;6efb
tipo_2c_bola:		; Una bola en la direccion +19; los disparos no la rompen
	bit 7,(ix+007h)		;6efc   ; ¿ya preparado, y se puede chocar con el?
	ret nz			;6f00
	ld de,06f13h		;6f01   ; su ficha
	call pon_ficha		;6f04
	ld e,(ix+019h)		;6f07   ; su cuenta
	ld d,000h		;6f0a
	ld (ix+019h),000h		;6f0c   ; su cuenta: 0
	jp velocidad_de_direccion		;6f10   ; la direccion

; ----------------------------------------------------------------------
; DATOS ficha_2c: Su ficha y sus dos dibujos
;   0x6f13..0x6f24  (17 bytes)
DATA_ficha_2c:
	defb 007h	; 6f13
	defb 002h	; 6f14
	defw 00000h,00000h	; 6f15
	defb 003h	; 6f19
	defb 003h	; 6f1a
	defb 000h	; 6f1b
	defb 002h	; 6f1c
	defb 000h	; 6f1d
	defw 06f20h	; 6f1e
	defb 054h,007h	; 6f20
	defb 054h,00fh	; 6f22

; ======================================================================
; CODIGO 0x6f24..0x6f79  (85 bytes)
; ======================================================================


tipo_2d_pieza:		; Una pieza de la nave grande azul
	ld (ix+007h),088h		;6f24   ; sus avisos
	ret			;6f28
tipo_2e_caja:		; Un premio sin abrir
	bit 7,(ix+007h)		;6f29   ; ¿ya preparado, y se puede chocar con el?
	jr nz,caja_quieta		;6f2d
	ld (ix+01ah),000h		;6f2f   ; su segunda cuenta: 0
	ld (ix+003h),00bh		;6f33   ; amarillo claro
	ld (ix+002h),05ch		;6f37   ; dibujo 0x5C
	ld de,06f79h		;6f3b   ; su ficha
	jp pon_ficha		;6f3e
caja_quieta:
	dec (ix+01ah)		;6f41   ; su segunda cuenta
	ret nz			;6f44   ; 256 cuadros quieta
	ld a,(0e2d1h)		;6f45   ; el arma que da la vida, que sale de los puntos
	ld b,a			;6f48
	ld a,(0e291h)		;6f49   ; el arma
	cp b			;6f4c   ; si es la que se lleva
	jr nz,caja_se_va		;6f4d
	ld a,(0e2adh)		;6f4f   ; la barrera, de 0 a 32
	or a			;6f52   ; y la barrera esta a cero
	jr nz,caja_se_va		;6f53
	ld (ix+004h),04ah		;6f55   ; en vez de irse, da una vida
	ld (ix+008h),016h		;6f59   ; se mueve: a los lados, animarlo, volver al primer dibujo
	ld (ix+00dh),001h		;6f5d   ; velocidad horizontal: +1
	ld de,073afh		;6f61   ; sus dibujos, la cara que rie
	ld (ix+013h),e		;6f64   ; la lista de dibujos, byte bajo
	ld (ix+014h),d		;6f67   ; la lista de dibujos, byte alto
	ld (ix+00fh),008h		;6f6a   ; los cuadros por dibujo: 8
	ld a,0ffh		;6f6e   ; y no sale mas en esta fase
	ld (0e2d1h),a		;6f70   ; el arma que da la vida escondida
	ret			;6f73
caja_se_va:
	ld (ix+008h),080h		;6f74   ; a borrar
	ret			;6f78

; ----------------------------------------------------------------------
; DATOS ficha_2e: Su ficha y sus dos dibujos
;   0x6f79..0x6f8a  (17 bytes)
DATA_ficha_2e:
	defb 004h	; 6f79
	defb 000h	; 6f7a
	defw 00000h,00000h	; 6f7b
	defb 004h	; 6f7f
	defb 004h	; 6f80
	defb 000h	; 6f81
	defb 002h	; 6f82
	defb 000h	; 6f83
	defw 06f86h	; 6f84
	defb 05ch,00bh	; 6f86
	defb 05ch,008h	; 6f88

; ======================================================================
; CODIGO 0x6f8a..0x707b  (241 bytes)
; ======================================================================


tipo_2f_caja_abierta:		; Un disparo o la nave la abren: sale el premio que toca
	res 7,(ix+007h)		;6f8a   ; quita: ya preparado, y se puede chocar con el
	ld a,(ix+019h)		;6f8e   ; su cuenta
	add a,010h		;6f91   ; los premios, tipos 0x10 a 0x13
	ld (ix+004h),a		;6f93   ; su tipo
	ret			;6f96
tres_piezas:		; Reserva tres fichas y apunta donde estan; acarreo si no caben
	call busca_hueco		;6f97
	ret c			;6f9a
	ld (hl),027h		;6f9b   ; ocupada
	dec hl			;6f9d
	dec hl			;6f9e
	dec hl			;6f9f
	dec hl			;6fa0
	ld (ix+00eh),l		;6fa1   ; la pieza de arriba a la izquierda
	ld (ix+00fh),h		;6fa4   ; su byte alto
	call busca_hueco		;6fa7
	ret c			;6faa
	ld (hl),027h		;6fab   ; ocupada
	dec hl			;6fad
	dec hl			;6fae
	dec hl			;6faf
	dec hl			;6fb0
	ld (ix+010h),l		;6fb1   ; la pieza de arriba a la derecha
	ld (ix+011h),h		;6fb4   ; su byte alto
	call busca_hueco		;6fb7
	ret c			;6fba
	dec hl			;6fbb
	dec hl			;6fbc
	dec hl			;6fbd
	dec hl			;6fbe
	ld (ix+013h),l		;6fbf   ; la pieza de abajo a la derecha
	ld (ix+014h),h		;6fc2   ; su byte alto
	or a			;6fc5
	ret			;6fc6
tipo_30_nada:		; Sigue como iba
	ret			;6fc7
tipo_33_premio_cogido:		; El letrero de 2000
	ld (ix+002h),018h		;6fc8   ; dibujo 0x18
	ld (ix+003h),00fh		;6fcc   ; blanco
	ld (ix+019h),040h		;6fd0   ; su cuenta: 64
	ld (ix+004h),00bh		;6fd4   ; pasa a ser del tipo 0x0B
	ld (ix+008h),000h		;6fd8   ; quieto
	set 4,(ix+007h)		;6fdc   ; apunta: es un letrero de puntos
	ld c,00bh		;6fe0   ; clase 11: 2.000
	call suma_puntos		;6fe2
	ld a,015h		;6fe5   ; el sonido 21
	call pide_sonido		;6fe7
	jp tipo_0b_tocada		;6fea
tipo_34_grande_encaja:		; La nave grande encaja un disparo
	ld a,00ah		;6fed   ; el sonido 10
	call pide_sonido		;6fef
	dec (ix+01ah)		;6ff2   ; su segunda cuenta
	ld a,(ix+01bh)		;6ff5   ; con quien ha chocado
	ld (ix+004h),a		;6ff8   ; su tipo
	pop bc			;6ffb   ; y hace lo suyo en este mismo cuadro
	jp rutina_del_tipo_a		;6ffc
tipo_35_pieza_encaja:		; Lo mismo en una de sus piezas
	ld a,00ah		;6fff   ; el sonido 10
	call pide_sonido		;7001
	ld l,(ix+00eh)		;7004   ; la pieza de arriba a la izquierda
	ld h,(ix+00fh)		;7007   ; su byte alto
	push hl			;700a
	pop iy		;700b
	dec (iy+01ah)		;700d   ; los que aguanta los lleva la principal
	ld a,(ix+01bh)		;7010   ; con quien ha chocado
	ld (ix+004h),a		;7013   ; su tipo
	pop bc			;7016   ; y hace lo suyo en este mismo cuadro
	jp rutina_del_tipo_a		;7017
tipo_37:		; Da una vuelta entera a la pantalla
	bit 7,(ix+007h)		;701a   ; ¿ya preparado, y se puede chocar con el?
	jr nz,va_37		;701e
	ld (ix+000h),010h		;7020   ; altura 16
	ld (ix+001h),0f0h		;7024   ; columna 240
	ld (ix+002h),0c0h		;7028   ; dibujo 0xC0
	ld (ix+003h),00dh		;702c   ; magenta
	ld (ix+019h),000h		;7030   ; su cuenta: 0
	ld (ix+01ah),007h		;7034   ; su segunda cuenta: 7
	ld de,0707bh		;7038   ; su ficha
	jp pon_ficha		;703b
va_37:
	dec (ix+01ah)		;703e   ; su segunda cuenta
	jr nz,direccion_37		;7041   ; siete cuadros por direccion
	ld (ix+01ah),007h		;7043   ; su segunda cuenta: 7
	inc (ix+019h)		;7047   ; su cuenta
direccion_37:
	ld e,(ix+019h)		;704a   ; su cuenta
	ld d,000h		;704d
	ld hl,0708eh		;704f
	add hl,de			;7052
	ld a,e			;7053   ; cuarenta pasos
	cp 028h		;7054
	jr z,acaba_37		;7056
	cp 00ch		;7058   ; a los doce empieza a girar el dibujo
	jr nz,mira_dibujo_37		;705a
	set 2,(ix+008h)		;705c   ; apunta: animarlo
	jr mira_dibujo_37		;7060   ; a la instruccion siguiente
mira_dibujo_37:
	ld e,(hl)			;7062
	ld a,(ix+010h)		;7063   ; el paso de la animacion
	cp 003h		;7066
	jp nz,aplica_37		;7068
	res 2,(ix+008h)		;706b   ; quita: animarlo
aplica_37:
	jp velocidad_de_direccion		;706f
acaba_37:
	ld (ix+008h),023h		;7072   ; se mueve: arriba y abajo, a los lados, soltar algo
	ld (ix+004h),038h		;7076   ; pasa a ser del tipo 0x38
	ret			;707a

; ----------------------------------------------------------------------
; DATOS ficha_37: Su ficha y sus tres dibujos
;   0x707b..0x708e  (19 bytes)
DATA_ficha_37:
	defb 003h	; 707b
	defb 002h	; 707c
	defw 00000h,00000h	; 707d
	defb 008h	; 7081
	defb 008h	; 7082
	defb 000h	; 7083
	defb 004h	; 7084
	defb 00fh	; 7085
	defw 07088h	; 7086
	defb 0c0h,00dh	; 7088
	defb 0c4h,00dh	; 708a
	defb 0c8h,00dh	; 708c

; ----------------------------------------------------------------------
; DATOS ruta_37: Las cuarenta direcciones de su vuelta
;   0x708e..0x70b6  (40 bytes)
DATA_ruta_37:
	defb 008h,008h,008h,008h,008h,008h,008h,008h,008h,008h,008h,008h,007h,007h,006h,006h	; 708e  ................
	defb 005h,005h,004h,004h,003h,003h,002h,002h,001h,001h,000h,000h,000h,000h,000h,000h	; 709e  ................
	defb 00fh,00eh,00dh,00ch,00bh,00ah,009h,008h	; 70ae  ........

; ======================================================================
; CODIGO 0x70b6..0x722e  (376 bytes)
; ======================================================================


tipo_39_nave_grande:		; La nave grande amarilla, a media altura: suelta cuatro cosas cada 96 cuadros
	call tres_piezas		;70b6   ; las otras tres piezas
	ret c			;70b9   ; sin sitio, no sale
	ld (ix+004h),03ah		;70ba   ; pasa a ser del tipo 0x3A
	ld (ix+000h),060h		;70be   ; altura 96
	ld (ix+001h),0efh		;70c2   ; columna 239
	ld l,001h		;70c6   ; la nave grande 1
	call dibujos_nave_grande		;70c8
	ld (ix+002h),068h		;70cb   ; dibujo 0x68
	ld (ix+003h),00ah		;70cf   ; amarillo oscuro
	ld (ix+008h),002h		;70d3   ; se mueve: a los lados
	ld (ix+00dh),0ffh		;70d7   ; velocidad horizontal: -1
	ld (ix+00ch),0c0h		;70db   ; la velocidad horizontal, fraccion
	ld a,03bh		;70df   ; las otras tres piezas, tipo 0x3B
	ld l,(ix+00eh)		;70e1   ; la pieza de arriba a la izquierda
	ld h,(ix+00fh)		;70e4   ; su byte alto
	push hl			;70e7
	pop iy		;70e8
	push ix		;70ea
	pop hl			;70ec
	ld (iy+00eh),l		;70ed   ; la pieza de arriba a la izquierda
	ld (iy+00fh),h		;70f0   ; su byte alto
	ld (iy+002h),060h		;70f3   ; dibujo 0x60
	ld (iy+003h),00ah		;70f7   ; amarillo oscuro
	ld (iy+004h),a		;70fb   ; su tipo
	ld l,(ix+010h)		;70fe   ; la pieza de arriba a la derecha
	ld h,(ix+011h)		;7101   ; su byte alto
	push hl			;7104
	pop iy		;7105
	push ix		;7107
	pop hl			;7109
	ld (iy+00eh),l		;710a   ; la pieza de arriba a la izquierda
	ld (iy+00fh),h		;710d   ; su byte alto
	ld (iy+002h),064h		;7110   ; dibujo 0x64
	ld (iy+003h),00ah		;7114   ; amarillo oscuro
	ld (iy+004h),a		;7118   ; su tipo
	ld l,(ix+013h)		;711b   ; la pieza de abajo a la derecha
	ld h,(ix+014h)		;711e   ; su byte alto
	push hl			;7121
	pop iy		;7122
	push ix		;7124
	pop hl			;7126
	ld (iy+00eh),l		;7127   ; la pieza de arriba a la izquierda
	ld (iy+00fh),h		;712a   ; su byte alto
	ld (iy+002h),06ch		;712d   ; dibujo 0x6C
	ld (iy+003h),00ah		;7131   ; amarillo oscuro
	ld (iy+004h),a		;7135   ; su tipo
	ld (ix+019h),060h		;7138   ; su cuenta: 96
	ld (ix+01ah),00fh		;713c   ; su segunda cuenta: 15
tipo_3a:		; Dos cohetes y dos bolas, cada 96 cuadros
	dec (ix+019h)		;7140   ; su cuenta
	jr nz,mueve_3a		;7143
	ld (ix+019h),060h		;7145   ; su cuenta: 96
	call busca_hueco		;7149   ; un hueco
	jr c,mueve_3a		;714c
	push hl			;714e
	pop iy		;714f
	ld (iy+000h),03ch		;7151   ; un cohete, a la altura de abajo
	ld a,(ix+000h)		;7155   ; su altura
	ld (iy-004h),a		;7158
	ld a,(ix+001h)		;715b   ; su columna
	ld (iy-003h),a		;715e
	call busca_hueco		;7161   ; otro hueco
	jr c,mueve_3a		;7164
	push hl			;7166
	pop iy		;7167
	ld (iy+000h),03ch		;7169   ; altura 60
	ld a,(ix+000h)		;716d   ; su altura
	sub 010h		;7170   ; y otro, 16 puntos mas arriba
	ld (iy-004h),a		;7172
	ld a,(ix+001h)		;7175   ; su columna
	sub 010h		;7178
	ld (iy-003h),a		;717a
	call busca_hueco		;717d
	jr c,mueve_3a		;7180
	push hl			;7182
	pop iy		;7183
	ld (iy+000h),03dh		;7185   ; una bola que sale hacia arriba
	ld a,(ix+000h)		;7189   ; su altura
	ld (iy-004h),a		;718c
	ld a,(ix+001h)		;718f   ; su columna
	ld (iy-003h),a		;7192
	ld (iy+015h),001h		;7195   ; la altura a la que tira: 1
	call busca_hueco		;7199
	jr c,mueve_3a		;719c
	push hl			;719e
	pop iy		;719f
	ld (iy+000h),03dh		;71a1   ; y otra que sale hacia abajo
	ld a,(ix+000h)		;71a5   ; su altura
	ld (iy-004h),a		;71a8
	ld a,(ix+001h)		;71ab   ; su columna
	ld (iy-003h),a		;71ae
mueve_3a:
	ld (ix+008h),002h		;71b1   ; se mueve: a los lados
	call mueve_objeto		;71b5   ; la mueve aqui mismo
	ld (ix+008h),000h		;71b8   ; quieto
	jp junta_piezas		;71bc
tipo_3b_pieza:		; Una pieza de la nave grande amarilla
	ld (ix+007h),088h		;71bf   ; sus avisos
	ret			;71c3
tipo_3c_cohete:		; Recto a la izquierda, tres puntos por cuadro; los disparos no lo rompen
	bit 7,(ix+007h)		;71c4   ; ¿ya preparado, y se puede chocar con el?
	ret nz			;71c8
	ld (ix+008h),002h		;71c9   ; se mueve: a los lados
	ld (ix+002h),024h		;71cd   ; dibujo 0x24
	ld (ix+003h),00dh		;71d1   ; magenta
	ld (ix+00dh),0fdh		;71d5   ; velocidad horizontal: -3
	ld (ix+019h),004h		;71d9   ; su cuenta: 4
	set 7,(ix+007h)		;71dd   ; apunta: ya preparado, y se puede chocar con el
	ret			;71e1
tipo_3d_bola:		; Una bola que da una vuelta casi entera; los disparos no la rompen
	bit 7,(ix+007h)		;71e2   ; ¿ya preparado, y se puede chocar con el?
	jr nz,va_3d		;71e6
	ld (ix+002h),054h		;71e8   ; dibujo 0x54
	ld (ix+003h),00fh		;71ec   ; blanco
	ld de,0722eh		;71f0   ; su ficha
	call pon_ficha		;71f3
	ld (ix+01ah),000h		;71f6   ; su segunda cuenta: 0
	ld (ix+012h),006h		;71fa   ; suelta el tipo 0x06
	ret			;71fe
va_3d:
	dec (ix+012h)		;71ff   ; el tipo que suelta
	jr nz,direccion_3d		;7202   ; seis cuadros por direccion
	ld (ix+012h),006h		;7204   ; suelta el tipo 0x06
	inc (ix+01ah)		;7208   ; su segunda cuenta
direccion_3d:
	ld a,(ix+019h)		;720b   ; su cuenta
	or a			;720e   ; que lista
	jr z,la_otra_ruta		;720f
	ld hl,0723bh		;7211   ; empieza hacia arriba
	jr aplica_3d		;7214
la_otra_ruta:
	ld hl,0724dh		;7216   ; empieza hacia abajo
aplica_3d:
	ld e,(ix+01ah)		;7219   ; su segunda cuenta
	ld d,000h		;721c
	add hl,de			;721e
	ld e,(hl)			;721f
	call velocidad_de_direccion		;7220
	ld a,(ix+01ah)		;7223   ; su segunda cuenta
	cp 011h		;7226   ; 17 pasos
	ret nz			;7228
	ld (ix+008h),080h		;7229   ; a borrar
	ret			;722d

; ----------------------------------------------------------------------
; DATOS ficha_3d: Su ficha
;   0x722e..0x723b  (13 bytes)
DATA_ficha_3d:
	defb 007h	; 722e
	defb 004h	; 722f
	defw 00000h,00000h	; 7230
	defb 006h	; 7234
	defb 006h	; 7235
	defb 000h	; 7236
	defb 002h	; 7237
	defb 000h	; 7238
	defw 06f20h	; 7239

; ----------------------------------------------------------------------
; DATOS rutas_3d: Las direcciones de las dos bolas, 18 cada una
;   0x723b..0x725f  (36 bytes)
DATA_rutas_3d:
	defb 00ch,00bh,00ah,009h,008h,007h,006h,005h,004h,003h,002h,001h,000h,00fh,00eh,00dh,00ch,00ch	; 723b  ..................
	defb 004h,005h,006h,007h,008h,009h,00ah,00bh,00ch,00dh,00eh,00fh,000h,001h,002h,003h,004h,004h	; 724d  ..................

; ======================================================================
; CODIGO 0x725f..0x72f7  (152 bytes)
; ======================================================================


tipo_3e_no_se_rompe:		; Para el disparo y sigue como si nada
	ld a,00ah		;725f   ; el sonido 10
	call pide_sonido		;7261
	ld a,(ix+01bh)		;7264   ; con quien ha chocado
	ld (ix+004h),a		;7267   ; su tipo
	pop bc			;726a   ; y hace lo suyo en este mismo cuadro
	jp rutina_del_tipo_a		;726b
tipo_3f_de_grupo:		; Uno de un grupo: espera su turno y va recto a la izquierda
	bit 7,(ix+007h)		;726e   ; ¿ya preparado, y se puede chocar con el?
	ret nz			;7272
	ld a,(ix+019h)		;7273   ; su cuenta
	or a			;7276
	jr z,sale_del_grupo		;7277   ; aun espera
	dec (ix+019h)		;7279   ; su cuenta
	ret			;727c
sale_del_grupo:
	ld (ix+001h),0efh		;727d   ; columna 239
	ld (ix+008h),002h		;7281   ; se mueve: a los lados
	ld (ix+002h),05ch		;7285   ; dibujo 0x5C
	ld (ix+003h),00eh		;7289   ; gris
	ld (ix+00dh),0ffh		;728d   ; velocidad horizontal: -1
	set 7,(ix+007h)		;7291   ; y ya cuenta para los choques
	ld (ix+019h),002h		;7295   ; su cuenta: 2
	ret			;7299
pon_grupo:		; Los de la lista de DE: cuantos y, de cada uno, altura y espera
	ld a,(de)			;729a   ; cuantos
	ld b,a			;729b
	ld c,a			;729c
	inc de			;729d
uno_del_grupo:
	push de			;729e
	push bc			;729f
	call busca_hueco		;72a0
	pop bc			;72a3
	pop de			;72a4
	jr c,cabeza_del_grupo		;72a5   ; ya no cabe nadie mas
	push hl			;72a7
	pop iy		;72a8
	push ix		;72aa
	pop hl			;72ac
	ld (iy+000h),03fh		;72ad   ; el tipo
	ld a,(de)			;72b1   ; su altura
	ld (iy-004h),a		;72b2
	inc de			;72b5
	ld a,(de)			;72b6   ; y su espera
	ld (iy+015h),a		;72b7   ; la altura a la que tira
	ld (iy+00fh),l		;72ba   ; los cuadros por dibujo
	ld (iy+010h),h		;72bd   ; el paso de la animacion
	inc de			;72c0
	djnz uno_del_grupo		;72c1
cabeza_del_grupo:
	ld (ix+01ah),c		;72c3   ; cuantos quedan vivos
	ld (ix+004h),049h		;72c6   ; pasa a ser del tipo 0x49
	ld (ix+012h),001h		;72ca   ; suelta el tipo 0x01
	ret			;72ce
tipo_40_grupo:		; Siete en columna, a la vez
	ld de,072f7h		;72cf
	jr pon_grupo		;72d2
tipo_41_grupo:		; Siete en punta, con la del medio la ultima
	ld de,07306h		;72d4
	jr pon_grupo		;72d7
tipo_42_grupo:		; Siete, de dos en dos
	ld de,07315h		;72d9
	jr pon_grupo		;72dc
tipo_43_grupo:		; Ocho en zigzag
	ld de,07324h		;72de
	jr pon_grupo		;72e1
tipo_44_grupo:		; Seis en escalera
	ld de,07335h		;72e3
	jr pon_grupo		;72e6
tipo_45_grupo:		; Seis en rombo
	ld de,07342h		;72e8
	jr pon_grupo		;72eb
tipo_46_grupo:		; Seis en dos columnas
	ld de,0734fh		;72ed
	jr pon_grupo		;72f0
tipo_47_grupo:		; Nueve, de tres en tres
	ld de,0735ch		;72f2
	jr pon_grupo		;72f5

; ----------------------------------------------------------------------
; DATOS grupos: Los ocho grupos: cuantos y, de cada uno, altura y cuadros de
;   espera
;   0x72f7..0x736f  (120 bytes)
DATA_grupos:
	defb 007h,02dh,000h,03eh,000h,04fh,000h,060h,000h,071h,000h,082h,000h,093h,000h	; 72f7  .-.>.O.`.q.....
	defb 007h,030h,000h,040h,010h,050h,020h,060h,030h,070h,020h,080h,010h,090h,000h	; 7306  .0.@.P `0p ....
	defb 007h,030h,010h,048h,000h,048h,020h,060h,010h,078h,000h,078h,020h,090h,010h	; 7315  .0.H.H `.x.x ..
	defb 008h,020h,000h,020h,010h,030h,000h,030h,020h,040h,000h,040h,010h,050h,000h,060h,000h	; 7324  . . .0.0 @.@.P.`.
	defb 006h,050h,000h,060h,008h,070h,010h,080h,018h,090h,020h,0a0h,028h	; 7335  .P.`.p.... .(
	defb 006h,060h,000h,040h,030h,080h,030h,020h,060h,060h,060h,0a0h,060h	; 7342  .`.@0.0 ```.`
	defb 006h,020h,000h,0a0h,000h,020h,040h,0a0h,040h,020h,080h,0a0h,080h	; 734f  . ... @.@ ...
	defb 009h,050h,000h,060h,000h,070h,000h,050h,010h,060h,010h,070h,010h,050h,020h,060h,020h,070h,020h	; 735c  .P.`.p.P.`.p.P ` p 

; ======================================================================
; CODIGO 0x736f..0x73af  (64 bytes)
; ======================================================================


tipo_48_grupo_encaja:		; Aguanta dos disparos
	ld a,00ah		;736f   ; el sonido 10
	call pide_sonido		;7371
	dec (ix+019h)		;7374   ; su cuenta
	jr z,cae_uno		;7377   ; era el ultimo
	ld a,(ix+01bh)		;7379   ; con quien ha chocado
	ld (ix+004h),a		;737c   ; su tipo
	pop bc			;737f   ; y hace lo suyo en este mismo cuadro
	jp rutina_del_tipo_a		;7380
cae_uno:
	ld l,(ix+013h)		;7383   ; la lista de dibujos, byte bajo
	ld h,(ix+014h)		;7386   ; la lista de dibujos, byte alto
	push hl			;7389
	pop iy		;738a   ; la cabeza del grupo
	dec (iy+01ah)		;738c   ; uno menos
	ld (ix+004h),00dh		;738f   ; pasa a ser del tipo 0x0D
	jp nz,tipo_0d_revienta		;7393   ; aun quedan: vale lo suyo
	ld (ix+01bh),027h		;7396   ; el ultimo del grupo entero: 1.000 puntos
	ld (iy+008h),080h		;739a   ; y la cabeza ya no hace falta
	jp tipo_0d_revienta		;739e
tipo_49_cabeza:		; Cuenta el tiempo del grupo; cuando se acaba, desaparece
	dec (ix+019h)		;73a1   ; su cuenta
	ret nz			;73a4   ; aun no
	dec (ix+012h)		;73a5   ; el tipo que suelta
	ret nz			;73a8   ; aun no
	ld (ix+008h),080h		;73a9   ; a borrar
	ret			;73ad
tipo_4a_vida:		; La vida escondida: a la derecha, con su cara que rie
	ret			;73ae

; ----------------------------------------------------------------------
; DATOS dibujos_4a: Sus dos dibujos
;   0x73af..0x73b3  (4 bytes)
DATA_dibujos_4a:
	defb 048h,007h	; 73af
	defb 04ch,007h	; 73b1

; ======================================================================
; CODIGO 0x73b3..0x7792  (991 bytes)
; ======================================================================


tipo_4b_nave_grande:		; La nave grande roja: se pone a la altura de la nave
	call busca_hueco		;73b3   ; un hueco para cada pieza
	ret c			;73b6
	ld (hl),027h		;73b7   ; ocupada
	dec hl			;73b9
	dec hl			;73ba
	dec hl			;73bb
	dec hl			;73bc
	ld (ix+00eh),l		;73bd   ; la pieza de arriba a la izquierda
	ld (ix+00fh),h		;73c0   ; su byte alto
	call busca_hueco		;73c3
	ret c			;73c6
	ld (hl),027h		;73c7   ; ocupada
	dec hl			;73c9
	dec hl			;73ca
	dec hl			;73cb
	dec hl			;73cc
	ld (ix+010h),l		;73cd   ; la pieza de arriba a la derecha
	ld (ix+011h),h		;73d0   ; su byte alto
	call busca_hueco		;73d3
	ret c			;73d6
	ld (hl),027h		;73d7   ; ocupada
	dec hl			;73d9
	dec hl			;73da
	dec hl			;73db
	dec hl			;73dc
	ld (ix+013h),l		;73dd   ; la pieza de abajo a la derecha
	ld (ix+014h),h		;73e0   ; su byte alto
	ld (ix+004h),04ch		;73e3   ; pasa a ser del tipo 0x4C
	ld (ix+001h),0efh		;73e7   ; columna 239
	ld (ix+000h),0bfh		;73eb   ; altura 191
	ld l,003h		;73ef   ; la nave grande 3
	call dibujos_nave_grande		;73f1
	ld (ix+002h),068h		;73f4   ; dibujo 0x68
	ld (ix+003h),006h		;73f8   ; rojo oscuro
	ld (ix+008h),003h		;73fc   ; se mueve: arriba y abajo, a los lados
	ld (ix+00dh),0fdh		;7400   ; velocidad horizontal: -3
	ld (ix+00ch),0c0h		;7404   ; la velocidad horizontal, fraccion
	ld a,04dh		;7408   ; las otras tres piezas, tipo 0x4D
	ld l,(ix+00eh)		;740a   ; la pieza de arriba a la izquierda
	ld h,(ix+00fh)		;740d   ; su byte alto
	push hl			;7410
	pop iy		;7411
	push ix		;7413
	pop hl			;7415
	ld (iy+00eh),l		;7416   ; la pieza de arriba a la izquierda
	ld (iy+00fh),h		;7419   ; su byte alto
	ld (iy+002h),060h		;741c   ; dibujo 0x60
	ld (iy+003h),006h		;7420   ; rojo oscuro
	ld (iy+004h),a		;7424   ; su tipo
	ld l,(ix+010h)		;7427   ; la pieza de arriba a la derecha
	ld h,(ix+011h)		;742a   ; su byte alto
	push hl			;742d
	pop iy		;742e
	push ix		;7430
	pop hl			;7432
	ld (iy+00eh),l		;7433   ; la pieza de arriba a la izquierda
	ld (iy+00fh),h		;7436   ; su byte alto
	ld (iy+002h),064h		;7439   ; dibujo 0x64
	ld (iy+003h),006h		;743d   ; rojo oscuro
	ld (iy+004h),a		;7441   ; su tipo
	ld l,(ix+013h)		;7444   ; la pieza de abajo a la derecha
	ld h,(ix+014h)		;7447   ; su byte alto
	push hl			;744a
	pop iy		;744b
	push ix		;744d
	pop hl			;744f
	ld (iy+00eh),l		;7450   ; la pieza de arriba a la izquierda
	ld (iy+00fh),h		;7453   ; su byte alto
	ld (iy+002h),06ch		;7456   ; dibujo 0x6C
	ld (iy+003h),006h		;745a   ; rojo oscuro
	ld (iy+004h),a		;745e   ; su tipo
	ld (ix+019h),020h		;7461   ; su cuenta: 32
	ld (ix+01ah),00fh		;7465   ; su segunda cuenta: 15
tipo_4c:		; A los 32 cuadros, y una sola vez, suelta dos proyectiles que se cierran
	ld a,(ix+019h)		;7469   ; su cuenta
	or a			;746c
	jr z,sigue_altura		;746d   ; ya los ha soltado
	dec (ix+019h)		;746f   ; su cuenta
	jr nz,sigue_altura		;7472   ; aun no
	call busca_hueco		;7474   ; un hueco
	ld (hl),027h		;7477
	push hl			;7479
	jr nc,dos_huecos		;747a
sin_sitio_4c:
	pop hl			;747c
	ld (ix+019h),001h		;747d   ; lo intenta en el cuadro siguiente
	ret			;7481
dos_huecos:
	call busca_hueco		;7482   ; y otro
	jr c,sin_sitio_4c		;7485
	push hl			;7487
	pop iy		;7488
	ld (iy+000h),04eh		;748a   ; el de delante
	ld a,(ix+001h)		;748e   ; su columna
	sub 016h		;7491   ; 22 puntos a la izquierda
	ld (iy-003h),a		;7493
	ld (iy+015h),004h		;7496   ; la altura a la que tira: 4
	ld a,(ix+000h)		;749a   ; su altura
	add a,0f8h		;749d   ; ocho puntos por encima
	ld (iy-004h),a		;749f
	push ix		;74a2
	pop de			;74a4
	ld (iy+013h),e		;74a5   ; a quien siguen
	ld (iy+014h),d		;74a8   ; su byte alto
	pop iy		;74ab
	ld (iy+013h),e		;74ad   ; la pieza de abajo a la derecha
	ld (iy+014h),d		;74b0   ; su byte alto
	ld (iy-004h),a		;74b3
	ld (iy+000h),04eh		;74b6   ; altura 78
	ld a,(ix+001h)		;74ba   ; su columna
	add a,026h		;74bd   ; y el otro, 38 a la derecha
	ld (iy-003h),a		;74bf
	ld (iy+015h),00ch		;74c2   ; la altura a la que tira: 12
	ld (ix+00ch),0c0h		;74c6   ; la velocidad horizontal, fraccion
	ld (ix+00dh),0ffh		;74ca   ; velocidad horizontal: -1
sigue_altura:
	ld a,(0e000h)		;74ce   ; la altura de la nave
	add a,008h		;74d1   ; a la altura de la nave, ocho puntos mas abajo
	cp (ix+000h)		;74d3   ; su altura
	jr z,quieta_4c		;74d6
	jr c,sube_4c		;74d8
	ld a,(ix+000h)		;74da   ; su altura
	cp 098h		;74dd   ; no baja de 152
	jr nc,quieta_4c		;74df
	ld (ix+00bh),001h		;74e1   ; velocidad vertical: +1
	ld (ix+009h),001h		;74e5   ; velocidad por 1
	jr mueve_4c		;74e9
quieta_4c:
	ld (ix+00bh),000h		;74eb   ; velocidad vertical: +0
	ld (ix+009h),000h		;74ef   ; velocidad por 0
	jr mueve_4c		;74f3
sube_4c:
	ld a,(ix+000h)		;74f5   ; su altura
	cp 028h		;74f8   ; no sube de 40
	jr c,quieta_4c		;74fa
	ld (ix+00bh),0ffh		;74fc   ; velocidad vertical: -1
	ld (ix+009h),0ffh		;7500   ; velocidad por 255
mueve_4c:
	ld (ix+008h),003h		;7504   ; se mueve: arriba y abajo, a los lados
	call mueve_objeto		;7508   ; la mueve aqui mismo
	ld (ix+008h),000h		;750b   ; quieto
	jp junta_piezas		;750f
tipo_4d_pieza:		; Una pieza de la nave grande roja
	ld (ix+007h),088h		;7512   ; sus avisos
	ret			;7516
tipo_4e_proyectil:		; Gira medio circulo y acelera hacia la izquierda; los disparos no lo rompen
	bit 7,(ix+007h)		;7517   ; ¿ya preparado, y se puede chocar con el?
	jr nz,va_4e		;751b
	ld l,(ix+017h)		;751d   ; guarda de quien es
	ld h,(ix+018h)		;7520   ; el tiron horizontal
	push hl			;7523
	ld de,06f13h		;7524   ; su ficha
	call pon_ficha		;7527
	pop hl			;752a
	ld (ix+017h),l		;752b   ; el tiron vertical
	ld (ix+018h),h		;752e   ; el tiron horizontal
	ld (ix+012h),002h		;7531   ; suelta el tipo 0x02
	ld (ix+009h),003h		;7535   ; velocidad por 3
	ret			;7539
va_4e:
	dec (ix+012h)		;753a   ; el tipo que suelta
	jr nz,direccion_4e		;753d   ; dos cuadros en la primera direccion y cuatro en las demas
	ld (ix+012h),004h		;753f   ; suelta el tipo 0x04
	dec (ix+019h)		;7543   ; gira una mas
direccion_4e:
	ld a,(ix+019h)		;7546   ; su cuenta
	and 00fh		;7549   ; de las dieciseis
	ld e,a			;754b
	ld d,000h		;754c
	call velocidad_de_direccion		;754e
	ld h,(ix+00dh)		;7551   ; la velocidad horizontal
	ld l,(ix+00ch)		;7554   ; la velocidad horizontal, fraccion
	ld de,0ffc0h		;7557   ; un cuarto de punto por cuadro, a la izquierda
	add hl,de			;755a
	ld (ix+00dh),h		;755b   ; la velocidad horizontal
	ld (ix+00ch),l		;755e   ; la velocidad horizontal, fraccion
	ld l,(ix+017h)		;7561   ; el tiron vertical
	ld h,(ix+018h)		;7564   ; el tiron horizontal
	push hl			;7567   ; la nave grande
	pop iy		;7568
	ld h,(ix+00bh)		;756a   ; la velocidad vertical
	ld l,(ix+00ah)		;756d   ; la velocidad vertical, fraccion
	ld d,(iy+009h)		;7570   ; sube o baja con ella
	ld e,000h		;7573
	add hl,de			;7575
	ld (ix+00bh),h		;7576   ; la velocidad vertical
	ld (ix+00ah),l		;7579   ; la velocidad vertical, fraccion
	ret			;757c
tipo_4f_pareja:		; Pone las dos mitades de una pareja, una arriba y otra abajo
	call busca_hueco		;757d
	jr nc,pone_pareja		;7580
	ld (ix+008h),080h		;7582   ; sin sitio, no sale
	ret			;7586
pone_pareja:
	ld de,0fffch		;7587
	add hl,de			;758a
	push hl			;758b
	pop iy		;758c
	ld (iy+004h),017h		;758e   ; la de abajo
	ld (ix+004h),014h		;7592   ; la de arriba
	ld a,0f0h		;7596
	ld (ix+001h),a		;7598   ; su columna
	ld (iy+001h),a		;759b   ; su columna
	ld (ix+000h),010h		;759e   ; altura 16
	ld (iy+000h),0b0h		;75a2   ; altura 176
	ld (ix+019h),l		;75a6   ; la de arriba sabe cual es la otra
	ld (ix+01ah),h		;75a9   ; su segunda cuenta
	ret			;75ac
tipo_50_nave_grande:		; La nave grande verde: se abre en dos y vuelve a cerrarse
	call busca_hueco		;75ad   ; un hueco para cada pieza
	ret c			;75b0
	ld (hl),027h		;75b1   ; ocupada
	dec hl			;75b3
	dec hl			;75b4
	dec hl			;75b5
	dec hl			;75b6
	ld (ix+00eh),l		;75b7   ; la pieza de arriba a la izquierda
	ld (ix+00fh),h		;75ba   ; su byte alto
	call busca_hueco		;75bd
	ret c			;75c0
	ld (hl),027h		;75c1   ; ocupada
	dec hl			;75c3
	dec hl			;75c4
	dec hl			;75c5
	dec hl			;75c6
	ld (ix+010h),l		;75c7   ; la pieza de arriba a la derecha
	ld (ix+011h),h		;75ca   ; su byte alto
	call busca_hueco		;75cd
	ret c			;75d0
	ld (hl),027h		;75d1   ; ocupada
	dec hl			;75d3
	dec hl			;75d4
	dec hl			;75d5
	dec hl			;75d6
	ld (ix+013h),l		;75d7   ; la pieza de abajo a la derecha
	ld (ix+014h),h		;75da   ; su byte alto
	ld (ix+004h),051h		;75dd   ; pasa a ser del tipo 0x51
	ld (ix+001h),0efh		;75e1   ; columna 239
	ld (ix+000h),070h		;75e5   ; altura 112
	ld l,002h		;75e9   ; la nave grande 2
	call dibujos_nave_grande		;75eb
	ld (ix+002h),068h		;75ee   ; dibujo 0x68
	ld (ix+003h),00ch		;75f2   ; verde oscuro
	ld (ix+008h),003h		;75f6   ; se mueve: arriba y abajo, a los lados
	ld (ix+009h),002h		;75fa   ; velocidad por 2
	ld (ix+00dh),0fdh		;75fe   ; velocidad horizontal: -3
	ld a,052h		;7602   ; las otras tres piezas, tipo 0x52
	ld e,(ix+00eh)		;7604   ; la pieza de arriba a la izquierda
	ld d,(ix+00fh)		;7607   ; su byte alto
	push de			;760a
	pop iy		;760b
	push ix		;760d
	pop hl			;760f
	ld (iy+009h),002h		;7610   ; velocidad por 2
	ld (iy+00eh),l		;7614   ; la pieza de arriba a la izquierda
	ld (iy+00fh),h		;7617   ; su byte alto
	ld (iy+002h),060h		;761a   ; dibujo 0x60
	ld (iy+003h),00ch		;761e   ; verde oscuro
	ld (iy+004h),a		;7622   ; su tipo
	ld l,(ix+010h)		;7625   ; la pieza de arriba a la derecha
	ld h,(ix+011h)		;7628   ; su byte alto
	push hl			;762b
	pop iy		;762c
	push ix		;762e
	pop hl			;7630
	ld (iy+00eh),l		;7631   ; la pieza de arriba a la izquierda
	ld (iy+00fh),h		;7634   ; su byte alto
	ld (iy+002h),064h		;7637   ; dibujo 0x64
	ld (iy+003h),00ch		;763b   ; verde oscuro
	ld (iy+004h),a		;763f   ; su tipo
	push iy		;7642
	pop bc			;7644
	push de			;7645
	pop iy		;7646
	ld (iy+010h),c		;7648   ; la pieza de arriba a la derecha
	ld (iy+011h),b		;764b   ; su byte alto
	ld l,(ix+013h)		;764e   ; la pieza de abajo a la derecha
	ld h,(ix+014h)		;7651   ; su byte alto
	push hl			;7654
	pop iy		;7655
	push ix		;7657
	pop bc			;7659
	ld (iy+00eh),c		;765a   ; la pieza de arriba a la izquierda
	ld (iy+00fh),b		;765d   ; su byte alto
	ld (iy+002h),06ch		;7660   ; dibujo 0x6C
	ld (iy+003h),00ch		;7664   ; verde oscuro
	ld (iy+004h),a		;7668   ; su tipo
	ld (ix+01ah),00fh		;766b   ; su segunda cuenta: 15
	ld (ix+019h),020h		;766f   ; su cuenta: 32
tipo_51_cerrada:		; Cerrada; a los 32 cuadros se abre
	dec (ix+019h)		;7673   ; su cuenta
	jr nz,mueve_51		;7676
	ld (ix+019h),053h		;7678   ; abierta 83 cuadros
	call busca_hueco		;767c   ; un hueco
	jr c,se_abre		;767f
	push hl			;7681
	pop iy		;7682
	ld (iy+000h),02ch		;7684   ; una bola de frente, por debajo
	ld (iy+015h),008h		;7688   ; la altura a la que tira: 8
	ld a,(ix+001h)		;768c   ; su columna
	ld (iy-003h),a		;768f
	ld a,(ix+000h)		;7692   ; su altura
	add a,008h		;7695
	ld (iy-004h),a		;7697
	call busca_hueco		;769a   ; otro hueco
	jr c,se_abre		;769d
	push hl			;769f
	pop iy		;76a0
	ld (iy+000h),02ch		;76a2   ; y otra, por encima
	ld (iy+015h),008h		;76a6   ; la altura a la que tira: 8
	ld a,(ix+001h)		;76aa   ; su columna
	ld (iy-003h),a		;76ad
	ld a,(ix+000h)		;76b0   ; su altura
	add a,0e8h		;76b3
	ld (iy-004h),a		;76b5
se_abre:
	ld l,(ix+00eh)		;76b8   ; la pieza de arriba a la izquierda
	ld h,(ix+00fh)		;76bb   ; su byte alto
	push hl			;76be
	pop iy		;76bf
	ld (iy+004h),053h		;76c1   ; la mitad de arriba
	ld (iy+017h),004h		;76c5   ; el tiron vertical: 4
	ld (iy+018h),000h		;76c9   ; el tiron horizontal: 0
	ld (iy+019h),053h		;76cd   ; su cuenta: 83
	ld (ix+004h),054h		;76d1   ; y la de abajo
	ld (ix+017h),004h		;76d5   ; el tiron vertical: 4
	ld (ix+018h),000h		;76d9   ; el tiron horizontal: 0
	ret			;76dd
mueve_51:
	ld (ix+008h),002h		;76de   ; se mueve: a los lados
	call mueve_objeto		;76e2   ; la mueve aqui mismo
	ld (ix+008h),000h		;76e5   ; quieto
	jp junta_piezas		;76e9
tipo_52_pieza:		; Una pieza de la nave grande verde
	ld (ix+007h),088h		;76ec   ; sus avisos
	ret			;76f0
mitad_por_su_ruta:		; Cada mitad sigue su lista de direcciones, cuatro cuadros cada una
	push hl			;76f1
	dec (ix+017h)		;76f2   ; el tiron vertical
	jr nz,mismo_paso		;76f5   ; aun no cambia
	ld (ix+017h),004h		;76f7   ; el tiron vertical: 4
	inc (ix+018h)		;76fb   ; el tiron horizontal
	ld a,(ix+018h)		;76fe   ; el tiron horizontal
	cp 00ch		;7701   ; a mitad de camino
	jr nz,direccion_mitad		;7703
	ld c,008h		;7705   ; suelta una bola de frente
	call suelta_bola		;7707
mismo_paso:
	ld a,(ix+018h)		;770a   ; el tiron horizontal
direccion_mitad:
	ld e,a			;770d
	ld d,000h		;770e
	pop hl			;7710
	add hl,de			;7711
	ld e,(hl)			;7712
	call velocidad_de_direccion		;7713
	ld (ix+008h),003h		;7716   ; se mueve: arriba y abajo, a los lados
	call mueve_objeto		;771a   ; la mueve aqui mismo
	ld (ix+008h),000h		;771d   ; quieto
	ret			;7721
tipo_53_mitad_arriba:
	ld hl,07792h		;7722
	call mitad_por_su_ruta		;7725
	ld l,(ix+010h)		;7728   ; la pieza de arriba a la derecha
	ld h,(ix+011h)		;772b   ; su byte alto
	push hl			;772e
	pop iy		;772f
	ld a,(ix+000h)		;7731   ; su altura
	ld (iy+000h),a		;7734   ; su altura
	ld a,(ix+001h)		;7737   ; su columna
	add a,010h		;773a   ; su otra pieza, 16 puntos a la derecha
	ld (iy+001h),a		;773c   ; su columna
	dec (ix+019h)		;773f   ; su cuenta
	ret nz			;7742   ; los 83 cuadros
	ld (ix+019h),018h		;7743   ; su cuenta: 24
	ld (ix+004h),052h		;7747   ; pasa a ser del tipo 0x52
	ld (ix+00ch),0c0h		;774b   ; la velocidad horizontal, fraccion
	ld (ix+00dh),0ffh		;774f   ; velocidad horizontal: -1
	ld (ix+008h),000h		;7753   ; quieto
	ret			;7757
tipo_54_mitad_abajo:
	ld hl,077a8h		;7758
	call mitad_por_su_ruta		;775b
	ld l,(ix+013h)		;775e   ; la pieza de abajo a la derecha
	ld h,(ix+014h)		;7761   ; su byte alto
	push hl			;7764
	pop iy		;7765
	ld a,(ix+000h)		;7767   ; su altura
	ld (iy+000h),a		;776a   ; su altura
	ld a,(ix+001h)		;776d   ; su columna
	add a,010h		;7770   ; su otra pieza, 16 puntos a la derecha
	ld (iy+001h),a		;7772   ; su columna
	dec (ix+019h)		;7775   ; su cuenta
	jp nz,mira_nave_grande		;7778
	ld (ix+019h),018h		;777b   ; su cuenta: 24
	ld (ix+004h),051h		;777f   ; pasa a ser del tipo 0x51
	ld (ix+00ch),0c0h		;7783   ; la velocidad horizontal, fraccion
	ld (ix+00dh),0ffh		;7787   ; velocidad horizontal: -1
	ld (ix+008h),000h		;778b   ; quieto
	jp mira_nave_grande		;778f   ; mira si revienta

; ----------------------------------------------------------------------
; DATOS rutas_mitades: Las direcciones de las dos mitades, 22 cada una
;   0x7792..0x77be  (44 bytes)
DATA_rutas_mitades:
	defb 000h,000h,000h,000h,000h,00fh,00eh,00dh,00ch,00bh,00ah,009h,008h,008h,007h,007h,006h,006h,005h,005h,004h,004h	; 7792  ......................
	defb 000h,000h,000h,000h,000h,001h,002h,003h,004h,005h,006h,007h,008h,008h,009h,009h,00ah,00ah,00bh,00bh,00ch,00ch	; 77a8  ......................

; ======================================================================
; CODIGO 0x77be..0x77db  (29 bytes)
; ======================================================================


tipo_55:		; Hacia donde estaba la nave al salir, a tres puntos por cuadro; no se rompe a tiros
	bit 7,(ix+007h)		;77be   ; ¿ya preparado, y se puede chocar con el?
	ret nz			;77c2
	call altura_al_azar		;77c3   ; altura al azar
	ld (ix+000h),a		;77c6   ; su altura
	ld (ix+001h),0f0h		;77c9   ; columna 240
	ld de,077dbh		;77cd   ; su ficha
	call pon_ficha		;77d0
	call apunta_a_la_nave		;77d3   ; apunta a la nave
	ld (ix+009h),003h		;77d6   ; velocidad por 3
	ret			;77da

; ----------------------------------------------------------------------
; DATOS ficha_55: Su ficha y sus cuatro dibujos
;   0x77db..0x77f0  (21 bytes)
DATA_ficha_55:
	defb 007h	; 77db
	defb 002h	; 77dc
	defw 00000h,0fe00h	; 77dd
	defb 003h	; 77e1
	defb 003h	; 77e2
	defb 000h	; 77e3
	defb 004h	; 77e4
	defb 000h	; 77e5
	defw 077e8h	; 77e6
	defb 0a0h,002h	; 77e8
	defb 0a4h,002h	; 77ea
	defb 0a8h,002h	; 77ec
	defb 0a4h,002h	; 77ee

; ======================================================================
; CODIGO 0x77f0..0x7802  (18 bytes)
; ======================================================================


tipo_56_enfadado:		; Rojo, despues de que le den
	ld de,07802h		;77f0   ; los dibujos en rojo
	ld (ix+013h),e		;77f3   ; la lista de dibujos, byte bajo
	ld (ix+014h),d		;77f6   ; la lista de dibujos, byte alto
	dec (ix+019h)		;77f9   ; su cuenta
	ret nz			;77fc   ; 256 cuadros
	ld (ix+004h),057h		;77fd   ; pasa a ser del tipo 0x57
	ret			;7801

; ----------------------------------------------------------------------
; DATOS dibujos_56: Los cuatro dibujos en rojo
;   0x7802..0x780a  (8 bytes)
DATA_dibujos_56:
	defb 0a0h,008h	; 7802
	defb 0a4h,008h	; 7804
	defb 0a8h,008h	; 7806
	defb 0a4h,008h	; 7808

; ======================================================================
; CODIGO 0x780a..0x7866  (92 bytes)
; ======================================================================


tipo_57_se_va:		; Sigue como iba
	ret			;780a
tipo_58_encaja:		; Cada tiro lo pone rojo y lo hace apuntar otra vez a la nave
	ld (ix+004h),056h		;780b   ; pasa a ser del tipo 0x56
	ld a,(0e28dh)		;780f   ; la direccion que se esta apretando
	bit 0,(ix+01ah)		;7812   ; su segunda cuenta
	jr z,toca_el_otro		;7816   ; toca con la palanca hacia un lado
	cp 004h		;7818   ; izquierda o abajo
	jr nc,apunta_otra_vez		;781a
	inc (ix+01ah)		;781c   ; su segunda cuenta
	jr cuenta_cambios		;781f   ; un cambio mas
toca_el_otro:
	cp 005h		;7821   ; o hacia el otro: arriba o derecha
	jr c,apunta_otra_vez		;7823
	inc (ix+01ah)		;7825   ; su segunda cuenta
cuenta_cambios:
	ld a,(ix+01ah)		;7828   ; su segunda cuenta
	cp 006h		;782b   ; seis cambios de palanca, tiro a tiro
	jr nz,apunta_otra_vez		;782d   ; y deja de apuntar
	ld (ix+004h),057h		;782f   ; pasa a ser del tipo 0x57
	ret			;7833
apunta_otra_vez:
	call apunta_a_la_nave		;7834
	jr $-71		;7837   ; sigue en el 0x56
tipo_59:		; Suelta balas hacia la nave; solo se rompe con el primer dibujo
	bit 7,(ix+007h)		;7839   ; ¿ya preparado, y se puede chocar con el?
	jr nz,va_59		;783d
	call altura_al_azar		;783f   ; altura al azar
	ld (ix+000h),a		;7842   ; su altura
	ld (ix+001h),0f0h		;7845   ; columna 240
	ld (ix+019h),010h		;7849   ; su cuenta: 16
	ld de,07866h		;784d   ; su ficha
	jp pon_ficha		;7850
va_59:
	dec (ix+019h)		;7853   ; su cuenta
	ret nz			;7856   ; una bala cada 16 cuadros
	ld a,(ix+001h)		;7857   ; su columna
	cp 050h		;785a   ; hasta la columna 80
	ret c			;785c
	set 5,(ix+008h)		;785d   ; apunta: soltar algo
	ld (ix+019h),010h		;7861   ; su cuenta: 16
	ret			;7865

; ----------------------------------------------------------------------
; DATOS ficha_59: Su ficha y sus cuatro dibujos
;   0x7866..0x787b  (21 bytes)
DATA_ficha_59:
	defb 006h	; 7866
	defb 000h	; 7867
	defw 00000h,0fe00h	; 7868
	defb 008h	; 786c
	defb 008h	; 786d
	defb 000h	; 786e
	defb 004h	; 786f
	defb 00fh	; 7870
	defw 07873h	; 7871
	defb 0b0h,00ah	; 7873
	defb 0b4h,00ah	; 7875
	defb 0b8h,00ah	; 7877
	defb 0bch,00ah	; 7879

; ======================================================================
; CODIGO 0x787b..0x78c4  (73 bytes)
; ======================================================================


tipo_5a_encaja:
	ld a,(ix+002h)		;787b   ; su dibujo
	cp 0b0h		;787e   ; el primer dibujo
	jr z,revienta_59		;7880
	ld a,00ah		;7882   ; en los demas, el sonido 10 y nada mas
	call pide_sonido		;7884
	ld (ix+004h),059h		;7887   ; pasa a ser del tipo 0x59
	jr $-82		;788b   ; sigue en el 0x59
revienta_59:
	ld (ix+004h),00dh		;788d   ; pasa a ser del tipo 0x0D
	ret			;7891
tipo_5b:		; Por abajo hacia la izquierda, una bala hacia la nave cada 16 cuadros
	bit 7,(ix+007h)		;7892   ; ¿ya preparado, y se puede chocar con el?
	jr nz,va_5b		;7896
	ld (ix+000h),0b0h		;7898   ; altura 176
	ld (ix+001h),0f0h		;789c   ; columna 240
	ld (ix+002h),08ch		;78a0   ; dibujo 0x8C
	ld (ix+003h),00eh		;78a4   ; gris
	ld (ix+019h),010h		;78a8   ; su cuenta: 16
	ld de,078c4h		;78ac   ; su ficha
	call pon_ficha		;78af
	ld (ix+012h),00fh		;78b2   ; suelta el tipo 0x0F
	ret			;78b6
va_5b:
	dec (ix+019h)		;78b7   ; su cuenta
	ret nz			;78ba   ; aun no toca
	ld (ix+019h),010h		;78bb   ; su cuenta: 16
	set 5,(ix+008h)		;78bf   ; apunta: soltar algo
	ret			;78c3

; ----------------------------------------------------------------------
; DATOS ficha_5b: Su ficha
;   0x78c4..0x78ca  (6 bytes)
DATA_ficha_5b:
	defb 002h	; 78c4
	defb 000h	; 78c5
	defw 00000h,0fe00h	; 78c6

; ======================================================================
; CODIGO 0x78ca..0x79a7  (221 bytes)
; ======================================================================


tipo_5c:		; Sale por arriba o por abajo en la columna de la nave
	bit 7,(ix+007h)		;78ca   ; ¿ya preparado, y se puede chocar con el?
	jr nz,va_5c		;78ce
	ld a,(0e000h)		;78d0   ; la altura de la nave
	cp 010h		;78d3   ; la nave, arriba del todo: por abajo
	jr z,desde_abajo		;78d5
	cp 0a8h		;78d7   ; abajo del todo: por arriba
	jr z,desde_arriba		;78d9
	call azar		;78db   ; si no, al azar
	bit 3,h		;78de
	jr z,desde_abajo		;78e0
desde_arriba:
	ld (ix+000h),000h		;78e2   ; altura 0
	ld (ix+00bh),001h		;78e6   ; velocidad vertical: +1
	jr sigue_5c		;78ea
desde_abajo:
	ld (ix+000h),0bfh		;78ec   ; altura 191
	ld (ix+00bh),0ffh		;78f0   ; velocidad vertical: -1
sigue_5c:
	ld (ix+002h),084h		;78f4   ; dibujo 0x84
	ld (ix+003h),00dh		;78f8   ; magenta
	ld (ix+008h),001h		;78fc   ; se mueve: arriba y abajo
	ld a,(0e001h)		;7900   ; la columna de la nave
	ld (ix+001h),a		;7903   ; su columna
	set 7,(ix+007h)		;7906   ; apunta: ya preparado, y se puede chocar con el
	ret			;790a
va_5c:
	ld a,(ix+003h)		;790b   ; su color
	xor 00ch		;790e   ; parpadea entre magenta y negro
	ld (ix+003h),a		;7910   ; su color
	ret			;7913
tipo_5d:		; Entra por la izquierda, por detras
	bit 7,(ix+007h)		;7914   ; ¿ya preparado, y se puede chocar con el?
	jr nz,va_5d		;7918
	call altura_al_azar		;791a   ; altura al azar
	cp 068h		;791d   ; hacia el centro
	jr c,abajo_5d		;791f
	ld (ix+00bh),0ffh		;7921   ; velocidad vertical: -1
	jr sigue_5d		;7925
abajo_5d:
	ld (ix+00bh),001h		;7927   ; velocidad vertical: +1
sigue_5d:
	ld (ix+000h),a		;792b   ; su altura
	ld (ix+001h),000h		;792e   ; columna 0
	ld (ix+00dh),001h		;7932   ; velocidad horizontal: +1
	ld (ix+008h),002h		;7936   ; se mueve: a los lados
	ld (ix+003h),00ch		;793a   ; verde oscuro
	ld (ix+002h),090h		;793e   ; dibujo 0x90
	ld (ix+019h),040h		;7942   ; su cuenta: 64
	set 7,(ix+007h)		;7946   ; apunta: ya preparado, y se puede chocar con el
	ret			;794a
va_5d:
	dec (ix+019h)		;794b   ; su cuenta
	ret nz			;794e   ; aun no toca
	ld (ix+004h),05eh		;794f   ; pasa a ser del tipo 0x5E
	ld (ix+012h),00fh		;7953   ; suelta el tipo 0x0F
	ld (ix+019h),050h		;7957   ; su cuenta: 80
	ld (ix+008h),003h		;795b   ; se mueve: arriba y abajo, a los lados
	ret			;795f
tipo_5e:		; Un tramo en diagonal, con una bala cada 16 cuadros
	ld a,(ix+019h)		;7960   ; su cuenta
	and 00fh		;7963   ; cada 16
	jr nz,cuenta_5e		;7965
	set 5,(ix+008h)		;7967   ; apunta: soltar algo
cuenta_5e:
	dec (ix+019h)		;796b   ; su cuenta
	ret nz			;796e   ; 80 cuadros
	ld (ix+004h),05dh		;796f   ; pasa a ser del tipo 0x5D
	ld (ix+008h),002h		;7973   ; se mueve: a los lados
	ret			;7977
tipo_5f:		; Persigue a la nave con inercia
	bit 7,(ix+007h)		;7978   ; ¿ya preparado, y se puede chocar con el?
	jr nz,va_5f		;797c
	call altura_al_azar		;797e   ; altura al azar
	ld (ix+000h),a		;7981   ; su altura
	ld (ix+001h),0f0h		;7984   ; columna 240
sigue_5f:		; Tambien desde el tipo 0x7E
	ld (ix+002h),098h		;7988   ; dibujo 0x98
	ld (ix+003h),00bh		;798c   ; amarillo claro
	ld de,079a7h		;7990   ; su ficha
	jp pon_ficha		;7993
va_5f:
	ld a,(0e000h)		;7996   ; tira de el hacia la altura de la nave
	ld (ix+015h),a		;7999   ; la altura a la que tira
	ld a,(0e001h)		;799c   ; y hacia su columna
	ld (ix+016h),a		;799f   ; la columna a la que tira
	dec (ix+019h)		;79a2   ; su cuenta
	ret nz			;79a5
	ret			;79a6

; ----------------------------------------------------------------------
; DATOS ficha_5f: Su ficha: los tirones
;   0x79a7..0x79b8  (17 bytes)
DATA_ficha_5f:
	defb 04bh	; 79a7
	defb 001h	; 79a8
	defw 00010h,00010h	; 79a9
	defb 003h	; 79ad
	defb 003h	; 79ae
	defb 000h	; 79af
	defb 005h	; 79b0
	defb 000h	; 79b1
	defw 0662dh	; 79b2  -> DATA_dibujos_explosion
	defb 000h	; 79b4
	defb 000h	; 79b5
	defb 010h	; 79b6
	defb 010h	; 79b7

; ======================================================================
; CODIGO 0x79b8..0x7b72  (442 bytes)
; ======================================================================


tipo_60:		; Dos sprites, uno encima de otro; se acerca, se para y lanza una bola
	bit 7,(ix+007h)		;79b8   ; ¿ya preparado, y se puede chocar con el?
	jr nz,va_60		;79bc
	call busca_hueco		;79be   ; el de abajo
	ret c			;79c1   ; sin sitio, no sale
	ld (ix+008h),003h		;79c2   ; se mueve: arriba y abajo, a los lados
	ld (ix+009h),002h		;79c6   ; velocidad por 2
	ld (ix+012h),062h		;79ca   ; suelta el tipo 0x62
	ld (ix+013h),l		;79ce   ; la lista de dibujos, byte bajo
	ld (ix+014h),h		;79d1   ; la lista de dibujos, byte alto
	ld (hl),063h		;79d4   ; el de abajo, tipo 0x63
	push hl			;79d6
	pop iy		;79d7
	ld (ix+001h),0f0h		;79d9   ; columna 240
	call altura_al_azar		;79dd   ; altura al azar
	ld (ix+000h),a		;79e0   ; su altura
	ld (ix+002h),0e8h		;79e3   ; dibujo 0xE8
	ld (ix+003h),00dh		;79e7   ; magenta
	ld (ix+01ah),020h		;79eb   ; su segunda cuenta: 32
	ld (ix+019h),003h		;79ef   ; su cuenta: 3
	ld (iy-002h),0ech		;79f3
	ld (iy-001h),00dh		;79f7
	set 7,(ix+007h)		;79fb   ; apunta: ya preparado, y se puede chocar con el
	call apunta_a_la_nave		;79ff   ; apunta a la nave
	jr mueve_60		;7a02
va_60:
	ld l,(ix+013h)		;7a04   ; la lista de dibujos, byte bajo
	ld h,(ix+014h)		;7a07   ; la lista de dibujos, byte alto
	push hl			;7a0a
	pop iy		;7a0b
	dec (ix+01ah)		;7a0d   ; su segunda cuenta
	jr nz,mueve_60		;7a10   ; aun camina
	ld (ix+004h),061h		;7a12   ; pasa a ser del tipo 0x61
	ld (ix+01ah),00ah		;7a16   ; su segunda cuenta: 10
	ld (ix+008h),000h		;7a1a   ; quieto
	ld (ix+002h),0f0h		;7a1e   ; dibujo 0xF0
	ld (iy-002h),0f4h		;7a22
	jr junta_60		;7a26
mueve_60:
	ld (ix+008h),003h		;7a28   ; se mueve: arriba y abajo, a los lados
	call mueve_objeto		;7a2c   ; lo mueve aqui mismo
junta_60:		; El de abajo, 16 puntos por debajo
	ld a,(ix+004h)		;7a2f   ; su tipo
	or a			;7a32
	ret z			;7a33   ; se ha borrado
	ld l,(ix+013h)		;7a34   ; la lista de dibujos, byte bajo
	ld h,(ix+014h)		;7a37   ; la lista de dibujos, byte alto
	push hl			;7a3a
	pop iy		;7a3b
	ld a,(ix+000h)		;7a3d   ; su altura
	add a,010h		;7a40
	ld (iy-004h),a		;7a42
	ld a,(ix+001h)		;7a45   ; su columna
	ld (iy-003h),a		;7a48
	ld (ix+008h),000h		;7a4b   ; quieto
	ld (iy+016h),004h		;7a4f   ; la columna a la que tira: 4
	ret			;7a53
tipo_61_se_para:
	ld l,(ix+013h)		;7a54   ; la lista de dibujos, byte bajo
	ld h,(ix+014h)		;7a57   ; la lista de dibujos, byte alto
	push hl			;7a5a
	pop iy		;7a5b
	ld (iy+016h),004h		;7a5d   ; la columna a la que tira: 4
	dec (ix+01ah)		;7a61   ; su segunda cuenta
	ret nz			;7a64   ; diez cuadros
	ld (ix+004h),064h		;7a65   ; pasa a ser del tipo 0x64
	ld de,00000h		;7a69   ; direccion 0, a la derecha
	call velocidad_de_direccion		;7a6c
	ld (ix+008h),022h		;7a6f   ; se mueve: a los lados, soltar algo
	ld (ix+01ah),00ah		;7a73   ; su segunda cuenta: 10
	ld (ix+002h),0f8h		;7a77   ; dibujo 0xF8
	ld (iy-002h),0fch		;7a7b
	jr mueve_64		;7a7f
tipo_62_bola:		; La bola: tres puntos por cuadro a la izquierda
	bit 7,(ix+007h)		;7a81   ; ¿ya preparado, y se puede chocar con el?
	ret nz			;7a85
	ld (ix+00dh),0fdh		;7a86   ; velocidad horizontal: -3
	ld (ix+008h),002h		;7a8a   ; se mueve: a los lados
	ld (ix+002h),09ch		;7a8e   ; dibujo 0x9C
	ld (ix+003h),009h		;7a92   ; rojo claro
	set 7,(ix+007h)		;7a96   ; apunta: ya preparado, y se puede chocar con el
	ret			;7a9a
tipo_63_parte_de_abajo:		; Se borra sola si la de arriba deja de renovarle la cuenta
	set 7,(ix+007h)		;7a9b   ; apunta: ya preparado, y se puede chocar con el
	dec (ix+01ah)		;7a9f   ; su segunda cuenta
	ret nz			;7aa2
	ld (ix+008h),080h		;7aa3   ; a borrar
	ret			;7aa7
tipo_64_lanza:
	ld l,(ix+013h)		;7aa8   ; la lista de dibujos, byte bajo
	ld h,(ix+014h)		;7aab   ; la lista de dibujos, byte alto
	push hl			;7aae
	pop iy		;7aaf
	dec (ix+01ah)		;7ab1   ; su segunda cuenta
	jr nz,retrocede		;7ab4   ; aun retrocede
	ld (ix+002h),0e8h		;7ab6   ; dibujo 0xE8
	ld (iy-002h),0ech		;7aba
	ld (ix+004h),060h		;7abe   ; pasa a ser del tipo 0x60
	call azar		;7ac2   ; y vuelve a caminar un rato al azar
	and 01fh		;7ac5
	add a,008h		;7ac7   ; de ocho en adelante
	ld (ix+01ah),a		;7ac9   ; su segunda cuenta
	call apunta_a_la_nave		;7acc   ; apunta a la nave
	jp mueve_60		;7acf
retrocede:
	ld (ix+008h),002h		;7ad2   ; se mueve: a los lados
mueve_64:
	call mueve_objeto		;7ad6   ; lo mueve aqui mismo
	ld a,(ix+004h)		;7ad9   ; su tipo
	or a			;7adc
	ret z			;7add   ; se ha borrado
	ld l,(ix+013h)		;7ade   ; la lista de dibujos, byte bajo
	ld h,(ix+014h)		;7ae1   ; la lista de dibujos, byte alto
	push hl			;7ae4
	pop iy		;7ae5
	ld a,(ix+000h)		;7ae7   ; su altura
	add a,010h		;7aea
	ld (iy-004h),a		;7aec
	ld a,(ix+001h)		;7aef   ; su columna
	add a,0fch		;7af2   ; el de abajo, cuatro puntos mas a la izquierda
	ld (iy-003h),a		;7af4
	ld (ix+008h),000h		;7af7   ; quieto
	ld (iy+016h),004h		;7afb   ; la columna a la que tira: 4
	ret			;7aff
tipo_65_nave_se_va:		; Fase hecha: la nave vuelve a su sitio de salida
	ld a,(ix+001h)		;7b00   ; su columna
	cp 013h		;7b03   ; entre las columnas 14 y 18
	jr nc,va_a_salida		;7b05
	cp 00eh		;7b07
	jr nc,llega_a_salida		;7b09
va_a_salida:
	ld a,003h		;7b0b
	ld (ix+009h),003h		;7b0d   ; velocidad por 3
	ld a,010h		;7b11   ; a la columna 16
	ld (0e28ah),a		;7b13   ; la columna a la que se apunta
	ld a,060h		;7b16   ; y a la altura 96
	ld (0e289h),a		;7b18   ; la altura a la que se apunta
	call apunta_a		;7b1b   ; a tres puntos por cuadro
	jr tipo_66_nave_acelera		;7b1e
llega_a_salida:
	ld (ix+004h),066h		;7b20   ; pasa a ser del tipo 0x66
	ld hl,0ad91h		;7b24   ; los dibujos de la llama
	ld de,01b00h		;7b27   ; en los 0x60 y 0x64
	ld bc,00040h		;7b2a   ; 64 bytes
	call 0005ch		;7b2d   ; BIOS LDIRVM - Block transfers to VRAM from memory
	ld (ix+00ch),a		;7b30   ; A sale a cero de la copia
	ld (ix+00ah),a		;7b33   ; la velocidad vertical, fraccion
	ld (ix+00bh),a		;7b36   ; la velocidad vertical
	ld (ix+00dh),003h		;7b39   ; velocidad horizontal: +3
	ld a,067h		;7b3d   ; la llama, tipo 0x67
	ld (0e090h),a		;7b3f   ; el tipo del segundo hueco de los enemigos
	xor a			;7b42
	ld (0e093h),a		;7b43
	ld (0e074h),a		;7b46   ; el tipo del primer hueco de los enemigos
	ld a,001h		;7b49   ; sin choques
	ld (0e2b9h),a		;7b4b   ; con otra cosa que cero no hay choques
tipo_66_nave_acelera:
	ld (ix+008h),003h		;7b4e   ; se mueve: arriba y abajo, a los lados
	call mueve_objeto		;7b52   ; la mueve aqui mismo
	ld (ix+008h),004h		;7b55   ; se mueve: animarlo
	jp punta_nave		;7b59   ; y su punta
tipo_67_llama:		; La llama que empuja a la nave
	bit 7,(ix+007h)		;7b5c   ; ¿ya preparado, y se puede chocar con el?
	jr nz,$+35		;7b60   ; ya va
	ld a,(0e000h)		;7b62   ; la altura de la nave
	ld (ix+000h),a		;7b65   ; su altura
	ld (ix+001h),000h		;7b68   ; columna 0
	ld de,07b72h		;7b6c   ; su ficha
	jp pon_ficha		;7b6f

; ----------------------------------------------------------------------
; DATOS ficha_67: Su ficha y sus dos dibujos
;   0x7b72..0x7b83  (17 bytes)
DATA_ficha_67:
	defb 006h	; 7b72
	defb 000h	; 7b73
	defw 00000h,00300h	; 7b74
	defb 004h	; 7b78
	defb 004h	; 7b79
	defb 000h	; 7b7a
	defb 002h	; 7b7b
	defb 000h	; 7b7c
	defw 07b7fh	; 7b7d
	defb 060h,006h	; 7b7f
	defb 064h,008h	; 7b81

; ======================================================================
; CODIGO 0x7b83..0x7bd9  (86 bytes)
; ======================================================================


va_67:
	ld a,(ix+001h)		;7b83   ; su columna
	cp 0edh		;7b86   ; hasta la columna 237
	ret c			;7b88
	ld hl,0e2d0h		;7b89   ; lo que ha pasado: 0, muerto; 1, fin; 2, acabada la lista; 3, fuera la musica; 4, fase hecha; 5, contada la barrera
	set 4,(hl)		;7b8c   ; fase hecha: lo mira el bucle
	xor a			;7b8e
	ld (0e2c4h),a		;7b8f   ; con otra cosa que cero, ni fondo ni oleadas
	ld a,(0e2c0h)		;7b92   ; las dos ultimas cifras de los puntos
	ld (0e2c3h),a		;7b95   ; deciden cual de las dos cajas vale (0x8494)
	and 00fh		;7b98   ; y la ultima
	ld (0e2d1h),a		;7b9a   ; que arma da la vida escondida en la fase siguiente
	ret			;7b9d
tipo_68:		; Va a saltos por el suelo
	bit 7,(ix+007h)		;7b9e   ; ¿ya preparado, y se puede chocar con el?
	jr nz,va_68		;7ba2
	ld (ix+002h),0e4h		;7ba4   ; dibujo 0xE4
	ld (ix+003h),00ch		;7ba8   ; verde oscuro
	ld (ix+000h),0b0h		;7bac   ; altura 176
	ld (ix+001h),0f0h		;7bb0   ; columna 240
	ld de,07bd9h		;7bb4   ; su ficha
	jp pon_ficha		;7bb7
va_68:
	bit 7,(ix+00bh)		;7bba   ; la velocidad vertical
	jr nz,sube_68		;7bbe   ; subiendo o bajando
	ld (ix+002h),0e0h		;7bc0   ; dibujo 0xE0
	jr mira_suelo		;7bc4
sube_68:
	ld (ix+002h),0e4h		;7bc6   ; dibujo 0xE4
mira_suelo:
	ld a,(ix+000h)		;7bca   ; su altura
	cp 0b0h		;7bcd   ; el suelo
	ret nz			;7bcf
	ld (ix+00ah),000h		;7bd0   ; otro salto
	ld (ix+00bh),0fch		;7bd4   ; velocidad vertical: -4
	ret			;7bd8

; ----------------------------------------------------------------------
; DATOS ficha_68: Su ficha
;   0x7bd9..0x7be9  (16 bytes)
DATA_ficha_68:
	defb 00bh	; 7bd9
	defb 002h	; 7bda
	defw 0fc00h,0ff00h	; 7bdb
	defb 003h	; 7bdf
	defb 003h	; 7be0
	defb 000h	; 7be1
	defb 005h	; 7be2
	defb 000h	; 7be3
	defw 0662dh	; 7be4  -> DATA_dibujos_explosion
	defb 0b0h	; 7be6
	defb 000h	; 7be7
	defb 010h	; 7be8

; ======================================================================
; CODIGO 0x7be9..0x7c1f  (54 bytes)
; ======================================================================


tipo_69:		; Da una vuelta grande soltando balas
	bit 7,(ix+007h)		;7be9   ; ¿ya preparado, y se puede chocar con el?
	jr nz,va_69		;7bed
	ld (ix+000h),070h		;7bef   ; altura 112
	ld (ix+001h),0f0h		;7bf3   ; columna 240
	ld (ix+019h),00eh		;7bf7   ; su cuenta: 14
	ld de,07c1fh		;7bfb   ; su ficha
	jp pon_ficha		;7bfe
va_69:
	dec (ix+019h)		;7c01   ; su cuenta
	ret nz			;7c04   ; catorce cuadros por direccion
	set 5,(ix+008h)		;7c05   ; apunta: soltar algo
	ld (ix+019h),00eh		;7c09   ; su cuenta: 14
	ld l,(ix+01ah)		;7c0d   ; su segunda cuenta
	inc (ix+01ah)		;7c10   ; su segunda cuenta
	ld h,000h		;7c13   ; la lista de direcciones
	ld de,07c30h		;7c15
	add hl,de			;7c18
	ld e,(hl)			;7c19
	ld d,000h		;7c1a
	jp velocidad_de_direccion		;7c1c

; ----------------------------------------------------------------------
; DATOS ficha_69: Su ficha y sus dos dibujos
;   0x7c1f..0x7c30  (17 bytes)
DATA_ficha_69:
	defb 007h	; 7c1f
	defb 002h	; 7c20
	defw 00000h,00000h	; 7c21
	defb 004h	; 7c25
	defb 004h	; 7c26
	defb 000h	; 7c27
	defb 002h	; 7c28
	defb 00fh	; 7c29
	defw 07c2ch	; 7c2a
	defb 0c8h,00fh	; 7c2c
	defb 0dch,00ah	; 7c2e

; ----------------------------------------------------------------------
; DATOS ruta_69: Sus 27 direcciones
;   0x7c30..0x7c4b  (27 bytes)
DATA_ruta_69:
	defb 008h,008h,008h,00ch,00bh,00ah,009h,008h,007h,006h,005h,004h,003h,002h,001h,000h	; 7c30  ................
	defb 00fh,00eh,00dh,00ch,000h,000h,000h,000h,000h,000h,000h	; 7c40  ...........

; ======================================================================
; CODIGO 0x7c4b..0x7cda  (143 bytes)
; ======================================================================


tipo_6a:		; Aparece en medio de la pantalla en tres pasos
	bit 2,(ix+007h)		;7c4b   ; ¿ya empezado?
	jr nz,va_6a		;7c4f
	ld (ix+019h),020h		;7c51   ; su cuenta: 32
	call altura_al_azar		;7c55   ; altura al azar
	ld (ix+000h),a		;7c58   ; su altura
	ld a,l			;7c5b
	set 7,a		;7c5c   ; la mitad de la derecha
	add a,0f0h		;7c5e
	ld (ix+001h),a		;7c60   ; su columna
	ld (ix+002h),0d0h		;7c63   ; dibujo 0xD0
	ld (ix+003h),004h		;7c67   ; azul
	ld (ix+008h),003h		;7c6b   ; se mueve: arriba y abajo, a los lados
	ld (ix+009h),001h		;7c6f   ; velocidad por 1
	set 2,(ix+007h)		;7c73   ; apunta: ya empezado
	jp apunta_a_la_nave		;7c77   ; apunta a la nave
va_6a:
	dec (ix+019h)		;7c7a   ; su cuenta
	jr z,aparece_del_todo		;7c7d
	ld a,(ix+019h)		;7c7f   ; su cuenta
	cp 010h		;7c82   ; a los 16 cuadros
	ret nz			;7c84
	ld (ix+002h),0d4h		;7c85   ; dibujo 0xD4
	ld (ix+003h),007h		;7c89   ; celeste
	ret			;7c8d
aparece_del_todo:
	ld (ix+002h),0d8h		;7c8e   ; dibujo 0xD8
	ld (ix+003h),00fh		;7c92   ; blanco
	set 7,(ix+007h)		;7c96   ; y ahora ya se puede chocar con el
	ret			;7c9a
tipo_6b:		; Entra por una esquina, va hacia dentro y se vuelve, soltando bolas
	bit 7,(ix+007h)		;7c9b   ; ¿ya preparado, y se puede chocar con el?
	jr nz,va_6b		;7c9f
	ld de,07cdah		;7ca1   ; su ficha
	call pon_ficha		;7ca4
	ld (ix+002h),094h		;7ca7   ; dibujo 0x94
	ld (ix+003h),00bh		;7cab   ; amarillo claro
	call azar		;7caf   ; por arriba o por abajo, al azar
	bit 4,h		;7cb2
	jr z,por_abajo_6b		;7cb4
	ld (ix+000h),010h		;7cb6   ; altura 16
	jr sigue_6b		;7cba
por_abajo_6b:
	ld (ix+000h),0b0h		;7cbc   ; altura 176
	ld (ix+00bh),0feh		;7cc0   ; velocidad vertical: -2
sigue_6b:
	ld (ix+001h),0f0h		;7cc4   ; columna 240
	ld (ix+019h),010h		;7cc8   ; su cuenta: 16
	ret			;7ccc
va_6b:
	dec (ix+019h)		;7ccd   ; su cuenta
	ret nz			;7cd0   ; una bola cada 16 cuadros
	ld (ix+019h),010h		;7cd1   ; su cuenta: 16
	set 5,(ix+008h)		;7cd5   ; apunta: soltar algo
	ret			;7cd9

; ----------------------------------------------------------------------
; DATOS ficha_6b: Su ficha: el tiron es hacia la derecha
;   0x7cda..0x7ceb  (17 bytes)
DATA_ficha_6b:
	defb 043h	; 7cda
	defb 001h	; 7cdb
	defw 00200h,0fd00h	; 7cdc
	defb 003h	; 7ce0
	defb 003h	; 7ce1
	defb 000h	; 7ce2
	defb 005h	; 7ce3
	defb 062h	; 7ce4
	defw 0662dh	; 7ce5  -> DATA_dibujos_explosion
	defb 000h	; 7ce7
	defb 0f0h	; 7ce8
	defb 000h	; 7ce9
	defb 010h	; 7cea

; ======================================================================
; CODIGO 0x7ceb..0x7ffe  (787 bytes)
; ======================================================================


tipo_6c:		; Se parte en cuatro
	bit 7,(ix+007h)		;7ceb   ; ¿ya preparado, y se puede chocar con el?
	jr nz,va_6c		;7cef
	call tres_piezas		;7cf1   ; las otras tres piezas
	ret c			;7cf4   ; sin sitio, no sale
	ld (ix+002h),0c0h		;7cf5   ; dibujo 0xC0
	ld (ix+003h),007h		;7cf9   ; celeste
	ld (ix+008h),003h		;7cfd   ; se mueve: arriba y abajo, a los lados
	call altura_al_azar		;7d01   ; altura al azar
	ld (ix+000h),a		;7d04   ; su altura
	ld (ix+001h),0f0h		;7d07   ; columna 240
	ld (ix+009h),002h		;7d0b   ; velocidad por 2
	call apunta_a_la_nave		;7d0f   ; apunta a la nave
	ld (ix+019h),040h		;7d12   ; su cuenta: 64
	ld l,(ix+00eh)		;7d16   ; la pieza de arriba a la izquierda
	ld h,(ix+00fh)		;7d19   ; su byte alto
	xor a			;7d1c
	ld (hl),a			;7d1d
	inc hl			;7d1e
	ld (hl),a			;7d1f
	inc hl			;7d20
	inc hl			;7d21
	inc hl			;7d22
	ld (hl),06dh		;7d23   ; las piezas esperan, tipo 0x6D
	ld l,(ix+010h)		;7d25   ; la pieza de arriba a la derecha
	ld h,(ix+011h)		;7d28   ; su byte alto
	ld (hl),a			;7d2b
	inc hl			;7d2c
	ld (hl),a			;7d2d
	inc hl			;7d2e
	inc hl			;7d2f
	inc hl			;7d30
	ld (hl),06dh		;7d31
	ld l,(ix+013h)		;7d33   ; la pieza de abajo a la derecha
	ld h,(ix+014h)		;7d36   ; su byte alto
	ld (hl),a			;7d39
	inc hl			;7d3a
	ld (hl),a			;7d3b
	inc hl			;7d3c
	inc hl			;7d3d
	inc hl			;7d3e
	ld (hl),06dh		;7d3f
	set 7,(ix+007h)		;7d41   ; apunta: ya preparado, y se puede chocar con el
	ret			;7d45
va_6c:
	dec (ix+019h)		;7d46   ; su cuenta
	ret nz			;7d49   ; 64 cuadros entero
	ld (ix+002h),0c4h		;7d4a   ; dibujo 0xC4
	ld (ix+008h),002h		;7d4e   ; se mueve: a los lados
	ld (ix+00dh),0feh		;7d52   ; velocidad horizontal: -2
	ld (ix+019h),014h		;7d56   ; su cuenta: 20
	ld (ix+004h),06fh		;7d5a   ; pasa a ser del tipo 0x6F
	ld (ix+012h),00fh		;7d5e   ; suelta el tipo 0x0F
	ld e,(ix+000h)		;7d62   ; su altura
	ld d,(ix+001h)		;7d65   ; su columna
	ld l,(ix+00eh)		;7d68   ; la que va a la derecha
	ld h,(ix+00fh)		;7d6b   ; su byte alto
	push hl			;7d6e
	pop iy		;7d6f
	set 7,(iy+007h)		;7d71   ; apunta: ya preparado, y se puede chocar con el
	ld (iy+002h),0c4h		;7d75   ; dibujo 0xC4
	ld (iy+003h),007h		;7d79   ; celeste
	ld (iy+008h),002h		;7d7d   ; se mueve: a los lados
	ld (iy+00dh),002h		;7d81   ; velocidad horizontal: +2
	ld (iy+019h),014h		;7d85   ; su cuenta: 20
	ld (iy+004h),06fh		;7d89   ; pasa a ser del tipo 0x6F
	ld (iy+012h),00fh		;7d8d   ; suelta el tipo 0x0F
	ld (iy+000h),e		;7d91   ; su altura
	ld (iy+001h),d		;7d94   ; su columna
	ld l,(ix+010h)		;7d97   ; la que va abajo
	ld h,(ix+011h)		;7d9a   ; su byte alto
	push hl			;7d9d
	pop iy		;7d9e
	set 7,(iy+007h)		;7da0   ; apunta: ya preparado, y se puede chocar con el
	ld (iy+002h),0c4h		;7da4   ; dibujo 0xC4
	ld (iy+003h),007h		;7da8   ; celeste
	ld (iy+008h),001h		;7dac   ; se mueve: arriba y abajo
	ld (iy+00bh),002h		;7db0   ; velocidad vertical: +2
	ld (iy+019h),014h		;7db4   ; su cuenta: 20
	ld (iy+004h),06fh		;7db8   ; pasa a ser del tipo 0x6F
	ld (iy+012h),00fh		;7dbc   ; suelta el tipo 0x0F
	ld (iy+000h),e		;7dc0   ; su altura
	ld (iy+001h),d		;7dc3   ; su columna
	ld l,(ix+013h)		;7dc6   ; y la que va arriba
	ld h,(ix+014h)		;7dc9   ; su byte alto
	push hl			;7dcc
	pop iy		;7dcd
	set 7,(iy+007h)		;7dcf   ; apunta: ya preparado, y se puede chocar con el
	ld (iy+002h),0c4h		;7dd3   ; dibujo 0xC4
	ld (iy+003h),007h		;7dd7   ; celeste
	ld (iy+008h),001h		;7ddb   ; se mueve: arriba y abajo
	ld (iy+00bh),0feh		;7ddf   ; velocidad vertical: -2
	ld (iy+019h),014h		;7de3   ; su cuenta: 20
	ld (iy+004h),06fh		;7de7   ; pasa a ser del tipo 0x6F
	ld (iy+012h),00fh		;7deb   ; suelta el tipo 0x0F
	ld (iy+000h),e		;7def   ; su altura
	ld (iy+001h),d		;7df2   ; su columna
tipo_6d_espera:
	ret			;7df5
tipo_6e_entero_cae:		; Si le dan antes de partirse, caen las cuatro
	ld (ix+004h),00dh		;7df6   ; pasa a ser del tipo 0x0D
	ld l,(ix+00eh)		;7dfa   ; la pieza de arriba a la izquierda
	ld h,(ix+00fh)		;7dfd   ; su byte alto
	push hl			;7e00
	pop iy		;7e01
	ld (iy+008h),080h		;7e03   ; a borrar
	ld l,(ix+010h)		;7e07   ; la pieza de arriba a la derecha
	ld h,(ix+011h)		;7e0a   ; su byte alto
	push hl			;7e0d
	pop iy		;7e0e
	ld (iy+008h),080h		;7e10   ; a borrar
	ld l,(ix+013h)		;7e14   ; la pieza de abajo a la derecha
	ld h,(ix+014h)		;7e17   ; su byte alto
	push hl			;7e1a
	pop iy		;7e1b
	ld (iy+008h),080h		;7e1d   ; a borrar
	jp tipo_0d_revienta		;7e21
tipo_6f_trozo:		; Un trozo: a los 20 cuadros suelta una bala
	dec (ix+019h)		;7e24   ; su cuenta
	ret nz			;7e27   ; aun no toca
	set 5,(ix+008h)		;7e28   ; apunta: soltar algo
	ret			;7e2c
tipo_70:		; La pareja ya cerrada, a la altura de la nave
	bit 7,(ix+007h)		;7e2d   ; ¿ya preparado, y se puede chocar con el?
	ret nz			;7e31
	ld (ix+00dh),0fdh		;7e32   ; velocidad horizontal: -3
	ld (ix+002h),0fch		;7e36   ; dibujo 0xFC
	ld (ix+003h),00ch		;7e3a   ; verde oscuro
	ld a,(0e000h)		;7e3e   ; la altura de la nave
	ld (ix+000h),a		;7e41   ; su altura
	ld (ix+001h),0f0h		;7e44   ; columna 240
	set 7,(ix+007h)		;7e48   ; apunta: ya preparado, y se puede chocar con el
	ld (ix+008h),002h		;7e4c   ; se mueve: a los lados
	ret			;7e50
tipo_71_columna:		; Siete del tipo 0x55 en columna
	call busca_hueco		;7e51   ; un hueco para cada uno
	jr c,el_mismo		;7e54   ; ya no cabe nadie mas
	ld a,018h		;7e56   ; y sus alturas, de 24 en 24
	call pon_uno_55		;7e58
	call busca_hueco		;7e5b
	jr c,el_mismo		;7e5e
	ld a,030h		;7e60
	call pon_uno_55		;7e62
	call busca_hueco		;7e65
	jr c,el_mismo		;7e68
	ld a,048h		;7e6a
	call pon_uno_55		;7e6c
	call busca_hueco		;7e6f
	jr c,el_mismo		;7e72
	ld a,060h		;7e74
	call pon_uno_55		;7e76
	call busca_hueco		;7e79
	jr c,el_mismo		;7e7c
	ld a,078h		;7e7e
	call pon_uno_55		;7e80
	call busca_hueco		;7e83
	jr c,el_mismo		;7e86
	ld a,090h		;7e88
	call pon_uno_55		;7e8a
el_mismo:		; El propio, el ultimo
	push ix		;7e8d
	pop hl			;7e8f   ; al campo del tipo
	inc hl			;7e90
	inc hl			;7e91
	inc hl			;7e92
	inc hl			;7e93
	ld a,0a8h		;7e94
pon_uno_55:
	push hl			;7e96
	pop iy		;7e97
	ld (iy+000h),055h		;7e99   ; altura 85
	set 7,(iy+003h)		;7e9d   ; su color
	ld (iy-004h),a		;7ea1
	ld (iy-003h),0f0h		;7ea4
	ld (iy+004h),007h		;7ea8   ; pasa a ser del tipo 0x07
	ld a,003h		;7eac
	ld (iy+005h),a		;7eae   ; la fraccion de la altura
	ld (iy+009h),0feh		;7eb1   ; velocidad por 254
	ld (iy+00ah),a		;7eb5   ; la velocidad vertical, fraccion
	ld (iy+00bh),a		;7eb8   ; la velocidad vertical
	ld (iy+00dh),004h		;7ebb   ; velocidad horizontal: +4
	ld de,077e8h		;7ebf   ; sus dibujos, los de la ficha 0x77DB
	ld (iy+00fh),e		;7ec2   ; los cuadros por dibujo
	ld (iy+010h),d		;7ec5   ; el paso de la animacion
	ret			;7ec8

; ----------------------------------------------------------------------
; ===== LOS FUERTES =====
; ----------------------------------------------------------------------
tipo_72_casco:		; El casco del fuerte entra por la derecha
	ld hl,0e2e4h		;7ec9   ; la espera antes del fuerte
	ld a,(hl)			;7ecc
	or a			;7ecd   ; ya puede entrar
	jr z,casco_entra		;7ece
	dec (hl)			;7ed0
	cp 05ah		;7ed1   ; cuando faltan 90 cuadros
	jp z,borra_campo		;7ed3   ; borra el campo
	ret			;7ed6
casco_entra:
	bit 2,(ix+007h)		;7ed7   ; ¿ya empezado?
	jr nz,pinta_casco		;7edb
	xor a			;7edd
	ld (ix+000h),a		;7ede   ; su altura
	ld (ix+001h),a		;7ee1   ; su columna
	set 2,(ix+007h)		;7ee4   ; apunta: ya empezado
	ld (ix+01ah),004h		;7ee8   ; su segunda cuenta: 4
	ld a,(0e2d4h)		;7eec   ; la fase, desde cero
	cp 01fh		;7eef   ; en la fase 32
	jr z,ultimo_fuerte		;7ef1
	ld bc,00000h		;7ef3   ; en las demas, el acoso empieza a los 1.536 cuadros
	jr pon_reloj_fuerte		;7ef6
ultimo_fuerte:
	ld bc,005ffh		;7ef8   ; en la ultima, desde el primero
pon_reloj_fuerte:
	ld (0e2e1h),bc		;7efb   ; la cuenta larga
	ret			;7eff
acoso:		; Pasado un rato, salen enemigos del tipo 0x7F
	ld bc,(0e2e1h)		;7f00   ; la cuenta larga
	inc bc			;7f04
	ld a,b			;7f05
	ld (0e2e1h),bc		;7f06   ; la cuenta larga
	cp 006h		;7f0a   ; 1.536 cuadros
	ret c			;7f0c
	ld a,c			;7f0d
	and 07fh		;7f0e   ; uno cada 128
	ret nz			;7f10
	ld a,(0e090h)		;7f11   ; si el segundo hueco esta libre
	or a			;7f14
	jr nz,un_acosador		;7f15
	ld a,027h		;7f17   ; lo ocupa
	ld (0e090h),a		;7f19   ; el tipo del segundo hueco de los enemigos
un_acosador:
	call busca_hueco		;7f1c
	ret c			;7f1f
	ld (hl),07fh		;7f20   ; el tipo 0x7F
	ret			;7f22
pinta_casco:		; Una columna mas cada cuatro cuadros
	ld a,(ix+019h)		;7f23   ; su cuenta
	cp 00bh		;7f26   ; ya estan las once
	jr z,acoso		;7f28
	dec (ix+01ah)		;7f2a   ; su segunda cuenta
	ret nz			;7f2d   ; aun no toca
	ld (ix+01ah),004h		;7f2e   ; su segunda cuenta: 4
	inc (ix+019h)		;7f32   ; su cuenta
	ld a,(ix+019h)		;7f35   ; su cuenta
	add a,a			;7f38   ; ocho puntos por columna
	add a,a			;7f39
	add a,a			;7f3a
	ld b,a			;7f3b
	xor a			;7f3c
	sub b			;7f3d   ; la columna del fuerte: las bocas la siguen
	ld (ix+001h),a		;7f3e   ; su columna
	ld a,(ix+019h)		;7f41   ; su cuenta
	ld c,a			;7f44
	ld b,000h		;7f45
	or a			;7f47
	ld hl,03860h		;7f48   ; la fila 3, por la derecha
	sbc hl,bc		;7f4b
	ld de,0e400h		;7f4d   ; el casco en la memoria
	ex de,hl			;7f50
	ld a,015h		;7f51   ; 21 filas
una_fila_casco:
	push af			;7f53
	push bc			;7f54
	push hl			;7f55
	push de			;7f56
	call 0005ch		;7f57   ; BIOS LDIRVM - Block transfers to VRAM from memory
	ld bc,00020h		;7f5a   ; la fila siguiente de la pantalla
	pop hl			;7f5d
	add hl,bc			;7f5e
	ex de,hl			;7f5f
	pop hl			;7f60
	ld bc,0000bh		;7f61   ; y la del casco
	add hl,bc			;7f64
	pop bc			;7f65
	pop af			;7f66
	dec a			;7f67
	jr nz,una_fila_casco		;7f68
	ret			;7f6a
tipo_73_boca:		; Boca de la clase 0: no dispara; aguanta 20
	bit 7,(ix+007h)		;7f6b   ; ¿ya preparado, y se puede chocar con el?
	jr nz,boca_en_su_sitio		;7f6f
	ld a,(0e071h)		;7f71   ; la columna del fuerte
	add a,(ix+006h)		;7f74   ; la fraccion de la columna
	bit 7,a		;7f77   ; aun no ha entrado
	ret z			;7f79
	ld a,(ix+005h)		;7f7a   ; la altura estaba en +5
	ld (ix+000h),a		;7f7d   ; su altura
	set 7,(ix+007h)		;7f80   ; apunta: ya preparado, y se puede chocar con el
	set 3,(ix+007h)		;7f84   ; apunta: no se borra al salirse
	ld (ix+002h),08ch		;7f88   ; dibujo 0x8C
	ld (ix+003h),00dh		;7f8c   ; magenta
	ld (ix+019h),014h		;7f90   ; su cuenta: 20
boca_en_su_sitio:
	ld a,(0e071h)		;7f94   ; la columna del fuerte
	add a,(ix+006h)		;7f97   ; la fraccion de la columna
	ld (ix+001h),a		;7f9a   ; su columna
	ret			;7f9d
tipo_74_boca:		; Boca de la clase 1: una bala hacia la nave cada 32 cuadros; aguanta 8
	bit 7,(ix+007h)		;7f9e   ; ¿ya preparado, y se puede chocar con el?
	jr nz,va_74		;7fa2
	ld a,(0e071h)		;7fa4   ; la columna del fuerte
	add a,(ix+006h)		;7fa7   ; la fraccion de la columna
	bit 7,a		;7faa   ; aun no ha entrado
	ret z			;7fac
	ld a,(ix+005h)		;7fad   ; la fraccion de la altura
	ld (ix+000h),a		;7fb0   ; su altura
	set 7,(ix+007h)		;7fb3   ; apunta: ya preparado, y se puede chocar con el
	set 3,(ix+007h)		;7fb7   ; apunta: no se borra al salirse
	ld (ix+002h),088h		;7fbb   ; dibujo 0x88
	ld (ix+003h),00fh		;7fbf   ; blanco
	ld (ix+019h),008h		;7fc3   ; su cuenta: 8
	ld (ix+012h),00fh		;7fc7   ; suelta el tipo 0x0F
	ld (ix+01ah),020h		;7fcb   ; su segunda cuenta: 32
va_74:
	ld a,(0e071h)		;7fcf   ; la columna del fuerte
	add a,(ix+006h)		;7fd2   ; la fraccion de la columna
	ld (ix+001h),a		;7fd5   ; su columna
	dec (ix+01ah)		;7fd8   ; su segunda cuenta
	ret nz			;7fdb   ; 32 cuadros
	ld (ix+01ah),020h		;7fdc   ; su segunda cuenta: 32
	set 5,(ix+008h)		;7fe0   ; apunta: soltar algo
	ret			;7fe4
tipo_75_boca:		; Boca de la clase 2: tres balas en abanico hacia la nave cada 32 cuadros; aguanta 10
	bit 7,(ix+007h)		;7fe5   ; ¿ya preparado, y se puede chocar con el?
	jr nz,$+41		;7fe9
	ld a,(0e071h)		;7feb   ; la columna del fuerte
	add a,(ix+006h)		;7fee   ; la fraccion de la columna
	bit 7,a		;7ff1   ; aun no ha entrado
	ret z			;7ff3
	ld a,(ix+005h)		;7ff4   ; la fraccion de la altura
	ld (ix+000h),a		;7ff7   ; su altura
	set 7,(ix+007h)		;7ffa   ; apunta: ya preparado, y se puede chocar con el
	defb 0ddh		;7ffe   ; aqui el cartucho original lleva DD CB 07 DE, set 3,(ix+7): el volcado trae F0 donde va CB


	ret p			;7fff   ; con el F0 se leen otras instrucciones: ret p no vuelve, porque el bit 7 de A esta a uno
	rlca			;8000
	sbc a,0ddh		;8001   ; estropea A, que ya no hacia falta
	ld (hl),002h		;8003   ; HL es 0x7FE5, la propia rutina: escribe en la ROM y no pasa nada
	sub b			;8005   ; y se pierde ld (ix+2),90h: la boca sale con el dibujo 0
	ld (ix+003h),003h		;8006   ; verde claro
	ld (ix+019h),00ah		;800a   ; su cuenta: 10
	ld (ix+01ah),020h		;800e   ; su segunda cuenta: 32
va_75:
	ld a,(0e071h)		;8012   ; la columna del fuerte
	add a,(ix+006h)		;8015   ; la fraccion de la columna
	ld (ix+001h),a		;8018   ; su columna
	dec (ix+01ah)		;801b   ; su segunda cuenta
	ret nz			;801e   ; 32 cuadros
	ld (ix+01ah),020h		;801f   ; su segunda cuenta: 32
	set 0,(ix+007h)		;8023   ; que solo le digan hacia donde esta
	call apunta_a_la_nave		;8027
	push de			;802a
	ld c,e			;802b
	set 7,c		;802c   ; que la 0 no salga al azar
	call dispara_enemigo		;802e   ; una hacia la nave
	pop de			;8031
	ld a,e			;8032
	push de			;8033
	dec a			;8034   ; otra, un paso a un lado
	and 00fh		;8035
	or 080h		;8037
	ld c,a			;8039
	call dispara_enemigo		;803a
	pop de			;803d
	ld a,e			;803e   ; y otra, al otro
	inc a			;803f
	and 00fh		;8040
	or 080h		;8042
	ld c,a			;8044
	jp dispara_enemigo		;8045
tipo_76_boca:		; Boca de la clase 3: dos balas fijas en diagonal; aguanta 16
	bit 7,(ix+007h)		;8048   ; ¿ya preparado, y se puede chocar con el?
	jr nz,va_76		;804c
	ld a,(0e071h)		;804e   ; la columna del fuerte
	add a,(ix+006h)		;8051   ; la fraccion de la columna
	bit 7,a		;8054   ; aun no ha entrado
	ret z			;8056
	ld a,(ix+005h)		;8057   ; la fraccion de la altura
	ld (ix+000h),a		;805a   ; su altura
	set 7,(ix+007h)		;805d   ; apunta: ya preparado, y se puede chocar con el
	set 3,(ix+007h)		;8061   ; apunta: no se borra al salirse
	ld (ix+002h),080h		;8065   ; dibujo 0x80
	ld (ix+003h),00bh		;8069   ; amarillo claro
	ld (ix+019h),010h		;806d   ; su cuenta: 16
	ld (ix+01ah),020h		;8071   ; su segunda cuenta: 32
va_76:
	ld a,(0e071h)		;8075   ; la columna del fuerte
	add a,(ix+006h)		;8078   ; la fraccion de la columna
	ld (ix+001h),a		;807b   ; su columna
	dec (ix+01ah)		;807e   ; su segunda cuenta
	ret nz			;8081   ; 32 cuadros
	ld (ix+01ah),020h		;8082   ; su segunda cuenta: 32
	ld c,00ah		;8086   ; arriba a la izquierda
	call dispara_enemigo		;8088
	ld c,006h		;808b   ; y abajo a la izquierda
	jp dispara_enemigo		;808d
tipo_77_boca:		; Boca de la clase 4: tres balas fijas; aguanta 12
	bit 7,(ix+007h)		;8090   ; ¿ya preparado, y se puede chocar con el?
	jr nz,va_77		;8094
	ld a,(0e071h)		;8096   ; la columna del fuerte
	add a,(ix+006h)		;8099   ; la fraccion de la columna
	bit 7,a		;809c   ; aun no ha entrado
	ret z			;809e
	ld a,(ix+005h)		;809f   ; la fraccion de la altura
	ld (ix+000h),a		;80a2   ; su altura
	set 7,(ix+007h)		;80a5   ; apunta: ya preparado, y se puede chocar con el
	set 3,(ix+007h)		;80a9   ; apunta: no se borra al salirse
	ld (ix+002h),084h		;80ad   ; dibujo 0x84
	ld (ix+003h),009h		;80b1   ; rojo claro
	ld (ix+019h),00ch		;80b5   ; su cuenta: 12
	ld (ix+01ah),020h		;80b9   ; su segunda cuenta: 32
va_77:
	ld a,(0e071h)		;80bd   ; la columna del fuerte
	add a,(ix+006h)		;80c0   ; la fraccion de la columna
	ld (ix+001h),a		;80c3   ; su columna
	dec (ix+01ah)		;80c6   ; su segunda cuenta
	ret nz			;80c9   ; 32 cuadros
	ld (ix+01ah),020h		;80ca   ; su segunda cuenta: 32
	ld c,008h		;80ce   ; de frente
	call dispara_enemigo		;80d0
	ld c,00bh		;80d3   ; algo hacia arriba
	call dispara_enemigo		;80d5
	ld c,005h		;80d8   ; y algo hacia abajo
	jp dispara_enemigo		;80da
tipo_78_boca_encaja:
	ld a,00ah		;80dd   ; el sonido 10
	call pide_sonido		;80df
	dec (ix+019h)		;80e2   ; su cuenta
	jr z,cae_boca		;80e5   ; era el ultimo
	ld a,(ix+01bh)		;80e7   ; con quien ha chocado
	ld (ix+004h),a		;80ea   ; su tipo
	pop bc			;80ed   ; y hace lo suyo en este mismo cuadro
	jp rutina_del_tipo_a		;80ee
cae_boca:
	ld (ix+004h),00dh		;80f1   ; pasa a ser del tipo 0x0D
	ld b,(ix+000h)		;80f5   ; su altura
	srl b		;80f8   ; de puntos a letras
	srl b		;80fa
	srl b		;80fc   ; la fila
	ld c,(ix+001h)		;80fe   ; su columna
	srl c		;8101
	srl c		;8103
	srl c		;8105   ; la columna
	ld hl,03820h		;8107   ; una fila por debajo de la primera
	ld de,00020h		;810a
baja_una_fila:
	add hl,de			;810d
	djnz baja_una_fila		;810e
	add hl,bc			;8110
	ld a,014h		;8111   ; las cuatro letras de la boca rota
	call 0004dh		;8113   ; BIOS WRTVRM - Writes data in VRAM
	inc hl			;8116
	ld a,016h		;8117
	call 0004dh		;8119   ; BIOS WRTVRM - Writes data in VRAM
	ld de,0001fh		;811c
	add hl,de			;811f
	ld a,015h		;8120
	call 0004dh		;8122   ; BIOS WRTVRM - Writes data in VRAM
	inc hl			;8125
	ld a,017h		;8126
	call 0004dh		;8128   ; BIOS WRTVRM - Writes data in VRAM
	ld hl,0e2e7h		;812b   ; las bocas del fuerte que quedan
	dec (hl)			;812e   ; una menos
	jp tipo_0d_revienta		;812f
tipo_79_muro:		; Muy despacio, un punto cada ocho cuadros
	bit 7,(ix+007h)		;8132   ; ¿ya preparado, y se puede chocar con el?
	ret nz			;8136
	call altura_al_azar		;8137   ; altura al azar
	ld (ix+000h),a		;813a   ; su altura
	ld (ix+001h),0f0h		;813d   ; columna 240
	ld (ix+002h),080h		;8141   ; dibujo 0x80
	ld (ix+003h),00eh		;8145   ; gris
	ld (ix+008h),002h		;8149   ; se mueve: a los lados
	ld (ix+00ch),0e0h		;814d   ; la velocidad horizontal, fraccion
	ld (ix+00dh),0ffh		;8151   ; velocidad horizontal: -1
	set 7,(ix+007h)		;8155   ; apunta: ya preparado, y se puede chocar con el
	ret			;8159
tipo_7a_muro_encaja:		; Aguanta 256, y da 10 puntos cada vez
	ld a,00ah		;815a   ; el sonido 10
	call pide_sonido		;815c
	ld c,00fh		;815f   ; clase 15: 10
	call suma_puntos		;8161
	dec (ix+019h)		;8164   ; su cuenta
	jr z,cae_muro		;8167   ; era el ultimo
	ld a,(ix+01bh)		;8169   ; con quien ha chocado
	ld (ix+004h),a		;816c   ; su tipo
	pop bc			;816f   ; y hace lo suyo en este mismo cuadro
	jp rutina_del_tipo_a		;8170
cae_muro:
	ld (ix+004h),00dh		;8173   ; pasa a ser del tipo 0x0D
	jp tipo_0d_revienta		;8177
tipo_7b:		; Entra deprisa y se vuelve por donde vino
	bit 7,(ix+007h)		;817a   ; ¿ya preparado, y se puede chocar con el?
	ret nz			;817e
	call altura_al_azar		;817f   ; altura al azar
	ld (ix+000h),a		;8182   ; su altura
	ld (ix+001h),0f0h		;8185   ; columna 240
	ld (ix+002h),09ch		;8189   ; dibujo 0x9C
	ld (ix+003h),00bh		;818d   ; amarillo claro
	ld de,08197h		;8191   ; su ficha
	jp pon_ficha		;8194

; ----------------------------------------------------------------------
; DATOS ficha_7b: Su ficha: el tiron es hacia la columna 223
;   0x8197..0x81a8  (17 bytes)
DATA_ficha_7b:
	defb 042h	; 8197
	defb 002h	; 8198
	defw 00000h,0fb00h	; 8199
	defb 003h	; 819d
	defb 003h	; 819e
	defb 000h	; 819f
	defb 005h	; 81a0
	defb 000h	; 81a1
	defw 0662dh	; 81a2  -> DATA_dibujos_explosion
	defb 000h	; 81a4
	defb 0dfh	; 81a5
	defb 000h	; 81a6
	defb 008h	; 81a7

; ======================================================================
; CODIGO 0x81a8..0x81c0  (24 bytes)
; ======================================================================


tipo_7c:		; Una bola hacia la nave; los disparos no la rompen
	bit 7,(ix+007h)		;81a8   ; ¿ya preparado, y se puede chocar con el?
	ret nz			;81ac
	ld de,081c0h		;81ad   ; su ficha
	call pon_ficha		;81b0
	call altura_al_azar		;81b3   ; altura al azar
	ld (ix+000h),a		;81b6   ; su altura
	ld (ix+001h),0f0h		;81b9   ; columna 240
	jp apunta_a_la_nave		;81bd   ; apunta a la nave

; ----------------------------------------------------------------------
; DATOS ficha_7c: Su ficha
;   0x81c0..0x81cd  (13 bytes)
DATA_ficha_7c:
	defb 007h	; 81c0
	defb 003h	; 81c1
	defw 00000h,00000h	; 81c2
	defb 003h	; 81c6
	defb 003h	; 81c7
	defb 000h	; 81c8
	defb 002h	; 81c9
	defb 000h	; 81ca
	defw 06f20h	; 81cb

; ======================================================================
; CODIGO 0x81cd..0x83e7  (538 bytes)
; ======================================================================


tipo_7d_bola:		; La bola del 0x60, suelta
	call altura_al_azar		;81cd   ; altura al azar
	ld (ix+000h),a		;81d0   ; su altura
	ld (ix+001h),0f0h		;81d3   ; columna 240
	ld (ix+004h),062h		;81d7   ; pasa a ser del tipo 0x62
	jp tipo_62_bola		;81db
tipo_7e:		; El 0x5F, pero entra por la izquierda
	call altura_al_azar		;81de   ; altura al azar
	ld (ix+000h),a		;81e1   ; su altura
	ld (ix+001h),000h		;81e4   ; columna 0
	ld (ix+004h),05fh		;81e8   ; pasa a ser del tipo 0x5F
	jp sigue_5f		;81ec
tipo_7f:		; Cambia de rumbo y de color a cada paso; aguanta 3
	bit 7,(ix+007h)		;81ef   ; ¿ya preparado, y se puede chocar con el?
	jr nz,va_7f		;81f3
	call altura_al_azar		;81f5   ; altura al azar
	ld (ix+000h),a		;81f8   ; su altura
	ld (ix+001h),0f0h		;81fb   ; columna 240
	ld (ix+002h),0cch		;81ff   ; dibujo 0xCC
	ld (ix+009h),003h		;8203   ; velocidad por 3
	ld (ix+019h),003h		;8207   ; su cuenta: 3
	set 7,(ix+007h)		;820b   ; apunta: ya preparado, y se puede chocar con el
	jr nz,nuevo_rumbo		;820f   ; siempre salta: el ultimo add, el de la altura, no puede dar cero
va_7f:
	call azar		;8211   ; dos bytes al azar
	ld a,l			;8214
	and 00fh		;8215   ; un color de los claros
	or 008h		;8217
	ld (ix+003h),a		;8219   ; su color
	dec (ix+01ah)		;821c   ; su segunda cuenta
	ret nz			;821f   ; aun no toca
nuevo_rumbo:
	ld a,l			;8220
	and 01fh		;8221   ; de 1 a 32 cuadros
	inc a			;8223
	ld (ix+01ah),a		;8224   ; su segunda cuenta
	ld a,h			;8227
	and 001h		;8228   ; solo en vertical o solo a los lados
	inc a			;822a
	ld (ix+008h),a		;822b   ; lo que se le mueve
	jp apunta_a_la_nave		;822e   ; hacia la nave
tipo_80_convoy:		; Un remolcador con una pieza de dos sprites debajo: baja, la suelta y se va por la esquina de arriba a la derecha
	bit 7,(ix+007h)		;8231   ; ¿ya preparado, y se puede chocar con el?
	jp nz,va_80		;8235   ; ya va
	call busca_hueco		;8238   ; un hueco
	jr c,convoy_sin_sitio		;823b
	ld (hl),027h		;823d   ; ocupado
	ld (ix+00eh),l		;823f   ; la pieza de arriba a la izquierda
	ld (ix+00fh),h		;8242   ; su byte alto
	call busca_hueco		;8245   ; otro
	jr c,convoy_sin_sitio		;8248
	ld (hl),027h		;824a   ; ocupado
	ld (ix+010h),l		;824c   ; la pieza de arriba a la derecha
	ld (ix+011h),h		;824f   ; su byte alto
	push hl			;8252
	pop iy		;8253
	ld (iy+000h),082h		;8255   ; altura 130
	ld (iy-002h),088h		;8259
	ld (iy-001h),00bh		;825d
	ld (iy+014h),010h		;8261   ; su byte alto
	ld l,(ix+00eh)		;8265   ; la pieza de arriba a la izquierda
	ld h,(ix+00fh)		;8268   ; su byte alto
	push hl			;826b
	pop iy		;826c
	ld (iy+000h),082h		;826e   ; altura 130
	ld (iy-002h),080h		;8272
	ld (iy-001h),00bh		;8276
	ld (iy+014h),010h		;827a   ; su byte alto
	ld (iy+00eh),00fh		;827e   ; la pieza de arriba a la izquierda: 15
	ld (ix+008h),04bh		;8282   ; se mueve: arriba y abajo, a los lados, tira de el hacia una altura, tira de el hacia una columna
	ld (ix+009h),002h		;8286   ; velocidad por 2
	ld (ix+017h),010h		;828a   ; el tiron vertical: 16
	ld (ix+018h),010h		;828e   ; el tiron horizontal: 16
	set 7,(ix+007h)		;8292   ; apunta: ya preparado, y se puede chocar con el
	ld (ix+000h),00fh		;8296   ; altura 15
	ld (ix+001h),0f0h		;829a   ; columna 240
	call azar		;829e   ; hacia donde tira, al azar
	ld a,h			;82a1
	and 01fh		;82a2   ; 32 columnas de margen
	add a,0c0h		;82a4   ; desde la 192
	ld (ix+016h),a		;82a6   ; la columna a la que tira
	ld a,l			;82a9
	and 01fh		;82aa   ; y la altura
	add a,020h		;82ac   ; desde la 32
	ld (ix+015h),a		;82ae   ; la altura a la que tira
	ld (ix+002h),0ach		;82b1   ; dibujo 0xAC
	ld (ix+003h),003h		;82b5   ; verde claro
	ret			;82b9
convoy_sin_sitio:
	ld (ix+008h),080h		;82ba   ; a borrar
	ret			;82be
va_80:
	ld a,(ix+00dh)		;82bf   ; la velocidad horizontal
	or a			;82c2   ; mientras vaya hacia un lado
	jr nz,mira_convoy		;82c3
	res 6,(ix+008h)		;82c5   ; quita: tira de el hacia una columna
	res 1,(ix+008h)		;82c9   ; quita: moverlo a los lados
mira_convoy:
	ld a,(ix+00bh)		;82cd   ; la velocidad vertical
	cp 0ffh		;82d0   ; cuando empieza a subir, se separan
	jr nz,junta_convoy		;82d2
	ld l,(ix+00eh)		;82d4   ; la pieza de arriba a la izquierda
	ld h,(ix+00fh)		;82d7   ; su byte alto
	push hl			;82da
	pop iy		;82db
	ld (iy+004h),042h		;82dd   ; la ficha empieza cuatro bytes antes: es su +8
	ld (iy+005h),002h		;82e1   ; la fraccion de la altura
	ld (iy+015h),010h		;82e5   ; la altura a la que tira: 16
	set 7,(iy+003h)		;82e9   ; su color
	ld l,(ix+010h)		;82ed   ; la pieza de arriba a la derecha
	ld h,(ix+011h)		;82f0   ; su byte alto
	push hl			;82f3
	pop iy		;82f4
	ld (iy+004h),042h		;82f6   ; pasa a ser del tipo 0x42
	ld (iy+005h),002h		;82fa   ; la fraccion de la altura
	set 7,(iy+003h)		;82fe   ; su color
	ld (ix+004h),081h		;8302   ; pasa a ser del tipo 0x81
	ld (ix+015h),000h		;8306   ; la altura a la que tira: 0
	ld (ix+016h),0ffh		;830a   ; la columna a la que tira: 255
	ld (ix+008h),04bh		;830e   ; se mueve: arriba y abajo, a los lados, tira de el hacia una altura, tira de el hacia una columna
	ret			;8312
junta_convoy:
	ld a,(ix+000h)		;8313   ; su altura
	add a,010h		;8316   ; los otros dos, 16 puntos mas abajo
	ld e,a			;8318
	ld a,(ix+001h)		;8319   ; su columna
	ld l,(ix+010h)		;831c   ; la pieza de arriba a la derecha
	ld h,(ix+011h)		;831f   ; su byte alto
	push hl			;8322
	pop iy		;8323
	ld (iy-004h),e		;8325   ; IY apunta al tipo: es la altura
	ld (iy-003h),a		;8328
	ld l,(ix+00eh)		;832b   ; la pieza de arriba a la izquierda
	ld h,(ix+00fh)		;832e   ; su byte alto
	push hl			;8331
	pop iy		;8332
	ld (iy-004h),e		;8334
	add a,0f0h		;8337   ; y uno de ellos, 16 a la izquierda
	ld (iy-003h),a		;8339
tipo_82_convoy_suelta:		; Una bala hacia la nave cada 16 cuadros
	set 7,(ix+007h)		;833c   ; apunta: ya preparado, y se puede chocar con el
	dec (ix+019h)		;8340   ; su cuenta
	ret nz			;8343   ; aun no toca
	set 5,(ix+008h)		;8344   ; apunta: soltar algo
	ld (ix+019h),010h		;8348   ; su cuenta: 16
tipo_81_convoy_suelto:		; Sigue como iba
	ret			;834c
tipo_83_convoy_cae:		; Caen los tres
	ld (ix+004h),00dh		;834d   ; pasa a ser del tipo 0x0D
	ld l,(ix+00eh)		;8351   ; la pieza de arriba a la izquierda
	ld h,(ix+00fh)		;8354   ; su byte alto
	push hl			;8357
	pop iy		;8358
	ld (iy+000h),00dh		;835a   ; los otros dos revientan sin puntos
	ld (iy+017h),050h		;835e   ; el tiron vertical: 80
	ld l,(ix+010h)		;8362   ; la pieza de arriba a la derecha
	ld h,(ix+011h)		;8365   ; su byte alto
	push hl			;8368
	pop iy		;8369
	ld (iy+000h),00dh		;836b   ; altura 13
	ld (iy+017h),050h		;836f   ; el tiron vertical: 80
	jp tipo_0d_revienta		;8373
tipo_84_otros_dibujos:		; No es un enemigo: a mitad de la fase 24 carga el segundo juego de dibujos
	ld (ix+008h),080h		;8376   ; a borrar
	ld a,001h		;837a
	ld (0e2d5h),a		;837c   ; el juego de dibujos de los enemigos
	jp enemigos_1		;837f   ; los dibujos y sus cajas
tipo_85_entrada:		; La nave entra, con el aviso DESTROY THE 8 FORTRESSES; solo al empezar en la fase 1
	ld (ix+000h),060h		;8382   ; altura 96
	ld (ix+001h),00fh		;8386   ; columna 15
	ld (ix+003h),08fh		;838a   ; blanco (y 32 puntos a la izquierda)
	ld (ix+002h),005h		;838e   ; dibujo 0x05
	ld hl,083e7h		;8392   ; el aviso
	ld de,038e5h		;8395   ; en la fila 7
	call pon_texto		;8398
	ld a,001h		;839b   ; el sonido 1
	call pide_sonido		;839d
entra_nave:		; Un punto por cuadro
	ld a,(ix+001h)		;83a0   ; su columna
	cp 040h		;83a3   ; hasta la columna 64
	jr z,entrada_quieta		;83a5
	inc (ix+001h)		;83a7   ; su columna
	ld hl,0e2f4h		;83aa   ; el segundo sprite de la nave
	ld de,0e000h		;83ad   ; la altura de la nave
	ld a,(de)			;83b0
	ld (hl),a			;83b1
	inc de			;83b2
	inc hl			;83b3
	ld a,(de)			;83b4
	add a,004h		;83b5   ; la punta, cuatro columnas mas alla
	ld (hl),a			;83b7
	inc hl			;83b8
	ld (hl),000h		;83b9
	inc hl			;83bb
	ld (hl),085h		;83bc
	push bc			;83be
	call cuadro		;83bf   ; un cuadro
	call avanza_fondo		;83c2   ; el fondo se mueve
	call mira_pausa		;83c5   ; la pausa vale tambien aqui
	pop bc			;83c8
	jr entra_nave		;83c9
entrada_quieta:
	ld b,064h		;83cb   ; 100 cuadros
espera_entrada:
	push bc			;83cd
	call cuadro		;83ce
	call avanza_fondo		;83d1
	call mira_pausa		;83d4
	pop bc			;83d7
	djnz espera_entrada		;83d8
	ld a,001h		;83da   ; y ya es la nave
	ld (0e004h),a		;83dc   ; el tipo de la nave
	ld b,01bh		;83df   ; borra el aviso
	ld hl,038e4h		;83e1   ; 27 letras
	jp blancos		;83e4

; ----------------------------------------------------------------------
; DATOS texto_entrada: "DESTROY THE 8 FORTRESSES"
;   0x83e7..0x8400  (25 bytes)
DATA_texto_entrada:
	defb 018h,044h,045h,053h,054h,052h,04fh,059h,020h,054h,048h,045h,020h,038h,020h,046h,04fh,052h,054h,052h,045h,053h,053h,045h,053h	; 83e7  .DESTROY THE 8 FORTRESSES

; ======================================================================
; CODIGO 0x8400..0x84c5  (197 bytes)
; ======================================================================


tipo_86_encaja:		; El 0x7F encaja un tiro
	ld a,00ah		;8400   ; el sonido 10
	call pide_sonido		;8402
	dec (ix+019h)		;8405   ; su cuenta
	jr z,cae_7f		;8408   ; era el ultimo
	ld a,(ix+01bh)		;840a   ; con quien ha chocado
	ld (ix+004h),a		;840d   ; su tipo
	pop bc			;8410   ; y hace lo suyo en este mismo cuadro
	jp rutina_del_tipo_a		;8411
cae_7f:		; Desaparece sin reventar y sin puntos
	ld (ix+008h),080h		;8414   ; a borrar
	ret			;8418
tipo_87_todos_al_21:		; No es un enemigo: los 19 huecos pasan a ser del tipo 0x21
	ld hl,0e074h		;8419   ; el tipo del primer hueco
	ld b,013h		;841c   ; los 19
	ld de,0001ch		;841e
uno_al_21:
	ld (hl),021h		;8421
	add hl,de			;8423
	djnz uno_al_21		;8424
	ret			;8426
tipo_88_todos_al_6a:		; No es un enemigo: los 19 huecos pasan a ser del tipo 0x6A
	ld hl,0e074h		;8427   ; el tipo del primer hueco
	ld b,013h		;842a   ; los 19
	ld de,0001ch		;842c
uno_al_6a:
	ld (hl),06ah		;842f
	add hl,de			;8431
	djnz uno_al_6a		;8432
	ret			;8434
tipo_89_disparo:		; Arma especial: la esfera
	bit 7,(ix+007h)		;8435   ; ¿ya preparado, y se puede chocar con el?
	jp nz,avanza_disparo		;8439   ; ya va
	ld hl,0add1h		;843c   ; su dibujo, en el sitio del de la bola
	ld de,01a20h		;843f   ; en el 0x44
	ld bc,00020h		;8442
	call 0005ch		;8445   ; BIOS LDIRVM - Block transfers to VRAM from memory
	xor a			;8448
	ld (0e29ch),a		;8449   ; los 1 cogidos seguidos
	ld a,012h		;844c   ; el sonido 18
	call pide_sonido		;844e
	ld (ix+002h),044h		;8451   ; dibujo 0x44
	ld (ix+003h),009h		;8455   ; rojo claro
	set 7,(ix+007h)		;8459   ; apunta: ya preparado, y se puede chocar con el
	ld l,(ix+006h)		;845d   ; la fraccion de la columna
	ld h,(ix+001h)		;8460   ; su columna
	ld de,01000h		;8463   ; dieciseis puntos de salida
	add hl,de			;8466
	ld (ix+006h),l		;8467   ; la fraccion de la columna
	ld (ix+001h),h		;846a   ; su columna
	ld a,h			;846d
	cp 0e8h		;846e   ; hasta la columna 232
	ret c			;8470
	ld a,(0e290h)		;8471   ; los huecos
	and (ix+019h)		;8474   ; libra el suyo
	ld (0e290h),a		;8477   ; los huecos de disparo ocupados, un bit cada uno
	ld (ix+008h),080h		;847a   ; a borrar
	ret			;847e
tipo_8a_dos_cajas:		; Dos cajas iguales, una arriba y otra abajo; solo una vale
	call busca_hueco		;847f
	jr nc,pone_dos_cajas		;8482
	ld (ix+008h),080h		;8484   ; sin sitio, no salen
	ret			;8488
pone_dos_cajas:
	push hl			;8489
	pop iy		;848a
	ld (ix+000h),010h		;848c   ; altura 16
	ld (iy-004h),0a8h		;8490
	ld hl,0e2c3h		;8494   ; las dos cifras de los puntos que se guardaron al acabar la fase anterior
	xor a			;8497
	rrd		;8498   ; la de la derecha
	ld c,a			;849a
	rrd		;849b   ; y la de su izquierda
	cp c			;849d   ; si la de la izquierda es menor, vale la de abajo
	jr c,vale_la_de_abajo		;849e
	ld (ix+004h),08bh		;84a0   ; si no, la de arriba
	ld (iy+000h),08ch		;84a4   ; altura 140
	jr tipo_8b_caja		;84a8
vale_la_de_abajo:
	ld (iy+000h),08bh		;84aa   ; altura 139
	ld (ix+004h),08ch		;84ae   ; pasa a ser del tipo 0x8C
tipo_8b_caja:		; Aguanta ocho disparos la que vale; la otra, todos
	bit 7,(ix+007h)		;84b2   ; ¿ya preparado, y se puede chocar con el?
	ret nz			;84b6
	ld (ix+001h),0f0h		;84b7   ; columna 240
	ld (ix+019h),008h		;84bb   ; su cuenta: 8
	ld de,084c5h		;84bf   ; su ficha
	jp pon_ficha		;84c2

; ----------------------------------------------------------------------
; DATOS ficha_8b: Su ficha y sus cuatro dibujos
;   0x84c5..0x84da  (21 bytes)
DATA_ficha_8b:
	defb 006h	; 84c5
	defb 000h	; 84c6
	defw 00000h,0ff00h	; 84c7
	defb 003h	; 84cb
	defb 003h	; 84cc
	defb 000h	; 84cd
	defb 004h	; 84ce
	defb 000h	; 84cf
	defw 084d2h	; 84d0
	defb 05ch,00fh	; 84d2
	defb 05ch,007h	; 84d4
	defb 05ch,005h	; 84d6
	defb 05ch,004h	; 84d8

; ======================================================================
; CODIGO 0x84da..0x86ed  (531 bytes)
; ======================================================================


tipo_8d_caja_encaja:
	ld a,00ah		;84da   ; el sonido 10
	call pide_sonido		;84dc
	dec (ix+019h)		;84df   ; su cuenta
	jr z,caja_buena_abierta		;84e2   ; era el octavo
	ld a,(ix+01bh)		;84e4   ; con quien ha chocado
	ld (ix+004h),a		;84e7   ; su tipo
	pop bc			;84ea   ; y hace lo suyo en este mismo cuadro
	jp rutina_del_tipo_a		;84eb
caja_buena_abierta:		; El letrero dice 5000, pero la clase 17 son 50.000 puntos
	ld (ix+002h),058h		;84ee   ; dibujo 0x58
	ld (ix+003h),007h		;84f2   ; celeste
	ld (ix+019h),040h		;84f6   ; su cuenta: 64
	ld (ix+004h),00bh		;84fa   ; pasa a ser del tipo 0x0B
	ld (ix+008h),000h		;84fe   ; quieto
	set 4,(ix+007h)		;8502   ; apunta: es un letrero de puntos
	ld c,011h		;8506   ; clase 17: 50.000
	call suma_puntos		;8508
	ld a,015h		;850b   ; el sonido 21
	call pide_sonido		;850d
	jp tipo_0b_tocada		;8510

; ----------------------------------------------------------------------
; ===== EL FONDO =====
; ----------------------------------------------------------------------
avanza_fondo:		; Un paso del fondo del escenario. Cada cuadro se mueve una capa: una vuelta completa son cuatro
	ld a,(0e2bbh)		;8513   ; el escenario
	ld hl,0428fh		;8516   ; las siete rutinas
	jp salta_por_tabla		;8519
avanza_2:		; Escenario 2: la llanura con estrellas
	ld hl,0e2b0h		;851c   ; que capa del fondo toca
	inc (hl)			;851f
	ld a,(hl)			;8520
	and 003h		;8521   ; cual de las cuatro
	jr nz,capa_2_1		;8523
	ld hl,0e2afh		;8525   ; cuanto ha avanzado el fondo
	inc (hl)			;8528   ; la primera solo avanza la cuenta
	ret			;8529
capa_2_1:
	cp 001h		;852a
	jr nz,capa_2_2		;852c
	ld de,03a20h		;852e   ; a dos puntos por paso
	jp fila_de_dos		;8531
capa_2_2:
	cp 002h		;8534
	jr nz,capa_2_3		;8536
	ld de,03a40h		;8538   ; a cuatro
	jp fila_de_cuatro		;853b
capa_2_3:		; Tambien la del escenario 6
	ld de,03a80h		;853e   ; a ocho, y dos filas
	jp dos_filas_de_ocho		;8541
avanza_3:		; Escenario 3: el corredor azul
	ld hl,0e2b0h		;8544   ; que capa del fondo toca
	inc (hl)			;8547
	ld a,(hl)			;8548
	and 003h		;8549   ; cual de las cuatro
	jr nz,capa_3_1		;854b
	ld hl,0e2afh		;854d   ; cuanto ha avanzado el fondo
	inc (hl)			;8550
	ld de,038c0h		;8551   ; dos puntos, arriba
	jp fila_de_dos		;8554
capa_3_1:
	cp 001h		;8557
	jr nz,capa_3_2		;8559
	ld de,03a40h		;855b   ; dos puntos, abajo
	jp fila_de_dos		;855e
capa_3_2:
	cp 002h		;8561
	jr nz,capa_3_3		;8563
	ld a,(0e2afh)		;8565   ; cuanto ha avanzado el fondo
	and 01fh		;8568   ; 32 pasos
	ld hl,089b8h		;856a   ; los letreros de colores, de letra en letra
	ld e,a			;856d
	ld d,000h		;856e
	add hl,de			;8570
	ld de,03860h		;8571   ; arriba
	jp fila_a_vram		;8574
capa_3_3:
	ld a,(0e2afh)		;8577   ; cuanto ha avanzado el fondo
	and 01fh		;857a   ; 32 pasos
	ld hl,089b8h		;857c
	ld e,a			;857f
	ld d,000h		;8580
	add hl,de			;8582
	ld de,03aa0h		;8583   ; y abajo
	jp fila_a_vram		;8586
avanza_0:		; Escenario 0: los tubos
	ld hl,0e2b0h		;8589   ; que capa del fondo toca
	inc (hl)			;858c
	ld a,(hl)			;858d
	and 003h		;858e   ; cual de las cuatro
	jr nz,capa_0_1		;8590
	ld hl,0e2afh		;8592   ; cuanto ha avanzado el fondo
	inc (hl)			;8595   ; la primera solo avanza la cuenta
	ret			;8596
capa_0_1:
	cp 001h		;8597
	jr nz,capa_0_2		;8599
	ld de,038c0h		;859b   ; a dos puntos por paso
	jp fila_de_dos		;859e
capa_0_2:
	cp 002h		;85a1
	jr nz,capa_0_3		;85a3
	ld de,03aa0h		;85a5   ; a cuatro
	jp fila_de_cuatro		;85a8
capa_0_3:
	ld de,03860h		;85ab   ; a ocho, y dos filas
	jp dos_filas_de_ocho		;85ae
avanza_1:		; Escenario 1: las lineas
	ld hl,0e2b0h		;85b1   ; que capa del fondo toca
	inc (hl)			;85b4
	ld a,(hl)			;85b5
	and 003h		;85b6   ; cual de las cuatro
	jr nz,capa_1_1		;85b8
	ld hl,0e2afh		;85ba   ; cuanto ha avanzado el fondo
	inc (hl)			;85bd
	ld de,038a0h		;85be   ; dos puntos, arriba
	jp fila_de_dos		;85c1
capa_1_1:
	cp 001h		;85c4
	jr nz,capa_1_2		;85c6
	ld de,03a60h		;85c8   ; dos puntos, abajo
	jp fila_de_dos		;85cb
capa_1_2:
	cp 002h		;85ce
	jr nz,capa_1_3		;85d0
	ld de,03860h		;85d2   ; el borde de arriba
	jp fila_corta		;85d5
capa_1_3:
	ld a,(0e2afh)		;85d8   ; cuanto ha avanzado el fondo
	and 003h		;85db   ; cuatro pasos
	ld e,a			;85dd
	ld d,000h		;85de
	ld hl,08a1ch		;85e0   ; el borde de abajo
	add hl,de			;85e3
	ld de,03aa0h		;85e4
	jp fila_a_vram		;85e7
avanza_5:		; Escenario 5: la banda del centro
	ld hl,0e2b0h		;85ea   ; que capa del fondo toca
	inc (hl)			;85ed
	ld a,(hl)			;85ee
	and 003h		;85ef   ; cual de las cuatro
	jr nz,capa_5_1		;85f1
	ld hl,0e2afh		;85f3   ; cuanto ha avanzado el fondo
	inc (hl)			;85f6
	ld de,03920h		;85f7   ; a dos puntos por paso
	jp fila_de_dos		;85fa
capa_5_1:
	cp 001h		;85fd
	jr nz,capa_5_2		;85ff
	ld de,039e0h		;8601   ; a cuatro
	jp fila_de_cuatro		;8604
capa_5_2:
	cp 002h		;8607
	jr nz,capa_5_3		;8609
	ld de,039a0h		;860b   ; a ocho
	jp fila_corta		;860e
capa_5_3:
	ld de,03960h		;8611   ; a ocho
	jp fila_corta		;8614
avanza_6:		; Escenario 6: el suelo rojo
	ld hl,0e2b0h		;8617   ; que capa del fondo toca
	inc (hl)			;861a
	ld a,(hl)			;861b
	and 003h		;861c   ; cual de las cuatro
	jr nz,capa_6_1		;861e
	ld hl,0e2afh		;8620   ; cuanto ha avanzado el fondo
	inc (hl)			;8623   ; la primera solo avanza la cuenta
	ret			;8624
capa_6_1:
	cp 001h		;8625
	jr nz,capa_6_2		;8627
	ld de,03a40h		;8629   ; a dos puntos por paso
	jp fila_de_dos		;862c
capa_6_2:
	cp 002h		;862f
	jp nz,capa_2_3		;8631   ; la misma que en el 2
	ld de,03a60h		;8634   ; a cuatro
	jp fila_de_cuatro		;8637
fila_a_vram:		; Las 32 letras de HL
	ld bc,00020h		;863a   ; una fila
	jp 0005ch		;863d   ; BIOS LDIRVM - Block transfers to VRAM from memory
fila_de_dos:		; Una fila de losetas con sus tres pasos intermedios: dos puntos por paso, 128 pasos la vuelta
	push de			;8640
	ld a,(0e2afh)		;8641   ; cuanto ha avanzado el fondo
	and 003h		;8644   ; el paso dentro de la loseta
	ld l,a			;8646
	ld h,000h		;8647
	add hl,hl			;8649   ; 64 bytes por paso
	add hl,hl			;864a
	add hl,hl			;864b
	add hl,hl			;864c
	add hl,hl			;864d
	add hl,hl			;864e
	ld de,087b8h		;864f
	add hl,de			;8652
	ld a,(0e2afh)		;8653   ; cuanto ha avanzado el fondo
	srl a		;8656   ; cuatro pasos por loseta
	srl a		;8658
	and 01fh		;865a   ; 32 losetas y vuelta a empezar
	ld e,a			;865c
	ld d,000h		;865d
	add hl,de			;865f
	pop de			;8660
	jr fila_a_vram		;8661
fila_de_cuatro:		; Con un paso intermedio: cuatro puntos por paso, 64 la vuelta
	push de			;8663
	ld a,(0e2afh)		;8664   ; cuanto ha avanzado el fondo
	and 001h		;8667   ; el paso dentro de la loseta
	ld l,a			;8669
	ld h,000h		;866a
	add hl,hl			;866c   ; 64 bytes por paso
	add hl,hl			;866d
	add hl,hl			;866e
	add hl,hl			;866f
	add hl,hl			;8670
	add hl,hl			;8671
	ld de,088b8h		;8672
	add hl,de			;8675
	ld a,(0e2afh)		;8676   ; cuanto ha avanzado el fondo
	srl a		;8679   ; dos pasos por loseta
	and 01fh		;867b   ; 32 losetas y vuelta a empezar
	ld e,a			;867d
	ld d,000h		;867e
	add hl,de			;8680
	pop de			;8681
	jp fila_a_vram		;8682
dos_filas_de_ocho:		; Dos filas, de loseta en loseta: ocho puntos por paso, 32 la vuelta
	push de			;8685
	ld hl,08938h		;8686
	ld a,(0e2afh)		;8689   ; cuanto ha avanzado el fondo
	and 01fh		;868c   ; 32 losetas y vuelta a empezar
	ld e,a			;868e
	ld d,000h		;868f
	add hl,de			;8691
	pop de			;8692
	push hl			;8693
	push de			;8694
	call fila_a_vram		;8695
	pop hl			;8698
	ld de,00020h		;8699   ; la fila de debajo
	add hl,de			;869c
	ex de,hl			;869d
	pop hl			;869e
	ld bc,00040h		;869f   ; y sus letras, 64 bytes mas alla
	add hl,bc			;86a2
	jp fila_a_vram		;86a3
fila_corta:		; Una fila que se repite cada cuatro losetas
	push de			;86a6
	ld a,(0e2afh)		;86a7   ; cuanto ha avanzado el fondo
	and 003h		;86aa   ; cuatro pasos
	ld e,a			;86ac
	ld d,000h		;86ad
	ld hl,089f8h		;86af
	add hl,de			;86b2
	pop de			;86b3
	jp fila_a_vram		;86b4
prepara_2:
	call estrellas		;86b7   ; 50 estrellas
	ld hl,03a60h		;86ba   ; la fila 19
	ld bc,00020h		;86bd
	ld a,0b6h		;86c0
	call 00056h		;86c2   ; BIOS FILVRM - Fills VRAM with value
	ld hl,03ac0h		;86c5   ; y la 22
	ld bc,00020h		;86c8
	ld a,0b7h		;86cb
	call 00056h		;86cd   ; BIOS FILVRM - Fills VRAM with value
arranca_fondo:		; Las cuatro capas, y la musica
	ld b,004h		;86d0   ; cuatro
arranca_capa:
	push bc			;86d2
	ld a,(0e2bbh)		;86d3   ; el escenario
	ld hl,0428fh		;86d6
	call salta_por_tabla		;86d9
	pop bc			;86dc
	djnz arranca_capa		;86dd
	ld a,(0e2bbh)		;86df   ; el escenario
	ld e,a			;86e2
	ld d,000h		;86e3
	ld hl,086edh		;86e5   ; una musica para cada escenario
	add hl,de			;86e8
	ld a,(hl)			;86e9
	jp pide_sonido		;86ea

; ----------------------------------------------------------------------
; DATOS musica_de_escenario: El sonido de cada escenario: 4, 5 o 6
;   0x86ed..0x86f4  (7 bytes)
DATA_musica_de_escenario:
	defb 004h,006h,004h,005h,006h,005h,004h	; 86ed

; ======================================================================
; CODIGO 0x86f4..0x87b8  (196 bytes)
; ======================================================================


prepara_3:
	ld hl,03840h		;86f4   ; las filas 2 a 4
	ld bc,00060h		;86f7
	ld a,086h		;86fa
	call 00056h		;86fc   ; BIOS FILVRM - Fills VRAM with value
	ld hl,03a80h		;86ff   ; las 20 a 22
	ld bc,00060h		;8702
	ld a,086h		;8705
	call 00056h		;8707   ; BIOS FILVRM - Fills VRAM with value
	ld hl,038a0h		;870a   ; la 5
	ld a,08ah		;870d
	call llena_fila		;870f
	ld hl,03a60h		;8712   ; la 19
	ld a,08bh		;8715
	call llena_fila		;8717
	ld hl,038e0h		;871a   ; la 7
	ld a,083h		;871d
	call llena_fila		;871f
	ld hl,03900h		;8722   ; la 8
	ld a,084h		;8725
	call llena_fila		;8727
	ld hl,03a20h		;872a   ; la 17
	ld a,083h		;872d
	call llena_fila		;872f
	ld hl,03a00h		;8732   ; la 16
	ld a,085h		;8735
	call llena_fila		;8737
	jr $-106		;873a   ; y a mover las capas
llena_fila:
	ld bc,00020h		;873c   ; 32 letras
	jp 00056h		;873f   ; BIOS FILVRM - Fills VRAM with value
llena_b6:
	ld a,0b6h		;8742
	jr llena_fila		;8744
llena_88:
	ld a,088h		;8746
	jr llena_fila		;8748
llena_8b:
	ld a,08bh		;874a
	jr llena_fila		;874c
prepara_4:		; El vacio: solo la musica
	ld a,006h		;874e
	call pide_sonido		;8750
	ret			;8753
prepara_0:
	ld hl,03840h		;8754   ; la fila 2
	call llena_b6		;8757
	ld hl,038a0h		;875a   ; la 5
	call llena_b6		;875d
	ld hl,038e0h		;8760   ; la 7
	call llena_b6		;8763
	ld hl,03ac0h		;8766   ; la 22
	call llena_b6		;8769
	jp arranca_fondo		;876c
prepara_1:
	ld hl,03840h		;876f   ; la fila 2
	call llena_88		;8772
	ld hl,038c0h		;8775   ; la 6
	call llena_88		;8778
	ld hl,03900h		;877b   ; la 8
	call llena_88		;877e
	ld hl,03ac0h		;8781   ; la 22
	call llena_8b		;8784
	ld hl,03a40h		;8787   ; la 18
	call llena_8b		;878a
	ld hl,03a00h		;878d   ; la 16
	call llena_8b		;8790
	jp arranca_fondo		;8793
prepara_5:
	ld hl,03980h		;8796   ; la fila 12
	ld a,089h		;8799
	call llena_fila		;879b
	ld hl,03940h		;879e   ; la 10
	ld a,08ah		;87a1
	call llena_fila		;87a3
	ld hl,039c0h		;87a6   ; la 14
	call llena_88		;87a9
	jp arranca_fondo		;87ac
prepara_6:
	ld hl,03ac0h		;87af   ; la fila 22
	call llena_b6		;87b2
	jp arranca_fondo		;87b5

; ----------------------------------------------------------------------
; DATOS filas_de_dos: Las losetas de las capas a dos puntos por paso: cuatro
;   pasos de 64
;   0x87b8..0x88b8  (256 bytes)
DATA_filas_de_dos:
	defb 080h,080h,080h,081h,080h,082h,081h,080h,080h,081h,081h,081h,082h,080h,082h,080h,081h,080h,080h,080h,082h,080h,082h,082h,082h,082h,082h,082h,080h,081h,082h,080h	; 87b8  ................................
	defb 080h,080h,080h,081h,080h,082h,081h,080h,080h,081h,081h,081h,082h,080h,082h,080h,081h,080h,080h,080h,082h,080h,082h,082h,082h,082h,082h,082h,080h,081h,082h,080h	; 87d8  ................................
	defb 092h,092h,095h,09bh,098h,0a7h,09bh,092h,095h,09eh,09eh,0a1h,0a4h,098h,0a4h,095h,09bh,092h,092h,098h,0a4h,098h,0aah,0aah,0aah,0aah,0aah,0a4h,095h,0a1h,0a4h,092h	; 87f8  ................................
	defb 092h,092h,095h,09bh,098h,0a7h,09bh,092h,095h,09eh,09eh,0a1h,0a4h,098h,0a4h,095h,09bh,092h,092h,098h,0a4h,098h,0aah,0aah,0aah,0aah,0aah,0a4h,095h,0a1h,0a4h,092h	; 8818  ................................
	defb 093h,093h,096h,09ch,099h,0a8h,09ch,093h,096h,09fh,09fh,0a2h,0a5h,099h,0a5h,096h,09ch,093h,093h,099h,0a5h,099h,0abh,0abh,0abh,0abh,0abh,0a5h,096h,0a2h,0a5h,093h	; 8838  ................................
	defb 093h,093h,096h,09ch,099h,0a8h,09ch,093h,096h,09fh,09fh,0a2h,0a5h,099h,0a5h,096h,09ch,093h,093h,099h,0a5h,099h,0abh,0abh,0abh,0abh,0abh,0a5h,096h,0a2h,0a5h,093h	; 8858  ................................
	defb 094h,094h,097h,09dh,09ah,0a9h,09dh,094h,097h,0a0h,0a0h,0a3h,0a6h,09ah,0a6h,097h,09dh,094h,094h,09ah,0a6h,09ah,0ach,0ach,0ach,0ach,0ach,0a6h,097h,0a3h,0a6h,094h	; 8878  ................................
	defb 094h,094h,097h,09dh,09ah,0a9h,09dh,094h,097h,0a0h,0a0h,0a3h,0a6h,09ah,0a6h,097h,09dh,094h,094h,09ah,0a6h,09ah,0ach,0ach,0ach,0ach,0ach,0a6h,097h,0a3h,0a6h,094h	; 8898  ................................

; ----------------------------------------------------------------------
; DATOS filas_de_cuatro: Las de las capas a cuatro puntos: dos pasos de 64
;   0x88b8..0x8938  (128 bytes)
DATA_filas_de_cuatro:
	defb 083h,083h,084h,084h,085h,084h,083h,084h,084h,083h,084h,085h,084h,083h,083h,085h,083h,085h,083h,085h,084h,084h,085h,084h,085h,085h,084h,084h,083h,084h,085h,085h	; 88b8  ................................
	defb 083h,083h,084h,084h,085h,084h,083h,084h,084h,083h,084h,085h,084h,083h,083h,085h,083h,085h,083h,085h,084h,084h,085h,084h,085h,085h,084h,084h,083h,084h,085h,085h	; 88d8  ................................
	defb 0adh,0aeh,0b1h,0b2h,0b4h,0b0h,0aeh,0b1h,0b0h,0aeh,0b2h,0b4h,0b0h,0adh,0afh,0b3h,0afh,0b3h,0afh,0b4h,0b1h,0b2h,0b4h,0b2h,0b5h,0b4h,0b1h,0b0h,0aeh,0b2h,0b5h,0b3h	; 88f8  ................................
	defb 0adh,0aeh,0b1h,0b2h,0b4h,0b0h,0aeh,0b1h,0b0h,0aeh,0b2h,0b4h,0b0h,0adh,0afh,0b3h,0afh,0b3h,0afh,0b4h,0b1h,0b2h,0b4h,0b2h,0b5h,0b4h,0b1h,0b0h,0aeh,0b2h,0b5h,0b3h	; 8918  ................................

; ----------------------------------------------------------------------
; DATOS filas_de_ocho: Las de las capas a ocho puntos, en dos filas
;   0x8938..0x89b8  (128 bytes)
DATA_filas_de_ocho:
	defb 086h,088h,08ah,08ch,08eh,090h,08eh,090h,086h,088h,08eh,090h,08ah,08ch,08eh,090h,08eh,090h,08ah,08ch,086h,088h,08ah,08ch,086h,088h,08eh,090h,08ah,08ch,086h,088h	; 8938  ................................
	defb 086h,088h,08ah,08ch,08eh,090h,08eh,090h,086h,088h,08eh,090h,08ah,08ch,08eh,090h,08eh,090h,08ah,08ch,086h,088h,08ah,08ch,086h,088h,08eh,090h,08ah,08ch,086h,088h	; 8958  ................................
	defb 087h,089h,08bh,08dh,08fh,091h,08fh,091h,087h,089h,08fh,091h,08bh,08dh,08fh,091h,08fh,091h,08bh,08dh,087h,089h,08bh,08dh,087h,089h,08fh,091h,08bh,08dh,087h,089h	; 8978  ................................
	defb 087h,089h,08bh,08dh,08fh,091h,08fh,091h,087h,089h,08fh,091h,08bh,08dh,08fh,091h,08fh,091h,08bh,08dh,087h,089h,08bh,08dh,087h,089h,08fh,091h,08bh,08dh,087h,089h	; 8998  ................................

; ----------------------------------------------------------------------
; DATOS fila_letreros: Los letreros de colores del escenario 3
;   0x89b8..0x89f8  (64 bytes)
DATA_fila_letreros:
	defb 087h,087h,088h,089h,088h,087h,089h,089h,088h,088h,088h,087h,088h,087h,088h,089h,088h,087h,089h,088h,087h,088h,089h,088h,087h,087h,088h,088h,089h,089h,087h,089h	; 89b8  ................................
	defb 087h,087h,088h,089h,088h,087h,089h,089h,088h,088h,088h,087h,088h,087h,088h,089h,088h,087h,089h,088h,087h,088h,089h,088h,087h,087h,088h,088h,089h,089h,087h,089h	; 89d8  ................................

; ----------------------------------------------------------------------
; DATOS fila_corta_1: Una fila de cuatro en cuatro
;   0x89f8..0x8a1c  (36 bytes)
DATA_fila_corta_1:
	defb 086h,086h,086h,087h,086h,086h,086h,087h,086h,086h,086h,087h,086h,086h,086h,087h,086h,086h,086h,087h,086h,086h,086h,087h,086h,086h,086h,087h,086h,086h,086h,087h	; 89f8  ................................
	defb 086h,086h,086h,087h	; 8a18

; ----------------------------------------------------------------------
; DATOS fila_corta_2: Otra
;   0x8a1c..0x8a40  (36 bytes)
DATA_fila_corta_2:
	defb 089h,089h,089h,08ah,089h,089h,089h,08ah,089h,089h,089h,08ah,089h,089h,089h,08ah,089h,089h,089h,08ah,089h,089h,089h,08ah,089h,089h,089h,08ah,089h,089h,089h,08ah	; 8a1c  ................................
	defb 089h,089h,089h,08ah	; 8a3c

; ======================================================================
; CODIGO 0x8a40..0x8c75  (565 bytes)
; ======================================================================



; ----------------------------------------------------------------------
; ===== MENU Y DEMOSTRACION =====
; ----------------------------------------------------------------------
menu_principal:		; Titulo, clasificacion y demostracion, en rueda; vuelve al empezar una partida
	ld a,(0e2d4h)		;8a40   ; la fase, desde cero
	cp 020h		;8a43   ; pasada la 32
	jr c,muestra_titulo		;8a45
	xor a			;8a47   ; no se puede seguir: desde la primera
	ld (0e2d4h),a		;8a48   ; la fase, desde cero
muestra_titulo:
	call silencio		;8a4b   ; en silencio
	call apaga_pantalla		;8a4e   ; a oscuras
	call dibujos_titulo		;8a51   ; el letrero GULKAVE
repinta_titulo:
	call apaga_pantalla		;8a54
	call quita_objetos		;8a57   ; fuera los objetos
	call pinta_sprites		;8a5a   ; y sus sprites
	call silencio		;8a5d
	call borra_todo_menos_marcador		;8a60   ; menos el marcador
	xor a			;8a63
	ld (0e2a7h),a		;8a64   ; la casilla encendida de la barra FIRE
	call marcador_menu		;8a67   ; los puntos de los dos
	ld hl,08c8ah		;8a6a   ; "ORIGINAL GAME (C) SEGA 1986"
	ld de,03ae4h		;8a6d
	call pon_texto		;8a70
	ld hl,08ca5h		;8a73   ; el letrero, en cinco filas
	ld de,038a8h		;8a76
	call pon_texto		;8a79
	ld hl,08cbbh		;8a7c
	ld de,038c8h		;8a7f
	call pon_texto		;8a82
	ld hl,08cd0h		;8a85
	ld de,038e7h		;8a88
	call pon_texto		;8a8b
	ld hl,08ce6h		;8a8e
	ld de,03907h		;8a91
	call pon_texto		;8a94
	ld hl,08cfch		;8a97
	ld de,03927h		;8a9a
	call pon_texto		;8a9d
	ld hl,08c75h		;8aa0   ; "GAME START"
	ld de,0398bh		;8aa3
	call pon_texto		;8aa6
	ld hl,08c80h		;8aa9   ; "CONTINUE"
	ld de,039cbh		;8aac
	call pon_texto		;8aaf
	ld hl,08d10h		;8ab2   ; "1play push 1 key"
	ld de,03a24h		;8ab5
	call pon_texto		;8ab8
	ld hl,08d3ah		;8abb   ; "or"
	ld de,03a4fh		;8abe
	call pon_texto		;8ac1
	ld hl,08d25h		;8ac4   ; "2play push 2 key"
	ld de,03a64h		;8ac7
	call pon_texto		;8aca
	call espera_a_oscuras		;8acd   ; espera un cuadro a oscuras
	ld bc,00200h		;8ad0   ; 512 cuadros
	ld (0e2e1h),bc		;8ad3   ; la cuenta larga
cuadro_menu:
	call cuadro_sin_sprites		;8ad7
	call lee_los_dos		;8ada   ; los botones
	call mira_clave		;8add   ; la clave del modo de prueba
	call mira_empezar		;8ae0   ; 1, 2 o disparo
	ret z			;8ae3   ; a jugar
	ld a,(0e28dh)		;8ae4   ; la direccion apretada: 4, ninguna
	cp 001h		;8ae7   ; a la izquierda, a la clasificacion
	jr z,muestra_clasificacion		;8ae9
	cp 007h		;8aeb   ; y a la derecha
	jr z,muestra_clasificacion		;8aed
	cp 003h		;8aef   ; abajo
	jr nz,mira_arriba_menu		;8af1
	ld hl,0e2e6h		;8af3   ; la opcion del menu: 0, GAME START; 1, CONTINUE
	set 0,(hl)		;8af6   ; CONTINUE
	ld hl,03989h		;8af8   ; borra la flecha de arriba
	jr borra_flecha		;8afb
mira_arriba_menu:
	cp 005h		;8afd   ; arriba
	jr nz,pinta_flecha		;8aff
	ld hl,0e2e6h		;8b01   ; la opcion del menu: 0, GAME START; 1, CONTINUE
	res 0,(hl)		;8b04   ; GAME START
	ld hl,039c9h		;8b06   ; borra la de abajo
borra_flecha:
	ld a,020h		;8b09
	call 0004dh		;8b0b   ; BIOS WRTVRM - Writes data in VRAM
	inc hl			;8b0e
	call 0004dh		;8b0f   ; BIOS WRTVRM - Writes data in VRAM
	ld bc,(0e2e1h)		;8b12   ; la cuenta larga
	inc bc			;8b16   ; mientras se mueva, no corre el tiempo
	ld (0e2e1h),bc		;8b17   ; la cuenta larga
pinta_flecha:
	ld a,(0e2e6h)		;8b1b   ; la opcion del menu: 0, GAME START; 1, CONTINUE
	and 001h		;8b1e   ; la opcion
	add a,a			;8b20   ; por 64: dos filas
	add a,a			;8b21
	add a,a			;8b22
	add a,a			;8b23
	add a,a			;8b24
	add a,a			;8b25
	ld c,a			;8b26
	ld b,000h		;8b27
	ld hl,03989h		;8b29   ; delante de GAME START
	add hl,bc			;8b2c
	ld a,0f5h		;8b2d   ; la flecha son dos letras, como las naves de reserva
	call 0004dh		;8b2f   ; BIOS WRTVRM - Writes data in VRAM
	inc hl			;8b32
	ld a,0f6h		;8b33
	call 0004dh		;8b35   ; BIOS WRTVRM - Writes data in VRAM
	ld bc,(0e2e1h)		;8b38   ; la cuenta larga
	dec bc			;8b3c   ; un cuadro menos
	ld (0e2e1h),bc		;8b3d   ; la cuenta larga
	ld a,b			;8b41
	or c			;8b42
	jr nz,cuadro_menu		;8b43
muestra_clasificacion:
	call ensena_clasificacion		;8b45
	ld bc,00100h		;8b48   ; 256 cuadros
	ld (0e2e1h),bc		;8b4b   ; la cuenta larga
cuadro_clasificacion:
	call cuadro_sin_sprites		;8b4f
	call lee_los_dos		;8b52   ; los botones
	call mira_clave		;8b55   ; la clave del modo de prueba
	call mira_empezar		;8b58   ; 1, 2 o disparo
	jp z,repinta_titulo		;8b5b   ; un boton: al titulo
	ld a,(0e28dh)		;8b5e   ; la direccion apretada: 4, ninguna
	cp 003h		;8b61   ; abajo: al titulo
	jp z,repinta_titulo		;8b63
	cp 005h		;8b66   ; arriba: tambien
	jp z,repinta_titulo		;8b68
	cp 001h		;8b6b   ; a los lados se queda, sin que corra el tiempo
	jr z,cuadro_clasificacion		;8b6d
	cp 007h		;8b6f
	jr z,cuadro_clasificacion		;8b71
	ld bc,(0e2e1h)		;8b73   ; la cuenta larga
	dec bc			;8b77   ; un cuadro menos
	ld (0e2e1h),bc		;8b78   ; la cuenta larga
	ld a,b			;8b7c
	or c			;8b7d
	jr nz,cuadro_clasificacion		;8b7e
empieza_demo:
	call borra_campo		;8b80   ; borra el campo
	call marcador		;8b83   ; los marcadores
	call quita_objetos		;8b86   ; fuera los objetos
	xor a			;8b89
	ld (0e29ah),a		;8b8a   ; juega el primero
	ld hl,08dcah		;8b8d   ; la lista de pulsaciones
	ld (0e29dh),hl		;8b90   ; por donde va la demostracion
	inc hl			;8b93
	ld a,(hl)			;8b94
	ld (0e2a4h),a		;8b95   ; los cuadros que le quedan a esa pulsacion de la demostracion
	call prepara_demo		;8b98   ; la fase 33, que solo sale aqui
	ld de,0398bh		;8b9b
	ld hl,08dc0h		;8b9e   ; "game over"
	call pon_texto		;8ba1
bucle_demo:
	call cuadro		;8ba4
	ld a,(0e2c4h)		;8ba7   ; con otra cosa que cero, ni fondo ni oleadas
	or a			;8baa
	call z,avanza_fondo		;8bab   ; el fondo
	ld a,(0e2b9h)		;8bae   ; con otra cosa que cero no hay choques
	or a			;8bb1
	call z,choques		;8bb2   ; los choques
	call saca_oleada		;8bb5   ; las oleadas
	call mando_de_la_demo		;8bb8   ; el mando sale de la lista
	call mueve_objetos		;8bbb   ; los objetos
	call parpadea_estrellas		;8bbe
	call avisa_barrera		;8bc1
	call lee_los_dos		;8bc4   ; los botones de verdad
	call mira_clave		;8bc7   ; la clave del modo de prueba
	ld a,(0e293h)		;8bca   ; los botones: a cero, apretado
	cpl			;8bcd   ; apretado es cero
	and 01fh		;8bce   ; cualquiera
	jp nz,muestra_titulo		;8bd0   ; al titulo
	ld hl,0e2d0h		;8bd3   ; lo que ha pasado: 0, muerto; 1, fin; 2, acabada la lista; 3, fuera la musica; 4, fase hecha; 5, contada la barrera
	bit 0,(hl)		;8bd6   ; ha muerto
	jp nz,acaba_demo		;8bd8
	bit 4,(hl)		;8bdb   ; o ha acabado la fase
	jp z,bucle_demo		;8bdd
acaba_demo:
	call quita_objetos		;8be0   ; fuera los objetos
	call pinta_sprites		;8be3   ; y sus sprites
	call silencio		;8be6
	call emblema		;8be9   ; el emblema de SEGA
	jp muestra_titulo		;8bec   ; y otra vez el titulo
mando_de_la_demo:		; Parejas: botones y cuadros
	ld hl,(0e29dh)		;8bef   ; por donde va la demostracion
	ld b,(hl)			;8bf2   ; los botones
	ld a,(0e2a4h)		;8bf3   ; los cuadros que le quedan a esa pulsacion de la demostracion
	dec a			;8bf6   ; un cuadro menos
	jr z,pulsacion_siguiente		;8bf7
	ld (0e2a4h),a		;8bf9   ; los cuadros que le quedan a esa pulsacion de la demostracion
	jr pone_pulsacion		;8bfc
pulsacion_siguiente:
	inc hl			;8bfe
	inc hl			;8bff
	ld (0e29dh),hl		;8c00   ; por donde va la demostracion
	inc hl			;8c03
	ld a,(hl)			;8c04
	cp 0ffh		;8c05   ; el final de la lista
	jr nz,guarda_cuadros		;8c07
	ld hl,08dcah		;8c09   ; desde el principio
	ld (0e29dh),hl		;8c0c   ; por donde va la demostracion
	inc hl			;8c0f
	ld a,(hl)			;8c10
guarda_cuadros:
	ld (0e2a4h),a		;8c11   ; los cuadros que le quedan a esa pulsacion de la demostracion
pone_pulsacion:
	ld hl,0e293h		;8c14   ; los botones: a cero, apretado
	ld (hl),b			;8c17
	jp direccion_a_numero		;8c18   ; y de ahi sale la direccion
prepara_demo:
	xor a			;8c1b   ; a cero lo de la fase
	ld (0e2d3h),a		;8c1c   ; los cuadros que faltan para la proxima oleada
	ld (0e2d2h),a		;8c1f   ; por donde va la lista de premios
	ld (0e2d0h),a		;8c22   ; lo que ha pasado: 0, muerto; 1, fin; 2, acabada la lista; 3, fuera la musica; 4, fase hecha; 5, contada la barrera
	ld (0e2abh),a		;8c25   ; los derribos desde el ultimo premio
	ld (0e291h),a		;8c28   ; el arma
	ld (0e2a7h),a		;8c2b   ; la casilla encendida de la barra FIRE
	ld (0e29bh),a		;8c2e   ; cuantos objetos hay (en el modo de prueba, el sonido elegido)
	ld (0e2c4h),a		;8c31   ; con otra cosa que cero, ni fondo ni oleadas
	ld (0e290h),a		;8c34   ; los huecos de disparo ocupados, un bit cada uno
	ld (0e2b9h),a		;8c37   ; con otra cosa que cero no hay choques
	inc a			;8c3a   ; y a uno lo que cuenta hacia atras
	ld (0e2c8h),a		;8c3b   ; las veces que le quedan al grupo
	ld (0e2c9h),a		;8c3e   ; los que le quedan al grupo
	ld (0e2c6h),a		;8c41   ; las veces que se repite cada grupo
	ld (0e2c7h),a		;8c44   ; cuantos lleva cada grupo
	ld (0e2d3h),a		;8c47   ; los cuadros que faltan para la proxima oleada
	ld (0e004h),a		;8c4a   ; la nave, tipo 1
	ld a,020h		;8c4d   ; la fase 33
	call lista_de_la_fase_a		;8c4f
	ld hl,0428bh		;8c52
	call salta_por_tabla		;8c55   ; sus dibujos de enemigos
	ld a,020h		;8c58   ; la barrera llena
	ld (0e2adh),a		;8c5a   ; la barrera, de 0 a 32
	call pinta_barrera		;8c5d
	ld a,002h		;8c60   ; el escenario 2
	ld (0e2bbh),a		;8c62   ; el escenario
	call dibujos_del_fondo		;8c65
	ld a,002h		;8c68
	ld hl,0426fh		;8c6a
	call salta_por_tabla		;8c6d
	ld a,0f1h		;8c70   ; vacia la cola: la musica del escenario no llega a empezar
	jp pide_sonido		;8c72

; ----------------------------------------------------------------------
; DATOS textos_menu: "GAME START", "CONTINUE", la linea de SEGA (con su
;   columna delante), las cinco filas del letrero y "1play push 1 key", "2play
;   push 2 key" y "or"
;   0x8c75..0x8d3d  (200 bytes)
DATA_textos_menu:
	defb 00ah,047h,041h,04dh,045h,020h,053h,054h,041h,052h,054h,008h,043h,04fh,04eh,054h	; 8c75  .GAME START.CONT
	defb 049h,04eh,055h,045h,004h,019h,04fh,052h,049h,047h,049h,04eh,041h,04ch,020h,047h	; 8c85  INUE..ORIGINAL G
	defb 041h,04dh,045h,020h,040h,020h,053h,045h,047h,041h,020h,031h,039h,038h,036h,008h	; 8c95  AME @ SEGA 1986.
	defb 014h,080h,081h,081h,081h,081h,081h,081h,081h,081h,081h,081h,081h,081h,081h,081h	; 8ca5  ................
	defb 081h,081h,081h,081h,082h,008h,013h,083h,084h,085h,086h,087h,088h,089h,08ah,08bh	; 8cb5  ................
	defb 08ch,08dh,08eh,08fh,085h,020h,090h,091h,085h,085h,007h,014h,092h,093h,094h,095h	; 8cc5  ..... ..........
	defb 096h,097h,098h,099h,09ah,09bh,09ch,09dh,09eh,09fh,0a0h,0a1h,0a2h,0a3h,0a4h,0a5h	; 8cd5  ................
	defb 007h,014h,0a6h,0a7h,0a8h,0a9h,0aah,0abh,0ach,0adh,0a8h,0aeh,0afh,0abh,0b0h,0b1h	; 8ce5  ................
	defb 0b2h,0b3h,0b4h,0b5h,0b6h,0b7h,007h,013h,0b8h,0b9h,0bah,0bbh,0bch,0bdh,0beh,0bfh	; 8cf5  ................
	defb 0c0h,0c1h,0c2h,0c3h,0c4h,0c5h,0c6h,0c7h,0c8h,0c9h,0cah,014h,020h,020h,020h,031h	; 8d05  ............   1
	defb 070h,06ch,061h,079h,020h,020h,070h,075h,073h,068h,020h,031h,020h,06bh,065h,079h	; 8d15  play  push 1 key
	defb 014h,020h,020h,020h,032h,070h,06ch,061h,079h,020h,020h,070h,075h,073h,068h,020h	; 8d25  .   2play  push 
	defb 032h,020h,06bh,065h,079h,002h,06fh,072h	; 8d35  2 key.or

; ======================================================================
; CODIGO 0x8d3d..0x8d80  (67 bytes)
; ======================================================================


mira_clave:		; La clave del modo de prueba: diez direcciones, soltando o cambiando entre una y otra
	ld a,(0e2a8h)		;8d3d   ; cuantas direcciones de la clave van bien
	bit 7,a		;8d40   ; bit 7: la ultima sigue apretada
	jr nz,espera_soltar_clave		;8d42
	ld e,a			;8d44
	ld d,000h		;8d45
	ld hl,08d80h		;8d47   ; la clave
	add hl,de			;8d4a
	ld a,(0e28dh)		;8d4b   ; la direccion apretada: 4, ninguna
	cp 004h		;8d4e   ; quieto no estropea nada
	ret z			;8d50
	cp (hl)			;8d51   ; es la que toca
	jr z,una_bien		;8d52
	xor a			;8d54   ; una mala: desde el principio
	ld (0e2a8h),a		;8d55   ; cuantas direcciones de la clave van bien
	ret			;8d58
una_bien:
	ld a,(0e2a8h)		;8d59   ; cuantas direcciones de la clave van bien
	inc a			;8d5c   ; a la decima
	cp 00ah		;8d5d
	jp z,modo_de_prueba		;8d5f   ; el modo de prueba; no vuelve
	set 7,a		;8d62   ; hasta que se suelte
	ld (0e2a8h),a		;8d64   ; cuantas direcciones de la clave van bien
	ret			;8d67
espera_soltar_clave:
	res 7,a		;8d68
	dec a			;8d6a   ; la que se acaba de dar
	ld e,a			;8d6b
	ld d,000h		;8d6c
	ld hl,08d80h		;8d6e
	add hl,de			;8d71
	ld a,(0e28dh)		;8d72   ; la direccion apretada: 4, ninguna
	cp (hl)			;8d75   ; sigue apretada
	ret z			;8d76
	ld a,(0e2a8h)		;8d77   ; cuantas direcciones de la clave van bien
	res 7,a		;8d7a   ; ya se ha soltado
	ld (0e2a8h),a		;8d7c   ; cuantas direcciones de la clave van bien
	ret			;8d7f

; ----------------------------------------------------------------------
; DATOS clave: Derecha, derecha, izquierda, izquierda, arriba, abajo,
;   izquierda, abajo, abajo, abajo (7, derecha; 1, izquierda; 5, arriba; 3,
;   abajo)
;   0x8d80..0x8d8a  (10 bytes)
DATA_clave:
	defb 007h,007h,001h,001h,005h,003h,001h,003h,003h,003h	; 8d80  ..........

; ======================================================================
; CODIGO 0x8d8a..0x8dc0  (54 bytes)
; ======================================================================


mira_empezar:		; Z a uno si se empieza: 1 o disparo del primero, un jugador; 2 o disparo del segundo, dos
	ld a,(0e293h)		;8d8a   ; los botones: a cero, apretado
	bit 6,a		;8d8d   ; el disparo del primero
	jr z,empieza_uno		;8d8f
	bit 4,a		;8d91   ; el del segundo
	jr z,empieza_dos		;8d93
	xor a			;8d95   ; la fila 0 del teclado
	call 00141h		;8d96   ; BIOS SNSMAT - Returns the value of the specified line from the keyboard matrix
	bit 1,a		;8d99   ; el 1
	jr z,empieza_uno		;8d9b
	bit 2,a		;8d9d   ; el 2
	jr z,empieza_dos		;8d9f
	xor a			;8da1   ; suelto: ya vale otra vez
	ld (0e2b3h),a		;8da2   ; para que un boton apretado valga una vez
	or 0ffh		;8da5   ; no
	ret			;8da7
empieza_uno:
	ld a,(0e2b3h)		;8da8   ; para que un boton apretado valga una vez
	or a			;8dab
	ret nz			;8dac   ; el boton no se ha soltado desde la ultima vez
	ld (0e29ah),a		;8dad   ; un jugador
	inc a			;8db0
	ld (0e2b3h),a		;8db1   ; para que un boton apretado valga una vez
	xor a			;8db4   ; si
	ret			;8db5
empieza_dos:
	call empieza_uno		;8db6
	ret nz			;8db9
	ld a,003h		;8dba   ; empieza el primero, y son dos
	ld (0e29ah),a		;8dbc   ; bit 0, juega el segundo; bit 1, son dos jugadores
	ret			;8dbf

; ----------------------------------------------------------------------
; DATOS texto_demo: "game over"
;   0x8dc0..0x8dca  (10 bytes)
DATA_texto_demo:
	defb 009h,067h,061h,06dh,065h,020h,06fh,076h,065h,072h	; 8dc0  .game over

; ----------------------------------------------------------------------
; DATOS pulsaciones_demo: La partida de la demostracion: botones (a cero,
;   apretado) y cuadros; un 0xFF donde irian los cuadros acaba
;   0x8dca..0x8fd8  (526 bytes)
DATA_pulsaciones_demo:
	defb 0ffh,001h,0fdh,022h,0ffh,006h,0e7h,005h,0efh,007h,0ffh,006h,0feh,032h,0fah,013h	; 8dca  ...".........2..
	defb 0eah,004h,0ebh,003h,0fbh,007h,0ebh,001h,0efh,008h,0ffh,002h,0fdh,01bh,0f5h,008h	; 8dda  ................
	defb 0f7h,002h,0e7h,004h,0f7h,004h,0f5h,002h,0fdh,001h,0ffh,006h,0efh,002h,0e7h,001h	; 8dea  ................
	defb 0e6h,002h,0f6h,003h,0feh,004h,0f6h,002h,0e6h,004h,0f6h,002h,0f7h,005h,0e7h,001h	; 8dfa  ................
	defb 0efh,005h,0ffh,007h,0efh,005h,0ffh,003h,0feh,005h,0eeh,007h,0feh,001h,0ffh,004h	; 8e0a  ................
	defb 0f7h,003h,0e7h,005h,0f7h,008h,0efh,005h,0ffh,006h,0efh,006h,0edh,003h,0fdh,003h	; 8e1a  ................
	defb 0ffh,004h,0efh,008h,0ffh,006h,0fbh,002h,0ebh,007h,0fbh,008h,0ebh,009h,0fbh,007h	; 8e2a  ................
	defb 0ebh,007h,0fbh,008h,0efh,007h,0f7h,008h,0e7h,007h,0f7h,007h,0e7h,003h,0efh,003h	; 8e3a  ................
	defb 0ffh,008h,0efh,002h,0ebh,004h,0fbh,002h,0ffh,004h,0f7h,003h,0e7h,004h,0efh,001h	; 8e4a  ................
	defb 0ffh,008h,0efh,005h,0ffh,004h,0fbh,004h,0efh,006h,0f7h,004h,0ffh,002h,0efh,005h	; 8e5a  ................
	defb 0ebh,001h,0fbh,007h,0ebh,006h,0fbh,006h,0fdh,001h,0edh,005h,0fdh,003h,0ffh,002h	; 8e6a  ................
	defb 0f7h,004h,0e7h,008h,0f7h,007h,0e7h,001h,0efh,001h,0edh,004h,0fdh,005h,0ffh,001h	; 8e7a  ................
	defb 0fbh,003h,0ebh,004h,0eeh,003h,0feh,009h,0eeh,004h,0eah,001h,0fah,00ah,0eah,006h	; 8e8a  ................
	defb 0feh,009h,0eeh,006h,0feh,001h,0f6h,002h,0f7h,005h,0e7h,005h,0f7h,007h,0e7h,005h	; 8e9a  ................
	defb 0f7h,003h,0ffh,004h,0efh,003h,0ffh,007h,0efh,003h,0ffh,006h,0efh,003h,0ffh,006h	; 8eaa  ................
	defb 0efh,004h,0ffh,001h,0fbh,005h,0ebh,003h,0fbh,007h,0ebh,003h,0fbh,007h,0ebh,003h	; 8eba  ................
	defb 0fbh,003h,0ffh,003h,0efh,004h,0f7h,006h,0e7h,004h,0f7h,007h,0e7h,003h,0f7h,007h	; 8eca  ................
	defb 0e7h,004h,0f7h,007h,0e7h,005h,0f7h,003h,0ffh,005h,0efh,00bh,0ffh,003h,0efh,00dh	; 8eda  ................
	defb 0ffh,004h,0efh,00bh,0ffh,003h,0fbh,001h,0ebh,005h,0efh,001h,0ffh,002h,0efh,005h	; 8eea  ................
	defb 0ffh,002h,0fbh,001h,0ebh,00eh,0fbh,002h,0ebh,011h,0fbh,00bh,0ebh,009h,0fbh,003h	; 8efa  ................
	defb 0ffh,003h,0efh,006h,0ffh,006h,0efh,006h,0ffh,006h,0efh,004h,0ffh,00dh,0efh,005h	; 8f0a  ................
	defb 0e7h,003h,0f7h,006h,0e7h,004h,0efh,002h,0ffh,007h,0efh,004h,0ebh,001h,0fbh,006h	; 8f1a  ................
	defb 0ebh,005h,0fbh,004h,0ffh,002h,0efh,003h,0edh,002h,0fdh,006h,0edh,005h,0fdh,008h	; 8f2a  ................
	defb 0edh,002h,0fdh,006h,0ffh,001h,0efh,005h,0ffh,005h,0efh,005h,0ffh,006h,0efh,005h	; 8f3a  ................
	defb 0ffh,007h,0efh,004h,0ffh,004h,0fdh,008h,0fdh,001h,0ffh,004h,0f7h,003h,0e7h,004h	; 8f4a  ................
	defb 0f7h,007h,0e7h,004h,0f7h,007h,0e7h,004h,0f7h,007h,0e7h,004h,0f7h,008h,0e7h,005h	; 8f5a  ................
	defb 0f7h,012h,0ffh,004h,0fbh,00dh,0ffh,001h,0feh,004h,0eeh,001h,0feh,003h,0eeh,002h	; 8f6a  ................
	defb 0efh,001h,0ffh,005h,0efh,003h,0edh,003h,0fdh,006h,0edh,007h,0ffh,002h,0efh,002h	; 8f7a  ................
	defb 0ffh,003h,0efh,002h,0ebh,004h,0fbh,001h,0ebh,004h,0fbh,002h,0ebh,006h,0fbh,002h	; 8f8a  ................
	defb 0ebh,002h,0fbh,004h,0ebh,005h,0fbh,001h,0ebh,003h,0fbh,002h,0ffh,002h,0efh,003h	; 8f9a  ................
	defb 0e7h,003h,0f7h,002h,0e7h,001h,0f7h,004h,0e7h,005h,0f7h,002h,0e7h,004h,0f7h,003h	; 8faa  ................
	defb 0e7h,005h,0f7h,001h,0e7h,005h,0f7h,002h,0e7h,006h,0f7h,001h,0e7h,004h,0f7h,002h	; 8fba  ................
	defb 0e7h,001h,0efh,005h,0ebh,005h,0fbh,00ah,0efh,001h,0ffh,001h,0ffh,0ffh	; 8fca  ..............

; ======================================================================
; CODIGO 0x8fd8..0x90d9  (257 bytes)
; ======================================================================



; ----------------------------------------------------------------------
; ===== INTERRUPCION =====
; ----------------------------------------------------------------------
interrupcion:		; El gancho H.KEYI: la musica, y vuelve sin pasar por el resto de la BIOS
	pop af			;8fd8   ; la direccion de vuelta a la BIOS, fuera
	call 0013eh		;8fd9   ; BIOS RDVDP - Reads VDP status register | lee el estado del VDP: atendida
	call musica		;8fdc   ; la musica
	pop ix		;8fdf   ; los registros que ha guardado la BIOS
	pop iy		;8fe1
	pop af			;8fe3
	pop bc			;8fe4
	pop de			;8fe5
	pop hl			;8fe6
	ex af,af'			;8fe7
	exx			;8fe8
	pop af			;8fe9
	pop bc			;8fea
	pop de			;8feb
	pop hl			;8fec
	ei			;8fed
	ret			;8fee
pinta_sprites:		; Las 28 fichas a la tabla de sprites, desde el quinto; en un cuadro por delante y en el siguiente por detras, para que no se pierdan siempre los mismos
	ld de,03b10h		;8fef   ; el quinto sprite: los cuatro primeros tapan el marcador
	ld bc,0001ch		;8ff2   ; hacia delante
	ld hl,0e000h		;8ff5   ; desde la nave
	ld a,(0e28bh)		;8ff8   ; un cuadro si y otro no
	inc a			;8ffb
	ld (0e28bh),a		;8ffc   ; cuenta los cuadros, para ver en que orden van los sprites
	and 001h		;8fff   ; los impares
	jp z,manda_sprites		;9001
	ld bc,0ffe4h		;9004   ; hacia atras
	ld hl,0e2f4h		;9007   ; desde la punta de la nave
manda_sprites:
	push bc			;900a
	ld a,01ch		;900b   ; 28
un_sprite:
	ld bc,00004h		;900d   ; altura, columna, dibujo y color
	push hl			;9010
	push de			;9011
	push af			;9012
	call 0005ch		;9013   ; BIOS LDIRVM - Block transfers to VRAM from memory
	pop af			;9016
	pop de			;9017
	pop hl			;9018
	pop bc			;9019
	push bc			;901a
	add hl,bc			;901b
	ld bc,00004h		;901c
	ex de,hl			;901f
	add hl,bc			;9020
	ex de,hl			;9021
	dec a			;9022
	jp nz,un_sprite		;9023   ; el siguiente
	pop bc			;9026
	ld a,(00007h)		;9027   ; el puerto del VDP, de la BIOS
	ld c,a			;902a
	ld a,0d0h		;902b   ; 208 detras del ultimo: no hay mas sprites
	out (c),a		;902d
parpadeo:
	ld hl,0e297h		;902f   ; los cuadros que faltan para el parpadeo
	dec (hl)			;9032
	ret nz			;9033   ; cada ocho cuadros
	ld a,(0e299h)		;9034   ; el parpadeo: 0 o 0x20
	xor 020h		;9037   ; cambia
	ld (0e299h),a		;9039   ; el parpadeo: 0 o 0x20
	ld (hl),008h		;903c   ; otros ocho
	ret			;903e

; ----------------------------------------------------------------------
; ===== DIRECCIONES =====
; ----------------------------------------------------------------------
apunta_a_la_nave:		; La velocidad para ir de IX a la nave
	ld a,(0e000h)		;903f   ; la altura de la nave
	ld (0e289h),a		;9042   ; la altura a la que se apunta
	ld a,(0e001h)		;9045   ; la columna de la nave
	ld (0e28ah),a		;9048   ; la columna a la que se apunta
apunta_a:		; La velocidad para ir de IX al punto que se diga: dieciseis direcciones
	ld iy,0e2a6h		;904b   ; hacia que cuadrante se apunta
	ld (iy+000h),000h		;904f   ; ningun cuadrante
	ld a,(0e289h)		;9053   ; la altura a la que se apunta
	sub (ix+000h)		;9056   ; cuanto le falta en alto
	jp nc,alto_no_cero		;9059
	neg		;905c   ; hacia arriba
	set 2,(iy+000h)		;905e   ; su altura
alto_no_cero:
	jp nz,distancia_a_lo_ancho		;9062
	inc a			;9065   ; que no sea cero
distancia_a_lo_ancho:
	ld c,a			;9066
	ld a,(0e28ah)		;9067   ; la columna a la que se apunta
	sub (ix+001h)		;906a   ; cuanto le falta a lo ancho
	jp nc,ancho_no_cero		;906d
	neg		;9070   ; hacia la izquierda
	set 3,(iy+000h)		;9072   ; su altura
ancho_no_cero:
	jp nz,cual_es_mayor		;9076
	inc a			;9079   ; que no sea cero
cual_es_mayor:
	cp c			;907a
	jp c,cociente		;907b
	ld b,a			;907e   ; el menor, a dividir
	ld a,c			;907f
	ld c,b			;9080
	set 4,(iy+000h)		;9081   ; mas a lo ancho que en alto... o al reves
cociente:
	ld h,a			;9085   ; el menor por 256
	ld l,000h		;9086
	ld e,c			;9088   ; entre el mayor
	call divide		;9089
	ld a,l			;908c
	ld hl,090d9h		;908d   ; tres limites
	ld b,003h		;9090   ; cuatro tramos por octante
busca_tramo:
	cp (hl)			;9092
	jr c,tramo		;9093
	inc hl			;9095
	djnz busca_tramo		;9096
tramo:
	ld a,b			;9098
	or (iy+000h)		;9099   ; y el octante
	ld e,a			;909c
	ld d,000h		;909d
	ld hl,090dch		;909f   ; la direccion
	add hl,de			;90a2
	ld e,(hl)			;90a3
	bit 0,(ix+007h)		;90a4   ; ¿al apuntar, que solo le digan la direccion?
	ret nz			;90a8   ; solo querian saberla
velocidad_de_direccion:		; La velocidad de la direccion E, tantas veces como diga +9
	ex de,hl			;90a9   ; cuatro bytes por direccion
	add hl,hl			;90aa
	add hl,hl			;90ab
	ld de,090fch		;90ac
	add hl,de			;90af
	ld e,(hl)			;90b0
	inc hl			;90b1
	ld d,(hl)			;90b2
	inc hl			;90b3
	ld c,(hl)			;90b4
	inc hl			;90b5
	ld b,(hl)			;90b6
	push bc			;90b7   ; la horizontal
	ld hl,00000h		;90b8
	push hl			;90bb
	exx			;90bc
	pop hl			;90bd
	pop de			;90be
	ld b,(ix+009h)		;90bf   ; el multiplicador
suma_velocidad:
	add hl,de			;90c2   ; la horizontal
	exx			;90c3
	add hl,de			;90c4   ; y la vertical
	exx			;90c5
	djnz suma_velocidad		;90c6
	ex de,hl			;90c8
	ld (ix+00ch),e		;90c9   ; a lo ancho
	ld (ix+00dh),d		;90cc   ; la velocidad horizontal
	exx			;90cf
	ex de,hl			;90d0
	ld (ix+00ah),e		;90d1   ; y en alto
	ld (ix+00bh),d		;90d4   ; la velocidad vertical
	exx			;90d7
	ret			;90d8

; ----------------------------------------------------------------------
; DATOS limites_direccion: Los tres cocientes que separan una direccion de
;   otra
;   0x90d9..0x90dc  (3 bytes)
DATA_limites_direccion:
	defb 032h,06ah,0abh	; 90d9

; ----------------------------------------------------------------------
; DATOS direccion_por_octante: La direccion, de 0 a 15, segun el tramo y el
;   octante
;   0x90dc..0x90fc  (32 bytes)
DATA_direccion_por_octante:
	defb 002h,003h,003h,004h	; 90dc
	defb 00eh,00dh,00dh,00ch	; 90e0
	defb 006h,005h,005h,004h	; 90e4
	defb 00ah,00bh,00bh,00ch	; 90e8
	defb 002h,001h,001h,000h	; 90ec
	defb 00eh,00fh,00fh,000h	; 90f0
	defb 006h,007h,007h,008h	; 90f4
	defb 00ah,009h,009h,008h	; 90f8

; ----------------------------------------------------------------------
; DATOS velocidades: Las dieciseis direcciones: velocidad vertical y
;   horizontal, 256 es un punto por cuadro. La 0 es a la derecha y giran como
;   las agujas del reloj
;   0x90fc..0x913c  (64 bytes)
DATA_velocidades:
	defw 00000h,00100h	; 90fc
	defw 00061h,000ech	; 9100
	defw 000b5h,000b5h	; 9104
	defw 000ech,00061h	; 9108
	defw 00100h,00000h	; 910c
	defw 000ech,0ff9fh	; 9110
	defw 000b5h,0ff4bh	; 9114
	defw 00061h,0ff14h	; 9118
	defw 00000h,0ff00h	; 911c
	defw 0ff9fh,0ff14h	; 9120
	defw 0ff4bh,0ff4bh	; 9124
	defw 0ff14h,0ff9fh	; 9128
	defw 0ff00h,00000h	; 912c
	defw 0ff14h,00061h	; 9130
	defw 0ff4bh,000b5h	; 9134
	defw 0ff9fh,000ech	; 9138

; ======================================================================
; CODIGO 0x913c..0x92c6  (394 bytes)
; ======================================================================


tira_vertical:		; Acerca la velocidad vertical hacia la altura +15, a tirones de +17
	ld b,(ix+009h)		;913c   ; tantos tirones como el multiplicador
un_tiron:
	ld a,(ix+015h)		;913f   ; la altura a la que tira
	ld e,(ix+00ah)		;9142   ; la velocidad vertical, fraccion
	ld d,(ix+00bh)		;9145   ; la velocidad vertical
	ex de,hl			;9148
	ld d,000h		;9149
	ld e,(ix+017h)		;914b   ; el tiron vertical
	cp (ix+000h)		;914e   ; ya esta a esa altura
	jr z,otro_tiron		;9151
	jr c,tira_arriba		;9153   ; esta por debajo: hacia arriba
	add hl,de			;9155   ; esta por encima: hacia abajo
guarda_tiron:
	ex de,hl			;9156
	ld (ix+00ah),e		;9157   ; la velocidad vertical, fraccion
	ld (ix+00bh),d		;915a   ; la velocidad vertical
otro_tiron:
	djnz un_tiron		;915d
	ret			;915f
tira_arriba:
	or a			;9160
	sbc hl,de		;9161
	jr guarda_tiron		;9163
tira_horizontal:		; Lo mismo hacia la columna +16, a tirones de +18
	ld b,(ix+009h)		;9165   ; tantos tirones como el multiplicador
un_tiron_h:
	ld a,(ix+016h)		;9168   ; la columna a la que tira
	ld d,(ix+00dh)		;916b   ; la velocidad horizontal
	ld e,(ix+00ch)		;916e   ; la velocidad horizontal, fraccion
	ex de,hl			;9171
	ld d,000h		;9172
	ld e,(ix+018h)		;9174   ; el tiron horizontal
	cp (ix+001h)		;9177   ; ya esta en esa columna
	jr z,otro_tiron_h		;917a
	jr c,tira_izquierda		;917c   ; esta mas a la derecha
	add hl,de			;917e   ; esta mas a la izquierda
guarda_tiron_h:
	ex de,hl			;917f
	ld (ix+00dh),d		;9180   ; la velocidad horizontal
	ld (ix+00ch),e		;9183   ; la velocidad horizontal, fraccion
	jr otro_tiron_h		;9186
tira_izquierda:
	or a			;9188
	sbc hl,de		;9189
	jr guarda_tiron_h		;918b
otro_tiron_h:
	djnz un_tiron_h		;918d
	ret			;918f

; ----------------------------------------------------------------------
; ===== ACABAR LA FASE Y ACABAR LA PARTIDA =====
; ----------------------------------------------------------------------
mira_fin_de_fase:		; Acabada la lista de oleadas: el fuerte, o el recuento
	ld hl,0e2d0h		;9190   ; lo que ha pasado: 0, muerto; 1, fin; 2, acabada la lista; 3, fuera la musica; 4, fase hecha; 5, contada la barrera
	bit 5,(hl)		;9193   ; ya se ha contado la barrera
	ret nz			;9195
	bit 3,(hl)		;9196   ; ya esta la musica fuera
	jr nz,espera_vacio		;9198
	bit 2,(hl)		;919a   ; aun quedan oleadas
	ret z			;919c
	set 3,(hl)		;919d
	ld a,0f5h		;919f   ; la musica se apaga poco a poco
	call pide_sonido		;91a1
	ld a,080h		;91a4   ; 128 cuadros, y el fondo se para
	ld (0e2c4h),a		;91a6   ; con otra cosa que cero, ni fondo ni oleadas
espera_vacio:
	ld hl,0e2c4h		;91a9   ; con otra cosa que cero, ni fondo ni oleadas
	dec (hl)			;91ac
	ret nz			;91ad   ; aun no
	inc (hl)			;91ae   ; se queda a uno: se mira en cada cuadro
	ld a,(0e2e7h)		;91af   ; las bocas del fuerte que quedan
	or a			;91b2   ; ninguna boca en pie: 0x91D8
	jr z,recuento		;91b3
	ld a,(0e29bh)		;91b5   ; cuantos objetos hay (en el modo de prueba, el sonido elegido)
	or a			;91b8   ; aun hay enemigos
	ret nz			;91b9
	ld a,(0e2d4h)		;91ba   ; la fase, desde cero
	ld b,a			;91bd
	inc a			;91be   ; cada cuatro fases
	and 003h		;91bf
	jr nz,recuento		;91c1   ; las demas, al recuento: 0x91D8
	ld a,b			;91c3
	srl a		;91c4   ; fase entre cuatro: el fuerte
	srl a		;91c6
	call monta_fuerte		;91c8
	ld a,0c8h		;91cb   ; 200 cuadros antes de que entre
	ld (0e2e4h),a		;91cd   ; la espera antes del fuerte
	ld a,007h		;91d0   ; el sonido 7
	jp pide_sonido		;91d2
resto_de_mira:		; Dos instrucciones a las que no llega nadie
	cp 001h		;91d5
	ret nz			;91d7
recuento:		; Los puntos de la barrera, y la nave se va
	call premio_barrera		;91d8   ; los puntos
	ld a,065h		;91db   ; tipo 0x65, la nave que se va
	ld (0e004h),a		;91dd   ; el tipo de la nave
	ld hl,0e2d0h		;91e0   ; lo que ha pasado: 0, muerto; 1, fin; 2, acabada la lista; 3, fuera la musica; 4, fase hecha; 5, contada la barrera
	set 5,(hl)		;91e3
	ld a,001h		;91e5   ; a uno lo que cuenta hacia atras
	ld (0e2c8h),a		;91e7   ; las veces que le quedan al grupo
	ld (0e2c9h),a		;91ea   ; los que le quedan al grupo
	ld (0e2c6h),a		;91ed   ; las veces que se repite cada grupo
	ld (0e2c7h),a		;91f0   ; cuantos lleva cada grupo
	ret			;91f3
mira_muerte:
	ld hl,0e2d0h		;91f4   ; lo que ha pasado: 0, muerto; 1, fin; 2, acabada la lista; 3, fuera la musica; 4, fase hecha; 5, contada la barrera
	bit 0,(hl)		;91f7
	ret z			;91f9   ; sigue viva
	call silencio		;91fa
	ld b,096h		;91fd   ; 150 cuadros
espera_muerte:
	push bc			;91ff
	call cuadro		;9200
	pop bc			;9203
	djnz espera_muerte		;9204
	call quita_objetos		;9206   ; fuera los objetos
	call pinta_sprites		;9209
	call borra_campo		;920c
	ld a,(0e2d4h)		;920f   ; la fase, desde cero
	cp 01fh		;9212   ; en la fase 32
	jr nz,record_nuevo		;9214   ; en las demas se sigue por donde iba la lista
	ld a,(0e2c5h)		;9216   ; las vidas
	dec a			;9219   ; y quedando vidas
	jr z,record_nuevo		;921a
	ld de,03984h		;921c
	ld hl,092d6h		;921f   ; "ZAP TO START OF ACT32!!"
	call pon_texto		;9222
	ld e,014h		;9225   ; 20 esperas
	call espera_e		;9227
	call lista_de_la_fase		;922a   ; la lista, desde el principio
	ld hl,0428bh		;922d
	call salta_por_tabla		;9230   ; sus dibujos de enemigos
	ld a,001h		;9233   ; solo queda apuntado que ha muerto
	ld (0e2d0h),a		;9235   ; lo que ha pasado: 0, muerto; 1, fin; 2, acabada la lista; 3, fuera la musica; 4, fase hecha; 5, contada la barrera
	xor a			;9238
	ld (0e2c4h),a		;9239   ; con otra cosa que cero, ni fondo ni oleadas
record_nuevo:
	call puntos_menos_record		;923c
	jr c,quita_vida		;923f
	ld hl,0e2c0h		;9241   ; los puntos, al record
	ld de,0e2b5h		;9244   ; el record
	ld bc,00003h		;9247
	ldir		;924a
quita_vida:
	ld hl,0e2c5h		;924c   ; las vidas
	dec (hl)			;924f
	ret nz			;9250   ; quedan vidas
fin_de_partida:		; GAME OVER, y a la clasificacion si se entra
	ld a,002h		;9251
	ld (0e2d0h),a		;9253   ; lo que ha pasado: 0, muerto; 1, fin; 2, acabada la lista; 3, fuera la musica; 4, fase hecha; 5, contada la barrera
	xor a			;9256
	ld hl,02f00h		;9257   ; los colores de las letras E0 a E6
	ld bc,00038h		;925a   ; siete letras
	call 00056h		;925d   ; BIOS FILVRM - Fills VRAM with value
	ld hl,092c6h		;9260   ; "GAME OVER"
	ld de,0396bh		;9263
	call pon_texto		;9266
	call silencio		;9269
	ld hl,0e29ah		;926c   ; bit 0, juega el segundo; bit 1, son dos jugadores
	bit 1,(hl)		;926f
	jr z,letras_fin		;9271   ; un jugador
	bit 0,(hl)		;9273   ; cual de los dos
	jr nz,fin_del_segundo		;9275
	ld hl,042c0h		;9277   ; "player=1"
	jr pinta_quien_acaba		;927a
fin_del_segundo:
	ld hl,042c9h		;927c   ; "player=2"
pinta_quien_acaba:
	ld de,0392bh		;927f
	call pon_texto		;9282
letras_fin:
	ld a,002h		;9285   ; el sonido 2
	call pide_sonido		;9287
	ld de,092d0h		;928a   ; seis colores
	ld hl,02f00h		;928d
	ld b,006h		;9290
un_color:
	push bc			;9292
	ld b,008h		;9293   ; ocho cuadros cada uno
cuadro_color:
	push bc			;9295
	push de			;9296
	push hl			;9297
	call cuadro		;9298
	pop hl			;929b
	pop de			;929c
	ld a,(de)			;929d
	ld bc,00038h		;929e
	call 00056h		;92a1   ; BIOS FILVRM - Fills VRAM with value
	pop bc			;92a4
	djnz cuadro_color		;92a5
	pop bc			;92a7
	inc de			;92a8
	djnz un_color		;92a9
	ld bc,001f4h		;92ab   ; 500 cuadros, o hasta que se dispare
	call espera_bc		;92ae
	call silencio		;92b1
	call musica		;92b4   ; que calle ya
	call clasifica		;92b7   ; la clasificacion
	call silencio		;92ba
	call musica		;92bd
	ld bc,00064h		;92c0   ; 100 cuadros
	jp espera_bc		;92c3

; ----------------------------------------------------------------------
; DATOS texto_fin: "GAME OVER" con sus propias letras
;   0x92c6..0x92d0  (10 bytes)
DATA_texto_fin:
	defb 009h,0e0h,0e1h,0e2h,0e3h,020h,0e4h,0e5h,0e3h,0e6h	; 92c6  ..... ....

; ----------------------------------------------------------------------
; DATOS colores_fin: Los seis colores por los que pasa
;   0x92d0..0x92d6  (6 bytes)
DATA_colores_fin:
	defb 000h,040h,050h,070h,0e0h,0f0h	; 92d0

; ----------------------------------------------------------------------
; DATOS texto_repetir: "ZAP TO START OF ACT32!!"
;   0x92d6..0x92ee  (24 bytes)
DATA_texto_repetir:
	defb 017h,05ah,041h,050h,020h,054h,04fh,020h,053h,054h,041h,052h,054h,020h,04fh,046h,020h,041h,043h,054h,033h,032h,03eh,03eh	; 92d6  .ZAP TO START OF ACT32>>

; ======================================================================
; CODIGO 0x92ee..0x94c9  (475 bytes)
; ======================================================================


clasifica:		; Mira si los puntos entran entre los cinco y pide las tres letras
	call cuadro_sin_sprites		;92ee
	ld hl,03d00h		;92f1   ; la guardada en la VRAM
	ld de,0e2ebh		;92f4   ; la clasificacion, desde la fase del primero
	ld bc,00025h		;92f7
	call 00059h		;92fa   ; BIOS LDIRMV - Block transfers to memory from VRAM | a la memoria
	ld hl,0e2c2h		;92fd   ; los puntos, por la cifra alta
	ld de,0e30ah		;9300   ; los del quinto
	ld c,005h		;9303   ; cinco puestos
mira_puesto:
	push hl			;9305
	push de			;9306
	ld b,003h		;9307   ; tres bytes
	call compara_puntos		;9309
	pop de			;930c
	pop hl			;930d
	jr c,mejor_que_este		;930e   ; mejor que este: a por el de encima
	ld a,c			;9310
	cp 005h		;9311   ; no llega ni al quinto
	jp nz,entra_en_puesto		;9313
	call ensena_clasificacion		;9316   ; la ensena, y ya
	ld bc,000c8h		;9319
	jp espera_bc		;931c
mejor_que_este:
	ld a,c			;931f
	cp 005h		;9320   ; el quinto se pierde
	jr z,sube_de_puesto		;9322
	push hl			;9324
	push bc			;9325
	push de			;9326
	dec de			;9327
	dec de			;9328
	ld hl,00008h		;9329   ; el de abajo
	add hl,de			;932c
	ld bc,00008h		;932d   ; ocho bytes
	ex de,hl			;9330
	ldir		;9331   ; baja un puesto
	pop de			;9333
	pop bc			;9334
	pop hl			;9335
sube_de_puesto:
	push bc			;9336
	ex de,hl			;9337
	ld bc,0fff8h		;9338   ; el de encima
	add hl,bc			;933b
	ex de,hl			;933c
	pop bc			;933d
	dec c			;933e
	jr nz,mira_puesto		;933f
	xor a			;9341
	jp entra_en_puesto		;9342
compara_puntos:		; Acarreo si HL gana o empata a DE
	ld a,(de)			;9345
	cp (hl)			;9346
	ret c			;9347
	ret nz			;9348
	dec hl			;9349
	dec de			;934a
	djnz compara_puntos		;934b
	scf			;934d
	ret			;934e
entra_en_puesto:
	ld c,a			;934f   ; el puesto, de 0 a 4
	add a,a			;9350
	add a,a			;9351
	add a,a			;9352
	ld e,a			;9353
	ld d,000h		;9354   ; ocho bytes por puesto
	ld hl,0e2e8h		;9356   ; la clasificacion
	add hl,de			;9359
	ex de,hl			;935a
	ld hl,0e2c0h		;935b   ; los puntos
	push bc			;935e
	ld bc,00003h		;935f
	ldir		;9362
	pop bc			;9364
	ld hl,0e2d4h		;9365   ; la fase
	ld a,(hl)			;9368
	inc a			;9369
	ld (de),a			;936a
	inc de			;936b
	inc de			;936c
	push de			;936d
	ld a,061h		;936e   ; tres letras que se ven como huecos: 0x61
	ld (de),a			;9370
	inc de			;9371
	ld (de),a			;9372
	inc de			;9373
	ld (de),a			;9374
	ld l,c			;9375
	ld h,000h		;9376   ; dos filas de pantalla por puesto
	add hl,hl			;9378
	add hl,hl			;9379
	add hl,hl			;937a
	add hl,hl			;937b
	add hl,hl			;937c
	add hl,hl			;937d
	ld de,03934h		;937e   ; la columna de las letras
	add hl,de			;9381
	push hl			;9382
	call pinta_clasificacion		;9383   ; pinta la tabla
	pop hl			;9386
	pop de			;9387
	push de			;9388
	ld a,013h		;9389   ; el sonido 19
	call pide_sonido		;938b
	ld a,001h		;938e   ; la A
	ld (0e298h),a		;9390   ; la letra elegida
	ld a,032h		;9393   ; 50 cuadros antes de mirar el mando
	ld (0e296h),a		;9395   ; la espera entre letra y letra
	ld bc,001f4h		;9398   ; 500 cuadros para cada letra
	ld (0e2e1h),bc		;939b   ; la cuenta larga
	ld b,003h		;939f   ; tres letras
	jr espera_letra		;93a1
mira_letra:
	exx			;93a3
	call lee_mando		;93a4   ; los botones
	exx			;93a7
	ld a,(0e293h)		;93a8   ; los botones: a cero, apretado
	bit 2,a		;93ab   ; a la izquierda, la anterior
	jr z,letra_anterior		;93ad
	bit 3,a		;93af   ; a la derecha, la siguiente
	jr z,letra_siguiente		;93b1
	bit 4,a		;93b3   ; el disparo la da por buena
	jr z,letra_buena		;93b5
	jr parpadea_letra		;93b7
letra_anterior:
	ld a,(0e298h)		;93b9   ; la letra elegida
	dec a			;93bc
	jr nz,nueva_letra		;93bd
	ld a,01ch		;93bf   ; de la A a la 28
	jr nueva_letra		;93c1
letra_siguiente:
	ld a,(0e298h)		;93c3   ; la letra elegida
	inc a			;93c6
	cp 01dh		;93c7   ; 28 letras
	jr nz,nueva_letra		;93c9
	ld a,001h		;93cb   ; y vuelta a la A
nueva_letra:
	ld (0e298h),a		;93cd   ; la letra elegida
	ld a,00ah		;93d0   ; diez cuadros entre letra y letra
	ld (0e296h),a		;93d2   ; la espera entre letra y letra
	push bc			;93d5
	ld bc,001f4h		;93d6   ; y otros 500 para pensar
	ld (0e2e1h),bc		;93d9   ; la cuenta larga
	pop bc			;93dd
espera_letra:
	ld a,(0e296h)		;93de   ; la espera entre letra y letra
	dec a			;93e1
	jr z,mira_letra		;93e2
	ld (0e296h),a		;93e4   ; la espera entre letra y letra
parpadea_letra:
	push hl			;93e7
	push bc			;93e8
	push de			;93e9
	call cuadro_sin_sprites		;93ea
	pop de			;93ed
	pop bc			;93ee
	ld a,(0e298h)		;93ef   ; la letra elegida
	add a,040h		;93f2   ; el codigo de la letra
	ld h,a			;93f4
	ld a,(0e299h)		;93f5   ; el parpadeo: 0 o 0x20
	add a,h			;93f8   ; en mayuscula o en minuscula: dos colores
	pop hl			;93f9
	push hl			;93fa
	call 0004dh		;93fb   ; BIOS WRTVRM - Writes data in VRAM
	pop hl			;93fe
	push bc			;93ff
	ld bc,(0e2e1h)		;9400   ; la cuenta larga
	dec bc			;9404   ; un cuadro menos
	ld (0e2e1h),bc		;9405   ; la cuenta larga
	ld a,b			;9409
	or c			;940a
	pop bc			;940b
	jr nz,espera_letra		;940c
	ld b,001h		;940e   ; se acabo el tiempo: es la ultima
letra_buena:
	ld a,(0e298h)		;9410   ; la letra elegida
	add a,040h		;9413   ; el codigo de la letra
	ld (de),a			;9415
	add a,020h		;9416   ; en la pantalla, del otro color
	push hl			;9418
	call 0004dh		;9419   ; BIOS WRTVRM - Writes data in VRAM
	pop hl			;941c
	inc hl			;941d
	inc de			;941e
	ld a,001h		;941f
	djnz nueva_letra		;9421   ; la siguiente
	pop hl			;9423
	res 5,(hl)		;9424   ; las tres, a su color
	inc hl			;9426
	res 5,(hl)		;9427
	inc hl			;9429
	res 5,(hl)		;942a
	call cuadro_sin_sprites		;942c
	ld de,03d00h		;942f   ; y la tabla, otra vez a la VRAM
	ld hl,0e2ebh		;9432   ; la clasificacion, desde la fase del primero
	ld bc,00025h		;9435
	jp 0005ch		;9438   ; BIOS LDIRVM - Block transfers to VRAM from memory
ensena_clasificacion:		; La trae de la VRAM y la pinta
	call cuadro_sin_sprites		;943b
	ld hl,03d00h		;943e
	ld de,0e2ebh		;9441   ; la clasificacion, desde la fase del primero
	ld bc,00025h		;9444
	call 00059h		;9447   ; BIOS LDIRMV - Block transfers to memory from VRAM
pinta_clasificacion:
	call borra_campo		;944a
	ld de,03867h		;944d   ; "the best players of"
	ld hl,094c9h		;9450
	call pon_texto		;9453
	ld de,038ach		;9456   ; "GULKAVE"
	ld hl,094ddh		;9459
	call pon_texto		;945c
	ld de,038e6h		;945f   ; "rank score name act"
	ld hl,094e5h		;9462
	call pon_texto		;9465
	ld hl,094fbh		;9468   ; los cinco puestos: "1ST" a "5TH"
	ld de,03927h		;946b
	ld b,005h		;946e
un_puesto:
	push bc			;9470
	push hl			;9471
	push de			;9472
	call pon_texto		;9473
	pop de			;9476
	pop hl			;9477
	ld bc,00004h		;9478
	add hl,bc			;947b
	ex de,hl			;947c
	ld bc,00040h		;947d   ; dos filas mas abajo
	add hl,bc			;9480
	ex de,hl			;9481
	pop bc			;9482
	djnz un_puesto		;9483
	ld hl,0e2eah		;9485   ; la cifra alta de los puntos
	ld de,0392bh		;9488
	ld b,005h		;948b
una_marca:
	push bc			;948d
	push de			;948e
	push hl			;948f
	call pinta_bcd		;9490   ; los puntos
	ex de,hl			;9493
	ld de,00006h		;9494
	add hl,de			;9497
	ld a,030h		;9498   ; con su cero detras
	call 0004dh		;949a   ; BIOS WRTVRM - Writes data in VRAM
	pop hl			;949d
	pop de			;949e
	inc hl			;949f
	ld bc,0000dh		;94a0   ; trece columnas a la derecha
	ex de,hl			;94a3
	add hl,bc			;94a4
	push hl			;94a5
	push de			;94a6
	ld a,(de)			;94a7
	call dos_cifras		;94a8   ; la fase
	pop hl			;94ab
	pop de			;94ac
	inc hl			;94ad
	ld bc,0fffch		;94ae   ; y cuatro a la izquierda
	ex de,hl			;94b1
	add hl,bc			;94b2
	ex de,hl			;94b3
	push de			;94b4
	push hl			;94b5
	call pon_texto		;94b6   ; las tres letras
	pop hl			;94b9
	pop de			;94ba
	ld bc,00006h		;94bb   ; y al siguiente
	add hl,bc			;94be
	ex de,hl			;94bf
	ld bc,00037h		;94c0
	add hl,bc			;94c3
	ex de,hl			;94c4
	pop bc			;94c5
	djnz una_marca		;94c6
	ret			;94c8

; ----------------------------------------------------------------------
; DATOS textos_clasificacion: "the best players of", "GULKAVE", "rank score
;   name act" y "1ST" a "5TH"
;   0x94c9..0x9513  (74 bytes)
DATA_textos_clasificacion:
	defb 013h,074h,068h,065h,020h,062h,065h,073h,074h,020h,070h,06ch,061h,079h,065h,072h,073h,020h,06fh,066h	; 94c9  .the best players of
	defb 007h,047h,055h,04ch,04bh,041h,056h,045h	; 94dd  .GULKAVE
	defb 015h,072h,061h,06eh,06bh,020h,020h,020h,073h,063h,06fh,072h,065h,020h,06eh,061h,06dh,065h,020h,061h,063h,074h	; 94e5  .rank   score name act
	defb 003h,031h,053h,054h	; 94fb
	defb 003h,032h,04eh,044h	; 94ff
	defb 003h,033h,052h,044h	; 9503
	defb 003h,034h,054h,048h	; 9507
	defb 003h,035h,054h,048h	; 950b
	defb 0ffh,0ffh,0ffh,0ffh	; 950f

; ----------------------------------------------------------------------
; DATOS letras: Los dibujos de las 256 losetas (comprimidos; 0x4378). Siguen
;   en 0x9789: la primera carga lee las dos partes de un tiron
;   0x9513..0x9789  (630 bytes)

; ----------------------------------------------------------------------
; ===== DIBUJOS =====
; ----------------------------------------------------------------------
DATA_letras:
	defb 000h,000h,000h,000h,000h,003h,004h,004h,004h,004h,002h,020h,010h,008h,007h,0ffh	; 9513  ........... ....
	defb 001h,001h,011h,009h,005h,0c3h,023h,003h,003h,003h,003h,003h,005h,009h,0f1h,0ffh	; 9523  ......#.........
	defb 000h,000h,000h,000h,000h,000h,001h,003h,002h,001h,000h,000h,000h,00ch,003h,0ffh	; 9533  ................
	defb 001h,001h,001h,001h,005h,005h,083h,043h,003h,003h,007h,007h,00dh,039h,0f1h,0ffh	; 9543  .......C.....9..
	defb 000h,000h,07ah,042h,002h,07eh,000h,000h,000h,00ch,000h,001h,07ah,043h,002h,0ffh	; 9553  ..zB.~......zC..
	defb 001h,001h,03dh,021h,001h,03fh,049h,049h,049h,069h,049h,081h,03dh,0a1h,001h,0ffh	; 9563  ..=!.?IIIiI.=...
	defb 000h,000h,010h,008h,008h,000h,000h,000h,000h,07fh,000h,03fh,008h,010h,020h,0ffh	; 9573  ...........?.. .
	defb 001h,001h,001h,001h,001h,001h,001h,001h,001h,0ffh,003h,0fdh,001h,001h,001h,0ffh	; 9583  ................
	defb 000h,000h,000h,000h,000h,000h,000h,001h,010h,00fh,003h,000h,000h,000h,000h,0ffh	; 9593  ................
	defb 001h,001h,001h,001h,001h,001h,005h,0c5h,005h,0fdh,009h,0f1h,011h,021h,041h,0ffh	; 95a3  .............!A.
	defb 002h,063h,03bh,00fh,03dh,01fh,0ffh,03fh,07fh,01fh,03fh,077h,0ddh,01fh,031h,0ffh	; 95b3  .c;.=..?..?w..1.
	defb 001h,003h,0cdh,099h,0f1h,0fdh,0f9h,0ffh,0f1h,0fdh,0ffh,0f9h,0f1h,0e1h,0c1h,0ffh	; 95c3  ................
	defb 0fah,000h,040h,000h,008h,0fah,0bfh,05fh,02fh,017h,00bh,005h,002h,001h,001h,002h	; 95d3  ..@...._/.......
	defb 005h,00bh,017h,02fh,05fh,0bfh,0fah,0ffh,010h,0fah,07fh,03fh,03fh,03fh,03fh,03fh	; 95e3  .../_......?????
	defb 001h,000h,000h,000h,0feh,0feh,0feh,000h,000h,000h,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; 95f3  ................
	defb 000h,0ffh,0ffh,000h,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,080h,0c0h,0e0h,0f0h,0f8h,0fch	; 9603  ................
	defb 0feh,0ffh,0ffh,0feh,0fch,0f8h,0f0h,0e0h,0c0h,080h,0fah,000h,028h,0fah,07ch,0c6h	; 9613  ............(.|.
	defb 0c6h,0c6h,0c6h,0c6h,07ch,000h,018h,038h,018h,018h,018h,018h,03ch,000h,07ch,0c6h	; 9623  ....|..8....<.|.
	defb 01ch,060h,0c0h,0c0h,0feh,000h,07ch,0c6h,01ch,006h,006h,0c6h,07ch,000h,0c0h,0c0h	; 9633  .`....|.....|...
	defb 0c0h,0cch,0cch,0feh,00ch,000h,0feh,0c0h,0fch,006h,006h,0c6h,07ch,000h,07ch,0c6h	; 9643  ............|.|.
	defb 0c0h,0fch,0c6h,0c6h,07ch,000h,0feh,0c6h,00ch,018h,018h,018h,018h,000h,07ch,0c6h	; 9653  ....|.........|.
	defb 07ch,0c6h,0c6h,0c6h,07ch,000h,07ch,0c6h,0c6h,07eh,006h,0c6h,07ch,000h,0f5h,0c5h	; 9663  |...|.|..~..|...
	defb 0c5h,0f5h,0c5h,0c5h,0c5h,000h,094h,095h,0d5h,0b4h,094h,095h,094h,000h,0cdh,0adh	; 9673  ................
	defb 08dh,0cfh,02dh,0adh,0cdh,000h,000h,000h,000h,0ffh,000h,000h,000h,000h,038h,038h	; 9683  ..-...........88
	defb 038h,038h,038h,000h,038h,000h,07ch,0eeh,0eeh,00eh,03ch,000h,038h,000h,07ch,082h	; 9693  888.8.|...<.8.|.
	defb 0bah,0a2h,0bah,082h,07ch,000h,07ch,0c6h,0c6h,0c6h,0c6h,0feh,0c6h,000h,0fch,0c6h	; 96a3  ....|.|.........
	defb 0fch,0c6h,0c6h,0c6h,0fch,000h,07ch,0c6h,0c0h,0c0h,0c6h,0c6h,07ch,000h,0f8h,0cch	; 96b3  ......|.....|...
	defb 0c6h,0c6h,0c6h,0c6h,0fch,000h,0feh,0c0h,0fch,0c0h,0c0h,0c0h,0feh,000h,0feh,0c0h	; 96c3  ................
	defb 0fch,0c0h,0c0h,0c0h,0c0h,000h,07ch,0c6h,0c0h,0c0h,0deh,0c6h,07ch,000h,0c6h,0c6h	; 96d3  ......|.....|...
	defb 0c6h,0c6h,0feh,0c6h,0c6h,000h,078h,030h,030h,030h,030h,030h,078h,000h,01eh,00ch	; 96e3  ......x00000x...
	defb 00ch,00ch,00ch,00ch,038h,000h,0c6h,0cch,0f8h,0cch,0c6h,0c6h,0c6h,000h,0c0h,0c0h	; 96f3  ....8...........
	defb 0c0h,0c0h,0c0h,0c0h,0feh,000h,0c6h,0eeh,0feh,0d6h,0c6h,0c6h,0c6h,000h,0c6h,0e6h	; 9703  ................
	defb 0d6h,0ceh,0c6h,0c6h,0c6h,000h,07ch,0c6h,0c6h,0c6h,0c6h,0c6h,07ch,000h,0fch,0c6h	; 9713  ......|.....|...
	defb 0c6h,0c6h,0fch,0c0h,0c0h,000h,07ch,0c6h,0c6h,0c6h,0d6h,0cch,07eh,000h,0fch,0c6h	; 9723  ......|.....~...
	defb 0c6h,0c6h,0fch,0c6h,0c6h,000h,07ch,0c2h,0c0h,07ch,006h,0c6h,07ch,000h,0feh,030h	; 9733  ......|..|..|..0
	defb 030h,030h,030h,030h,030h,000h,0c6h,0c6h,0c6h,0c6h,0c6h,0c6h,07ch,000h,0c6h,0c6h	; 9743  00000.......|...
	defb 0c6h,0c6h,0c6h,06ch,038h,000h,0c6h,0c6h,0c6h,0d6h,0feh,0eeh,0c6h,000h,0c6h,06ch	; 9753  ...l8..........l
	defb 038h,038h,06ch,0c6h,0c6h,000h,0c6h,06ch,038h,030h,030h,030h,030h,000h,0feh,018h	; 9763  88l....l80000...
	defb 030h,060h,0c0h,0c0h,0feh,000h,000h,000h,000h,000h,000h,030h,030h,000h,0fah,000h	; 9773  0`.........00...
	defb 020h,000h,080h,000h,080h,0fah	; 9783

; ----------------------------------------------------------------------
; DATOS letrero: La segunda mitad, las losetas 0x80 a 0xFF, que tambien se
;   descomprime sola: el letrero GULKAVE, las flechas, la barra FIRE y la
;   barrera
;   0x9789..0x9a85  (764 bytes)
DATA_letrero:
	defb 000h,000h,000h,001h,003h,007h,00fh,00fh,000h,000h,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; 9789  ................
	defb 000h,000h,0feh,0feh,0fch,0f8h,0f0h,0e0h,01fh,01fh,03fh,03fh,07fh,07fh,0ffh,0ffh	; 9799  ..........??....
	defb 0e0h,0e0h,0c0h,0c0h,080h,080h,001h,003h,0fah,000h,068h,0fah,001h,001h,003h,003h	; 97a9  ..........h.....
	defb 007h,007h,00fh,00fh,0feh,0feh,0fch,0fch,0f8h,0f8h,0f0h,0f0h,007h,00fh,01fh,03fh	; 97b9  ...............?
	defb 000h,000h,001h,001h,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0feh,0feh,0dfh,0dfh,0bfh,0bfh	; 97c9  ................
	defb 07fh,07fh,0ffh,0ffh,0e0h,0e0h,0c1h,0c1h,083h,083h,007h,007h,0ffh,0ffh,0feh,0feh	; 97d9  ................
	defb 0fdh,0fdh,0fbh,0fbh,07fh,07fh,0ffh,0ffh,0feh,0feh,0fch,0fch,080h,080h,000h,000h	; 97e9  ................
	defb 000h,000h,001h,001h,03fh,03fh,07fh,07fh,0ffh,0ffh,0feh,0feh,0c1h,0c3h,087h,08fh	; 97f9  ....??..........
	defb 01fh,03fh,07fh,0ffh,0feh,0fch,0f9h,0f1h,0e3h,0c3h,087h,007h,0ffh,0ffh,0ffh,0ffh	; 9809  .?..............
	defb 0fdh,0fdh,0f9h,0f9h,0feh,0feh,0feh,0feh,0feh,0feh,0feh,0feh,0ffh,0ffh,0ffh,0ffh	; 9819  ................
	defb 0ffh,0ffh,0ffh,0ffh,000h,000h,000h,000h,001h,001h,003h,003h,07fh,07fh,0ffh,0ffh	; 9829  ................
	defb 0feh,0feh,0fdh,0fdh,0bfh,0bfh,07fh,07fh,0ffh,0ffh,0feh,0feh,0ffh,0ffh,0ffh,0ffh	; 9839  ................
	defb 000h,000h,000h,000h,0feh,0fch,0f8h,0f0h,000h,000h,000h,000h,01fh,01fh,03fh,03fh	; 9849  ..............??
	defb 07fh,07fh,0ffh,0ffh,0e0h,0e0h,0c0h,0c0h,080h,080h,000h,000h,003h,003h,007h,007h	; 9859  ................
	defb 00fh,00fh,01fh,01fh,0fdh,0fdh,0fbh,0fbh,0f7h,0f7h,0efh,0efh,0feh,0feh,0fch,0fch	; 9869  ................
	defb 0f8h,0f8h,0f0h,0f0h,00fh,00fh,01fh,01fh,03fh,03fh,07fh,07fh,0f7h,0f7h,0efh,0efh	; 9879  ........??......
	defb 0dfh,0dfh,0bfh,0bfh,0f8h,0f8h,0f0h,0f0h,0e0h,0e0h,0c0h,0c0h,0fdh,0ffh,0ffh,0ffh	; 9889  ................
	defb 0ffh,0ffh,0ffh,0ffh,0feh,0fch,0f8h,0f0h,0e0h,0c0h,0c0h,0c0h,0f1h,0f1h,0e1h,0e1h	; 9899  ................
	defb 0c1h,0c1h,081h,081h,0feh,0feh,0feh,0feh,0feh,0feh,0feh,0feh,0ffh,0ffh,0ffh,0ffh	; 98a9  ................
	defb 0ffh,0ffh,0ffh,0ffh,007h,007h,00fh,00fh,01fh,01fh,03fh,03fh,0fbh,0fbh,0f7h,0f7h	; 98b9  ..........??....
	defb 0efh,0efh,0dfh,0dfh,0fch,0ffh,0ffh,0ffh,0ffh,0ffh,0e0h,0e0h,0ffh,0ffh,0ffh,0ffh	; 98c9  ................
	defb 0ffh,0feh,000h,000h,0e0h,0e0h,0c0h,080h,000h,000h,000h,000h,0feh,0feh,0feh,0ffh	; 98d9  ................
	defb 0ffh,07fh,03fh,01fh,000h,000h,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,03fh,03fh,07fh,0ffh	; 98e9  ..?.........??..
	defb 0ffh,0feh,0fch,0f8h,0dfh,0dfh,0bfh,0bfh,01fh,00fh,007h,003h,0e0h,0e0h,0c1h,0ffh	; 98f9  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0feh,0feh,0fdh,0fdh,0fbh,0fbh,07fh,07fh,0feh,0ffh	; 9909  ................
	defb 0ffh,0ffh,0ffh,0ffh,080h,000h,0ffh,0ffh,0feh,0feh,0fdh,0fdh,03fh,03fh,07fh,07fh	; 9919  ............??..
	defb 0ffh,0ffh,0feh,0feh,0dfh,0dfh,08fh,08fh,007h,007h,003h,003h,0e0h,0e0h,0f1h,0f1h	; 9929  ................
	defb 0fbh,0fbh,0ffh,0ffh,0ffh,0ffh,0feh,0feh,0fch,0fch,0f8h,0f8h,001h,001h,001h,001h	; 9939  ................
	defb 001h,001h,001h,001h,0feh,0feh,0feh,0feh,0feh,0feh,0feh,0feh,0ffh,0ffh,0ffh,0ffh	; 9949  ................
	defb 0ffh,0ffh,0ffh,0ffh,07fh,07fh,0ffh,0ffh,0feh,0feh,0fdh,0fdh,0bfh,0bfh,07fh,07fh	; 9959  ................
	defb 0ffh,0ffh,0ffh,0ffh,0c0h,0c0h,080h,0ffh,0ffh,0ffh,0ffh,0ffh,000h,000h,0ffh,0ffh	; 9969  ................
	defb 0feh,0fch,0f8h,0f0h,0fah,000h,028h,000h,080h,0fah,07ch,0c6h,0c0h,0c0h,0deh,0c6h	; 9979  ......(...|.....
	defb 07ch,000h,07ch,0c6h,0c6h,0c6h,0c6h,0feh,0c6h,000h,0c6h,0eeh,0feh,0d6h,0c6h,0c6h	; 9989  |.|.............
	defb 0c6h,000h,0feh,0c0h,0fch,0c0h,0c0h,0c0h,0feh,000h,07ch,0c6h,0c6h,0c6h,0c6h,0c6h	; 9999  ..........|.....
	defb 07ch,000h,0c6h,0c6h,0c6h,0c6h,0c6h,06ch,038h,000h,0fch,0c6h,0c6h,0c6h,0fch,0c6h	; 99a9  |......l8.......
	defb 0c6h,000h,077h,082h,082h,062h,012h,012h,0e2h,000h,031h,04ah,04ah,07ah,04ah,04ah	; 99b9  ..w..b....1JJzJJ
	defb 049h,000h,09eh,050h,010h,0dch,050h,050h,09eh,000h,010h,028h,044h,0eeh,028h,028h	; 99c9  I..P..PP...(D.((
	defb 038h,000h,038h,028h,028h,0eeh,044h,028h,010h,000h,010h,030h,05eh,082h,05eh,030h	; 99d9  8.8((.D(...0^.^0
	defb 010h,000h,010h,018h,0f4h,082h,0f4h,018h,010h,000h,0ffh,081h,089h,085h,081h,081h	; 99e9  ................
	defb 081h,0ffh,0ffh,081h,081h,081h,081h,081h,081h,0ffh,000h,000h,000h,008h,000h,000h	; 99f9  ................
	defb 000h,000h,000h,000h,040h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,002h	; 9a09  ....@...........
	defb 000h,000h,000h,000h,000h,010h,000h,000h,000h,000h,000h,000h,000h,000h,080h,000h	; 9a19  ................
	defb 000h,000h,000h,0c0h,0e0h,0ffh,07fh,07ch,0f0h,000h,000h,000h,000h,000h,0f8h,000h	; 9a29  .......|........
	defb 000h,000h,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0feh,0feh,0feh,0feh,0feh,0feh	; 9a39  ................
	defb 0feh,0feh,0fch,0fch,0fch,0fch,0fch,0fch,0fch,0fch,0f8h,0f8h,0f8h,0f8h,0f8h,0f8h	; 9a49  ................
	defb 0f8h,0f8h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0e0h,0e0h,0e0h,0e0h,0e0h,0e0h	; 9a59  ................
	defb 0e0h,0e0h,0c0h,0c0h,0c0h,0c0h,0c0h,0c0h,0c0h,0c0h,080h,080h,080h,080h,080h,080h	; 9a69  ................
	defb 080h,080h,000h,000h,000h,000h,000h,000h,000h,000h,0fah,0fah	; 9a79  ............

; ----------------------------------------------------------------------
; DATOS filo_letrero: Las dos ultimas lineas de trece losetas del letrero
;   0x9a85..0x9a9f  (26 bytes)
DATA_filo_letrero:
	defb 0ffh,0ffh	; 9a85
	defb 0efh,0efh	; 9a87
	defb 0f0h,0f0h	; 9a89
	defb 07fh,07fh	; 9a8b
	defb 0bfh,0bfh	; 9a8d
	defb 0c0h,0c0h	; 9a8f
	defb 01fh,01fh	; 9a91
	defb 0e0h,0e0h	; 9a93
	defb 07fh,0ffh	; 9a95
	defb 0ffh,07fh	; 9a97
	defb 0feh,0feh	; 9a99
	defb 03fh,03fh	; 9a9b
	defb 0dfh,0dfh	; 9a9d

; ----------------------------------------------------------------------
; DATOS colores_letrero: Cinco juegos de ocho colores para el letrero
;   0x9a9f..0x9ac7  (40 bytes)
DATA_colores_letrero:
	defb 000h,000h,0f0h,050h,050h,050h,050h,050h	; 9a9f  ...PPPPP
	defb 050h,050h,050h,050h,050h,050h,0f0h,050h	; 9aa7  PPPPPP.P
	defb 050h,050h,050h,050h,050h,050h,050h,070h	; 9aaf  PPPPPPPp
	defb 070h,0e0h,0f0h,0f0h,0e0h,070h,070h,050h	; 9ab7  p....ppP
	defb 050h,050h,050h,050h,050h,050h,050h,050h	; 9abf  PPPPPPPP

; ----------------------------------------------------------------------
; DATOS colores_letras_todas: Los colores de las 256 losetas (comprimidos)
;   0x9ac7..0x9b61  (154 bytes)
DATA_colores_letras_todas:
	defb 0fah,004h,0c0h,0f0h,048h,040h,018h,060h,008h,0fah,0f0h,070h,0fah,040h,008h,0f0h	; 9ac7  ....H@.`...p.@..
	defb 001h,040h,00ch,070h,002h,040h,017h,0f0h,028h,0f0h,080h,080h,080h,080h,080h,0f0h	; 9ad7  .@.p.@..(.......
	defb 080h,0f0h,080h,080h,080h,0b0h,080h,0b0h,080h,0b0h,080h,070h,080h,070h,080h,0f0h	; 9ae7  ...........p.p..
	defb 070h,0fah,0f8h,0fdh,0fdh,0fdh,0fdh,0fdh,0fdh,0f8h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h	; 9af7  p...............
	defb 0f0h,0f0h,0fah,0f0h,008h,0b0h,008h,040h,008h,020h,008h,090h,008h,0f0h,010h,0fah	; 9b07  .......@. ......
	defb 0ffh,000h,0f0h,070h,050h,040h,000h,0ffh,0ffh,000h,0f0h,070h,050h,040h,000h,0ffh	; 9b17  ...pP@.....pP@..
	defb 0ffh,000h,0f0h,070h,050h,040h,000h,0ffh,0ffh,000h,0f0h,070h,050h,040h,000h,0ffh	; 9b27  ...pP@.....pP@..
	defb 0ffh,000h,0f0h,070h,050h,040h,000h,0ffh,0ffh,000h,0f0h,070h,050h,040h,000h,0ffh	; 9b37  ...pP@.....pP@..
	defb 0ffh,000h,0f0h,070h,050h,040h,000h,0ffh,0ffh,000h,0f0h,070h,050h,040h,000h,0ffh	; 9b47  ...pP@.....pP@..
	defb 0ffh,000h,0f0h,070h,050h,040h,000h,0ffh,0fah,0fah	; 9b57  ...pP@....

; ----------------------------------------------------------------------
; DATOS fondo_2: Losetas y colores del escenario 2, la llanura
;   0x9b61..0x9c71  (272 bytes)
DATA_fondo_2:
	defb 00ch,0dah,0fdh,0dfh,0ffh,0ffh,0ffh,0ffh	; 9b61  ........
	defb 000h,001h,083h,0c7h,0bfh,0cfh,0ffh,0ffh	; 9b69  ........
	defb 010h,01bh,0bfh,0f7h,0bbh,0ffh,0ffh,0ffh	; 9b71  ........
	defb 000h,00ch,016h,02bh,0afh,0ffh,0ffh,0ffh	; 9b79  ...+....
	defb 000h,000h,020h,052h,0edh,0f6h,0ffh,0ffh	; 9b81  .. R....
	defb 000h,000h,000h,080h,0c1h,061h,0b2h,0cfh	; 9b89  .....a..
	defb 000h,002h,004h,01eh,002h,024h,044h,002h	; 9b91  .....$D.
	defb 0d1h,041h,098h,0f7h,07fh,0fch,0e0h,007h	; 9b99  .A......
	defb 0c0h,070h,038h,07ch,07ch,0bfh,087h,0a1h	; 9ba1  .p8||...
	defb 075h,077h,031h,02ah,021h,004h,000h,001h	; 9ba9  uw1*!...
	defb 000h,002h,005h,01eh,01bh,03ch,08fh,0f7h	; 9bb1  .....<..
	defb 0f9h,0f1h,0f6h,0a8h,064h,00ah,00fh,03fh	; 9bb9  ....d..?
	defb 000h,010h,068h,0f4h,07eh,0bbh,0fdh,03dh	; 9bc1  ..h.~..=
	defb 0fch,02ah,0c8h,014h,010h,040h,000h,000h	; 9bc9  .*...@..
	defb 000h,000h,000h,000h,000h,003h,00eh,034h	; 9bd1  .......4
	defb 080h,0c0h,0f0h,0f8h,03eh,00bh,000h,0fbh	; 9bd9  ....>...
	defb 000h,000h,000h,000h,000h,000h,0d0h,074h	; 9be1  .......t
	defb 000h,00ah,00bh,015h,01fh,0f8h,0c0h,0f8h	; 9be9  ........
	defb 0f0h,0f0h,070h,070h,070h,050h,050h,050h	; 9bf1  ..pppPPP
	defb 0f4h,0f4h,0f4h,0f4h,0f4h,074h,074h,074h	; 9bf9  .....ttt
	defb 050h,050h,050h,040h,050h,040h,040h,040h	; 9c01  PPP@P@@@
	defb 040h,040h,040h,050h,050h,070h,070h,070h	; 9c09  @@@PPppp
	defb 004h,0e4h,0e4h,0e4h,0e4h,0e4h,0e7h,0e7h	; 9c11  ........
	defb 0e7h,0e7h,007h,007h,007h,007h,007h,057h	; 9c19  .......W
	defb 0f4h,0f4h,0f4h,0f4h,0f4h,0f4h,0f4h,0f4h	; 9c21  ........
	defb 0f4h,0f4h,0f4h,0f0h,0f0h,0f4h,0f5h,004h	; 9c29  ........
	defb 0e4h,0e4h,0e4h,0e4h,0e4h,0e4h,0f0h,0e0h	; 9c31  ........
	defb 0e0h,0f0h,0f0h,0f0h,0f0h,0f0h,040h,040h	; 9c39  ......@@
	defb 0e4h,0e4h,0e4h,0e4h,0e4h,0e0h,0e0h,0e4h	; 9c41  ........
	defb 0e0h,0e0h,0e0h,0e0h,0e0h,0e4h,0e4h,0e4h	; 9c49  ........
	defb 0e4h,0e4h,0e4h,0e4h,0e4h,0e4h,0e4h,0e4h	; 9c51  ........
	defb 0e4h,0e0h,0e4h,0e0h,0f0h,0f0h,0f0h,040h	; 9c59  .......@
	defb 0f4h,0f4h,0f4h,0f4h,0f4h,0f4h,0f4h,0f4h	; 9c61  ........
	defb 0e4h,0e4h,0e0h,0e4h,0e0h,0e7h,0e0h,070h	; 9c69  .......p

; ----------------------------------------------------------------------
; DATOS fondo_3: Los del 3, el corredor
;   0x9c71..0x9d09  (152 bytes)
DATA_fondo_3:
	defb 0ffh,081h,0f9h,0f9h,0f9h,078h,0ffh,0ffh	; 9c71  .....x..
	defb 080h,07fh,041h,07dh,07dh,07dh,07fh,000h	; 9c79  ..A}}}..
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,000h,0ffh,0ffh	; 9c81  ........
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; 9c89  ........
	defb 000h,000h,0ffh,000h,000h,000h,0ffh,000h	; 9c91  ........
	defb 0ffh,000h,000h,000h,0ffh,000h,000h,000h	; 9c99  ........
	defb 000h,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,000h	; 9ca1  ........
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,000h,000h,0ffh	; 9ca9  ........
	defb 0ffh,099h,099h,0ffh,099h,099h,0ffh,0ffh	; 9cb1  ........
	defb 0ffh,081h,081h,081h,081h,081h,0ffh,0ffh	; 9cb9  ........
	defb 000h,000h,000h,0ffh,0ffh,0ffh,0ffh,0ffh	; 9cc1  ........
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; 9cc9  ........
	defb 000h,070h,040h,040h,040h,040h,040h,040h	; 9cd1  .p@@@@@@
	defb 040h,070h,070h,040h,040h,040h,040h,040h	; 9cd9  @pp@@@@@
	defb 040h,04fh,040h,040h,04fh,040h,040h,040h	; 9ce1  @O@@O@@@
	defb 040h,04fh,049h,049h,049h,040h,040h,040h	; 9ce9  @OIII@@@
	defb 040h,040h,040h,040h,040h,040h,040h,040h	; 9cf1  @@@@@@@@
	defb 047h,040h,040h,040h,040h,040h,040h,040h	; 9cf9  G@@@@@@@
	defb 050h,050h,050h,050h,050h,050h,050h,050h	; 9d01  PPPPPPPP

; ----------------------------------------------------------------------
; DATOS fondo_0: Los del 0, los tubos
;   0x9d09..0x9d89  (128 bytes)
DATA_fondo_0:
	defb 000h,0ffh,000h,081h,000h,081h,000h,0ffh	; 9d09  ........
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; 9d11  ........
	defb 03dh,002h,019h,01dh,00dh,019h,002h,004h	; 9d19  =.......
	defb 000h,000h,000h,000h,000h,080h,063h,0feh	; 9d21  ......c.
	defb 010h,034h,032h,0f9h,07eh,0feh,0fdh,0ffh	; 9d29  .42.~...
	defb 000h,020h,020h,060h,064h,0d5h,0efh,0ffh	; 9d31  .  `d...
	defb 0ffh,087h,008h,010h,012h,014h,010h,015h	; 9d39  ........
	defb 010h,014h,012h,009h,004h,083h,0c0h,0e0h	; 9d41  ........
	defb 0ffh,007h,00ch,006h,083h,003h,023h,003h	; 9d49  ......#.
	defb 023h,043h,0a3h,043h,006h,0fch,001h,003h	; 9d51  #C.C....
	defb 000h,000h,0ffh,0ffh,0ffh,0ffh,000h,000h	; 9d59  ........
	defb 000h,000h,0f0h,040h,040h,040h,000h,000h	; 9d61  ...@@@..
	defb 080h,080h,080h,080h,080h,080h,080h,080h	; 9d69  ........
	defb 080h,08fh,0f0h,0f0h,080h,080h,080h,080h	; 9d71  ........
	defb 040h,040h,040h,040h,040h,040h,040h,040h	; 9d79  @@@@@@@@
	defb 050h,050h,050h,050h,050h,050h,050h,050h	; 9d81  PPPPPPPP

; ----------------------------------------------------------------------
; DATOS fondo_1: Los del 1, las lineas
;   0x9d89..0x9dd1  (72 bytes)
DATA_fondo_1:
	defb 0ffh,000h,000h,000h,000h,000h,000h,0ffh	; 9d89  ........
	defb 087h,084h,0fch,000h,000h,0fch,084h,087h	; 9d91  ........
	defb 0ffh,080h,080h,080h,080h,080h,080h,0ffh	; 9d99  ........
	defb 000h,000h,000h,000h,0ffh,000h,000h,0ffh	; 9da1  ........
	defb 080h,080h,040h,040h,0ffh,010h,008h,0ffh	; 9da9  ..@@....
	defb 000h,000h,000h,000h,000h,000h,000h,0ffh	; 9db1  ........
	defb 0ffh,000h,000h,0ffh,000h,000h,000h,000h	; 9db9  ........
	defb 0ffh,008h,010h,0ffh,040h,040h,080h,080h	; 9dc1  ....@@..
	defb 0ffh,000h,000h,000h,000h,000h,000h,000h	; 9dc9  ........

; ----------------------------------------------------------------------
; DATOS fondo_5: Los del 5, la banda del centro
;   0x9dd1..0x9e39  (104 bytes)
DATA_fondo_5:
	defb 008h,00ch,01ah,01dh,037h,0efh,0ffh,0ffh	; 9dd1  ....7...
	defb 000h,000h,000h,000h,000h,002h,085h,0ffh	; 9dd9  ........
	defb 002h,022h,021h,023h,024h,062h,0f5h,0ffh	; 9de1  ."!#$b..
	defb 000h,0ffh,02ah,048h,000h,000h,000h,000h	; 9de9  ..*H....
	defb 000h,0ffh,0f7h,07eh,03eh,038h,036h,018h	; 9df1  ...~>86.
	defb 000h,07fh,06bh,049h,049h,041h,041h,001h	; 9df9  ..kIIAA.
	defb 0ffh,000h,0ffh,099h,099h,099h,0ffh,0ffh	; 9e01  ........
	defb 0ffh,07fh,07fh,07fh,07fh,07fh,07fh,07fh	; 9e09  ........
	defb 000h,000h,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; 9e11  ........
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,000h,000h	; 9e19  ........
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; 9e21  ........
	defb 0f0h,040h,040h,040h,040h,040h,0f0h,040h	; 9e29  .@@@@@.@
	defb 0f0h,0f0h,040h,040h,040h,040h,040h,040h	; 9e31  ..@@@@@@

; ----------------------------------------------------------------------
; DATOS fondo_6: Los del 6, el suelo rojo
;   0x9e39..0x9ef1  (184 bytes)
DATA_fondo_6:
	defb 000h,000h,000h,000h,001h,081h,047h,0ffh	; 9e39  ......G.
	defb 010h,034h,07ah,04fh,0ddh,09fh,0dfh,07fh	; 9e41  .4zO....
	defb 000h,000h,020h,050h,068h,0fch,0ffh,0ffh	; 9e49  .. Ph...
	defb 000h,000h,000h,000h,008h,020h,001h,000h	; 9e51  ..... ..
	defb 000h,000h,00ch,076h,0e3h,000h,000h,000h	; 9e59  ...v....
	defb 008h,030h,068h,074h,064h,0f2h,0e1h,000h	; 9e61  .0htd...
	defb 0fdh,0f8h,0f9h,0f8h,0b9h,010h,0d0h,0f1h	; 9e69  ........
	defb 0e0h,0e1h,0cah,0c1h,022h,013h,0f7h,0ffh	; 9e71  ...."...
	defb 07fh,03fh,03fh,01fh,0deh,08bh,0c0h,0a6h	; 9e79  .??.....
	defb 0c7h,066h,0b1h,0d9h,02ch,09fh,0ddh,0deh	; 9e81  .f..,...
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0bfh,0ffh,037h	; 9e89  .......7
	defb 0e5h,03ch,0feh,0cbh,0e7h,0e6h,0ffh,0fah	; 9e91  .<......
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0feh,0f8h	; 9e99  ........
	defb 0f8h,0e2h,018h,083h,0fdh,0ffh,0ffh,0fbh	; 9ea1  ........
	defb 0feh,0f8h,0f1h,0e0h,0c5h,005h,022h,0afh	; 9ea9  ......".
	defb 0efh,0bfh,0efh,0ffh,0ffh,0bfh,0f6h,0ffh	; 9eb1  ........
	defb 03fh,08fh,0ebh,0f5h,07ch,03fh,0ffh,0dfh	; 9eb9  ?...|?..
	defb 0cfh,0efh,0e7h,0f9h,0ffh,0ffh,0ffh,0ffh	; 9ec1  ........
	defb 010h,090h,010h,060h,090h,060h,060h,060h	; 9ec9  ...`.```
	defb 006h,006h,009h,006h,006h,006h,006h,006h	; 9ed1  ........
	defb 060h,060h,090h,060h,060h,060h,060h,090h	; 9ed9  ``.````.
	defb 080h,080h,080h,080h,080h,080h,080h,080h	; 9ee1  ........
	defb 080h,080h,080h,090h,090h,090h,090h,090h	; 9ee9  ........

; ----------------------------------------------------------------------
; DATOS sprites_comunes: Los dibujos de sprite 0x00 a 0x7F: la nave, los
;   premios, los letreros, los disparos, las caras y las explosiones. 32 bytes
;   cada uno
;   0x9ef1..0xa2f1  (1024 bytes)
DATA_sprites_comunes:
	defb 000h,000h,000h,040h,070h,038h,01ch,038h,007h,03ch,060h,0c0h,000h,000h,000h,000h	; 9ef1  ...@p8.8.<`.....
	defb 000h,000h,000h,000h,000h,000h,070h,000h,0ffh,000h,000h,000h,000h,000h,000h,000h	; 9f01  ......p.........
	defb 000h,000h,000h,078h,038h,01ch,00eh,03ch,03fh,01ch,038h,070h,0feh,000h,000h,000h	; 9f11  ...x8..<?.8p....
	defb 000h,000h,000h,000h,000h,000h,000h,07ch,080h,038h,007h,000h,000h,000h,000h,000h	; 9f21  .......|.8......
	defb 000h,000h,000h,01fh,01fh,01eh,01ch,01eh,01eh,01eh,01ch,01fh,01fh,000h,000h,000h	; 9f31  ................
	defb 000h,000h,000h,0f8h,0f8h,078h,078h,078h,078h,078h,038h,0f8h,0f8h,000h,000h,000h	; 9f41  .....xxxxx8.....
	defb 000h,000h,001h,007h,01fh,01ch,019h,01fh,01fh,019h,01ch,01fh,007h,001h,000h,000h	; 9f51  ................
	defb 000h,000h,080h,0e0h,0f8h,038h,098h,038h,098h,098h,038h,0f8h,0e0h,080h,000h,000h	; 9f61  .....8.8..8.....
	defb 000h,000h,001h,003h,007h,008h,019h,038h,03fh,019h,00ch,007h,003h,001h,000h,000h	; 9f71  .......8?.......
	defb 000h,000h,080h,0c0h,0e0h,010h,0f8h,03ch,09ch,098h,030h,0e0h,0c0h,080h,000h,000h	; 9f81  .......<..0.....
	defb 000h,000h,000h,003h,007h,00ch,019h,019h,019h,019h,00ch,007h,003h,000h,000h,000h	; 9f91  ................
	defb 000h,000h,000h,0c0h,0e0h,030h,098h,0f8h,0f8h,098h,030h,0e0h,0c0h,000h,000h,000h	; 9fa1  .....0....0.....
	defb 000h,000h,000h,000h,000h,062h,095h,015h,025h,045h,0f2h,000h,000h,000h,000h,000h	; 9fb1  .....b..%E......
	defb 000h,000h,000h,000h,000h,022h,055h,055h,055h,055h,022h,000h,000h,000h,000h,000h	; 9fc1  ....."UUUU".....
	defb 000h,000h,000h,000h,000h,000h,003h,007h,007h,003h,000h,000h,000h,000h,000h,000h	; 9fd1  ................
	defb 000h,000h,000h,000h,000h,000h,000h,080h,080h,000h,000h,000h,000h,000h,000h,000h	; 9fe1  ................
	defb 000h,000h,000h,000h,000h,000h,007h,000h,001h,000h,000h,000h,000h,000h,000h,000h	; 9ff1  ................
	defb 000h,000h,000h,000h,000h,000h,080h,078h,0c0h,000h,000h,000h,000h,000h,000h,000h	; a001  .......x........
	defb 000h,000h,03fh,060h,000h,000h,000h,000h,000h,000h,000h,000h,060h,03fh,000h,000h	; a011  ..?`........`?..
	defb 000h,000h,0feh,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,0feh,000h,000h	; a021  ................
	defb 000h,000h,000h,000h,000h,000h,000h,0ffh,000h,000h,000h,000h,000h,000h,000h,000h	; a031  ................
	defb 000h,000h,000h,000h,000h,000h,000h,0ffh,000h,000h,000h,000h,000h,000h,000h,000h	; a041  ................
	defb 000h,000h,000h,001h,001h,000h,000h,000h,000h,000h,001h,001h,000h,000h,000h,000h	; a051  ................
	defb 000h,000h,000h,040h,0a0h,0d0h,0e8h,074h,0e8h,0d0h,0a0h,040h,000h,000h,000h,000h	; a061  ...@...t...@....
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,004h,000h,000h,006h,019h,0e7h	; a071  ................
	defb 000h,000h,000h,001h,002h,00eh,009h,012h,047h,01bh,0a2h,07fh,0efh,07dh,088h,0ffh	; a081  ........G....}..
	defb 000h,007h,020h,05ch,0bdh,0feh,06bh,0bfh,07bh,0efh,0beh,0fbh,0beh,09fh,06fh,057h	; a091  .. \..k.{.....oW
	defb 000h,000h,040h,000h,080h,0d0h,076h,0f8h,0dch,0f4h,0beh,07fh,0deh,0ffh,0b7h,0ffh	; a0a1  ..@...v.........
	defb 009h,000h,006h,001h,008h,007h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a0b1  ................
	defb 0ebh,07dh,0a7h,05dh,0fbh,0beh,06fh,003h,02eh,000h,01eh,003h,001h,000h,000h,000h	; a0c1  .}.]..o.........
	defb 058h,075h,0cbh,077h,0eah,096h,0fbh,05fh,0a3h,05fh,04fh,099h,077h,0eah,07ah,001h	; a0d1  Xu.w..._._O.w.z.
	defb 0f1h,08fh,0e3h,056h,09eh,0f5h,05ah,0eeh,0b6h,07ch,0fch,0f8h,040h,0b8h,060h,080h	; a0e1  ...V..Z..|..@.`.
	defb 000h,000h,000h,000h,000h,01fh,001h,000h,001h,01fh,000h,000h,000h,000h,000h,000h	; a0f1  ................
	defb 000h,000h,000h,000h,000h,000h,0e0h,078h,0e0h,000h,000h,000h,000h,000h,000h,000h	; a101  .......x........
	defb 007h,01fh,03fh,07fh,07fh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,07fh,07fh,03fh,01fh,007h	; a111  ..?..........?..
	defb 0e0h,0f8h,01ch,08eh,0e6h,0efh,0fbh,0f3h,0ffh,0ffh,0ffh,0feh,0feh,0fch,0f8h,0e0h	; a121  ................
	defb 007h,01fh,03fh,07fh,043h,081h,0b1h,0b1h,081h,0c3h,07fh,060h,038h,01eh,027h,0f0h	; a131  ..?.C......`8.'.
	defb 0c0h,0f0h,0f8h,0fch,084h,002h,062h,062h,002h,086h,0fch,00ch,038h,0f0h,0c8h,01eh	; a141  ......bb....8...
	defb 007h,01fh,03fh,07fh,043h,081h,08dh,08dh,081h,0c3h,07fh,060h,03fh,09fh,067h,030h	; a151  ..?.C......`?.g0
	defb 0c0h,0f0h,0f8h,0fch,084h,002h,01ah,01ah,002h,086h,0fch,00ch,0f8h,0f2h,0cch,018h	; a161  ................
	defb 000h,000h,000h,000h,000h,022h,065h,025h,025h,025h,072h,000h,000h,000h,000h,000h	; a171  ....."e%%%r.....
	defb 000h,000h,000h,000h,000h,022h,055h,055h,055h,055h,022h,000h,000h,000h,000h,000h	; a181  ....."UUUU".....
	defb 000h,000h,000h,000h,000h,000h,003h,004h,007h,003h,000h,000h,000h,000h,000h,000h	; a191  ................
	defb 000h,000h,000h,000h,000h,000h,0c0h,020h,0e0h,0c0h,000h,000h,000h,000h,000h,000h	; a1a1  ....... ........
	defb 000h,000h,000h,000h,0e4h,08bh,08bh,0cbh,02bh,02bh,0c4h,000h,000h,000h,000h,000h	; a1b1  ........++......
	defb 000h,000h,000h,000h,092h,06dh,06dh,06dh,06dh,06dh,092h,000h,000h,000h,000h,000h	; a1c1  .....mmmmm......
	defb 000h,03fh,07fh,05fh,048h,04fh,04fh,04fh,04fh,04fh,04fh,04fh,050h,060h,03fh,000h	; a1d1  .?._HOOOOOOOP`?.
	defb 000h,0fch,0fah,0f6h,00eh,0eeh,0eeh,0eeh,0eeh,0eeh,0eeh,0feh,00eh,006h,0fch,000h	; a1e1  ................
	defb 000h,000h,000h,001h,006h,009h,017h,02bh,02ah,02ah,019h,016h,00dh,007h,006h,000h	; a1f1  .......+**......
	defb 000h,000h,000h,080h,070h,0f8h,078h,0f8h,0dch,0bch,07ch,0b8h,0b0h,0e0h,000h,000h	; a201  ....p.x...|.....
	defb 000h,000h,000h,006h,019h,016h,01dh,036h,05dh,04ah,07bh,034h,01bh,00fh,004h,000h	; a211  .......6]J{4....
	defb 000h,000h,000h,000h,060h,0a0h,0f0h,0f8h,0f8h,0f8h,078h,0f0h,0e0h,040h,000h,000h	; a221  ....`.....x..@..
	defb 007h,01fh,03fh,063h,041h,0c7h,0c7h,0c1h,0e3h,0ffh,060h,070h,03ch,09fh,0a7h,070h	; a231  ..?cA.....`p<..p
	defb 0c0h,0f0h,0f8h,08ch,004h,01eh,01eh,006h,08eh,0feh,00ch,01ch,078h,0f2h,0cah,01ch	; a241  ............x...
	defb 007h,01fh,03fh,063h,041h,0f1h,0f1h,0c1h,0e3h,0ffh,060h,07fh,03fh,01fh,017h,0f8h	; a251  ..?cA.....`.?...
	defb 0c0h,0f0h,0f8h,08ch,004h,0c6h,0c6h,006h,08eh,0feh,00ch,0fch,0f8h,0f0h,0d0h,03eh	; a261  ...............>
	defb 000h,000h,005h,01bh,007h,07ah,06fh,0ffh,0d7h,07ah,065h,038h,00ch,007h,000h,000h	; a271  .....zo..ze8....
	defb 000h,000h,000h,0b0h,0e0h,0f8h,0f4h,0f0h,0e4h,0e4h,09ch,070h,050h,080h,000h,000h	; a281  ...........pP...
	defb 000h,000h,02ah,02dh,063h,00ah,01fh,007h,00eh,00eh,00dh,030h,03eh,018h,000h,000h	; a291  ..*-c......0>...
	defb 000h,000h,000h,009h,0d5h,0bah,0f4h,088h,0b0h,0e4h,078h,053h,014h,008h,000h,000h	; a2a1  ..........xS....
	defb 000h,000h,020h,058h,064h,02ch,01ch,002h,006h,004h,01eh,00ch,010h,010h,020h,000h	; a2b1  .. Xd,........ .
	defb 010h,000h,012h,00ch,068h,058h,020h,000h,068h,0fch,03ch,08ah,004h,001h,000h,000h	; a2c1  ....hX .h.<.....
	defb 000h,000h,000h,010h,014h,004h,000h,000h,000h,004h,010h,028h,018h,010h,000h,000h	; a2d1  ...........(....
	defb 000h,008h,000h,004h,008h,002h,010h,000h,000h,040h,014h,000h,004h,000h,000h,000h	; a2e1  .........@......

; ----------------------------------------------------------------------
; DATOS sprites_enemigos_0: Los 0x80 a 0xFF del primer juego de enemigos
;   0xa2f1..0xa6f1  (1024 bytes)
DATA_sprites_enemigos_0:
	defb 07fh,080h,0bfh,0bfh,0bfh,0bfh,0bfh,0bfh,0bfh,0bfh,0bfh,0bfh,0bfh,0bfh,0bfh,07fh	; a2f1  ................
	defb 0feh,001h,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0feh	; a301  ................
	defb 000h,000h,000h,030h,03ch,07fh,0bfh,0bfh,0bfh,080h,07fh,000h,030h,000h,000h,000h	; a311  ...0<.......0...
	defb 000h,000h,000h,00ch,03ch,0feh,0ffh,0ffh,0ffh,001h,0feh,000h,00ch,000h,000h,000h	; a321  ....<...........
	defb 020h,030h,038h,038h,03ch,07fh,0bfh,0bfh,0bfh,080h,07fh,000h,038h,038h,030h,020h	; a331   088<.......880 
	defb 004h,00ch,01ch,01ch,03ch,0feh,0ffh,0ffh,0ffh,001h,0feh,000h,01ch,01ch,00ch,004h	; a341  ....<...........
	defb 000h,000h,001h,003h,00fh,00bh,00bh,02bh,00bh,008h,00fh,000h,001h,000h,000h,000h	; a351  .......+........
	defb 000h,000h,000h,080h,0e0h,0e0h,0f0h,0f8h,0f0h,020h,0e0h,000h,000h,000h,000h,000h	; a361  ......... ......
	defb 001h,003h,003h,007h,00fh,00bh,06bh,0ebh,06bh,008h,00fh,000h,003h,003h,001h,000h	; a371  ......k.k.......
	defb 000h,080h,080h,0c0h,0e0h,0f0h,0fch,0feh,0fch,030h,0e0h,000h,080h,080h,000h,000h	; a381  .........0......
	defb 000h,000h,000h,00bh,017h,000h,04bh,04bh,04bh,04bh,000h,017h,00bh,000h,000h,000h	; a391  ......KKKK......
	defb 000h,000h,000h,0f0h,0f8h,000h,0feh,0feh,0feh,0feh,000h,0f8h,0f0h,000h,000h,000h	; a3a1  ................
	defb 00bh,017h,000h,001h,001h,001h,04bh,04bh,04bh,04bh,000h,001h,001h,001h,017h,00bh	; a3b1  ......KKKK......
	defb 0f0h,0f8h,000h,080h,080h,080h,0feh,0feh,0feh,0feh,000h,080h,080h,080h,0f8h,0f0h	; a3c1  ................
	defb 000h,003h,00ch,013h,02fh,02fh,05eh,05dh,05dh,05eh,02fh,02fh,013h,00ch,003h,000h	; a3d1  ....//^]]^//....
	defb 000h,0c0h,030h,0c8h,0f4h,0f4h,07ah,0bah,0fah,0fah,0f4h,0f4h,0c8h,030h,0c0h,000h	; a3e1  ..0...z......0..
	defb 000h,007h,01fh,03fh,07fh,07fh,0ffh,0fah,0fah,0fbh,07ch,07fh,03fh,01fh,007h,000h	; a3f1  ...?......|.?...
	defb 000h,0c0h,0feh,0feh,0e0h,0fch,0feh,000h,000h,0feh,000h,0fch,0feh,0feh,0c0h,000h	; a401  ................
	defb 000h,007h,01fh,03fh,07fh,07fh,0ffh,0fbh,0fbh,0fch,07fh,07fh,03fh,01fh,007h,000h	; a411  ...?........?...
	defb 000h,0c0h,0f0h,0feh,0feh,0e0h,0feh,0feh,0feh,000h,0fch,0feh,0feh,0e0h,0c0h,000h	; a421  ................
	defb 000h,003h,007h,00eh,01fh,01fh,03fh,0bfh,0bfh,000h,01fh,01fh,000h,007h,003h,000h	; a431  ......?.........
	defb 000h,0feh,0ffh,000h,0c0h,0e0h,0e0h,0d8h,0d8h,000h,0e0h,0c0h,000h,0ffh,0feh,000h	; a441  ................
	defb 000h,000h,001h,005h,00dh,01dh,01dh,03fh,001h,01dh,00dh,005h,001h,000h,000h,000h	; a451  .......?........
	defb 000h,000h,000h,0c0h,0e0h,0f0h,0f0h,0f8h,000h,0f0h,0e0h,0c0h,000h,000h,000h,000h	; a461  ................
	defb 000h,000h,001h,001h,001h,001h,001h,001h,001h,001h,001h,001h,001h,000h,000h,000h	; a471  ................
	defb 000h,000h,000h,080h,080h,080h,080h,080h,000h,080h,080h,080h,000h,000h,000h,000h	; a481  ................
	defb 000h,001h,003h,003h,003h,003h,003h,002h,003h,003h,000h,003h,003h,001h,001h,001h	; a491  ................
	defb 080h,080h,080h,0c0h,0c0h,0c0h,0c0h,040h,040h,0c0h,000h,0c0h,0c0h,0c0h,080h,000h	; a4a1  .......@@.......
	defb 000h,000h,020h,030h,03ch,03fh,00bh,002h,003h,003h,000h,000h,000h,000h,000h,000h	; a4b1  .. 0<?..........
	defb 000h,000h,000h,000h,000h,000h,0c0h,040h,060h,0f0h,03ch,03ch,00ch,004h,000h,000h	; a4c1  .......@`.<<....
	defb 000h,000h,000h,000h,000h,000h,003h,002h,003h,003h,008h,01eh,07ch,018h,000h,000h	; a4d1  ............|...
	defb 000h,000h,018h,03eh,078h,0f0h,0e0h,040h,040h,0c0h,000h,000h,000h,000h,000h,000h	; a4e1  ...>x..@@.......
	defb 000h,000h,000h,000h,000h,000h,03eh,0ffh,03eh,000h,000h,000h,000h,000h,000h,000h	; a4f1  ......>.>.......
	defb 000h,000h,000h,000h,07fh,0feh,060h,0c0h,000h,0feh,07fh,000h,000h,000h,000h,000h	; a501  ......`.........
	defb 000h,000h,000h,000h,000h,000h,007h,01fh,007h,000h,000h,000h,000h,000h,000h,000h	; a511  ................
	defb 004h,00ch,01ch,038h,070h,060h,0f0h,0f8h,0c0h,000h,070h,038h,01ch,00ch,004h,000h	; a521  ...8p`....p8....
	defb 000h,003h,001h,000h,000h,000h,000h,003h,000h,000h,000h,000h,001h,003h,000h,000h	; a531  ................
	defb 000h,080h,0c0h,0e0h,070h,038h,0fch,0ffh,0f8h,000h,070h,0e0h,0c0h,080h,000h,000h	; a541  ....p8....p.....
	defb 000h,001h,002h,007h,00ch,01bh,03fh,05dh,05dh,03eh,01fh,00fh,007h,002h,001h,000h	; a551  ......?]]>......
	defb 000h,080h,040h,0e0h,030h,0d8h,0ech,0eah,0eah,06ch,0d8h,0f0h,0e0h,040h,080h,000h	; a561  ..@.0....l...@..
	defb 000h,040h,020h,010h,00bh,00eh,014h,016h,017h,017h,00fh,00bh,010h,020h,040h,000h	; a571  .@ .......... @.
	defb 000h,002h,004h,008h,0d0h,070h,028h,068h,0e8h,0e8h,0f0h,0d0h,008h,004h,002h,000h	; a581  .....p(h........
	defb 000h,000h,000h,010h,00bh,00fh,016h,014h,014h,016h,00fh,00bh,010h,000h,000h,000h	; a591  ................
	defb 000h,000h,000h,008h,0d0h,0f0h,068h,028h,028h,068h,0f0h,0d0h,008h,000h,000h,000h	; a5a1  ......h((h......
	defb 000h,000h,000h,000h,003h,00fh,017h,017h,016h,014h,00eh,003h,000h,000h,000h,000h	; a5b1  ................
	defb 000h,000h,000h,000h,0c0h,0f0h,0e8h,0e8h,068h,028h,070h,0c0h,000h,000h,000h,000h	; a5c1  ........h(p.....
	defb 000h,000h,000h,000h,000h,003h,006h,00dh,006h,003h,000h,000h,000h,000h,000h,000h	; a5d1  ................
	defb 000h,000h,000h,000h,000h,080h,0c0h,060h,0c0h,080h,000h,000h,000h,000h,000h,000h	; a5e1  .......`........
	defb 000h,000h,000h,000h,000h,000h,00fh,07fh,0ffh,0ffh,0fch,073h,000h,000h,000h,000h	; a5f1  ...........s....
	defb 000h,000h,000h,000h,00fh,0ffh,0fch,0f3h,0cfh,03fh,0ffh,0ffh,000h,000h,000h,000h	; a601  .........?......
	defb 000h,000h,000h,000h,073h,0fch,0ffh,0ffh,07fh,00fh,000h,000h,000h,000h,000h,000h	; a611  ....s...........
	defb 000h,000h,000h,000h,0ffh,0ffh,03fh,0cfh,0f3h,0fch,0ffh,00fh,000h,000h,000h,000h	; a621  ......?.........
	defb 000h,000h,000h,000h,01ch,03fh,07fh,0ffh,07fh,03fh,01ch,000h,000h,000h,000h,000h	; a631  .....?...?......
	defb 000h,000h,000h,01eh,00eh,0c6h,0f2h,0fch,0f8h,0c2h,00eh,01eh,000h,000h,000h,000h	; a641  ................
	defb 000h,000h,000h,000h,007h,00fh,01fh,01fh,01fh,00fh,007h,000h,000h,000h,000h,000h	; a651  ................
	defb 000h,000h,000h,030h,090h,0d0h,0e0h,0f0h,0e0h,0c0h,090h,030h,000h,000h,000h,000h	; a661  ...0.......0....
	defb 000h,000h,000h,000h,000h,001h,003h,003h,003h,001h,000h,000h,000h,000h,000h,000h	; a671  ................
	defb 000h,000h,000h,040h,0e0h,0f0h,0f8h,0f8h,0f8h,0f0h,0e0h,040h,000h,000h,000h,000h	; a681  ...@.......@....
	defb 000h,000h,000h,018h,013h,017h,00fh,01fh,00fh,007h,013h,018h,000h,000h,000h,000h	; a691  ................
	defb 000h,000h,000h,000h,0c0h,0e0h,0f0h,0f0h,0f0h,0e0h,0c0h,000h,000h,000h,000h,000h	; a6a1  ................
	defb 000h,000h,000h,0f0h,0c0h,087h,0bfh,0ffh,03fh,087h,0c0h,0f0h,000h,000h,000h,000h	; a6b1  ........?.......
	defb 000h,000h,000h,000h,070h,0f8h,0fch,0feh,0fch,0f8h,070h,000h,000h,000h,000h,000h	; a6c1  ....p.....p.....
	defb 000h,000h,00fh,07fh,0ffh,0ffh,0fch,073h,000h,0fch,0ffh,0ffh,07fh,00fh,000h,000h	; a6d1  .......s........
	defb 00fh,0ffh,0fch,0f3h,0cfh,03fh,0ffh,0ffh,000h,0ffh,03fh,0cfh,0f3h,0fch,0ffh,00fh	; a6e1  .....?....?.....

; ----------------------------------------------------------------------
; DATOS sprites_enemigos_1: Los del segundo
;   0xa6f1..0xaaf1  (1024 bytes)
DATA_sprites_enemigos_1:
	defb 007h,000h,01fh,067h,0f8h,07fh,01fh,000h,007h,000h,000h,000h,000h,000h,000h,000h	; a6f1  ...g............
	defb 0c0h,030h,0cfh,0d0h,017h,0d7h,0d7h,010h,0c0h,000h,000h,000h,000h,000h,000h,000h	; a701  .0..............
	defb 001h,002h,002h,002h,002h,002h,002h,002h,002h,002h,002h,002h,002h,002h,002h,001h	; a711  ................
	defb 080h,0c0h,0c0h,0c0h,0c0h,0c0h,0c0h,0c0h,0c0h,0c0h,0c0h,0c0h,0c0h,0c0h,0c0h,080h	; a721  ................
	defb 000h,000h,0ffh,000h,0ffh,0ffh,0ffh,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a731  ................
	defb 07fh,0feh,002h,0ffh,0ffh,002h,0feh,0feh,07fh,000h,000h,000h,000h,000h,000h,000h	; a741  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,010h,02ch,06eh,06dh,00ch,0e3h,07fh,000h	; a751  .........,nm....
	defb 000h,000h,000h,000h,000h,000h,000h,000h,008h,034h,03eh,0b6h,030h,08fh,0feh,000h	; a761  .........4>.0...
	defb 03fh,0dfh,000h,007h,03bh,01bh,007h,00fh,00fh,007h,013h,038h,007h,00fh,0dfh,03fh	; a771  ?...;......8...?
	defb 080h,0c0h,000h,0c0h,0e0h,0beh,07fh,000h,0f8h,07fh,0beh,000h,0c0h,080h,0c0h,080h	; a781  ................
	defb 000h,000h,001h,003h,003h,000h,008h,007h,007h,008h,000h,003h,003h,001h,000h,000h	; a791  ................
	defb 000h,0f8h,0f0h,0e0h,0e0h,000h,0c0h,0f0h,0f0h,000h,0c0h,0e0h,0e0h,0f0h,0f8h,000h	; a7a1  ................
	defb 000h,000h,000h,000h,000h,000h,000h,0ffh,0ffh,000h,000h,000h,000h,000h,000h,000h	; a7b1  ................
	defb 000h,003h,007h,07fh,0ffh,060h,0c0h,0e0h,0e0h,000h,060h,0ffh,07fh,000h,003h,000h	; a7c1  .....`....`.....
	defb 000h,000h,000h,000h,000h,01ah,07dh,0ffh,06ch,03bh,000h,000h,000h,000h,000h,000h	; a7d1  ......}.l;......
	defb 000h,000h,000h,000h,000h,000h,0d0h,0afh,0a0h,000h,000h,000h,000h,000h,000h,000h	; a7e1  ................
	defb 000h,018h,03ch,01eh,01fh,00dh,01eh,03fh,07fh,07fh,03fh,01fh,01fh,01eh,00ch,000h	; a7f1  ..<....?..?.....
	defb 000h,000h,000h,018h,03ch,0dch,078h,0f0h,0e8h,0f4h,0ech,0f8h,000h,000h,000h,000h	; a801  ....<.x.........
	defb 000h,000h,038h,03eh,01fh,00dh,03eh,07fh,0ffh,0ffh,03fh,00fh,007h,000h,000h,000h	; a811  ..8>..>...?.....
	defb 000h,000h,000h,018h,03ch,0fch,078h,0f8h,0e8h,0e8h,0f0h,0c0h,000h,000h,000h,000h	; a821  ....<.x.........
	defb 000h,000h,000h,000h,01ch,03fh,01dh,00eh,00fh,01fh,03fh,03fh,00fh,000h,000h,000h	; a831  .....?....??....
	defb 000h,000h,000h,000h,000h,030h,0f8h,078h,0f8h,0d0h,0d0h,0e0h,0c0h,000h,000h,000h	; a841  .....0.x........
	defb 000h,000h,000h,000h,000h,000h,000h,001h,00eh,013h,031h,00fh,0ffh,008h,008h,008h	; a851  ..........1.....
	defb 000h,000h,000h,000h,000h,03fh,0fch,0feh,0c1h,0fdh,0fdh,0feh,0ffh,047h,040h,040h	; a861  .....?.......G@@
	defb 000h,003h,00fh,01fh,03fh,01fh,00fh,00fh,00fh,00fh,01fh,03fh,01fh,00fh,003h,000h	; a871  ....?......?....
	defb 000h,0c0h,0f0h,0f8h,0fch,0fch,0feh,0feh,0feh,0feh,0fch,0fch,0f8h,0f0h,0c0h,000h	; a881  ................
	defb 000h,003h,00fh,01fh,03fh,03fh,07fh,07fh,07fh,07fh,03fh,03ch,018h,00ch,003h,000h	; a891  ....??....?<....
	defb 000h,0c0h,0f0h,0f8h,0fch,0fch,0feh,0feh,0feh,0feh,0fch,03ch,018h,030h,0c0h,000h	; a8a1  ...........<.0..
	defb 000h,003h,00fh,01fh,03fh,03fh,07fh,07fh,07fh,07fh,03fh,03fh,01fh,00fh,003h,000h	; a8b1  ....??....??....
	defb 000h,0c0h,0f0h,0f8h,0fch,0cch,086h,086h,086h,086h,0cch,0fch,0f8h,0f0h,0c0h,000h	; a8c1  ................
	defb 000h,003h,00ch,018h,03ch,03fh,07fh,07fh,07fh,07fh,03fh,03fh,01fh,00fh,003h,000h	; a8d1  ....<?....??....
	defb 000h,0c0h,030h,018h,03ch,0fch,0feh,0feh,0feh,0feh,0fch,0fch,0f8h,0f0h,0c0h,000h	; a8e1  ..0.<...........
	defb 000h,000h,007h,00dh,00dh,007h,018h,036h,036h,01fh,007h,00dh,00dh,007h,000h,000h	; a8f1  .......66.......
	defb 000h,000h,0c0h,080h,080h,0c0h,03ch,0d8h,0d8h,07ch,0c0h,080h,080h,0c0h,000h,000h	; a901  ......<..|......
	defb 000h,000h,000h,000h,000h,000h,003h,006h,006h,003h,000h,000h,000h,000h,000h,000h	; a911  ................
	defb 000h,000h,000h,000h,000h,000h,0e0h,0c0h,0c0h,0e0h,000h,000h,000h,000h,000h,000h	; a921  ................
	defb 000h,000h,000h,010h,008h,006h,007h,003h,007h,006h,008h,010h,000h,000h,000h,000h	; a931  ................
	defb 000h,000h,000h,010h,020h,0c0h,0c0h,080h,0c0h,0c0h,020h,010h,000h,000h,000h,000h	; a941  .... ..... .....
	defb 000h,040h,023h,01fh,01bh,013h,03fh,03fh,03fh,03fh,003h,01bh,01fh,023h,040h,000h	; a951  .@#...????...#@.
	defb 000h,002h,0c4h,0d8h,0c8h,0c8h,0fch,0fch,0fch,0fch,0c0h,0d8h,0d8h,0c4h,002h,000h	; a961  ................
	defb 000h,000h,000h,000h,001h,002h,004h,008h,008h,004h,002h,001h,000h,000h,000h,000h	; a971  ................
	defb 000h,000h,000h,000h,080h,040h,020h,010h,010h,020h,040h,080h,000h,000h,000h,000h	; a981  .....@ .. @.....
	defb 000h,000h,000h,001h,003h,007h,00eh,01ch,01ch,00eh,007h,003h,001h,000h,000h,000h	; a991  ................
	defb 000h,000h,000h,080h,0c0h,0e0h,070h,038h,038h,070h,0e0h,0c0h,080h,000h,000h,000h	; a9a1  ......p88p......
	defb 000h,000h,001h,002h,006h,00eh,01eh,03eh,020h,010h,008h,004h,002h,001h,000h,000h	; a9b1  .......> .......
	defb 000h,000h,080h,0c0h,0e0h,0f0h,0f8h,0fch,004h,0f8h,0f0h,0e0h,0c0h,080h,000h,000h	; a9c1  ................
	defb 000h,000h,001h,001h,001h,003h,007h,03fh,007h,003h,001h,001h,001h,000h,000h,000h	; a9d1  .......?........
	defb 000h,000h,000h,000h,000h,080h,0c0h,0f8h,0c0h,080h,000h,000h,000h,000h,000h,000h	; a9e1  ................
	defb 000h,000h,000h,000h,001h,07fh,0ffh,07fh,001h,000h,000h,000h,000h,000h,003h,007h	; a9f1  ................
	defb 000h,000h,00fh,03eh,0f8h,0e6h,0e7h,0fch,0c0h,01ch,00ah,007h,00ah,0ech,0f0h,0fch	; aa01  ...>............
	defb 000h,000h,001h,03fh,07fh,03fh,001h,000h,000h,000h,000h,000h,000h,001h,007h,00fh	; aa11  ...?.?..........
	defb 00fh,03eh,0f8h,0e6h,0e7h,0fch,0c0h,018h,01ch,004h,00eh,004h,018h,0d8h,0e0h,0f8h	; aa21  .>..............
	defb 000h,000h,000h,000h,000h,001h,001h,001h,000h,001h,005h,009h,00ch,011h,02bh,043h	; aa31  ..............+C
	defb 000h,000h,000h,078h,0fch,03ch,03fh,0ffh,0ffh,0f3h,07ch,074h,0c4h,0dch,0b8h,0bch	; aa41  ...x.<?...|t....
	defb 000h,001h,003h,006h,00eh,01dh,019h,01bh,01bh,02bh,033h,005h,006h,000h,000h,000h	; aa51  .........+3.....
	defb 004h,074h,070h,0e0h,0e0h,040h,080h,0c0h,0c0h,0c0h,0c0h,0c0h,0c0h,000h,000h,000h	; aa61  .tp..@..........
	defb 000h,000h,000h,001h,003h,004h,0f4h,017h,003h,007h,005h,005h,003h,007h,00eh,00eh	; aa71  ................
	defb 000h,000h,000h,0e0h,0ffh,0f4h,0fch,0ffh,0fch,0cch,0f0h,0d0h,010h,070h,0e0h,0f0h	; aa81  .............p..
	defb 000h,005h,005h,005h,005h,000h,005h,00dh,00dh,00dh,00dh,00dh,004h,009h,00dh,000h	; aa91  ................
	defb 010h,0d0h,0c0h,0c0h,0c0h,040h,080h,0c0h,0c0h,0c0h,0c0h,0e0h,0e0h,060h,0e0h,000h	; aaa1  .....@.......`..
	defb 000h,000h,000h,000h,001h,003h,004h,0f4h,017h,003h,007h,03bh,03dh,00fh,006h,00fh	; aab1  ...........;=...
	defb 000h,000h,000h,000h,0e0h,0ffh,0f4h,0fch,0ffh,0fch,0cch,0f0h,0d0h,010h,0f0h,0e0h	; aac1  ................
	defb 000h,003h,006h,00ah,017h,02fh,04fh,05eh,0beh,05ch,05ch,038h,018h,000h,000h,000h	; aad1  ...../O^.\\8....
	defb 081h,03dh,0f8h,0e0h,040h,080h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; aae1  .=..@...........

; ----------------------------------------------------------------------
; DATOS sprites_bocas: Las cinco bocas de los fuertes
;   0xaaf1..0xab91  (160 bytes)
DATA_sprites_bocas:
	defb 000h,040h,060h,070h,070h,07fh,07fh,07fh,07fh,000h,07fh,040h,070h,060h,040h,000h	; aaf1  .@`pp......@p`@.
	defb 000h,002h,006h,00eh,00eh,0feh,0feh,0feh,0feh,000h,0fch,002h,00eh,006h,002h,000h	; ab01  ................
	defb 000h,000h,000h,000h,000h,003h,00fh,01eh,00fh,000h,000h,000h,000h,000h,000h,000h	; ab11  ................
	defb 080h,0c0h,0e0h,0e0h,0f0h,0f8h,0f8h,038h,0f8h,000h,0f0h,000h,0e0h,0c0h,080h,000h	; ab21  .......8........
	defb 000h,000h,003h,00fh,01fh,01fh,03eh,03dh,03dh,03eh,01fh,01fh,00fh,003h,000h,000h	; ab31  ......>==>......
	defb 000h,000h,0c0h,0f0h,0f8h,0f8h,07ch,0bch,0fch,0fch,0f8h,0f8h,0f0h,0c0h,000h,000h	; ab41  ......|.........
	defb 000h,000h,007h,00fh,01fh,03ch,03bh,03bh,03bh,03bh,03dh,01fh,00fh,007h,000h,000h	; ab51  .....<;;;;=.....
	defb 000h,000h,0e0h,0f0h,0f8h,03ch,0dch,0fch,0fch,0fch,0fch,0f8h,0f0h,0e0h,000h,000h	; ab61  .....<..........
	defb 000h,0fch,084h,0bdh,0fdh,001h,01fh,01fh,01fh,013h,01fh,0feh,085h,0bch,0fch,000h	; ab71  ................
	defb 000h,07eh,042h,0deh,0feh,0c0h,0b0h,0b0h,0b0h,090h,0b0h,07eh,0c2h,05eh,07eh,000h	; ab81  .~B........~.^~.

; ----------------------------------------------------------------------
; DATOS sprites_naves_grandes: Las cuatro naves grandes, cuatro sprites cada
;   una: azul, amarilla, verde y roja
;   0xab91..0xad91  (512 bytes)
DATA_sprites_naves_grandes:
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; ab91  ................
	defb 000h,00fh,01fh,0ffh,080h,0ffh,0ffh,0ffh,07fh,000h,000h,000h,000h,000h,000h,000h	; aba1  ................
	defb 000h,0fch,0feh,0ffh,000h,0ffh,0f8h,0ffh,0ffh,000h,080h,0e0h,0e0h,0e0h,0e0h,0e0h	; abb1  ................
	defb 000h,000h,000h,0c0h,040h,0ffh,000h,000h,0c0h,000h,000h,000h,000h,000h,000h,000h	; abc1  ....@...........
	defb 000h,000h,000h,000h,000h,000h,000h,000h,001h,01fh,07fh,0ffh,07fh,01fh,001h,000h	; abd1  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,0f0h,0f0h,0f8h,0fdh,0feh,0ffh,0ffh,00fh	; abe1  ................
	defb 0e0h,070h,070h,070h,070h,070h,070h,070h,070h,08fh,07fh,0ffh,07fh,08fh,0f0h,0ffh	; abf1  .pppppppp.......
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,080h,080h,080h,000h,0f8h,0feh	; ac01  ................
	defb 001h,002h,005h,00ah,015h,02ah,055h,0aah,003h,000h,000h,000h,000h,000h,000h,001h	; ac11  .....*U.........
	defb 055h,0aah,055h,0aah,055h,0aah,055h,0aah,0ffh,000h,01fh,01fh,01fh,01fh,05fh,0dfh	; ac21  U.U.U.U......._.
	defb 055h,0aah,055h,0aah,055h,0aah,055h,0aah,0ffh,000h,0feh,0feh,0feh,0feh,0feh,0feh	; ac31  U.U.U.U.........
	defb 055h,0aah,054h,0a8h,050h,0a0h,040h,080h,080h,000h,000h,000h,020h,060h,0e0h,080h	; ac41  U.T.P.@..... `..
	defb 003h,003h,000h,000h,000h,000h,000h,003h,0fch,07fh,03fh,01fh,00fh,007h,003h,001h	; ac51  ..........?.....
	defb 0d8h,0deh,01fh,01fh,01fh,03fh,03fh,0ffh,000h,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; ac61  .....??.........
	defb 01eh,01eh,09eh,0feh,0feh,0feh,0feh,0ffh,000h,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; ac71  ................
	defb 000h,080h,040h,020h,010h,008h,004h,080h,000h,0c0h,0e0h,0f0h,0f8h,0fch,0feh,0ffh	; ac81  ..@ ............
	defb 000h,000h,000h,000h,000h,000h,000h,0feh,001h,00fh,00fh,01fh,01fh,03fh,03fh,0ffh	; ac91  .............??.
	defb 000h,00fh,00fh,01fh,01fh,03fh,03fh,07ch,07ch,0fch,0ffh,0ffh,0fbh,0fbh,0fch,0ffh	; aca1  .....??||.......
	defb 000h,000h,0f0h,0ffh,0ffh,0ffh,0ffh,000h,000h,000h,080h,080h,0f0h,0f0h,000h,0c0h	; acb1  ................
	defb 000h,000h,000h,000h,0f0h,0ffh,0ffh,000h,000h,000h,000h,000h,000h,000h,000h,000h	; acc1  ................
	defb 0ffh,000h,03fh,01fh,01fh,00fh,00fh,00fh,0feh,000h,000h,000h,000h,000h,000h,000h	; acd1  ..?.............
	defb 0ffh,000h,0feh,0feh,0ffh,0ffh,0f3h,00ch,07ch,03fh,03fh,01fh,01fh,00fh,00fh,000h	; ace1  ........|??.....
	defb 0c0h,000h,0fch,0fch,000h,0c0h,000h,000h,000h,0ffh,0ffh,0ffh,0ffh,0f0h,000h,000h	; acf1  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,0ffh,0ffh,0f0h,000h,000h,000h,000h	; ad01  ................
	defb 000h,000h,000h,000h,000h,000h,000h,0ffh,01fh,001h,000h,000h,000h,000h,000h,000h	; ad11  ................
	defb 000h,000h,000h,000h,000h,000h,000h,0f8h,0fch,0feh,01fh,01fh,000h,03fh,00fh,0ffh	; ad21  .............?..
	defb 03fh,000h,000h,001h,003h,007h,00fh,01fh,03fh,07fh,0ffh,0ffh,07fh,0ffh,07fh,07fh	; ad31  ?.......?.......
	defb 0ffh,000h,0feh,0feh,0fch,0fch,0f8h,0f8h,0f0h,0f0h,0e0h,0ffh,0ffh,000h,0f0h,0f0h	; ad41  ................
	defb 000h,000h,000h,000h,000h,001h,01fh,0ffh,000h,000h,000h,000h,000h,000h,000h,000h	; ad51  ................
	defb 00fh,03fh,000h,01fh,01fh,0feh,0fch,0f8h,000h,000h,000h,000h,000h,000h,000h,000h	; ad61  .?..............
	defb 07fh,0ffh,000h,0beh,07fh,0ffh,0ffh,07fh,03fh,01fh,00fh,007h,003h,001h,03fh,000h	; ad71  ........?.....?.
	defb 0f0h,0e0h,0ffh,0ffh,000h,0f0h,0f0h,0f8h,0f8h,0fch,0fch,0feh,0feh,0ffh,0ffh,000h	; ad81  ................

; ----------------------------------------------------------------------
; DATOS sprites_llama: La llama de la nave al irse
;   0xad91..0xadd1  (64 bytes)
DATA_sprites_llama:
	defb 000h,000h,000h,000h,000h,004h,000h,005h,038h,002h,000h,010h,000h,000h,000h,000h	; ad91  ........8.......
	defb 000h,000h,000h,000h,000h,000h,060h,0d8h,000h,0c8h,0e0h,000h,000h,000h,000h,000h	; ada1  ......`.........
	defb 000h,000h,000h,000h,000h,002h,000h,003h,05eh,003h,001h,002h,000h,000h,000h,000h	; adb1  ........^.......
	defb 000h,000h,000h,000h,000h,0a0h,030h,0e8h,020h,000h,0d8h,000h,080h,000h,000h,000h	; adc1  ......0. .......

; ----------------------------------------------------------------------
; DATOS sprite_esfera: La esfera del arma especial
;   0xadd1..0xadf1  (32 bytes)
DATA_sprite_esfera:
	defb 001h,00fh,003h,017h,047h,00eh,03bh,0efh,039h,00fh,006h,017h,043h,007h,000h,000h	; add1  ....G.;.9...C...
	defb 0e0h,0b8h,0ech,04eh,0fah,0cfh,0f5h,0f7h,0e9h,0fbh,0eeh,056h,0fch,098h,0e0h,000h	; ade1  ...N.......V....

; ======================================================================
; CODIGO 0xadf1..0xae09  (24 bytes)
; ======================================================================



; ----------------------------------------------------------------------
; ===== LAS OLEADAS =====
; ----------------------------------------------------------------------
lista_de_la_fase:		; La lista de la fase en la que se esta
	ld a,(0e2d4h)		;adf1   ; la fase, desde cero
lista_de_la_fase_a:		; La de la fase A
	add a,a			;adf4   ; dos bytes por fase
	ld e,a			;adf5
	ld d,000h		;adf6
	ld hl,0ae09h		;adf8   ; las 33 listas
	add hl,de			;adfb
	ld e,(hl)			;adfc
	inc hl			;adfd
	ld d,(hl)			;adfe
	ld a,(de)			;adff   ; el primer byte: que juego de dibujos
	ld (0e2d5h),a		;ae00   ; el juego de dibujos de los enemigos
	inc de			;ae03   ; y detras, la lista
	ld (0e2ceh),de		;ae04   ; por donde va la lista de la fase
	ret			;ae08

; ----------------------------------------------------------------------
; DATOS tabla_fases: Las listas de las 32 fases y la de la demostracion
;   0xae09..0xae4b  (66 bytes)
DATA_tabla_fases:
	defw 0aeb7h,0aed0h,0aefah,0af1dh,0af51h,0af78h,0af9ch,0afd1h	; ae09
	defw 0afe4h,0b00fh,0b02fh,0b05ah,0b07eh,0b09ah,0b0bch,0b0d6h	; ae19
	defw 0b0fch,0b125h,0b147h,0b16dh,0b18fh,0b1b6h,0b213h,0b232h	; ae29
	defw 0b289h,0b29ch,0b2c4h,0b2f8h,0b321h,0b343h,0b361h,0b37eh	; ae39
	defw 0b3b7h	; ae49

; ======================================================================
; CODIGO 0xae4b..0xaeb7  (108 bytes)
; ======================================================================


saca_oleada:		; Cada 36 cuadros (20 en hard), el siguiente de la lista
	ld a,(0e2c4h)		;ae4b   ; con otra cosa que cero, ni fondo ni oleadas
	or a			;ae4e
	ret nz			;ae4f   ; el fondo parado: ya no salen mas
	ld hl,0e2d3h		;ae50   ; los cuadros que faltan para la proxima oleada
	dec (hl)			;ae53
	ret nz			;ae54   ; aun no
	ld a,(0e2b2h)		;ae55   ; el nivel: 36, easy; 20, hard
	ld (hl),a			;ae58
	ld hl,(0e2ceh)		;ae59   ; por donde va la lista de la fase
lee_lista:
	ld a,(hl)			;ae5c
	cp 0ffh		;ae5d   ; 0xFF: se acabo la lista
	jr nz,no_es_el_final		;ae5f
	ld hl,0e2d0h		;ae61   ; lo que ha pasado: 0, muerto; 1, fin; 2, acabada la lista; 3, fuera la musica; 4, fase hecha; 5, contada la barrera
	set 2,(hl)		;ae64   ; y lo que pase despues lo decide 0x9190
	ret			;ae66
no_es_el_final:
	push af			;ae67
	cpl			;ae68   ; los dos bits altos a uno: una orden
	and 0c0h		;ae69
	jr z,orden_de_lista		;ae6b
	pop af			;ae6d   ; un tipo de objeto
	inc hl			;ae6e
	ld (0e2ceh),hl		;ae6f   ; por donde va la lista de la fase
	ex af,af'			;ae72   ; a guardarlo
	call busca_hueco		;ae73   ; un hueco
	jr c,cuenta_grupo		;ae76   ; no cabe: se pierde
	ex af,af'			;ae78   ; el tipo; el 0 es que no sale nadie
	ld (hl),a			;ae79
	jr cuenta_grupo		;ae7a
orden_de_lista:
	pop af			;ae7c
	bit 5,a		;ae7d
	jr z,largo_del_grupo		;ae7f   ; de cuantos es el grupo
	and 01fh		;ae81   ; 0xE0 a 0xFF: cuantas veces se repite cada grupo
	ld (0e2c6h),a		;ae83   ; las veces que se repite cada grupo
	ld (0e2c8h),a		;ae86   ; las veces que le quedan al grupo
	jr orden_hecha		;ae89
largo_del_grupo:
	and 01fh		;ae8b   ; 0xC0 a 0xDF: cuantos lleva cada grupo
	ld (0e2c7h),a		;ae8d   ; cuantos lleva cada grupo
	ld (0e2c9h),a		;ae90   ; los que le quedan al grupo
orden_hecha:
	inc hl			;ae93
	jr lee_lista		;ae94
cuenta_grupo:
	ld hl,0e2c9h		;ae96   ; los que le quedan al grupo
	dec (hl)			;ae99
	ret nz			;ae9a   ; faltan del grupo
	ld a,(0e2c7h)		;ae9b   ; cuantos lleva cada grupo
	ld (hl),a			;ae9e
	ld hl,0e2c8h		;ae9f   ; las veces que le quedan al grupo
	dec (hl)			;aea2
	jr z,grupo_nuevo		;aea3   ; ya se ha repetido bastante
	ld hl,(0e2ceh)		;aea5   ; por donde va la lista de la fase
	ld e,a			;aea8   ; si no, al principio del grupo
	ld d,000h		;aea9
	or a			;aeab
	sbc hl,de		;aeac
	ld (0e2ceh),hl		;aeae   ; por donde va la lista de la fase
	ret			;aeb1
grupo_nuevo:
	ld a,(0e2c6h)		;aeb2   ; las veces que se repite cada grupo
	ld (hl),a			;aeb5
	ret			;aeb6

; ----------------------------------------------------------------------
; DATOS fases: Las 33 listas: el juego de dibujos y, detras, ordenes (0xC0 +
;   cuantos, 0xE0 + veces) y tipos de objeto; 0xFF acaba
;   0xaeb7..0xb3c9  (1298 bytes)
DATA_fases:
	defb 000h,0e9h,0c3h,01fh,000h,000h,021h,000h,000h,0c2h,04fh,000h,021h,000h,018h,000h	; aeb7  ......!...O.!...
	defb 01fh,000h,01ah,000h,022h,000h,01dh,000h,0ffh,000h,0c2h,0e8h,000h,018h,018h,018h	; aec7  ...."...........
	defb 000h,000h,04fh,000h,022h,000h,021h,021h,020h,000h,01fh,01fh,01fh,000h,01dh,000h	; aed7  ..O.".!! .......
	defb 01dh,01dh,01ah,000h,020h,000h,000h,000h,01bh,000h,023h,000h,028h,000h,000h,000h	; aee7  .... .....#.(...
	defb 020h,020h,0ffh,000h,0c3h,0e9h,018h,01bh,000h,0e1h,000h,000h,000h,0e9h,04fh,04fh	; aef7    ............OO
	defb 04fh,022h,021h,000h,0e1h,0c1h,08ah,0e9h,0c3h,01bh,021h,000h,022h,022h,000h,020h	; af07  O"!.......!."". 
	defb 020h,000h,01bh,018h,000h,0ffh,000h,0e9h,021h,021h,0e1h,028h,0e8h,01ah,0e1h,000h	; af17   .......!!.(....
	defb 0e8h,0c2h,01ah,01bh,000h,01bh,021h,022h,01dh,01fh,021h,01fh,018h,021h,028h,000h	; af27  ......!"..!..!(.
	defb 0c3h,018h,01ah,01bh,01dh,01fh,020h,0c1h,0e1h,023h,0c8h,000h,0e8h,0c2h,04fh,01ah	; af37  ...... ..#....O.
	defb 01bh,01dh,0c3h,018h,04fh,022h,01fh,022h,028h,0ffh,000h,0c2h,0e9h,01ah,020h,01ah	; af47  ....O"."(..... .
	defb 020h,01ah,020h,023h,000h,023h,000h,0c1h,0e1h,039h,0c2h,0e9h,000h,000h,000h,021h	; af57   . #.#...9.....!
	defb 021h,021h,0e1h,0c1h,08ah,024h,0c2h,0e9h,028h,04fh,022h,020h,01dh,04fh,01fh,020h	; af67  !!...$..(O" .O. 
	defb 0ffh,001h,0e9h,0c2h,05fh,05fh,055h,000h,0e2h,05bh,05bh,0e9h,06ah,000h,05ch,000h	; af77  ....__U..[[.j.\.
	defb 05ch,000h,05ch,05ch,000h,000h,05fh,000h,059h,000h,055h,000h,068h,000h,000h,000h	; af87  \.\\.._.Y.U.h...
	defb 05bh,000h,05bh,000h,0ffh,000h,0e8h,0c4h,018h,01ah,01bh,01dh,0c3h,023h,000h,000h	; af97  [.[..........#..
	defb 0c1h,0e1h,050h,0c3h,0e8h,000h,000h,000h,01ah,022h,000h,0c2h,01ah,022h,028h,01fh	; afa7  ..P......"..."(.
	defb 022h,01ah,020h,01fh,04fh,01fh,0e5h,0c5h,018h,01ah,01bh,01dh,01fh,04fh,028h,022h	; afb7  ". .O........O("
	defb 021h,020h,0e1h,0c1h,08ah,0e8h,0c2h,01ah,020h,0ffh,001h,050h,0e8h,055h,055h,000h	; afc7  ! ...... ..P.UU.
	defb 000h,055h,000h,0e1h,04bh,0e8h,055h,055h,000h,000h,055h,000h,0ffh,001h,0e8h,0c2h	; afd7  .U..K.UU..U.....
	defb 05ch,000h,05ch,05ch,05ch,055h,05ch,059h,05ch,05bh,05ch,05dh,05ch,05fh,05ch,068h	; afe7  \.\\\U\Y\[\]\_\h
	defb 05ch,069h,05ch,06ah,000h,000h,000h,06bh,06ah,06ah,06ah,05fh,05bh,000h,0e2h,000h	; aff7  \i\j...kjjj_[...
	defb 000h,000h,05dh,000h,06ah,000h,060h,0ffh,000h,0e8h,000h,000h,0e1h,050h,0e8h,000h	; b007  ..].j.`......P..
	defb 000h,000h,000h,000h,0e1h,04bh,0e8h,000h,000h,000h,000h,000h,0e1h,039h,0e8h,000h	; b017  .....K.......9..
	defb 000h,000h,000h,000h,0e1h,02ah,08ah,0ffh,000h,0e8h,0c2h,01ah,01ah,01ah,018h,01ah	; b027  .....*..........
	defb 01bh,01ah,01dh,01ah,01fh,01ah,020h,01ah,021h,01ah,022h,01ah,04fh,000h,000h,0c1h	; b037  ...... .!.".O...
	defb 0e1h,04bh,0c2h,0e8h,000h,000h,04fh,000h,04fh,04fh,04fh,028h,023h,000h,023h,022h	; b047  .K....O.OOO(#.#"
	defb 021h,021h,0ffh,001h,0e8h,0c2h,055h,055h,055h,059h,055h,05bh,055h,05ch,055h,05dh	; b057  !!....UUUYU[U\U]
	defb 055h,05fh,055h,05fh,055h,068h,055h,069h,055h,06ah,055h,055h,055h,055h,000h,000h	; b067  U_U_UhUiUjUUUU..
	defb 000h,06ch,06ch,06ch,000h,06bh,0ffh,001h,0e8h,0c3h,05dh,05fh,000h,068h,055h,000h	; b077  .lll.k....]_.hU.
	defb 0c2h,05dh,05fh,068h,055h,0e1h,0c1h,060h,08ah,0e8h,06ch,0c3h,06ah,06ah,06ah,0c2h	; b087  .]_hU..`..l.jjj.
	defb 06ah,068h,0ffh,000h,0e8h,0c2h,020h,000h,020h,020h,020h,018h,020h,01ah,020h,01bh	; b097  jh.... .   . . .
	defb 020h,01dh,020h,01fh,020h,021h,020h,022h,020h,023h,020h,024h,020h,028h,020h,04fh	; b0a7   . . ! " # $ ( O
	defb 020h,037h,020h,020h,0ffh,001h,0e8h,06bh,06bh,06bh,06bh,06bh,06bh,06bh,06bh,06bh	; b0b7   7  ...kkkkkkkkk
	defb 06bh,06bh,06bh,06bh,06bh,000h,06bh,06bh,06bh,06bh,06bh,06bh,06bh,06bh,0ffh,000h	; b0c7  kkkkk.kkkkkkkk..
	defb 0e8h,0c2h,023h,024h,0c4h,02ah,000h,000h,000h,021h,021h,021h,021h,050h,000h,000h	; b0d7  ..#$.*...!!!!P..
	defb 000h,04fh,04fh,04fh,04fh,023h,000h,000h,000h,024h,000h,000h,000h,023h,000h,024h	; b0e7  .OOOO#...$...#.$
	defb 000h,0e1h,0c1h,01dh,0ffh,000h,0e8h,0c2h,07bh,000h,07bh,07bh,07bh,018h,07bh,01ah	; b0f7  ........{.{{{.{.
	defb 07bh,01bh,07bh,01dh,07bh,01fh,0e1h,0c1h,08ah,0e8h,0c2h,07bh,020h,07bh,021h,07bh	; b107  {.{.{......{ {!{
	defb 022h,07bh,023h,07bh,028h,07bh,024h,07bh,037h,07bh,070h,07bh,07bh,0ffh,000h,0e8h	; b117  "{#{({${7{p{{...
	defb 0c2h,018h,037h,01ah,01bh,01dh,01fh,021h,022h,023h,024h,028h,01dh,01bh,022h,022h	; b127  ..7....!"#$(..""
	defb 01ah,020h,018h,018h,04fh,028h,04fh,01bh,022h,028h,020h,01fh,037h,01ah,043h,0ffh	; b137  . ..O(O."( .7.C.
	defb 001h,0c6h,0e8h,040h,000h,000h,000h,000h,000h,0e1h,0c3h,071h,000h,000h,045h,0e8h	; b147  ...@.......q..E.
	defb 000h,05fh,05fh,05fh,05dh,05ch,055h,059h,05bh,068h,069h,06ah,06ch,06bh,06ah,000h	; b157  .___]\UY[hijlkj.
	defb 000h,060h,000h,000h,000h,0ffh,000h,0e9h,04fh,0e1h,000h,0e9h,04fh,04fh,0e1h,000h	; b167  .`......O...OO..
	defb 0e9h,04fh,04fh,04fh,0e1h,000h,08ah,0e9h,04fh,04fh,04fh,04fh,0e1h,000h,0e9h,04fh	; b177  .OOO....OOOO...O
	defb 04fh,04fh,04fh,04fh,0e1h,000h,0e9h,0ffh,001h,0c2h,0e8h,000h,000h,07eh,05fh,07eh	; b187  OOOO.........~_~
	defb 05fh,0c1h,0e1h,08ah,0c2h,0e8h,080h,000h,05ch,000h,080h,000h,07fh,000h,000h,000h	; b197  _.......\.......
	defb 080h,000h,07dh,07dh,069h,068h,05dh,05fh,07dh,07eh,000h,000h,05dh,07eh,0ffh,001h	; b1a7  ..}}ih]_}~..]~..
	defb 0e9h,0c2h,055h,055h,055h,055h,059h,000h,059h,000h,059h,059h,05fh,05fh,068h,068h	; b1b7  ..UUUUY.Y.YY__hh
	defb 055h,068h,0e1h,060h,000h,000h,000h,000h,000h,0e9h,06bh,000h,06bh,06bh,000h,000h	; b1c7  Uh.`......k.kk..
	defb 055h,055h,000h,000h,059h,059h,000h,000h,05bh,000h,05bh,000h,05ch,000h,05ch,000h	; b1d7  UU..YY..[.[.\.\.
	defb 05dh,000h,05dh,000h,05fh,05fh,05fh,05fh,068h,068h,068h,068h,069h,000h,069h,000h	; b1e7  ].].____hhhhi.i.
	defb 06ah,06ah,06ah,06ah,06ah,05bh,06bh,000h,06bh,06bh,06bh,000h,06ch,000h,06ch,06ch	; b1f7  jjjjj[k.kkk.l.ll
	defb 055h,055h,0e1h,060h,000h,05fh,05bh,05ch,05ch,05ch,05ch,0ffh,000h,0e8h,0c8h,040h	; b207  UU.`._[\\\\....@
	defb 041h,042h,043h,044h,045h,046h,047h,0e9h,023h,040h,041h,042h,043h,044h,045h,046h	; b217  ABCDEFG.#@ABCDEF
	defb 047h,024h,040h,041h,042h,043h,044h,045h,046h,047h,0ffh,000h,0c4h,0e2h,018h,01ah	; b227  G$@ABCDEFG......
	defb 01bh,01dh,01ah,01bh,01dh,01fh,01bh,01dh,01fh,020h,01dh,01fh,020h,021h,01fh,020h	; b237  ......... .. !. 
	defb 021h,022h,020h,021h,022h,023h,021h,022h,023h,024h,023h,024h,028h,04fh,04fh,037h	; b247  !" !"#!"#$#$(OO7
	defb 070h,028h,000h,000h,000h,000h,039h,000h,000h,000h,000h,000h,000h,000h,0e6h,084h	; b257  p(....9.........
	defb 07ch,07ch,07ch,0e6h,0c2h,055h,055h,000h,05bh,05bh,05bh,06ch,06ch,06bh,06bh,069h	; b267  |||..UU.[[[llkki
	defb 069h,05fh,05dh,060h,000h,000h,000h,000h,000h,059h,059h,0c4h,0e2h,050h,000h,000h	; b277  i_]`.....YY..P..
	defb 000h,0ffh,001h,0e8h,000h,000h,000h,000h,000h,000h,000h,000h,060h,060h,000h,000h	; b287  ............``..
	defb 000h,000h,0e1h,08ah,0ffh,001h,0e8h,0c2h,000h,000h,000h,05bh,05bh,05bh,05bh,000h	; b297  ...........[[[[.
	defb 05bh,055h,05bh,05ch,05bh,06ah,05bh,06bh,05bh,06ch,05bh,069h,05bh,068h,05bh,000h	; b2a7  [U[\[j[k[l[i[h[.
	defb 05bh,05fh,05bh,05dh,05bh,059h,000h,000h,000h,000h,05bh,060h,0ffh,000h,0c4h,0e4h	; b2b7  [_[][Y....[`....
	defb 000h,000h,000h,000h,000h,000h,000h,079h,01dh,01dh,01dh,079h,023h,023h,023h,079h	; b2c7  .......y...y###y
	defb 018h,018h,018h,079h,01fh,01fh,01fh,079h,028h,028h,01bh,079h,020h,020h,01bh,079h	; b2d7  ...y...y((.y  .y
	defb 021h,021h,021h,079h,01bh,01bh,01bh,079h,01ah,01ah,01ah,079h,079h,079h,01bh,079h	; b2e7  !!!y...y...yyy.y
	defb 0ffh,000h,0e8h,0c8h,018h,01ah,01bh,01dh,01fh,020h,021h,022h,023h,024h,028h,04fh	; b2f7  ......... !"#$(O
	defb 01ah,01dh,01fh,021h,02ah,021h,021h,022h,023h,024h,070h,070h,018h,01bh,01fh,021h	; b307  ...!*!!"#$pp...!
	defb 023h,024h,04fh,022h,0c1h,000h,000h,0e1h,087h,0ffh,001h,0c2h,0e7h,05dh,000h,05dh	; b317  #$O".........].]
	defb 05dh,05dh,055h,05dh,059h,05dh,05bh,05dh,05ch,05dh,05fh,05dh,068h,05dh,069h,05dh	; b327  ]]U]Y][]\]_]h]i]
	defb 06ah,05dh,06bh,05dh,06ch,05dh,07dh,05dh,07eh,05dh,05dh,0ffh,001h,0e8h,0c2h,07dh	; b337  j]k]l]}]~]]....}
	defb 000h,07dh,07dh,07dh,07ch,07ch,07ch,07dh,07dh,07dh,07dh,000h,000h,0c8h,071h,000h	; b347  .}}}|||}}}}...q.
	defb 000h,000h,000h,000h,000h,000h,0e1h,0c1h,02ah,0ffh,001h,0e8h,0c8h,055h,059h,05bh	; b357  ........*....UY[
	defb 05ch,05dh,05fh,060h,068h,06ch,06bh,06ah,069h,068h,055h,05fh,05dh,0c1h,0e1h,08ah	; b367  \]_`hlkjihU_]...
	defb 0e8h,000h,000h,0c1h,0e1h,088h,0ffh,001h,0e2h,0c9h,039h,000h,000h,000h,000h,000h	; b377  ..........9.....
	defb 000h,000h,000h,0e9h,0c2h,055h,05fh,0e4h,0c4h,07fh,000h,000h,000h,0e9h,0c2h,05bh	; b387  .....U_........[
	defb 05ch,0e2h,0c9h,06bh,000h,000h,000h,000h,000h,000h,000h,000h,0e9h,0c2h,06ch,06ah	; b397  \..k..........lj
	defb 0e2h,0c9h,02ah,000h,000h,000h,000h,000h,000h,000h,000h,0e9h,0c2h,059h,059h,0ffh	; b3a7  ..*..........YY.
	defb 000h,0e8h,018h,018h,04fh,020h,0e1h,000h,039h,0e8h,020h,020h,020h,020h,020h,0ffh	; b3b7  ....O ..9.     .
	defb 0ffh,0ffh	; b3c7

; ======================================================================
; CODIGO 0xb3c9..0xb47f  (182 bytes)
; ======================================================================



; ----------------------------------------------------------------------
; ===== SONIDO =====
; ----------------------------------------------------------------------
musica:		; Una vuelta del sonido, en cada interrupcion: cinco voces para tres canales
	ld hl,0f004h		;b3c9   ; el freno del sonido: bit 0, callar; bit 1, parado
	bit 0,(hl)		;b3cc   ; hay que callar
	res 0,(hl)		;b3ce   ; una sola vez
	jp nz,calla_psg		;b3d0
	bit 1,(hl)		;b3d3   ; parado: por la tecla STOP
	ret nz			;b3d5
	ld hl,0f000h		;b3d6   ; la cola de sonidos
	ld b,004h		;b3d9   ; los cuatro huecos de la cola
mira_cola:
	ld a,(hl)			;b3db
	and a			;b3dc
	jp z,siguiente_cola		;b3dd   ; vacio
	push bc			;b3e0
	push hl			;b3e1
	call empieza_sonido		;b3e2   ; empieza ese sonido
	pop hl			;b3e5
	pop bc			;b3e6
	ld (hl),000h		;b3e7   ; y deja el hueco libre
siguiente_cola:
	inc hl			;b3e9
	djnz mira_cola		;b3ea
	ld a,0b8h		;b3ec   ; los tres tonos si, ruido no
	ld (0f00ch),a		;b3ee   ; el mezclador
	sub a			;b3f1   ; los tres volumenes, a cero
	ld (0f00dh),a		;b3f2   ; el volumen del canal A
	ld (0f00eh),a		;b3f5   ; el volumen del canal B
	ld (0f00fh),a		;b3f8   ; el volumen del canal C
	ld ix,0f010h		;b3fb   ; la primera voz
	ld b,005h		;b3ff   ; cinco
una_voz:
	ld a,(ix+000h)		;b401   ; su altura
	ld d,a			;b404   ; los avisos de la voz
	and a			;b405
	jp z,siguiente_voz		;b406   ; parada
	exx			;b409   ; al otro juego de registros
	dec (ix+00dh)		;b40a   ; la velocidad horizontal
	jr nz,voz_sigue		;b40d   ; aun dura este paso
	ld a,(ix+006h)		;b40f   ; la fraccion de la columna
	ld (ix+00dh),a		;b412   ; la velocidad horizontal
	inc (ix+00ah)		;b415   ; la velocidad vertical, fraccion
	ld a,(ix+00ah)		;b418   ; la velocidad vertical, fraccion
	cp (ix+00bh)		;b41b   ; hasta que acabe la nota
	call z,lee_partitura		;b41e   ; la nota siguiente
voz_sigue:
	call mueve_volumen		;b421   ; el volumen
	call mueve_tono		;b424   ; el tono, con su adorno
voz_al_psg:
	call voz_a_registros		;b427   ; y a la copia de los registros
	exx			;b42a
	bit 1,d		;b42b   ; se esta apagando
	jp z,siguiente_voz		;b42d
	ld a,010h		;b430   ; un dieciseisavo de volumen por cuadro
	add a,(ix+001h)		;b432   ; su columna
	ld (ix+001h),a		;b435   ; su columna
	jr nc,siguiente_voz		;b438
	ld a,(ix+002h)		;b43a   ; su dibujo
	and a			;b43d
	jp z,siguiente_voz		;b43e
	dec (ix+002h)		;b441   ; su dibujo
siguiente_voz:
	ld de,00018h		;b444   ; 24 bytes por voz
	add ix,de		;b447
	dec b			;b449
	jp nz,una_voz		;b44a
	ld hl,0f005h		;b44d   ; los once registros
	sub a			;b450
manda_psg:
	ld e,(hl)			;b451
	call 00093h		;b452   ; BIOS WRTPSG - Writes data to PSG-register
	inc hl			;b455
	inc a			;b456
	cp 00bh		;b457   ; del 0 al 10
	jp nz,manda_psg		;b459
	ret			;b45c
lee_partitura:		; Notas (de 0 a 0x7F), duraciones (0xDF en adelante) y ordenes (0x80 a 0x8C)
	ld e,(ix+008h)		;b45d   ; lo que se le mueve
	ld d,(ix+009h)		;b460   ; el multiplicador de la velocidad
	dec de			;b463
byte_siguiente:
	inc de			;b464
	ld a,(de)			;b465
	bit 7,a		;b466   ; una nota
	jp z,una_nota		;b468
	cp 0dfh		;b46b
	jp nc,duracion		;b46d   ; una duracion: repite la nota
	inc de			;b470
	res 7,a		;b471   ; una orden
	ld hl,byte_siguiente		;b473   ; al volver, a por el byte siguiente
	push hl			;b476
	ld bc,0b47fh		;b477   ; las trece
	call dato_de_tabla		;b47a
	ld a,(de)			;b47d
	jp (hl)			;b47e   ; a ella

; ----------------------------------------------------------------------
; DATOS tabla_partitura: Las trece ordenes de la partitura
;   0xb47f..0xb499  (26 bytes)
DATA_tabla_partitura:
	defw 0b499h,0b4a0h,0b4aah,0b4b3h,0b4edh,0b4b7h,0b4bbh	; b47f
	defw 0b4d9h,0b68ah,0b4c6h,0b4d5h,0b4f1h,0b4fdh	; b48d

; ======================================================================
; CODIGO 0xb499..0xb70b  (626 bytes)
; ======================================================================


nota_saltar:		; 0x80: sigue en otra direccion
	ld l,a			;b499
	inc de			;b49a
	ld a,(de)			;b49b
	ld h,a			;b49c
	ex de,hl			;b49d
	dec de			;b49e
	ret			;b49f
nota_repetir:		; 0x81: resta uno a un contador y salta si no es cero
	call byte_de_la_voz		;b4a0
	inc de			;b4a3
	ld a,(de)			;b4a4
	dec (hl)			;b4a5   ; el contador
	jr nz,nota_saltar		;b4a6   ; a la direccion
	inc de			;b4a8   ; o la pasa de largo
	ret			;b4a9
nota_acabar_voz:		; 0x82: se calla la voz
	ld (ix+000h),000h		;b4aa   ; altura 0
	pop hl			;b4ae   ; no vuelve
	pop hl			;b4af
	jp voz_al_psg		;b4b0
nota_adorno:		; 0x83: el adorno del tono; nadie la usa
	ld (ix+004h),a		;b4b3   ; su tipo
	ret			;b4b6
nota_envolvente:		; 0x85: la forma del volumen; nadie la usa
	ld (ix+003h),a		;b4b7   ; su color
	ret			;b4ba
nota_transportar:		; 0x86: sube o baja las notas; un 0, a su altura
	and a			;b4bb
	jp z,pon_transporte		;b4bc
	add a,(ix+005h)		;b4bf   ; la fraccion de la altura
pon_transporte:
	ld (ix+005h),a		;b4c2   ; la fraccion de la altura
	ret			;b4c5
nota_poner:		; 0x89: un valor en un byte de la voz
	call byte_de_la_voz		;b4c6
	inc de			;b4c9
	ld a,(de)			;b4ca
	ld (hl),a			;b4cb
	ret			;b4cc
byte_de_la_voz:
	ld c,a			;b4cd
	ld b,000h		;b4ce
	push ix		;b4d0
	pop hl			;b4d2
	add hl,bc			;b4d3
	ret			;b4d4
nota_avisos:		; 0x8A: los avisos de la voz; nadie la usa
	ld (ix+000h),a		;b4d5   ; su altura
	ret			;b4d8
nota_volumen:		; 0x87: sube o baja el volumen; nadie la usa
	ld b,(ix+002h)		;b4d9   ; su dibujo
	bit 7,a		;b4dc   ; un numero negativo
	jr z,sube_volumen		;b4de
	add a,b			;b4e0
	jr c,pon_volumen		;b4e1   ; no baja de cero
	sub a			;b4e3
	jr pon_volumen		;b4e4
sube_volumen:
	add a,b			;b4e6
	cp 010h		;b4e7   ; ni pasa de quince
	jr c,pon_volumen		;b4e9
	ld a,00fh		;b4eb
pon_volumen:		; 0x84: el volumen; nadie la usa
	ld (ix+002h),a		;b4ed   ; su dibujo
	ret			;b4f0
nota_leer:		; 0x8B: a un byte de la voz, el de una direccion; nadie la usa
	call byte_de_la_voz		;b4f1
	inc de			;b4f4
	ld a,(de)			;b4f5
	ld c,a			;b4f6
	inc de			;b4f7
	ld a,(de)			;b4f8
	ld b,a			;b4f9
	ld a,(bc)			;b4fa
	ld (hl),a			;b4fb
	ret			;b4fc
nota_escribir:		; 0x8C: escribe en una direccion; nadie la usa
	ex de,hl			;b4fd
	inc hl			;b4fe
	ld e,(hl)			;b4ff
	inc hl			;b500
	ld d,(hl)			;b501
	ex de,hl			;b502
	ld (hl),a			;b503
	ret			;b504
una_nota:
	call nota_a_tono		;b505
	ld (ix+00fh),b		;b508   ; los cuadros por dibujo
	ld (ix+00eh),c		;b50b   ; los cuadros que le quedan al dibujo
	ld a,(de)			;b50e
	cp 0dfh		;b50f   ; detras de la nota, la duracion
	jp nc,duracion		;b511
	ld a,(ix+014h)		;b514   ; o la misma de antes
	jp empieza_nota		;b517
duracion:
	sub 0dfh		;b51a
	jr nz,duracion_de_tabla		;b51c   ; 0xDF: la duracion viene en el byte siguiente
	inc de			;b51e
	ld a,(de)			;b51f
	jp pasa_duracion		;b520
duracion_de_tabla:
	dec a			;b523   ; 0xE0 en adelante: de la tabla
	ld bc,0b76fh		;b524
	call dato_de_tabla_2		;b527
pasa_duracion:
	inc de			;b52a
empieza_nota:
	ld (ix+009h),d		;b52b   ; el multiplicador de la velocidad
	ld (ix+008h),e		;b52e   ; lo que se le mueve
	ld (ix+00bh),a		;b531   ; la velocidad vertical
	ld d,a			;b534
	ld (ix+014h),a		;b535   ; la lista de dibujos, byte alto
	ld a,(ix+006h)		;b538   ; el paso
	ld (ix+00dh),a		;b53b   ; la velocidad horizontal
	sub a			;b53e   ; desde cero
	ld (ix+00ah),a		;b53f   ; la velocidad vertical, fraccion
	ld (ix+012h),a		;b542   ; el tipo que suelta
	ld (ix+013h),a		;b545   ; la lista de dibujos, byte bajo
	exx			;b548
	ld d,(ix+000h)		;b549   ; su altura
	exx			;b54c
	ret			;b54d
nota_a_tono:
	inc de			;b54e
	and a			;b54f
	ld bc,00000h		;b550   ; la nota 0 es un silencio
	ret z			;b553
	add a,(ix+005h)		;b554   ; mas lo transportado
	dec a			;b557
	ld bc,0f0e8h		;b558   ; las notas, calculadas al arrancar (0xB642)
	call dato_de_tabla		;b55b
	ld c,l			;b55e
	ld b,h			;b55f
	ret			;b560
mueve_volumen:
	ld a,(ix+003h)		;b561   ; su color
	ld e,a			;b564   ; sin el bit 7
	and 07fh		;b565
	jp z,volumen_fijo		;b567   ; volumen fijo
	add a,a			;b56a
	ld hl,0b796h		;b56b   ; las formas
	ld c,a			;b56e
	ld b,000h		;b56f
	add hl,bc			;b571
	ld c,(hl)			;b572
	inc hl			;b573
	ld b,(hl)			;b574
	ld d,(ix+012h)		;b575   ; el tipo que suelta
	call paso_de_forma		;b578
	inc d			;b57b
	ld (ix+012h),d		;b57c   ; el tipo que suelta
	cpl			;b57f   ; lo que le quita al volumen
	add a,010h		;b580
	ld b,a			;b582
	ld a,(ix+002h)		;b583   ; su dibujo
	sub b			;b586   ; y si no llega
	jr nc,guarda_volumen		;b587
	sub a			;b589   ; cero
guarda_volumen:
	ld (ix+015h),a		;b58a   ; la altura a la que tira
	ret			;b58d
volumen_fijo:
	ld a,(ix+002h)		;b58e   ; su dibujo
	jp guarda_volumen		;b591
paso_de_forma:		; Un paso de la lista: 0x80, se queda en el ultimo; 0x82, vuelve a empezar
	ld l,d			;b594
	ld h,000h		;b595
	add hl,bc			;b597
	ld a,(hl)			;b598
	bit 7,a		;b599
	ret z			;b59b
	cp 080h		;b59c
	jp nz,mira_vuelta		;b59e
	dec d			;b5a1
	dec hl			;b5a2
	ld a,(hl)			;b5a3
	ret			;b5a4
mira_vuelta:
	cp 082h		;b5a5
	ret nz			;b5a7
	ld d,000h		;b5a8
	ld a,(bc)			;b5aa
	ret			;b5ab
mueve_tono:
	ld a,(ix+00eh)		;b5ac   ; los cuadros que le quedan al dibujo
	ld (ix+010h),a		;b5af   ; el paso de la animacion
	ld a,(ix+00fh)		;b5b2   ; los cuadros por dibujo
	ld (ix+011h),a		;b5b5   ; los pasos de la animacion
	ld a,(ix+004h)		;b5b8   ; su tipo
	ld e,a			;b5bb
	and 07fh		;b5bc   ; sin el bit 7
	ret z			;b5be   ; sin adorno
	add a,a			;b5bf
	ld hl,0b78ch		;b5c0   ; los adornos
	ld c,a			;b5c3
	ld b,000h		;b5c4
	add hl,bc			;b5c6
	ld c,(hl)			;b5c7
	inc hl			;b5c8
	ld b,(hl)			;b5c9
	ld d,(ix+013h)		;b5ca   ; la lista de dibujos, byte bajo
	call paso_de_forma		;b5cd
	inc d			;b5d0
	ld (ix+013h),d		;b5d1   ; la lista de dibujos, byte bajo
	bit 7,e		;b5d4   ; el bit 7, al reves
	jp z,suma_adorno		;b5d6
	cpl			;b5d9
	inc a			;b5da
suma_adorno:
	cp 080h		;b5db
	ld b,000h		;b5dd
	ld c,a			;b5df
	jp c,aplica_adorno		;b5e0
	dec b			;b5e3
aplica_adorno:
	ld l,(ix+010h)		;b5e4   ; el paso de la animacion
	ld h,(ix+011h)		;b5e7   ; los pasos de la animacion
	ld a,l			;b5ea
	or h			;b5eb   ; silencio
	ret z			;b5ec
	and a			;b5ed
	sbc hl,bc		;b5ee
	ld (ix+010h),l		;b5f0   ; el paso de la animacion
	ld (ix+011h),h		;b5f3   ; los pasos de la animacion
	ret			;b5f6
voz_a_registros:
	ld a,(ix+000h)		;b5f7   ; su altura
	ld b,a			;b5fa
	bit 5,b		;b5fb   ; si la voz usa la envolvente del PSG... ninguna lo hace
	jp z,mira_canal		;b5fd
	ld a,0b8h		;b600   ; el mezclador de siempre
	ld (0f00ch),a		;b602   ; el mezclador
	sub a			;b605   ; y los tres volumenes, a cero
	ld (0f00dh),a		;b606   ; el volumen del canal A
	ld (0f00eh),a		;b609   ; el volumen del canal B
	ld (0f00fh),a		;b60c   ; el volumen del canal C
mira_canal:
	ld a,b			;b60f
	and 001h		;b610   ; no suena
	ret z			;b612
	ld e,(ix+010h)		;b613   ; el paso de la animacion
	ld d,(ix+011h)		;b616   ; el tono
	ld a,e			;b619
	or d			;b61a
	jr nz,que_canal		;b61b   ; silencio
	ld (ix+015h),a		;b61d   ; la altura a la que tira
que_canal:
	ld c,(ix+007h)		;b620   ; canal A, B o C
	ld b,000h		;b623
	ld hl,0f00dh		;b625   ; el volumen del canal A
	add hl,bc			;b628
	ld a,(ix+015h)		;b629   ; su volumen
	ld (hl),a			;b62c
	sla c		;b62d   ; dos registros de tono por canal
	ld hl,0f005h		;b62f   ; la copia de los registros del PSG
	add hl,bc			;b632
	ld (hl),e			;b633
	inc hl			;b634
	ld (hl),d			;b635
	ret			;b636
vacia_cola:
	ld hl,0f000h		;b637   ; la cola de sonidos
	ld b,004h		;b63a   ; cuatro huecos
vacia_hueco:
	ld (hl),000h		;b63c
	inc hl			;b63e
	djnz vacia_hueco		;b63f
	ret			;b641
prepara_sonido:		; Calcula las notas: doce de la tabla y nueve octavas a mitades
	ld de,0f0e8h		;b642   ; las notas, octava a octava
	ld b,000h		;b645   ; doce notas
una_nota_tabla:
	push bc			;b647
	push de			;b648
	ld a,b			;b649
	ld bc,0b70bh		;b64a   ; la mas grave
	call dato_de_tabla		;b64d
	ex de,hl			;b650
	ld a,00ah		;b651   ; diez octavas
una_octava:
	ld (hl),e			;b653
	inc hl			;b654
	ld (hl),d			;b655
	ld bc,00017h		;b656   ; 24 bytes mas alla, la octava siguiente
	add hl,bc			;b659
	srl d		;b65a   ; la mitad
	rr e		;b65c
	dec a			;b65e
	jr nz,una_octava		;b65f
	pop de			;b661
	pop bc			;b662
	inc de			;b663
	inc de			;b664
	inc b			;b665
	ld a,b			;b666
	cp 00ch		;b667
	jr nz,una_nota_tabla		;b669
	sub a			;b66b   ; sin frenos
	ld (0f004h),a		;b66c   ; el freno del sonido: bit 0, callar; bit 1, parado
silencio:		; Vacia la cola, para las cinco voces y calla el PSG
	call vacia_cola		;b66f
	ld ix,0f010h		;b672   ; la primera voz
	ld de,00018h		;b676
	ld b,005h		;b679   ; cinco
	sub a			;b67b
para_voz:
	ld (ix+000h),a		;b67c   ; su altura
	add ix,de		;b67f
	djnz para_voz		;b681
calla_psg:
	ld a,007h		;b683   ; registro 7, el mezclador
	ld e,0bfh		;b685   ; nada suena
	jp 00093h		;b687   ; BIOS WRTPSG - Writes data to PSG-register
pide_sonido:		; A: 1 a 22, un sonido; 0, todo a cero; 0xF0 en adelante, una orden. Es tambien la orden 0x88 de la partitura: asi la entrada pide la musica 4 al acabar
	push bc			;b68a
	push hl			;b68b
	and a			;b68c
	jr z,sonido_a_cero		;b68d   ; a cero
	cp 0f0h		;b68f   ; las ordenes
	jr nc,orden_de_sonido		;b691
	ld b,004h		;b693   ; cuatro huecos en la cola
	ld c,a			;b695
	ld hl,0f000h		;b696   ; la cola de sonidos
busca_hueco_cola:
	ld a,(hl)			;b699
	and a			;b69a
	jr nz,hueco_ocupado		;b69b   ; libre
	ld (hl),c			;b69d
	jr sonido_pedido		;b69e
hueco_ocupado:
	inc hl			;b6a0
	djnz busca_hueco_cola		;b6a1
sonido_pedido:
	pop hl			;b6a3
	pop bc			;b6a4
	ret			;b6a5
sonido_a_cero:
	call prepara_sonido		;b6a6
	jr sonido_pedido		;b6a9
orden_de_sonido:
	ld hl,sonido_pedido		;b6ab   ; adonde volver
	push hl			;b6ae
	ld bc,0b723h		;b6af   ; las seis ordenes
	sub 0f0h		;b6b2
	call dato_de_tabla		;b6b4
	jp (hl)			;b6b7   ; a ella
empieza_sonido:
	ld d,a			;b6b8
	and a			;b6b9
	ret z			;b6ba   ; el 0 no es ninguno
	ld bc,0b741h		;b6bb   ; un sonido, dos bytes
	call dato_de_tabla		;b6be
	ld b,(hl)			;b6c1   ; cuantas voces
	inc hl			;b6c2
empieza_voz:
	ld a,(hl)			;b6c3   ; que voz
	inc hl			;b6c4
	push hl			;b6c5
	ld d,a			;b6c6   ; por 24
	add a,a			;b6c7
	add a,d			;b6c8
	add a,a			;b6c9
	add a,a			;b6ca
	add a,a			;b6cb
	ld e,a			;b6cc
	ld d,000h		;b6cd
	ld hl,0f010h		;b6cf   ; las cinco voces
	add hl,de			;b6d2
	push hl			;b6d3
	pop ix		;b6d4
	ex de,hl			;b6d6
	pop hl			;b6d7
	ld a,(hl)			;b6d8
	and a			;b6d9   ; un 0: solo parar esa voz
	jr z,para_esa_voz		;b6da
	ld a,(de)			;b6dc
	bit 6,a		;b6dd   ; una voz con el bit 6 no se deja quitar el sitio...
	ret nz			;b6df   ; ...ni sigue con las demas
	ld c,00ah		;b6e0   ; diez bytes
copia_voz:
	ld a,(hl)			;b6e2
	inc hl			;b6e3
	ld (de),a			;b6e4
	inc de			;b6e5
	dec c			;b6e6
	jp nz,copia_voz		;b6e7
	sub a			;b6ea
	ld (ix+00ah),a		;b6eb   ; el paso
	inc a			;b6ee   ; y que empiece en la proxima vuelta
	ld (ix+00dh),a		;b6ef   ; la velocidad horizontal
	ld (ix+00bh),a		;b6f2   ; la velocidad vertical
	ld (ix+014h),006h		;b6f5   ; la lista de dibujos, byte alto
	jp siguiente_voz_sonido		;b6f9
para_esa_voz:
	ld (de),a			;b6fc
	inc hl			;b6fd
siguiente_voz_sonido:
	djnz empieza_voz		;b6fe
	ret			;b700
dato_de_tabla:		; HL, la palabra A de la tabla BC
	add a,a			;b701
dato_de_tabla_2:
	ld h,000h		;b702
	ld l,a			;b704
	add hl,bc			;b705
	ld a,(hl)			;b706
	inc hl			;b707
	ld h,(hl)			;b708
	ld l,a			;b709
	ret			;b70a

; ----------------------------------------------------------------------
; DATOS tabla_notas: Las doce notas mas graves, en periodos del PSG
;   0xb70b..0xb723  (24 bytes)
DATA_tabla_notas:
	defw 00ffch,00f1ch,00e40h,00d74h,00cb4h,00bfch,00b50h,00aach,00a14h,00984h,008fch,00878h	; b70b

; ----------------------------------------------------------------------
; DATOS tabla_ordenes_sonido: 0xF0, silencio; 0xF1, vaciar la cola; 0xF2,
;   parar; 0xF3, seguir; 0xF4, callar el PSG; 0xF5, apagarse poco a poco
;   0xb723..0xb72f  (12 bytes)
DATA_tabla_ordenes_sonido:
	defw 0b66fh,0b637h,0b72fh,0b735h,0b683h,0b738h	; b723

; ======================================================================
; CODIGO 0xb72f..0xb743  (20 bytes)
; ======================================================================


orden_parar:		; 0xF2, la tecla STOP: calla una vez y no sigue
	ld a,003h		;b72f
pon_freno:
	ld (0f004h),a		;b731   ; el freno del sonido: bit 0, callar; bit 1, parado
	ret			;b734
orden_seguir:		; 0xF3
	sub a			;b735
	jr pon_freno		;b736
orden_apagar:		; 0xF5: las dos primeras voces, un poco menos en cada cuadro
	ld hl,0f010h		;b738   ; la primera voz
	set 1,(hl)		;b73b
	ld hl,0f028h		;b73d   ; la segunda voz
	set 1,(hl)		;b740
	ret			;b742

; ----------------------------------------------------------------------
; DATOS tabla_sonidos: Los 22 sonidos. El 0 no existe: caeria dos bytes antes,
;   en el codigo
;   0xb743..0xb76f  (44 bytes)
DATA_tabla_sonidos:
	defw 0b7a8h,0b80eh,0b878h,0b8a7h,0b9ebh,0baafh,0bb4eh,0bbadh	; b743
	defw 0bbcfh,0bc04h,0bc13h,0bc2bh,0bc43h,0bc5bh,0bc6ah,0bc7ah	; b753
	defw 0bc92h,0bca3h,0bcbdh,0bd82h,0bdb1h,0bdd0h	; b763

; ----------------------------------------------------------------------
; DATOS duraciones: Las dieciseis duraciones, de 0xE0 a 0xEF
;   0xb76f..0xb77f  (16 bytes)
DATA_duraciones:
	defb 001h,002h,003h,004h,006h,008h,00ch,010h,018h,020h,030h,040h,014h,080h,0c0h,000h	; b76f  ......... 0@....

; ----------------------------------------------------------------------
; DATOS forma_suelta: Una direccion (la de detras) y trece valores que acaban
;   como las listas de abajo; no los lee nadie
;   0xb77f..0xb78e  (15 bytes)
DATA_forma_suelta:
	defw 0b781h	; b77f
	defb 01dh,01bh,010h,013h,01fh,01bh,01fh,00ch,01dh,01fh,01eh,01dh,082h	; b781  .............

; ----------------------------------------------------------------------
; DATOS tabla_adornos: Los dos adornos del tono
;   0xb78e..0xb792  (4 bytes)
DATA_tabla_adornos:
	defw 0b792h,0b795h	; b78e  -> DATA_adornos 0xb795

; ----------------------------------------------------------------------
; DATOS adornos: Sus listas: 0x82, vuelve a empezar
;   0xb792..0xb798  (6 bytes)
DATA_adornos:
	defb 000h,001h,082h	; b792
	defb 000h,006h,082h	; b795

; ----------------------------------------------------------------------
; DATOS tabla_formas: Las dos formas del volumen
;   0xb798..0xb79c  (4 bytes)
DATA_tabla_formas:
	defw 0b79ch,0b7a3h	; b798  -> DATA_formas 0xb7a3

; ----------------------------------------------------------------------
; DATOS formas: Sus listas, lo que queda del volumen; 0x80, se queda en el
;   ultimo
;   0xb79c..0xb7a8  (12 bytes)
DATA_formas:
	defb 000h,00eh,00dh,00ch,00bh,00ah,080h	; b79c
	defb 00fh,00dh,00bh,009h,080h	; b7a3

; ----------------------------------------------------------------------
; DATOS partituras: Los 22 sonidos: cuantas voces y, de cada una, a cual va,
;   avisos, paso, volumen, forma, adorno, transporte, duracion, canal y
;   partitura
;   0xb7a8..0xbe10  (1640 bytes)
DATA_partituras:
	defb 003h,002h,041h,000h,00fh,001h,000h,0f8h,002h,000h,0cah,0b7h,003h,041h,000h,00fh	; b7a8  ..A..........A..
	defb 001h,000h,0f8h,002h,001h,0deh,0b7h,004h,041h,000h,00fh,001h,000h,0f8h,002h,002h	; b7b8  ........A.......
	defb 0ech,0b7h,035h,0e5h,035h,03ah,0e3h,035h,0e5h,03ch,038h,035h,030h,0e3h,025h,027h	; b7c8  ..5.5:.5.<850.%'
	defb 031h,0e9h,030h,088h,004h,082h,031h,0e5h,0e5h,0e3h,0e5h,033h,033h,031h,000h,000h	; b7d8  1.0...1....331..
	defb 0e3h,029h,0ebh,082h,02eh,0e3h,029h,02eh,029h,02eh,029h,02eh,029h,02ch,027h,02ch	; b7e8  .)....).).).),',
	defb 027h,02ch,027h,02ch,027h,029h,027h,029h,027h,029h,027h,029h,027h,029h,027h,029h	; b7f8  ',',')')')')')')
	defb 027h,029h,027h,029h,027h,082h,003h,002h,001h,000h,00fh,001h,000h,000h,002h,000h	; b808  ')')'...........
	defb 030h,0b8h,003h,001h,000h,00fh,001h,000h,000h,002h,001h,046h,0b8h,004h,001h,000h	; b818  0..........F....
	defb 00fh,001h,000h,000h,002h,002h,058h,0b8h,035h,0e6h,038h,03ah,0e5h,0e6h,038h,035h	; b828  ......X.5.8:..85
	defb 0e5h,035h,0e6h,038h,03ch,0e5h,0e6h,038h,035h,0e5h,036h,0ebh,035h,082h,031h,0e6h	; b838  .5.8<..85.6.5.1.
	defb 0e6h,0e5h,0e6h,0e6h,0e5h,033h,0e6h,0e6h,0e5h,0e6h,0e6h,0e5h,033h,0ebh,031h,082h	; b848  .....3......3.1.
	defb 025h,0e5h,025h,025h,025h,025h,025h,025h,025h,027h,027h,027h,027h,027h,027h,027h	; b858  %.%%%%%%%'''''''
	defb 027h,027h,024h,027h,029h,02ah,029h,027h,025h,025h,024h,025h,024h,025h,0e9h,082h	; b868  ''$')*)'%%$%$%..
	defb 003h,002h,041h,000h,00fh,001h,000h,0f8h,002h,000h,09ah,0b8h,003h,041h,000h,00fh	; b878  ..A..........A..
	defb 001h,000h,0f8h,002h,001h,09dh,0b8h,004h,041h,000h,00fh,001h,000h,0f8h,002h,002h	; b888  ........A.......
	defb 0a2h,0b8h,080h,0cah,0b7h,0e0h,000h,080h,0cah,0b7h,0e1h,000h,080h,0cah,0b7h,002h	; b898  ................
	defb 000h,001h,000h,00fh,001h,000h,0f8h,002h,000h,0beh,0b8h,001h,001h,000h,00eh,001h	; b8a8  ................
	defb 000h,0f8h,002h,001h,032h,0b9h,089h,016h,001h,089h,017h,001h,000h,0e3h,035h,035h	; b8b8  ....2.........55
	defb 035h,03ah,035h,0e5h,038h,0e3h,000h,038h,000h,033h,033h,0e5h,038h,000h,0e3h,035h	; b8c8  5:5.8..8.33.8..5
	defb 035h,035h,03ah,035h,0e5h,03ch,0e3h,000h,03ch,000h,038h,038h,0e5h,03ch,000h,0e3h	; b8d8  55:5.<..<.88.<..
	defb 03dh,03dh,03dh,03dh,03ah,03ah,03dh,000h,03fh,000h,038h,038h,0e5h,03ch,000h,0e3h	; b8e8  ====::=.?.88.<..
	defb 03dh,03dh,03dh,03dh,03dh,03ah,03dh,081h,017h,028h,0b9h,081h,016h,014h,0b9h,03fh	; b8f8  =====:=..(.....?
	defb 03fh,038h,038h,038h,0e5h,03ch,089h,017h,001h,080h,0c4h,0b8h,03fh,0e5h,03dh,03ch	; b908  ?888.<......?.=<
	defb 03fh,041h,0e9h,03fh,042h,041h,041h,03fh,044h,041h,089h,016h,001h,080h,0c4h,0b8h	; b918  ?A.?BAA?DA......
	defb 03fh,0e5h,03dh,03ch,03fh,03dh,0ebh,080h,0beh,0b8h,089h,016h,001h,089h,017h,001h	; b928  ?.=<?=..........
	defb 029h,0e3h,02eh,029h,02eh,029h,02eh,029h,02eh,027h,02ch,027h,02ch,027h,02ch,027h	; b938  )..).).).',',','
	defb 02ch,029h,02eh,029h,02eh,029h,02eh,029h,02eh,02ch,030h,02ch,030h,02ch,030h,02ch	; b948  ,).).).).,0,0,0,
	defb 030h,02eh,031h,02eh,031h,02eh,031h,02eh,031h,02ch,030h,02ch,030h,02ch,030h,02ch	; b958  0.1.1.1.1,0,0,0,
	defb 030h,02eh,031h,02eh,031h,02eh,031h,02eh,031h,081h,017h,0d0h,0b9h,081h,016h,087h	; b968  0.1.1.1.1.......
	defb 0b9h,033h,02ch,033h,02ch,030h,02ch,029h,027h,089h,017h,001h,080h,038h,0b9h,033h	; b978  .3,3,0,)'....8.3
	defb 0e5h,035h,036h,038h,000h,0e3h,038h,038h,038h,038h,038h,033h,038h,000h,036h,000h	; b988  .568..8888838.6.
	defb 033h,033h,0e5h,036h,000h,0e3h,039h,039h,039h,039h,039h,034h,039h,000h,03ah,000h	; b998  33.6..9999949.:.
	defb 038h,036h,0e5h,033h,000h,0e3h,03ah,03ah,03ah,03ah,03ah,033h,03ah,000h,03bh,03bh	; b9a8  86.3..:::::3:.;;
	defb 03bh,03bh,03bh,038h,03bh,000h,03ch,03ch,03ch,03ch,03ch,038h,03ch,03dh,03ch,03ah	; b9b8  ;;;8;.<<<<<8<=<:
	defb 038h,036h,035h,033h,031h,080h,038h,0b9h,033h,02ch,033h,02ch,033h,02ch,033h,02ch	; b9c8  86531.8.3,3,3,3,
	defb 031h,02ch,031h,02ch,031h,02ch,031h,02ch,031h,02ch,031h,02ch,031h,02ch,031h,02ch	; b9d8  1,1,1,1,1,1,1,1,
	defb 080h,032h,0b9h,002h,000h,001h,000h,00fh,001h,000h,0fch,002h,000h,002h,0bah,001h	; b9e8  .2..............
	defb 001h,000h,00eh,001h,000h,0fch,002h,001h,059h,0bah,089h,016h,001h,035h,0e6h,03ah	; b9f8  ........Y....5.:
	defb 035h,0e5h,038h,0e6h,033h,0ech,035h,0e6h,03ah,0e5h,035h,0e3h,03ah,0e5h,03ch,0e6h	; ba08  5.8.3.5.:.5.:.<.
	defb 038h,0ech,035h,0e6h,03ah,035h,0e5h,038h,0e6h,033h,0ech,035h,0e9h,081h,016h,02fh	; ba18  8.5.:5.8.3.5.../
	defb 0bah,033h,0e7h,030h,080h,005h,0bah,035h,0e9h,036h,0e6h,0e5h,033h,0e3h,036h,0e5h	; ba28  .3.0...5.6..3.6.
	defb 035h,0e6h,031h,0ech,036h,0e6h,0e5h,033h,0e3h,036h,0e5h,038h,0e6h,035h,0ech,036h	; ba38  5.1.6..3.6.8.5.6
	defb 0e6h,0e5h,033h,0e3h,036h,0e5h,035h,0e6h,031h,0ech,031h,0e9h,032h,0e9h,080h,002h	; ba48  ..3.6.5.1.1.2...
	defb 0bah,089h,016h,001h,029h,0e3h,029h,029h,029h,029h,029h,029h,029h,027h,0e6h,024h	; ba58  ....).)))))))'.$
	defb 0ech,029h,0e3h,029h,029h,02ah,02ah,02ah,02ah,02ah,02ch,0e6h,02ah,0ech,029h,0e3h	; ba68  .).))*****,.*.).
	defb 029h,029h,029h,029h,029h,029h,029h,027h,0e6h,024h,0ech,029h,0e3h,027h,025h,024h	; ba78  )))))))'.$.).'%$
	defb 027h,025h,024h,022h,081h,016h,09bh,0bah,025h,024h,022h,020h,024h,022h,020h,01eh	; ba88  '%$"....%$" $" .
	defb 080h,05ch,0bah,029h,027h,025h,024h,027h,025h,024h,022h,02eh,0e9h,02ch,02eh,030h	; ba98  .\.)'%$'%$"..,.0
	defb 02eh,02ch,029h,029h,080h,059h,0bah,002h,000h,001h,000h,00fh,001h,000h,000h,002h	; baa8  .,)).Y..........
	defb 000h,0c6h,0bah,001h,001h,000h,00fh,001h,000h,000h,002h,001h,01bh,0bbh,089h,016h	; bab8  ................
	defb 002h,03ah,0e5h,038h,036h,03ah,0e3h,038h,0e5h,036h,036h,0e3h,03ah,0e5h,036h,038h	; bac8  .:.86:.8.66.:.68
	defb 036h,035h,038h,0e3h,036h,0e5h,035h,035h,0e3h,033h,0e5h,031h,081h,016h,0c9h,0bah	; bad8  658.6.55.3.1....
	defb 033h,031h,033h,0e3h,036h,0e5h,035h,033h,035h,033h,0e3h,031h,02eh,033h,0e5h,031h	; bae8  313.6.5353.1.3.1
	defb 033h,0e3h,036h,0e5h,038h,036h,035h,0e3h,036h,035h,033h,031h,033h,0e5h,031h,033h	; baf8  3.6.865.65313.13
	defb 0e3h,036h,0e5h,038h,035h,033h,0e3h,035h,033h,031h,02eh,031h,0e7h,033h,035h,000h	; bb08  .6.853.531.1.35.
	defb 080h,0c6h,0bah,089h,016h,002h,02ch,0e5h,02ch,02ch,02ch,02ch,02ch,02ch,02ch,02ah	; bb18  ......,.,,,,,,,*
	defb 02ah,02ah,02ah,02ah,02ah,02ah,02ah,02ch,02ch,02ch,02ch,02ch,02ch,02ch,02ch,02ah	; bb28  *******,,,,,,,,*
	defb 02ah,02ah,02ah,029h,029h,029h,029h,027h,0e9h,029h,027h,02ah,027h,02ch,029h,0e7h	; bb38  ***))))'.)'*',).
	defb 027h,025h,022h,080h,01bh,0bbh,002h,000h,001h,000h,00fh,001h,000h,000h,003h,000h	; bb48  '%".............
	defb 065h,0bbh,001h,001h,000h,00fh,001h,000h,000h,003h,001h,089h,0bbh,025h,0e3h,026h	; bb58  e............%.&
	defb 025h,026h,025h,026h,025h,026h,025h,026h,025h,026h,025h,026h,025h,026h,027h,028h	; bb68  %&%&%&%&%&%&%&'(
	defb 027h,028h,027h,028h,027h,028h,027h,028h,027h,028h,027h,028h,027h,028h,080h,065h	; bb78  '('('('('('('(.e
	defb 0bbh,022h,0e3h,022h,022h,022h,022h,022h,022h,022h,020h,020h,020h,020h,020h,020h	; bb88  ."."""""""      
	defb 020h,020h,024h,024h,024h,024h,024h,024h,024h,024h,022h,022h,022h,022h,022h,022h	; bb98    $$$$$$$$""""""
	defb 022h,022h,080h,089h,0bbh,001h,004h,001h,000h,00fh,000h,000h,000h,001h,002h,0b9h	; bba8  ""..............
	defb 0bbh,0e0h,089h,016h,005h,031h,086h,001h,081h,016h,0bdh,0bbh,089h,016h,00eh,031h	; bbb8  .....1.........1
	defb 086h,0feh,081h,016h,0c7h,0bbh,082h,002h,003h,041h,000h,00fh,001h,000h,000h,003h	; bbc8  .........A......
	defb 000h,0e6h,0bbh,004h,041h,000h,00fh,001h,000h,000h,003h,001h,0f5h,0bbh,031h,0e4h	; bbd8  ....A.........1.
	defb 031h,0e1h,031h,031h,038h,038h,038h,03bh,03bh,036h,038h,0e4h,082h,02eh,0e4h,02eh	; bbe8  1.11888;;68.....
	defb 0e1h,02eh,02eh,02ch,02ch,02ch,02ah,02ah,031h,030h,0e4h,082h,001h,003h,001h,000h	; bbf8  ...,,,**10......
	defb 00fh,001h,000h,000h,001h,002h,010h,0bch,04ch,0e2h,082h,001h,003h,001h,000h,00fh	; bc08  ........L.......
	defb 000h,000h,000h,001h,001h,01fh,0bch,089h,016h,00ah,035h,0e0h,086h,0feh,081h,016h	; bc18  ..........5.....
	defb 022h,0bch,082h,001h,002h,001h,000h,00fh,000h,000h,000h,001h,002h,037h,0bch,089h	; bc28  "............7..
	defb 016h,004h,049h,0e0h,086h,0ffh,081h,016h,03ah,0bch,082h,001h,002h,001h,000h,00fh	; bc38  ..I.....:.......
	defb 000h,000h,000h,001h,002h,04fh,0bch,089h,016h,004h,049h,0e0h,086h,002h,081h,016h	; bc48  .....O....I.....
	defb 052h,0bch,082h,001h,002h,001h,000h,00fh,001h,001h,000h,001h,002h,067h,0bch,049h	; bc58  R............g.I
	defb 0e7h,082h,001h,002h,001h,000h,00fh,000h,000h,000h,001h,002h,076h,0bch,019h,0e3h	; bc68  ............v...
	defb 01dh,082h,001h,002h,001h,000h,00fh,000h,000h,000h,001h,002h,086h,0bch,089h,016h	; bc78  ................
	defb 007h,03dh,0e1h,086h,0fch,081h,016h,089h,0bch,082h,001h,002h,001h,000h,00fh,000h	; bc88  .=..............
	defb 000h,000h,001h,002h,09eh,0bch,025h,0e0h,031h,03dh,082h,001h,002h,001h,000h,00fh	; bc98  ......%.1=......
	defb 000h,000h,000h,001h,002h,0afh,0bch,019h,0e0h,089h,016h,006h,025h,02ch,086h,002h	; bca8  ............%,..
	defb 081h,016h,0b4h,0bch,082h,003h,002h,041h,000h,00fh,001h,000h,0fch,003h,000h,0dfh	; bcb8  .......A........
	defb 0bch,003h,041h,000h,00ch,001h,000h,0fch,003h,001h,03ah,0bdh,004h,041h,000h,00ch	; bcc8  ..A.......:..A..
	defb 001h,000h,0fch,003h,002h,05eh,0bdh,038h,0e1h,0e1h,0e1h,0e1h,0e5h,03ah,0e3h,038h	; bcd8  .....^.8.....:.8
	defb 036h,038h,038h,0e1h,0e1h,0e1h,0e1h,0e5h,03ah,0e3h,038h,036h,038h,036h,0e1h,0e1h	; bce8  688.....:.8686..
	defb 0e1h,0e1h,0e5h,038h,0e3h,036h,035h,036h,036h,0e1h,0e1h,0e1h,0e1h,0e5h,03ah,0e3h	; bcf8  ...8.6566.....:.
	defb 038h,036h,035h,038h,0e1h,0e1h,0e1h,0e1h,0e5h,03ah,0e3h,038h,036h,038h,03bh,0e1h	; bd08  8658.....:.868;.
	defb 0e1h,0e1h,0e1h,0e5h,03ah,0e3h,038h,036h,035h,036h,0e1h,0e1h,0e1h,0e1h,0e5h,038h	; bd18  ....:.8656.....8
	defb 0e3h,036h,035h,036h,036h,0e1h,0e3h,0e1h,035h,0e3h,033h,035h,031h,000h,000h,080h	; bd28  .6566...5.351...
	defb 0dfh,0bch,031h,0e5h,031h,031h,031h,031h,031h,031h,031h,030h,030h,030h,030h,02eh	; bd38  ..1.11111110000.
	defb 02eh,030h,030h,031h,031h,031h,031h,032h,032h,032h,032h,030h,030h,030h,030h,02eh	; bd48  .00111122220000.
	defb 02eh,02ch,02ch,080h,03ah,0bdh,02ch,0e5h,02ch,02ch,02ch,02ch,02ch,02ch,02ch,02ah	; bd58  .,,.:.,.,,,,,,,*
	defb 02ah,02ah,02ah,029h,029h,029h,029h,02ch,02ch,02ch,02ch,02dh,02dh,02dh,02dh,02ch	; bd68  ***)))),,,,----,
	defb 02ch,02ch,02ch,02ah,02ah,029h,029h,080h,05eh,0bdh,002h,002h,041h,000h,00fh,001h	; bd78  ,,,**)).^...A...
	defb 000h,000h,004h,000h,099h,0bdh,003h,041h,000h,00ch,001h,000h,000h,004h,001h,0a5h	; bd88  .......A........
	defb 0bdh,033h,0e3h,033h,031h,034h,034h,033h,031h,000h,080h,099h,0bdh,02fh,0e3h,02fh	; bd98  .3.314431...././
	defb 02fh,02ch,02ch,02ch,02bh,028h,080h,0a5h,0bdh,002h,004h,041h,000h,00fh,001h,000h	; bda8  /,,,+(.....A....
	defb 000h,002h,000h,0c8h,0bdh,003h,041h,000h,00fh,001h,000h,000h,002h,001h,0cch,0bdh	; bdb8  ......A.........
	defb 036h,038h,0e7h,082h,031h,030h,0e7h,082h,002h,003h,041h,000h,00fh,001h,000h,000h	; bdc8  68..10....A.....
	defb 002h,000h,0e7h,0bdh,004h,041h,000h,00fh,001h,000h,000h,002h,001h,0f2h,0bdh,038h	; bdd8  .....A.........8
	defb 0e5h,0e3h,03ch,03ah,038h,03ch,041h,03fh,0e7h,082h,035h,0e5h,0e3h,035h,036h,036h	; bde8  ..<:8<A?..5..566
	defb 038h,038h,03ch,0e7h,082h,0ffh,0ffh,041h,03fh,0e7h,082h,035h,0e5h,0e3h,035h,036h	; bdf8  88<....A?..5..56
	defb 036h,038h,038h,03ch,0e7h,082h,0ffh,0ffh	; be08  688<....

; ----------------------------------------------------------------------
; DATOS resto_de_zanac: Restos de otro programa: son, byte a byte, los que
;   lleva Zanac (Pony Canyon, 1986) en estas mismas direcciones. Aqui no los
;   lee nadie
;   0xbe10..0xbffe  (494 bytes)
DATA_resto_de_zanac:
	defb 067h,067h,066h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f1h,0f1h,0f0h,0f1h,0f1h,0f0h,0f0h	; be10  ggf.............
	defb 0f0h,0f0h,0f0h,0f0h,066h,067h,067h,0ddh,0cbh,02dh,086h,0ddh,07eh,02eh,0ddh,086h	; be20  ....fgg..-..~...
	defb 032h,030h,002h,03eh,0ffh,0feh,0a0h,038h,002h,03eh,09fh,0cbh,03fh,04fh,0e6h,07eh	; be30  20.>...8.>..?O.~
	defb 05fh,016h,000h,021h,07ch,0beh,019h,05eh,023h,0ddh,07eh,035h,0beh,038h,001h,097h	; be40  _..!|..^#.~5.8..
	defb 0ddh,077h,035h,0cbh,039h,0cbh,039h,0cbh,039h,0cbh,039h,042h,07eh,0ddh,077h,036h	; be50  .w5.9.9.9.9B~.w6
	defb 021h,076h,0beh,009h,046h,0ddh,070h,037h,0ddh,070h,038h,021h,0cch,0beh,019h,0ddh	; be60  !v..F.p7.p8!....
	defb 075h,033h,0ddh,074h,034h,0c9h,038h,032h,02ch,022h,01ch,014h,000h,005h,003h,004h	; be70  u3.t4.82,"......
	defb 005h,006h,008h,006h,00bh,005h,00ch,006h,010h,005h,012h,006h,014h,006h,018h,004h	; be80  ................
	defb 01ch,004h,018h,008h,01ah,008h,01eh,006h,020h,004h,023h,005h,024h,006h,022h,008h	; be90  ........ .#.$.".
	defb 026h,004h,028h,005h,02bh,005h,02eh,006h,030h,006h,031h,008h,034h,006h,038h,006h	; bea0  &.(.+...0.1.4.8.
	defb 03ah,006h,03dh,005h,040h,004h,040h,008h,045h,007h,048h,004h,049h,003h,04ch,006h	; beb0  :.=.@.@.E.H.I.L.
	defb 04eh,006h,050h,005h,010h,020h,055h,006h,058h,004h,05ah,006h,040h,02ch,02ch,02ch	; bec0  N.P.. U.X.Z.@,,,
	defb 02ch,038h,038h,02ch,00ch,00ah,00dh,00ah,00eh,00fh,00ah,00ah,039h,00bh,030h,031h	; bed0  ,88,........9.01
	defb 00ah,039h,039h,040h,012h,018h,010h,019h,007h,01eh,030h,031h,02eh,024h,02fh,019h	; bee0  .99@......01.$/.
	defb 018h,007h,008h,01eh,024h,024h,008h,016h,017h,02fh,02eh,01ah,01bh,00bh,044h,040h	; bef0  ....$$.../....D@
	defb 03ah,01ch,017h,008h,016h,01dh,00ah,022h,032h,030h,02fh,01dh,022h,022h,011h,033h	; bf00  :......"20/."".3
	defb 03ah,034h,011h,032h,036h,009h,008h,007h,00ah,019h,035h,037h,009h,041h,00bh,01ch	; bf10  :4.26.....57.A..
	defb 01dh,024h,033h,022h,03ah,01eh,042h,036h,037h,009h,041h,043h,0ddh,021h,000h,0e1h	; bf20  .$3":.B67.AC.!..
	defb 0ddh,0cbh,002h,05eh,0c0h,0ddh,0cbh,02dh,046h,0c4h,027h,0beh,0ddh,0cbh,025h,046h	; bf30  ...^...-F.'...%F
	defb 020h,05eh,0ddh,0cbh,02dh,05eh,0c0h,021h,038h,0e1h,0ddh,0cbh,02dh,04eh,0c8h,07eh	; bf40   ^..-^.!8...-N.~
	defb 02bh,035h,0c0h,077h,02bh,0ddh,07eh,026h,0ddh,034h,026h,0e6h,00fh,0cah,094h,0bfh	; bf50  +5.w+.~&.4&.....
	defb 07eh,02bh,04eh,034h,03dh,0b9h,020h,002h,036h,000h,006h,000h,02ah,033h,0e1h,009h	; bf60  ~+N4=. .6...*3..
	defb 07eh,0a7h,0c8h,008h,0cdh,096h,044h,0d8h,008h,077h,0ddh,07eh,02fh,0c6h,008h,0ddh	; bf70  ~.....D..w.~/...
	defb 077h,02fh,030h,008h,0ddh,034h,02eh,020h,003h,0ddh,035h,02eh,0ddh,034h,042h,0c0h	; bf80  w/0..4. ..5..4B.
	defb 0ddh,035h,042h,0c9h,0cdh,096h,044h,038h,001h,036h,03dh,0c9h,0ddh,035h,026h,0c9h	; bf90  .5B...D8.6=..5&.
	defb 0cdh,096h,044h,0d8h,0ddh,0cbh,025h,086h,036h,044h,0c9h,021h,02eh,0e1h,0cdh,0cbh	; bfa0  ..D...%.6D.!....
	defb 0bfh,018h,006h,021h,02eh,0e1h,0cdh,0c2h,0bfh,021h,02dh,0e1h,0cbh,0c6h,0c9h,021h	; bfb0  ...!.....!-....!
	defb 030h,0e1h,07eh,0a7h,028h,010h,018h,00dh,021h,030h,0e1h,03ah,050h,0e1h,0cbh,04fh	; bfc0  0.~.(...!0.:P..O
	defb 020h,004h,034h,020h,001h,035h,021h,039h,038h,0cdh,025h,05ch,041h,04ch,043h,000h	; bfd0   .4 .5!98.%\ALC.
	defb 021h,059h,038h,0cdh,053h,000h,03ah,02eh,0e1h,0cdh,074h,04ch,03ah,032h,0e1h,0cdh	; bfe0  !Y8.S.:...tL:2..
	defb 074h,04ch,03ah,030h,0e1h,0cdh,074h,04ch,0c3h,0f8h,042h,0ffh,0ffh,0ffh	; bff0  tL:0..tL..B...

; ----------------------------------------------------------------------
; DATOS relleno: Los dos ultimos bytes
;   0xbffe..0xc000  (2 bytes)
DATA_relleno:
	defb 00ah,0ffh	; bffe
