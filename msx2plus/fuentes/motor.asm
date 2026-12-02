; Humphrey MSX2+: el motor original en RAM con un dibujo nuevo en SCREEN 5 (codigo propio, 28-11-2026,
; araubi con Claude). Humphrey (c) 1988 Zigurat Software / Made in Spain; programa y graficos: J. Granados.
; El juego es el desensamblado de la cinta original (../../fuentes/humphrey.asm, sin tocar) con parches:
;  - DIBUJA_DECORADO (cada vuelta) -> DECO5: mira los bloques del mapa (D300h, 64 x 7) que se ven o van a
;    verse; si un bloque cambia (tipo, color o cuadro de animacion) busca su dibujo de color (KT) y lo pinta
;    en la pagina 2 (decorado limpio) y lo apunta para las paginas 0 y 1 (PEND0/PEND1).
;  - DIBUJA_FIGURA (746Ch, tras elegir grafico) -> FIG5: no compone nada en casillas; apunta la figura. Humphrey
;    va en sprites; los demas se pintan en el fondo (VUEL5).
;  - VUELCA_VRAM -> VUEL5: ritmo (NMIN cuadros por vuelta), y en la pagina que no se ve: bloques pendientes,
;    borrar figuras viejas, pintar las nuevas; cuadro de Humphrey; cambio de pagina en el retrazado.
;  - CARACTER (LDIRVM/FILVRM) -> CAR5: letras de 8x8 en SCREEN 5 (textos y cifras del marcador).
;  - BORRA_PANTALLA -> BORRA5 (pantalla de texto), FIN_DESTELLO -> PLACA5 (color de la placa del marcador),
;    PREPARA_GRAFICOS -> PREP5 (y carga los bloques y figuras de la fase desde la ROM), FIN_PARTIDA -> FIN5.
; ISR5 (H.TIMI): scroll del V9958 (R#26/R#27 + mascara) que persigue al desplazamiento del juego de pixel en
; pixel, sprites de Humphrey (X corregida con el scroll) y columnas nuevas del anillo. LINEA5 (H.KEYI): marcador.
;
; VRAM: paginas 0/1 juego (decorado 12-179, marcador 186-205, patrones de Humphrey 212-255); pagina 2 decorado
; limpio (12-179) y colores de Humphrey (180-215); pagina 3 figuras de la fase (0-71), bloques (72-215),
; sprites (1F000h patrones, 1F800h/1FC00h colores, 1FA00h/1FE00h atributos).

	device zxspectrum48
	define TURBO			; (humphrey.asm: sin su propio OUTPUT)
	include "../../fuentes/humphrey.asm"
	include "datos_motor.inc"	; bancos de la ROM (build.py)

ENASLT	equ 0024h
NEWKEY	equ 0FBE5h
H_KEYI	equ 0FD9Ah
H_TIMI	equ 0FD9Fh
Y0	equ 12
MLIN	equ 186				; primera linea del marcador (decorado 12-179 y franja negra, como en MSX1)
NMIN	equ 7				; cuadros por vuelta como minimo (el original: unos 160 ms)
FIGY	equ 0				; pagina 3: figuras de la fase
BLKY	equ 72				; pagina 3: bloques
SPRP	equ 224				; pagina 3: patrones de sprites (dos mitades de 3 lineas)
MAPA_D	equ 0D300h

; tablas en el bufer de figuras del original (8000h-87AFh; DIBUJA_FIGURA ya no lo usa)
CT	equ 8000h			; 448: tipo de cada bloque del mapa tal como esta pintado
CC	equ 81C0h			; 448: su color
KT	equ 8380h			; 64 x 11: claves de los bloques de la fase (9 casillas, color, hueco)
FIGCEL	equ 8640h			; 42: casilla de la pagina 3 de cada figura (FFh = no se pinta)
PEND0	equ 8680h			; 32 x 2: bloques por copiar a la pagina 0
PEND1	equ 86C0h
FR	equ 8700h			; 16 x 4: figuras de esta vuelta (casilla, X mundo, Y)
OLD0	equ 8740h			; 16 x 2: figuras pintadas en la pagina 0 (X VRAM, linea)
OLD1	equ 8760h
TMP	equ 8000h			; (la carga de la fase usa CT/CC como bufer)
SLOT	equ 0E330h			; 448: hueco de la hoja de bloques de cada sitio del mapa

; ------------------------------------------------------------------------------------------------- parches
	org 7AD8h+1
	dw DECO5			; BUCLE: CALL DIBUJA_DECORADO
	org 8780h			; (bufer de figuras del original, libre tras OLD1)
SPR_TJ:	SPR_TJ_DATOS			; (dY, dX) de los sprites del salto (build2.py)
FIN_TJ:
	ASSERT FIN_TJ <= 87B0h
	org 49D9h
; ------------------------------------------------------------------------------------------------- huecos H6
; 49D9h-49F6h (RAYAS_COLOR, solo la usaba PANTALLA_MENU; el resto de PANTALLA_MENU no: MARCA_OPCION escribe
; en TEXTO_MENU)
; SPR_CARGA5: el cuadro B de Humphrey en la mitad A (con la mosca: SPR_MASK, y la mitad queda por recargar)
SPR_CARGA5:
	ld c,a
	ld a,(MHAY)
	or a
	ld a,c
	jp z,SPR_CARGA
	push af
	call SPR_MASK
	pop af
	ld e,a
	ld d,0
	ld hl,SPRC
	add hl,de
	ld (hl),0FEh
	ld a,1				; y que se ensene aunque la otra mitad tenga el mismo cuadro (sin el hueco)
	ld (SPRPED),a
	ret
FIN_H6A:
	ASSERT FIN_H6A <= 49F7h
	org 7255h
; ------------------------------------------------------------------------------------------------- hueco H7
; 7255h-7292h: PREPARA_LISTA_VRAM del original (la llamaban BORRA_PANTALLA y MENU, ya no)
; MPOS: B = R#14 y HL del sprite MK de un bloque de 3 lineas que empieza en la linea A de la pagina D
MPOS:
	ld e,a
	ld a,(MK)
	ld b,a
	srl a
	srl a
	add a,e
	ld e,a
	ld a,b
	and 3
	rrca
	rrca
	rrca
	ld c,a
	jp LINEA_A
SETR:					; leer la VRAM desde B * 4000h + HL (con DI fuera)
	ld a,b
	out (99h),a
	ld a,80h+14
	out (99h),a
	ld a,l
	out (99h),a
	ld a,h
	and 3Fh
	out (99h),a
	ret
; MARC_IGUAL (CAR5): Z si la cifra HL ya esta pintada en la columna E/8 del marcador; si no, la apunta
MARC_IGUAL:
	ld a,e
	rrca
	rrca
	rrca
	and 31
	add a,low MCACHE
	ld c,a
	ld a,high MCACHE
	adc a,0
	ld b,a
	ld a,(bc)
	cp l
	ret z
	ld a,l
	ld (bc),a
	ret				; (NZ del CP)
FIN_H7:
	ASSERT FIN_H7 <= 7293h
ROWS	equ 0C400h			; 24 x 6: mascara de la mosca, fila a fila, en la rejilla de bytes de Humphrey
MASCARAS equ 0C500h			; 4 x 24 x 3: las de las 4 moscas (C3FCh-CE7Bh ya no se usa)
	org GRAFICO_FIGURA		; ya no copia los dibujos de los enemigos a C3FCh-CE7Bh (nadie los lee: los pinta
	ld (ix+0),l			; FIG5 desde la pagina 3); solo apunta la tabla de figuras, como el original
	ld (ix+1),h
	ld bc,0090h
	add hl,bc
	ld (ix+4),l
	ld (ix+5),h
	ret

; AJX / AJN (p38, Ruben: Humphrey se teletransportaba al saltar junto a una esquina). Las X e Y del juego van en
; casillas de 32 con 24 px (desplazamiento 0-17h; ASISTE salta de 17h a la casilla siguiente sumando 8 mas). A_AIRE
; le sumaba a Humphrey lo que se movia su sombra en esas unidades: si la sombra cambiaba de casilla y el no, le
; llegaban 8 de mas y quedaba con desplazamiento 18h-1Fh (no existe: el juego lo tomaba por otra casilla y al
; moverse lo recolocaba 8 casillas mas alla). Ahora se pasa a px (AJX) y se suma saltando el hueco (AJN).
	org 0C490h			; (libre: ROWS acaba en C48Fh y MASCARAS empieza en C500h)
; QUITA (p40, Ruben: dos moscas en la fase 10 en «ten piedad»; ahora como la MSX1 v1.22): tras PREPARA_GRAFICOS, en
; «ten piedad» quita dos enemigos en las fases 1-10 y uno en las 11-30: los que aparecen en la zona mas concurrida
; (tabla de la v1.22, trabajo/g_spawn.tcl de la MSX1). Antes: uno en las fases 1-5.
QUITA:
	ld a,(FACIL)
	or a
	ret z
	ld a,(FASE)
	cp 30
	ret nc
	ld e,a
	ld d,0
	ld hl,QUITA_T
	add hl,de
	ld a,(hl)
	and 0Fh
	ld b,a				; B = el segundo (fases 1-10)
	xor (hl)
	rrca
	rrca
	rrca
	rrca
	ld c,a				; C = el que se quita siempre
	ld a,e
	cp 10
	jr nc,.q
	ld a,b				; dos: primero el de numero mas alto, para que el otro no cambie de sitio
	cp c
	jr c,.cb
	push bc
	ld c,b
	call .q
	pop bc
	jr .q
.cb:	push bc
	call .q
	pop bc
	ld c,b
.q:	ld d,0
	ld a,c				; ENEMIGOS: 7 bytes por enemigo, 17 sitios
	add a,a
	add a,a
	add a,a
	sub c
	ld e,a
	ld hl,ENEMIGOS
	add hl,de
	push hl
	ld e,7
	add hl,de
	pop de
	ld a,16
	sub c
	ld b,a
	add a,a
	add a,a
	add a,a
	sub b
	push bc
	ld c,a
	ld b,0
	ldir
	pop bc
	ld a,c				; puntos de aparicion: 3 bytes, 16 sitios
	add a,a
	add a,c
	ld e,a
	ld d,0
	ld hl,D_60A9
	add hl,de
	push hl
	ld e,3
	add hl,de
	pop de
	ld a,15
	sub c
	ld b,a
	add a,a
	add a,b
	ld c,a
	ld b,0
	ret z
	ldir
	ret
FIN_QU:
	ASSERT FIN_QU <= 0C500h
; ------------------------------------------------------------------------------------------------- C620h-CE7Bh
; (lo que eran las copias de los dibujos de los enemigos: GRAFICO_FIGURA ya no las hace)
	org 0C620h
; COMPON (BUSCA sin clave): la loseta movil, al moverse de 8 en 8 px, hace bloques nuevos con columnas (o filas)
; de la loseta y de su vecina que no estan en las claves de la fase. Se compone en uno de los huecos 56-59 de la
; hoja (la fase usa como mucho 50), columna a columna (o fila a fila), copiando de los bloques que tienen esas
; mismas 3 casillas (con el mismo color si lo hay). A = hueco; si no se puede, MISS + 1 y A = 0 (como antes).
COMPON:
	ld a,(BTIPO)
	and 3Fh
	ld l,a
	ld h,0
	ld d,h
	ld e,l
	add hl,hl
	add hl,hl
	add hl,hl
	add hl,de
	ld de,0DF02h
	add hl,de
	ld (CPTR),hl
	ld a,(CSLOT)
	inc a
	and 3
	ld (CSLOT),a
	add a,56
	ld (CDST),a
	xor a				; columnas: paso 1 = casillas (j, j+3, j+6)
	ld (CMODO),a
	call COMP3
	jr nc,.ok
	ld a,1				; filas: (3r, 3r+1, 3r+2)
	ld (CMODO),a
	call COMP3
	jr nc,.ok
	ld hl,MISS
	inc (hl)
	xor a
	ret
.ok:	ld a,(CDST)
	ret
; COMP3: las 3 tiras (j = 0..2) del bloque; CY si alguna no se encuentra
COMP3:
	xor a
	ld (CJ),a
.j:	ld a,1				; primero con el mismo color, despues con cualquiera
	ld (CCOLOR),a
	call CBUSCA
	jr nc,.cp
	xor a
	ld (CCOLOR),a
	call CBUSCA
	ret c
.cp:	call CCOPIA
	ld a,(CJ)
	inc a
	ld (CJ),a
	cp 3
	jr nz,.j
	or a
	ret
; CINDX: A = indice (0-8) de la casilla k (0-2) de la tira t (0-2) en el modo CMODO
CINDX:					; B = t, C = k
	ld a,(CMODO)
	or a
	ld a,c
	jr nz,.f
	add a,a				; columnas: t + 3k
	add a,c
	add a,b
	ret
.f:	ld a,b				; filas: 3t + k
	add a,a
	add a,b
	add a,c
	ret
; CBUSCA: en KT un bloque con la tira CJ del que se pinta como su tira CJS (0-2); NC si esta (CSRC = su hueco)
CBUSCA:
	ld ix,KT
	ld a,(NKT)
	or a
	scf
	ret z
	ld b,a
.k:	push bc
	ld a,(CCOLOR)
	or a
	jr z,.cc
	ld a,(BCOL)
	cp (ix+9)
	jr nz,.sig
.cc:	xor a
	ld (CJS),a
.t:	call CCMP
	jr z,.si
	ld a,(CJS)
	inc a
	ld (CJS),a
	cp 3
	jr nz,.t
.sig:	ld de,11
	add ix,de
	pop bc
	djnz .k
	scf
	ret
.si:	pop bc
	ld a,(ix+10)
	ld (CSRC),a
	or a
	ret
; CCMP: Z si las 3 casillas de la tira CJ del bloque nuevo son las de la tira CJS de IX
CCMP:
	ld c,0
.c:	ld a,(CJ)
	ld b,a
	call CINDX
	ld hl,(CPTR)
	add a,l
	ld l,a
	jr nc,.n1
	inc h
.n1:	ld d,(hl)
	ld a,(CJS)
	ld b,a
	call CINDX
	push ix
	pop hl
	add a,l
	ld l,a
	jr nc,.n2
	inc h
.n2:	ld a,(hl)
	cp d
	ret nz
	inc c
	ld a,c
	cp 3
	jr nz,.c
	ret				; (Z)
; CCOPIA: la tira CJS del hueco CSRC a la tira CJ del hueco CDST (pagina 3, HMMM)
CCOPIA:
	ld a,(CSRC)
	ld c,BLKY
	call CELDA_XY
	ld a,(CJS)
	call CTIRA
	ld a,e
	ld (CB2+0),a
	ld a,d
	ld (CB2+2),a
	ld a,(CDST)
	ld c,BLKY
	call CELDA_XY
	ld a,(CJ)
	call CTIRA
	ld a,e
	ld (CB2+4),a
	ld a,d
	ld (CB2+6),a
	ld hl,CB2
	jp ORDEN
; CTIRA: E = X, D = Y de la tira A del hueco en (CX, CY), y el tamano en CB2
CTIRA:
	add a,a
	add a,a
	add a,a				; 8 * tira
	ld b,a
	ld a,(CMODO)
	or a
	jr nz,.f
	ld a,(CX)
	add a,b
	ld e,a
	ld a,(CY)
	ld d,a
	ld a,8
	ld (CB2+8),a
	ld a,24
	ld (CB2+10),a
	ret
.f:	ld a,(CX)
	ld e,a
	ld a,(CY)
	add a,b
	ld d,a
	ld a,24
	ld (CB2+8),a
	ld a,8
	ld (CB2+10),a
	ret
CPTR:	dw 0
CSLOT:	db 0
CDST:	db 0
CSRC:	db 0
CMODO:	db 0
CJ:	db 0
CJS:	db 0
CCOLOR:	db 0
CB2:	db 0,0, 0,3, 0,0, 0,3, 8,0, 24,0, 0,0, 0D0h	; HMMM en la pagina 3
; FASE_NUM: el numero de «FASE nn» (2 cifras del marcador en la fila 12) 3 lineas mas arriba: centrado con las
; letras de la fila 11 (en el MSX1 tambien iba desalineado; v1.16b lo subio 4 px)
FASE_NUM:
	ld a,-3
	ld (CDY),a
	ld hl,140Ch
	ld (D_50EB),hl
	ld a,07h
	ld (D_50EE),a
	ld hl,FASE_MARCADOR
	ld b,02h
	call PINTA_CIFRAS
	xor a
	ld (CDY),a
	ret
CDY:	db 0				; lineas que se suman a las letras de CAR5
LISO_T:	db 1,1,2,3,14,14,10,13,8,9,11,11,4,9,5,15
TXTMAP:	TXTMAP_DATOS			; (build2.py: el color mas parecido de la paleta del menu)
DIV24:					; A = HL / 24 (HL < 6144)
	ld a,-1
	ld de,24
.d:	inc a
	or a
	sbc hl,de
	jr nc,.d
	ret
; ---- p23 (Ruben: scroll suave en TODAS las situaciones) ----
; (a) El scroll ya no arranca y para (1 px por cuadro hasta alcanzar a ST): va a la velocidad a la que el juego
;     mueve ST. PUB2 mide los cuadros entre dos cambios de ST (P, 6-16) y SINC = 512 / P (1/64 de px por
;     cuadro: 8 px en P cuadros); la ISR acumula SINC en SACC y avanza SACC / 64 px. Mas de 12 px de retraso: 2 px.
; (b) Loseta movil en horizontal: antes iba en el fondo a saltos de 8 px (y el scroll detras, o a saltos con
;     ella en p22). Ahora, mientras lleva a Humphrey, la loseta es de sprites (4, una capa, patrones 192-207,
;     debajo de los 12 de Humphrey: 8 por linea), fija en la pantalla con el, y en el fondo sus bloques se
;     pintan como el espacio que hay debajo (RIDESUB): la pantalla se desliza de pixel en pixel.
;     ARMA (L_6B06, Humphrey sobre una loseta) apunta la loseta; RIDECHK (DECO5, ya movida por ELECTRICOS) decide
;     si esta vuelta va en sprites (direccion 1 o 2) y calcula su sitio; PUB2 lo publica con la pagina.
ARMA:
	ld (RIDEIX),ix
	ld a,2				; (vale esta vuelta y la siguiente: al cambiar de casilla el juego tarda una
	ld (ARMED),a			; vuelta en volver a dar a Humphrey por subido, y la loseta saltaba al fondo)
	ld a,(ix+3)
	and a
	ret
RIDECHK:
	ld hl,ARMED
	ld a,(hl)
	or a
	jp z,.no
	dec (hl)
	ld ix,(RIDEIX)
	ld a,(ix+3)
	dec a
	cp 4
	jp nc,.no
	ld l,(ix+0)
	ld h,(ix+1)
	add hl,hl
	add hl,hl
	add hl,hl			; H = x / 32 = columna de bloque
	ld a,h
	ld (TCOL),a
	ld l,a
	ld h,0
	ld d,h
	ld e,l
	add hl,hl
	add hl,de
	add hl,hl
	add hl,hl
	add hl,hl			; x 24
	ld (TXW),hl
	ld a,(ix+2)
	rlca
	rlca
	rlca
	and 7				; fila
	ld (TROW),a
	ld c,a
	add a,a
	add a,c
	add a,a
	add a,a
	add a,a
	add a,Y0
	ld (TYW),a
	; el paso (0-2): 8 px cada uno; hacia atras (izquierda, arriba), 2 y 1 = 8 y 16 px (8p - 24)
	ld a,(ix+4)
	or a
	jr z,.x
	add a,a
	add a,a
	add a,a
	ld e,a
	ld a,(ix+3)
	rra				; 1 y 3: adelante
	jr c,.ad
	ld a,e
	sub 24
	ld e,a
.ad:	ld a,e
	rla
	sbc a,a
	ld d,a				; DE = desplazamiento con signo
	ld a,(ix+3)
	cp 3
	jr nc,.vert
	ld hl,(TXW)
	add hl,de
	ld (TXW),hl
	jr .x
.vert:	ld a,(TYW)
	add a,e
	ld (TYW),a
.x:	ld a,(ix+3)
	cp 3
	ld a,0
	jr c,.h
	inc a
.h:	ld (RVERT),a
	; (p36) lo que hay debajo de cada casilla, como lo repone el juego (L_6E08): durante el paso, la de salida
	; (la de ix+0..2) es ix+5 si la direccion es impar e ix+6 si es par, y la de llegada la otra; quieta (ix+4 = 0),
	; la suya es ix+6 (impar) o ix+5 (par). Antes las dos con el mismo tipo: estrellas que cambiaban al pasar.
	ld e,(ix+5)
	ld d,(ix+6)
	ld a,(ix+3)
	rra
	jr c,.imp
	ld a,e
	ld e,d
	ld d,a				; par: E = ix+6, D = ix+5
.imp:	ld a,(ix+4)
	or a
	jr nz,.paso
	ld e,d				; quieta: la suya es la otra
.paso:	ld a,e
	call .est
	ld (RSPC),a			; la de salida
	ld a,d
	call .est
	ld (RSPT),a			; la de llegada
	ld a,1
	jr .pon
.est:	ld c,a				; A = estrella (1Ch-1Eh) o 1Ch
	sub 1Ch
	cp 3
	ld a,c
	ret c
	ld a,1Ch
	ret
.no:	xor a
.pon:	ld (RIDEH),a
	ret
RVERT:	db 0
; RIDESUB (BLOQUE): A = tipo del bloque CPOS; si es la loseta que va en sprites (20h o a medio camino, 29h-3Fh,
; en su fila y a una columna como mucho), el espacio
RIDESUB:
	ld c,a
	ld a,(RIDEH)
	or a
	ld a,c
	ret z
	and 3Fh
	cp 20h
	jr z,.cand
	cp 29h
	ld a,c
	ret c
.cand:	ld hl,(CPOS)
	ld a,l
	and 3Fh
	ld b,a				; columna
	add hl,hl
	add hl,hl
	ld e,h				; fila
	ld a,(RVERT)
	or a
	jr nz,.v
	ld a,(TROW)			; en horizontal: su fila, una columna como mucho
	cp e
	ld a,c
	ret nz
	ld a,(TCOL)
	sub b
	jr .u
.v:	ld a,(TCOL)			; en vertical: su columna, una fila como mucho
	cp b
	ld a,c
	ret nz
	ld a,(TROW)
	sub e
.u:	inc a
	cp 3
	jr nc,.fuera
	cp 1
	ld a,(RSPC)			; la de la loseta
	ret z
	ld a,(RSPT)			; la de al lado (la de llegada)
	ret
.fuera:	ld a,c
	ret
; PUB2 (en .ya, con DI): PUBSPR, la loseta de sprites de esta pagina y la velocidad del scroll
; PRE2 (VUEL5 .ya, ANTES de cortar las interrupciones; p28): las cuentas de PUB2. Con ellas dentro, PUB2 tenia
; las interrupciones cortadas 5-7 lineas y la linea del marcador podia llegar tarde (y las consultas del aviso
; de linea que se pusieron para eso se lo comian alguna vez: el marcador salia un cuadro corrido)
PRE2:
	ld a,(FRAMES)			; RINC: segun lo que ha durado esta vuelta (6-16 cuadros)
	ld hl,TPUB
	ld c,(hl)
	ld (hl),a
	sub c
	cp 6
	jr nc,.ra
	ld a,6
.ra:	cp 17
	jr c,.rb
	ld a,16
.rb:	sub 6
	ld e,a
	ld d,0
	ld hl,SRATE
	add hl,de
	ld a,(hl)
	ld (NRINC),a
	; ROFF: si la loseta ya iba en sprites y la camara no la sigue (la pantalla no se mueve), la loseta y
	; Humphrey no saltan los 8 px: ROFF = lo que les falta por andar en la pantalla, y la ISR lo reduce poco a
	; poco. (Con scroll, su sitio en la pantalla no cambia y el salto es 0.) DOFF/DOFY = el salto; FOFF = 0: ROFF
	; y ROFY a 0
	ld a,(RIDEH)
	ld hl,RIDEP
	and (hl)
	ld (FOFF),a
	jr z,.r0
	ld hl,(TXW)
	ld de,(ST)
	or a
	sbc hl,de			; sitio nuevo en la pantalla
	ex de,hl
	ld hl,(TXP)
	ld bc,(STL)
	or a
	sbc hl,bc			; el de antes
	ex de,hl
	or a
	sbc hl,de			; nuevo - viejo
	ld a,l
	ld (DOFF),a
	ld a,(TYP)
	ld c,a
	ld a,(TYW)
	sub c
	ld (DOFY),a
.r0:	ld hl,(ST)
	ld de,(STL)
	ld (STL),hl
	or a
	sbc hl,de
	jr nz,.camb
	ld a,37				; (p26: parado: la velocidad de arranque, la de andar; no la del ultimo movimiento)
	ld (NSINC),a
	ret
.camb:	ld a,l				; B = |ST - STL| (hasta 16)
	bit 7,h
	jr z,.pos
	neg
.pos:	cp 17
	jr c,.d
	ld a,16
.d:	ld b,a
	ld a,(FRAMES)
	ld hl,TLAST
	ld c,(hl)
	ld (hl),a
	sub c
	cp 6
	jr nc,.a
	ld a,6
.a:	cp 17
	jr c,.b
	ld a,NMIN			; (p26: el primer paso tras estar parado, al ritmo normal de una vuelta)
.b:	sub 6
	ld e,a
	ld d,0
	ld hl,SRATE
	add hl,de
	ld e,(hl)			; 512 / P: lo de 8 px; x |ST - STL| / 8
	ld hl,0
.m:	add hl,de
	djnz .m
	srl h
	rr l
	srl h
	rr l
	srl h
	rr l
	ld a,l
	ld (NSINC),a
	ret
NRINC:	db 64
NSINC:	db 37
FOFF:	db 0
DOFF:	db 0
DOFY:	db 0
; PUB2 (en .ya, con DI): PUBSPR y lo que ha preparado PRE2
PUB2:
	call PUBSPR
	ld a,(NRINC)
	ld (RINC),a
	ld a,(NSINC)
	ld (SINC),a
	ld a,(FOFF)
	or a
	jr z,.r0
	ld a,(DOFF)
	ld hl,ROFF
	call .suma
	ld a,(DOFY)
	ld hl,ROFY
	call .suma
	jr .r1
.r0:	ld (ROFF),a
	ld (ROFY),a
.r1:	ld a,(RIDEH)
	ld (RIDEP),a
	ld hl,(TXW)
	ld (TXP),hl
	ld a,(TYW)
	ld (TYP),a
	ret
.suma:	add a,(hl)			; (HL) += A, y a 0 si se sale de -16..16
	ld c,a
	add a,16
	cp 33
	ld a,c
	jr c,.s
	xor a
.s:	ld (hl),a
	ret
SRATE:	db 85,73,64,57,51,47,43,39,37,34,32	; 512 / P, P = 6..16
; PASOS (ISR): HL = ST - S <> 0 -> BC = px que se mueve el scroll este cuadro (con signo; 0 = ninguno)
PASOS:
	ld b,0
	bit 7,h
	jr z,.abs
	inc b
	xor a
	sub l
	ld l,a
	sbc a,a
	sub h
	ld h,a
.abs:	ld a,(SINC)
	inc h
	dec h
	jr nz,.lejos
	ld c,a
	ld a,l
	cp 13
	ld a,c
	jr c,.acc
.lejos:	cp 128
	jr nc,.acc
	ld a,128
.acc:	ld c,a
	ld a,(SACC)
	add a,c
	ld c,a
	and 63
	ld (SACC),a
	ld a,c
	rlca
	rlca
	and 3				; px
	ld c,a
	inc h
	dec h
	jr nz,.n
	ld a,l
	cp c
	jr nc,.n
	ld c,a				; (no pasarse)
.n:	ld a,b
	ld b,0
	or a
	ret z
	xor a				; hacia la izquierda: BC = -C
	sub c
	ld c,a
	ret z
	dec b
	ret
; TSPR (ISR, tras los sprites de Humphrey): los 4 de la loseta (24 x 24) en (TXP - STP, TYP)
TSPR:
	ld hl,(TXP)
	ld de,(STP)
	or a
	sbc hl,de
	ld a,(ROFFU)
	call RESTA_A
	ld a,h
	or a
	ret nz
	ld a,l
	cp 233
	ret nc
	ld e,a
	ld a,(ROFYU)
	ld d,a
	ld a,(TYP)
	dec a
	sub d
	ld d,a
	ld hl,TSPR_T
	ld bc,04C0h			; 4 sprites, patron 192
.s:	ld a,(hl)
	add a,d
	out (98h),a
	inc hl
	ld a,(hl)
	add a,e
	out (98h),a
	inc hl
	ld a,c
	out (98h),a
	add a,4
	ld c,a
	xor a
	out (98h),a
	djnz .s
	ret
TSPR_T:	db 0,0, 0,16, 16,0, 16,16
; TLEE (CARGA_FASE, con la ROM en la pagina 1): los 129 bytes de la loseta de la fase (4 patrones + color)
TLEE:
	ld hl,TBUF
	ld b,129
.l:	push bc
	push hl
	call RBYTE
	pop hl
	ld (hl),a
	inc hl
	pop bc
	djnz .l
	ret
; TVRAM (PREP5): los patrones 192-207 (1F600h) y el color en los sprites 12-15 de los 16 cuadros de Humphrey que
; no son del salto (pagina 2, linea 181 + 3 * cuadro, bytes 64-127); las dos mitades, por recargar
TVRAM:
	di
	ld b,7
	ld hl,3600h
	call SETW
	ld hl,TBUF
	ld bc,8098h
	otir
	ei
	xor a
.f:	push af
	cp 13
	jr z,.sig
	cp 14
	jr z,.sig
	ld e,a
	add a,a
	add a,e
	add a,181
	ld e,a
	ld d,2
	ld c,64
	call LINEA_A
	di
	call SETW
	ld a,(TBUF+128)
	ld b,64
.c:	out (98h),a
	djnz .c
	ei
.sig:	pop af
	inc a
	cp 18
	jr nz,.f
	ld hl,0FFFFh
	ld (SPRC),hl
	ret
RITMO:	ld c,a
	ld a,(RIDEH)
	or a
	ld a,c
	jr nz,.r
	cp NMIN
	ret
.r:	cp 8
	ret
; ROFFY (ISR): A = HYP - ROFY, y ROFY hacia 0 (RSTEP px, de ROFFX)
ROFFY:
	ld a,(ROFY)
	ld (ROFYU),a
	or a
	jr z,.z
	push af
	call ACERCA
	ld (ROFY),a
	pop bc
	ld a,(HYP)
	sub b
	ret
.z:	ld a,(HYP)
	ret
; ACERCA: A (con signo) RSTEP px hacia 0
ACERCA:
	or a
	ret z
	ld c,a
	ld a,(RSTEP)
	ld b,a
	ld a,c
	bit 7,a
	jr nz,.neg
	sub b
	ret nc
	xor a
	ret
.neg:	add a,b
	ret nc
	xor a
	ret
ROFY:	db 0
ROFYU:	db 0
RINC:	db 64				; 512 / cuadros de la ultima vuelta: los 8 px de la loseta, repartidos en la vuelta
RACC:	db 0
RSTEP:	db 0
TPUB:	db 0
; ENAL (MISR): ENASLT y la linea del marcador si llego mientras (ENASLT va sin interrupciones)
; (p25) ENASLT tardaba hasta 4-7 lineas sin interrupciones: ahora el cambio de la pagina 1 va a mano. SLOTINI (la
; primera vez) apunta, con ENASLT, los bits de la pagina 1 del registro de slots primario (A8h) para la ROM y para
; la RAM, y los del secundario (FFFFh) si su slot primario es el de la pagina 3 (si no, el secundario de ese slot
; ya se queda como lo dejo ENASLT: nadie mas lo toca).
ENAL:
	ld hl,ROMSLOT
	cp (hl)
	ld hl,P1ROM
	jr z,.t
	ld hl,P1RAM
.t:	ld a,(SLINI)
	or a
	jr nz,.ya
	push hl
	call SLOTINI
	pop hl
.ya:	ld b,(hl)
	inc hl
	ld c,(hl)
	inc hl
	ld a,(hl)
	or a
	jr z,.p
	ld a,(0FFFFh)
	cpl
	and 0F3h
	or c
	ld (0FFFFh),a
.p:	in a,(0A8h)
	and 0F3h
	or b
	out (0A8h),a
	jp LINEA5
SLOTINI:
	ld a,(ROMSLOT)
	ld h,40h
	call ENASLT
	ld hl,P1ROM
	call .apunta
	ld a,(RAMSLOT)
	ld h,40h
	call ENASLT
	ld hl,P1RAM
	call .apunta
	ld a,1
	ld (SLINI),a
	ret
.apunta:
	in a,(0A8h)
	ld c,a
	and 0Ch
	ld (hl),a			; bits de la pagina 1 en A8h
	inc hl
	ld a,(0FFFFh)
	cpl
	and 0Ch
	ld (hl),a			; y en FFFFh
	inc hl
	ld a,c
	rlca
	rlca				; slot primario de la pagina 3 (bits 7-6 -> 1-0)
	and 3
	ld b,a
	ld a,c
	rrca
	rrca				; el de la pagina 1 (bits 3-2 -> 1-0)
	and 3
	cp b
	ld a,0
	jr nz,.d
	inc a
.d:	ld (hl),a			; 1: mismo slot primario (hay que poner el secundario)
	ret
SLINI:	db 0
P1ROM:	db 0,0,0
P1RAM:	db 0,0,0
; ROFFX (ISR, X de Humphrey en HL): HL - ROFF, y ROFF un paso hacia 0. RESTA_A: HL - A (con signo)
ROFFX:
	ld a,(RINC)			; px de este cuadro (RSTEP) para ROFF y ROFY
	ld c,a
	ld a,(RACC)
	add a,c
	ld c,a
	and 63
	ld (RACC),a
	ld a,c
	rlca
	rlca
	and 3
	ld (RSTEP),a
	ld a,(ROFF)
	ld (ROFFU),a
	or a
	ret z
	call RESTA_A
	ld a,(ROFF)
	call ACERCA
	ld (ROFF),a
	ret
RESTA_A:
	ld e,a
	rla
	sbc a,a
	ld d,a
	or a
	sbc hl,de
	ret
ROFF:	db 0
ROFFU:	db 0
; ---- p24 (Ruben: la camara sigue siempre a Humphrey; zona central quieta) ----
; El original pide 12 pasos de scroll (96 px) cuando Humphrey llega a un borde (MIRA_BORDES) y los da a 8 px por
; vuelta (DESPLAZA_IZQ/DER). Ahora la camara es CAMT (px): mientras Humphrey (su X del mundo, 24 * (x / 32) + x AND
; 1Fh) este entre CAML y CAMR de la pantalla no se mueve; si sale, CAMT lo sigue justo (Humphrey se queda en el
; margen y el fondo va a su paso). CAMARA (en el sitio de DESPLAZA_IZQ, tras mover a Humphrey) pone ST = CAMT y
; DESPLAZAMIENTO = el de los 8 px de CAMT (para la ventana de figuras del juego). SYNC: si el juego cambia
; DESPLAZAMIENTO por su cuenta (vida nueva), CAMT = el suyo.
CAML	equ 80
CAMR	equ 152
SYNC:
	ld a,(DESPLAZAMIENTO)
	ld hl,DMIO
	cp (hl)
	ret z
	ld (hl),a
	call STGT
	ld hl,(ST)
	ld (CAMT),hl
	ld a,1				; (p37: el juego ha movido la pantalla por su cuenta: vida nueva, teletransporte;
	ld (FORZAR),a			; DECO5 la rehace de golpe aunque el salto sea de 96 px o menos)
	ret
; MODOF (DECO5): Z si hay que rehacer todo (MODO = 0 o FORZAR)
MODOF:
	ld hl,FORZAR
	ld a,(hl)
	ld (hl),0
	or a
	jr z,.m
	xor a
	ret
.m:	ld a,(MODO)
	or a
	ret
FORZAR:	db 0
CAMARA:
	call SYNC
	ld hl,(HUMPHREY)
	ld a,(FASE_SALTO)		; (p35: en el aire Humphrey va corrido hacia atras; la camara mira su sombra,
	or a				; como L_6689: +8 si le sobran menos de 10h, +10h si no. Si no, al saltar en el
	jr z,.suelo			; sitio cerca del margen la pantalla se movia)
	ld a,l
	and 1Fh
	cp 10h
	ld de,8
	jr c,.s8
	ld e,10h
.s8:	add hl,de
.suelo:	ld a,l
	and 1Fh
	ld c,a
	add hl,hl
	add hl,hl
	add hl,hl
	ld l,h
	ld h,0
	ld d,h
	ld e,l
	add hl,hl
	add hl,de
	add hl,hl
	add hl,hl
	add hl,hl
	ld b,0
	add hl,bc			; HL = X del mundo de Humphrey
	push hl
	ld de,(CAMT)
	or a
	sbc hl,de			; su sitio en la pantalla
	bit 7,h
	jr nz,.izq
	ld a,h
	or a
	jr nz,.der
	ld a,l
	cp CAMR+1
	jr nc,.der
	cp CAML
	jr c,.izq
	pop hl
	ret
.der:	pop hl
	ld de,-CAMR
	jr .pon
.izq:	pop hl
	ld de,-CAML
.pon:	add hl,de
	ld a,h
	rla
	jr c,.min
	ld de,-16
	add hl,de
	jr nc,.min
	push hl
	ld de,-1201
	add hl,de
	pop hl
	jr nc,.ok
	ld hl,1200
	jr .ok
.min:	ld hl,0
.ok:	push hl				; HL = CAMT - 16
	ld de,16
	add hl,de
	ld (CAMT),hl
	ld (ST),hl
	pop hl
	srl h
	rr l
	srl h
	rr l
	srl h
	rr l
	ld a,l				; pasos de 8 px: 3 por bloque
	ld b,0
.d3:	sub 3
	jr c,.f
	inc b
	jr .d3
.f:	add a,3
	ld c,a
	ld a,b
	add a,a
	add a,a
	add a,c
	ld (DESPLAZAMIENTO),a
	ld (DMIO),a
	ret
CAMT:	dw 16
DMIO:	db 0FFh
; SFX_FIN (efectos 3-6, en lugar de GICINI): el canal C (el de los efectos) a 0; A y B, de la musica, siguen
SFX_FIN:
	ld a,10
	ld e,0
	jp WRTPSG
; LINEA5S (p28): LINEA5 sin interrupciones, para llamarla con ellas abiertas (la musica, DIBCOL). LINEA5 pone
; R#15 = 1 para leer S#1; si entre eso y la lectura entraba una interrupcion, la BIOS leia S#1 en vez de S#0 (se
; comia el aviso de linea: el marcador salia un cuadro con el scroll del decorado, «agrandado») y, al volver, la
; lectura era la de S#0 (se comia el retrazado: un cuadro sin musica)
LINEA5S:
	ld a,i				; P/V = IFF2
	di
	push af
	call LINEA5
	pop af
	ret po
	ei
	ret
