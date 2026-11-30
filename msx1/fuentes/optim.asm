; Humphrey: optimizaciones medidas el 11-11-2026 (codigo propio). Se incluye desde turbo.asm.
;
; 1. Marcador: PINTA_CIFRAS repintaba en cada vuelta las 9 cifras (puntos, contador, vidas) con
;    LDIRVM/FILVRM de la BIOS: 10 ms por vuelta. CIFRA_T guarda en SOMBRA la cifra que hay en cada
;    columna de la fila 22 y solo pinta las que cambian. INVALIDA (rehacer la pantalla) vacia SOMBRA.
; 2. Volcado: en vez de marcar filas enteras, cada fila guarda el rango de columnas que cambia
;    (RANGO: minima, maxima). VUELCA_T empieza en la minima y acaba en la maxima (IXL cuenta).
;    Antes recorria 517 casillas por vuelta para mandar 86 (17 ms en saltar casillas).
; 3. Sitio: la tabla de espejo de 256 bytes (7F00h, TABLA_ESPEJO) pasa a ser de 16 (por nibbles);
;    ESPEJO_BYTE (voltear graficos al girar) tarda unos 100 T mas por byte.

	org 78A9h			; ESPEJO_BYTE
	jp ESPEJO_N
	org 78B4h			; TABLA_ESPEJO: ya no se construye la tabla de 256
	ret
	org 50BDh			; PINTA_CIFRAS
	call CIFRA_T
	org 4F9Dh			; INVALIDA
	jp INVALIDA0

	org 7F00h
NIBBLES:	db 000h,080h,040h,0C0h,020h,0A0h,060h,0E0h,010h,090h,050h,0D0h,030h,0B0h,070h,0F0h		; nibble al reves, en el nibble alto
; ESPEJO_N: A = byte con los bits al reves. Conserva BC y HL.
ESPEJO_N:
	push hl
	push bc
	ld c,a
	and 0Fh
	ld h,HIGH NIBBLES
	ld l,a
	ld b,(hl)
	ld a,c
	rrca
	rrca
	rrca
	rrca
	and 0Fh
	ld l,a
	ld a,(hl)
	rrca
	rrca
	rrca
	rrca
	or b
	pop bc
	pop hl
	ret

; MR: marca en RANGO las filas A .. A+B-1 (se saltan las de fuera) con las columnas C .. E (con signo).
MR:
	bit 7,e
	ret nz				; todo a la izquierda
	ld d,a
	ld a,c
	bit 7,a
	jr z,.c0
	xor a
.c0:
	cp 32
	ret nc				; todo a la derecha
	ld c,a
	ld a,e
	cp 32
	jr c,.c1
	ld a,31
.c1:
	ld e,a
.fila:
	ld a,d
	cp 21
	jr nc,.sig
	add a,a
	add a,LOW RANGO
	ld l,a
	ld h,HIGH RANGO
	ld a,c
	cp (hl)
	jr nc,.max
	ld (hl),a
.max:
	inc hl
	ld a,e
	cp (hl)
	jr c,.sig
	ld (hl),a
.sig:
	inc d
	djnz .fila
	ret

; MARCA_BLOQUE (DEC_BUCLE, bloque rehecho): B = 12 - columna de bloque. Conserva BC y DE.
MARCA_BLOQUE:
	push bc
	push de
	ld a,12
	sub b
	ld c,a
	add a,a
	add a,c
	ld hl,KDESP
	sub (hl)
	ld c,a				; primera columna
	add a,2
	ld e,a
	ld a,(FILAS)
	neg
	add a,7
	ld b,a
	add a,a
	add a,b				; primera fila
	ld b,3
	call MR
	pop de
	pop bc
	ret

; MARCA_FILAS (DIBUJA_FIGURA, 746Ch): IX = figura. Marca sus filas y columnas (las mismas casillas
; que usa DIBUJA_FIGURA: columna = x/8 - 3 - desplazamiento fino, ancho + 1). Devuelve HL = (D_7379).
MARCA_FILAS:
	push bc
	push de
	ld l,(ix+4)
	ld h,(ix+5)
	srl h
	rr l
	srl h
	rr l
	srl h
	rr l
	ld a,(DESPLAZAMIENTO)		; el fino que usa DIBUJA_FIGURA (74A4h), no KDESP: el juego
	and 3				; puede cuadrar el desplazamiento a media vuelta (7B10h)
	add a,3
	ld h,a
	ld a,l
	sub h
	ld c,a
	add a,(ix+8)
	ld e,a
	ld a,(ix+9)
	rrca
	rrca
	rrca
	and 1Fh
	add a,2
	ld b,a
	ld a,(ix+3)
	rrca
	rrca
	rrca
	and 1Fh
	dec a				; fila de arriba
	call MR
	pop de
	pop bc
	ld hl,(D_7379)
	ret
