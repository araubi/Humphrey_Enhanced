; Humphrey en ROM de 64 KB para cualquier mapper (codigo propio; v1.1, 8-11-2026).
; Ensamblar desde build.py (que antes codifica la imagen: enc_*.bin y marcas_*.inc).
;
; Bancos de 16 KB:  0 = cabecera + arranque + juego C000h-E28Fh
;                   1 = juego 4000h-7FFFh,  2 = juego 8000h-BFFFh,  3 = VRAM del juego (16 KB)
; El arranque hace lo que el BASIC y el cargador "todo" de la cinta: SCREEN 2, sprites 16x16,
; COLOR 9,9,1, VRAM entera y la imagen del juego en 4000h-E28Fh con RAM en las paginas 1 y 2; luego
; JP 4000h con la BIOS en la pagina 0.
;
; v1.1 (leccion del OCM, lecciones/LECCIONES_OCM.md; deteccion como en Black Beard v1.1, de araubi):
; - Averigua el mapper con el que la ha puesto el ordenador o el cargador (ASCII16, ASCII8, Konami SCC
;   o Konami) y cambia de banco con sus registros, siempre con LD (HL),n y en direcciones estandar.
; - Los datos van comprimidos con un formato sin ningun byte 32h (DESC): asi el cargador SofaROM no ve
;   las mas de 230 instrucciones LD (5xxx-7xxx),A del juego (escriben en sus variables) ni las parchea.
; - Relleno que nunca se ejecuta para que openMSX la reconozca como ASCII16: solo LD (6000h),A y
;   LD (7000h),A. El juego no cambia nunca de banco: solo el arranque.

RSLREG	equ 0138h
ENASLT	equ 0024h
CHGMOD	equ 005Fh
LDIRVM	equ 005Ch
WRTVDP	equ 0047h
EXPTBL	equ 0FCC1h
SLTTBL	equ 0FCC5h
FORCLR	equ 0F3E9h
BAKCLR	equ 0F3EAh
BDRCLR	equ 0F3EBh
RG1SAV	equ 0F3E0h
CLIKSW	equ 0F3DBh
C000_ROM equ 4800h		; juego C000h-E28Fh (codificado) en el banco 0

	IFDEF SPRITES
	IFDEF CAMARA
	output "Humphrey_sprites_camara.rom"
	ELSE
	output "Humphrey_sprites.rom"
	ENDIF
	include "marcas_spr.inc"
	include "h3_largo.inc"
ZONA3		equ 0F9B5h		; (como en sprites.asm)
ZONA4		equ 0F39Ah		; (como en sprites.asm: TICK al principio, RITMO en +11)
ZONA3_LARGO	equ 0FAF5h-ZONA3
	define ENC_C000 "enc_spr_c000.bin"
	define ENC_B1 "enc_spr_b1.bin"
	define ENC_B2 "enc_spr_b2.bin"
	define ENC_VRAM "enc_spr_vram.bin"
	define ENC_ZONA "enc_spr_zona.bin"
	define ENC_ZONA2 "enc_spr_zona2.bin"
	define ENC_ZONA3 "enc_spr_zona3.bin"
	define ENC_ZONA4 "enc_spr_zona4.bin"
	define ENC_ZONA5 "enc_spr_zona5.bin"
	define ENC_ZONA6 "enc_spr_zona6.bin"
	ELSE
	output "Humphrey_turbo.rom"
	include "marcas_tur.inc"
	define ENC_C000 "enc_tur_c000.bin"
	define ENC_B1 "enc_tur_b1.bin"
	define ENC_B2 "enc_tur_b2.bin"
	define ENC_VRAM "enc_tur_vram.bin"
	ENDIF
	org 4000h
	db "AB"
	dw ARRANCA
	dw 0, 0, 0
	ds 6, 0

ARRANCA:
	di
	ld sp,0F380h
	ld hl,COPIA_ORIGEN
	ld de,COPIA
	ld bc,COPIA_FIN-COPIA
	ldir
	jp COPIA

