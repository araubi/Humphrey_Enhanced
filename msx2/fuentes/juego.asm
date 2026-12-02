; Humphrey girado 90 grados en SCREEN 5, jugable: el motor original (humphrey.asm, desensamblado de la imagen
; 4000h-E28Fh) con su dibujo sustituido por uno propio (codigo propio, 28-11-2026, araubi con Claude).
; Humphrey (c) 1988 Zigurat Software / Made in Spain. Programa y graficos: J. Granados.
;
; El motor sigue moviendo a Humphrey y a los enemigos, pintando baldosas, sumando puntos y cambiando de fase.
; Lo que dibujaba en la pantalla de MSX1 (lista de E330h, VUELCA_VRAM, DIBUJA_FIGURA, textos) se anula y,
; en su lugar, RENDER (llamado donde el motor volcaba la pantalla) pinta el tablero girado:
; - el mapa D300h (7 filas x 64 columnas) pasa a 7 columnas de casillas de 24x24 que bajan; cada casilla se
;   dibuja desde sus 9 caracteres (DF02h + 9*(valor AND 3Fh), patrones en D700h) y su color (D550h + valor),
;   girada 90 grados en sentido horario y con las tramas de damero como un tono liso (MIXT);
; - las casillas se guardan dibujadas en la pagina 3 (cache, 50 sitios) y de alli se copian con el VDP;
; - pagina 2 = tablero limpio en anillo de 256 lineas (R#23); paginas 0 y 1 = las que se ven, con los enemigos
;   pintados encima (se alternan); Humphrey en sprites; marcador fijo abajo (aviso de linea, pagina 3).
;
; Memoria: imagen del motor 4000h-E28Fh; este codigo y sus datos en E290h-F1FFh (la lista de volcado de E330h
; ya no se usa). Tablas de color en F000h-F10Fh.

	device zxspectrum48
	define TURBO
	include "humphrey.asm"
	include "menu_datos.inc"
	include "musica/rep_sym.inc"	; cf_init, cf_frame, cf_stop, cf_sfx_mask... del reproductor (musica/reproductor.asm)

H_KEYI	equ 0FD9Ah
H_TIMI	equ 0FD9Fh
RG0SAV	equ 0F3DFh
RG1SAV	equ 0F3E0h
RG8SAV	equ 0FFE7h
RG9SAV	equ 0FFE8h
ENASLT	equ 0024h
X0	equ 44				; primera columna del tablero en pantalla (px)
NSLOT	equ 40				; sitios de la cache de casillas (pagina 3, lineas 72-167)

PILA_ROM equ 0F37Eh			; pila mientras la ROM ocupa las paginas 1 y 2
; Tablas grandes en 8000h-84DBh: el bufer donde DIBUJA_FIGURA guardaba el fondo (ya no se usa; la pila del
; motor nunca baja hasta aqui: el original los usaba a la vez)
BUF	equ 8000h			; 72
SLOTV	equ BUF+72			; NSLOT*3: por sitio, valor, color y suma
OLD0	equ SLOTV+NSLOT*3		; 1+4*25
OLD1	equ OLD0+101
FIGS	equ OLD1+101			; 8*24
FIGV	equ FIGS+8*24			; 8*25
DIB	equ FIGV+8*25			; 7*64: valor dibujado de cada celda (0FFh = por dibujar)
VSL	equ 8500h			; 256: sitio de cada valor (0FFh = por averiguar). 84DCh-876Fh: libre (el cargador de
SH_COL	equ 8600h			; la cinta ya no hace falta; la pila no baja de 87F0h); 256: colores de la vuelta anterior
FIGP	equ 0F200h			; 3*25: Y y X de las figuras de la vuelta anterior (F200h-F35Fh: libre en el juego)
FIGA	equ FIGP+3*25			; 3*25: de donde viene cada figura de FIGV
FIGT_DIN equ FIGA+3*25			; 16*8: graficos de los 4 tipos de enemigo de la fase (tras FIGT)
SH_SUM	equ FIGT_DIN+16*8		; 64: sumas de caracteres de la vuelta anterior
	ASSERT SH_SUM+64 <= 0F360h
	ASSERT DIB+7*64 <= 84DCh

; ------------------------------------------------------------------------------------------------
; Parches en el motor
	org PREPARA_LISTA_VRAM
	ret
	org VUELCA_VRAM
	jp RENDER
	org BORRA_PANTALLA
	ret
	org DIBUJA_DECORADO
	ret
	org 7020h			; DESTELLO: FILVRM en la tabla de colores
	call NADA
	org 702Ch
	call NADA
	org 7038h
	call NADA
	org DIBUJA_FIGURA		; DIBUJA_FIGURA: sin mirar si se ve en el MSX1 (aqui la camara es otra)
	call CALCULA_VISIBLE
	nop
	org 746Ch			; ... y en lugar de componerla en las casillas, se apunta
	jp ANOTA
	org VOLTEA_FIGURA
	call VOLTEA_H
	org 7A2Ah			; EMPIEZA_FASE: en lugar de BORRA_PANTALLA, el rotulo FASE nn
	call FASE_ROTULO
	org 7A86h			; EMPIEZA_FASE: tras preparar los graficos, la cache y los enemigos de la fase
	call PREP_FASE
	org 40BBh			; efectos 3-6: GICINI -> C_MUDO
	call C_MUDO
	org 40DEh
	call C_MUDO
	org 4101h
	call C_MUDO
	org 412Ah
	call C_MUDO
	org 61C1h+1			; giros mas faciles (ASISTE, de la version MSX1 v1.3-v1.17h)
	dw A_DER
	org 620Bh+1
	dw A_IZQ
	org 6254h+1
	dw A_ABAJO
	org 62ACh+1
	dw A_ARRIBA
	org 7B2Fh			; dificultad (version MSX1 v1.13): en «ten piedad», sin moscas hasta la fase 10
	call MOSCAS_G
	org 79ECh			; ... y 8 vidas
	call VIDAS_I
	nop
	nop
	org 7A23h			; las moscas vuelven a su sitio al empezar partida (fallo del original; v1.8)
	call MOSCAS_INI
	include "menu.inc"
; AJX / AJN (como la MSX2+ p39: Humphrey se teletransportaba al saltar junto a una esquina). X e Y van en casillas
; de 32 con 24 px (desplazamiento 0-17h; ASISTE salta de 17h a la casilla siguiente sumando 8 mas). A_AIRE le sumaba a
; Humphrey lo que se movia su sombra en esas unidades: si la sombra cambiaba de casilla y el no, quedaba con un
; desplazamiento 18h-1Fh (no existe) y al moverse se recolocaba varias casillas mas alla. Ahora se pasa a px y se
; suma saltando el hueco. (En codigo muerto del original: 4F9Dh-4FB7h y 4DB2h-4DE8h, de otras versiones.)
	org 4F9Dh
AJX:					; HL = nueva, DE = vieja (en unidades del juego) -> DE = px movidos
	ld a,l
	xor e
	and 0E0h
	ld b,a
	ld a,h
	xor d
	or b
	ld b,a				; <> 0: ha cambiado de casilla (8 de mas)
	or a
	sbc hl,de
	ld a,b
	or a
	jr z,.k
	ld de,-8
	add hl,de
.k:	ex de,hl
	ret
	ASSERT $ <= 4FB8h
	org 4DB2h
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
	jr .t
.y:	add a,e
	ld (hl),a
.t:	and 1Fh
	cp 18h
	ret c
	bit 7,d
	jr nz,.m
	ld a,(hl)			; hacia arriba: a la casilla siguiente
	add a,8
	ld (hl),a
	ret nc
	ld a,l
	cp low (HUMPHREY+2)
	ret z
	inc hl
	inc (hl)
	ret
.m:	ld a,(hl)			; hacia abajo: al final de la casilla anterior
	sub 8
	ld (hl),a
	ret
ABS_HL:					; HL = |HL| (de juego.asm)
	bit 7,h
	ret z
	xor a
	sub l
	ld l,a
	sbc a,a
	sub h
	ld h,a
	ret
	ASSERT $ <= 4DE9h
; (PINTA_PUNTOS, PINTA_VIDAS y PINTA_CONTADOR del original ya no se llaman: el marcador es MARCADOR)
	org 50AAh
; TRUCO0 (CAMARA_OBJ, cada cuadro): con la tecla 0 pulsada (NEWKEY fila 0 bit 0) faltan 000 baldosas y el
; original da la fase por terminada (para probar; como la MSX2+ p17)
TRUCO0:
	xor a				; (fila 0 con SNSMAT: con IM 2 la BIOS ya no rellena NEWKEY)
	call 0141h
	rra
	ret c
	xor a
	ld hl,BALDOSAS
	ld (hl),a
	inc hl
	ld (hl),a
	inc hl
	ld (hl),a
	ret
	ASSERT $ <= 50BAh
	org 50C6h
QUITA_T:	db 025h,027h,031h,043h,043h,005h,037h,058h,025h,024h,023h,014h,053h,025h,046h,036h,028h,054h,051h,087h,006h,07Ah,031h,032h,078h,074h,059h,065h,051h,096h	; fases 1-30 (MSX1 v1.22)
	ASSERT $ <= 50E4h
	org 7B32h			; BUCLE: CALL DESPLAZA_IZQ / CALL DESPLAZA_DER -> la camara que sigue a Humphrey
	call CAMARA_G
	nop
	nop
	nop
	org MIRA_BORDES			; (ya no pide los 12 pasos de 8 px: la camara es CAMARA_G)
	ret
; CAMARA_G (29-11, como la MSX2+ p23/p24; en 657Eh-65F6h, el resto de MIRA_BORDES y DESPLAZA_IZQ/DER, que ya no se
; usan): una vez por vuelta, tras mover a Humphrey. CAMT con zona central quieta (CAMARA_OBJ); SINC, la velocidad del
; scroll en 1/32 de linea por cuadro: lo que ha avanzado CAMT entre los cuadros desde el ultimo cambio (al andar,
; 4 lineas en unos 7 cuadros); y DESPLAZAMIENTO a juego con la camara, para la ventana de figuras del original
; (CALCULA_VISIBLE): la pantalla del original (256) centrada en la nuestra (192), v = (CAMT - 48) / 8.
CAMARA_G:
	ld hl,(CAMT)
	push hl
	call CAMARA_OBJ
	pop de
	ld hl,(CAMT)
	or a
	sbc hl,de
	call ABS_HL			; |avance|
	ld a,h
	or l
	jr z,.dv			; (sin cambio: SINC se queda)
	ld a,(CUADROS)
	ld b,a
	ld a,(CLAST)
	ld c,a
	ld a,b
	ld (CLAST),a
	sub c				; P = cuadros desde el ultimo cambio
	jr z,.p7
	cp 17
	jr c,.pk
.p7:	ld a,7
.pk:	ld c,a
	ld b,0
	add hl,hl
	add hl,hl
	add hl,hl
	add hl,hl
	add hl,hl			; avance * 32
	ld de,-1
.d:	inc de
	or a
	sbc hl,bc
	jr nc,.d			; / P
	ld a,d
	or a
	ld a,e
	jr z,.s
	ld a,255
.s:	ld (SINC),a
.dv:	ld hl,(CAMT)
	ld de,-48
	add hl,de
	jr c,.v
	ld hl,0
.v:	srl h
	rr l
	srl h
	rr l
	srl h
	rr l
	ld a,l
	cp 151
	jr c,.v2
	ld a,150
.v2:	ld b,0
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
	ret
CLAST:	db 0
	ASSERT $ <= 65F7h
; C000h-C3FBh: los dibujos de Humphrey del original que el girado no usa (sus punteros solo son claves de FIGT; nadie
; los lee ni los escribe durante el juego: comprobado con puntos de vigilancia). Siempre en la RAM (pagina 3).
	org 0C000h
; DIBUJA_SLOT: dibuja en el sitio A de la cache la casilla de su huella (grafico, color)
DIBUJA_SLOT:
	ld (SL_N),a
	call BALDOSA			; la rehecha de la ROM, si esta
	ret c
	ld a,(SL_N)
	call DIR_SLOT
	ld c,(hl)			; grafico
	inc hl
	ld b,(hl)			; color
	; colores: TT = (fondo,fondo) (fondo,tinta) (tinta,fondo) (tinta,tinta); MB = damero
	ld a,b
	ld e,a
	ld d,MIXT/256
	ld a,(de)
	ld l,a
	add a,a
	add a,a
	add a,a
	add a,a
	or l
	ld (MB),a
	ld a,b
	and 0Fh
	ld e,a
	ld d,0
	ld hl,MAPCOL
	add hl,de
	ld a,(hl)
	push af				; fondo
	ld a,b
	rrca
	rrca
	rrca
	rrca
	and 0Fh
	ld e,a
	ld hl,MAPCOL
	add hl,de
	ld h,(hl)			; tinta
	pop af
	ld l,a				; fondo
	ld a,l
	add a,a
	add a,a
	add a,a
	add a,a
	ld e,a				; fondo << 4
	or l
	ld (TT+0),a
	ld a,e
	or h
	ld (TT+1),a
	ld a,h
	add a,a
	add a,a
	add a,a
	add a,a
	ld d,a				; tinta << 4
	or l
	ld (TT+2),a
	ld a,d
	or h
	ld (TT+3),a
	; los 9 caracteres, girados, a BUF (24 filas x 3 bytes): la fila g de BUF es la columna g del original
	; leida de abajo arriba
	ld a,c
	and 3Fh
	call DIR_DEF
	ld (DEFP),hl
	ld c,0				; k = columna de caracteres del original (0-2)
.k:	ld b,0				; r = fila de caracteres del original (0-2)
.r:	push bc
	; codigo = (DEFP + 3*r + k)
	ld a,b
	add a,a
	add a,b
	add a,c
	ld e,a
	ld d,0
	ld hl,(DEFP)
	add hl,de
	ld l,(hl)
	ld h,0
	add hl,hl
	add hl,hl
	add hl,hl
	ld de,D_D700
	add hl,de
	ld de,TMP
	push bc
	ld bc,8
	ldir
	pop bc
	; destino: BUF + (8k)*3 + (2-r)
	ld a,c
	add a,a
	add a,a
	add a,a
	ld l,a
	add a,a
	add a,l				; 24k
	ld l,a
	ld a,2
	sub b
	add a,l
	ld e,a
	ld d,0
	ld hl,BUF
	add hl,de
	ld b,8				; las 8 columnas del caracter (bit 7 primero)
.b:	push bc
	ld de,TMP+7
	ld bc,0800h			; B = 8 filas (de la 7 a la 0), C = byte que sale
.y:	ld a,(de)
	add a,a
	ld (de),a
	rl c
	dec de
	djnz .y
	ld (hl),c
	inc hl
	inc hl
	inc hl
	pop bc
	djnz .b
	pop bc
	inc b
	ld a,b
	cp 3
	jr nz,.r
	inc c
	ld a,c
	cp 3
	jr nz,.k
	; damero y salida a la pagina 3: sitio s -> fila 3 + s/10, columna s%10
	ld a,(SL_N)
	ld b,0
.d10:	cp 10
	jr c,.m10
	sub 10
	inc b
	jr .d10
.m10:	ld c,a
	add a,a
	add a,c
	add a,a
	add a,a				; 12 * columna
	ld (SL_X),a
	ld a,b
	add a,3
	add a,a
	add a,a
	add a,a
	ld c,a
	add a,a
	add a,c				; 24 * fila
	ld (SL_Y),a
	ld ix,BUF
	ld b,12				; pares de filas
.par:	push bc
	; mascara de damero de cada byte del par: bloques de 2x2 alineados que sean damero
	ld iy,MK
	ld b,3
.mk:	ld a,(ix+0)
	ld c,a
	add a,a
	xor c
	and 0AAh
	ld d,a				; h0
	ld a,(ix+3)
	ld e,a
	add a,a
	xor e
	and 0AAh
	and d				; h0 & h1
	ld d,a
	ld a,c
	xor e
	and 0AAh
	and d				; & v
	ld d,a
	srl a
	or d
	ld (iy+0),a
	inc ix
	inc iy
	djnz .mk
	ld de,-3
	add ix,de
	call FILA_SALE			; fila de arriba del par (IX)
	inc ix
	inc ix
	inc ix
	call FILA_SALE			; y la de abajo
	inc ix
	inc ix
	inc ix
	pop bc
	djnz .par
	ret
; FILA_SALE: la fila de BUF en IX (3 bytes, mascaras en MK) a la linea SL_Y de la pagina 3, byte SL_X
FILA_SALE:				; (30-11: la fila se calcula antes en ROWB y se manda de golpe; con DI durante el
	ld iy,MK			; calculo la interrupcion de linea llegaba hasta 10 lineas tarde y el tablero
	ld hl,ROWB			; asomaba sobre el marcador, con la loseta movil)
	ld b,3
.byte:	push bc
	ld c,(ix+0)
	ld d,(iy+0)
	ld b,4
.pix:	ld a,d
	and 0C0h
	jr z,.liso
	ld a,(MB)
	jr .sal
.liso:	push hl
	ld a,c
	rlca
	rlca
	and 3
	ld hl,TT
	add a,l
	ld l,a
	jr nc,.t
	inc h
.t:	ld a,(hl)
	pop hl
.sal:	ld (hl),a
	inc hl
	sla c
	sla c
	sla d
	sla d
	djnz .pix
	inc ix
	inc iy
	pop bc
	djnz .byte
	ld a,(SL_Y)
	ld d,a
	inc a
	ld (SL_Y),a
	ld a,(SL_X)
	ld e,a
	ld a,3
	call SETW
	ld hl,ROWB
	ld bc,0C98h
	otir
	ei
	ld de,-3
	add ix,de
	ret
ROWB:	ds 12
; Interrupciones en modo 2 (30-11, cuelgues de Ruben al empezar la fase 2): la rutina de la BIOS, despues de nuestros
; ganchos, leia el teclado y en algunas teclas llamaba a otros ganchos y slots (con la ROM puesta o con ganchos con
; restos del original) y se perdia. El juego lee el teclado con SNSMAT, asi que no la necesita: IM2_INT guarda los
; registros, llama a los mismos ganchos (H.KEYI siempre, H.TIMI si S#0 dice retrazado) y vuelve. Tabla de 257 bytes
; C3h en C200h (vale cualquier byte del bus) -> C3C3h.
	ASSERT $ <= 0C200h
	org 0C200h
IM2_TAB:	ds 257,0C3h
	org 0C3C3h
IM2_INT:
	push af
	push bc
	push de
	push hl
	ex af,af'
	exx
	push af
	push bc
	push de
	push hl
	push ix
	push iy
	call H_KEYI
	in a,(99h)			; S#0 (R#15 = 0): borra el retrazado
	and a
	call m,H_TIMI
	pop iy
	pop ix
	pop hl
	pop de
	pop bc
	pop af
	exx
	ex af,af'
	pop hl
	pop de
	pop bc
	pop af
	ei
	reti
	ASSERT $ <= 0C3FCh
; B6DCh-BFFFh: mas dibujos de Humphrey del original sin uso (como C000h; vigilado: nadie los lee ni escribe)
	org 0B6DCh
; MARC_R (FASE_ROTULO): el marcador con los puntos y las vidas de ahora; las baldosas de la fase nueva aun no estan
; contadas (MONTA_MAPA las pone a 0 y las cuenta despues): 000. Y el color 1 de la paleta a negro: al salir del menu
; (su paleta) el borrado de las paginas se veia naranja hasta poner la del juego
MARC_R:
	di
	ld a,1
	out (99h),a
	ld a,80h+16
	out (99h),a
	xor a
	out (9Ah),a
	out (9Ah),a
	ei
	ld hl,0
	ld (BALDOSAS),hl
	ld (BALDOSAS+1),hl
	jp MARCADOR
; FIN_ROTULO (FASE_TERMINADA, en lugar de BORRA_PANTALLA; 30-11, Ruben: "no sale FASE TERMINADA"): pantalla negra con
; el marcador, como el rotulo FASE nn, y el texto del original con la letra del menu (MENUCTX = 1) en amarillo
FIN_ROTULO:
	call MUS_STOP
	ld hl,ROT_CB
	call ORDEN_HL
	call MARCADOR
	call MARC_P0
	xor a
	ld (MODO),a
	di
	ld a,06h
	ld (RG0SAV),a
	ld c,0
	call REG
	ld a,1Fh
	ld c,2
	call REG
	xor a
	ld c,23
	call REG
	ld a,2Ah
	ld c,8
	call REG
	ei
	ld a,(TXTMAP+1)
	ld (FR_T1),a
	ld a,(TXTMAP+6)
	ld (FR_T6),a
	ld a,1				; (en la paleta del juego: fondo negro y letra amarilla)
	ld (TXTMAP+1),a
	ld a,11
	ld (TXTMAP+6),a
	ld (MENUCTX),a
	ret
FIN_ESPERA:				; (la ESPERA de FASE_TERMINADA) y la letra del menu vuelve a ser la suya
	call ESPERA
	ld a,(FR_T1)
	ld (TXTMAP+1),a
	ld a,(FR_T6)
	ld (TXTMAP+6),a
	xor a
	ld (MENUCTX),a
	ret
FR_T1:	db 0
FR_T6:	db 0
; Capas de las figuras (30-11, Ruben: "la mosca deberia estar por encima de todo, despues Humphrey"; las baldosas BOM
; y las electrificadas, que el juego pinta como figuras despues de Humphrey, le quedaban encima). ANOTA apunta en
; FPRI la capa de cada entrada de FIGS (0 el resto, 1 Humphrey, 2 las moscas) y FIGS_COPIA las pasa a FIGV por capas
FIG_PRI:				; A = entrada (se conserva), IX = la figura
	push af
	ld e,a
	ld d,0
	ld hl,FPRI
	add hl,de
	push ix
	pop de
	ld c,1
	ld a,e
	cp low HUMPHREY
	jr nz,.m
	ld a,d
	cp high HUMPHREY
	jr z,.p
.m:	inc c
	ld a,e
	cp low D_5FB3
	jr nz,.o
	ld a,d
	cp high D_5FB3
	jr z,.p
.o:	ld c,0
.p:	ld (hl),c
	pop af
	ret
FIGS_ORDEN:
	push iy
	ld de,FIGV
	ld c,0
.p:	ld a,(NFIG)
	or a
	jr z,.fin
	ld b,a
	ld hl,FIGS
	ld iy,FPRI
.e:	ld a,(iy+0)
	cp c
	jr nz,.s
	push bc
	ld bc,8
	ldir
	pop bc
	jr .t
.s:	push bc
	ld bc,8
	add hl,bc
	pop bc
.t:	inc iy
	djnz .e
	inc c
	ld a,c
	cp 3
	jr nz,.p
.fin:	pop iy
	ret
FPRI:	ds 24
; CELDA_01 (CELDA_3, 30-11, Ruben: "Humphrey se pinta por debajo de una baldosa recien pintada"): la casilla que ha
; cambiado ya esta en la pagina 2; a las paginas 0 y 1 se copiaba en el acto, encima de las figuras ya pintadas en la
; que se ve. Ahora se apunta en la lista de borrado de cada pagina (OLD0/OLD1): PINTA_FIGURAS la copia de la pagina 2
; antes de pintar alli las figuras. Si la lista esta llena, se copia como antes. A = linea, (CB+4) = X
CELDA_01:
	ld c,a
	ld hl,PEND0
	ld b,0
	call .una
	ld hl,PEND1
	ld b,1
.una:	ld a,(hl)
	cp NPEND
	jr nc,.ya
	inc (hl)
	add a,a
	inc a
	ld e,a
	ld d,0
	add hl,de
	ld (hl),c			; linea
	inc hl
	ld a,(CB+4)
	ld (hl),a			; X
	ret
.ya:	ld hl,TODO_P			; (llena: esa pagina se copia entera de la pagina 2 antes de sus figuras;
	ld e,b				; copiarla aqui la pintaba encima de Humphrey en la que se ve: BOM, 30-11)
	ld d,0
	add hl,de
	ld (hl),1
	ret
TODO_P:	db 0,0
NPEND	equ 70				; (las 7 x 10 casillas de la ventana)
PEND0:	db 0
	ds 2*NPEND
PEND1:	db 0
	ds 2*NPEND
; TODO_PAG (PINTA_FIGURAS): OLDP = HL y, si CELDA_01 lo pidio, el tablero entero (X0-X0+167, las 256 lineas del
; anillo) de la pagina 2 a la que se va a pintar (PAGH). Conserva HL
TODO_PAG:
	ld (OLDP),hl
	push hl
	ld a,(PAGH)
	ld e,a
	ld d,0
	ld hl,TODO_P
	add hl,de
	ld a,(hl)
	or a
	jr z,.pend
	ld (hl),0
	call .lista
	ld (hl),0			; (la entera ya las lleva)
	xor a
	ld (ANILLO_S),a
	ld (ANILLO_D),a
	call .mitad
	ld a,128
	call .mitad
.f:	pop hl
	ret
.pend:	call .lista			; las casillas apuntadas, de la pagina 2 a esta
	ld a,(hl)
	or a
	jr z,.f
	ld b,a
	ld (hl),0
	inc hl
.c:	push bc
	ld a,(hl)
	ld (CB+2),a
	ld (CB+6),a
	inc hl
	ld a,(hl)
	ld (CB+0),a
	ld (CB+4),a
	inc hl
	push hl
	xor a
	ld (CB+1),a
	ld (CB+5),a
	ld (CB+9),a
	ld (CB+11),a
	ld a,2
	ld (CB+3),a
	ld a,(PAGH)
	ld (CB+7),a
	ld a,24
	ld (CB+8),a
	ld (CB+10),a
	ld a,0D0h
	ld (CB+14),a
	ld a,1
	ld (ANILLO_S),a
	ld (ANILLO_D),a
	call VCOPIA
	pop hl
	pop bc
	djnz .c
	jr .f
.lista:	ld hl,PEND0			; HL = la lista de PAGH
	ld a,(PAGH)
	or a
	ret z
	ld hl,PEND1
	ret
.mitad:	ld (CB+2),a
	ld (CB+6),a
	ld a,2
	ld (CB+3),a
	ld a,(PAGH)
	ld (CB+7),a
	ld hl,X0
	ld (CB+0),hl
	ld (CB+4),hl
	ld hl,168
	ld (CB+8),hl
	ld hl,128
	ld (CB+10),hl
	ld a,0D0h
	ld (CB+14),a
	jp VCOPIA
; H_POSE (ANOTA; 30-11, Ruben: "si vamos hacia la derecha y paramos, que siga mirando hacia la derecha"). Al pararse
; el motor vuelve al grafico B43C (en el original, de lado), que aqui es de frente o de espaldas. Si lo ultimo fue ir de
; lado (cuadros B76C/B6DC/B7FC o B91C/B88C/B9AC), parado se queda con el primero de esa tira (B6DC o B88C). Parado =
; B43C con la misma x que la vuelta anterior; si la x cambia, va de arriba abajo y se olvida
H_POSE:
	push ix
	pop hl
	ld a,l
	cp low HUMPHREY
	ret nz
	ld a,h
	cp high HUMPHREY
	ret nz
	ld hl,0B6DCh
	call .es
	ld hl,0B76Ch
	call .es
	ld hl,0B7FCh
	call .es
	ld hl,0B88Ch
	call .es2
	ld hl,0B91Ch
	call .es2
	ld hl,0B9ACh
	call .es2
	ld hl,0B43Ch
	or a
	sbc hl,de
	ret nz
	ld hl,(HUMPHREY)
	push de
	ld de,(HX_ANT)
	ld (HX_ANT),hl
	or a
	sbc hl,de
	pop de
	jr z,.quieto
	ld hl,0
	ld (HLAST),hl
	ret
.quieto:
	ld hl,(HLAST)
	ld a,h
	or a
	ret z
	ex de,hl
	ret
.es:	or a
	sbc hl,de
	ret nz
	ld hl,0B6DCh
.pon:	ld (HLAST),hl
	pop hl				; (sale de H_POSE)
	ld hl,(HUMPHREY)
	ld (HX_ANT),hl
	ret
.es2:	or a
	sbc hl,de
	ret nz
	ld hl,0B88Ch
	jr .pon
HX_ANT:	dw 0
; EXPULSA (SITIO, cache llena; 30-11, Ruben: "BOM ralentiza mucho"): antes se vaciaba la cache entera y se redibujaban
; todas las casillas de la ventana (BOM cambia de color cada vuelta: un sitio nuevo cada vez y la cache se vaciaba a
; menudo). Ahora se elige un sitio que no use ninguna casilla de la ventana (FTOP..FTOP+9), por turno, y se olvida:
; VSL y DIB que lo nombren pasan a FFh. Sale con A = el sitio. Si todos se ven, como antes (VACIA_CACHE, sitio 0)
EXPULSA:
	ld hl,USADO
	ld b,NSLOT
.l:	ld (hl),0
	inc hl
	djnz .l
	ld c,0				; r = 0..6
.r:	ld a,c
	rrca
	rrca
	ld e,a
	and 0C0h
	ld l,a
	ld a,e
	and 3
	ld h,a				; r * 64
	ld a,(FTOP)
	ld e,a
	ld d,0
	add hl,de
	ld de,DIB
	add hl,de
	ld a,(FTOP)
	ld b,10
.n:	cp 64
	jr nc,.sr
	push af
	ld a,(hl)
	cp NSLOT
	jr nc,.nu
	push hl
	ld l,a
	ld h,0
	ld de,USADO
	add hl,de
	ld (hl),1
	pop hl
.nu:	pop af
	inc hl
	inc a
	djnz .n
.sr:	inc c
	ld a,c
	cp 7
	jr nz,.r
	ld a,(VICT)			; el siguiente libre por turno
	ld b,NSLOT
.v:	inc a
	cp NSLOT
	jr c,.v2
	xor a
.v2:	ld e,a
	ld d,0
	ld hl,USADO
	add hl,de
	ld a,(hl)
	or a
	ld a,e
	jr z,.ok
	djnz .v
	call VACIA_CACHE		; (todos a la vista)
	ld a,1
	ld (NLIBRE),a
	xor a
	ret
.ok:	ld (VICT),a
	ld c,a
	ld hl,VSL			; VSL y DIB que lo nombren, por averiguar
	ld b,0
.vs:	ld a,(hl)
	cp c
	jr nz,.vs2
	ld (hl),0FFh
.vs2:	inc hl
	djnz .vs
	ld hl,DIB
	ld de,7*64
.db:	ld a,(hl)
	cp c
	jr nz,.db2
	ld (hl),0FFh
.db2:	inc hl
	dec de
	ld a,d
	or e
	jr nz,.db
	ld a,c
	ret
VICT:	db 0
USADO:	ds NSLOT
HLAST:	dw 0
RPAR_FIN:
	ld hl,0
	ld (HLAST),hl
	jp PREPARA_ELECTRICOS
; ------------------------------------------------------------------------------------------------
; v1.1 (2-12-2026, Ruben): MENU CON CURSOR, como la MSX1 v1.1 (v1.27 de sprites.asm). Una flecha a la izquierda de
; TECLADO, JOYSTICK, DIFICULTAD, EMPEZAR y REEMPEZAR (sin las letras de antes) sube y baja con los cursores o el
; joystick 1 y se confirma con la barra o el boton 1. Las teclas T, J, D, E y A siguen como atajos. Al confirmar
; EMPEZAR o REEMPEZAR, el control de la partida es el aparato usado. Aqui la flecha se pinta en la pagina 0.
; MENU_DESP: A = 0 (nada) o la opcion elegida: 1 teclado, 2 joystick, 3 dificultad, 4 empezar, 5 reempezar.
MENU_DESP:
	or a
	jr nz,.op
	ld a,5				; nada con el cursor: las teclas de antes, como atajos
	call SNSMAT			; (T aqui; E, J, D y A en el codigo original, desde 4CDAh)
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
	jp z,4CE3h			; empezar (la tecla E)
	jp L_4A8D			; reempezar (la tecla A)
; MENU_LEE: cursores (fila 8 con SNSMAT: con IM 2 la BIOS no rellena su bufer), joystick 1, barra y boton. Solo
; cuenta lo recien pulsado (M_ANT). Mueve y pinta la flecha. Devuelve A como MENU_DESP.
MENU_LEE:
	ld hl,M_CNT			; (1 de cada 16 pasadas: el bucle del menu lleva el tempo de la musica)
	dec (hl)
	jr nz,.solo
	ld (hl),16
	ld a,8
	call SNSMAT
	cpl
	ld b,a				; bit 5 arriba, bit 6 abajo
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
	ld c,a				; C = lo recien pulsado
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
; FLECHA_P: la flecha (C = FFh) o su hueco (C = 0) en la fila A (0-4) del menu, pagina 0, X 42-57
FLECHA_P:
	ld e,a
	ld d,0
	ld hl,M_Y
	add hl,de
	ld d,(hl)
	ld hl,FLECHA_D
	ld b,9
.l:	push bc
	ld e,21
	xor a
	call SETW
	ld b,8
.b:	ld a,(hl)
	and c
	out (98h),a
	inc hl
	djnz .b
	ei
	inc d
	pop bc
	djnz .l
	ret
FLECHA_D:	FLECHA_DATOS
M_Y:		db 44, 61, 77, 110, 126	; lineas de TECLADO, JOYSTICK, DIFICULTAD, EMPEZAR y REEMPEZAR
M_CUR:		db 3			; opcion del cursor (al arrancar, EMPEZAR)
M_DIB:		db 0FFh
M_CNT:		db 1			; donde esta pintada
M_ANT:		db 7			; lo que estaba pulsado en la pasada anterior
M_SRC:		db 0			; 1 = lo ultimo fue el boton del joystick; 0 = la barra
; TECLA_SALTO2: Z si esta pulsada la barra o el boton 1 del joystick 1 (M_SRC dice cual). Conserva BC, DE y HL.
TECLA_SALTO2:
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
	inc a				; Z si pulsado (FFh)
	ret nz
	inc a
	ld (M_SRC),a
	xor a
	ret
; MUS_BOT (MUSICA_HASTA_TECLA, 4150h): la musica de las pantallas se corta tambien con el boton (Z = fuera)
MUS_BOT:
	call TECLA_SALTO2
	ret z
	jp MUSICA
; AUTO_CTRL (MENU_DESP, al elegir EMPEZAR o REEMPEZAR): el control es el aparato con el que se ha confirmado
AUTO_CTRL:
	ld a,(L_4B30)
	cp 0C3h				; (JP: las rutinas de teclas apuntan al joystick)
	ld a,(M_SRC)
	jr z,.esjoy
	or a
	ret z
	ld hl,JOY_DERECHA
	ld ix,L_4B30
	ld b,5
.l:	ld (ix+0),0C3h
	ld (ix+1),l
	ld (ix+2),h
	ld de,8
	add ix,de
	ld de,4
	add hl,de
	djnz .l
	ld bc,D_4A32
.col:	ld a,7
	ld (D_4A24),a
	ld (D_4A32),a
	ld a,5
	ld (bc),a
	ret
.esjoy:	or a
	ret nz
	call PON_TECLAS
	db 40h,08h,20h,08h,10h,08h,80h,08h,01h,08h	; cursores girados y barra (como MODO_TECLADO, 4ABFh)
	ld bc,D_4A24
	jr .col
	ASSERT $ <= 0C000h
	org 4CD0h			; OPCIONES_MENU (v1.1): el menu con cursor en lugar de mirar las teclas una a una
	call MENU_LEE
	jp MENU_DESP
	org 5532h+1			; ESPERA (rotulos y records): tambien con el boton del joystick
	dw TECLA_SALTO2
	org 554Ch+1
	dw TECLA_SALTO2
	org 4150h			; MUSICA_HASTA_TECLA
	call MUS_BOT
	org 7C03h
	call FIN_ROTULO
	org 7C1Eh
	call FIN_ESPERA
	org 6D36h			; ELECTRICOS: la loseta movil al pasar de casilla (RIDESW, MSX2+ p33)
	jp RIDESW
	org 7AC6h+1			; EMPIEZA_VIDA: CALL PREPARA_ELECTRICOS (y borra RPAR)
	dw RPAR_INI
	org 7E3Bh			; PREPARA_ELECTRICOS: la casilla donde empieza la loseta movil (PE_TILE)
	call PE_TILE
	ds 5,0
	include "v120.inc"		; baldosa movil y teletransporte (version MSX1 v1.17d-v1.17i)
	org TECLA_DERECHA+1		; teclas: cursores y barra (antes P, O, A, Q y barra)
	db 08h
	org TECLA_DERECHA+6
	db 40h
	org TECLA_IZQUIERDA+1
	db 08h
	org TECLA_IZQUIERDA+6
	db 20h
	org TECLA_ABAJO+1
	db 08h
	org TECLA_ABAJO+6
	db 10h
	org TECLA_ARRIBA+1
	db 08h
	org TECLA_ARRIBA+6
	db 80h

; ------------------------------------------------------------------------------------------------
	org 0E290h
CODIGO:
	jp JUEGO			; E290h: entrada (el arranque de la ROM pone antes E293h y E294h)
SLOT_ROM:	db 0			; E293h
SLOT_RAM:	db 0			; E294h
FACIL:		db 0			; E295h: dificultad (0 normal, 1 «ten piedad»; D en el menu)
MUS_OK:		db 0			; E296h: 1 = hay RAM para la musica (128 KB o mas; lo pone el arranque)
ENE_BANCO	equ 11			; primer banco de la ROM con los enemigos (14 tipos por banco)
; JUEGO: entrada desde el arranque de la ROM (pagina 0 BIOS, 1-3 RAM con el motor). Como ARRANQUE y MENU del
; original sin sus pantallas.
JUEGO:
	di
	ld sp,PILA
	call PON_INT
	xor a
	ld (FASE),a
	inc a
	ld (D_6579),a
	xor a
	ld (OLD0),a			; (8000h-84DBh viene con basura de la imagen)
	ld (OLD1),a
	ld (NFIG),a
	ld (HFLIP),a
	call TABLA_ESPEJO		; (sin la musica del titulo, L_7C8A: aqui ya se han visto las pantallas)
	ld a,(RG9SAV)
	and 2				; 50 Hz?
	ld a,6
	jr z,.h
	ld a,5
.h:	ld (PASO),a
	jp MENU				; el menu del juego (menu.inc: se ve con la pantalla de GfxForge)

NADA:	ret

; ------------------------------------------------------------------------------------------------
; Musica: los 10 rags (ChipForge, PSG). El reproductor esta en el segmento 4 de la RAM y el bloque de los rags en
; el 5 (los copia el arranque); mientras suena se ven en las paginas 1 y 2 (FDh = 4, FEh = 5), con la pila en el
; segmento 4, y luego vuelven los del juego (2 y 1). Los efectos del juego se quedan el canal C y el ruido
; (cf_sfx_mask) unos cuadros: ESCRIBE_SFX.
SEG_REP	equ 4
SEG_DAT	equ 5
MUS_FRAME:				; (H.TIMI, con DI)
	ld a,(MUS_ON)
	or a
	ret z
	ld a,(MUS_BUSY)
	or a
	ret nz
	inc a
	ld (MUS_BUSY),a
	ld (MUS_SP),sp
	call MUS_SEG
	ld sp,7FF0h
	ld a,(SFX_T)
	or a
	jr z,.m
	dec a
	ld (SFX_T),a
	jr nz,.m
	ld (SFX_MASK),a			; acabado el efecto, el canal C vuelve a la musica
.m:	ld a,(SFX_MASK)
	ld (cf_sfx_mask),a
	ld a,(SFX_MIX)
	ld (cf_sfx_mix),a
	call cf_frame
	di
	jr MUS_FIN
MUS_INIT:				; A = subcancion (rag)
	ld b,a
	ld a,(MUS_OK)
	or a
	ret z
	ld a,b
	di
	push af
	call MUS_STOP_
	pop af
	ld (MUS_SUB),a
	ld a,1
	ld (MUS_BUSY),a
	ld (MUS_SP),sp
	call MUS_SEG
	ld sp,7F00h
	ld a,1
	ld (cf_detected),a		; (sin buscar chips: es el PSG; la busqueda llama a la BIOS)
	ld (cf_hzcomp),a		; compuestos a 60 Hz: a 50 Hz, dos pasos cada 5 cuadros
	ld hl,8000h
	ld a,(MUS_SUB)
	call cf_init
	di
	ld a,1
	ld (MUS_LISTO),a
	call MUS_FIN
	ei
	ret
MUS_STOP:				; silencio (antes de las pantallas fijas y de las musicas del juego)
	di
	call MUS_STOP_
	ei
	ret
MUS_STOP_:
	xor a
	ld (MUS_LISTO),a
	ld a,(MUS_ON)
	or a
	ret z
	xor a
	ld (MUS_ON),a
	inc a
	ld (MUS_BUSY),a
	ld (MUS_SP),sp
	call MUS_SEG
	ld sp,7F00h
	call cf_stop
	di
	ld a,8				; (30-11, Ruben: el canal A seguia sonando en FASE TERMINADA) volumenes a 0
.v:	out (0A0h),a
	ld c,a
	xor a
	out (0A1h),a
	ld a,c
	inc a
	cp 11
	jr nz,.v
MUS_FIN:				; los segmentos del juego, su pila y fuera
	ld a,2
	out (0FDh),a
	ld a,1
	out (0FEh),a
	ld sp,(MUS_SP)
	xor a
	ld (MUS_BUSY),a
	ret
MUS_SEG:				; (sin tocar la pila despues: la pagina 2 cambia)
	pop hl
	ld a,SEG_REP
	out (0FDh),a
	ld a,SEG_DAT
	out (0FEh),a
	jp (hl)

; ------------------------------------------------------------------------------------------------
; Interrupciones: H.TIMI (retrazado) pone R#23, la pagina que se ve y el aviso de linea; H.KEYI, en el aviso
; de linea (fin de la linea 188, 3 lineas de margen en negro), pasa al marcador: pagina 3, R#23 = 4 y sin sprites.
PON_INT:
	di
	ld a,0C3h
	ld (H_KEYI),a
	ld hl,INT_LINEA
	ld (H_KEYI+1),hl
	ld (H_TIMI),a
	ld hl,INT_CUADRO
	ld (H_TIMI+1),hl
	ld a,high IM2_TAB		; (modo 2: sin la rutina de la BIOS, IM2_INT)
	ld i,a
	im 2
	ld a,(RG0SAV)
	or 10h				; aviso de linea
	ld (RG0SAV),a
	ld c,0
	jp REG
INT_CUADRO:
	ld a,(MODO)
	or a
	jr z,.solo			; pantallas del menu: nada que poner
	ld a,(RG0SAV)
	and 10h
	ld a,08h
	jr nz,.r8
	ld a,2Ah			; (rotulo FASE, sin aviso de linea: el color 0 del marcador de la pagina 0, solido)
.r8:	ld c,8
	call REG			; sprites otra vez (R#8 = 08h: TP no, sprites si)
	call SCROLL			; A = la linea de arriba (SCR AND 255)
	ld (CAMV),a
	push af
	call MASCARA
	pop af
	ld c,23
	call REG
	ld a,(PAGV)
	rrca
	rrca
	rrca
	or 1Fh
	ld c,2
	call REG
	ld a,(CAMV)
	add a,188			; aviso 3 lineas antes: el cambio cae en la franja negra (lineas 189-191)
	ld c,19
	call REG
	ld a,1				; borra un aviso de linea que haya saltado con R#23 = 0 (CAMV 21-40: lineas del
	ld c,15				; borde) antes de cambiar R#19: si no, la pagina 3 se veria entera el cuadro siguiente
	call REG
	in a,(99h)
	xor a
	ld c,15
	call REG
INT_CUADRO.solo:
	ld hl,CUADROS
	inc (hl)
	ld a,1
	ld (CUADRO),a
	jp MUS_FRAME			; la musica despues de los registros (si no, el principio de la pantalla saldria mal)
REG:	out (99h),a
	ld a,c
	or 80h
	out (99h),a
	ret
INT_LINEA:
	ld a,1
	out (99h),a
	ld a,8Fh
	out (99h),a
	in a,(99h)			; S#1
	rra
	ld a,0
	out (99h),a
	ld a,8Fh
	out (99h),a
	ret nc
	ld a,4				; R#23 = 4: la linea 192 de la pantalla es la 196 de la pagina 3 (marcador) y las
	out (99h),a			; 189-191, las 193-195 (negras)
	ld a,80h+23
	out (99h),a
	ld a,7Fh
	out (99h),a
	ld a,80h+2
	out (99h),a
	ld a,2Ah
	out (99h),a
	ld a,80h+8
	out (99h),a
	ld a,120			; R#19 = 120: con R#23 = 4 ya no coincide en lo que queda de cuadro (si no, un
	out (99h),a			; aviso sobrante cerca del retrazado hacia que la BIOS perdiera el del cuadro y la
	ld a,80h+19			; pagina 3 se veia entera)
	out (99h),a
	ret

; ------------------------------------------------------------------------------------------------
; VDP
; SETW: escribir en la VRAM, pagina A (0-3), linea D, byte E de la linea
SETW:
	add a,a
	bit 7,d
	jr z,.b
	inc a
.b:	di
	out (99h),a
	ld a,80h+14
	out (99h),a
	ld a,d
	rrca
	and 80h
	or e
	out (99h),a
	ld a,d
	and 7Eh
	rrca
	or 40h
	out (99h),a
	ret				; (sin EI: quien escribe los datos los manda con DI y luego EI; la interrupcion
					; pone la tabla de sprites y cambiaria la direccion de la VRAM)
ESPERA_CE:
	di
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
	ei
	rra
	jr c,ESPERA_CE
	ret
; ORDEN: lanza la orden de CB tal cual
ORDEN:
	call ESPERA_CE
	di
	ld a,32
	out (99h),a
	ld a,80h+17
	out (99h),a
	ld hl,CB
	ld bc,0F9Bh
	otir
	ei
	ret
; VCOPIA: orden de CB (SX, SY, DX, DY, NX, NY y CMD puestos) partida en trozos que no crucen la costura del
; anillo (linea 255 -> 0 de la misma pagina) ni en el origen (si ANILLO_S) ni en el destino (si ANILLO_D).
VCOPIA:
	ld a,(CB+10)			; lineas que quedan
	ld b,a
	ld a,(ANILLO_D)
	or a
	jr z,.s
	ld a,(CB+6)
	neg				; hasta la costura (0 = 256)
	jr z,.s
	cp b
	jr nc,.s
	ld b,a
.s:	ld a,(ANILLO_S)
	or a
	jr z,.n
	ld a,(CB+2)
	neg
	jr z,.n
	cp b
	jr nc,.n
	ld b,a
.n:	ld a,(CB+10)
	sub b
	push af				; las que quedaran
	ld a,b
	ld (CB+10),a
	push bc
	call ORDEN
	pop bc
	pop af
	or a
	ret z
	ld (CB+10),a
	ld a,(CB+2)			; seguir B lineas mas abajo (en el anillo, la vuelta queda en la pagina)
	add a,b
	ld (CB+2),a
	ld a,(CB+6)
	add a,b
	ld (CB+6),a
	jr VCOPIA

; ------------------------------------------------------------------------------------------------
; Casillas
; La cache (40 sitios de 24x24 en la pagina 3) guarda casillas ya giradas y coloreadas. Cada sitio se conoce
; por su huella: grafico (valor AND 3Fh), color (D550h + valor) y suma de sus 9 caracteres. VSL dice el sitio
; de cada valor con su dibujo de ahora (0FFh: por averiguar); SH_COL y SH_SUM, lo que habia la vuelta anterior,
; para saber que valores han cambiado (las baldosas que se animan cambian de color cada pocas vueltas: cada
; variante se dibuja una vez y luego solo se copia).
; SITIO_V: A = valor -> A = su sitio (lo busca o lo dibuja; VSL al dia)
SITIO_V:
	ld l,a
	ld h,VSL/256
	ld a,(hl)
	cp 0FFh
	ret nz
	push hl
	ld a,l
	call SITIO
	pop hl
	ld (hl),a
	ret
; SITIO: A = valor -> A = sitio de la cache con su dibujo de ahora (lo dibuja si hace falta)
SITIO:
	ld c,a
	call HUELLA			; B = color, A = suma
	ld (H_SUMA),a
	ld a,c
	and 3Fh
	ld c,a				; grafico
	ld a,(NLIBRE)
	or a
	jr z,.nuevo
	ld d,a
	ld e,0
	ld hl,SLOTV
.b:	ld a,(hl)
	cp c
	jr nz,.n1
	inc hl
	ld a,(hl)
	cp b
	jr nz,.n2
	inc hl
	ld a,(H_SUMA)
	cp (hl)
	jr nz,.n3
	ld a,e
	ret
.n1:	inc hl
.n2:	inc hl
.n3:	inc hl
	inc e
	dec d
	jr nz,.b
.nuevo:	ld a,(NLIBRE)
	cp NSLOT
	jr c,.hay
	push bc
	call EXPULSA			; llena: se libera un sitio que no se vea (EXPULSA, 30-11)
	pop bc
	ld (SNUEVO),a
	jr .dir
.hay:	ld (SNUEVO),a
	inc a
	ld (NLIBRE),a
	dec a
.dir:	call DIR_SLOT
	ld (hl),c
	inc hl
	ld (hl),b
	inc hl
	ld a,(H_SUMA)
	ld (hl),a
	ld a,(SNUEVO)
	call DIBUJA_SLOT
	ld a,(SNUEVO)
	ret
; VACIA_CACHE: cache vacia, VSL y DIB por averiguar
VACIA_CACHE:
	xor a
	ld (NLIBRE),a
	ld hl,VSL
	ld b,0
.v:	ld (hl),0FFh
	inc hl
	djnz .v
	ld hl,DIB
	ld de,DIB+1
	ld bc,7*64-1
	ld (hl),0FFh
	ldir
	ret
; FOTO_HUELLAS: SH_COL y SH_SUM con lo de ahora
FOTO_HUELLAS:
	ld hl,D_D550
	ld de,SH_COL
	ld bc,256
	ldir
	ld b,0
.g:	push bc
	ld a,b
	call SUMA_G
	ld hl,SH_SUM
	ld e,b
	ld d,0
	add hl,de
	ld (hl),a
	pop bc
	inc b
	ld a,b
	cp 64
	jr nz,.g
	ret
SUMA_G:					; A = grafico -> A = suma de sus 9 caracteres (girando: las baldosas 21h/22h que se
	call DIR_DEF			; animan, ANIMA_COLORES, solo cambian el orden de los mismos caracteres)
	xor a
	ld e,9
.s:	rlca
	add a,(hl)
	inc hl
	dec e
	jr nz,.s
	ret
DIR_SLOT:				; HL = SLOTV + 3*A
	ld l,a
	ld h,0
	ld d,h
	ld e,l
	add hl,hl
	add hl,de
	ld de,SLOTV
	add hl,de
	ret
DIR_DEF:				; HL = DF02h + 9*A
	ld l,a
	ld h,0
	ld d,h
	ld e,l
	add hl,hl
	add hl,hl
	add hl,hl
	add hl,de
	ld de,D_DF02
	add hl,de
	ret


; ------------------------------------------------------------------------------------------------
; PREP_FASE: (EMPIEZA_FASE) graficos del motor, cache de las casillas de la fase y enemigos a la pagina 3
PREP_FASE:
	call PREPARA_GRAFICOS
	call QUITA
	ei
	call VACIA_CACHE
	call FOTO_HUELLAS
	ld hl,MAPA			; todas las casillas del mapa, a la cache
	ld bc,7*64
.m:	push bc
	push hl
	ld a,(hl)
	call SITIO_V
	pop hl
	pop bc
	inc hl
	dec bc
	ld a,b
	or c
	jr nz,.m
	; enemigos de la fase: los 4 tipos de su ficha en CE7Dh (byte AND 0FCh >> 2) y la mosca (17)
	ld hl,D_CE7D
	ld a,(FASE)
	or a
	jr z,.f0
	ld b,a
.f:	ld e,(hl)
	ld d,0
	add hl,de
	djnz .f
.f0:	ld de,TIPOS
	ld b,4
.t:	inc hl
	ld a,(hl)
	rrca
	rrca
	and 3Fh
	ld (de),a
	inc de
	inc hl
	djnz .t
	ld a,17
	ld (de),a
	; a la pagina 3: tipo k -> sitios 4k..4k+3 (cuadro, cuadro, y los mismos volteados), 10 por fila
	ld b,0
.e:	push bc
	ld hl,TIPOS
	ld e,b
	ld d,0
	add hl,de
	ld a,(hl)
	call CARGA_TIPO
	pop bc
	inc b
	ld a,b
	cp 5
	jr nz,.e
	; FIGT_DIN: graficos de los 4 tipos: el original (927Ch + 120h * tipo, y +90h: cuadros 0 y 1) en los sitios 4k y
	; 4k+1; lo que prepara el motor (C3FCh + 2A0h * k: cuadro 0, y +150h: su espejo) en 4k y 4k+2, animados
	ld ix,FIGT_DIN
	ld b,0
.d:	push bc
	ld hl,TIPOS
	ld e,b
	ld d,0
	add hl,de
	ld l,(hl)
	ld h,0
	add hl,hl
	add hl,hl
	add hl,hl
	add hl,hl
	add hl,hl			; *32
	ld d,h
	ld e,l
	add hl,hl
	add hl,hl
	add hl,hl			; *256
	add hl,de			; *288 = 120h
	ld de,927Ch
	add hl,de
	ld a,b
	add a,a
	add a,a
	ld c,a				; sitio 4k
	call FDIN
	ld de,90h
	add hl,de
	inc c
	call FDIN
	pop bc
	push bc
	ld hl,0C3FCh
	ld de,2A0h
	inc b
	jr .k1
.k:	add hl,de
.k1:	djnz .k
	pop bc
	push bc
	ld a,b				; (C3FCh: cuadro 0; +150h: su espejo. El motor no los anima: aqui alternan con
	add a,a				; el cuadro 1, marca 80h)
	add a,a
	ld c,a
	call FDIN
	ld (ix-1),80h
	ld de,150h
	add hl,de
	inc c
	inc c
	call FDIN
	ld (ix-1),80h
	pop bc
	inc b
	ld a,b
	cp 4
	jr nz,.d
	ld a,1
	ld (NUEVA),a
	ret
FDIN:					; entrada de FIGT en IX: clave HL, sitio C de la pagina 3 (24x24)
	push hl
	ld (ix+0),l
	ld (ix+1),h
	ld a,c
	call POS_SITIO			; D = linea, E = byte
	ld a,e
	add a,a
	ld (ix+2),a
	ld (ix+3),d
	ld (ix+4),3
	ld (ix+5),24
	ld (ix+6),24
	ld (ix+7),0
	ld de,8
	add ix,de
	pop hl
	ret
; CARGA_TIPO: tipo A (0-29) a los sitios 4B..4B+3 de la pagina 3 (cuadro 0, 1, 0 volteado, 1 volteado),
; desde la ROM: banco ENE_BANCO + tipo/14, 1152 bytes por tipo (4 x 24 lineas x 12 bytes)
POS_SITIO:				; A = sitio -> D = linea (24 * (A/10)), E = byte (12 * (A%10))
	ld d,0
.a:	cp 10
	jr c,.b
	sub 10
	inc d
	jr .a
.b:	ld e,a
	add a,a
	add a,e
	add a,a
	add a,a
	ld e,a
	ld a,d
	add a,a
	add a,a
	add a,a
	ld d,a
	add a,a
	add a,d
	ld d,a
	ret

; ROM_A_VRAM: BC bytes de la ROM (banco RB_BANCO, direccion RB_SRC en 8000h-BFFFh) al puerto 98h (la direccion
; de la VRAM ya puesta). Mientras, las paginas 1 y 2 son la ROM: la pila pasa a la pagina 3.
ROM_A_VRAM:
	di
	ld (PILA_G),sp
	ld sp,PILA_ROM
	push bc
	call ROM_EN
	ld a,(RB_BANCO)
	ld (7000h),a
	pop bc
	ld hl,(RB_SRC)
	ld a,(RB_PAL)			; 0: datos (98h); 1: paleta (9Ah)
	or a
	ld a,98h
	jr z,.pu
	ld a,9Ah
.pu:	ld (.o+2),a			; (OUT (n),A automodificado)
.o:	ld a,(hl)
	out (98h),a
	inc hl
	dec bc
	ld a,b
	or c
	jr nz,.o
	call RAM_EN
	ld sp,(PILA_G)
	ei
	ret
ROM_EN:					; paginas 1 y 2 a la ROM
	ld a,(SLOT_ROM)
	push af
	ld h,40h
	call ENASLT
	pop af
	ld h,80h
	jp ENASLT
RAM_EN:
	ld a,(SLOT_RAM)
	push af
	ld h,40h
	call ENASLT
	pop af
	ld h,80h
	call ENASLT
	di
	ret

; ------------------------------------------------------------------------------------------------
; ANOTA (en 746Ch, dentro de DIBUJA_FIGURA): apunta la figura IX en lugar de componerla. El grafico que el motor
; iba a dibujar (IX+10/11) se busca en FIGT, que dice donde esta girado y coloreado en la VRAM (SX, SY, pagina,
; ancho y alto). Humphrey se guarda aparte (va encima de todo).
ANOTA:
	ld e,(ix+10)
	ld d,(ix+11)
	call H_POSE			; (Humphrey parado tras ir de lado: sigue de lado)
	ld hl,0B43Ch			; Humphrey de lado: el motor lo voltea en su sitio (VOLTEA_H lleva la cuenta)
	or a
	sbc hl,de
	jr nz,.bus
	ld a,(HFLIP)
	or a
	jr z,.bus
	ld de,0B43Dh			; (su gemelo volteado, en FIGT con esta clave)
.bus:	call H_ANIM			; (y su segundo cuadro: H_ANIM)
	ld b,NEST
	call BUSCA_F
	jr z,.ok
	ld hl,FIGT_DIN
	ld b,16
	call BUSCA_F
	ret nz				; no esta: no se pinta
	jr .ok
.ok:
	inc hl
	inc hl				; HL -> SX
	push hl				; (Humphrey va en la lista como los demas, en el orden en que los dibuja el
	ld a,(NFIG)			; juego: las moscas, despues, le pasan por delante)
	cp 24
	jr nc,.lleno
	inc a
	ld (NFIG),a
	dec a
	call FIG_PRI			; (su capa: FPRI)
	add a,a
	add a,a
	add a,a
	ld e,a
	ld d,0
	ld hl,FIGS
	add hl,de
	ex de,hl
.dest:	; entrada de 8 bytes: Y (2: x * 3/4), X (X0 + 144 - y * 3/4), SX, SY, pagina, ancho, alto
	push de
	call HXL			; (HL = linea de la x; Humphrey en el aire: HXL)
	nop
	nop
	nop
	nop
	nop
	nop
	pop de
	ex de,hl
	ld (hl),e
	inc hl
	ld (hl),d
	inc hl
	push hl
	call HY				; y; de F0h a FFh es por encima del borde (negativa)
	cp 0F0h
	jr c,.ypos
	neg
	ld l,a
	ld h,0
	call TRES_CUARTOS
	ld a,X0+144
	add a,l
	jr .yx
.ypos:	ld l,a
	ld h,0
	call TRES_CUARTOS
	ld a,X0+144
	sub l
.yx:	pop hl
	ld (hl),a
	inc hl
	ex de,hl
	pop hl				; SX en FIGT
	ld bc,5
	ldir
	ld a,(hl)			; desvio d (figuras sin girar mas anchas que altas): X + d, Y - d
	or a
	ret z
	cp 80h				; 80h: los dos cuadros de los enemigos (el motor no los anima): uno cada vuelta
	jr nz,.desv
	ld a,(ANIMT)
	or a
	ret z
	ex de,hl
	ld bc,-5
	add hl,bc			; -> SX
	ld a,(hl)
	add a,24
	ld (hl),a
	ret
.desv:	ex de,hl
	ld bc,-6
	add hl,bc			; -> X
	ld c,a
	add a,(hl)
	ld (hl),a
	dec hl
	ld d,(hl)
	dec hl
	ld e,(hl)
	ex de,hl
	ld a,c
	rla
	sbc a,a
	ld b,a				; BC = d con signo
	or a
	sbc hl,bc
	ex de,hl
	ld (hl),e
	inc hl
	ld (hl),d
	ret
.lleno:	pop hl
	ret

BUSCA_F:				; clave DE en B entradas desde HL -> Z y HL en la entrada
	ld a,(hl)
	cp e
	jr nz,.no
	inc hl
	ld a,(hl)
	dec hl
	cp d
	ret z
.no:	ld a,l
	add a,8
	ld l,a
	jr nc,.c
	inc h
.c:	djnz BUSCA_F
	or 1
	ret
; VOLTEA_H (en 7831h, VOLTEA_FIGURA): el motor da la vuelta a un grafico en su sitio; si es el de Humphrey de
; lado, aqui se cambia de gemelo
VOLTEA_H:
	ld (D_78B0),a
	ld a,(ix+10)
	cp 3Ch
	ret nz
	ld a,(ix+11)
	cp 0B4h
	ret nz
	ld a,(HFLIP)
	xor 1
	ld (HFLIP),a
	ret

; ------------------------------------------------------------------------------------------------
; RENDER (en lugar de VUELCA_VRAM, una vez por vuelta del motor): tablero, camara, figuras y espera
RENDER:
	ei
	ld a,(NUEVA)
	or a
	jr z,.sl
	xor a
	ld (NUEVA),a
	ld a,(MUS_LISTO)		; el rag (preparado en FASE_ROTULO) empieza a sonar
	ld (MUS_ON),a
	call EMPIEZA_J
	ld hl,MSH
	ld b,9
.ms:	ld (hl),0FFh
	inc hl
	djnz .ms
	jr .todo
.sl:	ld a,(SALTA)			; vida nueva (EMPIEZA_VIDA pone DESPLAZAMIENTO a 0): la camara salta, no se
	or a				; desliza desde donde murio (como la MSX2+ p37)
	jr z,.ya
.todo:	xor a
	ld (SALTA),a
	call CAMARA_CEN			; (vida nueva: Humphrey centrado)
	ld hl,(CAMT)
	ld (CAM),hl
	ld (SCR),hl
	call TODO_TABLERO
.ya:	call CAMBIOS
	call MARCADOR
	call FIGS_COPIA
.cuadro:
	ld a,(CUADROS)			; cuadro de la vuelta (de 1 a PASO) para el paso intermedio de las figuras
	ld hl,ULTIMO
	sub (hl)
	inc a
	ld hl,PASO
	cp (hl)
	jr c,.fk
	ld a,(hl)
.fk:	ld (FK),a
	ld de,(CAMT)			; las filas del anillo, hasta la camara de la vuelta (CAMARA_G); lo que se ve lo
.c1:	ld hl,(CAM)			; mueve la interrupcion (SCROLL), linea a linea, detras de ella
	or a
	sbc hl,de
	jr z,.quieta
	ld bc,192
	jr c,.baja
	sbc hl,bc
	jr nc,.salto
	ld hl,(CAM)
	dec hl
	ld (CAM),hl
	push de
	call FILAS_ARRIBA
	pop de
	jr .c1
.baja:	add hl,bc
	jr nc,.salto
	ld hl,(CAM)
	inc hl
	ld (CAM),hl
	push de
	call FILAS_ABAJO
	pop de
	jr .c1
.salto:	ld hl,(CAMT)			; salto grande (teletransporte): de golpe
	ld (CAM),hl
	ld (SCR),hl
	call TODO_TABLERO
.quieta:
	call PINTA_FIGURAS
	call ESPERA_CE
	ld a,(PAGH)
	ld (PAGV),a
	xor a
	ld (CUADRO),a
.esp:	halt
	ld a,(CUADRO)
	or a
	jr z,.esp
	ld a,(CUADROS)
	ld hl,ULTIMO
	sub (hl)
	ld hl,PASO
	cp (hl)
	jp c,.cuadro
	ld a,(CUADROS)
	ld (ULTIMO),a
	ld a,(ANIMT)
	xor 1
	ld (ANIMT),a
	xor a
	ld (NFIG),a
	ret

TRES_CUARTOS:				; HL = linea de la coordenada HL (X_FIG: 24 * (HL / 32) + HL AND 1Fh)
	jp X_FIG

; TODO_TABLERO: dibuja todas las filas de la ventana (las que caben desde CAM)
TODO_TABLERO:
	ld hl,(CAM)
	call FILA_DE			; A = CAM / 24
	ld (FTOP),a
	ld b,10
.f:	push bc
	push af
	call DIBUJA_FILA
	pop af
	inc a
	pop bc
	djnz .f
	ret
FILA_DE:				; A = HL / 24 (HL < 1536)
	ld a,-1
	ld de,24
.d:	inc a
	or a
	sbc hl,de
	jr nc,.d
	ret
; FILAS_ABAJO / FILAS_ARRIBA: la ventana son las filas FTOP..FTOP+9 (240 lineas del anillo de 256)
FILAS_ABAJO:
	ld hl,(CAM)
	call FILA_DE
	ld hl,FTOP
	cp (hl)
	ret z
	ld (hl),a
	add a,9
	jp DIBUJA_FILA
FILAS_ARRIBA:
	ld hl,(CAM)
	call FILA_DE
	ld hl,FTOP
	cp (hl)
	ret z
	ld (hl),a
	jp DIBUJA_FILA

; DIBUJA_FILA: fila A del tablero (columna A del mapa original; 0-63) en la pagina 2 y copiada a la 0 y la 1
DIBUJA_FILA:
	cp 64
	ret nc
	ld (FN),a
	call DIB_PISA			; (las filas FN +-10 y +-11 comparten lineas del anillo con esta)
	ld b,7
.c:	push bc
	ld a,b
	dec a				; r = fila del mapa (0-6)
	ld (FR),a
	call CELDA
	pop bc
	djnz .c
	; copia de la fila a las paginas 0 y 1
	ld a,(FN)
	call LINEA_FILA
	ld (CB+2),a
	ld (CB+6),a
	ld a,2
	ld (CB+3),a
	ld hl,X0
	ld (CB+0),hl
	ld (CB+4),hl
	ld hl,168
	ld (CB+8),hl
	ld a,0D0h
	ld (CB+14),a
	ld a,1
	ld (ANILLO_S),a
	ld (ANILLO_D),a
	ld b,2
.p:	push bc
	ld a,b
	dec a
	ld (CB+7),a
	ld a,(FN)
	call LINEA_FILA
	ld (CB+2),a
	ld (CB+6),a
	ld a,2
	ld (CB+3),a
	ld hl,24
	ld (CB+10),hl
	call VCOPIA
	pop bc
	djnz .p
	ret
LINEA_FILA:				; A = (24 * A) AND 255
	ld e,a
	add a,a
	add a,e
	add a,a
	add a,a
	add a,a
	ret
; CELDA: casilla (FN, FR) de MAPA a la pagina 2 (desde la cache); en DIB queda el sitio dibujado.
; Sale con Z si ya estaba (no hace nada), NZ si la ha dibujado.
CELDA:
	ld a,(FR)
	rrca
	rrca
	and 0C0h
	ld l,a
	ld a,(FR)
	rrca
	rrca
	and 3
	ld h,a				; FR * 64
	ld a,(FN)
	add a,l
	ld l,a
	push hl
	ld de,MAPA
	add hl,de
	ld a,(hl)
	call SITIO_V
	pop hl
	ld de,DIB
	add hl,de
	cp (hl)
	ret z
	ld (hl),a
	call POS_SITIO
	ld a,d
	add a,72
	ld (CB+2),a
	ld a,3
	ld (CB+3),a
	ld l,e
	ld h,0
	add hl,hl
	ld (CB+0),hl
	ld a,(FR)			; X = X0 + (6 - r) * 24
	ld b,a
	ld a,6
	sub b
	call LINEA_FILA
	add a,X0
	ld l,a
	ld h,0
	ld (CB+4),hl
	ld a,(FN)
	call LINEA_FILA
	ld (CB+6),a
	ld a,2
	ld (CB+7),a
	ld hl,24
	ld (CB+8),hl
	ld (CB+10),hl
	ld a,0D0h
	ld (CB+14),a
	xor a
	ld (ANILLO_S),a
	inc a
	ld (ANILLO_D),a
	call VCOPIA
	or 1				; NZ
	ret

; CAMBIOS: (1) valores cuyo dibujo ha cambiado (color o caracteres): VSL por averiguar; (2) celdas de la
; ventana cuyo sitio ya no es el dibujado: se redibujan en las paginas 2, 0 y 1
CAMBIOS:
	ld b,0
.g:	push bc
	ld a,b
	call SUMA_G
	ld c,a
	pop de				; D = grafico
	push de
	ld hl,SH_SUM
	ld e,d
	ld d,0
	add hl,de
	ld a,c
	cp (hl)
	jr z,.gi
	ld (hl),a
	ld h,VSL/256			; los 4 valores con ese grafico
	ld l,e
	ld (hl),0FFh
	ld a,l
	add a,64
	ld l,a
	ld (hl),0FFh
	add a,64
	ld l,a
	ld (hl),0FFh
	add a,64
	ld l,a
	ld (hl),0FFh
.gi:	pop bc
	inc b
	ld a,b
	cp 64
	jr nz,.g
	ld hl,D_D550
	ld de,SH_COL
	ld b,0
.c:	ld a,(de)
	cp (hl)
	jr z,.ci
	ld a,(hl)
	ld (de),a
	push hl
	ld h,VSL/256
	ld l,e
	ld (hl),0FFh
	pop hl
.ci:	inc hl
	inc e
	djnz .c
	; 2) la ventana
	ld a,(FTOP)
	ld (FN),a
	ld b,10