FIN_OP1:
	ASSERT FIN_OP1 <= 8000h

	org FIN_SC5			; tras INVALIDA2 (hasta 85FBh)
; FILA_T (VUELCA_T, al empezar cada fila): HL = direccion VRAM de la columna 0, SP = casilla 0.
FILA_T:
	exx
	ld a,(hl)			; minima
	ld (hl),0FFh
	inc hl
	ld e,(hl)			; maxima (E')
	ld (hl),0
	inc hl
	dec c
	exx
FILA_TODO:
	ld b,0				; (TODO, lo pone VUELCA_T): fila entera
	djnz .rango			; (TODO = 0: B pasa a FFh y salta)
	xor a
	exx
	ld e,31
	exx
.rango:
	cp 0FFh
	jr z,.salta
	ld d,a
	exx
	ld a,e
	exx
	ld e,a				; E = maxima
	sub d
	inc a
	ld ixl,a			; casillas del rango
	ld a,e
	cpl
	and 1Fh
	add a,a
	add a,a
	ld (SALTO),a			; 4 * (31 - maxima)
	ld b,h
	ld a,d
	add a,a
	add a,a
	ld l,a
	ld h,0
	add hl,sp
	ld sp,hl			; casilla minima
	jp FILA_T2
.salta:					; (B' ya vale 1)
	exx
	ld a,c
	exx
	or a
	jp z,VUELCA_T.fin		; era la ultima fila
	ld hl,128
	add hl,sp
	ld sp,hl
	jp FIN_FILA
NT_FILA:				; (de ESCRIBE_NT, scroll.asm, que no cabia entera en su hueco)
	ld a,d
	add a,32
	ld d,a
	dec h
	ret
FIN_OP2:
	ASSERT FIN_OP2 <= 85FCh

	org FIN_BUCLE			; tras DEC_BUCLE (hasta 878Eh)
FILA_T2:
	ld a,d
	add a,a
	add a,a
	add a,a
	ld hl,ROFF8
	add a,(hl)
	ld l,a
	ld h,b
	jp VUELCA_T.celda
; INVALIDA0 (al rehacer la lista): el marcador hay que repintarlo entero.
INVALIDA0:				; (PREPARA cambia HL y BC de todas formas)
	ld hl,SOMBRA
	ld b,35				; SOMBRA, SALTO, ENTRA y ENT_B a FFh...
.s:
	ld (hl),0FFh
	inc hl
	djnz .s
	ld (hl),b			; ...y NOMARCA a 0
	jp INVALIDA2
FIN_OP3:
	ASSERT FIN_OP3 <= 878Fh

	org FIN_OP1
; FIN_RANGO: se acabo el rango de la fila: SP a la casilla 32 y a la fila siguiente.
FIN_RANGO:
	exx
	ld a,c
	exx
	or a
	jp z,VUELCA_T.fin		; era la ultima fila
	ld a,(SALTO)
	ld l,a
	ld h,0
	add hl,sp
	ld sp,hl
FIN_FILA:				; (era VUELCA_T.fin_fila) salta la reserva y lee la direccion de la fila
	ld hl,000Ch
	add hl,sp
	ld sp,hl
	pop hl
	pop de
	pop hl				; H = fila siguiente
	ld a,(ROFF8)
	ld l,a
	pop de
	exx
	ld b,1
	exx
	IFDEF SPRITES
	jp FILA_TP			; (cuenta cuadros a mitad del volcado)
	ELSE
	jp FILA_T
	ENDIF

; CIFRA_T (en PINTA_CIFRAS): A = cifra. En la fila 22 (marcador) solo se pinta si cambia.
CIFRA_T:
	ld c,a
	ld a,(D_50EB)			; fila
	cp 16h
	ld a,c
	jp nz,PINTA_CIFRA
	ld a,(D_50EB+1)			; columna
	add a,LOW SOMBRA
	ld l,a
	ld h,HIGH SOMBRA
	ld a,c
	cp (hl)
	jr nz,.pinta
	ld hl,D_50EB+1			; igual: solo pasa a la columna siguiente
	inc (hl)
	ret
.pinta:
	ld (hl),a
	jp PINTA_CIFRA

FIN_OP4:
	ASSERT FIN_OP4 <= 8000h

; ------------------------------------------------------------------------------------------------
; v1.4 (12-11-2026): la columna que entra por el scroll.
; Antes el paso de scroll invalidaba los bloques del borde: se rehacian y su rango se marcaba, asi que
; en casi todas las filas el volcado recorria desde la figura hasta el borde (12 ms por paso). Ahora:
; - PASO solo apunta la columna que entra (ENTRA) y su bloque (ENT_B). DEC_BUCLE rehace ese bloque
;   aunque su clave no cambie (ENTRANTE), pero sin marcar su rango (NOMARCA).
; - COLUMNA (al acabar VUELCA_T) manda aparte las 21 casillas de esa columna, color y patron.
; En la ROM con sprites ya no queda sitio en la imagen: este codigo va en F87Fh (FNKSTR, los textos de
; las teclas de funcion del BASIC, 160 bytes que ni el juego ni la interrupcion tocan) y lo copia el
; arranque de la ROM.
	org 78BEh			; resto de la vieja TABLA_ESPEJO (hasta 78C7h)
MARCA_B2:				; MARCA_BLOQUE, salvo que el bloque se rehaga solo por el scroll
	ld hl,NOMARCA
	xor a
	cp (hl)
	ld (hl),a
	ret nz
	jp MARCA_BLOQUE
FIN_Z0:
	ASSERT FIN_Z0 <= 78C8h

	IFDEF SPRITES
ZONA		equ 0F87Fh
ZONA_LARGO	equ 160
	org ZONA
	ELSE
	org 79A5h			; pregunta COLOR O B/N (hasta 79C7h)
	ENDIF
; INVALIDA_N (de PASO): HL = KEYC + bloque en el que cae la columna que entra (0 = por la izquierda).
INVALIDA_N:
	ld a,(LOW KEYC)+12
	sub l				; 12 - bloque
	ld (ENT_B),a
	sub 12
	jr z,.pon			; bloque 0: entra la columna 0
	ld a,31
.pon:
	ld (ENTRA),a
	xor a
	ret
; ENTRANTE (de DEC_BUCLE): bloque sin cambios, B = 12 - columna de bloque.
ENTRANTE:
	ld a,(ENT_B)
	cp b
	jp nz,DEC_BUCLE.siguiente
	IFDEF SPRITES
	jp ENTRA_COL			; v1.7: solo la columna que entra
	ELSE
	ld a,1
	ld (NOMARCA),a
	jp DEC_BUCLE.rehace
	ENDIF
FIN_Z1:
	IFNDEF SPRITES
	ASSERT FIN_Z1 <= 79C8h
	org 4AD2h			; MODO_CURSORES (hasta 4AFAh)
	ENDIF
; DOS (de SCROLL): dos columnas a la izquierda de una vez. Entran la 0 y la 1, las dos del bloque 0:
; se rehace y se marca entero (clave imposible), sin columna aparte.
DOS:
	call PASO
	ld c,1
	call PASO
	ld hl,KEYC
	ld b,7
	ld de,12
.i:
	ld (hl),04h
	add hl,de
	djnz .i
	xor a				; Z para SCROLL
COL_FIN:
	ld hl,ENTRA
	ld (hl),0FFh
	inc hl
	ld (hl),0FFh
	ret
FIN_Z2:
	IFNDEF SPRITES
	ASSERT FIN_Z2 <= 4AFBh
	org FIN_SC4			; tras ESCRIBE_NT (hasta E28Fh)
	ENDIF
	IFDEF SPRITES
; COL_UNA (v1.17c, de ESCRIBE_NT en cada fila): si entra una columna, color y patron de su casilla en la
; fila 21 - D (ESCRIBE_NT cuenta D de 21 a 1); C = puerto de datos del VDP. Conserva C, D, E y HL.
; COLUMNA ya no hace falta (ESCRIBE_NT acaba con COL_FIN): siempre que entra una columna el scroll ha
; girado y se reescribe la tabla de nombres.
COL_UNA:
	ld a,(ENTRA)
	inc a
	ret z				; FFh: no entra ninguna
	push hl
	push de
	ld hl,V_E330
	dec a				; Z: entra la columna 0
	ld a,(ROFF8)
	ld e,a				; E = byte bajo de la direccion en la VRAM
	jr z,.ya
	ld l,LOW (V_E330+31*4)
	add a,31*8
	ld e,a
.ya:
	ld a,21
	sub d
	ld d,a				; D = fila
	jr z,.cero
.ptr:	ld hl,0				; (casilla de esta fila, la deja la fila anterior)
.cero:
	push hl
	inc c
	out (c),e
	ld a,d
	or 60h				; color: 2000h + fila * 256 + patron
	out (c),a
	dec c
	ld a,(hl)
	and 0FBh
	ld b,8
.c:
	out (c),a			; 29 T entre escrituras
	nop
	djnz .c
	inc hl
	inc hl
	ld a,(hl)
	inc hl
	ld h,(hl)
	ld l,a				; HL = patron
	inc c
	out (c),e
	ld a,d
	or 40h
	out (c),a
	dec c
	ld b,8
.p:
	ld a,(hl)
	out (c),a
	inc l
	djnz .p
	pop hl
	ld a,l
	add a,148			; fila siguiente de la lista
	ld l,a
	jr nc,.s
	inc h
.s:
	ld (.ptr+1),hl
	pop de
	pop hl
	ret
	ELSE
; COLUMNA (al acabar VUELCA_T): manda las 21 casillas de la columna que entra, color y patron.
COLUMNA:
	ld hl,V_E330
	ld a,(ROFF8)
	ld e,a				; E = byte bajo de la direccion en la VRAM
	ld a,(ENTRA)
	cp 0FFh
	ret z
	or a
	jr z,.ya
	ld hl,V_E330+31*4
	ld a,e
	add a,31*8
	ld e,a
.ya:
	ld d,0				; D = fila
	ld a,(0006h)
	ld c,a
	di
.fila:
	push hl
	inc c
	out (c),e
	ld a,d
	or 60h				; color: 2000h + fila * 256 + patron
	out (c),a
	dec c
	ld a,(hl)
	and 0FBh
	ld b,8
.c:
	out (c),a			; 29 T entre escrituras
	nop
	djnz .c
	inc hl
	inc hl
	ld a,(hl)
	inc hl
	ld h,(hl)
	ld l,a				; HL = patron
	inc c
	out (c),e
	ld a,d
	or 40h
	out (c),a
	dec c
	ld b,8
.p:
	ld a,(hl)
	out (c),a
	inc l
	djnz .p
	pop hl
	ld a,l
	add a,148			; fila siguiente de la lista
	ld l,a
	jr nc,.s
	inc h
.s:
	inc d
	ld a,d
	cp 21
	jr nz,.fila
	jp COL_FIN
	ENDIF
	IFDEF SPRITES
; CAMBIA2 (v1.15c, de CAMBIA en sprites.asm): filas de abajo sin dibujo segun la plantilla. D, E = byte y
; desplazamiento de 750Bh-7514h (NORMAL: 18h 01h en el byte 1 del grupo = JR que salta AND C/OR B;
; RECORTE: 3Eh FFh en el byte 0 = LD A,FFh en vez del POP, y OR B / AND (HL) dejan el fondo).
CAMBIA2:
	ld a,e
	ld (7503h),a
	ld a,d
	ld (750Ch),a
	jp CAMBIA3
	ENDIF
FIN_Z3:
	IFDEF SPRITES
	ASSERT FIN_Z3 <= ZONA+ZONA_LARGO
	ELSE
	ASSERT FIN_Z3 <= 0E290h
	ENDIF

; ------------------------------------------------------------------------------------------------
; v1.7 (12-11-2026), solo en la ROM con sprites (van en ZONA2, tras ESCRIBE_NT):
	IFDEF SPRITES
	org FIN_SC4
; LDI_R / LDD_R: como LDIR / LDDR con BC multiplo de 4, a 18,5 T por byte en vez de 21 (ROTA mueve
; 2.700 bytes en cada paso de scroll). (v1.17e: 4 LDI en vez de 16, +1,4 ms por paso, para hacer sitio a
; SAT_A, TICK2 y SPR_HG.)
LDI_R:
	DUP 4
	ldi
	EDUP
	jp pe,LDI_R
	ret
LDD_R:
	DUP 4
	ldd
	EDUP
	jp pe,LDD_R
	ret
; ENTRA_COL (de ENTRANTE): el bloque no cambia y por el entra una columna: se rehacen sus 3 casillas de
; esa columna y no las 9. E = baldosa del mapa, C = su color. La columna dentro del bloque es
; (ENTRA + fino) modulo 3, con ENTRA = 0 o 31.
ENTRA_COL:
	ld a,(KDESP)
	ld d,a
	ld a,(ENTRA)
	or a
	ld a,d
	jr z,.j
	inc a
	cp 3
	jr c,.j
	xor a
.j:
	ld b,a				; B = columna dentro del bloque (0-2)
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
	ld de,0DF02h
	add hl,de
	ld e,b
	ld d,0
	add hl,de
	ex de,hl			; DE = baldosa de 8x8 de la fila 0 en esa columna
	ld a,b
	add a,a
	add a,a
	ld hl,(LISTA_P)
	add a,l
	ld l,a
	jr nc,.sin
	inc h
.sin:
	ld b,3
.f:
	push bc
	push hl
	push de
	call CELDA
	pop de
	inc de
	inc de
	inc de
	pop hl
	ld bc,0094h
	add hl,bc
	pop bc
	djnz .f
	jp DEC_BUCLE.siguiente
; PRECOL (v1.17, de VUELCA_SPR2, antes del volcado): las 21 casillas de la columna que entra, con el color
; «ya en la VRAM» (bit 2): asi VUELCA_T no lo manda en la fase 1, cuadros antes de girar la tabla de nombres
; (se veia en el borde contrario). Lo manda COLUMNA con la tabla de nombres.
PRECOL:
	ld a,(ENTRA)
	inc a
	jr z,.v				; FFh: no entra ninguna
	dec a
	ld hl,V_E330
	jr z,.ya
	ld l,LOW (V_E330+31*4)
	ASSERT HIGH V_E330 == HIGH (V_E330+31*4)
.ya:
	ld de,148
	ld b,21
.l:
	set 2,(hl)
	add hl,de
	djnz .l
.v:
	jp VUELCA_VRAM
; v1.17e: parpadeo rapido (leccion de Dunk Shot: dos tablas de sprites cambiadas con R#5 cada cuadro).
; La tabla A (1B00h) va en el orden de SPR_ENVIA; la B (1B80h, libre) lleva los mismos planos con
; Humphrey igual y el resto al reves (SAT_B). La interrupcion (TICK2) alterna R#5 entre las dos en cada
; cuadro: cuando hay mas de 4 sprites en una linea, el que se pierde cambia cada cuadro (25 Hz) en vez de
; cada vuelta (~5 cuadros), y se nota mucho menos. Toda escritura de la VRAM del juego va con DI (medido:
; g_vram_ei.tcl, 581.000 accesos, ninguno con interrupciones abiertas), asi que la interrupcion puede
; escribir el registro sin pisar nada... salvo la BIOS (SETWRT, RDVRM, LDIRVM abren las interrupciones a
; media escritura): TICK2 no cambia nada si el codigo interrumpido esta en la ROM (por debajo de 4000h), y
; SPR_PATRONES cierra las interrupciones tras su SETWRT. (Visto en el VG-8020: patrones de sprite escritos
; en 0536h.)
; SAT_A: deja la tabla A en pantalla y para el cambio (SAT2 = 0) hasta que las dos esten al dia.
SAT_A:
	xor a
	ld (SAT2),a
	ld a,36h			; R#5 = 36h: tabla de sprites en 1B00h
PON_R5:
	out (99h),a
	ld a,85h
	out (99h),a
	ret
; TICK2 (de TICK, con el aviso de cuadro): un cuadro mas y, si las dos tablas estan al dia, la otra.
TICK2:
	ld hl,TICS
	inc (hl)
	ld a,(SAT2)
	or a
	ret z
	ld c,a
	ld hl,23			; PC interrumpido (byte alto): la BIOS (KEYINT) guarda 10 registros
	add hl,sp			; y llama a H.KEYI -> TICK -> aqui
	ld a,(hl)
	cp 40h
	ret c				; en la ROM de la BIOS: puede estar a medias con la VRAM (en el TMS
	ld a,c				; escribir un registro cambia el byte bajo de la direccion)
	xor 1
	ld (SAT2),a
	jr PON_R5
SAT2:		db 0			; 0: solo la tabla A; 36h/37h: R#5 puesto, y se van alternando
FIN_Z5:
	ASSERT FIN_Z5 <= ZONA2+ZONA2_LARGO
	org 7A23h
	call MOSCAS_INI
	ENDIF