COPIA_ORIGEN:
	phase 0E400h
COPIA:
	ld a,0C9h			; ganchos de interrupcion a RET: otros cartuchos (p. ej. el Video
	ld (0FD9Fh),a			; Utility del HB-F900) tendrian aqui rutinas que usan RAM que
	ld (0FD9Ah),a			; vamos a ocupar
	; slot de esta ROM (pagina 1) y de la RAM (pagina 2)
	call RSLREG
	rrca
	rrca
	ld d,1
	call SLOT_ID
	ld (SLOT_ROM),a
	call RSLREG
	rrca
	rrca
	rrca
	rrca
	ld d,2
	call SLOT_ID
	ld (SLOT_RAM),a
	; pantalla como la deja el BASIC de la cinta (SCREEN 2,2 : COLOR 9,9,1)
	xor a
	ld (CLIKSW),a
	ld a,9
	ld (FORCLR),a
	ld (BAKCLR),a
	ld a,1
	ld (BDRCLR),a
	ld a,2
	call CHGMOD
	ld a,(RG1SAV)
	or 2				; sprites de 16x16
	ld b,a
	ld c,1
	call WRTVDP
	; ROM tambien en la pagina 2 y averiguar el mapper (pagina 1 = banco 0)
	ld h,80h
	call ROM_EN
	call DETECTA
	; 1) VRAM (banco 3), pasando por la RAM de la pagina 1
	ld a,3
	call PAG2
	ld h,40h
	call RAM_EN
	ld hl,8000h
	ld de,4000h
	call DESC_16K
	ld hl,4000h
	ld de,0000h
	ld bc,4000h
	call LDIRVM
	IFDEF SPRITES
	; v1.18: sprites de color de Humphrey (h3_datos.bin, tras la VRAM en el banco 3): a la RAM de la
	; pagina 1 y de alli a la RAM de la pagina 0, debajo de la BIOS (P0_BASE = 0100h)
	ld hl,H3_ROM+4000h
	ld de,4000h
	ld bc,H3_LARGO
	call DESC
	di
	call P0B_RAM
	ld hl,4000h
	ld de,0100h
	ld bc,H3_LARGO
	ldir
	call P0B_ROM
	ENDIF
	di
	ld h,40h
	call ROM_EN
	; 2) C000h-E28Fh (banco 0)
	ld hl,C000_ROM
	ld de,0C000h
	ld bc,2290h
	call DESC
	IFDEF SPRITES
	ld hl,ZONA_ROM			; codigo que no cabe en la imagen: a F87Fh (FNKSTR), 160 bytes
	ld de,0F87Fh
	ld bc,160
	call DESC
	ld hl,ZONA2_ROM			; y a F6E4h-F87Eh (variables del BASIC), 411 bytes
	ld de,0F6E4h
	ld bc,411
	call DESC
	ld hl,ZONA3_ROM			; y a ZONA3 (final de las colas de PLAY)
	ld de,ZONA3
	ld bc,ZONA3_LARGO
	call DESC
	ld hl,ZONA4_ROM			; y a ZONA4 (USRTAB y bases de pantalla del BASIC, tras CHGMOD)
	ld de,ZONA4
	ld bc,65
	call DESC
	ld hl,ZONA5_ROM			; ZONA5 (variables del interprete BASIC)
	ld de,0F660h
	ld bc,132
	call DESC
	ld hl,ZONA6_ROM			; ZONA6 (teclado de la BIOS): de momento a E900h; se pone en su sitio al
	ld de,0E900h			; final, con las interrupciones cerradas (antes la BIOS aun lee el teclado)
	ld bc,110
	call DESC
	ENDIF
	; 3) 8000h-BFFFh (banco 2): a la pagina 1 y de alli a la 2
	ld a,2
	call PAG2
	ld h,40h
	call RAM_EN
	ld hl,8000h
	ld de,4000h
	call DESC_16K
	ld h,80h
	call RAM_EN
	ld hl,4000h
	ld de,8000h
	ld bc,4000h
	ldir
	; 4) 4000h-7FFFh (banco 1)
	ld h,40h
	call ROM_EN
	ld h,80h
	call ROM_EN
	ld a,1
	call PAG2
	ld h,40h
	call RAM_EN
	ld hl,8000h
	ld de,4000h
	call DESC_16K
	ld h,80h
	call RAM_EN
	di
	IFDEF SPRITES
	ld hl,ZONA4			; H.KEYI: JP TICK (cuenta cuadros; H.TIMI sigue en RET)
	ld (0FD9Bh),hl
	ld a,0C3h
	ld (0FD9Ah),a
	ld a,(002Bh)			; bit 7: 50 Hz
	rlca
	ld a,8
	jr c,.hz
	ld a,10
