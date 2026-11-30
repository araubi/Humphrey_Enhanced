; Humphrey turbo: parches sobre humphrey.asm (codigo propio, 5-11-2026).
; Ensamblar: sjasmplus turbo.asm  -> humphrey_turbo.bin (imagen 4000h-E28Fh, como el bloque 7 de la cinta)
;
; El original rehace en cada vuelta las 756 casillas de la lista de E330h (DIBUJA_DECORADO, 737Bh) y
; manda a la VRAM las 672 visibles (VUELCA_VRAM, 7293h): unos 117 de los 179 ms de cada vuelta.
;
; 1. DECORADO_T (en lugar de 737Bh): el decorado son 7x12 bloques de 3x3 casillas. De cada bloque se
;    guarda la baldosa del mapa (KEYM) y su color (KEYC). Solo se rehace si cambia alguno, si una
;    figura lo piso (VUELCA_T pone 04h en KEYC: ningun color real tiene el bit 2), si es una baldosa
;    animada (21h y 22h, ANIMA_COLORES)
;    o si cambio el desplazamiento o se rehizo la lista (TODO). Al rehacer una casilla compara el
;    patron nuevo con el que tenia: el byte de salto de la casilla pasa a 89h si cambio y 88h si no.
; 2. VUELCA_T (en lugar de 7293h): manda el color si el bit 2 esta a 0 (como el original) y el patron
;    solo si la casilla esta a 89h, es fin de fila o tiene figura (patron fuera de D700h-DEFFh).
;    Despues deja la casilla a 88h y el bit 2 a 1 (ya esta en la VRAM).
; La imagen que queda en la VRAM es la misma que con el volcado completo (comprobado en openMSX
; con herramientas/comprueba_vram.py).
;
; Memoria: KEYM/KEYC en F270h-F317h (RAM de los menus; se rellenan solas). Tabla, LIMITA y ASISTE en 84DCh-85FBh
; (el bufer de figuras acaba en 84DBh y el cargador empieza en 85FCh).
; Codigo en 7293h-7378h (vieja VUELCA), 737Bh-7434h (viejo decorado), 86EAh-878Eh (herramientas
; del cargador que no se ejecutan al cargar), 4DB2h y 4F9Dh (codigo muerto de Spectrum).

	device zxspectrum48
	define TURBO
	include "humphrey.asm"

CLIKSW	equ 0F3DBh		; variables de la BIOS
JIFFY	equ 0FC9Eh
KEYM	equ 0F270h		; 84 bytes: baldosa del mapa de cada bloque. F270h-F37Fh: el juego solo la usa en
				; los menus (y despues se rehace todo). OJO: EF54h-F26Fh NO es libre: cuando una figura
				; llega abajo, DIBUJA_FIGURA escribe mas alla del final de la lista de casillas.
KEYC	equ KEYM+84		; 84: su color (IX apunta aqui)
DIV3	equ 84DCh		; 35: n/3 (en la imagen)
LIMITA	equ DIV3+35		; codigo, hasta 85FBh