.f:	push bc
	ld a,(FN)
	cp 64
	jr nc,.sf
	ld b,7
.cc:	push bc
	ld a,b
	dec a
	ld (FR),a
	call CELDA_3
	pop bc
	djnz .cc
.sf:	ld hl,FN
	inc (hl)
	pop bc
	djnz .f
	ret
CELDA_3:				; la celda (FN, FR) en las paginas 2, 0 y 1 si ha cambiado
	call CELDA
	ret z
	ld a,(CB+4)
	ld l,a
	ld h,0
	ld (CB+0),hl
	ld a,(FN)
	call LINEA_FILA
	jp CELDA_01

; ------------------------------------------------------------------------------------------------
; Figuras: FIGS (lo que apunto el motor en esta vuelta) se copia a FIGV, que es lo que se pinta en cada cuadro;
; Humphrey (HUM_E) va el ultimo
FIGS_COPIA:
	ld a,(NFIGV)			; lo de la vuelta anterior (Y y X), a FIGP (para ir de alli a lo nuevo poco a poco)
	ld (NFIGP),a
	or a
	jr z,.np
	ld b,a
	ld hl,FIGV
	ld de,FIGP
.cp:	push bc
	ld bc,3
	ldir
	ld bc,5
	add hl,bc
	pop bc
	djnz .cp