; RPREP / ROD_LANZA (p29): RODAJAS prepara la orden de la rodaja (RFUN: ROD_SHEET o ROD_P2, con SX_SLOT) con las
; interrupciones abiertas (NOORD = 1: ROD_DEST no la lanza) y, ya con DI, solo mira VCOL y la lanza. Antes todo iba
; con DI (5-8 lineas) y el cambio del marcador llegaba tarde (raya). (CBF lo guarda y repone la ISR si lo usa.)
RPREP:
	ld a,1
	ld (NOORD),a
	ld hl,(RFUN)
	call .jp
	xor a
	ld (NOORD),a
	ret
.jp:	jp (hl)
ROD_LANZA:
	ld hl,CBF
	ld a,(EN_ISR)			; (p30: la ISR (ASEGURA) siempre lanza: si entraba mientras RPREP preparaba, con NOORD
	or a				; a 1, sus columnas nuevas no se pintaban y salian losetas a medias en el borde)
	jp nz,ORDEN
	ld a,(NOORD)
	or a
	ret nz
	jp ORDEN
NOORD:	db 0
; MUSI (MISR): la musica, con interrupciones: si el retrazado se alargo pintando una columna, la linea del
; marcador llegaba en medio de la musica y salia tarde (raya)
; RIDESW (p33, Ruben: estrellas que cambian al pasar la loseta movil): fallo del original. La loseta guarda el tipo
; de la casilla que tiene debajo y el de la siguiente en (ix+5)/(ix+6), y cual repone al acabar el paso depende de la
; paridad de la direccion (L_6E08: impar ix+5, par ix+6). Al dar la vuelta (derecha <-> izquierda, abajo <-> arriba)
; el de debajo quedaba en el otro hueco y la casilla se reponia con otra estrella. RPAR guarda la paridad del ultimo
; paso de cada loseta; si cambia, se intercambian los dos huecos antes de lo del original. C = tipo de la siguiente.
RIDESW:
	push ix
	pop hl
	ld a,l
	sub low LISTA_ELECTRICOS2
	ld b,-1