; ------------------------------------------------------------------------------------------------
; Parches en el juego
	org PREPARA_LISTA_VRAM
	call INVALIDA			; en lugar de LD HL,4000h: al rehacer la lista, rehacer todo
	org 7AD8h+1
	dw DECORADO_T			; BUCLE llamaba a DIBUJA_DECORADO
	org 7475h+2			; DIBUJA_FIGURA guardaba la pila en 731Dh (ahora codigo nuevo)
	dw PILA2
	org 77AFh+2
	dw PILA2
	IFDEF SPRITES
	org 4D98h			; v1.21b: BORRA_PANTALLA con la pantalla apagada (BORRA_P2, sprites.asm)
	jp BORRA_P2
					; (v1.23: quitado el truco de pruebas de la v1.21, tecla 0 = pasar de fase)
	ENDIF
	org 7AC9h
	IFDEF SPRITES
	call LIMITA_S
	ELSE
	call LIMITA
	ENDIF
	IFNDEF SPRITES
	org 7B41h+1			; BUCLE: volcado y despues la tabla de nombres
	dw NT_TRAS
	ENDIF			; en lugar de LD HL,8000h al principio de BUCLE
	org 79A2h			; sin la pregunta COLOR O B/N (siempre en color)
	jp 79C8h
	org TECLA_DERECHA+1		; teclas por defecto: cursores y espacio (antes P, O, A, Q)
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
	org 746Ch			; DIBUJA_FIGURA: marca las filas de la figura
	call MARCA_FILAS
	IFDEF CAMARA
	include "camara.asm"
	ELSE
	org 6587h+1			; scroll: margen doble (41 -> 82 px a la izquierda, 40 -> 80 a la derecha)
	dw 006Ah			; antes 0041h
	org 6595h+1
	dw 00B0h			; antes 00D8h
	org 65A3h+1			; y 8 pasos de 8 px en vez de 12, para no caer en el margen contrario
	db 8
	org 65AEh+1
	db 8
	ENDIF
	org 4ABFh			; menu: T = cursores y espacio (antes P, O, A, Q)
	db 80h,08h,10h,08h,40h,08h,20h,08h,01h,08h
	org 4A52h			; y fuera la opcion C/CURSOR (texto en blanco...
	db 5Ch,5Ch,5Ch,5Ch,5Ch,5Ch,5Ch,5Ch
	org 4D10h+1			; ...y la tecla C ya no hace nada)
	dw 4D13h
	IFDEF SPRITES
	org 4A42h			; v1.24: fuera tambien R/REDEFINIR (texto en blanco...
	db 5Ch,5Ch,5Ch,5Ch,5Ch,5Ch,5Ch,5Ch,5Ch,5Ch,5Ch
	org 4D06h+1			; ...y la tecla R ya no hace nada); D-DIFICULTAD sube a su fila (MENU_X)
	dw 4D09h
	ENDIF
	org 61C1h+1			; giros mas faciles (ASISTE)
	dw A_DER
	org 620Bh+1
	dw A_IZQ
	org 6254h+1
	dw A_ABAJO
	org 62ACh+1
	dw A_ARRIBA

	IFDEF SPRITES
; v1.17d (22-11-2026): baldosa movil (tipo 20h, la de las cuatro flechas; LISTA_ELECTRICOS2). El juego te da
; por subido en cuanto entras 4 px (L_68FB: x AND 1Fh >= 0Ch) y la baldosa arranca; luego te arrastra 8 px
; por vuelta, igual que ella, pero si estabas desplazado te quedas atras y al acabar la casilla caes por el
; hueco (grabacion de Ruben, fase 4). Ahora, en el primer paso de la baldosa, Humphrey se pone en su casilla
; (x, xh e y de la baldosa, como HUMPHREY+0..2; v1.17f). Para hacer sitio, el arrastre de
; 6B20h-6BCDh se reescribe con un solo paso comun (PASO8) en vez de cuatro copias.
	org L_6B06
	ld a,(ix+3)
	and a
	jr nz,.mueve
	ld a,(D_6BFA)			; parada: arranca en la direccion en que andaba Humphrey (si esta
	inc a				; bloqueada, ELECTRICOS la vuelve a parar en la vuelta siguiente)
	ld (ix+3),a
	ld (D_6BF9),a
	ld ix,HUMPHREY
	call PINTA_BALDOSAS
	jp L_6985
.mueve:
	and 1				; v1.17g: en el PRIMER paso de cada casilla Humphrey se pone en la
	add a,(ix+4)			; casilla de la baldosa y CINTA lo lleva con ella. El primer paso es
	cp 2				; la fase 1 hacia la derecha y abajo (direcciones 1 y 3: fases 1, 2,
	jr nz,CINTA			; 0) y la fase 2 hacia la izquierda y arriba (2 y 4: fases 2, 1, 0).
	push ix				; (v1.17d lo hacia al arrancar y, bloqueada, no dejaba bajarse;
	pop hl				; v1.17f, en la fase 1: hacia la izquierda y arriba recolocaba en el
	ld de,HUMPHREY			; segundo paso y Humphrey se quedaba atras y caia.)
	ld bc,3
	ldir
; CINTA (era L_6B20): arrastra a Humphrey 8 px en la direccion D_6BF9 (1 der, 2 izq, 3 abajo, 4 arriba);
; en el borde de arriba (y < 08h) subiendo o en el de abajo (y >= B1h) bajando, se queda en el borde.
CINTA:
	ld ix,HUMPHREY
	ld a,(D_6BF9)
	ld c,a
	ld a,(ix+2)
	ld b,0
	cp 08h
	ld e,4
	jr c,.borde
	ld b,0C0h
	cp 0B1h
	ld e,3
	jr c,.normal
