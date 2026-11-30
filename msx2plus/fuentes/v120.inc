; Arreglos de jugabilidad de la version MSX1 v1.17d-v1.17i (fuentes/turbo.asm, araubi con Claude):
; baldosa movil (CINTA) y teletransporte instantaneo. Copiado tal cual (sin la parte de sprites de MSX1).
; v1.17d (22-11-2026): baldosa movil (tipo 20h, la de las cuatro flechas; LISTA_ELECTRICOS2). El juego te da
; por subido en cuanto entras 4 px (L_68FB: x AND 1Fh >= 0Ch) y la baldosa arranca; luego te arrastra 8 px
; por vuelta, igual que ella, pero si estabas desplazado te quedas atras y al acabar la casilla caes por el
; hueco (grabacion de Ruben, fase 4). Ahora, en el primer paso de la baldosa, Humphrey se pone en su casilla
; (x, xh e y de la baldosa, como HUMPHREY+0..2; v1.17f). Para hacer sitio, el arrastre de
; 6B20h-6BCDh se reescribe con un solo paso comun (PASO8) en vez de cuatro copias.
	org L_6B06
	call ARMA			; (MSX2+ p23: apunta la loseta que lleva a Humphrey; A = (ix+3), Z si parada)
	nop
	jr nz,.mueve
	ld a,(D_6BFA)			; parada: arranca en la direccion en que andaba Humphrey (si esta
	inc a				; bloqueada, ELECTRICOS la vuelve a parar en la vuelta siguiente)
	ld (ix+3),a
	ld (D_6BF9),a
	ld ix,HUMPHREY
	call PINTA_BALDOSAS
	jp L_6985
.mueve:
	and 1				; v1.17g: en el PRIMER paso de cada casilla Humphrey se pone en la
	add a,(ix+4)			; casilla de la baldosa y CINTA lo lleva con ella. El primer paso es
	cp 2				; la fase 1 hacia la derecha y abajo (direcciones 1 y 3: fases 1, 2,
	jr nz,CINTA			; 0) y la fase 2 hacia la izquierda y arriba (2 y 4: fases 2, 1, 0).
	push ix				; (v1.17d lo hacia al arrancar y, bloqueada, no dejaba bajarse;
	pop hl				; v1.17f, en la fase 1: hacia la izquierda y arriba recolocaba en el
	ld de,HUMPHREY			; segundo paso y Humphrey se quedaba atras y caia.)
	ld bc,3
	ldir
; CINTA (era L_6B20): arrastra a Humphrey 8 px en la direccion D_6BF9 (1 der, 2 izq, 3 abajo, 4 arriba);
; en el borde de arriba (y < 08h) subiendo o en el de abajo (y >= B1h) bajando, se queda en el borde.
CINTA:
	ld ix,HUMPHREY
	ld a,(D_6BF9)
	ld c,a
	ld a,(ix+2)
	ld b,0
	cp 08h
	ld e,4
	jr c,.borde
	ld b,0C0h
	cp 0B1h
	ld e,3
	jr c,.normal
.borde:
	ld a,c
	cp e
	jr nz,.normal
	ld (ix+2),b
	jp L_6985
.normal:
	ld a,c
	dec a
	ld (D_6BFA),a
	inc a
; CINTA_DIR (era L_6B39; tambien de 6EFFh y 6F0Bh): A = direccion, IX = Humphrey.
CINTA_DIR:
	ld c,a
	ld de,8
	rra
	jr c,.suma			; 1 y 3: suma
	ld de,-8
.suma:
	ld a,c
	cp 3
	jr nc,.y
	ld hl,(HUMPHREY)
	call PASO8
	ld (HUMPHREY),hl
	jr .fin
.y:
	ld hl,(HUMPHREY+2)		; (H no importa)
	call PASO8
	ld a,l
	ld (HUMPHREY+2),a
.fin:
	jp L_6985
; PASO8: HL = HL + DE (+-8), saltando la cuarta columna de cada casilla (x AND 1Fh = 18h).
PASO8:
	add hl,de
	ld a,l
	and 1Fh
	cp 18h
	ret c
	add hl,de
	ret
FIN_CINTA:
	ASSERT FIN_CINTA <= D_6BCE
; v1.17i (24-11-2026): teletransporte (casilla 26h, L_6A04). El original deja 96 pasos de scroll pendientes
; (PASOS_DER/IZQ += 60h) y la pantalla viaja 2 columnas por vuelta hasta el destino. Con el scroll por tabla
; de nombres un salto de 2 columnas no es un paso (SCROLL solo hace +1, -1 y -2) y cada vuelta rehacia la
; pantalla entera: 0,39 s por vuelta, 18,7 s de viaje a tirones (el original, ~9 s). Ahora el
; desplazamiento salta de una vez las 96 columnas (80h; tope 0-C8h como DESPLAZA_IZQ/DER) y la pantalla se
; rehace una sola vez: teletransporte instantaneo. En BUCLE (7B02h), la vuelta del salto se sigue saltando
; MUEVE_HUMPHREY y MIRA_BORDES como hacia el original durante el viaje (el decorado de esa vuelta aun es
; el de antes; si no, MIRA_BORDES pedia scroll con datos viejos y la pantalla se quedaba oscilando).
	org L_6A04			; ya no hay viaje: fuera los dos pasos de scroll por vuelta (con ellos, el
	jr 6A0Ah			; scroll de la camara sobre la casilla iba de 2 en 2 columnas: repintados)
	org 6A30h
	jr nc,.izq			; (HL = x - 0400h >= 0: a la izquierda)
	pop hl
	add hl,de			; x + 0400h
	scf				; CY: a la derecha
	db 3Eh				; (LD A,n: se come el POP BC)
.izq:
	pop bc
	ld (ix+0),l
	ld (ix+1),h
	ld hl,DESPLAZAMIENTO
	ld a,(hl)
	jr nc,.resta
	cp 49h
	jr c,.suma
	ld a,48h
.suma:
	add a,80h
	jr .pon
.resta:
	sub 80h
	jr nc,.pon
	xor a
.pon:
	and 0FCh			; ya cuadrado (lo hacia 7B0Bh al acabar el viaje)
	ld (hl),a
	ret
FIN_TELE:
	ASSERT FIN_TELE <= D_6A5B
	org 7B02h			; (A = D_6A5C <> 0: vuelta del teletransporte)
	xor a
	ld (D_6A5C),a
	jr L_7B2C			; (7B08h-7B12h quedan libres: 11 bytes)
FIN_TELE2:
	ASSERT FIN_TELE2 <= 7B13h
	org 6AE4h+1
	dw CINTA
	org 6EFFh+1
	dw CINTA_DIR
	org 6F0Bh+1
	dw CINTA_DIR
