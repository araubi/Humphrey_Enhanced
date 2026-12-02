; Humphrey girado (MSX2): ROM ASCII16 de 512 KB (codigo propio, 28-11-2026, araubi con Claude).
; Humphrey (c) 1988 Zigurat Software / Made in Spain. Programa y graficos: J. Granados.
;
; Bancos de 16 KB:   0 arranque y pantallas      1-3 motor (motor.bin: 4000h-F1FFh)
;   4-5 carga   6-7 creditos   8-9 menu   10 marcador, sprites, paletas y tablas de color
;   11-13 enemigos (30 tipos, 14 por banco, 1152 bytes cada uno)
; El cambio de banco solo con LD (6000h),A y LD (7000h),A (ASCII16; openMSX la reconoce sola).

	include "rom_datos.inc"		; (build_juego.py) direcciones dentro del banco 10
CHGMOD	equ 005Fh
ENASLT	equ 0024h
RSLREG	equ 0138h
SNSMAT	equ 0141h
EXPTBL	equ 0FCC1h
SLTTBL	equ 0FCC5h
RG0SAV	equ 0F3DFh
RG1SAV	equ 0F3E0h
RG8SAV	equ 0FFE7h
RG9SAV	equ 0FFE8h
JIFFY	equ 0FC9Eh
AYUDA	equ 0F200h			; ayudante en la RAM de la pagina 3 (copia del motor)
PILA_A	equ 0F380h			; pila del arranque (baja hacia F300h)
B_ROM	equ 0F2F0h			; slot de la ROM y de la RAM (formato de ENASLT). En el juego, F200h-F355h es suyo:
B_RAM	equ 0F2F1h			; al volver al menu (MENU_OTRA) los repone desde E293h-E295h
P_PAL	equ 0F2F2h
P_BANCO	equ 0F2F4h
P_LIN	equ 0F2F5h
B_FACIL	equ 0F2F8h
P_T	equ 0F2F6h
B_MUS	equ 0F2F9h			; 1 = hay RAM para la musica (128 KB o mas)			; dificultad elegida (se conserva entre partidas)

	output "Humphrey_girado_juego.rom"
	org 4000h
	db "AB"
	dw ARRANCA
	dw 0,0,0
	ds 6,0
	jp MENU_DE_NUEVO		; 4010h: vuelta desde el juego (fin de partida)

ARRANCA:
	di
	ld sp,PILA_A
	ld a,(002Dh)
	or a
	jr nz,.msx2
	ei
	ld hl,TXT
.t:	ld a,(hl)
	or a
	jr z,.p
	call 00A2h
	inc hl
	jr .t
.p:	jr .p
.msx2:
	ld a,0C9h
	ld (0FD9Fh),a
	ld (0FD9Ah),a
	; slot de la ROM (pagina 1) y de la RAM (pagina 3)
	call RSLREG
	rrca
	rrca
	and 3
	ld d,1
	call SLOT_ID
	ld (B_ROM),a
	call RSLREG
	rlca
	rlca
	and 3
	ld d,3
	call SLOT_ID
	ld (B_RAM),a
	ld a,5
	call CHGMOD
	di
	ld a,(RG9SAV)
	or 80h				; 212 lineas
	ld (RG9SAV),a
	ld c,9
	call REG
	ld a,(RG1SAV)
	or 3				; sprites de 16x16 ampliados (32x32: la mascara de la franja del marcador)
	ld (RG1SAV),a
	ld c,1
	call REG
	xor a
	ld c,7
	call REG			; borde: color 0
	xor a
	ld (B_FACIL),a
MENU_DE_NUEVO:
	di
	ld sp,PILA_A
	ld a,0C9h
	ld (0FD9Fh),a
	ld (0FD9Ah),a
	ld a,(B_ROM)
	ld h,80h
	call ENASLT			; la ROM tambien en la pagina 2 (ventana de datos)
	di
	ld a,(RG0SAV)
	and 0EFh			; sin aviso de linea
	ld (RG0SAV),a
	ld c,0
	call REG
	xor a
	ld c,23
	call REG
	ld a,1Fh
	ld c,2
	call REG			; pagina 0
	ld a,2Ah
	ld c,8
	call REG			; color 0 solido, sin sprites
	xor a
	ld c,7
	call REG			; borde: color 0
	call PSG_CALLA
	ei
	; pantalla de carga: hasta una tecla o 5 segundos
	ld a,4
	ld b,192
	ld hl,PAL_CARGA
	call PANTALLA
	ld hl,250
	call ESPERA_T
	; creditos: hasta una tecla (el menu lo lleva el juego)
	ld a,6
	ld b,212
	ld hl,PAL_CRED
	call PANTALLA
	ld hl,0
	call ESPERA_T
	call SUELTA
	; preparar la VRAM del juego
	ld hl,PAL_NEGRA
	call PALETA_DE
	call BORRA_JUEGO
	ld a,1
	ld c,7
	call REG			; borde negro (color 1)
	ld a,10
	ld (7000h),a
	ld a,3				; franja negra (lineas 192-195 de la pagina 3: margen del aviso de linea) y
	ld d,192			; marcador (lineas 196-215)
	ld e,0
	call SETW
	ld bc,4*128
