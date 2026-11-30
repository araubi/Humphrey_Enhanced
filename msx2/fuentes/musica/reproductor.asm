; Reproductor de ChipForge (VC-Anvil; uso autorizado por su autor) para los 10 rags de Humphrey, en el segmento 4
; de la RAM (mapper), visto en la pagina 1 (4000h-7FFFh) solo mientras suena (MUS_FRAME, MUS_INIT, MUS_STOP en
; juego.asm). El bloque de los rags va en el segmento 5, visto en la pagina 2 (8000h).
	device zxspectrum48
	INCLUDE "cfconfig.inc"
	org 4000h
	INCLUDE "cfplay.asm"
	DISPLAY "codigo hasta ",/H,$
	ASSERT $ <= CF_RAM
	org CF_RAM
	INCLUDE "cfram.asm"
	DISPLAY "RAM hasta ",/H,$
	ASSERT $ <= 7E00h
	savebin "reproductor.bin",4000h,$-4000h
