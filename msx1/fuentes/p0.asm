; ------------------------------------------------------------------------------------------------
; v1.19 (24-11-2026): DOS TABLAS DE NOMBRES. Codigo que corre en la RAM de la pagina 0 (debajo de la BIOS,
; P0_BASE + 3300h = 3400h), con las interrupciones cerradas y conectado con P0_RAM / P0_ROM. Se incluye en
; las dos versiones (solo Humphrey con sprites y todos con sprites). Codigo propio.
;
; Antes, en un paso de scroll, la tabla de nombres (21 filas, 14 ms con la columna que entra) se escribia
; en el retrazado y las casillas de la cola (siluetas) iban detras, con el barrido ya pasado: un cuadro con
; los sprites nuevos y las siluetas viejas. Ahora hay dos tablas: 1800h y 1C00h (R#2 = 06h / 07h). La que
; no se ve se escribe con calma antes de esperar el cuadro (OCULTA) y en el retrazado solo se cambia R#2.
; Despues, en orden de pantalla y por delante del barrido, la columna que entra (COL_UNA) y la cola,
; intercaladas por filas (VACIA2).
;
; Variables residentes: NT_HI (byte alto de escritura de la tabla que se ve: 58h o 5Ch), FLIP (1: la oculta
; esta lista para cambiar) y PILA_C.
	org 0EC00h
P0_COD_ORG:
	disp 3400h
P0_COD:
; OCULTA (de NT_PREP, antes de esperar el cuadro, si el scroll ha cambiado): escribe en la tabla que no se
; ve las filas 0-20 con la columna 0 en el patron ROFF8/8 (como ESCRIBE_NT) y le copia las filas 21-23
; (marcador) de la que se ve. Fuera del retrazado: 29 T o mas entre accesos.
OCULTA:
	ld a,(ROFF8)
	rrca
	rrca
	rrca
	and 1Fh
	ld e,a				; E = patron de la columna 0
	ld a,(NT_HI)
	xor 04h
	ld h,a
	ld l,0				; HL = la oculta, con el bit de escritura
	ld d,21
	ld c,98h
.fila:
	ld a,l
	out (99h),a
	ld a,h
	out (99h),a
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
	ld a,l
	add a,32
	ld l,a
	jr nc,.h
	inc h
.h:
	dec d
	jr nz,.fila
	; filas 21-23: de la que se ve (lectura) a NT_BUF, y de NT_BUF a la oculta
	ld a,0A0h
	out (99h),a
	ld a,(NT_HI)
	and 3Fh
	add a,2				; +2A0h, de lectura
	out (99h),a
	ld hl,NT_BUF
	ld b,96
.lee:
	in a,(98h)			; 11 + 7 + 6 + 13 = 37 T
	ld (hl),a
	inc hl
	djnz .lee
	ld a,0A0h
	out (99h),a
	ld a,(NT_HI)
	xor 04h
	add a,2
	out (99h),a
	ld hl,NT_BUF
	ld b,96
.esc:
	ld a,(hl)
	out (98h),a
	inc hl
	djnz .esc
	ld a,1
	ld (FLIP),a
	ret

; VACIA2 (era VACIA): manda la cola de casillas (direccion de VRAM, puntero al patron; en orden de
; pantalla) y, intercalada por filas, la columna que entra si hay paso de scroll. Las primeras IXL casillas
; con OUTI seguidos (en el retrazado). SP recorre la cola; PILA3 = la pila de verdad.
VACIA2:
	ld (PILA3),sp
	xor a
	ld (COL_F2),a			; siguiente fila de la columna que entra
	ld hl,0CDh | (LOW COLHASTA << 8)	; CALL COLHASTA si entra una columna...
	ld a,(ENTRA)
	inc a
	jr nz,.pon
	ld hl,0118h			; ...y si no, JR +1 (sin coste por casilla: las primeras van con OUTI
.pon:					; seguidos y tienen que caber en el retrazado)
	ld (.col),hl
	IFDEF COL_PRIMERO
	; (version con todos en sprites: la cola de un paso de scroll es tan larga que el barrido la alcanza;
	; la columna que entra va entera primero, en el retrazado, para que su borde no ensene un cuadro lo
	; que salio por el otro lado. Lo que llegue tarde de la cola es solo silueta.)
	ld hl,(PILA3)
	dec hl
	dec hl
	dec hl
	dec hl
	ld (PILA3),hl			; (COLHASTA usa la pila desde PILA3: por debajo de su vuelta)
	ld a,20
	call COLHASTA
	ld hl,(PILA3)
	inc hl
	inc hl
	inc hl
	inc hl
	ld (PILA3),hl
	ENDIF
	ld sp,COLA1
	ld c,98h
.e:
	pop hl				; direccion
	pop de				; patron
	ld a,h
	cp 2
	jr c,.especial
	and 1Fh
.col:	call COLHASTA			; antes, las filas de la columna que entra hasta la de esta casilla
	inc c
	out (c),l
	out (c),h
	dec c
	ld a,ixl
	or a
	jr nz,.rapido
	ld b,2
.p:
	DUP 4
	ld a,(de)			; 29 T por byte
	out (c),a
	inc e
	nop
	EDUP
	djnz .p
	jp .e
.rapido:
	dec ixl
	ex de,hl
	DUP 8
	outi				; (en el retrazado)
	EDUP
	jp .e
.especial:
	or a
	jr z,.fin
	ld sp,COLA2			; H = 1: sigue en COLA2
	jr .e
.fin:
	ld a,20
	call COLHASTA			; lo que quede de la columna
	ld sp,(PILA3)
	ld a,(ENTRA)
	inc a
	ret z
	jp COL_FIN			; columna hecha: ENTRA y ENT_B a FFh
; COLHASTA: A = fila; manda las filas de la columna que entra que falten hasta ella (incluida), con la pila
; de verdad (SP esta en la cola). Conserva BC, DE, HL.
COLHASTA:
	ld (PILA_C),sp
	ld sp,(PILA3)
	push hl
	push de
	push bc
	ld e,a
	ld a,(ENTRA)
	inc a
	jr z,.x				; no entra ninguna columna
	ld c,98h
.l:
	ld a,(COL_F2)
	cp 21
	jr nc,.x
	cp e
	jr z,.una
	jr nc,.x
.una:
	ld b,a
	ld a,21
	sub b
	ld d,a				; D = 21 - fila
	call COL_UNA			; (conserva C, D, E y HL)
	ld hl,COL_F2
	inc (hl)
	jr .l
.x:
	pop bc
	pop de
	pop hl
	ld sp,(PILA_C)
	ret
COL_F2:		db 0
P0_COD_FIN:
	ASSERT P0_COD_FIN <= 3E00h
	ent
NT_BUF		equ 3E00h		; 96 bytes (filas 21-23 de la tabla de nombres)
	savebin "p0_codigo.bin",P0_COD_ORG,P0_COD_FIN-P0_COD
