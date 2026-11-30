; Humphrey: scroll por la tabla de nombres (codigo propio, 8-11-2026). Se incluye desde turbo.asm.
;
; Cada casilla de la zona de juego (21 filas x 32) tiene su propio patron en la VRAM. En vez de que la
; columna c de la pantalla use siempre el patron c de su fila, usa el (c + X) AND 31, donde X es la
; columna del mapa (en casillas de 8 px) que hay en el borde izquierdo: X = desplazamiento - desplazamiento/4
; (6798h salta los valores con los bits 0-1 a 3). Asi el patron p de una fila guarda siempre la columna
; de mundo que vale p modulo 32 y, al desplazar 8 px, los 31 patrones que siguen en pantalla ya estan bien
; en la VRAM: basta con escribir la tabla de nombres (672 bytes) y los de la columna nueva.
;
; - ROFF8 = (X AND 31) * 8 (byte bajo de la direccion del patron de la columna 0). Lo calcula DECORADO_T.
; - VUELCA_T empieza cada fila en el patron ROFF8/8 y vuelve a dar la direccion al pasar del 31 al 0.
; - La lista de E330h sigue por columnas de pantalla (DIBUJA_FIGURA no cambia). Al dar un paso de scroll,
;   SCROLL gira cada fila de la lista una casilla (ROTA): asi cada casilla dice lo que hay en la VRAM
;   en su patron, y CELDA solo marca como nuevas las que de verdad cambian. Las claves de bloque (KEYM,
;   KEYC) se corren un bloque si cambia el bloque del mapa, y se invalidan los bloques del borde que entra.
; - La tabla de nombres se escribe despues del volcado, al empezar el retrazado (NT_SI; en la version
;   con sprites, junto con la tabla de sprites: NT_YA). Mientras dura el volcado se ve todo en su sitio
;   salvo la columna que sale, que ya tiene los patrones de la que entra.
; - INVALIDA (al rehacer la lista: BORRA_PANTALLA, menus...) deja la tabla de nombres normal: los textos
;   de las pantallas fijas se escriben directamente en los patrones.

	IFDEF SPRITES
	org FIN_RAM			; tras VUELCA_SPR (el bufer de figuras acaba en 83FFh)
	ELSE
	org 0E120h			; ceros al final de la imagen
	ENDIF
; ROTA: gira las 21 filas de la lista una casilla. C = 0: la casilla c toma la c+1 y la 31 la 0
; (la vista va a la derecha); C = 1: al reves. Usa la casilla 32 (reserva) de paso.
ROTA:
	ld hl,V_E330
	ld b,21
.fila:
	push bc
	push hl
	dec c
	jr z,.der
	ld de,128			; casilla 0 -> 32
	ex de,hl
	add hl,de
	ex de,hl
	ld bc,4
	ldir
	pop de				; 1..32 -> 0..31
	push de
	ld c,128
	IFDEF SPRITES
	call LDI_R
	ELSE
	ldir
	ENDIF
	jr .marcas
.der:
	ld de,127			; 0..31 -> 1..32
	add hl,de
	ld d,h
	ld e,l
	inc de
	inc de
	inc de
	inc de
	ld bc,128
	IFDEF SPRITES
	call LDD_R
	ELSE
	lddr
	ENDIF
	pop de				; 32 -> 0
	push de
	ld hl,128
	add hl,de
	ld c,4
	ldir
.marcas:				; byte de salto: 88h en 0 y 30, fin de fila en 31
	pop hl
	inc hl
	ld (hl),88h
	ld de,120
	add hl,de
	ld (hl),88h
	ld e,4
	add hl,de
	ld (hl),07h
	ld e,23
	add hl,de			; fila siguiente
	pop bc
	djnz .fila
	xor a
	ld (V_E330+20*148+125),a	; la ultima fila acaba la lista
	ret

; PASO: un paso de scroll. C = 0: X + 1; C = 1: X - 1. Devuelve Z.
PASO:
	push bc
	call ROTA
	pop bc
	ld a,(DESPLAZAMIENTO)
	and 3				; desplazamiento fino nuevo
	dec c
	jr z,.menos
	ld hl,KEYC+10			; entra la columna 31: bloque 10 (fino 0 o 1) u 11 (fino 2)
	or a
	jr z,.corre
	cp 2
	jr nz,INVALIDA_2B
	inc hl
	jr INVALIDA_2B
.corre:
	push hl				; bloque del mapa siguiente: claves un bloque a la izquierda
	ld hl,KEYM+1
	ld de,KEYM
	ld bc,2*84-1
	ldir
	pop hl
	jr INVALIDA_2B
.menos:
	ld hl,KEYC			; entra la columna 0: siempre en el bloque 0
	cp 2
	jr nz,INVALIDA_2B
	ld hl,KEYC+82			; bloque del mapa anterior: claves un bloque a la derecha
	ld de,KEYC+83
	ld bc,2*84-1
	lddr
	ld hl,KEYC
INVALIDA_2B:				; HL = KEYC + bloque en el que cae la columna que entra
	jp INVALIDA_N			; (optim.asm; v1.4: ya no se invalidan las claves)

; NT_RUN: B nombres seguidos desde A, a 29 T por byte (lo minimo que admite el TMS9918)
NT_RUN:
	out (c),a
	inc a
	djnz NT_RUN
	ret
FIN_SC1:
	IFDEF SPRITES
	ASSERT FIN_SC1 <= 84DCh
	org 79A5h			; pregunta COLOR O B/N (ya no se hace)
	ENDIF