.np:	call FIGS_ORDEN			; (de abajo arriba: el resto, Humphrey, las moscas)
.h:	ld a,(NFIG)
	ld (NFIGV),a
	; FIGA: de donde viene cada figura: la de la vuelta anterior mas cercana (a menos de 24 px), si la hay
	ld b,a
	ld ix,FIGV
	ld iy,FIGA
.a:	push bc
	call DE_DONDE
	ld bc,8
	add ix,bc
	inc iy
	inc iy
	inc iy
	pop bc
	djnz .a
	ret
DE_DONDE:
	ld a,(ix+0)			; por defecto, donde esta
	ld (iy+0),a
	ld a,(ix+1)
	ld (iy+1),a
	ld a,(ix+2)
	ld (iy+2),a
	ld a,0FFh
	ld (MEJOR),a
	ld a,(NFIGP)
	or a
	ret z
	ld b,a
	ld hl,FIGP
.p:	push bc
	push hl
	ld e,(hl)
	inc hl
	ld d,(hl)
	inc hl
	ld c,(hl)			; X anterior
	push hl
	ld l,(ix+0)
	ld h,(ix+1)
	or a
	sbc hl,de			; dY
	call ABS_HL
	ld a,h
	or a
	jr nz,.lejos
	ld a,l
	cp 24
	jr nc,.lejos
	ld b,a
	ld a,(ix+2)
	sub c
	jr nc,.dx
	neg