.borde:
	ld a,c
	cp e
	jr nz,.normal
	ld (ix+2),b
	jp L_6985
.normal:
	ld a,c
	dec a
	ld (D_6BFA),a
	inc a
; CINTA_DIR (era L_6B39; tambien de 6EFFh y 6F0Bh): A = direccion, IX = Humphrey.
CINTA_DIR:
	ld c,a
	ld de,8
	rra
	jr c,.suma			; 1 y 3: suma
	ld de,-8
.suma:
	ld a,c
	cp 3
	jr nc,.y
	ld hl,(HUMPHREY)
	call PASO8
	ld (HUMPHREY),hl
	jr .fin
.y:
	ld hl,(HUMPHREY+2)		; (H no importa)
	call PASO8
	ld a,l
	ld (HUMPHREY+2),a
.fin:
	jp L_6985
; PASO8: HL = HL + DE (+-8), saltando la cuarta columna de cada casilla (x AND 1Fh = 18h).
PASO8:
	add hl,de
	ld a,l
	and 1Fh
	cp 18h
	ret c
	add hl,de
	ret
; SPR_ENVIA_B (v1.17e, de VUELCA_SPR2, con DI): SPR_ENVIA y la tabla de sprites B (1B80h) con los
; atributos nuevos: los mismos planos, los de Humphrey (y las moscas de delante) primero y el resto en orden
; inverso al de la A. Mientras, en pantalla la A, que aun no ha cambiado (SAT_A); la A nueva va al empezar
; el cuadro y NT_YA2 vuelve a dejar alternar.
SPR_ENVIA_B:
	jp SPR_ENVIA_M			; (v1.20: y la caja de Humphrey para ENCOLA; v1.21c: y desde alli SPR_B)
SPR_B:
	di
	call SAT_A
	ld hl,(ATR_P)
	ld a,h
	or l
	ret z				; esta vuelta no hay atributos nuevos: la B ya es como la A
	ld c,99h
	ld a,80h
	out (c),a
	ld a,1Bh | 40h			; escribir en 1B80h
	out (c),a
	dec c
	ld a,32				; (v1.18: solo Humphrey lleva sprites: los 32 planos al reves)
	ld de,124
	add hl,de			; el ultimo plano...
	ld de,-8
.r:
	ld b,4
	call .o				; ...y hacia atras
	add hl,de
	dec a
	jr nz,.r
	ret
.o:
	outi				; 18 + 12 T: por encima de 29 entre escrituras
	jr nz,.o
	ret
FIN_CINTA:
	ASSERT FIN_CINTA <= D_6BCE
; v1.17i (24-11-2026): teletransporte (casilla 26h, L_6A04). El original deja 96 pasos de scroll pendientes
; (PASOS_DER/IZQ += 60h) y la pantalla viaja 2 columnas por vuelta hasta el destino. Con el scroll por tabla
; de nombres un salto de 2 columnas no es un paso (SCROLL solo hace +1, -1 y -2) y cada vuelta rehacia la
; pantalla entera: 0,39 s por vuelta, 18,7 s de viaje a tirones (el original, ~9 s). Ahora el
; desplazamiento salta de una vez las 96 columnas (80h; tope 0-C8h como DESPLAZA_IZQ/DER) y la pantalla se
; rehace una sola vez: teletransporte instantaneo. En BUCLE (7B02h), la vuelta del salto se sigue saltando
; MUEVE_HUMPHREY y MIRA_BORDES como hacia el original durante el viaje (el decorado de esa vuelta aun es
; el de antes; si no, MIRA_BORDES pedia scroll con datos viejos y la pantalla se quedaba oscilando).
	org L_6A04			; ya no hay viaje: fuera los dos pasos de scroll por vuelta (con ellos, el
	jr 6A0Ah			; scroll de la camara sobre la casilla iba de 2 en 2 columnas: repintados)
	org 6A30h
	jr nc,.izq			; (HL = x - 0400h >= 0: a la izquierda)
	pop hl
	add hl,de			; x + 0400h
	scf				; CY: a la derecha
	db 3Eh				; (LD A,n: se come el POP BC)
