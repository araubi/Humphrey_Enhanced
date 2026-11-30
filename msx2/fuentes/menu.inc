; Menu, records y fin de partida del MOTOR original en SCREEN 5 (codigo propio, 28-11-2026, araubi con Claude;
; adaptado de msx2plus/fuentes/motor.asm, prototipo 4 de la version MSX2+).
; El menu lo lleva el juego (OPCIONES_MENU, MODO_REDEFINIR, TABLA_RECORDS, FIN_PARTIDA con el nombre): aqui
; solo se cambia como se ve. PANTALLA_MENU -> MENU5: la imagen del menu (GfxForge) y las filas T, J y R en azul
; (opcion marcada: MARCA_OPCION pone 05h en D_4A24/D_4A32/D_4A41) o en blanco, y la de la dificultad. Las letras
; del juego (CARACTER -> CAR5) salen en la pagina 0 con el color mas parecido de la paleta del menu (TXTMAP) y
; las cifras de los records con el degradado del marcador (DEG8M). En las pantallas de las fases no se pinta
; texto (el rotulo FASE nn es FASE_ROTULO). MENUCTX: 1 = pantallas del menu, 0 = juego.

	org PANTALLA_MENU		; el menu: la pantalla de GfxForge y la opcion marcada
	jp MENU5
	org MARCO_MENU			; (animacion del marco del MSX1: fuera)
	ret
	org 4CC0h			; el BORRA_PANTALLA que va antes de PANTALLA_MENU sobra (MENU5 pinta todo)
	nop
	nop
	nop
	org 4AB6h
	nop
	nop
	nop
	org 4AE3h
	nop
	nop
	nop
	org 4BAAh
	nop
	nop
	nop
	org 4C0Ah
	nop
	nop
	nop
	org 4ABFh			; T = cursores y barra, GIRADOS con el tablero (el juego dice derecha, izquierda,
	db 40h,08h,20h,08h,10h,08h,80h,08h,01h,08h	; abajo, arriba del original: en pantalla son abajo, arriba, izquierda y derecha)
	org 4B85h+1			; joystick: lo mismo (mascaras de GTSTCK: 38h abajo, 83h arriba, E0h izquierda, 0Eh derecha)
	db 38h
	org 4B89h+1
	db 83h
	org 4B8Dh+1
	db 0E0h
	org 4B91h+1
	db 0Eh
	org 4C68h			; R (redefinir): las teclas se piden por lo que se ve (derecha, izquierda, abajo, arriba de la
	call GIRA_TECLAS		; pantalla) y se pasan a las direcciones del original
	org 4DEAh			; resto de MARCO_MENU (ya no se usa), hasta 4F79h
GIRA_TECLAS:				; 4C6Bh: (mascara, fila) de derecha, izquierda, abajo, arriba -> abajo, arriba, izquierda, derecha
	ld hl,TECLAS_REDEFINIDAS
	ld de,GT_BUF
	ld bc,8
	ldir
	ld hl,GT_BUF+4			; abajo de la pantalla -> derecha del original
	ld de,TECLAS_REDEFINIDAS
	ld bc,4				; y arriba -> izquierda
	ldir
	ld hl,GT_BUF+2			; izquierda -> abajo
	ld c,2
	ldir
	ld hl,GT_BUF			; derecha -> arriba
	ld c,2
	ldir
	jp PON_TECLAS			; (PON_TECLAS saca de la pila la direccion de los datos: 4C6Bh)