.dx:	cp 24
	jr nc,.lejos
	add a,b				; distancia
	ld hl,MEJOR
	cp (hl)
	jr nc,.lejos
	ld (hl),a
	ld (iy+0),e
	ld (iy+1),d
	ld (iy+2),c
.lejos:	pop hl
	pop hl
	ld bc,3
	add hl,bc
	pop bc
	djnz .p
	ret
; INTERPOLA: HL = de donde viene, DE = donde esta -> HL = el punto del cuadro FK de PASO (de 1 a PASO)
INTERPOLA:
	ex de,hl
	push de
	or a
	sbc hl,de			; HL = recorrido
	ld a,h
	ld (SIGNO),a
	call ABS_HL
	ld a,(FK)
	ld b,a
	ld d,h
	ld e,l
	ld hl,0
.m:	add hl,de
	djnz .m				; recorrido * FK
	ld a,(PASO)
	ld e,a
	ld d,0
	ld bc,-1
.d:	inc bc
	or a
	sbc hl,de
	jr nc,.d			; BC = / PASO
	ld h,b
	ld l,c
	ld a,(SIGNO)
	bit 7,a
	jr z,.pos
	xor a
	sub l
	ld l,a
	sbc a,a
	sub h
	ld h,a
.pos:	pop de
	add hl,de
	ret
