; DESCARTADA por Ruben el 17-11-2026 (se queda el scroll a rachas). Se guarda como referencia.
; Humphrey: prueba de camara pegada al protagonista (codigo propio, 17-11-2026). Se incluye desde
; turbo.asm al ensamblar con -DCAMARA (solo la ROM con sprites: Humphrey_sprites_camara.rom).
;
; El original desplaza la pantalla a rachas: cuando Humphrey se acerca a un borde pide 12 pasos de 8 px
; (en nuestras versiones, 8 pasos con el doble de margen), y mientras tanto el sigue andando: el fondo
; salta y el personaje va fino. Aqui, como en The Rise y O Limoeiro (lecciones/LECCIONES_RISE_SCROLL.md),
; la camara lo sigue: en cuanto se sale de una franja de 3 columnas en el centro de la pantalla, un paso
; de scroll. Al andar en horizontal se queda casi quieto en pantalla y el fondo pasa por debajo.
; MIRA_C va en el sitio de MIRA_BORDES (657Dh-65B3h).
COL_IZQ		equ 13			; columna de casilla de Humphrey en pantalla: si baja de aqui, paso a la izq.
COL_DER		equ 15			; si pasa de aqui, paso a la derecha
	org 657Dh
MIRA_C:
	ld hl,(HUMPHREY+4)		; X de dibujo
	srl h
	rr l
	srl h
	rr l
	srl h
	rr l
	ld a,l
	sub 3				; columna de pantalla = X/8 - 3 - desplazamiento fino (como DIBUJA_FIGURA)
	ld e,a
	ld a,(DESPLAZAMIENTO)
	and 3
	neg
	add a,e
	cp COL_IZQ
	jr c,.izq
	cp COL_DER+1
	ret c
	ld hl,PASOS_DER
	jr .pon
.izq:
	ld hl,PASOS_IZQ
.pon:
	ld a,(hl)			; un paso cada vez (DESPLAZA lo hace en esta misma vuelta)
	or a
	ret nz
	inc (hl)
	ret
FIN_MIRA_C:
	ASSERT FIN_MIRA_C <= 65B4h