.fn:	ld a,11h
	out (98h),a
	dec bc
	ld a,b
	or c
	jr nz,.fn
	ld hl,MARC_DIR
	ld bc,20*128
	call MANDA
	ld hl,CIF_DIR			; cifras del marcador: pagina 3, lineas 216-223, X 0-79
	ld d,216
.cf:	push de
	ld a,3
	ld e,0
	call SETW
	ld bc,40
	call MANDA
	pop de
	inc d
	ld a,d
	cp 224
	jr nz,.cf
	ld a,3				; patrones de sprite: 1F000h (pagina 3, linea 224)
	ld d,224
	ld e,0
	call SETW
	ld hl,SPR_DIR
	ld bc,12*32
	call MANDA
	ld a,3				; colores de sprite: 1F800h (linea 240)
	ld d,240
	ld e,0
	call SETW
	ld hl,SPC_DIR
	ld bc,12*16
	call MANDA
	ld a,14				; figuras fijas
	ld (7000h),a
	ld hl,8000h
	ld d,0
.ti:	push de
	ld a,2
	ld e,0
	call SETW
	ld bc,22
	call MANDA
	pop de
	inc d
	ld a,d
	cp 224
	jr nz,.ti
	ld d,48
	call FILA_P3
	ld d,168
	call FILA_P3
	ld d,0				; rotulo FASE: tira derecha de la pagina 2 (X 212), lineas 0-47
.ro:	push de
	ld a,2
	ld e,106
	call SETW
	ld bc,22
	call MANDA
	pop de
	inc d
	ld a,d
	cp 48
	jr nz,.ro
	ld a,3				; mascara (6 sprites, patron 48, color 1) y fin de la lista (1FA00h, linea 244)
	ld d,244
	ld e,0
	call SETW
	ld b,6
	ld c,44
.sa:	ld a,217
	out (98h),a
	ld a,c
	out (98h),a
	add a,32
	ld c,a
	ld a,48
	out (98h),a
	xor a
	out (98h),a
	djnz .sa
	ld a,216
	out (98h),a
	ld a,3				; su patron: filas 0-2 llenas (6 lineas ampliadas), 1F180h (linea 227)
	ld d,227
	ld e,0
	call SETW
	ld b,2
.pt:	ld c,3
.p1:	ld a,0FFh
	out (98h),a
	dec c
	jr nz,.p1
	ld c,13
.p0:	xor a
	out (98h),a
	dec c
	jr nz,.p0
	djnz .pt
	ld a,3				; sus colores: los 16 de los sprites 0-5 a 1 (negro), 1F800h (linea 240)
	ld d,240
	ld e,0
	call SETW
	ld b,6*16
.co:	ld a,1
	out (98h),a
	djnz .co

	di
	ld a,3Eh
	ld c,6
	call REG
	ld a,0F7h
	ld c,5
	call REG
	ld a,3
	ld c,11
	call REG
	ld a,8
	ld c,8
	call REG
	ld a,10
	ld (7000h),a
	ld hl,PJ_DIR
	call PALETA
	; ayudante a la RAM de la pagina 3 y copia del motor
	ld hl,AYUDA_ROM
	ld de,AYUDA
	ld bc,AYUDA_FIN-AYUDA
	ldir
	jp AYUDA

TIRA_DIF:				; fila de la dificultad del menu (lineas 104-123) segun B_FACIL
	ld a,10
	ld (7000h),a
	ld a,0
	ld d,104
	ld e,0
	call SETW
	ld hl,MENU_N
	ld a,(B_FACIL)
	or a
	jr z,.n
	ld hl,MENU_P
.n:	ld bc,20*128
	jp MANDA
FILA_P3:				; 24 lineas de 128 bytes desde HL a la pagina 3, desde la linea D
	ld b,24
.l:	push bc
	push de
	ld a,3
	ld e,0
	call SETW
	ld bc,128
	call MANDA
	pop de
	inc d
	pop bc
	djnz .l
	ret