.d7:	inc b
	sub 7
	jr nc,.d7
	ld a,b
	cp 6
	jr nc,.orig
	ld hl,RPAR
	add a,l
	ld l,a
	jr nc,.h
	inc h
.h:	ld a,(ix+3)
	and 1
	inc a				; 2 impar, 1 par
	ld b,(hl)
	ld (hl),a
	cp b
	jr z,.orig
	inc b
	dec b
	jr z,.orig			; (primer paso: como el original)
	ld a,(ix+5)
	ld b,(ix+6)
	ld (ix+5),b
	ld (ix+6),a
.orig:	ld a,(ix+3)			; lo de L_6D36
	and 1
	jr z,.par
	ld a,c
	ld b,(ix+6)
	ld (ix+5),b
	ld (ix+6),a
	jp L_6C21
.par:	ld a,c
	ld b,(ix+5)
	ld (ix+6),b
	ld (ix+5),a
	jp L_6C21
RPAR_INI:
	ld hl,RPAR
	ld b,6
.c:	ld (hl),0
	inc hl
	djnz .c
	jp PREPARA_ELECTRICOS
; APUNTA2 (p34, Ruben: dos losetas pintadas que parpadean pintada / sin pintar junto a las electricas). Las
; electricas (27h) cambian de color cada vuelta y BLOQUE las apunta en PEND0/PEND1 una y otra vez: la lista de la
; pagina que espera se llenaba (31) y lo que se pintaba en ese momento se perdia para esa pagina, que se quedaba con
; la loseta sin pintar (una pagina pintada y la otra no: parpadeo). Ahora no se apunta dos veces el mismo bloque y,
; si la lista esta llena, se copia ya a esa pagina.
APUNTA2:
	ld a,(hl)
	or a
	jr z,.nueva
	ld b,a
	push hl
	inc hl
	inc hl
	ld de,(CPOS)
.s:	ld a,(hl)
	inc hl
	cp e
	jr nz,.nx
	ld a,(hl)
	cp d
	jr z,.ya
.nx:	inc hl
	djnz .s
	pop hl
.nueva:	ld a,(hl)
	cp 31
	jp c,APUNTA_A
	ld a,l				; llena: a la pagina ya
	cp low PEND1
	ld a,0
	jr nz,.p
	inc a
.p:	jp ROD_COPIA
.ya:	pop hl
	ret
; MISR2 (p31): si llega un retrazado mientras suena la musica (MUSI va con interrupciones y la ISR de un cuadro
; largo, pintando columnas, puede durar casi un cuadro), esa ISR anidada corria con la ROM en la pagina 1 y el
; segmento de la musica en la 2: ISR5 pintaba y ponia registros con datos que no eran (un cuadro con el decorado
; corrido y figuras rotas, grabacion de Ruben). Ahora la anidada solo apunta ISRPEND y sale; al acabar la musica,
; ya con la memoria del juego, se hace esa ISR5 y su cuadro de musica.
MISR2:
	ld a,(MUSBUSY)
	or a
	jr z,.n
	ld a,1
	ld (ISRPEND),a
	ret
.n:	call ISR5
.m:	ld a,(MUS_ON)
	or a
	ret z
	ld (MUS_SP),sp
	ld a,3
	out (0FEh),a
	ld sp,0C000h			; pila al final del segmento 3 (musica.asm deja libre B2xxh-BFFFh)
	ld a,(ROMSLOT)
	ld h,40h
	call ENAL			; (ENASLT y, al volver, la linea del marcador si ha llegado)
	ld a,RAGS_B
	ld (6000h),a
	call MUSI			; MUS_TICK (con interrupciones)
	ld a,(RAMSLOT)
	ld h,40h
	call ENAL
	ld a,1
	out (0FEh),a
	ld sp,(MUS_SP)
	ld a,(ISRPEND)
	or a
	ret z
	xor a
	ld (ISRPEND),a
	jr .n
MUS_SP:	dw 0
ISRPEND: db 0
MUSBUSY: db 0
MUSI:	ld a,1
	ld (MUSBUSY),a
	ei
	call 8000h
	di
	xor a
	ld (MUSBUSY),a
	ret
RIDEP:	db 0				; 1: la loseta movil va en sprites en la pagina publicada (TXP, TYP)
RIDEIX:	dw 0
ARMED:	db 0
RIDEH:	db 0
TCOL:	db 0
TROW:	db 0
RSPC:	db 0
RSPT:	db 0
TXW:	dw 0
TYW:	db 0
TXP:	dw 0
TYP:	db 0
STL:	dw 0
TLAST:	db 0
SINC:	db 64
SACC:	db 0
TBUF:	ds 129
; SX_SLOT: hueco B, columna de mundo A (rodaja A mod 3) -> A = SX en la hoja, C = SY. (p22: el resto de 3 por
; restas de 96, 48... en vez de restar 3 hasta 64 veces: iba con DI en RODAJAS, ~7 lineas, y la linea del
; marcador llegaba tarde: raya negra)
SX_SLOT:
	cp 96
	jr c,.a
	sub 96
.a:	cp 48
	jr c,.b
	sub 48
.b:	cp 24
	jr c,.c
	sub 24
.c:	cp 12
	jr c,.d
	sub 12
.d:	cp 6
	jr c,.e
	sub 6
.e:	cp 3
	jr c,.f
	sub 3
.f:					; A = rodaja (0-2)
	add a,a
	add a,a
	add a,a
	ld e,a
	ld a,b
	ld c,BLKY-24
.d10:	ld d,a
	ld a,c
	add a,24
	ld c,a
	ld a,d
	sub 10
	jr nc,.d10
	add a,10			; A = hueco mod 10, C = SY
	ld d,a
	add a,a
	add a,d
	add a,a
	add a,a
	add a,a				; x 24
	add a,e
	ret
FIN_C6:
	ASSERT FIN_C6 <= 0CE7Ch
	org 746Ch
	jp FIG5				; DIBUJA_FIGURA, ya elegido el grafico
; ------------------------------------------------------------------------------------------------- hueco H4
; 746Fh-759Eh: el resto de DIBUJA_FIGURA del original (ya no compone; L_759F y L_75A1 siguen siendo datos)
MCACHE:	ds 32,0FFh			; cifra (byte bajo de su dibujo) pintada en cada columna del marcador
MHAY:	db 0
MN:	db 12
ANIMT:	db 0
MFC:	db 0
MFX:	db 0
MFY:	db 0
MHALF:	db 0
MFR:	db 0
MK:	db 0
MFY0:	db 0
MSH:	db 0				; bit de la ventana de ROWS donde cae la columna 0 de la mosca (con signo)
MQ:	db 0
MR:	db 0
MAL:	db 0				; alineacion de los sprites del cuadro (0; 4 en el salto)
MFYC:	db 0
; MOSCA_H (VUEL5, antes de Humphrey): busca en FR una mosca (casillas 16-19) que se cruce con Humphrey (32x32)
MOSCA_H:					; (p40: sin el truco del 0, Ruben: la MSX2+ es la definitiva; TRUCO0 queda sin llamar)
	ld hl,ANIMT			; (una vez por vuelta: el cuadro de los enemigos que el original no animaba)
	inc (hl)
	xor a
	ld (MHAY),a
	ld a,(HFR)
	inc a
	jr z,.fin
	ld a,(NFR)
	or a
	jr z,.fin
	ld b,a
	ld hl,FR
.l:	ld a,(hl)
	sub 16
	cp 4
	jr nc,.sig
	push hl
	push bc
	inc hl
	ld e,(hl)
	inc hl
	ld d,(hl)
	inc hl
	ld c,(hl)			; Y de la mosca
	ld hl,(HUMX)
	ex de,hl
	or a
	sbc hl,de			; X mosca - X Humphrey
	ld de,24
	add hl,de
	ld a,h
	or a
	jr nz,.no
	ld a,l
	or a
	jr z,.no
	cp 56
	jr nc,.no
	sub 24
	ld (MFX),a
	ld a,(HUMY)
	ld e,a
	ld a,c
	sub e
	add a,24
	jr z,.no
	cp 56
	jr nc,.no
	sub 24
	ld (MFY),a
	pop bc
	pop hl
	ld a,(hl)
	ld (MFC),a
	ld a,1
	ld (MHAY),a
	ld a,(SPRH)			; la mitad que no se ve se vuelve a cargar
	xor 1
	ld e,a
	ld d,0
	ld hl,SPRC
	add hl,de
	ld (hl),0FEh
	jr .fin
.no:	pop bc
	pop hl
.sig:	inc hl
	inc hl
	inc hl
	inc hl
	djnz .l
.fin:	xor a
	ld (NFR),a
	ret
; MASK_PREP (al empezar la fase, PREP5): las mascaras de las 4 moscas (casillas 16-19 de la pagina 3), 24 x 3 bytes
MASK_PREP:
	call ESPERA_CE
	ld hl,MASCARAS
	ld a,16
.c:	push af
	push hl
	ld c,FIGY
	call CELDA_XY
	pop hl
	ld a,(CY)
	ld e,a
	ld b,24
.fr:	push bc
	push hl
	ld a,(CX)
	srl a
	ld c,a
	ld d,3
	call LINEA_A
	di
	call SETR
	pop hl
	ld c,3
.fb:	ld b,4
.fp:	in a,(98h)
	cp 10h
	ccf
	rl d
	and 0Fh
	add a,0FFh
	rl d
	djnz .fp
	ld (hl),d
	inc hl
	dec c
	jr nz,.fb
	ei
	inc e
	pop bc
	djnz .fr
	pop af
	inc a
	cp 20
	jr nz,.c
	ret
; WPSG_SFX: WRTPSG de los efectos del juego (ESCRIBE_PSG): solo en el canal C (la musica va en A y B); no
; toca los volumenes de A y B, del mezclador solo cambia los bits de C; con R12 (envolvente) calcula cuantos
; cuadros es el canal C del efecto (SFX_T)
WPSG_SFX:
	cp 8
	ret z
	cp 9
	ret z
	cp 12
	jr nz,.n
	push af
	ld a,e
	cp 120
	jr c,.k
	ld a,120
.k:	add a,a
	add a,6
	ld (SFX_T),a
	pop af
.n:	cp 7
	jp nz,WRTPSG
	di
	out (0A0h),a
	in a,(0A2h)
	and 0DBh
	ld d,a
	ld a,e
	and 24h
	or d
	out (0A1h),a
	ei
	ret
MUS_BOT:				; (v1.1, MUSICA_HASTA_TECLA 4150h) la musica se corta tambien con el boton (Z = fuera)
	call TECLA_SALTO2
	ret z
	jp MUSICA