.izq:
	pop bc
	ld (ix+0),l
	ld (ix+1),h
	ld hl,DESPLAZAMIENTO
	ld a,(hl)
	jr nc,.resta
	cp 49h
	jr c,.suma
	ld a,48h
.suma:
	add a,80h
	jr .pon
.resta:
	sub 80h
	jr nc,.pon
	xor a
.pon:
	and 0FCh			; ya cuadrado (lo hacia 7B0Bh al acabar el viaje)
	ld (hl),a
	ret
FIN_TELE:
	ASSERT FIN_TELE <= D_6A5B
	org 7B02h			; (A = D_6A5C <> 0: vuelta del teletransporte)
	xor a
	ld (D_6A5C),a
	jr L_7B2C			; (7B08h-7B12h quedan libres: 11 bytes)
FIN_TELE2:
	ASSERT FIN_TELE2 <= 7B13h
	org 6AE4h+1
	dw CINTA
	org 6EFFh+1
	dw CINTA_DIR
	org 6F0Bh+1
	dw CINTA_DIR
	ENDIF

	org DIV3
	db 0,0,0,1,1,1,2,2,2,3,3,3,4,4,4,5,5,5,6,6,6,7,7,7,8,8,8,9,9,9,10,10,10,11,11

; ------------------------------------------------------------------------------------------------
; Variables y gancho de PREPARA_LISTA_VRAM (4F9Dh-4FB7h, 27 bytes)
	org 4F9Dh
INVALIDA:
	jp INVALIDA2			; (scroll.asm: ademas tabla de nombres normal)
TODO:		db 1
ROFF8:		db 0			; scroll por tabla de nombres: (columna de mundo AND 31) * 8 de la
KDESP:		db 0			; columna 0 de la pantalla (ver scroll.asm). KDESP debe seguir a ROFF8
NT_ROFF8:	db 0			; el ROFF8 que tiene puesto la tabla de nombres
DESP_ANT:	dw 0
MAPA_P:		dw 0
LISTA_P:	dw 0
FILA_P:		dw 0
FILAS:		db 0
PILA2:		dw 0
	IFDEF SPRITES
	ds 6,0				; v1.24: relleno a cero del hueco (habia restos del original sin uso): cambia el
	ENDIF				; largo de la imagen comprimida para que el byte de 6000h de la ROM (marca de 8 KB) no sea 00h
FIN_VARS:
	ASSERT FIN_VARS <= 4FB8h

; ------------------------------------------------------------------------------------------------
; MARCA: la casilla de la VRAM HL (H = 40h + fila, L = columna * 8) tiene figura: su bloque se
; rehace en la vuelta siguiente. Conserva BC, DE y HL. (4DB2h-4DE8h, 55 bytes)
	org 4DB2h
MARCA:
	push hl
	push de
	push bc
	ld a,h
	sub 40h
	ld c,a				; fila de pantalla
	ld a,l
	ld hl,ROFF8
	sub (hl)			; patron -> columna de pantalla (scroll en anillo)
	rrca
	rrca
	rrca
	and 1Fh				; columna de pantalla
	inc hl				; KDESP
	add a,(hl)			; + desplazamiento fino
	ld e,a
	ld d,0
	ld hl,DIV3
	add hl,de
	ld b,(hl)			; columna de bloque
	ld e,c
	ld hl,DIV3
	add hl,de
	ld a,(hl)			; fila de bloque
	add a,a
	add a,(hl)
	add a,a
	add a,a				; * 12
	add a,b
	ld e,a
	ld hl,KEYC
	add hl,de
	ld (hl),04h			; color imposible: el bloque se rehara
	pop bc
	pop de
	pop hl
	ret
FIN_MARCA:
	ASSERT FIN_MARCA <= 4DE9h

; ------------------------------------------------------------------------------------------------
; VUELCA_T (7293h-7378h)
	org VUELCA_VRAM