; ------------------------------------------------------------------------------------------------
AYUDA_ROM:
	phase AYUDA
	di
	; musica: reproductor (banco 18) al segmento 4 de la RAM y los rags (banco 19) al 5, por la pagina 2
	ld a,(B_RAM)
	ld h,80h
	call ENASLT
	di
	; hay RAM para la musica si hay mapper (los segmentos 4 y 5 son distintos) y el 4 no es el de la pagina 3
	ld a,5
	out (0FEh),a
	ld a,(8000h)
	ld e,a				; (lo que habia, para dejarlo igual)
	ld a,0AAh
	ld (8000h),a
	ld a,4
	out (0FEh),a
	ld a,(8000h)
	ld d,a
	ld a,55h
	ld (8000h),a
	ld a,5
	out (0FEh),a
	ld a,(8000h)
	ld b,a
	ld a,e
	ld (8000h),a
	ld a,4
	out (0FEh),a
	ld a,b
	cp 0AAh
	jr nz,.no			; sin mapper (64 KB sin mas): el mismo sitio
	ld hl,0C000h			; con 64 KB de RAM en mapper el segmento 4 es el 0 (la pagina 3)
	ld a,(hl)
	cpl
	ld (8000h),a
	cp (hl)
	jr nz,.hay
	cpl
	ld (8000h),a			; (deja la pagina 3 como estaba)
	jr .no
.no:	ld a,d
	ld (8000h),a
	xor a
	jr .sin
.hay:	ld a,18
	ld (6000h),a
	ld hl,4000h
	ld de,8000h
	ld bc,4000h
	ldir
	ld a,5
	out (0FEh),a
	ld a,19
	ld (6000h),a
	ld hl,4000h
	ld de,8000h
	ld bc,4000h
	ldir
	ld a,1
.sin:	ld (B_MUS),a
	ld a,1
	out (0FEh),a
	ld a,(B_ROM)
	ld h,80h
	call ENASLT
	di
	ld a,1				; pagina 2 = ROM banco 1 -> RAM de la pagina 1
	ld (7000h),a
	ld a,(B_RAM)
	ld h,40h
	call ENASLT
	di
	ld hl,8000h
	ld de,4000h
	ld bc,4000h
	ldir
	ld a,(B_ROM)			; pagina 1 = ROM banco 2 -> RAM de la pagina 2
	ld h,40h
	call ENASLT
	ld a,2
	ld (6000h),a
	ld a,(B_RAM)
	ld h,80h
	call ENASLT
	di
	ld hl,4000h
	ld de,8000h
	ld bc,4000h
	ldir
	ld a,3				; banco 3 -> C000h-F1FFh
	ld (6000h),a
	ld hl,4000h
	ld de,0C000h
	ld bc,3200h
	ldir
	ld a,(B_RAM)
	ld h,40h
	call ENASLT
	di
	ld a,(B_ROM)
	ld (0E293h),a
	ld a,(B_RAM)
	ld (0E294h),a
	ld a,(B_MUS)
	ld (0E296h),a
	jp 0E290h
AYUDA_FIN:
	dephase
	ASSERT AYUDA_FIN <= 0F2F0h

; ------------------------------------------------------------------------------------------------
; SLOT_ID: A = slot primario de la pagina D -> A = slot en el formato de ENASLT
SLOT_ID:
	ld c,a
	ld b,0
	ld hl,EXPTBL
	add hl,bc
	bit 7,(hl)
	jr z,.p
	ld hl,SLTTBL
	add hl,bc
	ld a,(hl)			; registro de subslot: el de la pagina D
	ld b,d
	inc b
	jr .s1
.s:	rrca
	rrca
.s1:	djnz .s
	and 3
	add a,a
	add a,a
	or c
	or 80h
	ret
.p:	ld a,c
	ret
REG:	out (99h),a
	ld a,c
	or 80h
	out (99h),a
	ret
; SETW: escribir en la VRAM, pagina A, linea D, byte E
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
	ei
	ret
MANDA:
	ld a,(hl)
	out (98h),a
	inc hl
	dec bc
	ld a,b
	or c
	jr nz,MANDA
	ret
PALETA_DE:				; HL = 32 bytes en esta ROM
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
; PANTALLA: imagen de B lineas desde el banco A (y el siguiente) a la pagina 0, con la paleta HL (en esta ROM)
PANTALLA:
	ld (P_PAL),hl
	ld (P_BANCO),a
	ld a,b
	ld (P_LIN),a
	ld hl,PAL_NEGRA
	call PALETA
	call BORRA_VRAM
	ld a,(P_BANCO)
	ld (7000h),a
	xor a
	ld d,a
	ld e,a
	call SETW
	ld hl,8000h
	ld bc,4000h
	call MANDA
	ld a,(P_BANCO)
	inc a
	ld (7000h),a
	ld a,(P_LIN)
	ld h,a
	ld l,0
	srl h
	rr l				; lineas * 128
	ld de,4000h
	or a
	sbc hl,de
	ld b,h
	ld c,l
	ld hl,8000h
	call MANDA
	ld hl,(P_PAL)
	jp PALETA