FIN_H4:
	ASSERT FIN_H4 <= 759Fh
	org VUELCA_VRAM
	jp VUEL5
	org 5586h			; CARACTER: LD DE,CIFRAS / ADD HL,DE / ... LDIRVM / FILVRM
	ld de,CIFRAS
	add hl,de
	jp CAR5
	org BORRA_PANTALLA
	jp BORRA5
	org FIN_DESTELLO
	jp PLACA5
	org 7A86h+1
	dw PREP5			; EMPIEZA_FASE: CALL PREPARA_GRAFICOS
	org FIN_PARTIDA			; GAME OVER y records: pantalla de textos del menu
	call FIN_CTX
	org 7C24h			; FINAL (tras la fase 40): la pantalla de celebracion (herramientas/final.py)
	jp FINAL5
	org 7A57h			; empieza la fase: su rag (MUS_FASE)
	call MUS_FASE
	nop
	org 404Bh			; ESCRIBE_PSG (efectos del juego): WPSG_SFX aparta la musica mientras suenan
	call WPSG_SFX
	org 7A2Ah			; EMPIEZA_FASE: pantalla de texto con el marcador
	call FASE_CTX
	org 7A3Bh			; EMPIEZA_FASE: el numero de la fase, a la altura de las letras de FASE
	call FASE_NUM
	jr 7A4Eh
	org 4D06h			; OPCIONES_MENU: R = redefinir teclas (p41, Ruben: fuera la opcion)
	nop
	nop
	nop
	org PANTALLA_MENU		; el menu: la pantalla de GfxForge y la opcion marcada
	jp MENU5
	org MARCO_MENU			; (animacion del marco del MSX1: fuera)
	ret
; ------------------------------------------------------------------------------------------------- hueco H5
; 4DEAh-4F79h: el resto de MARCO_MENU y L_4EAD del original (solo se llegaba desde MARCO_MENU)
; La mosca por delante de Humphrey: Humphrey va en sprites y la mosca en el fondo; cuando la mosca le tapa,
; sus sprites se cargan con un hueco donde esta la mosca (la mascara de su dibujo en la pagina 3).
; SPR_MASK: el cuadro B de Humphrey en la mitad A por el VDP, como siempre, y despues, por la CPU, solo los
; sprites que cruza la mosca, quitandoles sus puntos (la mascara de su dibujo en la pagina 3)
SPR_MASK:
	ld (MHALF),a
	ld c,a
	ld a,b
	ld (MFR),a
	ld a,c
	call SPR_CARGA
	call ESPERA_CE
	ld ix,SPR_T
	ld b,12
	ld c,0
	ld a,(MFR)
	sub 13
	cp 2
	jr nc,.n
	ld ix,SPR_TJ
	ld b,NJ
	ld c,4
.n:	ld a,b
	ld (MN),a
	ld a,c
	ld (MAL),a
	ld a,(MFX)
	sub c
	add a,8				; bit de la ventana donde cae la columna 0 de la mosca (con signo)
	ld c,a
	and 7
	ld (MR),a
	ld a,c
	sra a
	sra a
	sra a
	ld (MQ),a
	ld a,(MFC)			; su mascara (MASCARAS: 4 x 24 x 3, hecha al empezar la fase)
	sub 16
	ld b,a
	ld hl,MASCARAS
	ld de,72
	inc b
	jr .m1
.m0:	add hl,de
.m1:	djnz .m0
	ld de,ROWS
	ld b,24
.fr:	push bc
	ld a,(hl)
	inc hl
	ld c,(hl)
	inc hl
	ld b,(hl)
	inc hl
	push hl
	ld h,a
	ld l,c
	ld c,b
	ld b,0				; H L C B = la fila (32 bits)
	ld a,(MR)
	or a
	jr z,.ns
.sh:	srl h
	rr l
	rr c
	rr b
	dec a
	jr nz,.sh
.ns:	push de
	xor a				; la fila de ROWS a cero
	ld (de),a
	inc de
	ld (de),a
	inc de
	ld (de),a
	inc de
	ld (de),a
	inc de
	ld (de),a
	inc de
	ld (de),a
	pop de
	ld a,(MQ)			; y los 4 bytes en su sitio (los que caen en la ventana)
	call PON1
	ld h,l
	call PON1
	ld h,c
	call PON1
	ld h,b
	call PON1
	ex de,hl
	ld de,6
	add hl,de
	ex de,hl
	pop hl
	pop bc
	djnz .fr
	xor a
	ld (MK),a
.sp:	ld a,(MFY)			; filas del sprite en la mosca: MFY0..+15 contra 0..23
	ld b,a
	ld a,(ix+0)
	sub b
	ld (MFY0),a
	add a,15
	jp m,.sig
	ld a,(MFY0)
	sub 24
	jp p,.sig
	ld a,(MFX)			; columnas: dX..+15 contra MFX..+23
	ld b,a
	ld a,(ix+1)
	sub b
	add a,15
	jp m,.sig
	sub 15+24
	jp p,.sig
	ld a,(MHALF)
	ld b,a
	add a,a
	add a,b
	add a,a
	add a,SPRP
	ld d,3
	call MPOS
	push hl
	push bc
	di
	call SETR
	ld hl,SBUF
	ld bc,2098h
	inir
	ei
	ld a,(MAL)
	ld b,a
	ld a,(ix+1)
	sub b
	add a,8
	rrca
	rrca
	rrca
	and 1Fh
	ld c,a				; byte de la ventana
	ld a,(MFY0)			; DE = ROWS + 6 * MFY0 + j (MFY0 con signo)
	ld e,a
	rla
	sbc a,a
	ld d,a
	ld h,d
	ld l,e
	add hl,hl
	add hl,de
	add hl,hl
	ld b,0
	add hl,bc
	ld de,ROWS
	add hl,de
	ex de,hl
	ld a,(MFY0)
	ld c,a				; C = fila de la mosca
	ld hl,SBUF
	ld b,16
.rr:	ld a,c
	cp 24
	jr nc,.sk
	ld a,(de)
	cpl
	and (hl)
	ld (hl),a
	inc de
	ld a,l
	add a,16
	ld l,a
	ld a,(de)
	cpl
	and (hl)
	ld (hl),a
	ld a,l
	sub 16
	ld l,a
	dec de
.sk:	inc hl
	inc c
	ld a,e
	add a,6
	ld e,a
	jr nc,.nc
	inc d
.nc:	djnz .rr
	pop bc
	pop hl
	di
	call SETW
	ld hl,SBUF
	ld bc,2098h
	otir
	ei
.sig:	inc ix
	inc ix
	ld a,(MK)
	inc a
	ld (MK),a
	ld hl,MN
	cp (hl)
	jp nz,.sp
	ret
; MARC_REP (BORRA5 de las fases): el marcador otra vez en la pagina 0 (las pantallas del menu la pisan entera)
MARC_REP:
	ld de,0000h+180
	ld a,32
	ld c,11h
	call RELLENA
	call ESPERA_CE
	ld a,MARC_B1
	ld hl,MARC_A1
	ld bc,MARC_L1
	ld d,MLIN
	call ROMVRAM
	jp MARC_NUM			; (p38: y sus cifras de verdad)
; TRUCO0 (una vez por vuelta, desde MOSCA_H): con la tecla 0 pulsada, el contador de baldosas por pintar
; (510Dh-510Fh) a 000: la fase se da por terminada
TRUCO0:
	ld a,(NEWKEY)
	rra
	ret c
	xor a
	ld hl,510Dh
	ld (hl),a
	inc hl
	ld (hl),a
	inc hl
	ld (hl),a
	ret
FIN_H5:
	ASSERT FIN_H5 <= 4F7Ah
	org 4CC0h			; OPCIONES_MENU, MODO_TECLADO, MODO_CURSORES, MODO_JOYSTICK, L_4BF9: el BORRA_PANTALLA
	call FL_RESET			; que va antes de PANTALLA_MENU sobra (MENU5 pinta todo; v1.1: y la flecha, otra vez)
	org 4AB6h
	call FL_RESET
	; (v1.1: sin el parche de 4AE3h: MODO_CURSORES es ahora AUTO_CTRL)
	org 4BAAh
	call FL_RESET
	; (v1.1: sin el parche de 4C0Ah: MODO_REDEFINIR es ahora el menu con cursor)
	org 4ABFh			; T = cursores y barra (como la version MSX1)
	db 80h,08h,10h,08h,40h,08h,20h,08h,01h,08h

; ------------------------------------------------------------------------------------------------
; v1.1 (2-12-2026, Ruben): MENU CON CURSOR, como la MSX1 v1.1 (v1.27 de sprites.asm) y la MSX2 girada. Una flecha
; a la izquierda de TECLADO, JOYSTICK, DIFICULTAD, EMPEZAR y REEMPEZAR (sin las letras) sube y baja con los cursores
; o el joystick 1; se confirma con la barra o el boton 1. T, J, D, E y A siguen como atajos. Al confirmar EMPEZAR o
; REEMPEZAR, el control de la partida es el aparato usado. Sin sitio libre de una pieza: va en los huecos de
; PANTALLA_MENU (49FAh), TEXTO_MENU (4A52h), MODO_CURSORES (4AD2h) y MODO_REDEFINIR (4BF9h), y en FIN_H2/H3/H4.
	org 49FAh			; (PANTALLA_MENU es JP MENU5: lo demas no se usa)
MENU_DESP:				; A = 0 (nada) o la opcion: 1 teclado, 2 joystick, 3 dificultad, 4 empezar, 5 reempezar
	or a
	jr nz,.op
	ld a,5				; nada con el cursor: las teclas de antes, como atajos (T aqui; E, J, D y A desde 4CDAh)
	call SNSMAT
	and 2
	jp z,MODO_TECLADO
	jp 4CDAh
.op:	dec a
	jp z,MODO_TECLADO
	dec a
	jp z,MODO_JOYSTICK
	dec a
	jp z,DIF5
	push af
	call AUTO_CTRL
	pop af
	dec a
	jp z,4CE3h
	jp L_4A8D
	ASSERT $ <= 4A24h
	org 4A52h			; (TEXTO_MENU: el texto ya no se pinta; quedan D_4A24, D_4A32, D_4A41 y D_4A51)
TECLA_SALTO2:				; Z si la barra o el boton 1 del joystick 1 (M_SRC dice cual). Conserva BC, DE y HL.
	push bc
	ld a,8
	call SNSMAT
	pop bc
	and 1
	jr nz,.joy
	ld (M_SRC),a
	ret
.joy:	push bc
	push de
	push hl
	ld a,1
	call GTTRIG
	pop hl
	pop de
	pop bc
	inc a
	ret nz
	inc a
	ld (M_SRC),a
	xor a
	ret
	ASSERT $ <= 4A79h
	org 4AD2h			; (MODO_CURSORES: la tecla C es ahora la D)
AUTO_CTRL:				; el control es el aparato con el que se ha confirmado EMPEZAR o REEMPEZAR
	ld a,(L_4B30)
	cp 0C3h				; (JP: las rutinas de teclas apuntan al joystick)
	ld a,(M_SRC)
	jp z,AUTO_TEC
	or a
	ret z
	ld de,JOY_DERECHA
	ld hl,L_4B30
	ld b,5
.l:	ld (hl),0C3h
	inc hl
	ld (hl),e
	inc hl
	ld (hl),d
	ld a,e
	add a,4
	ld e,a
	ld a,l
	add a,6
	ld l,a
	djnz .l
	jp AUTO_COLJ
	ASSERT $ <= 4AFBh
	org 4BF9h			; (MODO_REDEFINIR, sin uso desde p41)
MENU_LEE:				; cursores (fila 8), joystick 1, barra y boton; solo lo recien pulsado. A como MENU_DESP
	ld hl,M_CNT			; (1 de cada 16 pasadas: el bucle del menu lleva el tempo de la musica)
	dec (hl)
	jr nz,.solo
	ld (hl),16
	ld a,8
	call SNSMAT
	cpl
	ld b,a
	push bc
	ld a,1
	call GTSTCK
	pop bc
	ld e,a
	ld c,0
	bit 5,b
	jr nz,.u
	ld a,e
	cp 1
	jr nz,.nu
.u:	inc c
.nu:	bit 6,b
	jr nz,.d
	ld a,e
	cp 5
	jr nz,.nd
.d:	set 1,c
.nd:	call TECLA_SALTO2
	jr nz,.nf
	set 2,c
.nf:	ld hl,M_ANT
	ld a,(hl)
	cpl
	and c
	ld (hl),c
	ld c,a
	ld hl,M_CUR
	rra
	jr nc,.c1
	ld a,(hl)
	or a
	jr z,.c1
	dec (hl)
.c1:	bit 1,c
	jr z,.c2
	ld a,(hl)
	cp 4
	jr z,.c2
	inc (hl)
.c2:	push bc
	call .dib
	pop bc
	xor a
	bit 2,c
	ret z
	ld a,(M_CUR)
	inc a
	ret
.solo:	call .dib
	xor a
	ret
.dib:	ld hl,M_CUR			; la flecha solo cuando se mueve o se ha repintado el menu (M_DIB = FFh)
	ld a,(M_DIB)
	cp (hl)
	ret z
	cp 0FFh
	jr z,.nb
	push hl
	ld c,0
	call FLECHA_P
	pop hl
.nb:	ld a,(hl)
	ld (M_DIB),a
	ld c,0FFh
	jp FLECHA_P
FLECHA_P:				; la flecha (C = FFh) o su hueco (C = 0) en la fila A (0-4) del menu: pagina 0, X 42-57
	ld e,a
	ld d,0
	ld hl,M_Y
	add hl,de
	ld e,(hl)			; E = linea
	ld a,c
	and FL_BLANCO*11h
	ld (FL_C),a
	xor a				; r = 0
.l:	push af
	push de
	ld d,0
	ld c,21
	call LINEA_A
	di
	call SETW
	pop de
	pop af
	push af
	cp 5
	jr c,.a
	neg
	add a,8				; min(r, 8 - r)
.a:	inc a
	ld c,a				; bytes de flecha
	ld b,8
.x:	ld a,c
	or a
	jr z,.o
	dec c
	ld a,(FL_C)
.o:	out (98h),a
	djnz .x
	ei
	inc e
	pop af
	inc a
	cp 9
	jr nz,.l
	ret
	DISPLAY "fin menu A: ",/H,$
	ASSERT $ <= 4CC0h
	org 4CD0h			; OPCIONES_MENU: el menu con cursor en lugar de mirar las teclas una a una
	call MENU_LEE
	jp MENU_DESP
	org 5532h+1			; ESPERA (rotulos y records): tambien con el boton del joystick
	dw TECLA_SALTO2
	org 554Ch+1
	dw TECLA_SALTO2
	org 4150h			; MUSICA_HASTA_TECLA
	call MUS_BOT
	org 4D0Fh			; la C (sin uso) pasa a ser la D: dificultad
	db 02h
	org 4D10h+1
	dw DIF5
	org 79D4h			; MENU: guardaba y reponia la tabla de nombres (LDIRMV/LDIRVM) y rehacia la lista
	nop				; de casillas de E330h (PREPARA_LISTA_VRAM): esa lista ya no existe y alli hay
	nop				; codigo nuestro (SLOT y lo que sigue)
	nop
	org 79E3h
	nop
	nop
	nop
	nop
	nop
	nop
	org 79ECh			; MENU: 5 vidas (8 en Â«ten piedadÂ»)
	call VIDAS_I
	nop
	nop
	org 7A23h			; MENU: moscas a su sitio (y VIDAS_INFINITAS = 0)
	call MOSCAS_INI
	org 61C1h+1			; giro suavizado en las esquinas (ASISTE, version MSX1)
	dw A_DER
	org 620Bh+1
	dw A_IZQ
	org 6254h+1
	dw A_ABAJO
	org 62ACh+1
	dw A_ARRIBA
	org 7B2Fh			; dificultad: en Â«ten piedadÂ», sin moscas hasta la fase 10
	call MOSCAS_G
	org 7B32h			; BUCLE: CALL DESPLAZA_IZQ / CALL DESPLAZA_DER -> la camara que sigue a Humphrey
	call CAMARA
	nop
	nop
	nop
	org MIRA_BORDES			; (ya no pide los 12 pasos)
	ret
; RFAST (p38, Ruben: lentitud junto a las losetas electricas; va en 657Eh-65F6h, el resto de MIRA_BORDES y
; DESPLAZA_IZQ/DER, que ya no se usan). Las electricas cambian de color cada vuelta y se repintaban en tres rodajas
; de 8 px (hoja -> pagina 2 -> paginas 0 y 1): nueve ordenes del VDP por loseta y vuelta, y casi la mitad del tiempo
; esperando al VDP (vueltas de 12-13 cuadros en vez de 7). Si las tres columnas del bloque estan en el anillo y
; seguidas (sin dar la vuelta), una sola orden de 24 px. Z: hecho; NZ: por rodajas.
RFAST:
	call .tres
	ret nz
	call RPREP
	ld a,24
	ld (CBF+8),a			; NX = 24
.w:	di
	call CE_LIBRE
	jr z,.l
	ei
	nop
	jr .w
.l:	call .tres			; (otra vez, sin interrupciones: la ISR puede haber dado un hueco a otra columna)
	jr z,.va
	ei
	ret
.va:	ld hl,CBF
	call ORDEN
	xor a
	ret
.tres:	ld a,(RW)			; Z si RW AND 31 <= 29 y VCOL tiene RW, RW+1 y RW+2
	ld c,a
	and 31
	cp 30
	jr nc,.nz
	ld e,a
	ld d,0
	ld hl,VCOL
	add hl,de
	ld b,3
