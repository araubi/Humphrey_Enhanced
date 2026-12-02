; Humphrey MSX2+ - arranque de la ROM (codigo propio, 28-11-2026, araubi con Claude).
; Humphrey (c) 1988 Zigurat Software / Made in Spain. Programa y graficos: J. Granados.
; Banco 0 (4000h): pantallas de carga, creditos y menu; despues prepara la VRAM del juego, copia el juego a la
; RAM (4000h-F37Fh: motor.asm) y salta a el. ROM ASCII16 (6000h: banco en 4000h; 7000h: banco en 8000h).

	include "datos.inc"
	include "motor_sim.inc"
CHGMOD	equ 005Fh
ENASLT	equ 0024h
RSLREG	equ 0138h
EXPTBL	equ 0FCC1h
RG1SAV	equ 0F3E0h
RG9SAV	equ 0FFE8h
RG25SA	equ 0FFFAh
H_KEYI	equ 0FD9Ah
H_TIMI	equ 0FD9Fh
NEWKEY	equ 0FBE5h

	output "banco0.bin"
	org 4000h
	db "AB"
	dw INICIO
	dw 0,0,0
	ds 6,0
INICIO:
	di
	ld sp,0F380h
	ld a,0C9h
	ld (H_KEYI),a
	ld (H_TIMI),a
	ld a,(002Dh)
	cp 2
	jr nc,MSX2P
	ld hl,TXT
.t:	ld a,(hl)
	or a
	jr z,.p
	call 00A2h
	inc hl
	jr .t
.p:	jr .p
MSX2P:
	; slot de la ROM (el de la pagina 1) y de la RAM (el de la pagina 3)
	call RSLREG
	rrca
	rrca
	and 3
	call SLOT_ID
	ld (ROMS),a
	in a,(0A8h)
	rlca
	rlca
	and 3
	ld c,a
	ld b,0
	ld hl,EXPTBL
	add hl,bc
	ld a,(hl)
	and 80h
	jr z,.ram1
	ld a,(0FFFFh)
	cpl
	rlca
	rlca
	and 3
	add a,a
	add a,a
	or c
	or 80h
	jr .ram2
.ram1:	ld a,c
.ram2:	ld (RAMS),a
	ld a,(ROMS)
	ld h,80h
	call ENASLT			; la ROM tambien en 8000h
	xor a
	ld (6000h),a
	inc a
	ld (7000h),a
	ld a,5
	call CHGMOD
	di
	ld a,(RG9SAV)
	or 80h				; 212 lineas
	ld (RG9SAV),a
	ld c,9
	call REG
	ld a,(RG1SAV)
	or 2				; sprites de 16x16
	ld (RG1SAV),a
	ei
	ld ix,D_CARGA
	call MOSTRAR
	ld de,300
	call TECLA
	ld ix,D_CRED
	call MOSTRAR
	ld de,0
	call TECLA
	call MUS_SEG3
	jp JUEGO			; (el menu lo lleva el juego: motor.asm, MENU5)
; MUS_SEG3: la imagen de la musica (banco MUSP: reproductor de ChipForge y su RAM, musica.asm) al segmento 3 de la
; RAM, el de la pagina 0 que nadie usa (la BIOS deja las paginas 0-3 en los segmentos 3-2-1-0). Lo hace un
; trozo copiado a E000h, porque cambia el banco de la pagina 1, donde esta este codigo.
MUS_SEG3:
	ld hl,TRAMPA
	ld de,0E000h
	ld bc,TRAMPA_L
	ldir
	jp 0E000h
TRAMPA:
	DISP 0E000h
	di
	ld a,(RAMS)
	ld h,80h
	call ENASLT			; RAM en la pagina 2...
	di
	ld a,3
	out (0FEh),a			; ... con el segmento 3
	ld a,MUSP_B
	ld (6000h),a			; la imagen en la pagina 1
	ld hl,4000h
	ld de,8000h
	ld bc,4000h
	ldir
	ld a,1
	out (0FEh),a
	xor a
	ld (6000h),a			; el banco 0 otra vez en la pagina 1
	ld a,(ROMS)
	ld h,80h
	call ENASLT			; y la ROM en la pagina 2
	ei
	ret
	ENT