GT_BUF:	ds 8
; APAGA_M / ENCIENDE_M: pantalla apagada (R#1 bit 6) mientras se pintan las pantallas del menu
ENCIENDE_M:
	ld a,(RG1SAV)
	or 40h
	jr APAGA_M.r
APAGA_M:
	ld a,(RG1SAV)
	and 0BFh
.r:	ld (RG1SAV),a
	di
	ld c,1
	call REG
	xor a				; y el color 0 (el del borde) a negro hasta que llegue la paleta nueva
	ld c,16
	call REG
	xor a
	out (9Ah),a
	out (9Ah),a
	ei
	ret
; MARC_P0 (FASE_ROTULO): el marcador (pagina 3, lineas 196-215) tambien en las lineas 192-211 de la pagina 0,
; para que se siga viendo mientras se prepara el rag sin aviso de linea
MARC_P0:
	ld hl,.t
	call ORDEN_HL
	jp ESPERA_CE			; (acabada antes de ensenar la pagina 0)
.t:	dw 0,196+3*256,0,192,256,20
	db 0,0,0D0h
; FASE_ROTULO (EMPIEZA_FASE): pantalla negra con FASE nn en el centro (letras en la tira derecha de la pagina
; 2: FASE en X 212, linea 0; cifra d en X 212 + 8*(d MOD 5), linea 16 + 16*(d / 5)), mientras suena la musica
FASE_ROTULO:
	call MUS_STOP			; (suena la musica de la fase del original)
	ld hl,ROT_CB			; tablero de las paginas 0 y 1 en negro, con el scroll aun puesto (si no, unos
	call ORDEN_HL			; cuadros se veria el decorado corrido; como la MSX2+ p22)
	call MARC_R			; (las cifras de ahora: si no, tras GAME OVER salian los puntos de la partida anterior)
	call MARC_P0			; (el marcador tambien en la pagina 0 mientras tanto)
	xor a				; preparar el rag (cf_init: 80 ms sin interrupciones) con la pantalla quieta en
	ld (MODO),a			; la pagina 0 y sin aviso de linea (si no, se veria la pagina 3)
	di
	ld a,06h			; (R#0 = 06h: SCREEN 5 sin avisos de linea)
	ld (RG0SAV),a
	ld c,0
	call REG
	ld a,1Fh
	ld c,2
	call REG
	xor a
	ld c,23
	call REG
	ld a,2Ah			; (color 0 solido: la placa del marcador copiado a la pagina 0)
	ld c,8
	call REG
	ei
	ld a,(FASE)			; el rag de la fase: (fase - 1) MOD 10 (FASE va de 0 a 39)
.m10:	cp 10
	jr c,.rag
	sub 10
	jr .m10
.rag:	call MUS_INIT
	call MODO_JUEGO
	ei
	xor a
	ld (NFIG),a
	ld (NFIGV),a
	ld (OLD0),a
	ld (OLD1),a
	ld (HUM_E+6),a
	ld (PAGV),a
	ld (CAMV),a
	ld hl,212			; FASE
	ld (CB+0),hl
	ld hl,2*256
	ld (CB+2),hl
	ld hl,X0+56
	ld (CB+4),hl
	ld hl,88
	ld (CB+6),hl
	ld hl,32
	ld (CB+8),hl
	ld hl,16
	ld (CB+10),hl
	ld a,0D0h
	ld (CB+14),a
	call ORDEN
	ld a,(FASE_MARCADOR)
	ld c,X0+96
	call .cifra
	ld a,(FASE_MARCADOR+1)
	ld c,X0+104
.cifra:	ld b,16
.d5:	cp 5
	jr c,.ok
	sub 5
	ld b,32
.ok:	add a,a
	add a,a
	add a,a
	add a,212
	ld l,a
	ld h,0
	ld (CB+0),hl
	ld a,b
	ld (CB+2),a
	ld a,2
	ld (CB+3),a
	ld l,c
	ld (CB+4),hl
	ld hl,88
	ld (CB+6),hl
	ld hl,8
	ld (CB+8),hl
	jp ORDEN
; (CARGA_TIPO, de juego.asm: aqui por sitio)
CARGA_TIPO:
	ld c,a
	ld a,b
	add a,a
	add a,a
	ld (SL_N),a			; primer sitio
	ld a,c
	ld b,0
.d:	cp 14
	jr c,.o
	sub 14
	inc b
	jr .d
.o:	ld l,a				; offset = tipo%14 * 1152 = *1024 + *128
	ld h,0
	add hl,hl
	add hl,hl
	add hl,hl
	add hl,hl
	add hl,hl
	add hl,hl
	add hl,hl			; *128
	ld d,h
	ld e,l
	add hl,hl
	add hl,hl
	add hl,hl			; *1024
	add hl,de
	ld de,8000h
	add hl,de
	ld a,b
	add a,ENE_BANCO
	ld (RB_BANCO),a
	ld (RB_SRC),hl
	ld b,4
.c:	push bc
	ld a,(SL_N)
	call POS_SITIO			; D = linea, E = byte
	ld b,24
.l:	push bc
	push de
	ld a,3
	call SETW
	ld bc,12
	call ROM_A_VRAM
	ld hl,(RB_SRC)
	ld de,12
	add hl,de
	ld (RB_SRC),hl
	pop de
	inc d
	pop bc
	djnz .l
	ld hl,SL_N
	inc (hl)
	pop bc
	djnz .c
	ret
FIN_4DEA:
	ASSERT FIN_4DEA <= 4F7Ah
	org 4D06h			; R (redefinir): fuera (Ruben, 29-11)
	nop
	nop
	nop
	org 4D0Fh			; la C (sin uso) pasa a ser la D: dificultad
	db 02h
	org 4D10h+1
	dw DIF5
	org 79D4h			; MENU: guardaba y reponia la tabla de nombres y rehacia la lista de E330h
	nop				; (alli esta nuestro codigo)
	nop
	nop
	org 79E3h
	nop
	nop
	nop
	nop
	nop
	nop
	org 5586h			; CARACTER: LD DE,CIFRAS / ADD HL,DE / ... LDIRVM / FILVRM
	ld de,CIFRAS
	add hl,de
	jp CAR5
	org BORRA_PANTALLA
	jp BORRA5
	org FIN_PARTIDA			; GAME OVER y records: pantalla de textos del menu
	call FIN_CTX
	org 7C24h			; FINAL (tras la fase 40): la pantalla final de celebracion
	jp FINAL5
	org 7B44h			; BUCLE: PINTA_PUNTOS, PINTA_VIDAS, PINTA_CONTADOR (el marcador es MARCADOR)
	ds 9,0
	org ESCRIBE_PSG			; efectos del juego: sin pisar la musica (canales A y B)
	jp ESCRIBE_SFX
	org 7256h			; tras el RET de PREPARA_LISTA_VRAM, hasta 7292h
; ESCRIBE_SFX: los registros B..13 de HL, como ESCRIBE_PSG, pero el efecto se queda el canal C y el ruido: no se
; escriben el tono ni el volumen de A y B, y en R7 solo cuentan sus bits del canal C (el resto, la musica)
ESCRIBE_SFX:
	ld a,84h			; canal C y ruido para el efecto, 40 cuadros
	ld (SFX_MASK),a
	ld a,40
	ld (SFX_T),a
.r:	ld e,(hl)
	ld a,b
	push bc
	cp 4
	jr c,.no			; tonos de A y B
	cp 8
	jr z,.no
	cp 9
	jr z,.no			; volumenes de A y B
	cp 7
	jr nz,.w
	ld a,e
	and 24h				; tono y ruido del canal C
	ld (SFX_MIX),a
	ld e,a
	ld a,7
	call RDPSG
	and 0DBh
	or e
	ld e,a
	ld a,7
.w:	call WRTPSG
.no:	pop bc
	inc hl
	inc b
	ld a,b
	cp 0Eh
	jr nz,.r
	ret
FIN_7256:
	ASSERT FIN_7256 <= 7293h

; ------------------------------------------------------------------------------------------------ en huecos
	org 75D3h			; resto de DIBUJA_FIGURA (L_7979 pone a 0 75A1h + 7k, k = 0-7, hasta 75D2h), hasta 77B5h
FIN_CTX:
	ld a,1
	ld (MENUCTX),a
; BORRA5 (BORRA_PANTALLA): en las pantallas del menu (records, fin), el fondo: negro con la barra de abajo del
; menu y su paleta. En el juego no hace nada (FASE_ROTULO borra)
BORRA5:
	ld a,(MENUCTX)
	or a
	ret z
	call MODO_TXT
	call APAGA_M
	ld hl,BV0			; pagina 0 en negro (color 0 de la paleta del menu)
	call ORDEN_HL
	call ESPERA_CE
	ld a,FONDO_BANCO		; barra de abajo del menu: lineas 178-197
	ld hl,FONDO_DIR
	ld bc,20*128
	ld d,178
	call ROM_PAG0
	ld a,PALM_BANCO
	ld hl,PALM_DIR
	call PAL_ROM
	jr MENU5.enc
; MENU5 (PANTALLA_MENU)
MENU5:
	ld a,1
	ld (MENUCTX),a
	call MODO_TXT
	call APAGA_M			; (pantalla apagada mientras se pinta: si no, se ve a medias con la paleta anterior)
	ld a,8				; la imagen del menu: bancos 8 y 9
	ld hl,8000h
	ld bc,4000h
	ld d,0
	call ROM_PAG0
	ld a,9
	ld hl,8000h
	ld bc,212*128-4000h
	ld d,128
	call ROM_PAG0
	call FILAS_MENU
	ld a,PALM_BANCO
	ld hl,PALM_DIR
	call PAL_ROM
.enc:	jp ENCIENDE_M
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
	ld d,88				; (sin la fila de «redefinir», 16 lineas mas arriba)
FILA_M:					; A = color de la opcion (05h = marcada: la primera), HL = tabla, D = linea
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
	push bc
	ld c,(hl)
	inc hl
	ld b,(hl)			; bytes
	pop hl
; ROM_PAG0: BC bytes de la ROM (banco A, HL en 8000h-BFFFh) a la pagina 0 desde la linea D
ROM_PAG0:
	ld (RB_BANCO),a
	ld (RB_SRC),hl
	push bc
	xor a
	ld e,a
	call SETW
	pop bc
	jp ROM_A_VRAM
; PAL_ROM: paleta de 32 bytes de la ROM (banco A, HL)
PAL_ROM:
	ld (RB_BANCO),a
	ld (RB_SRC),hl
	di
	xor a
	out (99h),a
	ld a,80h+16
	out (99h),a
	ld bc,32
	ld a,1
	ld (RB_PAL),a
	call ROM_A_VRAM
	xor a
	ld (RB_PAL),a
	ret
F_T:	db ST_B_BANCO : dw ST_B_DIR, 16*128 : db ST_W_BANCO : dw ST_W_DIR, 16*128
F_J:	db SJ_B_BANCO : dw SJ_B_DIR, 16*128 : db SJ_W_BANCO : dw SJ_W_DIR, 16*128
F_R:	db SR_B_BANCO : dw SR_B_DIR, 16*128 : db SR_W_BANCO : dw SR_W_DIR, 16*128
F_D:	db 10 : dw MENU_P, 20*128 : db 10 : dw MENU_N, 20*128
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
BV0:	dw 0,0,0,0,256,212		; HMMV: pagina 0 entera a 0
	db 0,0,0C0h
; CAR5: la letra de 8 bytes de HL en la casilla (D_55E9) = fila * 256 + columna * 8, color (D_55E8). En el
; juego (MENUCTX = 0) no se pinta nada.
CAR5:
	push hl
	ld a,(MENUCTX)
	or a
	jr z,.fin
	ld de,(D_55E9)
	ld a,d
	cp 21
	jr nc,.fin
	add a,a
	add a,a
	add a,a
	add a,10
	ld d,a				; linea (fila 0 en la linea 10, como el menu)
	ld a,(D_55E8)
	rrca
	rrca
	rrca
	rrca
	and 15
	call TXT_COL
	ld (CFG),a
	ld a,(TXTMAP+1)			; fondo negro
	ld (CBG),a
	pop hl
	push hl
	push de
	ld de,CIFRAS+80			; cifras (las 10 primeras de CIFRAS): con el degradado del marcador
	or a
	sbc hl,de
	pop de
	pop hl
	push hl
	push ix				; (TABLA_RECORDS lleva su puntero en IX)
	ld ix,DEG8M
	ld a,0
	jr nc,.l
	inc a
.l:	call LETRA
	pop ix
.fin:	pop hl
	ld hl,(D_55E9)
	ld de,8
	add hl,de
	ld (D_55E9),hl
	ret
TXT_COL:				; color del MSX1 -> paleta del menu
	push hl
	ld hl,TXTMAP
	add a,l
	ld l,a
	jr nc,.n
	inc h
.n:	ld a,(hl)
	pop hl
	ret
; LETRA: 8 lineas desde HL en la pagina 0, linea D, X = E (A = 1: color de cada linea de la tabla IX)
LETRA:
	ld (LDEG),a
	ld b,8
.l:	push bc
	push hl
	push de
	ld a,(LDEG)
	or a
	jr z,.c
	ld a,(ix+0)
	ld (CFG),a
.c:	srl e				; byte
	xor a
	call SETW
	pop de
	pop hl
	push hl
	push de
	ld c,(hl)
	ld b,4
.p:	sla c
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
	ret
CFG:	db 15
CBG:	db 0
LDEG:	db 0
MENUCTX: db 1
DEG8M:	DEG8M_DATOS			; (el degradado del marcador en la paleta del menu: build_juego.py)
TXTMAP:	TXTMAP_DATOS			; (colores del MSX1 -> paleta del menu: build_juego.py)
FIN_H1:
	ASSERT FIN_H1 <= 77B6h

	org 7296h			; resto de la vieja VUELCA_VRAM (7293h: JP RENDER), hasta 7378h
; MODO_TXT: pantalla fija en la pagina 0: sin scroll, sin sprites, sin aviso de linea; la interrupcion quieta
MODO_TXT:
	call MUS_STOP
	xor a
	ld (MODO),a
	di
	ld c,23
	call REG
	xor a
	ld c,7
	call REG			; borde = color 0 (el negro de la paleta del menu)
	ld a,1Fh
	ld c,2
	call REG
	ld a,2Ah
	ld c,8
	call REG			; sin sprites, color 0 solido
	ld a,(RG0SAV)
	and 0EFh			; sin aviso de linea
	ld (RG0SAV),a
	ld c,0
	call REG
	ei
	ret
; MODO_JUEGO (FASE_ROTULO): paleta del juego, borde negro, aviso de linea, la interrupcion vuelve a trabajar
MODO_JUEGO:
	ld a,(MODO)
	or a
	ret nz
	xor a
	ld (MENUCTX),a
	ld a,10
	ld hl,PJ_DIR
	call PAL_ROM
	di
	ld a,1
	ld c,7
	call REG			; (el aviso de linea lo enciende RENDER al empezar el juego)
	ld a,1
	ld (MODO),a
	ei
	ret
ORDEN_HL:				; la orden de 15 bytes de HL
	ld de,CB
	ld bc,15
	ldir
	jp ORDEN
; BALDOSA (DIBUJA_SLOT): huella de la casilla del sitio SL_N (BH_H: h = 33 h + byte, por los 72 bytes de sus 9
; caracteres; BH_C: color), su sitio en la pagina 3 (SL_X, SL_Y) y BALD_ROM
BALDOSA:
	ld a,(SL_N)
	call DIR_SLOT
	ld c,(hl)
	inc hl
	ld a,(hl)
	ld (BH_C),a
	ld a,c
	and 3Fh
	call DIR_DEF
	push hl
	pop ix
	ld hl,0
	ld (BH_S),hl			; (BH_S: segunda huella, s = rlc s xor byte)
	ld c,9
.ch:	ld a,(ix+0)
	inc ix
	push hl
	ld l,a
	ld h,0
	add hl,hl
	add hl,hl
	add hl,hl
	ld de,D_D700
	add hl,de
	push hl
	pop iy
	pop hl
	ld b,8
.by:	ld d,h
	ld e,l
	add hl,hl
	add hl,hl
	add hl,hl
	add hl,hl
	add hl,hl
	add hl,de
	ld e,(iy+0)
	ld a,(BH_S)
	rlca
	xor e
	ld (BH_S),a
	ld d,0
	add hl,de
	inc iy
	djnz .by
	dec c
	jr nz,.ch
	ld (BH_H),hl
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
	add a,a
	ld (SL_X),a
	ld a,b
	add a,3
	add a,a
	add a,a
	add a,a
	ld c,a
	add a,a
	add a,c
	ld (SL_Y),a
	jp BALD_ROM
; HUELLA (de juego.asm): C = valor -> B = su color (D550h+valor), A = suma de sus 9 caracteres (C se conserva)
HUELLA:
	ld hl,D_D550
	ld b,0
	add hl,bc
	ld b,(hl)
	ld a,c
	and 3Fh
	push bc
	call SUMA_G
	pop bc
	ret
FIN_H3:
	ASSERT FIN_H3 <= 7379h

	org 746Fh			; tras el JP ANOTA de DIBUJA_FIGURA (L_7979 pone a 0 75A1h + 7k)
; FINAL5: la pantalla final (Humphrey celebrandolo, final_s5.png, bancos 16 y 17), las dos melodias del titulo y
; al fin de partida (GAME OVER y records), como el original
FINAL5:
	ld a,1
	ld (MENUCTX),a
	call MODO_TXT
	ld a,16
	ld hl,8000h
	ld bc,4000h
	ld d,0
	call ROM_PAG0
	ld a,17
	ld hl,8000h
	ld bc,212*128-4000h
	ld d,128
	call ROM_PAG0
	ld a,17
	ld hl,8000h+212*128-4000h
	call PAL_ROM
	call L_7C8A
	jp FIN_PARTIDA
; X_FIG (= TRES_CUARTOS; 29-11): HL = linea de la coordenada del juego HL. X e Y van en casillas de 32 con 24 px
; (desplazamiento 0-17h): linea = 24 * (HL / 32) + (HL AND 1Fh). Antes era HL * 3/4, que no es lo mismo dentro de la
; casilla: las figuras salian corridas hasta 6 px y Humphrey daba saltos al cambiar de casilla (12 de golpe)
X_FIG:
	push bc
	ld a,l
	and 1Fh
	ld c,a
	add hl,hl
	add hl,hl
	add hl,hl
	ld l,h
	ld h,0
	add hl,hl
	add hl,hl
	add hl,hl
	ld d,h
	ld e,l
	add hl,hl
	add hl,de			; 24 * casilla
	ld b,0
	add hl,bc
	pop bc
	ret
FIN_H4:
	ASSERT FIN_H4 <= 74C0h