; PINTA_FIGURAS: en la pagina que no se ve (PAGH): borra lo pintado alli la otra vez y pinta las figuras
PINTA_FIGURAS:
	ld a,(PAGV)
	xor 1
	ld (PAGH),a
	ld hl,OLD0
	jr z,.p
	ld hl,OLD1
.p:	call TODO_PAG			; (OLDP = HL; y la pagina entera si CELDA_01 no tuvo sitio)
	ld a,(hl)			; cuantas
	or a
	jr z,.pinta
	ld b,a
	inc hl
.b:	push bc
	ld a,(hl)			; linea
	ld (CB+2),a
	ld (CB+6),a
	inc hl
	ld a,(hl)			; X (par)
	ld (CB+0),a
	ld (CB+4),a
	inc hl
	ld a,(hl)			; ancho (par)
	ld (CB+8),a
	inc hl
	ld a,(hl)			; alto
	ld (CB+10),a
	inc hl
	push hl
	xor a
	ld (CB+1),a
	ld (CB+5),a
	ld (CB+9),a
	ld (CB+11),a
	ld a,2
	ld (CB+3),a
	ld a,(PAGH)
	ld (CB+7),a
	ld a,0D0h
	ld (CB+14),a
	ld a,1
	ld (ANILLO_S),a
	ld (ANILLO_D),a
	call VCOPIA
	pop hl
	pop bc
	djnz .b