; BORRA_VRAM: las 4 paginas a cero (HMMV)
BORRA_VRAM:
	call ESPERA_CE
	di
	ld a,36
	out (99h),a
	ld a,80h+17
	out (99h),a
	ld hl,BV_T
	ld bc,0B9Bh
	otir
	ei
	jp ESPERA_CE
BV_T:	dw 0,0,256,1023		; DX, DY, NX, NY
	db 0,0,0C0h		; CLR, ARG, HMMV
; BORRA_JUEGO: paginas 0-2 en negro (color 1), la 3 a cero
BORRA_JUEGO:
	call BORRA_VRAM
	call ESPERA_CE
	di
	ld a,36
	out (99h),a
	ld a,80h+17
	out (99h),a
	ld hl,BJ_T
	ld bc,0B9Bh
	otir
	ei
	jp ESPERA_CE
BJ_T:	dw 0,0,256,768
	db 11h,0,0C0h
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
; SUELTA: espera a que no haya ninguna tecla pulsada
ALGUNA:					; NZ si hay alguna tecla pulsada
	ld b,11
.f:	ld a,b
	dec a
	push bc
	call SNSMAT
	pop bc
	inc a
	ret nz
	djnz .f
	ld a,1				; (v1.1, Ruben: tambien los botones del joystick 1)
	call 00D8h			; GTTRIG
	or a
	ret nz
	ld a,3
	call 00D8h
	or a
	ret
SUELTA:
	call ALGUNA
	jr nz,SUELTA
	ret
; ESPERA_T: hasta una tecla; si HL <> 0, como mucho HL cuadros
ESPERA_T:
	ld (P_T),hl
	call SUELTA
.w:	call ALGUNA
	ret nz
	ld hl,(P_T)
	ld a,h
	or l
	jr z,.w
	halt
	dec hl
	ld (P_T),hl
	ld a,h
	or l
	jr nz,.w
	ret
PSG_CALLA:
	ld a,7
	out (0A0h),a
	ld a,0BFh
	out (0A1h),a
	ret
TXT:	db "Humphrey girado necesita un MSX2.",0
PAL_NEGRA:	ds 32,0
	include "rom_pal.inc"		; PAL_CARGA, PAL_CRED, PAL_MENU

	; relleno que nunca se ejecuta: que openMSX vea ASCII16
	rept 40
	ld (6000h),a
	ld (7000h),a
	endr
	ASSERT $ <= 8000h
	ds 8000h-$,0FFh

; bancos 1-3: el motor
	incbin "motor.bin",0,4000h
	incbin "motor.bin",4000h,4000h
	incbin "motor.bin",8000h,3200h
	ds 4000h-3200h,0FFh
; bancos 4-9: pantallas
	incbin "carga.bin"
	ds 8000h-192*128,0
	incbin "cred.bin"
	ds 8000h-212*128,0
	incbin "menu.bin"
	ds 8000h-212*128,0
; banco 10
	incbin "banco10.bin"
	ds 4000h-BANCO10_LARGO,0FFh
; bancos 11-13
	incbin "enemigos_rom.bin"
	ds 0C000h-ENE_LARGO,0FFh
; 14: figuras fijas (tira de la pagina 2 y filas de sitios 2 y 7 de la pagina 3)
	incbin "banco14.bin"
	ds 4000h-224*22-48*128-48*22,0FFh
; 15: menu del juego (filas T, J y R en blanco y en azul, barra de abajo, paleta del menu)
	incbin "banco15.bin"
	ds 4000h-BANCO15_LARGO,0FFh
; 16-17: pantalla final (212 lineas y su paleta al final)
	incbin "final.bin"
	ds 8000h-212*128-32,0FFh
; 18: reproductor de ChipForge (para el segmento 4 de la RAM); 19: los 10 rags (segmento 5)
	incbin "musica/reproductor.bin"
	ds 4000h-REP_LARGO,0FFh
	incbin "musica/rags.bin"
	ds 4000h-RAGS_LARGO,0FFh
; 20-30: casillas rehechas (288 bytes, 56 por banco); 31: su tabla (build_juego.py)
	incbin "baldosas.bin"