TRAMPA_L equ $-TRAMPA
; SLOT_ID: A = slot primario -> A = su identificador (con el secundario si esta expandido), para la pagina 1
SLOT_ID:
	ld c,a
	ld b,0
	ld hl,EXPTBL
	add hl,bc
	ld a,(hl)
	and 80h
	or c
	ret p				; sin expandir: el primario
	ld c,a
	inc hl
	inc hl
	inc hl
	inc hl
	ld a,(hl)
	and 0Ch
	or c
	ret

D_CARGA: db P_CARGA_B : dw P_CARGA_A, P_CARGA_H*128 : db P_CARGA_Y
D_CRED:	db P_CRED_B : dw P_CRED_A, P_CRED_H*128 : db P_CRED_Y
D_MENU:	db P_MENU_B : dw P_MENU_A, P_MENU_H*128 : db P_MENU_Y

MOSTRAR:
	call APAGA
	di
	xor a
	ld c,25
	call REG
	ld (RG25SA),a
	ld c,26
	call REG
	ld c,27
	call REG
	ld c,23
	call REG
	ld c,7
	call REG
	ld a,1Fh
	ld c,2
	call REG
	ld a,2Ah
	ld c,8
	call REG
	ei
	ld hl,0
	ld de,256
	xor a
	call RELLENA
	call ESPERA_CE
	ld a,(ix+5)
	ld h,a
	ld l,0
	srl h
	rr l
	ld b,0
	call SETW
	ld a,(ix+0)
	ld l,(ix+1)
	ld h,(ix+2)
	call BANCO
	push hl
	ld b,32
.sk:	call GETB
	djnz .sk
	ld c,(ix+3)
	ld b,(ix+4)
	call VLOAD
	pop hl
	ld a,(ix+0)
	call BANCO
	call PALETA
	jp ENCIENDE

TECLA:					; (v1.1, Ruben: la barra o un boton del joystick 1)
.s:	ei
	halt
	call PULSADO
	jr z,.s
.p:	ei
	halt
	dec de
	ld a,d
	or e
	ret z
	call PULSADO
	jr nz,.p
	ret
PULSADO:				; Z: barra o boton A/B del joystick 1 pulsado
	ld a,(NEWKEY+8)
	rra
	jr nc,.si
	ld a,1
	call 00D8h			; GTTRIG
	or a
	jr nz,.si
	ld a,3
	call 00D8h
	or a
	jr nz,.si
	inc a
	ret
.si:	xor a
	ret
APAGA:
	ld a,(RG1SAV)
	and 0BFh
	ld c,1
	di
	call REG
	ei
	ret
ENCIENDE:
	ld a,(RG1SAV)
	or 40h
	ld c,1
	di
	call REG
	ei
	ret

; JUEGO: VRAM del juego, el juego a la RAM y a jugar
JUEGO:
	call APAGA
	di				; paleta a negro: con la pantalla apagada se ve el color del borde (el 1 de los creditos era verde)
	xor a
	out (99h),a
	ld a,80h+16
	out (99h),a
	xor a
	ld b,32