.pinta:	ld hl,(OLDP)
	ld (hl),0
	ld a,(NFIGV)
	or a
	ret z
	ld b,a
	ld ix,FIGV
	ld iy,FIGA
.f:	push bc
	call PINTA_UNA
	ld bc,8
	add ix,bc
	inc iy
	inc iy
	inc iy
	pop bc
	djnz .f
	ret
; PINTA_UNA: figura IX (Y 2 bytes, X, SX, SY, pagina, ancho, alto) en la pagina PAGH si cae en la ventana
PINTA_UNA:
	ld a,(ix+6)
	or a
	ret z				; (Humphrey aun sin grafico)
	ld l,(iy+0)			; posicion de este cuadro: de FIGA a la de ahora
	ld h,(iy+1)
	ld e,(ix+0)
	ld d,(ix+1)
	call INTERPOLA
	ld (FIY),hl
	ld l,(iy+2)
	ld h,0
	ld e,(ix+2)
	ld d,0
	call INTERPOLA
	ld a,l
	ld (FIX),a
	ld hl,(FIY)
	ld de,(CAM)
	or a
	sbc hl,de
	ld de,40
	add hl,de
	ld a,h
	or a
	ret nz
	ld a,l
	cp 192+40
	ret nc
	; recorte a las columnas del tablero (X0 a X0+167): FX, FW y el desplazamiento del origen FS
	ld a,(FIX)
	ld (FX),a
	ld a,(ix+6)
	ld (FW),a
	xor a
	ld (FS),a
	ld a,(FX)
	cp X0
	jr nc,.der
	ld b,a
	ld a,X0
	sub b				; lo que sobra por la izquierda
	ld (FS),a
	ld b,a
	ld a,(FW)
	sub b
	ret c
	ret z
	ld (FW),a
	ld a,X0
	ld (FX),a
.der:	ld a,(FX)
	ld b,a
	ld a,X0+168
	sub b				; sitio hasta el borde derecho
	ret c
	ret z
	ld b,a
	ld a,(FW)
	cp b
	jr c,.cabe
	ld a,b
	ld (FW),a
.cabe:
	; borrado para la proxima vez en esta pagina: linea, X par, ancho par, alto
	ld hl,(OLDP)
	ld a,(hl)
	cp 25
	ret nc
	inc (hl)
	add a,a
	add a,a
	inc a
	ld e,a
	ld d,0
	add hl,de
	ld a,(FIY)
	ld (hl),a
	inc hl
	ld a,(FX)
	ld c,a
	and 0FEh
	ld (hl),a
	inc hl
	ld a,c
	and 1
	ld c,a
	ld a,(FW)
	add a,c
	inc a
	and 0FEh
	ld (hl),a
	inc hl
	ld a,(ix+7)
	ld (hl),a
	; LMMM con transparencia
	ld a,(FS)
	add a,(ix+3)
	ld (CB+0),a
	ld a,(ix+4)
	ld (CB+2),a
	ld a,(ix+5)
	ld (CB+3),a
	ld a,(FX)
	ld (CB+4),a
	ld a,(FIY)
	ld (CB+6),a
	ld a,(PAGH)
	ld (CB+7),a
	ld a,(FW)
	ld (CB+8),a
	ld a,(ix+7)
	ld (CB+10),a
	xor a
	ld (CB+1),a
	ld (CB+5),a
	ld (CB+9),a
	ld (CB+11),a
	ld (ANILLO_S),a
	inc a
	ld (ANILLO_D),a
	ld a,98h
	ld (CB+14),a
	jp VCOPIA

