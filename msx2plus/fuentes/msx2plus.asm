; Humphrey MSX2+ - prototipo 1 (codigo propio, 28-11-2026, araubi con Claude).
; Humphrey: Zigurat Software / Made in Spain, 1988. Programa y graficos: J. Granados.
; Graficos de color: los de la version MSX2 girada (pantallas, baldosas, marcador, enemigos), aqui SIN girar.
;
; Que hace: pantallas de carga, creditos y menu (barra para pasar) y la fase 1 en SCREEN 5 con scroll
; HORIZONTAL POR HARDWARE del V9958 (R#26/R#27, mascara R#25) de pixel en pixel; marcador fijo abajo
; (aviso de linea: R#26 = R#27 = 0 y sin mascara); Humphrey en sprites (3 capas) movido con los cursores;
; 5 enemigos pintados en el fondo con ordenes del VDP, en doble pagina. Barra: los 5 tipos siguientes.
;
; VRAM (SCREEN 5, 212 lineas, R#23 = 0 siempre):
;   paginas 0 y 1: juego (una se ve; en la otra se pintan los enemigos y se cambia en el retrazado).
;                  Lineas 12-179 decorado, 192-211 marcador.
;   pagina 2:      decorado limpio (lineas 12-179), para borrar enemigos.
;   pagina 3:      enemigos 0-143 (10 casillas de 24x24 por fila), baldosas 144-175 (32 por fila),
;                  sprites: patrones 1F000h, colores 1F800h, atributos 1FA00h.
; El decorado es un anillo de 256 px: la columna X del mundo esta en la X (mod 256) de la VRAM. Con la mascara
; se ven 248 px; la columna de 8 px que entra se pinta cuando la de su sitio queda entera bajo la mascara.
;
; ROM ASCII16 de 128 KB: banco 0 en 4000h (codigo, mapa), bancos 1-7 en 8000h (datos, VLOAD).

	include "datos.inc"
CHGMOD	equ 005Fh
ENASLT	equ 0024h
RSLREG	equ 0138h
EXPTBL	equ 0FCC1h
RG0SAV	equ 0F3DFh
RG1SAV	equ 0F3E0h
RG9SAV	equ 0FFE8h
RG25SA	equ 0FFFAh
H_KEYI	equ 0FD9Ah
H_TIMI	equ 0FD9Fh
NEWKEY	equ 0FBE5h
LINEA_M	equ 184				; aviso de linea: entre el decorado (hasta 179) y el marcador (192)
Y0	equ 12				; primera linea del decorado

	output "banco0.bin"
	org 4000h
	db "AB"
	dw INICIO
	dw 0,0,0
	ds 6,0
INICIO:
	di
	ld sp,0F380h
	ld a,0C9h			; ganchos a RET antes de nada (controladoras que se cuelgan de ellos)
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
	; la ROM tambien en la pagina 2 (8000h-BFFFh): mismo slot que la pagina 1
	call RSLREG
	rrca
	rrca
	and 3
	ld c,a
	ld b,0
	ld hl,EXPTBL
	add hl,bc
	ld a,(hl)
	and 80h
	or c
	ld c,a
	inc hl
	inc hl
	inc hl
	inc hl
	ld a,(hl)
	and 0Ch
	or c
	ld h,80h
	call ENASLT
	xor a
	ld (6000h),a			; ASCII16: banco 0 en 4000h
	inc a
	ld (7000h),a			; banco 1 en 8000h
	ld a,5
	call CHGMOD
	di
	xor a
	ld (CUADRO),a
	ld (EN_FRAME),a
	ld a,(RG9SAV)
	or 80h				; 212 lineas
	ld (RG9SAV),a
	ld c,9
	call REG
	ld a,(RG1SAV)
	or 2				; sprites de 16x16
	ld (RG1SAV),a
	ei
	; --- pantallas iniciales
	ld ix,D_CARGA
	call MOSTRAR
	ld de,300			; 5 s o la barra
	call TECLA
	ld ix,D_CRED
	call MOSTRAR
	ld de,0
	call TECLA
	ld ix,D_MENU
	call MOSTRAR
	ld de,0
	call TECLA
	jp JUEGO

D_CARGA: db P_CARGA_B : dw P_CARGA_A, P_CARGA_H*128 : db P_CARGA_Y
D_CRED:	db P_CRED_B : dw P_CRED_A, P_CRED_H*128 : db P_CRED_Y
D_MENU:	db P_MENU_B : dw P_MENU_A, P_MENU_H*128 : db P_MENU_Y

; MOSTRAR: pantalla de IX = (banco, direccion: 32 bytes de paleta y la imagen; bytes; primera linea)
MOSTRAR:
	call APAGA
	xor a
	ld c,25
	call REG			; sin mascara ni scroll
	ld (RG25SA),a
	ld c,26
	call REG
	ld c,27
	call REG
	ld c,23
	call REG
	ld c,7
	call REG			; borde = color 0 (el mas oscuro de cada pantalla)
	ld a,1Fh
	ld c,2
	call REG			; pagina 0
	ld a,2Ah
	ld c,8
	call REG			; color 0 solido (TP), sin sprites
	ld hl,0
	ld de,256
	xor a
	call RELLENA			; pagina 0 a color 0
	call ESPERA_CE
	ld a,(ix+5)			; linea -> direccion
	ld h,a
	ld l,0
	srl h
	rr l				; HL = linea * 128
	ld b,0
	call SETW
	ld a,(ix+0)
	ld l,(ix+1)
	ld h,(ix+2)
	call BANCO
	push hl
	ld b,32
.sk:	call GETB			; salta la paleta
	djnz .sk
	ld c,(ix+3)
	ld b,(ix+4)
	call VLOAD
	pop hl
	ld a,(ix+0)
	call BANCO
	call PALETA
	jp ENCIENDE

; TECLA: espera a que se suelte la barra y a que se pulse; DE = cuadros como mucho (0 = sin limite)
TECLA:
.s:	ei
	halt
	ld a,(NEWKEY+8)
	rra
	jr nc,.s
.p:	ei
	halt
	dec de
	ld a,d
	or e
	ret z
	ld a,(NEWKEY+8)
	rra
	jr c,.p
	ret

APAGA:
	ld a,(RG1SAV)
	and 0BFh
	ld c,1
	jp REG
ENCIENDE:
	ld a,(RG1SAV)
	or 40h
	ld c,1
	jp REG

; ---------------------------------------------------------------------------------------------------------
; JUEGO (prototipo): la fase 1 con scroll horizontal
JUEGO:
	call APAGA
	di
	xor a
	ld c,23
	call REG
	ld c,26
	call REG
	ld c,27
	call REG
	ld a,1
	ld c,7
	call REG			; borde negro (color 1 del juego)
	ld a,08h
	ld c,8
	call REG
	ld a,0F7h
	ld c,5
	call REG			; atributos de sprites en 1FA00h (colores en 1F800h)
	ld a,3
	ld c,11
	call REG
	ld a,3Eh
	ld c,6
	call REG			; patrones de sprites en 1F000h
	ei
	; las cuatro paginas a negro (color 1)
	ld hl,0
	ld de,1023
	ld a,11h
	call RELLENA
	call ESPERA_CE
	; pagina 3: enemigos (lineas 0-143) y baldosas (144-175), seguidos
	ld b,6				; 18000h
	ld hl,0
	call SETW
	ld a,ENEM_B
	ld hl,ENEM_A
	ld bc,ENEM_L
	call VLOADB
	ld a,TILES_B
	ld hl,TILES_A
	ld bc,TILES_L
	call VLOADB
	ld b,7				; 1F000h: patrones de sprites
	ld hl,3000h
	call SETW
	ld a,SPRP_B
	ld hl,SPRP_A
	ld bc,SPRP_L
	call VLOADB
	ld b,7				; 1F800h: colores
	ld hl,3800h
	call SETW
	ld a,SPRC_B
	ld hl,SPRC_A
	ld bc,SPRC_L
	call VLOADB
	; marcador en las paginas 0 y 1 (lineas 192-211)
	ld b,1				; 06000h = pagina 0, linea 192
	ld hl,2000h
	call SETW
	ld a,MARC_B
	ld hl,MARC_A
	ld bc,MARC_L
	call VLOADB
	ld b,3				; 0E000h = pagina 1, linea 192
	ld hl,2000h
	call SETW
	ld a,MARC_B
	ld hl,MARC_A
	ld bc,MARC_L
	call VLOADB
	ld a,PALJ_B
	ld hl,PALJ_A
	call BANCO
	call PALETA
	; variables
	ld hl,0
	ld (S),hl
	ld (S2),hl
	ld hl,120
	ld (HUMX),hl
	ld (HXP),hl
	ld a,Y0+72
	ld (HUMY),a
	ld (HYP),a
	xor a
	ld (PAGV),a
	ld (VISTA),a
	ld (EN_T),a
	ld (EN_F),a
	ld (EN_SET),a
	ld (EN_K),a
	ld hl,OLD0
	ld b,30
.o:	ld (hl),a
	inc hl
	djnz .o
	ld hl,EN_INI
	ld de,EN_Y
	ld bc,10
	ldir
	; decorado inicial: columnas 0-31 en la pagina 2 y de alli a las 0 y 1
	ld hl,VCOL
	ld b,32
	ld a,0FFh
.v:	ld (hl),a
	inc hl
	djnz .v
	xor a
.c:	push af
	call DIBCOL
	pop af
	inc a
	cp 32
	jr nz,.c
	; interrupciones: linea (marcador) y cuadro
	di
	ld a,0C3h
	ld (H_KEYI),a
	ld hl,INT_LINEA
	ld (H_KEYI+1),hl
	ld (H_TIMI),a
	ld hl,INT_CUADRO
	ld (H_TIMI+1),hl
	ld a,LINEA_M
	ld c,19
	call REG
	ld a,(RG0SAV)
	or 10h				; aviso de linea
	ld (RG0SAV),a
	ld c,0
	call REG
	ld a,2
	ld (RG25SA),a
	ei
	halt
	call ENCIENDE

BUCLE:
	call ENEMIGOS
.e:	call HOOK			; hasta que el retrazado haya cambiado de pagina
	ld a,(VISTA)
	ld hl,PAGV
	cp (hl)
	jr nz,.e
	jp BUCLE

; HOOK: una vez por cuadro (se llama desde todas las esperas): teclas, Humphrey, camara y columnas nuevas
HOOK:
	ld a,(CUADRO)
	or a
	ret z
	ld a,(EN_FRAME)
	or a
	ret nz
	inc a
	ld (EN_FRAME),a
	xor a
	ld (CUADRO),a
	call MUEVE
	call COLUMNAS
	di				; se publica todo junto: lo usa INT_CUADRO en el proximo retrazado
	ld hl,(S2)
	ld (S),hl
	ld hl,(HUMX)
	ld (HXP),hl
	ld a,(HUMY)
	ld (HYP),a
	ei
	xor a
	ld (EN_FRAME),a
	ret

; MUEVE: cursores = Humphrey 1 px por cuadro; la camara lo sigue (zona muerta 100-132 en pantalla)
MUEVE:
	ld a,(NEWKEY+8)			; fila 8: 7 derecha, 6 abajo, 5 arriba, 4 izquierda, 0 barra (0 = pulsada)
	ld c,a
	ld hl,(HUMX)
	bit 4,c
	jr nz,.nl
	ld a,h
	or a
	jr nz,.l1
	ld a,l
	cp 9
	jr c,.nl
.l1:	dec hl
.nl:	bit 7,c
	jr nz,.nr
	ld de,WORLD_W-24
	push hl
	or a
	sbc hl,de
	pop hl
	jr nc,.nr
	inc hl
.nr:	ld (HUMX),hl
	ld a,(HUMY)
	bit 5,c
	jr nz,.nu
	cp Y0+1
	jr c,.nu
	dec a
.nu:	bit 6,c
	jr nz,.nd
	cp 179-24+1-1
	jr nc,.nd
	inc a
.nd:	ld (HUMY),a
	ld hl,(HUMX)
	ld de,(S)
	or a
	sbc hl,de
	ld a,l				; X en pantalla
	cp 100
	jr nc,.c1
	ld hl,(HUMX)
	ld de,100
	or a
	sbc hl,de
	jr nc,.pon
	ld hl,0
	jr .pon
.c1:	cp 133
	jr c,.igual
	ld hl,(HUMX)
	ld de,132
	or a
	sbc hl,de
	ld de,WORLD_W-256+1
	push hl
	or a
	sbc hl,de
	pop hl
	jr c,.pon
	ld hl,WORLD_W-256
	jr .pon
.igual:	ld hl,(S)
.pon:	ld (S2),hl
	ret

; COLUMNAS: que esten cargadas la primera y la ultima columna que se veran con S2
COLUMNAS:
	ld hl,(S2)
	ld de,8
	add hl,de
	call ASEGURA
	ld hl,(S2)
	ld de,255
	add hl,de
ASEGURA:				; HL = X del mundo: su columna, si no esta, se pinta
	srl h
	rr l
	srl h
	rr l
	srl h
	rr l
	ld a,l
	ld c,a
	and 31
	ld e,a
	ld d,0
	ld hl,VCOL
	add hl,de
	ld a,(hl)
	cp c
	ret z
	ld a,c
	; cae en DIBCOL
; DIBCOL: columna A del mundo (21 baldosas) en la pagina 2 y copiada a las 0 y 1
DIBCOL:
	ld (KCOL),a
	and 31
	add a,a
	add a,a
	add a,a
	ld (CBF+4),a			; DX
	xor a
	ld (CBF+5),a
	ld (CBF+12),a
	ld (CBF+13),a
	ld (CBF+1),a
	ld hl,8
	ld (CBF+8),hl
	ld (CBF+10),hl
	ld a,0D0h			; HMMM
	ld (CBF+14),a
	ld a,(KCOL)
	ld l,a
	ld h,0
	ld e,l
	ld d,h
	add hl,hl
	add hl,hl
	ld b,h
	ld c,l
	add hl,hl
	add hl,hl
	add hl,bc
	add hl,de			; x 21
	ld de,MAPA
	add hl,de
	ld (MPTR),hl
	ld a,Y0
	ld (DYL),a
	ld b,21
.t:	push bc
	ld hl,(MPTR)
	ld a,(hl)
	inc hl
	ld (MPTR),hl
	ld c,a
	and 31
	add a,a
	add a,a
	add a,a
	ld (CBF+0),a			; SX = (t AND 31) * 8
	ld a,c
	rrca
	rrca
	and 38h
	add a,144
	ld (CBF+2),a			; SY = 144 + (t / 32) * 8, pagina 3
	ld a,3
	ld (CBF+3),a
	ld a,(DYL)
	ld (CBF+6),a
	add a,8
	ld (DYL),a
	ld a,2
	ld (CBF+7),a			; DY en la pagina 2
	ld hl,CBF
	call ORDEN
	pop bc
	djnz .t
	ld a,(CBF+4)
	ld (CBF+0),a
	ld a,Y0
	ld (CBF+2),a
	ld (CBF+6),a
	ld a,2
	ld (CBF+3),a
	ld hl,168
	ld (CBF+10),hl
	xor a
	ld (CBF+7),a
	ld hl,CBF
	call ORDEN
	ld a,1
	ld (CBF+7),a
	ld hl,CBF
	call ORDEN
	ld a,(KCOL)
	ld c,a
	and 31
	ld e,a
	ld d,0
	ld hl,VCOL
	add hl,de
	ld (hl),c
	ret

; INT_CUADRO (H.TIMI, retrazado): scroll, pagina, mascara y sprites de Humphrey (X en pantalla = HX - S)
INT_CUADRO:
	ld a,2
	ld c,25
	call REG			; MSK: tapa los 8 px de la izquierda
	ld a,(S)
	ld e,a
	and 7
	jr z,.cero
	ld d,a
	ld a,8
	sub d
	ld d,a				; R#27 = 8 - p
	ld a,e
	add a,8				; R#26 = columna + 1
	jr .pon
.cero:	ld d,0
	ld a,e
.pon:	rrca
	rrca
	rrca
	and 31
	ld c,26
	call REG
	ld a,d
	ld c,27
	call REG
	ld a,(PAGV)
	ld (VISTA),a
	or a
	ld a,1Fh
	jr z,.p0
	ld a,3Fh
.p0:	ld c,2
	call REG
	ld a,08h
	ld c,8
	call REG			; sprites, color 0 transparente
	ld a,7
	out (99h),a
	ld a,80h+14
	out (99h),a
	xor a
	out (99h),a
	ld a,7Ah
	out (99h),a			; 1FA00h
	ld hl,(HXP)
	ld de,(S)
	or a
	sbc hl,de
	ld e,l
	ld a,(HYP)
	dec a
	ld d,a
	ld hl,SPR_T
	ld b,12
.s:	ld a,(hl)
	add a,d
	out (98h),a
	inc hl
	ld a,(hl)
	add a,e
	out (98h),a
	inc hl
	ld a,(hl)
	out (98h),a
	inc hl
	xor a
	out (98h),a
	djnz .s
	ld a,216
	out (98h),a
	ld a,1
	ld (CUADRO),a
	ret
SPR_T:	; (dY, dX, patron): por cuarto, dibujo y su CC; luego los cuatro del contorno
	db 0,0,0, 0,0,4, 16,0,8, 16,0,12, 0,16,16, 0,16,20, 16,16,24, 16,16,28
	db 0,0,32, 16,0,36, 0,16,40, 16,16,44

; INT_LINEA (H.KEYI): al llegar a la linea 184, el marcador: sin scroll, sin mascara, sin sprites, color 0 solido
INT_LINEA:
	ld a,1
	out (99h),a
	ld a,8Fh
	out (99h),a
	in a,(99h)			; S#1
	rra
	ld a,0
	out (99h),a
	ld a,8Fh
	out (99h),a
	ret nc
	xor a
	out (99h),a
	ld a,80h+26
	out (99h),a
	xor a
	out (99h),a
	ld a,80h+27
	out (99h),a
	xor a
	out (99h),a
	ld a,80h+25
	out (99h),a
	ld a,2Ah
	out (99h),a
	ld a,80h+8
	out (99h),a
	ret

; ---------------------------------------------------------------------------------------------------------
; ENEMIGOS: 5 figuras de 24x24 pintadas en el fondo, en la pagina que no se ve. Se borran las de hace dos vueltas
; (HMMM desde la pagina 2) y se pintan las nuevas (LMMM con TIMP desde la pagina 3), recortadas a la ventana
; del mundo que se vera (WL-WR) para que nada de lo pintado dé la vuelta al anillo y asome por el otro lado.
ENEMIGOS:
	ld a,(PAGV)
	xor 1
	ld (PAGH),a
	ld hl,(S)
	ld (S0),hl
	ld de,6
	add hl,de
	ex de,hl			; DE = S0 + 6
	ld hl,(S0)
	ld bc,8
	add hl,bc
	ld a,l
	and 0F8h
	ld l,a				; HL = primera columna entera que se ve
	or a
	sbc hl,de
	add hl,de
	jr nc,.m1
	ex de,hl
.m1:	ld (WL),hl
	ld hl,(S0)
	ld de,258
	add hl,de
	ex de,hl			; DE = S0 + 258
	ld hl,(S0)
	ld bc,255
	add hl,bc
	ld a,l
	and 0F8h
	ld l,a
	ld bc,8
	add hl,bc			; HL = fin de la ultima columna cargada
	or a
	sbc hl,de
	add hl,de
	jr c,.m2
	ex de,hl
.m2:	ld (WR),hl
	ld hl,OLD0
	ld a,(PAGH)
	or a
	jr z,.p
	ld hl,OLD1
.p:	ld (OLDP),hl
	push hl
	pop ix
	ld b,5
.borra:	push bc
	ld a,(ix+0)
	or a
	jr z,.nb
	ld c,(ix+1)
	ld a,(ix+2)
	call BORRA
.nb:	inc ix
	inc ix
	inc ix
	pop bc
	djnz .borra
	; mover (arriba y abajo, 2 px por vuelta)
	ld ix,EN_Y
	ld b,5
.m:	ld a,(ix+0)
	add a,(ix+5)
	ld (ix+0),a
	cp 2
	jr c,.gira
	cp 143
	jr c,.sigue
.gira:	ld a,(ix+5)
	neg
	ld (ix+5),a
.sigue:	inc ix
	djnz .m
	; pintar
	ld ix,(OLDP)
	ld e,0
.pinta:	push de
	ld (ix+0),0
	call PINTA1
	pop de
	inc ix
	inc ix
	inc ix
	inc e
	ld a,e
	cp 5
	jr nz,.pinta
	call EN_TECLA
	call ESPERA_CE
	ld a,(PAGH)
	ld (PAGV),a			; INT_CUADRO la ensena en el proximo retrazado
	ret

; BORRA: repone el decorado del hueco de 24x24 en X (VRAM) = C, linea A, de la pagina PAGH
BORRA:
	ld (CBE+2),a
	ld (CBE+6),a
	ld a,2
	ld (CBE+3),a
	ld a,(PAGH)
	ld (CBE+7),a
	ld a,c
	ld (CBE+0),a
	ld (CBE+4),a
	ld a,24
	ld (CBE+8),a
	ld (CBE+10),a
	ld a,0D0h
	ld (CBE+14),a
	ld a,1				; el origen tambien es el anillo
	jp RECTW

; PINTA1: la figura E (0-4); IX = su entrada de la lista de borrado de esta pagina
PINTA1:
	ld a,e
	ld (EIDX),a
	ld d,0
	ld hl,EN_X
	add hl,de
	add hl,de
	ld c,(hl)
	inc hl
	ld b,(hl)			; BC = X del mundo
	ld hl,(WL)
	or a
	sbc hl,bc
	jr nc,.wl			; WL >= X: se empieza en WL
	ld h,b
	ld l,c
	jr .a
.wl:	ld hl,(WL)
.a:	ld (EA),hl			; a = max(X, WL)
	ld hl,24
	add hl,bc
	ex de,hl			; DE = X + 24
	ld hl,(WR)
	or a
	sbc hl,de
	jr c,.wr			; WR < X + 24: se acaba en WR
	ex de,hl
	jr .b
.wr:	ld hl,(WR)
.b:	ld de,(EA)			; HL = b = min(X + 24, WR)
	or a
	sbc hl,de
	ret c
	ret z				; nada que ver
	ld a,l
	ld (CBE+8),a			; NX = b - a
	ld a,e
	sub c
	ld (EOFF),a			; columna de la figura donde se empieza
	ld a,e
	ld (CBE+4),a			; DX = a mod 256
	ld a,c
	ld (ix+1),a			; borrado: X entera (par) de la figura
	ld a,(EIDX)
	; Y de la figura
	ld hl,EN_Y
	ld e,a
	ld d,0
	add hl,de
	ld a,(hl)
	add a,Y0
	ld (ix+2),a
	ld (CBE+6),a
	ld a,(PAGH)
	ld (CBE+7),a
	ld (ix+0),1
	; casilla = 2 * ((EN_SET + n) mod 30) + EN_F
	ld a,(EN_SET)
	add a,e
	cp 30
	jr c,.t
	sub 30
.t:	add a,a
	ld hl,EN_F
	add a,(hl)
	add a,a
	ld e,a
	ld d,0
	ld hl,CELDAS
	add hl,de
	ld a,(EOFF)
	add a,(hl)
	ld (CBE+0),a			; SX
	inc hl
	ld a,(hl)
	ld (CBE+2),a			; SY
	ld a,3
	ld (CBE+3),a
	ld a,24
	ld (CBE+10),a
	ld a,98h			; LMMM con TIMP (el 0 no se copia)
	ld (CBE+14),a
	xor a
; RECTW: lanza la orden de CBE partiendola si cruza la X 255 -> 0 del anillo. A = 1 si el origen tambien es el
; anillo (borrado: el resto sale de SX = 0) o 0 (figura: el resto sale de SX + lo ya hecho)
RECTW:
	ld (RING),a
	xor a
	ld (CBE+1),a
	ld (CBE+5),a
	ld (CBE+9),a
	ld (CBE+11),a
	ld (CBE+12),a
	ld (CBE+13),a
	ld a,(CBE+4)
	ld c,a
	ld a,(CBE+8)
	add a,c
	jr c,.parte
	jr z,.parte			; (DX + NX = 256 exacto: tambien vale entera, pero asi es mas simple)
.una:	ld hl,CBE
	jp ORDEN
.parte:	or a
	jr z,.una			; DX + NX = 256: cabe justo
	ld b,a				; lo que sobra por la derecha
	ld a,(CBE+8)
	sub b
	ld (CBE+8),a			; NX = 256 - DX
	push af
	push bc
	ld hl,CBE
	call ORDEN
	pop bc
	pop af				; A = lo hecho
	ld c,a
	ld a,(RING)
	or a
	ld a,0
	jr nz,.sx
	ld a,(CBE+0)
	add a,c
.sx:	ld (CBE+0),a
	xor a
	ld (CBE+4),a
	ld a,b
	ld (CBE+8),a
	ld hl,CBE
	jp ORDEN

; EN_TECLA: cuadro de la figura cada 8 vueltas; con la barra, los 5 tipos siguientes
EN_TECLA:
	ld hl,EN_T
	inc (hl)
	ld a,(hl)
	rrca
	rrca
	rrca
	and 1
	ld (EN_F),a
	ld a,(NEWKEY+8)
	cpl
	and 1
	ld hl,EN_K
	ld b,(hl)
	ld (hl),a
	ret z
	dec b
	ret z
	ld a,(EN_SET)
	add a,5
	cp 30
	jr c,.s
	xor a
.s:	ld (EN_SET),a
	ret
EN_INI:	db 20,60,100,40,120, 2,-2,2,-2,2
EN_X:	dw 64,208,352,496,640
CELDAS:	CELDAS_DATOS

; ---------------------------------------------------------------------------------------------------------
; VDP
REG:					; registro C = A (conserva A)
	out (99h),a
	push af
	ld a,c
	or 80h
	out (99h),a
	pop af
	ret
; SETW: escribir en la VRAM desde B * 4000h + HL (HL < 4000h)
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
; ORDEN: espera a que acabe la orden anterior y lanza los 15 registros (32-46) de HL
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
; ESPERA_CE: hasta que el VDP acabe la orden; mientras, atiende el cuadro (HOOK)
ESPERA_CE:
	call HOOK
	di
	ld a,2
	out (99h),a
	ld a,8Fh
	out (99h),a
	in a,(99h)			; S#2: bit 0 = orden en marcha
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
; RELLENA: HMMV con el byte A desde la linea HL (con su pagina: 256 por pagina), DE lineas
RELLENA:
	ld (CBF+12),a
	ld (CBF+6),hl
	ld (CBF+10),de
	ld hl,0
	ld (CBF+4),hl
	ld (CBF+13),hl
	ld hl,256
	ld (CBF+8),hl
	ld a,0C0h
	ld (CBF+14),a
	ld hl,CBF
	jp ORDEN
; BANCO: banco A de 16 KB en 8000h
BANCO:
	ld (BANK),a
	ld (7000h),a
	ret
; GETB: A = (HL), HL + 1, pasando al banco siguiente al llegar a C000h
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
; VLOAD: BC bytes desde HL (banco ya puesto) al puerto 98h. VLOADB: con el banco A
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
PALETA:					; 32 bytes desde HL (banco ya puesto)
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
MAPA:	incbin "mapa.bin"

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

; RAM
	org 0E000h
S:	dw 0				; X del mundo del borde izquierdo de la pantalla (lo que usa INT_CUADRO)
S2:	dw 0				; la siguiente
S0:	dw 0				; la de la vuelta de enemigos
HUMX:	dw 0
HUMY:	db 0
HXP:	dw 0				; las publicadas para INT_CUADRO
HYP:	db 0
CUADRO:	db 0
EN_FRAME: db 0
PAGV:	db 0
PAGH:	db 0
VISTA:	db 0
BANK:	db 0
KCOL:	db 0
DYL:	db 0
MPTR:	dw 0
WL:	dw 0
WR:	dw 0
EA:	dw 0
EOFF:	db 0
EIDX:	db 0
RING:	db 0
OLDP:	dw 0
EN_T:	db 0
EN_F:	db 0
EN_SET:	db 0
EN_K:	db 0
EN_Y:	ds 10
CBF:	ds 15
CBE:	ds 15
VCOL:	ds 32
OLD0:	ds 15
OLD1:	ds 15
