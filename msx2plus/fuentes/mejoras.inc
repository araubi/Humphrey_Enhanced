; Mejoras de la version MSX1 (fuentes/turbo.asm y sprites.asm, araubi con Claude, noviembre de 2026),
; tal como se pasaron a la version girada (girado/juego/juego.asm): giro suavizado (ASISTE y su doble pasada)
; y dificultad «ten piedad» (sin moscas hasta la fase 10, 8 vidas, un enemigo menos en las fases 1-5).
; ASISTE: giros sin tener que ir al pixel exacto. Si el movimiento esta bloqueado solo porque Humphrey no esta
; alineado con la casilla (le sobran 4-20 px en el otro eje), se le acerca 4 px a la casilla que deje pasar en
; la direccion pedida, si esta a 16 px o menos (la mas cercana primero); en el aire dos veces, y tambien dos si
; se recoloca la X. Vecinos (copia 4x4 del mapa en D_6732): 5 = Humphrey, 1 arriba, 9 abajo, 4 izq., 6 der.
A_DER:
	call L_661D
	ret nz
	push hl
	ld hl,HUMPHREY+2
	ld bc,0A06h
	jr A_COMUN
A_IZQ:
	call L_65F9
	ret nz
	push hl
	ld hl,HUMPHREY+2
	ld bc,0804h
	jr A_COMUN
A_ABAJO:
	call L_6665
	ret nz
	push hl
	ld hl,HUMPHREY
	ld bc,0A09h
	jr A_COMUN
A_ARRIBA:
	call L_6641
	ret nz
	push hl
	ld hl,HUMPHREY
	ld bc,0201h
A_COMUN:
	ld a,(FASE_SALTO)		; (MSX2+ p32: en el aire, sobre la sombra: A_AIRE)
	or a
	jp nz,A_AIRE
	push hl
	call ASISTE
	pop hl
	bit 0,c
	call nz,ASISTE
	pop hl
	xor a
	ret
ASISTE:
	ld a,(hl)
	and 1Fh
	jr z,.no
	ld e,a
	cp 0Dh
	jr nc,.alto
	call .libre_c
	jr nz,.baja
	ld a,e
	cp 08h
	jr c,.no
	call .libre_b
	jr nz,.sube_
	jr .no
.alto:	call .libre_b
	jr nz,.sube_
	ld a,e
	cp 11h
	jr nc,.no
	call .libre_c
	jr nz,.baja
	jr .no
.baja:	ld a,(hl)
	sub 4
	ld (hl),a
	ld a,3
	jr .marca
.libre_c:
	ld a,c
	jr .libre
.libre_b:
	ld a,b
.libre:	push hl
	ld hl,D_6732
	add a,l
	ld l,a
	ld a,(hl)
	pop hl
	cp 0Bh
	ret
.sube_:	ld a,(hl)
	add a,4
	ld (hl),a
	and 1Fh
	cp 18h
	jr nz,.s2
	ld a,(hl)
	add a,8
	ld (hl),a
	jr nc,.s2
	inc hl
	inc (hl)
	jr .no
.s2:	ld a,2
.marca:	bit 0,c				; (v1.17b) si se ha movido la Y, el indicador vertical dice hacia donde
	jr nz,.no
	ld (D_66E8),a
.no:	xor a
	ret
; Dificultad (version MSX1 v1.22): FACIL = 1 «ten piedad» (se elige en el menu de la ROM con la D)
MOSCAS_G:
	ld a,(FACIL)
	or a
	jp z,MUEVE_MOSCAS
	ld a,(FASE)
	cp 24				; (MSX2+ p40, como la MSX1 v1.22: sin moscas hasta la fase 25)
	ret c
	jp MUEVE_MOSCAS
VIDAS_I:
	ld a,(FACIL)
	or a
	ld a,5
	jr z,.n
	ld a,8
.n:	ld (VIDAS),a
	ret
MOSCAS_INI:
	ld (VIDAS_INFINITAS),a
	ld hl,MOSCAS0
	ld de,MOSCAS
	ld bc,12
	ldir
	ret
MOSCAS0:	db 0C0h,00h,80h,22h,00h,26h,00h,06h,0A0h,22h,00h,26h	; como vienen en la imagen (5FA6h)