.t:	ld a,(hl)
	cp c
	ret nz
	inc hl
	inc c
	djnz .t
	xor a				; (Z: inc c dejaba NZ)
	ret
.nz:	or 1
	ret
; MARC_NUM (p38, Ruben: en «FASE nn» y «FASE TERMINADA» salian siempre 5 vidas): MARC_REP pone el marcador de la
; ROM (con sus cifras de fabrica) y MCACHE seguia creyendo pintadas las de la partida; se olvida MCACHE y se repintan
; puntos, vidas y baldosas con las rutinas del original (PINTA_PUNTOS / PINTA_VIDAS / PINTA_CONTADOR)
MARC_NUM:
	call ESPERA_CE
	ld hl,MCACHE
	ld b,32
.m:	ld (hl),0FFh
	inc hl
	djnz .m
	call 50AAh			; PINTA_PUNTOS
	call 50C6h			; PINTA_VIDAS
	jp 50D5h			; PINTA_CONTADOR
QUITA_T:				; (QUITA) por fase: enemigo que se quita siempre * 16 + el segundo (fases 1-10)
	db 25h,27h,31h,43h,43h,05h,37h,58h,25h,24h	; fases 1-10
	db 23h,14h,53h,25h,46h,36h,28h,54h,51h,87h	; fases 11-20
	db 06h,7Ah,31h,32h,78h,74h,59h,65h,51h,96h	; fases 21-30
FIN_RFAST:
	ASSERT FIN_RFAST <= 65F7h
	org 40BBh+1			; efectos 3-6: al acabar llamaban a GICINI (BIOS: calla los tres canales y rehace el
	dw SFX_FIN			; mezclador): la musica se cortaba un cuadro (p27). Ahora solo se calla el canal C
	org 40DEh+1
	dw SFX_FIN
	org 4101h+1
	dw SFX_FIN
	org 412Ah+1
	dw SFX_FIN
	org 6D36h			; ELECTRICOS: la loseta movil al empezar a pasar de casilla (p33: RIDESW)
	jp RIDESW
; (resto de L_6D36, ya sin usar: 6D39h-6D56h)
; PE_TILE (p36, Ruben: estrellas que cambian tras pasar la loseta): fallo del original. PREPARA_ELECTRICOS pone la
; loseta (20h) encima de la casilla de estrellas donde empieza y le da como «lo de debajo» 1Ch y 1Dh fijos: al irse,
; esa casilla volvia con otras estrellas. Ahora lo de debajo es la estrella que habia.
PE_TILE:
	ld l,(iy+3)
	ld h,(iy+4)
	ld a,(hl)
	sub 1Ch
	cp 3
	jr nc,.n
	add a,1Ch
	ld (ix+5),a
	ld (ix+6),a
.n:	ld (hl),20h
	ret
RPAR:	ds 6,0
FIN_6D:
	ASSERT FIN_6D <= 6D57h
	org 7AC6h+1			; EMPIEZA_VIDA: CALL PREPARA_ELECTRICOS (p33: y borra RPAR)
	dw RPAR_INI
	org 7E3Bh			; PREPARA_ELECTRICOS: la casilla donde empieza la loseta movil (p36: PE_TILE)
	call PE_TILE
	ds 5,0
	include "v120.inc"		; baldosa movil y teletransporte (version MSX1 v1.17d-v1.17i)
	org TECLA_DERECHA+1		; teclas: cursores y espacio (como la version de MSX1)
	db 08h
	org TECLA_DERECHA+6
	db 80h
	org TECLA_IZQUIERDA+1
	db 08h
	org TECLA_IZQUIERDA+6
	db 10h
	org TECLA_ABAJO+1
	db 08h
	org TECLA_ABAJO+6
	db 40h
	org TECLA_ARRIBA+1
	db 08h
	org TECLA_ARRIBA+6
	db 20h

; ------------------------------------------------------------------------------------------------- variables
	org 0F280h
VARS:
ROMSLOT: db 0
RAMSLOT: db 0
MODO:	db 0				; 0 = texto (ISR quieta), 1 = juego
FRAMES:	db 0
LASTV:	db 0
S:	dw 0				; X del mundo del borde izquierdo de la pantalla (scroll que se ve)
ST:	dw 0				; la que pide el juego
PAGV:	db 0
VISTA:	db 0
NFR:	db 0
HFR:	db 0FFh				; cuadro de Humphrey de esta vuelta (FFh = no esta)
HUMX:	dw 0				; X del mundo del sprite
HUMY:	db 0
HXP:	dw 0				; publicados para la ISR
HYP:	db 0
HFRP:	db 0FFh
SPRH:	db 0				; mitad de sprites que se ve (0/1)
SPRC:	db 0FFh,0FFh			; cuadro cargado en cada mitad
SPRPED:	db 0				; 1: cambiar de mitad en el proximo retrazado
NKT:	db 0
ANIM:	db 0				; firma del cuadro de las baldosas animadas
ANIMC:	db 0				; 1: ha cambiado esta vuelta
BANK:	db 0
KCOL:	db 0
WL:	dw 0
WR:	dw 0
EA:	dw 0
EOFF:	db 0
RING:	db 0
BC0:	dw 0
BC1:	dw 0
CPOS:	dw 0
MISS:	db 0				; claves que no estaban en la tabla (para depurar)
FACIL:	db 0				; 1 = Â«ten piedadÂ» (D en el menu)
MENUCTX: db 0				; 1 = pantallas del menu (fondo del menu), 0 = las de las fases (marcador)
TXTY0:	db Y0				; linea de la fila 0 de los textos
CURMAP:	dw 0				; colores del MSX1 -> paleta de la pantalla
STK:	ds 40				; pila del cargador
STKTOP:
SBUF	equ STK			; (despues de cargar el juego: un sprite de 32 bytes y una fila de la mosca)
T3	equ STK+32
VCOL:	ds 32
CBF:	ds 15				; orden del VDP del programa principal
STP:	dw 0				; ST publicado con HXP (para la X de Humphrey en pantalla)
MUS_ON:	db 0				; 1: suena el rag de la fase (musica.asm en el segmento 3 de la RAM)
MUS_REQ: db 0				; subcancion + 1 que hay que empezar en la proxima interrupcion
SFX_T:	db 0				; cuadros que el PSG es de los efectos del juego (la musica no lo escribe)
; MISR (H.TIMI): ISR5 y un cuadro de musica: el segmento 3 en la pagina 2 (con la pila alli: la del juego,
; PILA = 8852h, esta en la pagina 2) y la ROM (banco RAGS) en la pagina 1
MISR:	jp MISR2			; (p31: en el area C620h)
; MUS_PARA: sin musica (pantallas de texto, final) y PSG callado
MUS_PARA:
	ld hl,MCACHE			; el marcador se repinta entero al volver al juego
	ld b,32
.m:	ld (hl),0FFh
	inc hl
	djnz .m
	xor a
	ld (MUS_ON),a
	ld (MUS_REQ),a
	ld (SFX_T),a
	di
	ld b,3
	ld a,8
.v:	out (0A0h),a
	push af
	xor a
	out (0A1h),a
	pop af
	inc a
	djnz .v
	ret
; PON1: H en la ventana DE + A si 0 <= A < 6; sale con A + 1 (DE igual)
PON1:
	cp 6
	jr nc,.f
	push de
	push af
	add a,e
	ld e,a
	ld a,h
	ld (de),a
	pop af
	pop de
.f:	inc a
	ret
; PUBSPR (VUEL5, al publicar): el cambio de mitad de sprites pedido en esta vuelta, ya para la ISR
PUBSPR:
	ld hl,SPRPED
	bit 1,(hl)
	ret z
	ld (hl),1
	ret
; A_AIRE (A_COMUN en el salto; p32, Ruben: saltando hacia una esquina no se deslizaba). En el aire Humphrey va
; corrido (x - 10h, y - 8: dibujado en alto) y el juego mira las casillas desde su sombra (D_66E5, L_6689). ASISTE
; miraba si Humphrey estaba alineado con su propia y (alineada en el aire: «pared de verdad») pero los vecinos de la
; sombra: no se recolocaba nunca. Ahora recoloca la sombra (dos veces, como antes en el aire) y lo que se mueva se
; le suma a Humphrey. HL = HUMPHREY (X) o HUMPHREY+2 (Y); en la pila, el HL del juego.
A_AIRE:
	push hl
	ld de,D_66E5-HUMPHREY
	add hl,de			; la misma coordenada en la sombra
	ld e,(hl)
	inc hl
	ld d,(hl)
	dec hl
	push de				; la de antes (para Y solo cuenta el byte bajo)
	push hl
	call ASISTE
	pop hl
	push hl
	call ASISTE
	pop hl
	ld e,(hl)
	inc hl
	ld d,(hl)
	ex de,hl			; HL = nueva
	pop de				; DE = vieja
	pop bc				; BC = la de Humphrey
	push bc
	ld a,c
	cp low (HUMPHREY+2)
	jr nz,.x
	ld h,0				; (Y: un byte)
	ld d,h
.x:	call AJX			; DE = lo movido, en px (p38)
	pop hl				; la de Humphrey
	call AJN			; se le suma sin dejarla en un hueco (p38)
	pop hl
	xor a
	ret
FL_RESET:				; (v1.1, al repintar el menu: 4AB6h, 4BAAh y 4CC0h) la flecha se vuelve a pintar
	ld a,0FFh
	ld (M_DIB),a
	ret
FINVARS:
	ASSERT FINVARS <= 0F380h

; ------------------------------------------------------------------------------------------------- codigo
	org 0E4F0h
; CARGADOR: la ROM ha copiado C000h-F37Fh (aqui) y pone ROMSLOT/RAMSLOT; trae 4000h-BFFFh de los bancos IMGA/IMGB
CARGADOR:
	di
	ld sp,STKTOP
	ld a,IMGA_B
	ld (7000h),a			; (la pagina 1 aun es la ROM)
	ld a,(RAMSLOT)
	ld h,40h
	call ENASLT
	di
	ld hl,8000h
	ld de,4000h
	ld bc,4000h
	ldir
	ld a,(ROMSLOT)
	ld h,40h
	call ENASLT
	di
	ld a,IMGB_B
	ld (6000h),a
	ld a,(RAMSLOT)
	ld h,80h
	call ENASLT
	di
	ld hl,4000h
	ld de,8000h
	ld bc,4000h
	ldir
	ld a,(RAMSLOT)
	ld h,40h
	call ENASLT
	di
	jp INICIO5

; ------------------------------------------------------------------------------------------------- VDP
REG:					; registro C = A (con DI fuera; conserva A)
	out (99h),a
	push af
	ld a,c
	or 80h
	out (99h),a
	pop af
	ret
REGD:					; lo mismo, con DI/EI
	di
	call REG
	ei
	ret
; SETW: escribir en la VRAM desde B * 4000h + HL (HL < 4000h). Con DI fuera.
SETW:
	ld a,b
	out (99h),a
	ld a,80h+14
	out (99h),a
	ld a,l
	out (99h),a
	ld a,h
	and 3Fh
	or 40h
	out (99h),a
	ret
; LINEA_A: B = R#14, HL = direccion para la pagina D y la linea E, byte C
LINEA_A:
	ld h,e
	ld l,0
	srl h
	rr l				; HL = linea * 128
	ld a,c
	add a,l
	ld l,a
	ld a,d
	add a,a				; pagina * 2
	bit 6,h
	jr z,.b
	inc a
	res 6,h
.b:	ld b,a
	ret
; CE_LIBRE: NZ si el VDP sigue con una orden (con DI fuera)
CE_LIBRE:
	ld a,2
	out (99h),a
	ld a,8Fh
	out (99h),a
	in a,(99h)
	push af
	xor a
	out (99h),a
	ld a,8Fh
	out (99h),a
	pop af
	and 1
	ret
; ORDEN: lanza los 15 registros de HL cuando el VDP este libre (comprobar y lanzar sin interrupciones)
ORDEN:
	di
	call CE_LIBRE
	jr z,.ya
	ld a,(EN_ISR)
	or a
	jr nz,.isr			; (en la ISR se espera sin interrupciones...
	ei
	nop
	jr ORDEN
.isr:	call LINEA5			; ... pero si llega la linea del marcador, se hace aqui el cambio)
	jr ORDEN
.ya:
	ld a,32
	out (99h),a
	ld a,80h+17
	out (99h),a
	ld bc,0F9Bh
	otir
	ld a,(EN_ISR)
	or a
	ret nz
	ei
	ret
ESPERA_CE:
	di
	call CE_LIBRE
	ei
	jr nz,ESPERA_CE
	ret
; RELLENA: HMMV de la pagina D, lineas E..E+L-1 (L en A), con el byte C
RELLENA:
	ld (CBF+10),a
	xor a
	ld (CBF+11),a
	ld (CBF+4),a
	ld (CBF+5),a
	ld (CBF+8),a
	ld (CBF+13),a
	inc a
	ld (CBF+9),a			; NX = 256
	ld a,e
	ld (CBF+6),a
	ld a,d
	ld (CBF+7),a
	ld a,c
	ld (CBF+12),a
	ld a,0C0h
	ld (CBF+14),a
	ld hl,CBF
	jp ORDEN
; PALETA: 32 bytes desde HL (en RAM)
PALETA:
	di
	xor a
	out (99h),a
	ld a,80h+16
	out (99h),a
	ld bc,209Ah
	otir
	ei
	ret

; ------------------------------------------------------------------------------------------------- figuras
; FIG5 (en 746Ch): IX = figura con su grafico elegido. Humphrey (o su copia del salto) va en sprites; el resto se
; apunta en FR para pintarlo en VUEL5. X del mundo = X + 24 * (desplazamiento / 4); linea = Y + 4.
FIG5:
	ld a,(ix+12)
	and 7Fh
	ld c,a
	cp 0Ah
	jr z,.pinta
	cp 0Bh
	jr z,.pinta
	push ix
	pop hl
	ld de,HUMPHREY
	or a
	sbc hl,de
	jr z,.hum
	push ix
	pop hl
	ld de,D_66E5
	or a
	sbc hl,de
	jr nz,.pinta
.hum:	ld a,c
	cp 0Fh				; 0Fh-11h: el humo al morir (fijas, en el fondo como los enemigos)
	jr c,.hum2
	cp 12h
	jr c,.pinta
	ret
.hum2:
	ld hl,FIGH
	ld e,c
	ld d,0
	add hl,de
	ld a,(hl)
	cp 0FFh
	ret z
	ld b,a				; cuadro
	call XMUNDO			; HL = X del mundo
	ld a,c
	or a
	jr nz,.nolado
	ld a,(ix+4)			; de lado: la copia que toca (X AND 6) y la X alineada a 8 como el original
	and 6
	rra
	add a,b
	ld b,a
	ld a,l
	and 0F8h
	ld l,a
	ld a,(0B43Ch+HOFF)		; volteado en su sitio por VOLTEA_FIGURA?
	cp HVAL
	jr z,.nolado
	ld a,b
	add a,3
	ld b,a
.nolado:
	ld (HUMX),hl
	ld a,b
	ld (HFR),a
	ld a,(ix+3)
	add a,4
	ld (HUMY),a
	ret
.pinta:
	ld hl,FIGCEL
	ld e,c
	ld d,0
	add hl,de
	ld a,(hl)
	cp 0FFh
	ret z
	ld b,a
	ld a,c				; enemigos con la figura 12h/13h (+4k): f0 y f1 alternos (ANIMT)
	sub 12h
	cp 10h
	jr nc,.ya
	and 2
	jr nz,.ya
	ld a,(ANIMT)
	and 1
	add a,b
	ld b,a
.ya:
	ld a,(NFR)
	cp 16
	ret nc
	inc a
	ld (NFR),a
	dec a
	add a,a
	add a,a
	ld e,a
	ld d,0
	ld hl,FR
	add hl,de
	ld (hl),b
	inc hl
	push hl
	call XMUNDO
	ex de,hl
	pop hl
	ld (hl),e
	inc hl
	ld (hl),d
	inc hl
	ld a,(ix+3)
	add a,4
	ld (hl),a
	ret
XMUNDO:					; HL = X + 24 * (DESPLAZAMIENTO / 4)
	ld hl,(DESPLAZAMIENTO)
	srl h
	rr l
	srl h
	rr l
	ld d,h
	ld e,l
	add hl,hl
	add hl,de			; x 3
	add hl,hl
	add hl,hl
	add hl,hl			; x 24
	ld e,(ix+4)
	ld d,(ix+5)
	add hl,de
	ret
; figura del juego -> cuadro de Humphrey (FFh = no es suyo). 0 = de lado (0-2, volteado 3-5)
FIGH:	db 0,7,6,8,10,9,11,12,13,14,0FFh,0FFh,17,16,15,0FFh

; ------------------------------------------------------------------------------------------------- decorado
; STGT: ST = la X del mundo del borde de la pantalla que pide el juego. En el original la columna 0 de la pantalla es
; la casilla 0 de la lista de E330h, donde DIBUJA_DECORADO pone el bloque k + 1 menos j casillas (k = desp / 4,
; j = desp AND 3): X = 24k + 8j + 24. Aqui, 8 px antes (lo que tapa la mascara): 24k + 8j + 16. (Las figuras: su X
; de pantalla es X - 24 - 8j, o sea X del mundo = X + 24k.)
STGT:
	ld hl,(DESPLAZAMIENTO)
	ld a,l
	and 3
	add a,a
	add a,a
	add a,a
	add a,16
	push af
	srl h
	rr l
	srl h
	rr l
	ld d,h
	ld e,l
	add hl,hl
	add hl,de
	add hl,hl
	add hl,hl
	add hl,hl
	pop af
	ld e,a
	ld d,0
	add hl,de
	ld (ST),hl
	ret