VUELCA_T:
	push ix				; IXL = casillas que quedan del rango de la fila (optim.asm)
	ld (PILA2),sp
	di
	ld a,(TODO)
	ld (FILA_TODO+1),a		; lista rehecha: todas las filas
	exx
	ld b,1				; B' = 1: hay que poner la direccion en el VDP
	ld hl,RANGO			; HL' = rango de columnas de la fila, C' = filas que quedan
	ld c,21
	exx
	ld sp,V_E330			; la pila recorre la lista
	ld a,(ROFF8)			; HL = direccion de la casilla (con el bit de escritura): la
	ld l,a				; columna 0 de la pantalla esta en el patron ROFF8/8 de cada fila
	ld h,40h
	ld bc,(0006h)			; C = puerto de datos del VDP
	jp FILA_T
.celda:
	pop de				; E = color, D = 88h/89h sigue, 07h fin de fila, 00h fin
	ld b,d
	bit 2,e
	jr nz,.tras_color
	inc c				; color: tabla de color = patron + 2000h
	out (c),l
	ld a,h
	or 60h
	out (c),a
	dec c
	ld a,8
.color:
	out (c),e			; 36 T entre escrituras
	nop
	nop
	dec a
	jr nz,.color
	exx
	ld b,1
	exx
	set 2,e				; ya esta en la VRAM
	ld a,b
	and 0FEh
	cp 88h
	jr nz,.guarda
	ld d,88h
.guarda:
	push de				; se escribe en la lista
	pop de
	jr .patron
.tras_color:
	ld a,b
	cp 88h
	jr nz,.cambio
	pop de				; patron
	ld a,d
	cp 0D7h
	jr c,.figura
	ld a,l				; igual que en la VRAM: se salta
	add a,8
	ld l,a
	exx
	ld b,1
	exx
	dec ixl
	jp nz,.celda
	jp FIN_RANGO			; acabo el rango de la fila
.cambio:
	and 0FEh
	cp 88h
	jr nz,.patron
	ld d,88h			; 89h -> 88h para la vuelta siguiente
	push de
	pop de
.patron:
	pop de
	ld a,d
	cp 0D7h
	jr nc,.manda
.figura:
	ld (PILA_LISTA),sp		; la pila es la lista: MARCA usa la de verdad
	ld sp,(PILA2)
	call MARCA
	ld sp,(PILA_LISTA)
.manda:
	exx
	ld a,b
	ld b,0
	exx
	or a
	jr z,.envia
	inc c
	out (c),l
	ld a,h
	or 40h
	out (c),a
	dec c
.envia:
	ld a,(de)
	out (c),a
	inc e
	inc l
	ld a,(de)
	out (c),a
	inc e
	inc l
	ld a,(de)
	out (c),a
	inc e
	inc l
	ld a,(de)
	out (c),a
	inc e
	inc l
	ld a,(de)
	out (c),a
	inc e
	inc l
	ld a,(de)
	out (c),a
	inc e
	inc l
	ld a,(de)
	out (c),a
	inc e
	inc l
	ld a,(de)
	out (c),a
	inc l
.tras:					; (aqui vuelve ENCOLA, sprites.asm, con Z si L dio la vuelta)
	jr nz,.no_vuelta		; patron 31 -> 0 de la misma fila: hay que dar otra vez la direccion
	exx
	ld b,1
	exx
.no_vuelta:
	ld a,b
	cp 07h
	jp z,FIN_FILA
	or a
	jr z,.fin
	dec ixl
	jp nz,.celda
	jp FIN_RANGO
.fin:
	ld sp,(PILA2)
	pop ix
	IFDEF SPRITES
	ret				; v1.17: la columna que entra la manda VUELCA_SPR2 en el retrazado, tras la
	nop				; tabla de nombres (antes iba aqui, cuadros antes de girar la tabla: se veia
	nop				; en el borde contrario hasta el paso de scroll)
	ELSE
	jp COLUMNA			; la columna que entra por el scroll, si la hay (optim.asm)
	ENDIF
FIN_VUELCA:
	ASSERT FIN_VUELCA <= 7379h

; ------------------------------------------------------------------------------------------------
; DECORADO_T (737Bh-7434h; 7435h lo usa DIBUJA_FIGURA)
	org 737Bh
DECORADO_T:
	ld hl,(DESPLAZAMIENTO)
	ld de,(DESP_ANT)
	ld (DESP_ANT),hl
	ld a,(TODO)
	or a
	jr nz,.todo
	sbc hl,de
	jr z,.va
	call SCROLL			; paso de una columna: lista y claves giradas (scroll.asm)
	jr z,.va
	ld hl,4000h			; otro salto (vida nueva...): la lista de nuevo (sin INVALIDA: la
	call PREPARA_LISTA_VRAM+3	; tabla de nombres se cambia tras el volcado)
