; musica.asm: los 10 rags de Humphrey (ChipForge, PSG) para Humphrey MSX2+ (28-11-2026, araubi con Claude).
; Musica y reproductor ChipForge (VC-Anvil; uso autorizado por su autor solo en los juegos de araubi).
; La imagen (codigo del reproductor + su RAM) va al segmento 3 de la RAM (el de la pagina 0, que la ROM no usa)
; y la ISR (MISR, motor.asm) lo pone en la pagina 2 cada cuadro, con el banco RAGS de la ROM en la pagina 1.
	device zxspectrum48
	include "musica/cfconfig.inc"
	include "musica_sim.inc"		; SFX_T, MUS_REQ (variables del motor, pagina 3)
	org 8000h
; MUS_TICK: una vez por cuadro (con DI). MUS_REQ = subcancion + 1: empezarla; si no, un cuadro de musica.
MUS_TICK:
	call LINEA5			; (p22: si la ISR va tarde, la linea del marcador se atiende aqui)
	ld a,(MUS_REQ)
	or a
	jr z,.f
	dec a
	ld b,a
	xor a
	ld (MUS_REQ),a
	ld (MUS_ON),a			; (A = 0: cf_init acaba con EI; que otra interrupcion no entre aqui)
	ld a,b
	ld hl,4000h
	call cf_init
	di
	ld a,1
	ld (MUS_ON),a
	ret
.f:	ld hl,SFX_T			; cuadros que el PSG es de los efectos del juego
	ld a,(hl)
	or a
	jr z,.c
	dec (hl)
.c:	jp cf_frame
; MI_ROUTE (CF_ROUTES): la imagen del PSG del reproductor a los registros. Tonos y volumenes de A y B siempre;
; si un efecto del juego usa el canal C (SFX_T > 0), no se tocan C, el ruido ni la envolvente, y del mezclador solo
; los bits de A y B. Los volumenes van VOLMAS pasos mas altos (p22: Ruben, la musica sonaba baja en el juego)
VOLMAS	equ 2
MI_ROUTE:
	call LINEA5
	ld hl,psg_img
	ld c,0A1h
	xor a
.t:	out (0A0h),a
	outi
	inc a
	cp 4
	jr nz,.t
	ld a,(SFX_T)
	or a
	jr nz,.sfx
	ld a,4				; sin efecto: R4-R10 como el reproductor
.r:	out (0A0h),a
	outi
	inc a
	cp 8
	jr nz,.r
	call VOL
	call VOL
	jp VOL
.sfx:	ld a,7
	out (0A0h),a
	in a,(0A2h)
	and 0E4h			; del PSG: los bits de C y los de E/S
	ld b,a
	ld a,(psg_img+7)
	and 1Bh				; del reproductor: los de A y B
	or b
	out (0A1h),a
	ld hl,psg_img+8
	ld a,8
	call VOL
	jp VOL
; VOL: registro A = volumen (HL) + VOLMAS (hasta 15; 0 y los de envolvente, igual); A + 1, HL + 1
VOL:	out (0A0h),a
	push af
	ld a,(hl)
	inc hl
	bit 4,a
	jr nz,.o
	or a
	jr z,.o
	add a,VOLMAS
	cp 16
	jr c,.o
	ld a,15
.o:	out (0A1h),a
	pop af
	inc a
	ret
	include "musica/cfplay.asm"
FIN_COD:
	ASSERT FIN_COD <= CF_RAM
	org CF_RAM
	include "musica/cfram.asm"
FIN_RAM:
	ASSERT FIN_RAM <= 0BE00h		; (hasta BFFFh, la pila de MISR)
	savebin "musica.bin",8000h,4000h