; DECO5 (DIBUJA_DECORADO): una vez por vuelta
DECO5:
	push ix
	push iy
	call DECO5_
	pop iy
	pop ix
	ret
DECO5_:
	call SYNC			; (p24: ST lo lleva CAMARA; aqui solo si el juego ha cambiado DESPLAZAMIENTO)
	call RIDECHK
	call ANIMA_F
	call MODOF
	jp z,REDIBUJA
	ld hl,(ST)			; salto grande (teletransporte, vida nueva): se rehace todo
	ld de,(S)
	or a
	sbc hl,de
	jr nc,.pos
	ex de,hl
	ld hl,0
	or a
	sbc hl,de
.pos:	ld de,97
	or a
	sbc hl,de
	jp nc,REDIBUJA
	; bloques desde min(S, ST) - 24 hasta max(S, ST) + 280
	ld hl,(S)
	ld de,(ST)
	call MINMAX			; HL = min, DE = max
	call RANGO
	jp PASADA
; MINMAX: HL = menor y DE = mayor de HL y DE
MINMAX:
	push hl
	or a
	sbc hl,de
	pop hl
	ret c
	ex de,hl
	ret
; RANGO: columnas de bloque BC0 = (HL - 24) / 24 .. BC1 = (DE + 280) / 24 (0-63)
RANGO:
	push de
	ld de,-24
	add hl,de
	jr c,.p
	ld hl,0
.p:	call DIV24
	ld (BC0),a
	pop hl
	ld de,280
	add hl,de
	call DIV24
	cp 64
	jr c,.q
	ld a,63
.q:	ld (BC1),a
	ret
; ANIMA_F: ANIMC = 1 si ha cambiado el cuadro de las baldosas animadas (21h y 22h)
ANIMA_F:
	ld hl,0DF02h+9*21h
	ld b,18
	xor a
.s:	add a,(hl)
	rlca
	inc hl
	djnz .s
	ld hl,ANIM
	cp (hl)
	ld (hl),a
	ld a,0
	jr z,.n
	inc a
.n:	ld (ANIMC),a
	ret
; PASADA: los bloques de las columnas BC0..BC1, 7 filas
PASADA:
	ld a,(BC0)
.col:	ld c,a
	ld b,0
.fila:	push bc
	; pos = fila * 64 + col
	ld a,b
	rrca
	rrca
	ld l,a
	and 3
	ld h,a
	ld a,l
	and 0C0h
	or c
	ld l,a
	ld (CPOS),hl
	call BLOQUE
	pop bc
	inc b
	ld a,b
	cp 7
	jr nz,.fila
	ld a,c
	ld hl,BC1
	cp (hl)
	ret z
	inc a
	jr .col
; BLOQUE: el bloque CPOS; si cambio, busca su dibujo, lo pinta en la pagina 2 y lo apunta para la 0 y la 1
BLOQUE:
	ld hl,(CPOS)
	ld de,MAPA_D
	add hl,de
	ld a,(hl)			; tipo
	call RIDESUB			; (p23: la loseta que va en sprites, fuera del fondo)
	ld (BTIPO),a
	ld e,a
	ld d,0
	ld hl,0D550h
	add hl,de
	ld a,(hl)
	ld (BCOL),a			; color
	ld hl,(CPOS)
	ld de,CT
	add hl,de
	ld a,(BTIPO)
	cp (hl)
	jr nz,.cambia
	ld de,CC-CT
	add hl,de
	ld a,(BCOL)
	cp (hl)
	jr nz,.cambia
	ld a,(ANIMC)
	or a
	ret z
	ld a,(BTIPO)
	and 3Fh
	cp 21h
	jr z,.cambia
	cp 22h
	ret nz
.cambia:
	ld hl,(CPOS)
	ld de,CT
	add hl,de
	ld a,(BTIPO)
	ld (hl),a
	ld de,CC-CT
	add hl,de
	ld a,(BCOL)
	ld (hl),a
	call BUSCA			; A = hueco
	ld hl,(CPOS)
	ld de,SLOT
	add hl,de
	ld (hl),a
	ld a,(MODO)
	or a
	ret z				; (rehaciendo todo: lo pinta DIBCOL)
	; en la pagina 2, las rodajas cargadas
	call ROD_PAG2
	; y pendiente para las paginas 0 y 1
	ld hl,PEND0
	call APUNTA
	ld hl,PEND1
	; cae en APUNTA
APUNTA:					; anade CPOS a la lista HL (byte 0 = cuantos, hasta 31)
	jp APUNTA2			; (p34: sin repetidos y, si esta llena, se copia ya)
APUNTA_A:
	inc (hl)
	inc a
	add a,a
	ld e,a
	ld d,0
	add hl,de
	ld de,(CPOS)
	ld (hl),e
	inc hl
	ld (hl),d
	ret
BTIPO:	db 0
BCOL:	db 0
; BUSCA: A = hueco de la hoja con el bloque (9 casillas de DF02h + 9 * (tipo AND 3Fh), color BCOL)
BUSCA:
	ld a,(BTIPO)
	and 3Fh
	ld l,a
	ld h,0
	ld d,h
	ld e,l
	add hl,hl
	add hl,hl
	add hl,hl
	add hl,de
	ld de,0DF02h
	add hl,de
	ex de,hl			; DE = casillas
	ld ix,KT
	ld a,(NKT)
	or a
	jr z,.no
	ld b,a
.k:	ld a,(BCOL)
	cp (ix+9)
	jr nz,.sig
	push de
	push bc
	push ix
	pop hl
	ld b,9
.c:	ld a,(de)
	cp (hl)
	jr nz,.dif
	inc de
	inc hl
	djnz .c
.dif:	pop bc
	pop de
	jr z,.si
.sig:	push de
	ld de,11
	add ix,de
	pop de
	djnz .k
.no:	jp COMPON			; (bloque que no esta en las claves: la loseta movil a medio camino)
.si:	ld a,(ix+10)
	ret
; ROD_PAG2: pinta en la pagina 2 las rodajas (8 px) cargadas del bloque CPOS
ROD_PAG2:
	ld a,2
	ld (RPAG),a
	ld hl,ROD_SHEET
	ld (RFUN),hl
	jr RODAJAS
; ROD_COPIA: las copia de la pagina 2 a la pagina A
ROD_COPIA:
	ld (RPAG),a
	ld hl,ROD_P2
	ld (RFUN),hl
; RODAJAS: para i = 0..2: columna w = 3 * col + i; si VCOL[w AND 31] = w, RFUN(w, fila)
RODAJAS:
	ld hl,(CPOS)
	ld a,l
	and 3Fh
	ld c,a
	add a,a
	add a,c				; w = 3 * col
	ld (RW),a
	add hl,hl
	add hl,hl
	ld a,h				; fila
	ld (RFILA),a
	call RFAST			; (p38: el bloque entero de una vez si se puede)
	ret z
	ld b,3
.r:	push bc
	call RENANI			; (p38: columna fuera del anillo (fuera de la pantalla): ni preparar ni esperar al VDP)
	jr nz,.n
	call RPREP			; (p29: la orden se prepara antes, con interrupciones; con DI solo mirar y lanzar)
.w:	di				; VDP libre y sin interrupciones desde que se mira VCOL hasta que se lanza la orden:
	call CE_LIBRE			; si no, la ISR (ASEGURA) podia dar ese hueco del anillo a otra columna en medio
	jr z,.l				; y la rodaja vieja quedaba pintada encima (tira de 8 px de otro bloque)
	ei
	nop
	jr .w
.l:
	ld a,(RW)
	ld c,a
	and 31
	ld e,a
	ld d,0
	ld hl,VCOL
	add hl,de
	ld a,(hl)
	cp c
	jr nz,.n
	ld hl,CBF
	call ORDEN
	jr .n
.n:	ei
	ld hl,RW
	inc (hl)
	pop bc
	djnz .r
	ret
RENANI:					; Z si VCOL[RW AND 31] = RW
	ld a,(RW)
	ld c,a
	and 31
	ld e,a
	ld d,0
	ld hl,VCOL
	add hl,de
	ld a,(hl)
	cp c
	ret
RW:	db 0
RFILA:	db 0
RPAG:	db 0
RFUN:	dw 0
; ROD_SHEET: rodaja RW del bloque (hueco SLOT[CPOS]) de la hoja a la pagina 2. ROD_P2: de la 2 a la RPAG.
ROD_SHEET:
	ld hl,(CPOS)
	ld de,SLOT
	add hl,de
	ld a,(hl)
	ld b,a
	ld a,(RW)
	call SX_SLOT			; A = SX, C = SY
	ld (CBF+0),a
	ld a,c
	ld (CBF+2),a
	ld a,3
	ld (CBF+3),a
	jr ROD_DEST
ROD_P2:
	ld a,(RW)
	and 31
	add a,a
	add a,a
	add a,a
	ld (CBF+0),a
	ld a,(RFILA)
	call LIN_FILA
	ld (CBF+2),a
	ld a,2
	ld (CBF+3),a
ROD_DEST:
	ld a,(RW)
	and 31
	add a,a
	add a,a
	add a,a
	ld (CBF+4),a
	ld a,(RFILA)
	call LIN_FILA
	ld (CBF+6),a
	ld a,(RPAG)
	ld (CBF+7),a
	ld hl,8
	ld (CBF+8),hl
	ld l,24
	ld (CBF+10),hl
	xor a
	ld (CBF+1),a
	ld (CBF+5),a
	ld (CBF+12),a
	ld (CBF+13),a
	ld a,0D0h
	ld (CBF+14),a
	jp ROD_LANZA
LIN_FILA:				; A = Y0 + 24 * fila
	ld c,a
	add a,a
	add a,c
	add a,a
	add a,a
	add a,a
	add a,Y0
	ret
; DIBCOL_I (ISR) / DIBCOL (programa): la columna de mundo A (21 * 8 px) en la pagina 2 (7 rodajas desde la hoja)
; y de alli a las paginas 0 y 1. Usa CBI (ISR) o CBF (programa) segun CBX.
DIBCOL:
	ld (KCOL),a
	ld (RW),a
	ld b,0
.f:	push bc
	ld a,b
	ld (RFILA),a
	; CPOS = fila * 64 + columna de bloque
	ld a,(KCOL)
	call DIV3
	ld c,a
	ld a,(RFILA)
	rrca
	rrca
	ld l,a
	and 3
	ld h,a
	ld a,l
	and 0C0h
	or c
	ld l,a
	ld (CPOS),hl
	ld a,2
	ld (RPAG),a
	call ROD_SHEET
	pop bc
	inc b
	ld a,b
	cp 7
	jr nz,.f
	ld a,(KCOL)
	and 31
	add a,a
	add a,a
	add a,a
	ld (CBF+0),a
	ld (CBF+4),a
	ld a,Y0
	ld (CBF+2),a
	ld (CBF+6),a
	ld a,2
	ld (CBF+3),a
	ld hl,168
	ld (CBF+10),hl
	xor a
	ld (CBF+7),a
	ld hl,CBF
	call ORDEN
	ld a,1
	ld (CBF+7),a
	ld hl,CBF
	call ORDEN
	ld a,(KCOL)
	ld c,a
	and 31
	ld e,a
	ld d,0
	ld hl,VCOL
	add hl,de
	ld (hl),c
	ret
DIV3:					; A = A / 3
	ld b,-1
.d:	inc b
	sub 3
	jr nc,.d
	ld a,b
	ret

; REDIBUJA: todo el decorado de nuevo para ST (entrada al juego, vida nueva, teletransporte)
REDIBUJA:
	xor a
	ld (MODO),a			; la ISR no toca nada mientras
	call APAGA
	ld hl,(ST)
	ld (S),hl
	ld a,0FFh
	ld hl,VCOL
	ld b,32
.v:	ld (hl),a
	inc hl
	djnz .v
	ld hl,CT			; todos los bloques por mirar
	ld de,CT+1
	ld bc,448*2-1
	ld (hl),0FFh
	ldir
	xor a
	ld (PEND0),a
	ld (PEND1),a
	ld hl,OLD0
	ld b,64
.o:	ld (hl),a
	inc hl
	djnz .o
	ld (NFR),a
	ld hl,(S)
	ld d,h
	ld e,l
	call RANGO
	call PASADA
	; las 32 columnas
	ld hl,(S)
	srl h
	rr l
	srl h
	rr l
	srl h
	rr l
	ld a,l
	ld b,32
.c:	push bc
	push af
	call DIBCOL
	pop af
	inc a
	pop bc
	djnz .c
	; modo de juego
	ld hl,PAL_J
	call PALETA
	di
	ld a,1Fh
	ld c,2
	call REG
	ld a,(0F3DFh)
	or 10h				; aviso de linea (marcador)
	ld (0F3DFh),a
	ld c,0
	call REG
	ld a,MLIN-7			; (el cambio llega 2 lineas despues del aviso, a veces hasta 7: la franja negra 180-185)
	ld c,19
	call REG
	xor a
	ld (PAGV),a
	ld (VISTA),a
	inc a
	ld (MODO),a
	ei
	halt
	jp ENCIENDE
APAGA:
	ld a,(0F3E0h)
	and 0BFh
	ld c,1
	jp REGD
ENCIENDE:
	ld a,(0F3E0h)
	or 40h
	ld c,1
	jp REGD

; ------------------------------------------------------------------------------------------------- volcado
; VUEL5 (VUELCA_VRAM): una vez por vuelta
VUEL5:
	push ix
	push iy
	call VUEL5_
	pop iy
	pop ix
	ret
VUEL5_:
	ld a,(MODO)
	or a
	jr nz,.juego
	xor a
	ld (NFR),a
	ret
.juego:
.flip:	ld a,(VISTA)			; el cambio de pagina anterior ya se ha hecho
	ld hl,PAGV
	cp (hl)
	jr z,.ok
	halt
	jr .flip
.ok:	xor 1
	ld (PAGH),a
	; bloques pendientes de esta pagina
	ld hl,PEND0
	or a
	jr z,.p0
	ld hl,PEND1
.p0:	ld a,(hl)
	ld (hl),0
	or a
	jr z,.borra
	ld b,a
	inc hl
	inc hl
.pe:	push bc
	ld e,(hl)
	inc hl
	ld d,(hl)
	inc hl
	push hl
	ld (CPOS),de
	ld a,(PAGH)
	call ROD_COPIA
	pop hl
	pop bc
	djnz .pe
.borra:	; figuras de hace dos vueltas en esta pagina
	ld hl,OLD0
	ld a,(PAGH)
	or a
	jr z,.o0
	ld hl,OLD1
.o0:	ld (OLDP),hl
	ld b,16
.b:	push bc
	ld a,(hl)
	or a
	jr z,.nb
	ld (hl),0
	dec a
	ld c,a				; (se guardo X + 1 para que 0 signifique vacio)
	inc hl
	ld a,(hl)
	dec hl
	push hl
	call BORRA
	pop hl
.nb:	inc hl
	inc hl
	pop bc
	djnz .b
	; ventana del mundo que se vera (para que nada pintado de la vuelta al anillo)
	call VENTANA
	; figuras nuevas
	ld a,(NFR)
	or a
	jr z,.hum
	ld b,a
	ld ix,FR
	ld iy,(OLDP)
.f:	push bc
	call PINTA1
	ld de,4
	add ix,de
	inc iy
	inc iy
	pop bc
	djnz .f
.hum:	call MOSCA_H			; (y NFR = 0)
	; Humphrey: si cambia de cuadro, a la mitad de sprites que no se ve
	ld a,(HFR)
	cp 0FFh
	jr z,.pub
	ld b,a
	ld a,(SPRH)
	xor 1
	ld e,a
	ld d,0
	ld hl,SPRC
	add hl,de
	ld a,(hl)
	cp b
	jr z,.cargado
	ld (hl),b
	ld a,e
	call SPR_CARGA5			; cuadro B en la mitad A (con el hueco de la mosca si le tapa)
.cargado:
	ld a,(SPRH)
	ld e,a
	ld d,0
	ld hl,SPRC
	add hl,de
	ld a,(HFR)
	cp (hl)
	jr z,.pub
	ld a,2				; (se cambia de mitad cuando se publique el cuadro, no antes)
	ld (SPRPED),a
.pub:	call ESPERA_CE
.ritmo:	ei				; ritmo: se ensena cada NMIN cuadros (la espera, despues de dibujar: si se
	ld a,(LASTV)			; esperase antes, lo que tarda el dibujo haria variar el paso)
	ld b,a
	ld a,(FRAMES)
	sub b
	call RITMO			; (NMIN cuadros; 8 con la loseta en sprites: el scroll, 1 px por cuadro justo)
	jr nc,.ya
	halt
	jr .ritmo
.ya:	ld a,(FRAMES)
	ld (LASTV),a
	call PRE2			; (p28: las cuentas, aun con interrupciones)
	ld hl,(ST)
	di
	ld (STP),hl
	call PUB2
	ld a,(HFR)
	ld (HFRP),a
	ld hl,(HUMX)
	ld (HXP),hl
	ld a,(HUMY)
	ld (HYP),a
	ld a,0FFh
	ld (HFR),a
	ld a,(PAGH)
	ld (PAGV),a			; la ISR la ensena en el proximo retrazado
	ei
	ret