.todo:
	xor a
	ld (TODO),a
	ld hl,KEYC
	ld de,KEYC+1
	ld (hl),04h
	ld bc,83
	ldir
.va:
	ld hl,(DESPLAZAMIENTO)
	ld a,l
	call XDE
	add a,a
	add a,a
	add a,a
	ld (ROFF8),a
	ld a,l
	and 3
	ld (KDESP),a
	add a,a
	add a,a
	ld e,a
	ld d,0
	push hl
	ld hl,V_E330			; primera casilla: E330h - 4 * desplazamiento fino
	and a
	sbc hl,de
	ld (FILA_P),hl
	ld (LISTA_P),hl
	pop hl
	srl h				; mapa: D300h + desplazamiento / 4 + 1
	rr l
	srl h
	rr l
	inc l
	ld a,h
	add a,0D3h
	ld h,a
	ld (MAPA_P),hl
	ld ix,KEYC
	ld a,7
	ld (FILAS),a
	jp DEC_BUCLE

; ------------------------------------------------------------------------------------------------
; CELDA: escribe una casilla. DE = baldosa (avanza), HL = casilla en la lista (avanza 4), C = color.
; Como el original: color con bit 2 = 1 si no cambia. Ademas el byte de salto 88h/89h. Usa B.
; (sigue a DECORADO_T, antes de 7435h)
CELDA:
	ld a,(de)
	inc de
	push de
	rlca				; patron = D700h + 8 * baldosa
	rlca
	rlca
	ld d,a
	and 0F8h
	ld e,a
	xor d
	add a,0D7h
	ld d,a
	ld a,(hl)
	and 0FBh
	cp c
	ld a,c
	jr nz,.c1
	or 4
.c1:
	ld (hl),a
	inc hl
	ld a,(hl)
	and 0FEh
	cp 88h
	jr nz,.escribe			; fin de fila o casilla de reserva: el salto no se toca
	inc hl
	ld a,(hl)
	xor e
	ld b,a
	inc hl
	ld a,(hl)
	xor d
	or b
	dec hl
	dec hl
	ld (hl),88h
	jr z,.escribe
	inc (hl)			; 89h: patron nuevo
.escribe:
	inc hl
	ld (hl),e
	inc hl
	ld (hl),d
	inc hl
	pop de
	ret
FIN_CELDA:
	ASSERT FIN_CELDA <= 7435h

; ------------------------------------------------------------------------------------------------
; Bucle de DECORADO_T (86EAh-878Eh: herramientas del cargador "todo", que no se ejecutan al cargar)
	org 86EAh
DEC_BUCLE:
.fila:
	ld b,12
.bloque:
	push bc
	ld hl,(MAPA_P)
	ld e,(hl)			; baldosa del mapa
	inc hl
	ld (MAPA_P),hl
	ld d,0
	ld hl,0D550h
	add hl,de
	ld c,(hl)			; su color
	ld a,e
	cp (ix-84)
	jr nz,.rehace
	ld a,c
	cp (ix+0)
	jr nz,.rehace
	ld a,e
	and 3Fh
	cp 21h				; las dos baldosas animadas
	jr z,.rehace
	cp 22h
	jp nz,ENTRANTE			; sin cambios: solo se rehace si entra por el scroll (optim.asm)
.rehace:
	ld (ix-84),e
	ld (ix+0),c
	call MARCA_B2			; sus 3 filas y 3 columnas, para VUELCA_T (optim.asm)
	ld a,e
	and 3Fh
	ld l,a
	ld h,0
	ld e,l
	ld d,h
	add hl,hl
	add hl,hl
	add hl,hl
	add hl,de
	ld de,0DF02h			; 9 baldosas de 8x8 por bloque
	add hl,de
	ex de,hl
	ld hl,(LISTA_P)
	ld b,3
.fila3:
	push bc
	push hl
	call CELDA
	call CELDA
	call CELDA
	pop hl
	ld bc,0094h
	add hl,bc
	pop bc
	djnz .fila3