; ------------------------------------------------------------------------------------------------
; BALD_ROM (desde BALDOSA): la casilla rehecha de la ROM (baldosas.py) al sitio SL_N de la cache, si esta.
; BH_H = huella de sus 72 bytes de dibujo, BH_C = color. Las paginas 1 y 2 pasan a la ROM con el puerto A8h (solo
; si el cartucho no esta en un slot expandido) y con las interrupciones permitidas (la musica se salta mientras:
; MUS_BUSY). Tabla (banco 31): 256+1 direcciones de cubo (por el byte alto de la huella) y entradas de 4 bytes:
; byte bajo, color, banco, numero (288 bytes cada casilla, 56 por banco desde el 20). Sale con C si la ha copiado.
BALD_ROM:
	ld a,(SLOT_ROM)
	or a
	ret m				; (NC: la dibuja el codigo de siempre)
	ld hl,(BH_H)
	ld a,(BH_C)
	ld c,a
	di
	ld (PILA_G),sp
	ld sp,PILA_B
	ld a,1
	ld (MUS_BUSY),a
	in a,(0A8h)
	ld (BA8),a
	and 0C3h
	ld b,a
	ld a,(SLOT_ROM)
	and 3
	rlca
	rlca
	ld e,a
	rlca
	rlca
	or e
	or b
	out (0A8h),a
	ld (RA8),a			; (30-11, cuelgue de Ruben al empezar la fase 2: con la ROM puesta y EI, la
	ld a,31				; interrupcion de la BIOS hacia una llamada entre slots y perdia la pagina 3.
	ld (7000h),a			; Ahora la busqueda va con DI y cada fila se copia con DI, poniendo y quitando
					; la ROM: las interrupciones solo llegan con la RAM en su sitio)
	ld b,l				; byte bajo
	ld l,h
	ld h,40h
	add hl,hl			; 8000h + 2 * byte alto
	ld e,(hl)
	inc hl
	ld d,(hl)
	inc hl
	ld a,(hl)
	inc hl
	ld h,(hl)
	ld l,a
	ex de,hl			; HL = primera entrada, DE = fin
.b:	ld a,l
	cp e
	jr nz,.c
	ld a,h
	cp d
	jr z,.no
.c:	ld a,(hl)
	cp b
	jr nz,.sig
	inc hl
	ld a,(hl)
	inc hl
	cp c
	jr nz,.s2
	ld a,(BH_S)
	cp (hl)
	jr z,.si
.s2:	dec hl
	dec hl
.sig:	inc hl
	inc hl
	inc hl
	inc hl
	inc hl
	jr .b
.si:	inc hl
	ld a,(hl)
	inc hl
	ld l,(hl)
	ld (7000h),a
	ld h,l				; HL = 8000h + 288 * n
	ld e,l
	ld l,0
	ld d,l
	ex de,hl
	add hl,hl
	add hl,hl
	add hl,hl
	add hl,hl
	add hl,hl
	add hl,de
	ld de,8000h
	add hl,de
	ld b,24
.f:	push bc
	di
	ld a,(RA8)
	out (0A8h),a
	ld a,(SL_Y)
	ld d,a
	inc a
	ld (SL_Y),a
	ld a,(SL_X)
	ld e,a
	ld a,3
	call SETW
	ld bc,0C98h
	otir
	ld a,(BA8)
	out (0A8h),a
	ei
	pop bc
	djnz .f
	scf
	jr .fin
.no:	or a
.fin:	di
	ld a,(BA8)
	out (0A8h),a
	ld a,0
	ld (MUS_BUSY),a
	ld sp,(PILA_G)
	ei
	ret
; A_AIRE (A_COMUN en el salto; como la MSX2+ p32: saltando hacia una esquina no se deslizaba). En el aire Humphrey
; va corrido (x - 10h, y - 8: dibujado en alto) y el juego mira las casillas desde su sombra (D_66E5, L_6689); ASISTE
; miraba la alineacion de Humphrey (en el aire, alineada: "pared"). Ahora recoloca la sombra (dos veces) y lo que se
; mueva se le suma a Humphrey. HL = HUMPHREY (X) o HUMPHREY+2 (Y); en la pila, el HL del juego.
A_AIRE:
	push hl
	ld de,D_66E5-HUMPHREY
	add hl,de
	ld e,(hl)
	inc hl
	ld d,(hl)
	dec hl
	push de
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
.x:	call AJX			; DE = lo movido, en px (MSX2+ p39)
	pop hl				; la de Humphrey
	call AJN			; se le suma sin dejarla en un hueco (MSX2+ p39)
	pop hl
	xor a
	ret
; QUITA (tras PREPARA_GRAFICOS, en �ten piedad�; como la MSX1 v1.22, Ruben 29-11): dos enemigos menos en las fases
; 1-10 y uno en las 11-30 (los de la zona mas concurrida; QUITA_T, dos por fase en un byte: alto el que se quita
; siempre, bajo el segundo). Con dos, primero el de numero mas alto, para que el otro no cambie de sitio.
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
	ld b,a
	rrca
	rrca
	rrca
	rrca
	and 0Fh
	ld c,a				; C = el de siempre
	ld a,b
	and 0Fh
	ld b,a				; B = el segundo
	ld a,(FASE)
	cp 10
	jp nc,QUITA_Q
	ld a,b
	cp c
	jr nc,.o
	ld b,c
	ld c,a				; B = el mas alto, C = el otro
.o:	push bc
	ld c,b
	call QUITA_Q
	pop bc
	jp QUITA_Q
; CAM_LIM: CAMT = HL entre 24 y 1296 (casilla 1 entera arriba, casilla 61 entera abajo: lo que enseña el original con DESPLAZAMIENTO 0-C8h, en casillas enteras)
CAM_LIM:
	bit 7,h
	jr nz,.min
	ld de,24
	or a
	sbc hl,de
	add hl,de
	jr c,.min
	ld de,1296
	or a
	sbc hl,de
	add hl,de
	jr c,.ok
	ex de,hl
	jr .ok
.min:	ld hl,24
.ok:	ld (CAMT),hl
	ret
; SCROLL (INT_CUADRO, cada cuadro; como la MSX2+ p23): SCR va hacia CAMT a velocidad fija: SACC += SINC (1/32 de
; linea por cuadro, la pone CAMARA_G con lo que avanza la camara por vuelta); con mas de 12 de retraso, 2 por cuadro.
; En el rotulo (sin aviso de linea) no se mueve: CAMV (0). A = linea de arriba (SCR AND 255)
SCROLL:
	ld a,(RG0SAV)
	and 10h
	ld a,(CAMV)
	ret z
	ld hl,(CAM)			; (30-11: hacia CAM, lo ya dibujado; hacia CAMT asomaba arriba una linea de una fila
	ld de,(SCR)			; aun sin dibujar entre CAMARA_G y RENDER)
	or a
	sbc hl,de			; d = CAMT - SCR
	ld a,e
	ret z
	ld b,h				; (signo)
	bit 7,h
	jr z,.p
	xor a
	sub l
	ld l,a
	sbc a,a
	sub h
	ld h,a				; |d|
.p:	ld a,(SINC)
	ld c,a
	ld a,(SACC)
	add a,c
	push af
	and 1Fh
	ld (SACC),a
	pop af
	rra
	rrca
	rrca
	rrca
	rrca
	and 0Fh				; n (con el acarreo, +8)
	ld c,a
	ld a,h
	or a
	jr nz,.dos
	ld a,l
	cp 13
	jr c,.n
.dos:	ld a,h				; (30-11, Ruben: "basurilla" arriba) lejos: al menos |d| - 12, para que la
	or a				; pantalla no se quede mas de 12 lineas detras de las filas dibujadas
	ld a,0FFh
	jr nz,.d2
	ld a,l
	sub 12
.d2:	cp c
	jr c,.d3
	ld c,a
.d3:	ld a,c
	cp 2
	jr nc,.n
	ld c,2
.n:	ld a,h				; n = minimo de n y |d|
	or a
	jr nz,.m
	ld a,l
	cp c
	jr nc,.m
	ld c,l
.m:	ld a,c
	or a
	ld a,e
	ret z
	ld l,c
	ld h,0
	bit 7,b
	jr z,.s
	ld a,l
	neg
	ld l,a
	ld h,0FFh
.s:	add hl,de
	ld (SCR),hl
	ld a,l
	ret
; DIB_PISA (DIBUJA_FILA): el anillo tiene 256 lineas y la fila 24: la fila A pisa parte de las A-11, A-10, A+10 y A+11.
; Sus casillas dejan de estar dibujadas (DIB = FFh): si no, al volver la camara se daban por buenas y salian casillas
; de otro sitio
DIB_PISA:
	ld c,a
	ld hl,.d
	ld b,4
.o:	ld a,c
	add a,(hl)
	inc hl
	cp 64
	jr nc,.s			; (fuera del mapa, o negativa)
	push hl
	push bc
	ld e,a
	ld d,0
	ld hl,DIB
	add hl,de
	ld de,64
	ld b,7
.f:	ld (hl),0FFh
	add hl,de
	djnz .f
	pop bc
	pop hl
.s:	djnz .o
	ld a,c
	ret
.d:	db -11,-10,10,11
; MASCARA (INT_CUADRO): 6 sprites negros de 32x6 tapan las lineas 186-191 del tablero (X 44-235): el paso al marcador
; cae en esa franja y la linea en que cae ya no se nota. R#23 mueve los sprites: Y = 185 + linea de arriba
MASCARA:
	add a,185
	cp 216
	jr nz,.y
	inc a				; (216 terminaria la lista)
.y:	ld e,a
	ld a,7				; 1FA00h: tabla de sprites
	out (99h),a
	ld a,80h+14
	out (99h),a
	xor a
	out (99h),a
	ld a,3Ah+40h
	out (99h),a
	ld d,44
	ld b,6
.s:	ld a,e
	out (98h),a
	ld a,d
	out (98h),a
	add a,32
	ld d,a
	ld a,48
	out (98h),a
	xor a
	out (98h),a
	djnz .s
	ret
; HXL / HY (ANOTA; 30-11, Ruben: "Humphrey se mueve un monton hacia la derecha al saltar"). En el aire el juego lo
; corre 16 (x) y 16 (y) hacia atras para dibujarlo "en alto" en su pantalla; aqui, girado, eso lo llevaba arriba y a
; la derecha. Ahora en el salto se pinta sobre su sombra (la regla de L_6689: +8 si le sobran menos de 10h, si no
; +10h) y los cuadros grandes centrados en ella (32x32: 4 px; 40x40: 8 px arriba y a la izquierda)
HXL:
	ld l,(ix+0)
	ld h,(ix+1)
	call HJ				; C: Humphrey en el aire, A = c
	jp nc,X_FIG
	push af
	call SOMBRA_HL
	pop af
	or a
	jr z,.x
	ld e,a				; x - c (si cae antes de la casilla, salta el hueco 18h-1Fh)
	ld a,l
	and 1Fh
	cp e
	jr nc,.r
	ld a,e
	add a,8
	ld e,a
.r:	ld d,0
	or a
	sbc hl,de
.x:	jp X_FIG
HY:
	ld a,(ix+2)
	ld l,a
	push hl
	call HJ
	pop hl
	ld d,a				; (c en D)
	ld a,l
	ret nc
	ld h,0
	push de
	call SOMBRA_HL
	pop de
	ld e,l				; y de la sombra
	ld a,d
	or a
	ld a,e
	ret z
	and 1Fh				; y + c (saltando el hueco)
	add a,d
	cp 24
	ld a,e
	jr c,.n
	add a,8
.n:	add a,d
	ret
HJ:					; C si IX es Humphrey en el aire; A = c (lo que se centra su cuadro grande)
	ld a,ixl
	cp 25h
	jr nz,.no
	ld a,(FASE_SALTO)
	or a
	ret z				; (Z y NC)
	ld a,(ix+11)			; cuadro: BA3Ch (32x32) -> 4; BB3Ch y BCCCh (40x40) -> 8
	cp 0BAh
	ld a,4
	jr z,.si
	ld a,(ix+11)
	cp 0BBh
	ld a,8
	jr z,.si
	ld a,(ix+11)
	cp 0BCh
	ld a,8
	jr z,.si
	xor a
.si:	scf
	ret
.no:	or a
	ret
SOMBRA_HL:				; HL += 8 si HL AND 1Fh < 10h, si no 10h (como L_6689)
	ld a,l
	and 10h
	jr nz,.s
	ld a,8
.s:	ld e,a
	ld d,0
	add hl,de
	ret
BA8:	db 0
	ds 40
PILA_B:

; ------------------------------------------------------------------------------------------------
; ------------------------------------------------------------------------------------------------

