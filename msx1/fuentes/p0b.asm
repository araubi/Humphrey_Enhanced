; ------------------------------------------------------------------------------------------------
; v1.20 (25-11-2026). Codigo en la RAM de la pagina 0 (3800h), para las dos versiones (con CAJA_UNA, la de
; solo Humphrey en sprites),
; con las interrupciones cerradas (P0_RAM / P0_ROM). Codigo propio.
;
; La regla: un cuadro tiene que ensenar sprites y siluetas de la MISMA vuelta. Lo que lo impedia:
;  a) la cola llevaba todas las casillas que cambian, en orden de pantalla; con muchas baldosas animadas se
;     llenaba (lo que no cabia iba directo, antes que los sprites) y tardaba varios cuadros en salir.
;     -> MAPA_F: a la cola solo las casillas de las figuras con sprite; el fondo, directo (ENCOLA).
;  b) en un paso de scroll todo el retrazado se va en la columna que entra y la cola salia con la imagen ya
;     empezada. -> PASO_A: el paso se ensena en dos cuadros. En el primero cambia la tabla de nombres, entra
;     la columna y los sprites que habia se corren 8 px con el decorado (las siluetas viejas viajan con el:
;     siguen coincidiendo). En el segundo, sprites nuevos y cola, como en una vuelta sin scroll.
	org 0E800h
P0B_ORG:
	disp 3800h
P0B:
SAT_T		equ 3E80h		; 128 bytes: la tabla de sprites corrida (DESPLAZA -> PASO_A)
; MAPA_F (de SPR_ENVIA_P): rellena FILAS_F con las figuras de REQ (puntero, ancho, alto, X (2), Y, ...): en
; cada fila que toca una figura, la primera columna y la ultima + 1, con dos casillas de margen por cada lado
; (los sprites empiezan hasta 8 px antes que la figura, LAY_A, y al moverse deja libre otra casilla).
MAPA_F:
	IFDEF CAJA_UNA
	; (version con solo Humphrey en sprites: una sola caja, la union de las de REQ; sus limites se
	; escriben en las comparaciones de ENCOLA)
	ld a,(NREQ)			; sin figuras esta vuelta (Humphrey muere, cambio de fase): vale la caja
	or a				; anterior, para que lo que desaparece se borre a la vez que su sprite
	ret z
	ld hl,0FFh
	ld (CJ_C),hl			; columna minima FFh, maxima 0
	ld (CJ_R),hl
	ELSE
	ld a,(NREQ)			; sin figuras esta vuelta: valen las filas anteriores, para que lo que
	or a				; desaparece se borre a la vez que su sprite
	ret z
	ld hl,FILAS_F
	ld b,21
.c:
	ld (hl),0FFh
	inc hl
	ld (hl),0
	inc hl
	djnz .c
	ld a,(NREQ)
	ENDIF
	ld b,a
	ld ix,REQ
.fig:
	push bc
	ld l,(ix+4)
	ld h,(ix+5)
	sra h
	rr l
	sra h
	rr l
	sra h
	rr l				; HL = X / 8 (con signo)
	ld e,(ix+2)
	ld d,0
	inc de
	inc de
	inc de
	ex de,hl
	add hl,de
	ex de,hl			; DE = X / 8 + ancho + 3: ultima columna + 1
	dec hl
	dec hl				; HL = primera columna
	bit 7,d
	jr nz,.sig			; toda fuera, por la izquierda
	ld a,d
	or e
	jr z,.sig
	ld a,d
	or a
	jr nz,.m32
	ld a,e
	cp 33
	jr c,.mok
.m32:
	ld e,32
.mok:
	bit 7,h
	jr z,.c0
	ld hl,0
.c0:
	ld a,h
	or a
	jr nz,.sig			; toda fuera, por la derecha
	ld a,l
	cp 32
	jr nc,.sig
	ld d,l				; D = primera columna, E = ultima + 1
	ld a,(ix+6)			; Y
	ld c,a
	add a,(ix+3)
	rrca
	rrca
	rrca
	and 1Fh
	add a,2				; ultima fila
	cp 21
	jr c,.r1
	ld a,20
.r1:
	ld b,a
	ld a,c
	cp 0C0h
	jr c,.yp
	xor a				; Y negativa: desde la fila 0
	jr .r0
.yp:
	rrca
	rrca
	rrca
	and 1Fh
	sub 2
	jr nc,.r0
	xor a
.r0:
	cp 21
	jr nc,.sig
	ld c,a				; C = primera fila
	ld a,b
	sub c
	jr c,.sig
	inc a
	ld b,a				; B = filas
	IFDEF CAJA_UNA
	add a,c				; A = ultima fila + 1
	ld hl,CJ_R+1
	cp (hl)
	jr c,.u1
	ld (hl),a
.u1:
	dec hl
	ld a,c
	cp (hl)
	jr nc,.u2
	ld (hl),a
.u2:
	ld hl,CJ_C
	ld a,d
	cp (hl)
	jr nc,.u3
	ld (hl),a
.u3:
	inc hl
	ld a,(hl)
	cp e
	jr nc,.sig
	ld (hl),e
	ELSE
	ld a,c
	add a,a
	add a,LOW FILAS_F
	ld l,a
	ld h,HIGH FILAS_F
.f:
	ld a,d
	cp (hl)
	jr nc,.nmin
	ld (hl),d