PAGH:	db 0
OLDP:	dw 0
; VENTANA: WL = max(S + 6, primera columna entera cargada), WR = min(S + 258, fin de la ultima cargada)
VENTANA:
	ld hl,(S)
	ld de,6
	add hl,de
	ex de,hl
	ld hl,(S)
	ld bc,8
	add hl,bc
	ld a,l
	and 0F8h
	ld l,a
	call MAYOR
	ld (WL),hl
	ld hl,(S)
	ld de,258
	add hl,de
	ex de,hl
	ld hl,(S)
	ld bc,255
	add hl,bc
	ld a,l
	and 0F8h
	ld l,a
	ld bc,8
	add hl,bc
	call MINMAX
	ld (WR),hl
	ret
MAYOR:					; HL = el mayor de HL y DE
	call MINMAX
	ex de,hl
	ret
; BORRA: repone el decorado (pagina 2) en el hueco de 24x24 de X (VRAM) = C, linea A, de la pagina PAGH
BORRA:
	ld (CBF+2),a
	ld (CBF+6),a
	ld a,2
	ld (CBF+3),a
	ld a,(PAGH)
	ld (CBF+7),a
	ld a,c
	ld (CBF+0),a
	ld (CBF+4),a
	ld a,24
	ld (CBF+8),a
	ld (CBF+10),a
	ld a,0D0h
	ld (CBF+14),a
	ld a,1
	jp RECTW
; PINTA1: figura IX (casilla, X del mundo, linea); IY = su sitio en la lista de borrado
PINTA1:
	ld c,(ix+1)
	ld b,(ix+2)			; BC = X del mundo
	ld hl,(WL)
	or a
	sbc hl,bc
	jr nc,.wl
	ld h,b
	ld l,c
	jr .a
.wl:	ld hl,(WL)
.a:	ld (EA),hl
	ld hl,24
	add hl,bc
	ex de,hl
	ld hl,(WR)
	or a
	sbc hl,de
	jr c,.wr
	ex de,hl
	jr .b
.wr:	ld hl,(WR)
.b:	ld de,(EA)
	or a
	sbc hl,de
	ret c
	ret z
	ld a,l
	ld (CBF+8),a			; NX
	ld a,e
	sub c
	ld (EOFF),a
	ld a,e
	ld (CBF+4),a			; DX
	ld a,c
	inc a
	ld (iy+0),a			; borrado: X + 1 (0 = vacio)
	ld a,(ix+3)
	cp 180-24+1
	jr c,.y
	ld a,180-24
.y:	ld (iy+1),a
	ld (CBF+6),a
	ld a,(PAGH)
	ld (CBF+7),a
	; casilla de la figura en la pagina 3: X = (c mod 10) * 24, Y = (c / 10) * 24
	ld a,(ix+0)
	ld c,FIGY-24
.d:	ld b,a
	ld a,c
	add a,24
	ld c,a
	ld a,b
	sub 10
	jr nc,.d
	add a,10
	ld b,a
	add a,a
	add a,b
	add a,a
	add a,a
	add a,a
	ld b,a
	ld a,(EOFF)
	add a,b
	ld (CBF+0),a
	ld a,c
	ld (CBF+2),a
	ld a,3
	ld (CBF+3),a
	ld a,24
	ld (CBF+10),a
	ld a,98h			; LMMM con TIMP
	ld (CBF+14),a
	xor a
; RECTW: lanza CBF partiendola si cruza la X 255 -> 0 del anillo (A = 1: el origen tambien es el anillo)
RECTW:
	ld (RING),a
	xor a
	ld (CBF+1),a
	ld (CBF+5),a
	ld (CBF+9),a
	ld (CBF+11),a
	ld (CBF+12),a
	ld (CBF+13),a
	ld a,(CBF+4)
	ld c,a
	ld a,(CBF+8)
	add a,c
	jr nc,.una
	or a
	jr z,.una
	ld b,a
	ld a,(CBF+8)
	sub b
	ld (CBF+8),a
	push af
	push bc
	ld hl,CBF
	call ORDEN
	pop bc
	pop af
	ld c,a
	ld a,(RING)
	or a
	ld a,0
	jr nz,.sx
	ld a,(CBF+0)
	add a,c
.sx:	ld (CBF+0),a
	xor a
	ld (CBF+4),a
	ld a,b
	ld (CBF+8),a
.una:	ld hl,CBF
	jp ORDEN

; SPR_CARGA: el cuadro B de Humphrey a la mitad A de los sprites (patrones y colores, desde lo guardado en la VRAM)
SPR_CARGA:
	ld c,a
	ld a,b
	push bc
	call SPR_LIN
	pop bc
	ld (CBF+2),a			; SY
	ld a,d
	ld (CBF+3),a
	xor a
	ld (CBF+0),a
	ld (CBF+1),a
	ld (CBF+4),a
	ld (CBF+5),a
	ld (CBF+8),a
	ld (CBF+11),a
	ld (CBF+12),a
	ld (CBF+13),a
	inc a
	ld (CBF+9),a			; NX = 256
	ld a,c
	add a,a
	add a,c
	add a,a
	add a,SPRP
	ld (CBF+6),a			; DY = 224 + 6 * mitad
	ld a,3
	ld (CBF+7),a
	ld a,6
	ld (CBF+10),a			; NY = 6 (hasta 24 sprites: los del salto)
	ld a,0D0h
	ld (CBF+14),a
	push bc
	ld hl,CBF
	call ORDEN
	pop bc
	; colores: 384 bytes desde la pagina 2, linea 180 + 3 * cuadro -> 1F800h / 1FC00h (lineas 240 / 248)
	ld a,b
	add a,a
	add a,b
	add a,180
	ld (CBF+2),a
	ld a,2
	ld (CBF+3),a
	ld a,c
	add a,a
	add a,a
	add a,a
	add a,240
	ld (CBF+6),a
	ld a,3
	ld (CBF+10),a
	ld hl,CBF
	jp ORDEN

; SPR_LIN: cuadro A de Humphrey -> D = pagina (0/1) y A = linea donde esta guardado (212 + 3 * n; en la
; pagina 1 los cuadros 13 y 14, del salto, ocupan 6 lineas)
SPR_LIN:
	ld d,0
	cp 9
	jr c,.n
	sub 9
	inc d
	ld e,a
	cp 5
	jr c,.n2
	inc e
	cp 6
	jr c,.n2
	inc e
.n2:	ld a,e
.n:	ld e,a
	add a,a
	add a,e
	add a,212
	ret

; ------------------------------------------------------------------------------------------------- interrupciones
; ISR5 (H.TIMI, retrazado)
ISR5:
	ld hl,FRAMES
	inc (hl)
	ld a,(MODO)
	or a
	ret z
	ld a,2
	ld c,25
	call REG			; MSK
	ld a,(S)
	ld e,a
	and 7
	jr z,.cero
	ld d,a
	ld a,8
	sub d
	ld d,a
	ld a,e
	add a,8
	jr .pon
.cero:	ld d,0
	ld a,e
.pon:	rrca
	rrca
	rrca
	and 31
	ld c,26
	call REG
	ld a,d
	ld c,27
	call REG
	ld a,(PAGV)
	ld (VISTA),a
	or a
	ld a,1Fh
	jr z,.p0
	ld a,3Fh
.p0:	ld c,2
	call REG
	ld a,08h
	ld c,8
	call REG
	; sprites (SPRPED = 1: ya publicado, cambiar de mitad; 2 o FEh: aun no, VUEL5 lo publica con HXP)
	ld a,(SPRPED)
	dec a
	jr nz,.ns
	ld (SPRPED),a
	ld a,(SPRH)
	xor 1
	ld (SPRH),a
.ns:	ld a,(SPRH)
	or a
	ld a,0F7h
	jr z,.s5
	ld a,0FFh
.s5:	ld c,5
	call REG
	ld a,7
	out (99h),a
	ld a,80h+14
	out (99h),a
	xor a
	out (99h),a
	ld a,(SPRH)
	or a
	ld a,3Ah or 40h
	jr z,.sa
	ld a,3Eh or 40h
.sa:	out (99h),a
	ld a,(HFRP)
	cp 0FFh
	jr z,.nada
	ld hl,(HXP)
	ld de,(STP)			; (con el scroll al que va la pantalla, no por donde va: si no, al desplazarse
	or a				; Humphrey saltaba 8 px y volvia; asi el fondo se desliza y el no da botes)
	sbc hl,de
	call ROFFX			; (p23: en la loseta sin scroll, de pixel en pixel)
	ld e,l				; X en pantalla
	ld a,h
	or a
	jr nz,.nada			; (fuera de la pantalla)
	call ROFFY			; A = HYP - ROFY (p25: la loseta en vertical, de pixel en pixel)
	dec a
	ld d,a
	ld a,(SPRH)
	or a
	ld c,0
	jr z,.sb
	ld c,96				; (la mitad 1 empieza 6 lineas mas abajo: patron 96)
.sb:	ld hl,SPR_T
	ld b,12
	ld a,(HFRP)
	sub 13
	cp 2
	jr nc,.s
	ld hl,SPR_TJ			; salto: rejilla de 3 x 3
	ld b,NJ
.s:	ld a,(hl)
	add a,d
	out (98h),a
	inc hl
	ld a,(hl)
	add a,e
	out (98h),a
	inc hl
	ld a,c
	out (98h),a
	add a,4
	ld c,a
	xor a
	out (98h),a
	djnz .s
	ld a,(RIDEP)
	or a
	jr z,.nada
	ld a,(HFRP)
	sub 13
	cp 2
	call nc,TSPR
.nada:	ld a,216
	out (98h),a
	; el scroll persigue a ST a su velocidad (PASOS)
	ld hl,(ST)
	ld de,(S)
	or a
	sbc hl,de
	jr nz,.hay
	xor a
	ld (SACC),a
	ret
.hay:	call PASOS
	ld a,b
	or c
	ret z
.mueve:	ld hl,(S)
	add hl,bc
	push hl
	; columnas: la primera y la ultima que se veran
	ld de,8
	add hl,de
	call ASEGURA
	pop hl
	push hl
	ld de,255
	add hl,de
	call ASEGURA
	pop hl
	ld (S),hl
	ret
; ASEGURA: que la columna de la X del mundo HL este en el anillo (desde la ISR: guarda el estado del programa)
ASEGURA:
	srl h
	rr l
	srl h
	rr l
	srl h
	rr l
	ld a,l
	ld c,a
	and 31
	ld e,a
	ld d,0
	ld hl,VCOL
	add hl,de
	ld a,(hl)
	cp c
	ret z
	ld a,c
	ld (ICOL),a
	ld hl,CBF
	ld de,CBSAVE
	ld bc,15
	ldir
	ld hl,(CPOS)
	push hl
	ld a,(RW)
	ld h,a
	ld a,(RFILA)
	ld l,a
	push hl
	ld a,(RPAG)
	ld h,a
	ld a,(KCOL)
	ld l,a
	push hl
	ld hl,(RFUN)
	push hl
	ld a,1
	ld (EN_ISR),a
	ld a,(ICOL)
	call DIBCOL
	xor a
	ld (EN_ISR),a
	pop hl
	ld (RFUN),hl
	pop hl
	ld a,h
	ld (RPAG),a
	ld a,l
	ld (KCOL),a
	pop hl
	ld a,h
	ld (RW),a
	ld a,l
	ld (RFILA),a
	pop hl
	ld (CPOS),hl
	ld hl,CBSAVE
	ld de,CBF
	ld bc,15
	ldir
	ret
ICOL:	db 0
EN_ISR:	db 0
CBSAVE:	ds 15
SPR_T:	; (dY, dX) de los 12 sprites (patron = 4 * orden): por cuarto, dibujo y su CC; luego los cuatro del contorno
	db 0,0, 0,0, 16,0, 16,0, 0,16, 0,16, 16,16, 16,16
	db 0,0, 16,0, 0,16, 16,16

; LINEA5 (H.KEYI): al llegar a la linea MLIN-3, el marcador: sin scroll, sin mascara, sin sprites, color 0 solido
LINEA5:
	ld a,1
	out (99h),a
	ld a,8Fh
	out (99h),a
	in a,(99h)
	rra
	ld a,0
	out (99h),a
	ld a,8Fh
	out (99h),a
	ret nc
	xor a
	out (99h),a
	ld a,80h+26
	out (99h),a
	xor a
	out (99h),a
	ld a,80h+27
	out (99h),a
	xor a
	out (99h),a
	ld a,80h+25
	out (99h),a
	ld a,2Ah
	out (99h),a
	ld a,80h+8
	out (99h),a
	ret

; PREP5 (EMPIEZA_FASE: PREPARA_GRAFICOS) y CARGA_FASE: de la ROM (por la pagina 1, banco en 6000h) los bloques
; de la fase (claves a KT, dibujos a la pagina 3), las figuras (FIGCEL y dibujos). La pila sigue en la pagina 2.
PREP5:
	call PREPARA_GRAFICOS
	call QUITA			; Â«ten piedadÂ»: un enemigo menos en las fases 1-5
	call CARGA_FASE
	call TVRAM
	jp MASK_PREP
CARGA_FASE:
	push ix
	ld a,(FASE)			; (FASE esta en la pagina 1: antes de cambiarla)
	ld (CFASE),a
	di
	ld a,(ROMSLOT)
	ld h,40h
	call ENASLT
	ld a,IDXB
	ld (6000h),a
	ld a,(CFASE)
	add a,a
	add a,a
	ld l,a
	ld h,40h
	ld a,(hl)
	ld (RBANK),a
	inc hl
	ld e,(hl)
	inc hl
	ld d,(hl)
	ld (RPTR),de
	call RBYTE			; bloques
	ld (NKT),a
	ld (CNT),a
	xor a
	ld (CIDX),a
	ld ix,KT
.bl:	ld a,(CNT)
	or a
	jr z,.figs
	call RBYTE
	ld e,a
	call RBYTE
	ld d,a				; DE = dibujo
	push de
	ld b,10
	push ix
	pop hl
.k:	push bc
	push hl
	call RBYTE
	pop hl
	ld (hl),a
	inc hl
	pop bc
	djnz .k
	ld a,(CIDX)
	ld (hl),a			; hueco
	ld de,11
	add ix,de
	pop de
	ld a,(CIDX)			; hueco -> X, Y de la hoja (bloques desde la linea BLKY)
	ld c,BLKY
	call CELDA_XY
	call CELDA
	ld hl,CIDX
	inc (hl)
	ld hl,CNT
	dec (hl)
	jr .bl
.figs:	ld hl,FIGCEL
	ld b,42
.fc:	push bc
	push hl
	call RBYTE
	pop hl
	ld (hl),a
	inc hl
	pop bc
	djnz .fc
	call RBYTE
	ld (CNT),a
	xor a
	ld (CIDX),a
.fi:	ld a,(CNT)
	or a
	jr z,.fin
	call RBYTE
	ld e,a
	call RBYTE
	ld d,a
	ld a,(CIDX)
	ld c,FIGY
	call CELDA_XY
	call CELDA
	ld hl,CIDX
	inc (hl)
	ld hl,CNT
	dec (hl)
	jr .fi
.fin:	call TLEE
	ld a,(RAMSLOT)
	ld h,40h
	call ENASLT
	ei
	pop ix
	ret
RBANK:	db 0
CFASE:	db 0
RPTR:	dw 0
CNT:	db 0
CIDX:	db 0
CX:	db 0
CY:	db 0
; RBYTE: A = siguiente byte del registro de la fase (banco RBANK, en la pagina 1)
RBYTE:
	ld a,(RBANK)
	ld (6000h),a
	ld hl,(RPTR)
	ld a,(hl)
	inc hl
	ld (RPTR),hl
	ret
; CELDA_XY: hueco A -> CX = (A mod 10) * 24, CY = C + (A / 10) * 24
CELDA_XY:
	sub 10
	jr c,.f
	ld b,a
	ld a,c
	add a,24
	ld c,a
	ld a,b
	jr CELDA_XY
.f:	add a,10
	ld b,a
	add a,a
	add a,b
	add a,a
	add a,a
	add a,a
	ld (CX),a
	ld a,c
	ld (CY),a
	ret
; CELDA: el dibujo DE (24x24, 288 bytes en la ROM: banco CELB + DE / 56) a la pagina 3, (CX, CY)
CELDA:
	ex de,hl
	ld a,CELB
.b:	ld de,56
	or a
	sbc hl,de
	jr c,.r
	inc a
	jr .b
.r:	add hl,de
	ld (6000h),a
	ld d,h
	ld e,l
	add hl,hl
	add hl,hl
	add hl,hl
	add hl,de			; x 9
	add hl,hl
	add hl,hl
	add hl,hl
	add hl,hl
	add hl,hl			; x 288
	ld de,4000h
	add hl,de
	ld a,(CY)
	ld e,a
	ld b,24
.l:	push bc
	push de
	push hl
	ld a,(CX)
	srl a
	ld c,a
	ld d,3
	call LINEA_A
	call SETW
	pop hl
	ld bc,0C98h
	otir
	pop de
	inc e
	pop bc
	djnz .l
	ret

	include "mejoras.inc"