.siguiente:
	ld hl,(LISTA_P)
	ld de,12
	add hl,de
	ld (LISTA_P),hl
	inc ix
	pop bc
	djnz .bloque
	ld hl,(MAPA_P)
	ld de,0034h
	add hl,de
	ld (MAPA_P),hl
	ld hl,(FILA_P)
	ld de,3*0094h
	add hl,de
	ld (FILA_P),hl
	ld (LISTA_P),hl
	ld hl,FILAS
	dec (hl)
	jp nz,.fila
	ret
FIN_BUCLE:
	ASSERT FIN_BUCLE <= 878Fh


; ------------------------------------------------------------------------------------------------
; LIMITA (al principio de cada vuelta): ya no limita nada, el juego va a toda velocidad. Solo deja
; H.TIMI y H.KEYI en RET (con la cinta, el disco u otros cartuchos tendrian alli su rutina y su RAM
; la pisa el juego; la interrupcion solo se atiende de paso en WRTPSG y GICINI, como en el original).
	org LIMITA
	IFNDEF SPRITES			; (con sprites va LIMITA_S, sprites.asm: estos 12 bytes quedan para ASISTE)
	ld a,0C9h
	ld (0FD9Fh),a
	ld (0FD9Ah),a
	ld hl,8000h
	ret
	ENDIF
FIN_LIMITA:
; ------------------------------------------------------------------------------------------------
; ASISTE: giros sin tener que ir al pixel exacto. Si el movimiento esta bloqueado solo porque
; Humphrey no esta alineado con la casilla (le sobran 4-20 px en el otro eje), se le acerca 4 px
; a la casilla que deje pasar en la direccion pedida, si esta a 16 px o menos (la mas cercana primero). Asi, al
; mantener la tecla, Humphrey se recoloca solo y gira. Tambien durante el salto (v1.3).
; Vecinos (copia 4x4 del mapa en D_6732, fila de 4): 5 = Humphrey, 1 arriba, 9 abajo, 4 izq., 6 der.
A_DER:
	call L_661D
	ret nz
	push hl
	ld hl,HUMPHREY+2		; se mueve la Y
	ld bc,0A06h			; derecha / derecha-abajo
	jr A_COMUN
A_IZQ:
	call L_65F9
	ret nz
	push hl
	ld hl,HUMPHREY+2
	ld bc,0804h			; izquierda / izquierda-abajo
	jr A_COMUN
A_ABAJO:
	call L_6665
	ret nz
	push hl
	ld hl,HUMPHREY			; se mueve la X
	ld bc,0A09h			; abajo / abajo-derecha
	jr A_COMUN
A_ARRIBA:
	call L_6641
	ret nz
	push hl
	ld hl,HUMPHREY
	ld bc,0201h			; arriba / arriba-derecha
A_COMUN:
	IFDEF SPRITES
	call ASISTE2			; (sprites.asm: en el aire, dos veces)
	ELSE
	call ASISTE
	ENDIF
	pop hl
	ret				; Z: el juego no mueve en la direccion pedida
ASISTE:					; (tambien en el aire, desde la v1.3)
	ld a,(hl)
	and 1Fh
	jr z,.no			; alineado: es una pared de verdad
	ld e,a				; E = lo que sobra (4-20)
	cp 0Dh				; hasta 12 px: primero la casilla actual
	jr nc,.alto
	call .libre_c
	jr nz,.baja
	ld a,e
	cp 08h				; la otra solo si esta a 16 px o menos (24 - E <= 16)
	jr c,.no
	call .libre_b
	jr nz,.sube_
	jr .no
.alto:
	call .libre_b
	jr nz,.sube_
	ld a,e
	cp 11h				; la otra solo si esta a 16 px o menos (E <= 16)
	jr nc,.no
	call .libre_c
	jr nz,.baja
	jr .no
.baja:
	ld a,(hl)
	sub 4
	ld (hl),a
	IFDEF SPRITES
	ld a,3				; v1.17b: hacia arriba (la Y baja)
	jr .marca
	ELSE
	jr .no
	ENDIF
.libre_c:				; NZ si la casilla del lado bajo deja pasar
	ld a,c
	jr .libre
.libre_b:
	ld a,b
.libre:
	push hl
	ld hl,D_6732
	add a,l
	ld l,a
	ld a,(hl)
	pop hl
	cp 0Bh
	ret