.nmin:
	inc l
	ld a,(hl)
	cp e
	jr nc,.nmax
	ld (hl),e
.nmax:
	inc l
	djnz .f
	ENDIF
.sig:
	ld de,8
	add ix,de
	pop bc
	dec b
	jp nz,.fig
	IFDEF CAJA_UNA
	ld hl,(CJ_R)			; L = primera fila, H = ultima + 1
	ld a,l
	ld (ENCOLA.r0+1),a
	ld a,h
	sub l
	jr nc,.g1
	xor a
.g1:
	ld (ENCOLA.rn+1),a
	ld hl,(CJ_C)
	ld a,l
	ld (ENCOLA.c0+1),a
	ld a,h
	sub l
	jr nc,.g2
	xor a
.g2:
	ld (ENCOLA.cn+1),a
	ENDIF
	ret
	IFDEF CAJA_UNA
CJ_C:		db 0FFh,0		; columna minima, maxima + 1
CJ_R:		db 0FFh,0		; fila minima, maxima + 1
	ENDIF

; DESPLAZA (de NT_PREP, antes de esperar el cuadro, si el scroll ha cambiado): lee la tabla de sprites que
; se ve (la A, 1B00h: SAT_A ha parado el cambio) y la deja en SAT_T con la X de cada plano corrida lo que
; se va a correr el decorado (NT_ROFF8 - ROFF8: +-8 px). Planos que se salen, fuera (Y = D1h).
DESPLAZA:
	ld a,(ENTRA)
	inc a
	ret z				; (tabla rehecha entera, sin paso: no hay nada que correr)
	ld a,(NT_ROFF8)
	ld hl,ROFF8
	sub (hl)
	ld (.dx+1),a
	xor a
	out (99h),a
	ld a,1Bh
	out (99h),a			; leer desde 1B00h
	ld hl,SAT_T
	ld b,128
.lee:
	in a,(98h)			; 37 T
	ld (hl),a
	inc hl
	djnz .lee
	ld hl,SAT_T+1
	ld b,32
.p:
	push bc
	ld e,(hl)
	ld d,0				; DE = X
	inc hl
	inc hl				; (color y reloj adelantado)
	bit 7,(hl)
	jr z,.dx
	ld a,e
	sub 32
	ld e,a
	jr nc,.dx
	dec d
.dx:
	ld a,0				; +-8
	ld c,a
	add a,a
	sbc a,a
	ld b,a
	ex de,hl
	add hl,bc
	ex de,hl			; DE = X nueva
	ld a,d
	or a
	jr z,.nor
	inc a
	jr nz,.fue
	ld a,e
	cp 0E0h
	jr c,.fue
	add a,32			; de -32 a -1: reloj adelantado
	ld e,a
	set 7,(hl)
	jr .pon
.nor:
	res 7,(hl)
.pon:
	dec hl
	dec hl
	ld (hl),e
	jr .sg
.fue:
	dec hl
	dec hl
	dec hl
	ld (hl),0D1h			; fuera de la pantalla (no es fin de tabla)
	inc hl
.sg:
	ld de,4
	add hl,de			; X del plano siguiente
	pop bc
	djnz .p
	ret

; PASO_A (de VUELCA_SPR2 por PASO_AP, en el retrazado, si entra una columna): primer cuadro del paso de
; scroll. Tabla de nombres (R#2), los sprites viejos corridos (SAT_T), la columna que entra entera, y
; espera el cuadro siguiente. Devuelve C = 99h.
PASO_A:
	ld a,(FLIP)			; la tabla de nombres que ha escrito OCULTA, a pantalla
	or a
	jr z,.nf
	xor a
	ld (FLIP),a
	ld a,(NT_HI)
	xor 04h
	ld (NT_HI),a
	and 3Fh
	rrca
	rrca
	out (99h),a			; R#2 = 06h (1800h) o 07h (1C00h)
	ld a,82h
	out (99h),a
	ld a,(ROFF8)
	ld (NT_ROFF8),a
.nf:
	xor a
	out (99h),a
	ld a,5Bh
	out (99h),a			; escribir en 1B00h
	ld hl,SAT_T
	ld bc,8098h
	otir
	ld hl,-4
	add hl,sp
	ld (PILA3),hl			; (COLHASTA usa la pila desde PILA3: por debajo de su vuelta)
	xor a
	ld (COL_F2),a
	ld a,20
	call COLHASTA
	call COL_FIN			; columna hecha: ENTRA y ENT_B a FFh
.w:
	in a,(99h)
	rla
	jr nc,.w
	ld hl,TICS
	inc (hl)
	ld c,99h
	ret
	IFNDEF CAJA_UNA
; PUBLICA2 (v1.21c, de VUELCA_SPR2, en el retrazado): los 32 planos de ATR_BUF a la tabla A (1B00h), NT_YA2
; (cambio de tabla de nombres si lo hay y casillas rapidas) y la cola (VACIA2).
PUBLICA2:
	xor a
	out (99h),a
	ld a,5Bh
	out (99h),a
	ld hl,ATR_BUF
	ld bc,8098h
	otir
	call NT_YA2
	jp VACIA2
	ENDIF
P0B_FIN:
	ASSERT P0B_FIN <= 3D00h
	ent
	savebin "p0_fig.bin",P0B_ORG,P0B_FIN-P0B