; ------------------------------------------------------------------------------------------------
; Variables
PASO:		db 6
CAM:		dw 0
CAMT:		dw 0
CAMV:		db 0
SCR:		dw 0			; lo que se ve (linea del mundo arriba): la interrupcion lo lleva hacia CAMT
SACC:		db 0
SINC:		db 18
PAGV:		db 0
PAGH:		db 1
CUADRO:		db 0
CUADROS:	db 0
ULTIMO:		db 0
NUEVA:		db 0
SALTA:		db 0
FTOP:		db 0
FN:		db 0
FR:		db 0
FX:		db 0
FW:		db 0
FS:		db 0
FY:		dw 0
NLIBRE:		db 0
H_SUMA:		db 0
RA8:		db 0
SNUEVO:		db 0
SL_N:		db 0
SL_X:		db 0
SL_Y:		db 0
BH_H:		dw 0
BH_C:		db 0
BH_S:		dw 0
DEFP:		dw 0
MB:		db 0
TT:		ds 4
TMP:		ds 8
MK:		ds 3
ANILLO_S:	db 0
ANILLO_D:	db 0
RB_BANCO:	db 0
RB_PAL:		db 0
MODO:		db 0			; 0 = pantallas del menu (texto), 1 = juego
RB_SRC:		dw 0
PILA_G:		dw 0
HFLIP:		db 0
ANIMT:		db 0
MUS_ON:		db 0
MUS_LISTO:	db 0
MUS_BUSY:	db 0
MUS_SUB:	db 0
MUS_SP:		dw 0
SFX_MASK:	db 0
SFX_MIX:	db 0
SFX_T:		db 0
NFIGP:		db 0
FK:		db 1
SIGNO:		db 0
MEJOR:		db 0
FIY:		dw 0
FIX:		db 0
HUM_E:		ds 8
NFIG:		db 0
NFIGV:		db 0
OLDP:		dw 0
CB:		ds 15
FIGT:		include "figuras.inc"	; graficos fijos (build_juego.py): clave, SX, SY, pagina, ancho, alto, 0
	DISPLAY "fin codigo: ",/H,$
	ASSERT $ <= 0F100h
	org 737Ch			; viejo DIBUJA_DECORADO (737Bh: RET), hasta 7434h
; Mejoras de la version MSX1 (fuentes/turbo.asm y sprites.asm, araubi con Claude, noviembre de 2026)
; ASISTE: giros sin tener que ir al pixel exacto. Si el movimiento esta bloqueado solo porque Humphrey no esta
; alineado con la casilla (le sobran 4-20 px en el otro eje), se le acerca 4 px a la casilla que deje pasar en
; la direccion pedida, si esta a 16 px o menos (la mas cercana primero); en el aire dos veces, y tambien dos si
; se recoloca la X. Vecinos (copia 4x4 del mapa en D_6732): 5 = Humphrey, 1 arriba, 9 abajo, 4 izq., 6 der.
A_DER:
	call L_661D
	ret nz
	push hl
	ld hl,HUMPHREY+2
	ld bc,0A06h
	jr A_COMUN
A_IZQ:
	call L_65F9
	ret nz
	push hl
	ld hl,HUMPHREY+2
	ld bc,0804h
	jr A_COMUN
A_ABAJO:
	call L_6665
	ret nz
	push hl
	ld hl,HUMPHREY
	ld bc,0A09h
	jr A_COMUN
A_ARRIBA:
	call L_6641
	ret nz
	push hl
	ld hl,HUMPHREY
	ld bc,0201h
A_COMUN:
	ld a,(FASE_SALTO)
	or a
	jp nz,A_AIRE			; (en el aire, sobre la sombra: A_AIRE)
	push hl
	call ASISTE
	pop hl
	bit 0,c
	call nz,ASISTE
	pop hl
	xor a
	ret
ASISTE:
	ld a,(hl)
	and 1Fh
	jr z,.no
	ld e,a
	cp 0Dh
	jr nc,.alto
	call .libre_c
	jr nz,.baja
	ld a,e
	cp 08h
	jr c,.no
	call .libre_b
	jr nz,.sube_
	jr .no
.alto:	call .libre_b
	jr nz,.sube_
	ld a,e
	cp 11h
	jr nc,.no
	call .libre_c
	jr nz,.baja
	jr .no
.baja:	ld a,(hl)
	sub 4
	ld (hl),a
	ld a,3
	jr .marca
.libre_c:
	ld a,c
	jr .libre
.libre_b:
	ld a,b
.libre:	push hl
	ld hl,D_6732
	add a,l
	ld l,a
	ld a,(hl)
	pop hl
	cp 0Bh
	ret
.sube_:	ld a,(hl)
	add a,4
	ld (hl),a
	and 1Fh
	cp 18h
	jr nz,.s2
	ld a,(hl)
	add a,8
	ld (hl),a
	jr nc,.s2
	inc hl
	inc (hl)
	jr .no
.s2:	ld a,2
.marca:	bit 0,c				; (v1.17b) si se ha movido la Y, el indicador vertical dice hacia donde
	jr nz,.no
	ld (D_66E8),a
.no:	xor a
	ret
; Y_FIG (ANOTA): la y de la figura IX; la de Humphrey (6725h), la de su dibujo (+3, la que usaba el original al
; pintarlo) + 24: su y del mapa (+2) va a saltos de 12 al cambiar de casilla y Humphrey daba botes de lado
Y_FIG:					; (29-11: con la conversion exacta, la y del mapa, tambien la de Humphrey)
	ld a,(ix+2)
	ret
; CAMARA_CEN (vida nueva y empezar): CAMT con Humphrey a media altura (linea - 84)
CAMARA_CEN:
	call X_CAM
	call TRES_CUARTOS
	ld de,-75			; (centro de la zona 60-90)
	add hl,de
	jp CAM_LIM
FIN_737C:
	ASSERT FIN_737C <= 7435h
	org 74C0h			; tras FINAL5 (menu.inc, desde 746Fh), hasta 75A0h
; QUITA_Q (de QUITA): quita el enemigo C de la fase (ENEMIGOS, 7 bytes, y su punto de aparicion D_60A9, 3)
QUITA_Q:
	ld a,c
	add a,a
	add a,a
	add a,a
	sub c
	ld e,a
	ld d,0				; (30-11: faltaba; en la segunda llamada D venia de la primera y se escribia lejos)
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
	ld a,c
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
; Dificultad: FACIL = 1 «ten piedad» (se elige en el menu de la ROM y se deja en E295h... ver DIF)
MOSCAS_G:
	ld a,(FACIL)
	or a
	jp z,MUEVE_MOSCAS
	ld a,(FASE)
	cp 24				; (MSX1 v1.22: sin moscas hasta la fase 25; antes, hasta la 10)
	ret c
	jp MUEVE_MOSCAS
VIDAS_I:
	ld a,(FACIL)
	or a
	ld a,5
	jr z,.n
	ld a,8
.n:	ld (VIDAS),a
	ret
MOSCAS_INI:
	ld (VIDAS_INFINITAS),a
	ld hl,MOSCAS0
	ld de,MOSCAS
	ld bc,12
	ldir
	ret
MOSCAS0:	db 0C0h,00h,80h,22h,00h,26h,00h,06h,0A0h,22h,00h,26h	; como vienen en la imagen (5FA6h)
; EMPIEZA_J (RENDER, al empezar): fuera la copia del marcador de la pagina 0 (lineas 192-211, que son del anillo)
; y el aviso de linea del marcador (en el rotulo, la carga de la ROM lo retrasaria)
EMPIEZA_J:
	ld hl,.t
	call ORDEN_HL
	ld a,(RG0SAV)
	or 10h
	ld (RG0SAV),a
	di
	ld c,0
	call REG
	ei
	ret
.t:	dw 0,0,0,192,256,20
	db 11h,0,0C0h
; CAMARA_OBJ: CAMT = la que deja a Humphrey a media altura (x * 3/4 - 84), entre 24 y 1288: los limites del
; scroll del original (DESPLAZAMIENTO 0-C8h: borde izquierdo de su pantalla en X = 24 .. 1224, 256 de ancho)
CAMARA_OBJ:				; (una vez por vuelta) CAMT: Humphrey entre las lineas 60 y 90 de la ventana
					; (30-11, Ruben: hacia abajo antes, el marcador quita vision; antes 114)
	call X_CAM			; (30-11, Ruben: version definitiva, sin TRUCO0, el paso de fase con el 0)
	call TRES_CUARTOS		; HL = linea de Humphrey
	ld de,(CAMT)
	or a
	sbc hl,de			; d = linea - CAMT
	ld bc,-60
	add hl,bc
	bit 7,h
	jr nz,.a			; d < 60: CAMT += d - 60
	ld bc,60-90
	add hl,bc
	bit 7,h
	ret nz				; en la zona: quieta
.a:	add hl,de			; (d >= 90: CAMT += d - 90)
	jp CAM_LIM
; C_MUDO (fin de los efectos 3-6 del original, en lugar de GICINI, que callaba los tres canales y cortaba la
; musica un cuadro; como la MSX2+ p27): solo el canal C (el de los efectos) a volumen 0
C_MUDO:
	ld a,10
	ld e,0
	jp 0093h			; WRTPSG
; H_ANIM (ANOTA): Humphrey de espaldas o de frente (B43C/B43D, que en el original iba de lado) alterna con el
; segundo cuadro (B43E/B43F) segun el bit 2 de su x: anda a pasos de 4 y quieto no se mueve. HL = FIGT
H_ANIM:
	ld a,d
	cp 0B4h
	jr nz,.f
	ld a,e
	and 0FEh
	cp 3Ch
	jr nz,.f
	ld a,(HUMPHREY)
	and 4
	jr z,.f
	inc e
	inc e
.f:	ld hl,FIGT
	ret
FIN_74C0:
	ASSERT FIN_74C0 <= 75A1h
	org 84DCh			; 84DCh-84FFh (tras el bufer de figuras, que ya no se usa)
MAPCOL:		incbin "tablas.bin",256,16	; color del MSX1 -> indice de paleta
ROT_CB:	dw 0,0,0,0,256,512		; HMMV: paginas 0 y 1 enteras (tambien lo que dejo el menu)
	db 11h,0,0C0h
TIPOS:	ds 5				; tipos de enemigo de la fase
	ASSERT $ <= VSL
	org 8700h			; mas codigo en 8700h-876Fh (el cargador de la cinta; la pila no baja de 87F0h)
; MARCADOR: las cifras que han cambiado (puntos 6792h, 5; baldosas 510Dh, 3; vidas 6797h, 1), copiadas de la tira
; de cifras de la pagina 3 (lineas 216-223, 8 px cada una) a su sitio del marcador (lineas 202-209)
MARCADOR:
	ld hl,D_6792
	ld de,MSH
	ld bc,0518h			; 5 cifras desde X = 24
	call .grupo
	ld hl,BALDOSAS
	ld bc,03C8h			; 3 desde X = 200
	call .grupo
	ld hl,VIDAS
	ld bc,01F0h			; 1 en X = 240
.grupo:	ld a,(de)
	cp (hl)
	jr z,.igual
	ld a,(hl)
	ld (de),a
	push hl
	push de
	push bc
	add a,a
	add a,a
	add a,a
	ld (CB+0),a
	ld a,c
	ld (CB+4),a
	ld hl,216+3*256
	ld (CB+2),hl
	ld hl,202+3*256
	ld (CB+6),hl
	ld hl,8
	ld (CB+8),hl
	ld (CB+10),hl
	xor a
	ld (CB+1),a
	ld (CB+5),a
	ld (ANILLO_S),a
	ld (ANILLO_D),a
	ld a,0D0h
	ld (CB+14),a
	call VCOPIA
	pop bc
	pop de
	pop hl
.igual:	inc hl
	inc de
	ld a,c
	add a,8
	ld c,a
	djnz .grupo
	ret

MSH:	ds 9,0FFh			; cifras ya puestas en el marcador (FFh: ninguna; la imagen trae otras)
	DISPLAY "fin 8700h: ",/H,$
	ASSERT $ <= 8770h
	org 8770h			; 8770h-87EFh (la pila del juego no baja de 87F0h)
; RIDESW (como la MSX2+ p33): fallo del original. La loseta movil guarda el tipo de la casilla que tiene debajo y el
; de la siguiente en (ix+5)/(ix+6), y cual repone al acabar el paso depende de la paridad de la direccion (L_6E08:
; impar ix+5, par ix+6). Al dar la vuelta, el de debajo quedaba en el otro hueco y la casilla se reponia con otra
; estrella. RPAR guarda la paridad del ultimo paso de cada loseta; si cambia, se intercambian los dos huecos.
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
	jp L_6D36+3
RPAR_INI:				; EMPIEZA_VIDA: RPAR a 0, SALTA (camara) y PREPARA_ELECTRICOS
	ld a,1
	ld (SALTA),a
	ld hl,RPAR
	ld b,6
.c:	ld (hl),0
	inc hl
	djnz .c
	jp RPAR_FIN			; (y HLAST, de H_POSE)
RPAR:	ds 6,0
; PE_TILE (7E3Bh; como la MSX2+ p36): fallo del original. PREPARA_ELECTRICOS pone la loseta (20h) encima de la casilla
; de estrellas donde empieza y le da como "lo de debajo" 1Ch y 1Dh fijos: al irse, la casilla volvia con otras
; estrellas. Ahora lo de debajo es la estrella que habia.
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
; X_CAM (CAMARA_OBJ): HL = x del mapa de Humphrey; en el salto, la de su sombra (como L_6689): en el aire el juego
; corre HUMPHREY hacia atras y la camara se movia saltando en el sitio (como la MSX2+ p35)
X_CAM:
	ld hl,(HUMPHREY)
	ld a,(FASE_SALTO)
	or a
	ret z
	ld a,l				; (como L_6689: +8 si x AND 1Fh < 10h, si no +10h)
	and 10h
	jr nz,.s
	ld a,8
.s:	ld e,a
	ld d,0
	add hl,de
	ret
	ASSERT $ <= 87F0h
	org 0F100h
MIXT:		incbin "tablas.bin",0,256	; color del damero de cada byte de color del MSX1 (indice de paleta)
FIN_CODIGO:
	ASSERT FIN_CODIGO <= 0F200h
	savebin "motor.bin",4000h,0B200h