; SCROLL (desde DECORADO_T): DE = desplazamiento anterior. Si X cambio en 1 (o -2, al cuadrar el
; desplazamiento con 7B10h) gira la lista y las claves y devuelve Z; si no, NZ.
SCROLL:
	ld a,e
	call XDE
	ld c,a
	ld a,(DESPLAZAMIENTO)
	call XDE
	sub c
	dec a
	ld c,0
	jp z,PASO			; +1
	ld c,1
	inc a
	inc a
	jp z,PASO			; -1
	inc a
	ret nz				; otro salto
	jp DOS				; -2 (optim.asm)
FIN_SC2:
	IFDEF SPRITES
	ASSERT FIN_SC2 <= 79C8h
	org 4AD2h			; MODO_CURSORES (opcion C, quitada del menu)
	ENDIF
	IFNDEF SPRITES
NT_TRAS:				; BUCLE (7B41h): volcado y tabla de nombres
	call VUELCA_T
	ENDIF
; NT_SI: si el scroll cambio, espera al retrazado y escribe la tabla de nombres. NT_YA: sin esperar.
NT_SI:
	ld a,(ROFF8)
	ld hl,NT_ROFF8
	cp (hl)
	ret z
	di
	ld a,(0006h)
	inc a
	ld c,a
	in a,(c)			; tira el aviso de cuadro viejo
.espera:
	in a,(c)
	rla
	jr nc,.espera
NT_YA:
	ld a,(ROFF8)
	ld hl,NT_ROFF8
	cp (hl)
	ret z
	ld (hl),a
	jp ESCRIBE_NT
FIN_SC3:
	IFDEF SPRITES
	ASSERT FIN_SC3 <= 4AFBh
	org FIN_Z4			; v1.7: a ZONA2 (el hueco tras SPR_GRUPO se quedo corto)
	ENDIF
; ESCRIBE_NT: tabla de nombres de las filas 0-20 con la columna 0 en el patron A/8.
; Cada fila son dos tiradas de nombres seguidos (NT_RUN, 29 T por byte: se puede escribir con la
; imagen en marcha en el TMS9918); empezando en el retrazado va por delante del barrido.
ESCRIBE_NT:
	rrca
	rrca
	rrca
	ld e,a				; E = patron de la columna 0 (bits 0-4)
	IFDEF SPRITES
; v1.17c: fila a fila, primero la casilla de la columna que entra (COL_UNA, color y patron) y luego los
; nombres. Antes COLUMNA mandaba la columna entera al acabar la tabla (8 ms tras el aviso de cuadro) y el
; barrido ya iba por la fila 0 a 50 Hz (por la 7 a 60): la casilla nueva salia un cuadro con lo que habia
; en su patron (la columna que se va por el otro lado: la «baldosa fantasma»). Asi cada fila va entera
; por delante del barrido (0,6 ms por fila; el barrido tarda 0,51 y empieza 4,5-7,7 ms tras el aviso).
	ld c,98h			; (fijo, como VACIA y ESPERA_R)
	di
	ld a,(NT_HI)			; v1.19: en la tabla de nombres que se ve (1800h o 1C00h)
	ld h,a
	ld l,0				; HL = direccion de escritura de la fila en la tabla de nombres
	ld d,21				; D = 21 - fila
.fila:
	call COL_UNA			; (optim.asm) si entra una columna; conserva C, D, E y HL
	inc c
	out (c),l
	out (c),h
	dec c
	ld a,32
	sub e
	ld b,a				; del patron E al 31...
	ld a,l
	or e
	call NT_RUN
	ld a,e
	or a
	ld b,a				; ...y del 0 al E-1
	ld a,l
	call nz,NT_RUN
	ld bc,32
	add hl,bc
	ld c,98h
	dec d
	jr nz,.fila
	jp COL_FIN			; (optim.asm) ENTRA y ENT_B a FFh: columna hecha
	ELSE
	ld a,(0006h)
	ld c,a
	inc c
	di
	xor a
	out (c),a
	ld a,18h | 40h			; escribir en 1800h
	out (c),a
	dec c
	ld d,0				; D = (fila AND 7) * 32
	ld h,21
.fila:
	ld a,32
	sub e
	ld b,a				; del patron E al 31...
	ld a,d
	or e
	call NT_RUN
	ld a,e
	or a
	ld b,a				; ...y del 0 al E-1
	ld a,d
	call nz,NT_RUN
	call NT_FILA			; (optim.asm) D = D + 32, H = H - 1
	jr nz,.fila
	ret
	ENDIF
FIN_SC4:
	IFDEF SPRITES
	ASSERT FIN_SC4 <= ZONA2+ZONA2_LARGO
	ELSE
	ASSERT FIN_SC4 <= 0E290h
	ENDIF

	org FIN_FILAS			; hasta 85FBh
; INVALIDA2 (desde INVALIDA, al rehacer la lista): todo de nuevo y tabla de nombres normal.
INVALIDA2:
	push af
	ld a,1
	ld (TODO),a
	xor a
	ld (ROFF8),a
	ld hl,NT_ROFF8
	cp (hl)
	ld (hl),a
	call nz,ESCRIBE_NT
	pop af
	ld hl,4000h
	ret
FIN_SC5:
	ASSERT FIN_SC5 <= 85FCh

	org 78B5h			; cuerpo de la vieja TABLA_ESPEJO (libre desde la v1.2; hasta 78C7h)
; XDE: A = desplazamiento -> A = columna de mundo X = A - A/4. Usa B.
XDE:
	ld b,a
	rrca
	rrca
	and 3Fh
	neg
	add a,b
	ret
FIN_SC6:
	ASSERT FIN_SC6 <= 78C8h