.pn:	out (9Ah),a
	djnz .pn
	ei
	di
	xor a
	ld c,23
	call REG
	ld c,26
	call REG
	ld c,27
	call REG
	ld c,25
	call REG
	ld a,1
	ld c,7
	call REG			; borde negro
	ld a,0Ah
	ld c,8
	call REG			; sin sprites hasta que el juego los ponga
	ld a,0F7h
	ld c,5
	call REG
	ld a,3
	ld c,11
	call REG
	ld a,3Eh
	ld c,6
	call REG			; patrones de sprites en 1F000h
	ei
	ld hl,0
	ld de,1023
	ld a,11h
	call RELLENA
	call ESPERA_CE
	; marcador en las paginas 0 y 1 (lineas 186-205, MLIN de motor.asm)
	ld b,1
	ld hl,1D00h
	call SETW
	ld a,MARC_B
	ld hl,MARC_A
	ld bc,MARC_L
	call VLOADB
	ld b,3
	ld hl,1D00h
	call SETW
	ld a,MARC_B
	ld hl,MARC_A
	ld bc,MARC_L
	call VLOADB
	; patrones de Humphrey guardados: cuadros 0-8 en la pagina 0 (linea 212), 9-17 en la 1
	ld b,1
	ld hl,2A00h			; 06A00h
	call SETW
	ld a,HPAT0_B
	ld hl,HPAT0_A
	ld bc,HPAT0_L
	call VLOADB
	ld b,3
	ld hl,2A00h			; 0EA00h (los cuadros 13 y 14, del salto, ocupan 6 lineas: motor.asm, SPR_LIN)
	call SETW
	ld a,HPAT1_B
	ld hl,HPAT1_A
	ld bc,HPAT1_L
	call VLOADB
	; colores de Humphrey: pagina 2, lineas 180-233 (384 bytes por cuadro)
	ld b,5
	ld hl,1A00h			; 15A00h
	call SETW
	ld a,HCOL_B
	ld hl,HCOL_A
	ld bc,HCOL_L
	call VLOADB
	; atributos de sprites a fin de tabla
	ld b,7
	ld hl,3A00h
	call SETW
	ld a,216
	out (98h),a
	ld b,7
	ld hl,3E00h
	call SETW
	ld a,216
	out (98h),a
	; el juego: C000h-F37Fh desde la ROM (banco IMGC en 8000h), slots, y el cargador que hay alli
	di
	ld a,(ROMS)			; (ROMS/RAMS y la pila quedan debajo de lo que se copia: a registros)
	ld ixh,a
	ld a,(RAMS)
	ld ixl,a
	ld a,IMGC_B
	ld (7000h),a
	ld hl,8000h
	ld de,0C000h
	ld bc,IMG_C_L
	ldir
	ld a,ixh
	ld (ROMSLOT),a
	ld a,ixl
	ld (RAMSLOT),a
	jp CARGADOR

REG:
	out (99h),a
	push af
	ld a,c
	or 80h
	out (99h),a
	pop af
	ret
SETW:
	di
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
	ei
	ret
ORDEN:
	push hl
	call ESPERA_CE
	pop hl
	di
	ld a,32
	out (99h),a
	ld a,80h+17
	out (99h),a
	ld bc,0F9Bh
	otir
	ei
	ret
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
RELLENA:				; HMMV con A desde la linea HL, DE lineas
	ld (CB+12),a
	ld (CB+6),hl
	ld (CB+10),de
	ld hl,0
	ld (CB+4),hl
	ld (CB+13),hl
	ld hl,256
	ld (CB+8),hl
	ld a,0C0h
	ld (CB+14),a
	ld hl,CB
	jp ORDEN
BANCO:
	ld (BANK),a
	ld (7000h),a
	ret
GETB:
	ld a,(hl)
	inc hl
	bit 6,h
	ret z
	push af
	ld h,80h
	ld a,(BANK)
	inc a
	call BANCO
	pop af
	ret
VLOADB:
	call BANCO
VLOAD:
	call GETB
	out (98h),a
	dec bc
	ld a,b
	or c
	jr nz,VLOAD
	ret
PALETA:
	di
	xor a
	out (99h),a
	ld a,80h+16
	out (99h),a
	ld b,32
.p:	call GETB
	out (9Ah),a
	djnz .p
	ei
	ret

TXT:	db "Humphrey MSX2+: hace falta un MSX2+ o un turbo R.",0

; Relleno que nunca se ejecuta, para que openMSX reconozca el mapper ASCII16 (solo LD (6000h),A y LD (7000h),A)
ASCII16_MARCA:
	REPT 12
	ld (6000h),a
	ld (7000h),a
	ENDR
	ret
FIN:
	ASSERT FIN <= 8000h
	ds 8000h-$,0FFh
	OUTEND
	org 0F000h
CB:	ds 15
BANK:	db 0
ROMS:	db 0
RAMS:	db 0
B_FACIL: db 0