.hz:
	ld (ZONA4+11),a			; RITMO
	ld hl,0E900h
	ld de,0FBDAh
	ld bc,110
	ldir
	ENDIF
	jp 4000h

ROM_EN:
	ld a,(SLOT_ROM)
	jr SLOT_EN
RAM_EN:
	ld a,(SLOT_RAM)
SLOT_EN:
	call ENASLT
	di
	ret

; DESC: descomprime en DE los BC bytes que salen del flujo de HL. El flujo no tiene ningun byte 32h
; (el codigo de LD (nn),A): 32h y ESC van como ESC 01 y ESC 00; ESC n (n >= 2) = n copias mas del
; ultimo byte. (Codigo propio; el codificador esta en build.py.)
ESC	equ 0E5h
DESC_16K:
	ld bc,4000h
DESC:
	push de
	pop ix
	add ix,bc			; IX = final
.b:
	ld a,(hl)
	inc hl
	cp ESC
	jr z,.esc
.pon:
	ld (de),a
	inc de
.sig:
	ld a,e
	cp ixl
	jr nz,.b
	ld a,d
	cp ixh
	jr nz,.b
	ret
.esc:
	ld a,(hl)
	inc hl
	or a
	jr nz,.no_esc
	ld a,ESC			; ESC 00 = ESC
	jr .pon
.no_esc:
	dec a
	jr nz,.racha
	ld a,32h			; ESC 01 = 32h
	jr .pon
.racha:
	inc a				; ESC n = n copias del ultimo byte
	push hl
	ld c,a
	ld b,0
	ld h,d
	ld l,e
	dec hl
	ldir
	pop hl
	jr .sig

; DETECTA (como en Black Beard v1.1): ROM en las paginas 1 y 2. Deja la pagina 1 con el banco 0.
DETECTA:
	ld hl,6000h
	ld (hl),3			; ASCII16: 4000h = banco 3; ASCII8: 4000h-5FFFh = pagina 3 de 8K
	ld a,(4000h)
	ld b,0
	cp MARCA_A16
	jr z,.fija
	inc b
	cp MARCA_8K3
	jr z,.fija
	ld hl,5000h			; Konami SCC: 4000h-5FFFh = pagina 3; Konami: no hace nada
	ld (hl),3
	ld a,(4000h)
	ld b,2
	cp MARCA_8K3
	jr z,.fija
	inc b
.fija:
	ld a,b
	ld (MAPA),a
	ld hl,6000h
	cp 2
	jr nc,.kon
	ld (hl),0			; ASCII16 y ASCII8: 6000h <- 0
	or a
	ret z
	ld hl,6800h
	ld (hl),1			; ASCII8: 6000h-7FFFh <- pagina 1
	ret
.kon:
	jr nz,.k4
	ld hl,5000h			; Konami SCC
	ld (hl),0
	ld hl,7000h
	ld (hl),1
	ret
.k4:
	ld (hl),1			; Konami: 6000h-7FFFh <- pagina 1 (4000h fijo)
	ret

; PAG2: banco A (de 16K) en 8000h-BFFFh. ROM en la pagina 2 (y en la 1: registros ASCII en 6000h-7FFFh).
PAG2:
	ld c,a
	ld a,(MAPA)
	or a
	jr nz,.p8
	ld hl,7000h			; ASCII16
	ld (hl),c
	ret