.sube_:
	ld a,(hl)
	add a,4
	ld (hl),a
	and 1Fh
	cp 18h				; 18h-1Fh no existen: salta a la casilla siguiente
	IFDEF SPRITES
	jr nz,.s2
	ELSE
	jr nz,.no
	ENDIF
	ld a,(hl)
	add a,8
	ld (hl),a
	IFDEF SPRITES
	jr nc,.s2
	inc hl				; acarreo (solo en la X)
	inc (hl)
	jr .no
.s2:
	ld a,2				; v1.17b: hacia abajo (la Y sube)
; Si la ayuda ha movido la Y (se pedia ir a un lado: C par, ver A_DER), el indicador de direccion vertical
; (D_66E8) vuelve a decir hacia donde se ha movido Humphrey. La tecla de lado lo habia puesto a 0/1 y la
; comprobacion de baldosa de esa vuelta (L_64EB, que pinta la que se deja atras) no pintaba: la baldosa por
; la que acababa de pasar se quedaba sin pintar. La vuelta siguiente la tecla de lado lo vuelve a poner.
.marca:
	bit 0,c
	jr nz,.no
	ld (D_66E8),a
	ELSE
	jr nc,.no
	inc hl				; acarreo (solo en la X)
	inc (hl)
	ENDIF
.no:
	xor a
	ret
FIN_ASISTE:
; ------------------------------------------------------------------------------------------------
; Rango de columnas que cambian en cada fila (optim.asm): 21 x (minima, maxima); FFh = fila sin cambios.
	IFDEF SPRITES
RANGO		equ 0F449h		; 42 bytes, en el bufer de los menus (F424h-F623h)
SOMBRA		equ RANGO+42		; 32: cifras del marcador que hay en pantalla (fila 22)
	ELSE
RANGO		equ KEYC+84		; 42 bytes, F318h
SOMBRA		equ RANGO+42		; 32
	ENDIF
	ASSERT LOW SOMBRA < 0E0h
SALTO		equ SOMBRA+32		; 4 * (31 - maxima) de la fila que se vuelca
ENTRA		equ SALTO+1		; columna que entra por el scroll (0 o 31); FFh = ninguna
ENT_B		equ ENTRA+1		; 12 - su columna de bloque; FFh = ninguna
NOMARCA		equ ENT_B+1		; <> 0: el bloque que se rehace no cambia (no marcar su rango)
; (INVALIDA0 deja a FFh desde SOMBRA hasta NOMARCA)
PILA_LISTA:
	dw 0
FIN_FILAS:
	ASSERT FIN_FILAS <= 85FCh
	IFDEF SPRITES
	include "sprites.asm"
	ENDIF
	include "scroll.asm"
	include "optim.asm"
	IFDEF SPRITES
	include "p0.asm"		; v1.19: dos tablas de nombres (codigo en la RAM de la pagina 0)
	DEFINE CAJA_UNA
	include "p0b.asm"		; v1.20: Humphrey primero y paso de scroll en dos cuadros
	include "h3_mascaras.asm"	; v1.18: Humphrey solo con la mascara (el color, en sprites: h3_gen.py).
					; Enemigos y mosca, con sus graficos originales (fuera recortes.asm y mosca16.asm)
	savebin "humphrey_sprites_zona.bin",ZONA,ZONA_LARGO	; la copia el arranque de la ROM
	savebin "humphrey_sprites_zona2.bin",ZONA2,ZONA2_LARGO
	savebin "humphrey_sprites_zona3.bin",ZONA3,ZONA3_LARGO
	savebin "humphrey_sprites_zona4.bin",ZONA4,ZONA4_LARGO
	savebin "humphrey_sprites_zona5.bin",ZONA5,ZONA5_LARGO
	savebin "humphrey_sprites_zona6.bin",ZONA6,ZONA6_LARGO
	savebin "humphrey_sprites_zonav.bin",ZONA_V_ORG,ZONA_V_LARGO
	savebin "humphrey_sprites_zonaw.bin",ZONA_W_ORG,ZONA_W_LARGO
	savebin "humphrey_sprites.bin",4000h,0A290h
	ELSE
	savebin "humphrey_turbo.bin",4000h,0A290h
	ENDIF