AJX:					; HL = nueva, DE = vieja (en unidades del juego) -> DE = px movidos
	ld a,l
	xor e
	and 0E0h
	ld b,a
	ld a,h
	xor d
	or b
	ld b,a				; <> 0: ha cambiado de casilla (ASISTE solo cruza hacia arriba: 8 de mas)
	or a
	sbc hl,de
	ld a,b
	or a
	jr z,.k
	ld de,-8
	add hl,de
.k:	ex de,hl
	ret
AJN:					; (HL) += DE px; X 16 bits, Y (HUMPHREY+2) un byte; sin caer en 18h-1Fh
	ld a,l
	cp low (HUMPHREY+2)
	ld a,(hl)
	jr z,.y
	add a,e
	ld (hl),a
	inc hl
	ld a,(hl)
	adc a,d
	ld (hl),a
	dec hl
	ld a,(hl)
	and 1Fh
	cp 18h
	ret c
	bit 7,d
	jr nz,.m
	ld a,(hl)			; hacia arriba: a la casilla siguiente
	add a,8
	ld (hl),a
	ret nc
	inc hl
	inc (hl)
	ret
.y:	add a,e
	ld (hl),a
	and 1Fh
	cp 18h
	ret c
	bit 7,d
	jr nz,.m
	ld a,(hl)
	add a,8
	ld (hl),a
	ret
.m:	ld a,(hl)			; hacia abajo: al final de la casilla anterior
	sub 8
	ld (hl),a
	ret
; ROMVRAM: BC bytes de la ROM (banco A, HL en 4000h-7FFFh o mas alla) a la pagina 0 de la VRAM desde la linea D.
; PALROM: 32 bytes de la ROM a la paleta. La ROM, por la pagina 1 (en la pagina 3: aqui se puede).
ROMVRAM:
	push af
	push hl
	push bc
	ld e,d
	ld d,0
	ld c,0
	call LINEA_A
	di
	call SETW
	pop bc
	pop hl
	pop af
	call ROM_1
.l:	ld a,(hl)
	out (98h),a
	inc hl
	bit 7,h
	call nz,ROM_SIG
	dec bc
	ld a,b
	or c
	jr nz,.l
	jp RAM_1
PALROM:
	di
	push af
	xor a
	out (99h),a
	ld a,80h+16
	out (99h),a
	pop af
	call ROM_1
	ld b,32
.p:	ld a,(hl)
	out (9Ah),a
	inc hl
	bit 7,h
	call nz,ROM_SIG
	djnz .p
	jp RAM_1
ROM_1:					; la ROM en la pagina 1 con el banco A (HL se normaliza a 4000h-7FFFh)
	ld (RB1),a
	push hl
	push bc
	ld a,(ROMSLOT)
	ld h,40h
	call ENASLT
	di
	pop bc
	pop hl
.n:	bit 7,h
	jr z,.b
	res 7,h
	set 6,h
	ld a,(RB1)
	inc a
	ld (RB1),a
	jr .n
.b:	ld a,(RB1)
	ld (6000h),a
	ret
ROM_SIG:				; HL = 8000h: siguiente banco
	ld h,40h
	ld a,(RB1)
	inc a
	ld (RB1),a
	ld (6000h),a
	ret
RAM_1:
	ld a,(RAMSLOT)
	ld h,40h
	call ENASLT
	ei
	ret
RB1:	db 0
PAL_J:	ds 32				; paleta del juego (la pone el arranque)
; (v1.1) variables del menu con cursor (aqui, por sitio)
M_Y:		db 44, 61, 77, 110, 126	; lineas de TECLADO, JOYSTICK, DIFICULTAD, EMPEZAR y REEMPEZAR
M_CUR:		db 3
M_DIB:		db 0FFh
M_CNT:		db 1
M_ANT:		db 7
M_SRC:		db 0
FL_C:		db 0
FIN_CODIGO:
	ASSERT FIN_CODIGO <= VARS


; ------------------------------------------------------------------------------------------------- en huecos del original
	org 75D3h			; resto de DIBUJA_FIGURA (ya no compone; L_7979 pone a 0 75A1h + 7k, k = 0-7, hasta 75D2h), hasta 77B5h
; ------------------------------------------------------------------------------------------------- pantalla de texto
; BORRA5 (BORRA_PANTALLA): pantalla de texto en la pagina 0: decorado a negro, sin scroll ni sprites; el
; marcador sigue. Las letras salen en sus filas (12 + 8 * fila).
BORRA5:
	ld a,(MENUCTX)			; fases: borrar la pagina 0 ANTES de quitar el scroll y ensenarla (si no, se veia
	or a				; un instante el decorado de la pagina 0 sin desplazar)
	jr nz,.txt
	ld a,(MODO)			; en juego: la ISR sigue poniendo el scroll de la pagina que se ve (con MODO = 0, la
	or a				; linea del marcador lo dejaba a 0 y se veia el decorado corrido: «se desplaza a la
	jr z,.cl			; izquierda»), pero quieto: ST = S (y sin columnas nuevas)
	ld hl,(S)
	ld (ST),hl
.cl:	ld de,0000h
	ld a,180
	ld c,11h
	call RELLENA
	call ESPERA_CE
.txt:	call MODO_TXT
	ld a,(MENUCTX)
	or a
	jr z,.fase
	; records, fin de partida: el fondo del menu (solo la barra de abajo), su paleta y sus colores de letra
	xor a
	ld c,7
	call REGD
	ld a,10
	ld (TXTY0),a
	ld hl,TXTMAP
	ld (CURMAP),hl
	call APAGA
	ld a,FONDO_B1
	ld hl,FONDO_A1+32
	ld bc,FONDO_L1-32
	ld d,0
	call ROMVRAM
	ld a,FONDO_B1
	ld hl,FONDO_A1
	call PALROM
	jp ENCIENDE
.fase:	ld a,1
	ld c,7
	call REGD			; borde = color 1 (negro del juego)
	ld a,Y0
	ld (TXTY0),a
	ld hl,LISO_T
	ld (CURMAP),hl
	ld hl,PAL_J			; (la primera vez sigue la paleta del menu)
	call PALETA
	ld de,0000h			; lineas 0-179 (las 0-11 tambien: las pantallas del menu las pintan)
	ld a,180
	ld c,11h
	call RELLENA
	jp MARC_REP			; (y ESPERA_CE: las letras van por la CPU, que acabe antes el borrado)
; CAR5: la letra de 8 bytes de HL en la casilla (D_55E9) = fila * 256 + columna * 8, color (D_55E8)
CAR5:
	push hl
	ld de,(D_55E9)
	ld a,d
	cp 22
	jr z,.marcador
	cp 21
	jp nc,.fin
	ld a,(MODO)
	or a
	jr nz,.fin
	ld a,(TXTY0)
	ld b,a
	ld a,d
	add a,a
	add a,a
	add a,a
	add a,b
	ld b,a
	ld a,(CDY)
	add a,b
	ld d,a				; linea
	ld a,(D_55E8)
	rrca
	rrca
	rrca
	rrca
	and 15
	call LISO_A
	ld (CFG),a
	ld a,(D_55E8)
	and 15
	call LISO_A
	ld (CBG),a
	ld a,(MENUCTX)
	or a
	jr z,.letra
	ld a,(TXTMAP+1)			; pantallas del menu: fondo negro siempre
	ld (CBG),a
	pop hl
	push hl
	push de
	ld de,CIFRAS+80			; cifras (las 10 primeras de CIFRAS): con el degradado del marcador
	or a
	sbc hl,de
	pop de
	jr nc,.letra
	pop hl
	push hl
	push ix				; (TABLA_RECORDS lleva su puntero en IX)
	ld ix,DEG8M
	ld b,0
	call LETRA_DG
	pop ix
	jr .fin
.letra:	pop hl
	push hl
	ld b,0				; pagina 0
	call LETRA
	jr .fin
.marcador:				; cifras del marcador: en las paginas 0 y 1, degradado por linea
	call MARC_IGUAL			; (solo si ha cambiado la cifra de esa columna)
	jr z,.fin
	ld d,MLIN+6
	ld a,1
	ld (CBG),a
	pop hl
	push hl
	ld b,0
	call LETRA_D
	pop hl
	push hl
	ld de,(D_55E9)
	ld d,MLIN+6
	ld b,1
	call LETRA_D
.fin:	pop hl
	ld hl,(D_55E9)
	ld de,8
	add hl,de
	ld (D_55E9),hl
	ret
CFG:	db 15
CBG:	db 1
; LETRA: 8 lineas desde HL en la pagina B, linea D, X = E, colores CFG/CBG. LETRA_D: con el degradado DEG8.
LETRA_D:
	push ix
	ld ix,DEG8
	call LETRA_DG
	pop ix
	ret
LETRA_DG:				; (IX = tabla del degradado)
	ld a,1
	jr LETRA_0
LETRA:
	xor a
LETRA_0:
	push ix
	ld (LDEG),a
	ld a,b
	ld (LPAG),a
	ld b,8
.l:	push bc
	push hl
	push de
	ld a,(LDEG)
	or a
	jr z,.c
	ld a,(ix+0)
	ld (CFG),a
.c:	ld c,e
	srl c				; byte
	ld e,d
	ld a,(LPAG)
	ld d,a
	push hl
	call LINEA_A
	di
	call SETW
	pop hl
	ld c,(hl)
	ld b,4
.p:	xor a
	sla c
	ld a,(CBG)
	jr nc,.a
	ld a,(CFG)
.a:	add a,a
	add a,a
	add a,a
	add a,a
	ld e,a
	sla c
	ld a,(CBG)
	jr nc,.b
	ld a,(CFG)
.b:	or e
	out (98h),a
	djnz .p
	ei
	pop de
	inc d
	pop hl
	inc hl
	inc ix
	pop bc
	djnz .l
	pop ix
	ret
LDEG:	db 0
LPAG:	db 0
DEG8:	db 15,11,11,11,9,9,9,8
DEG8M:	DEG8M_DATOS			; (el mismo degradado en la paleta del menu: build2.py)
LISO_A:					; color del MSX1 -> paleta de la pantalla (CURMAP)
	push hl
	ld hl,(CURMAP)
	add a,l
	ld l,a
	jr nc,.n
	inc h
.n:	ld a,(hl)
	pop hl
	ret
; PLACA5 (FIN_DESTELLO): la placa del logotipo del marcador es el color 0: su entrada de paleta toma el
; color de fondo que pedia el original (D_6FCA)
PLACA5:
	ld a,(D_6FCA)
	and 15
	add a,a
	ld e,a
	ld d,0
	ld hl,TMS_RGB
	add hl,de
	di
	xor a
	out (99h),a
	ld a,80h+16
	out (99h),a
	ld a,(hl)
	out (9Ah),a
	inc hl
	ld a,(hl)
	out (9Ah),a
	ei
	ret
TMS_RGB: db 00h,0, 00h,0, 11h,5, 33h,6, 17h,2, 27h,3, 51h,2, 27h,6, 71h,2, 73h,3, 61h,5, 64h,6, 11h,4, 65h,2, 55h,5, 77h,7

FIN_H1:
	ASSERT FIN_H1 <= 77B6h
	org 737Bh			; viejo DIBUJA_DECORADO, hasta 7434h
; INICIO5: lo que hacia ARRANQUE (sin la musica ni la pregunta B/N) y al menu del juego
INICIO5:
	di
	ld sp,PILA
	ld a,0C3h
	ld (H_TIMI),a
	ld hl,MISR
	ld (H_TIMI+1),hl
	ld (H_KEYI),a
	ld hl,LINEA5
	ld (H_KEYI+1),hl
	xor a
	ld (MODO),a
	ld (FASE),a
	ld (PAGV),a
	ld (VISTA),a
	ld (SPRH),a
	ld (SPRPED),a
	ld (FACIL),a
	ld a,0FFh
	ld (SPRC),a
	ld (SPRC+1),a
	ld (HFRP),a
	ld a,1
	ld (D_6579),a
	ld (MENUCTX),a
	call TABLA_ESPEJO
	ei
	jp MENU
; FIN_CTX / FASE_CTX: BORRA_PANTALLA con el fondo del menu (records, fin) o con el marcador (fases)
FIN_CTX:
	ld a,1
	db 0FEh				; (CP n: se come el XOR A)
FASE_CTX:
	xor a
	ld (MENUCTX),a
	jp BORRA5
; MENU5 (PANTALLA_MENU): la pantalla del menu y sus filas segun la opcion marcada (MARCA_OPCION pone 05h en la
; elegida) y la dificultad
MENU5:
	ld a,1
	ld (MENUCTX),a
	call MODO_TXT
	xor a
	ld c,7
	call REGD			; borde = color 0 (el negro de la paleta del menu)
	ld a,10
	ld (TXTY0),a
	ld hl,TXTMAP
	ld (CURMAP),hl
	call APAGA
	ld a,P_MENU_B1
	ld hl,P_MENU_A1+32
	ld bc,P_MENU_L1-32
	ld d,0
	call ROMVRAM
	ld a,P_MENU_B1
	ld hl,P_MENU_A1
	call PALROM
	call FILAS_MENU
	jp ENCIENDE
; MUS_FASE (7A57h, al empezar la fase): el rag de la fase, (FASE mod 10) + 1 = subcancion + 1
MUS_FASE:
	ld a,(FASE)
.m:	cp 10
	jr c,.k
	sub 10
	jr .m
.k:	inc a
	ld (MUS_REQ),a
	ld a,1
	ld (MUS_ON),a
	xor a
	ld (D_6F20),a
	ret
AUTO_TEC:				; (v1.1, AUTO_CTRL) se confirmo con la barra y el control era el joystick
	or a
	ret nz
	call PON_TECLAS
	db 80h,08h,10h,08h,40h,08h,20h,08h,01h,08h	; cursores y barra (como MODO_TECLADO, 4ABFh)
	ld bc,D_4A24
	jp AUTO_COL
FIN_H2:
	ASSERT FIN_H2 <= 7435h

	org 7296h			; resto de la vieja VUELCA_VRAM (7293h: JP VUEL5), hasta 7378h (D_7379 lo escribe BUCLE)
FILAS_MENU:
	ld a,(D_4A24)
	ld d,8*4+10
	ld hl,F_T
	call FILA_M
	ld a,(D_4A32)
	ld d,8*6+10
	ld hl,F_J
	call FILA_M
DIF_FILA:
	ld a,(FACIL)
	add a,4				; (FACIL = 1 -> 5: la primera de F_D, Â«ten piedadÂ»)
	ld hl,F_D
	ld d,88				; (p41: sin la fila de «redefinir», todo 16 lineas mas arriba)
FILA_M:					; A = color de la opcion (05h = marcada: la primera; si no, la segunda), HL = tabla, D = linea
	cp 5
	jr z,.m
	ld bc,5
	add hl,bc
.m:	ld a,(hl)			; banco
	inc hl
	ld c,(hl)
	inc hl
	ld b,(hl)
	inc hl
	push bc				; direccion
	ld c,(hl)
	inc hl
	ld b,(hl)			; bytes
	pop hl
	jp ROMVRAM
F_T:	db ST_B_B1 : dw ST_B_A1, ST_B_L1 : db ST_W_B1 : dw ST_W_A1, ST_W_L1
F_J:	db SJ_B_B1 : dw SJ_B_A1, SJ_B_L1 : db SJ_W_B1 : dw SJ_W_A1, SJ_W_L1
F_D:	db MENU_P_B1 : dw MENU_P_A1, MENU_P_L1 : db MENU_N_B1 : dw MENU_N_A1, MENU_N_L1
; DIF5 (la D en OPCIONES_MENU): cambia la dificultad, repinta su fila y espera a que se suelte
DIF5:
	ld a,(FACIL)
	xor 1
	ld (FACIL),a
	call DIF_FILA
.s:	ld a,3
	call SNSMAT
	and 2
	jr z,.s
	jp L_4CC6
; MODO_TXT: pantalla fija en la pagina 0: sin scroll, sin mascara, sin sprites, sin aviso de linea; la ISR quieta
MODO_TXT:
	call MUS_PARA
	xor a
	ld (MODO),a
	di
	ld c,26
	call REG
	ld c,27
	call REG
	ld c,25
	call REG
	ld a,1Fh
	ld c,2
	call REG
	ld a,2Ah
	ld c,8
	call REG			; sin sprites, color 0 solido (en las pantallas del menu es el negro)
	ld a,(0F3DFh)
	and 0EFh			; sin aviso de linea
	ld (0F3DFh),a
	ld c,0
	call REG
	ei
	ret
; FINAL5: la pantalla final (Humphrey celebrandolo, con el texto del original), las dos melodias y al fin de
; partida (GAME OVER y records), como el original
FINAL5:
	ld a,1
	ld (MENUCTX),a
	call MODO_TXT
	xor a
	ld c,7
	call REGD
	call APAGA
	ld a,P_FINAL_B1
	ld hl,P_FINAL_A1+32
	ld bc,P_FINAL_L1-32
	ld d,0
	call ROMVRAM
	ld a,P_FINAL_B1
	ld hl,P_FINAL_A1
	call PALROM
	call ENCIENDE
	call L_7C8A
	jp FIN_PARTIDA
AUTO_COLJ:				; (v1.1) la opcion de control marcada en el menu: JOYSTICK
	ld bc,D_4A32
AUTO_COL:				; (BC)
	ld a,7
	ld (D_4A24),a
	ld (D_4A32),a
	ld a,5
	ld (bc),a
	ret
FIN_H3:
	ASSERT FIN_H3 <= 7379h

	savebin "imagen.bin",4000h,0B380h