.p8:
	ld hl,7000h			; ASCII8: 7000h y 7800h
	ld b,08h
	dec a
	jr z,.par
	ld hl,9000h			; Konami SCC: 9000h y B000h
	ld b,20h
	dec a
	jr z,.par
	ld hl,8000h			; Konami: 8000h y A000h
.par:
	ld a,c
	add a,a
	ld (hl),a
	inc a
	ld c,0
	add hl,bc
	ld (hl),a
	ret

; A = slot primario (bits 0-1), D = pagina (1 o 2) -> A = identificador para ENASLT
SLOT_ID:
	and 3
	ld c,a
	ld b,0
	ld hl,EXPTBL
	add hl,bc
	ld a,c
	bit 7,(hl)
	ret z				; slot sin expandir
	ld hl,SLTTBL
	add hl,bc
	ld a,(hl)			; copia del registro de subslot de ese slot
	ld b,d
.gira:
	rrca
	rrca
	djnz .gira
	and 3				; subslot de la pagina
	rlca
	rlca
	or c
	or 80h
	ret
	IFDEF SPRITES
; P0B_RAM / P0B_ROM (como P0_RAM / P0_ROM de sprites.asm): RAM del slot de la pagina 3 en la pagina 0, y vuelta
P0B_RAM:
	in a,(0A8h)
	ld (P0B_A8),a
	ld l,a
	rlca
	rlca
	and 3
	ld h,a
	ld a,l
	and 0FCh
	or h
	out (0A8h),a
	ld a,h
	add a,LOW EXPTBL
	ld l,a
	ld h,HIGH EXPTBL
	ld a,(hl)
	and 80h
	ld (P0B_EX),a
	ret z
	ld a,(0FFFFh)
	cpl
	ld (P0B_FF),a
	ld l,a
	rlca
	rlca
	and 3
	ld h,a
	ld a,l
	and 0FCh
	or h
	ld (0FFFFh),a
	ret
P0B_ROM:
	ld a,(P0B_EX)
	or a
	jr z,.p
	ld a,(P0B_FF)
	ld (0FFFFh),a
.p:
	ld a,(P0B_A8)
	out (0A8h),a
	ret
P0B_A8:		db 0
P0B_FF:		db 0
P0B_EX:		db 0
	ENDIF
SLOT_ROM:	db 0
SLOT_RAM:	db 0
MAPA:		db 0			; 0 ASCII16, 1 ASCII8, 2 Konami SCC, 3 Konami
COPIA_FIN:
	dephase
	ASSERT $ <= C000_ROM

	ds C000_ROM-$, 0
	incbin ENC_C000
ZONA_ROM:
	IFDEF SPRITES
	incbin ENC_ZONA
ZONA2_ROM:
	incbin ENC_ZONA2
ZONA3_ROM:
	incbin ENC_ZONA3
ZONA4_ROM:
	incbin ENC_ZONA4
ZONA5_ROM:
	incbin ENC_ZONA5
ZONA6_ROM:
	incbin ENC_ZONA6
	ASSERT $ <= 6000h
	ENDIF
	; relleno para la deteccion de openMSX (no se ejecuta): solo direcciones estandar
	ds 16, 0
	DUP 8
	db 32h,00h,70h
	EDUP
	DUP 6
	db 32h,00h,60h
	EDUP
	ds 8000h-$, 0
	; banco 1
	disp 4000h
	incbin ENC_B1
	ds 8000h-$, 0FFh
	ent
	; banco 2
	disp 4000h
	incbin ENC_B2
	ds 8000h-$, 0FFh
	ent
	; banco 3
	disp 4000h
	incbin ENC_VRAM
	IFDEF SPRITES
H3_ROM:
	incbin "enc_spr_h3.bin"
	ENDIF
	ds 8000h-$, 0FFh
	ent
