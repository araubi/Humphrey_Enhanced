; Humphrey con sprites (prueba). Se incluye desde turbo.asm al ensamblar con -DSPRITES.
; Codigo propio, 5-11-2026. Solo para la ROM: el codigo va en 85FCh-87FFh, donde en la cinta esta el
; cargador "todo" (en juego no se usa; la pila no baja de 8830h).
;
; - Las figuras se siguen dibujando en el decorado, pero solo con la mascara: (fondo AND mascara),
;   o sea, la silueta negra (SPR_ANOTA quita el OR B de la plantilla para esa figura). Las sombras
;   (tramas 0Ah/0Bh y 26h-29h) se quedan como en el original. El blanco (el dibujo) va en sprites de 16x16, todos del mismo color.
; - Cada figura usa 4 sprites (2x2, 32x32 px; las figuras son de 24x24, y las dos de 40x40 se cortan).
;   Hay 8 grupos de 4 planos: el 0 (planos 0-3) es siempre Humphrey, que asi se ve siempre; los otros
;   7 se reparten entre el resto de figuras, empezando cada vuelta por una distinta (parpadeo
;   repartido cuando hay mas de 7 o mas de 4 sprites en una linea).
; - DIBUJA_FIGURA anota cada figura visible (SPR_ANOTA); despues de VUELCA_T se mandan los patrones
;   (solo si el grupo cambia de figura o de cuadro) y la tabla de atributos.

SPR_PAT		equ 3800h		; tabla de patrones de sprites (SCREEN 2)
SPR_ATR		equ 1B00h		; tabla de atributos
SPR_COLOR	equ 0Fh			; blanco
MAX_FIG		equ 10
REQ		equ KEYC+84		; F318h: 10 x 8 bytes: puntero, ancho, alto, X (2), Y, es Humphrey, libre
NREQ		equ REQ+MAX_FIG*8	; F368h
ROT		equ NREQ+1
; 8400h-84DBh: el bufer de figuras de DIBUJA_FIGURA se acorta hasta 83FFh (1 KB, 8 figuras); alli va
; codigo. Las variables de abajo van en el bufer de los menus (F424h-F623h; se inician en INVALIDA_S).
ULT_PTR		equ 0F424h		; 2 juegos x 8 grupos x 2: lo que tiene cargado cada grupo
JUEGO_PAT	equ ULT_PTR+32		; 0 u 8: juego de patrones que se esta preparando
ATR_P		equ JUEGO_PAT+1
ATR_BUF		equ 3F00h		; v1.21c: 128 bytes de atributos en la RAM de la pagina 0
G_PAT		equ ATR_P+2		; grupo de patrones de la figura actual		; donde estan los atributos esta vuelta (tras los buferes de figura)
SETWRT		equ 0053h
RDVRM		equ 004Ah
COLORES_V	equ 1D00h		; v1.14: tabla de colores de sprite en la VRAM libre (481 bytes; build.py)
LDIRVM_S	equ 005Ch
WRTVRM		equ 004Dh

; --------------------------------------------------------------------------- parches
	org 746Ch			; LD HL,(D_7379) -> anota la figura
	call SPR_ANOTA
	org 7B41h			; en BUCLE, tras el volcado van los sprites
	call PRE_ESPERA			; (v1.26: con el limitador delante)
	org 7BD8h			; PIERDE_VIDA volcaba por su cuenta (sin sprites): las peticiones de esa
	call VUELCA_SPR2		; vuelta se quedaban y salian sprites fantasma al empezar la vida (v1.5)
	org PREPARA_LISTA_VRAM
	call INVALIDA_S
	org 753Eh+1			; DIBUJA_FIGURA: bufer hasta 83FFh (antes 84DBh)
	dw 8400h
	; (v1.18: 7469h vuelve a llamar a L_7826; la clave de los sprites de Humphrey lleva hacia donde mira)

; --------------------------------------------------------------------------- codigo
; Sitios: 85FCh-86E9h (cargador), 7E60h-7EFFh (la lista de suelos electricos usa como mucho 16 bytes
; desde 7E50h) y E120h-E28Fh (ceros al final de la imagen: la version en disco y la ROM de Kabish no los
; llevan y el juego funciona). 8771h-87FFh queda libre: en MSX2 la interrupcion hace bajar la pila hasta ~87FEh.
	org 85FCh
INVALIDA_S:			; al rehacer la lista: sprites fuera y patrones por recargar
	push af
	push hl
	ld a,0D0h
	ld hl,SPR_ATR
	call WRTVRM
	call SAT_A			; v1.17e: y en pantalla la tabla A (la B se queda vieja)
	call NT_CERO			; v1.19: y la tabla de nombres de 1800h
	ld hl,ULT_PTR
	ld b,32
.b:	ld (hl),0FFh
	inc hl
	djnz .b
	xor a
	ld (NREQ),a
	ld (JUEGO_PAT),a		; (la RAM empieza con basura: en el HB-F900, FFh)
	pop hl
	pop af
	jp INVALIDA


FIN_A:

	org 0E120h
; IX = figura (ya con +3 Y, +4/+5 X, +8 ancho, +9 alto, +10/+11 grafico). Devuelve HL = (D_7379).
SPR_ANOTA:			; (A, BC y DE no hacen falta a la vuelta)
	call MARCA_FILAS
	ld a,(75A1h)			; la plantilla ya sin OR B: el juego pide solo la silueta (7979h)
	or a
	jp z,.fin
	ld a,(ix+12)			; sombras (tramas 0Ah/0Bh, 26h/27h, 28h/29h): como el original
	and 7Eh
	cp 0Ah
	jp z,.fin
	cp 26h
	jp z,.fin
	cp 28h
	jp z,.fin
	; v1.18: solo Humphrey (o su copia mientras salta) lleva sprites, y solo en sus cuadros de la hoja de
	; colores (figuras 00h-09h y 0Ch-0Eh). Enemigos, moscas y estallidos, en las casillas como el original.
	ld a,(ix+12)
	and 7Fh
	cp 0Fh
	jp nc,.fin
	push ix
	pop de
	ld hl,HUMPHREY
	and a
	sbc hl,de
	jr z,.sprite
	ld hl,D_66E5
	and a
	sbc hl,de
	jp nz,.fin
.sprite:
	ld a,(NREQ)
	cp MAX_FIG
	jp nc,.fin
	call A_REC			; v1.12: esta figura, en el decorado (fondo AND (mascara OR dibujo)):
					; negro solo donde no llega el sprite (plantilla RECORTE, ZONA4)
	ld a,(NREQ)
	ld l,a
	ld h,0
	add hl,hl
	add hl,hl
	add hl,hl
	ld de,REQ
	add hl,de
	push hl
	; el mismo cuadro que va a dibujar DIBUJA_FIGURA (7547h-757Dh): con X no alineada a 8 px usa
	; las copias de 1 columna mas, que son los pasos de la animacion
	ld l,(ix+10)
	ld h,(ix+11)
	ld e,(ix+9)
	ld a,(ix+8)
	inc a
	ld b,a
	xor a
.mul:
	add a,e
	djnz .mul
	ld e,a
	ld d,0
	ld a,(ix+4)
	and 6
	rra
	jr z,.cuadro
	ld b,a
	bit 7,(ix+12)
	jr z,.suma
	ld a,(D_7978)			; el que va a poner DIBUJA_FIGURA
	xor 3
	ld b,a
.suma:
	add hl,de
	add hl,de
	djnz .suma
	ld e,(ix+9)
	and a
	sbc hl,de
	sbc hl,de
.cuadro:
	ex de,hl
	pop hl
	ld (hl),e			; puntero del cuadro
	inc hl
	ld (hl),d
	inc hl
	ld b,(ix+8)			; ancho: una columna mas si X no esta alineada
	ld a,(ix+4)
	and 6
	jr z,.ancho
	inc b
.ancho:
	ld (hl),b
	inc hl
	ld a,(ix+9)
	ld (hl),a
	inc hl
	push hl
	ld a,(ix+4)			; X = (x AND FFF8h) - 24 - 8 * desplazamiento fino
	and 0F8h
	ld l,a
	ld h,(ix+5)
	ld de,24
	and a
	sbc hl,de
	ld a,(DESPLAZAMIENTO)
	and 3
	add a,a
	add a,a
	add a,a
	ld e,a
	ld d,0
	and a
	sbc hl,de
	ex de,hl
	pop hl
	ld (hl),e
	inc hl
	ld (hl),d
	inc hl
	ld a,(ix+3)
	sub 8
	ld (hl),a
	inc hl
	ld (hl),1
	ld hl,NREQ
	inc (hl)
	ld hl,(D_7379)
	ret
.fin:					; figura sin sprite: plantilla normal (con su dibujo)
	call A_NOR
	ld hl,(D_7379)
	ret
	; (sigue SPR_ENVIA)

; Reparte grupos y manda patrones y atributos.
SPR_ENVIA:
	; atributos detras del ultimo bufer de figura usado (D_7379): 32 planos fuera (Y = D1h)
	; v1.21c: los atributos van siempre en ATR_BUF, en la RAM de la pagina 0 (SPR_ENVIA corre ya con ella
	; conectada: SPR_ENVIA_M). Antes iban detras del ultimo bufer de figura si quedaban 128 bytes hasta
	; 8400h; con Humphrey saltando (40x40) y muchos enemigos no cabian y esa vuelta no se movia el sprite.
	ld hl,ATR_BUF
	ld (ATR_P),hl
	push hl
	pop ix				; IX = atributo siguiente
	ld b,32
	ld de,4
.fuera:	ld (hl),0D1h
	add hl,de
	djnz .fuera
	; v1.18: cada peticion (Humphrey; dos si se dibuja tambien su copia) con sus sprites de color
	ld a,(NREQ)
	or a
	ret z
	ld b,a
	ld hl,REQ
	ld c,0				; C = hueco de patrones siguiente (16 por juego)
.fig:
	push bc
	push hl
	call H3
	pop hl
	pop de
	ld b,d
	ld de,8
	add hl,de
	djnz .fig
	ret

; TECLA_SALTO2 (v1.27, de ESPERA, MUS_BOT y MENU_LEE): Z si esta pulsado el espacio o el boton del
; joystick 1. Las pantallas de creditos, records y rotulos esperan con ESPERA, que mira TECLA_SALTO: asi se
; pasan tambien con el joystick. Conserva BC, DE y HL.
TECLA_SALTO2:
	push bc				; (SNSMAT cambia C)
	ld a,8
	call SNSMAT
	pop bc
	and 1
	jr nz,.joy
	ld (M_SRC),a			; (0: con el espacio)
	ret
.joy:
	push bc
	push de
	push hl
	ld a,1
	call GTTRIG			; FFh = pulsado
	pop hl
	pop de
	pop bc
	inc a				; Z si pulsado
	ret nz
	inc a
	ld (M_SRC),a			; (1: con el boton)
	xor a
	ret
; MUS_BOT (de MUSICA_HASTA_TECLA, 4150h, en lugar de CALL MUSICA): la musica de los creditos y de los rotulos
; se corta tambien con el boton del joystick (Z = fuera, como cuando acaba la melodia).
MUS_BOT:
	call TECLA_SALTO2
	ret z
	jp MUSICA
; CUR_PAT (de MENU_S): el dibujo de la flecha del menu, al patron de sprite 0
CUR_PAT:
	ld a,1
	ld (M_PINTA),a			; (y hay que volver a pintarla: el borrado de pantalla quita los sprites)
	ld hl,FLECHA
	ld de,SPR_PAT
	ld bc,32
	jp LDIRVM
FLECHA:		db 0,0,80h,0C0h,0E0h,0F0h,0F8h,0FCh,0FCh,0F8h,0F0h,0E0h,0C0h,80h,0,0
		db 0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0
FIN_A2:
	ASSERT FIN_A2 <= 0E290h

	org FIN_A
; ------------------------------------------------------------------------------------------------
; v1.18 (24-11-2026): Humphrey a tres colores (hoja de Ruben). En las casillas va solo su silueta negra
; (su grafico ya no tiene dibujo: h3_mascaras.asm) y el color en sprites: verde (12), blanco (15) y
; amarillo (10). herramientas/h3_gen.py reparte cada color de cada cuadro en sprites de 16x16 colocados
; para no pasar de 4 por linea (se consigue en todos los cuadros menos los del salto) y deja la tabla y los
; patrones (3,6 KB) en h3_datos.bin, que el arranque copia a la RAM de la pagina 0, debajo de la BIOS
; (P0_BASE). Formato: db cuadros; por cuadro: dw clave, db n, dw lista; lista: n x (dy, dx, color) y
; despues n x 32 bytes de patron. Clave = grafico que dibuja DIBUJA_FIGURA; + 1 en los de lado si miran
; al otro lado (D_6579 = 0: VOLTEA_FIGURA les ha dado la vuelta).
P0_BASE		equ 0100h
; H3 (de SPR_ENVIA): HL = peticion, IX = atributos, C = hueco de patrones (0-15). Devuelve C = el siguiente.
; Pone los atributos de sus sprites y, si el juego de patrones que se prepara no tiene ya ese cuadro,
; manda sus patrones. Sale con las interrupciones cerradas (como las deja SPR_ENVIA_B).
H3:
	di
	ld a,c
	ld (H3_SLOT),a
	ld e,(hl)
	inc hl
	ld d,(hl)			; DE = grafico
	inc hl
	inc hl
	inc hl
	push de
	ld de,H3_X
	ldi
	ldi
	ldi				; X (2 bytes) e Y de la esquina del cuadro
	pop de
	ld a,(H3_Y)			; v1.18d: primera fila de casillas del cuadro (para COLA_FILA)
	cp 0C8h
	jr c,.fila
	xor a				; (asoma por arriba)
.fila:
	rrca
	rrca
	rrca
	and 1Fh
	ld (H3_FILA),a
	ld a,d
	cp 0B6h				; de lado (B43Ch-B64Bh): volteado si D_6579 = 0
	jr nc,.clave
	ld a,(D_6579)
	or a
	jr nz,.clave
	inc e
.clave:
	ld (H3_K),de			; (v1.21c: la RAM de la pagina 0 ya esta conectada, SPR_ENVIA_M)
	ld hl,P0_BASE
	ld b,(hl)
	inc hl
.busca:
	ld a,(hl)
	inc hl
	cp e
	jr nz,.otra
	ld a,(hl)
	cp d
	jr z,.esta
.otra:
	inc hl
	inc hl
	inc hl
	inc hl
	djnz .busca
	jp H3_SAL				; cuadro sin sprites
.esta:
	inc hl
	ld b,(hl)			; B = sprites del cuadro
	inc hl
	ld a,(hl)
	inc hl
	ld h,(hl)
	ld l,a				; HL = lista
	ld a,(H3_SLOT)
	ld c,a
	add a,b
	cp 17
	jp nc,H3_SAL			; no caben (16 por juego de patrones)
	ld (H3_SLOT),a
	ld a,(JUEGO_PAT)
	add a,a
	add a,c
	ld (H3_S0),a			; hueco absoluto (0-31) del primer sprite
	add a,a
	add a,a
	ld c,a				; C = numero de patron
	ld a,b
	ld (H3_N),a
.at:
	ld a,(H3_Y)
	add a,(hl)			; dy
	inc hl
	dec a				; la Y del VDP es la linea - 1
	cp 0D0h
	jr nz,.y
	inc a
.y:
	ld (ix+0),a
	ld a,(hl)			; dx (con signo)
	inc hl
	push hl
	ld e,a
	add a,a
	sbc a,a
	ld d,a
	ld hl,(H3_X)
	add hl,de
	ld a,h
	or a
	jr z,.x				; X de 0 a 255
	inc a
	jr nz,.fuera
	ld a,l
	cp 0E0h
	jr c,.fuera
	add a,32			; X de -32 a -1: reloj adelantado
	ld l,a
	ld a,80h
	jr .x
.fuera:
	ld (ix+0),0D1h			; fuera de la pantalla (no es fin de tabla)
	xor a
.x:
	ld (ix+1),l
	pop hl
	or (hl)				; color
	inc hl
	ld (ix+3),a
	ld (ix+2),c
	ld a,c
	add a,4
	ld c,a
	ld de,4
	add ix,de
	djnz .at
	jp H3_PAT			; (sigue en ZONA3)
LIMITA_S:				; (BUCLE, 7AC9h) v1.12: interrupciones abiertas al empezar la vuelta, para
	ld hl,8000h			; contar cuadros en TICS (H.KEYI -> TICK, lo pone el arranque)
	ei
	ret
FIN_B:
	ASSERT FIN_B <= 86EAh

	org 7E60h
; P0_RAM / P0_ROM (v1.18): RAM en la pagina 0 (0000h-3FFFh) en lugar de la BIOS, y vuelta. La RAM es la del
; mismo slot (y subslot, si esta expandido) que la pagina 3. Con las interrupciones cerradas y sin llamar a
; la BIOS entre una y otra. Usan A y HL.
EXPTBL		equ 0FCC1h
P0_RAM:
	in a,(0A8h)
	ld (P0_A8),a
	ld l,a
	rlca
	rlca
	and 3
	ld h,a				; slot primario de la pagina 3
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
	ld (P0_EX),a
	ret z				; slot sin expandir
	ld a,(0FFFFh)
	cpl
	ld (P0_FF),a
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
P0_ROM:
	ld a,(P0_EX)
	or a
	jr z,.p
	ld a,(P0_FF)
	ld (0FFFFh),a
.p:
	ld a,(P0_A8)
	out (0A8h),a
	ret
P0_A8:		db 0
P0_FF:		db 0
P0_EX:		db 0
H3_X:		dw 0
H3_Y:		db 0
H3_K:		dw 0
H3_SLOT:	db 0
H3_S0:		db 0
H3_N:		db 0
H3_FILA:	db 0
; plantilla de DIBUJA_FIGURA, 4 primeros bytes de cada uno de sus 8 grupos (759Eh + 7k)
NORMAL:		db 7Eh,0C1h,0A1h,0B0h	; LD A,(HL) / POP BC / AND C / OR B
RECORTE:	db 0C1h,79h,0B0h,0A6h	; POP BC / LD A,C / OR B / AND (HL): fondo AND (mascara OR dibujo)
; BORRA_P2 (v1.21b, de BORRA_PANTALLA, 4D98h): la pantalla se apaga mientras se borra. El borrado tarda unos
; 10 cuadros, de arriba abajo, y los sprites se quitan al empezar: se veian ese rato las siluetas sin sprite.
BORRA_P2:
	ld a,(0F3E0h)			; RG1SAV
	and 0BFh
	call .r1
	call PREPARA_LISTA_VRAM
	call VUELCA_VRAM
	ld a,(0F3E0h)
.r1:
	di
	out (99h),a
	ld a,81h
	out (99h),a
	ret
; MENU_PINTA (v1.27b, de MENU_LEE): HL = M_CUR, C = lo recien pulsado. Pinta la flecha (sprite 0) solo si se
; ha movido (bits 0 y 1 de C) o si el menu se acaba de repintar (M_PINTA, que pone CUR_PAT). Conserva BC.
MENU_PINTA:
	ld a,(M_PINTA)
	or a
	jr nz,.si
	ld a,c
	and 3
	ret z
.si:
	xor a
	ld (M_PINTA),a
	push bc
	ld e,(hl)
	ld d,0
	ld hl,M_Y
	add hl,de
	ld a,(hl)
	ld hl,SPR_ATR			; sprite 0: la flecha
	call WRTVRM			; Y
	ld hl,M_SAT
	ld de,SPR_ATR+1
	ld bc,4
	call LDIRVM			; X, patron 0, blanco, y fin de la tabla
	pop bc
	ret
FIN_SPR:
	ASSERT FIN_SPR <= 7F00h

; ------------------------------------------------------------------------------------------------
; v1.6 (12-11-2026): silueta y sprite cambian en el MISMO cuadro.
; Antes: VUELCA_T mandaba las casillas (25-35 ms, casi dos cuadros) y al acabar, en el retrazado, se
; escribia la tabla de sprites: la silueta se movia uno o dos cuadros antes que el sprite.
; Ahora el volcado va en dos fases:
;  1) VUELCA_T recorre la lista como siempre (colores, marcas, rangos), pero en vez de mandar los
;     patrones apunta cada casilla en una cola (ENCOLA: direccion de VRAM y puntero, 4 bytes).
;  2) Se espera al comienzo del cuadro y, seguidos: tabla de sprites, tabla de nombres si hubo scroll,
;     y la cola entera (VACIA, ~280 T por casilla; 90 casillas de media = 7 ms). La cola va en orden de
;     pantalla, de arriba abajo, y el barrido no la alcanza (en PAL acaba antes de que empiece la imagen).
; Cola: COLA1 (F975h-FAF4h, colas de PLAY del BASIC, 95 casillas) y COLA2 (F4A0h, bufer de los menus,
; 95). Solo se usa entre las dos fases, con las interrupciones cerradas. Si se llena (pantalla entera:
; al empezar, o tras el parpadeo), el resto de casillas de esa vuelta se manda directo, como antes.
; ENCOLA va aqui (8400h); VUELCA_SPR2 y VACIA en ZONA2 (F6E4h, PARM1/PARM2 del BASIC), que copia la ROM.
COLA1		equ 0F975h
COLA1_N		equ 15			; + 1 hueco para el enlace o el final (v1.12: de 95 a 15; ZONA3 detras). Solo hasta FAF4h: en MSX2
					; FAF5h-FB34h (RS2IQ en MSX1) son variables del sistema (EXBRSA, MODE...)
COLA2		equ 0F4A0h
COLA2_N		equ 111			; + 1 hueco para el final (v1.12: hasta F65Fh, final de BUF del BASIC)
COLA_N		equ NOMARCA+1		; casillas que caben aun en el tramo
COLA_S		equ COLA_N+1		; 0 = COLA1, 1 = COLA2
PILA3		equ COLA_S+1
	ASSERT PILA3+2 <= COLA2

	org 8400h
; ENCOLA_F (v1.20, de ENCOLA): casilla que no es de Humphrey. L = columna de pantalla. Se manda ya, como en
; el volcado sin sprites (no tiene que coincidir con ningun sprite); la de la columna que entra, a la cola
; (va tras el cambio de tabla de nombres).
ENCOLA_F:
	ld a,l
	ld hl,ENTRA
	cp (hl)
	jp z,ENCOLA.hl
	ld hl,(ENCOLA.hl+1)
	inc c
	out (c),l
	out (c),h
	dec c
.d:
	ld a,(de)			; 32 T entre escrituras
	out (c),a
	inc e
	inc l
	ld a,(de)
	out (c),a
	inc e
	inc l
	ld a,l
	and 7
	jr nz,.d
	ld a,l
	or a				; Z si L dio la vuelta
	jp VUELCA_T.tras
; PASO_AP (v1.20, de VUELCA_SPR2): primer cuadro de un paso de scroll (p0b.asm, PASO_A). Devuelve C = 99h.
PASO_AP:
	call P0_RAM
	call PASO_A
	jp P0_ROM
; SPR_ENVIA_M (v1.20, de SPR_ENVIA_B): SPR_ENVIA y la caja de Humphrey para ENCOLA (p0b.asm, MAPA_F)
SPR_ENVIA_M:
	di
	call P0_RAM
	call SPR_ENVIA			; (v1.21c: con la RAM de la pagina 0: atributos en ATR_BUF)
	call MAPA_F
	call SPR_B			; la tabla B, con los atributos de ATR_BUF (turbo.asm)
	jp P0_ROM
FIN_RAM:
	ASSERT FIN_RAM <= 84DCh

	org FIN_CELDA			; hueco tras CELDA (hasta 7434h)
RELLENA_FF:
	ld (hl),0FFh
	inc hl
	djnz RELLENA_FF
	ret
FIN_VT:
	ASSERT FIN_VT <= 7435h

; ------------------------------------------------------------------------------------------------
ZONA2		equ 0F6E4h		; PARM1, PRMSTK y PARM2 del BASIC (F6E4h-F7B1h): los copia la ROM
ZONA2_LARGO	equ 411			; v1.7: hasta F87Eh (variables de calculo y de ficheros del BASIC)
	org ZONA2
VUELCA_SPR2:
	ld a,(JUEGO_PAT)
	xor 8
	ld (JUEGO_PAT),a
	ld hl,0
	ld (ATR_P),hl			; 0 = esta vuelta no hay atributos nuevos (no cabian)
	call SPR_ENVIA_B		; patrones nuevos al juego que no se ve; atributos a RAM (v1.17e: y tabla B)
	xor a
	ld (NREQ),a
	push iy
	call COLA_INI
	ld a,0C3h			; VUELCA_T.manda: JP ENCOLA
	ld hl,ENCOLA
	call PARCHE
	call PRECOL			; v1.17: el color de la columna que entra ira con la tabla de nombres; y
					; fase 1 (VUELCA_VRAM): colores, marcas y cola
	di
	ld (iy+1),0			; fin de la cola
	pop iy
	call DIRECTO
	call NT_PREP			; v1.19: tabla de nombres oculta si hay scroll, y ESPERA_R: comienzo de cuadro
					; (y ritmo fijo si hay paso de scroll). C = 99h
	ld a,(ENTRA)			; v1.20: paso de scroll en dos cuadros. En el primero (PASO_A) cambia la
	inc a				; tabla de nombres, entra la columna y los sprites VIEJOS se corren 8 px con
	call nz,PASO_AP			; el decorado (su silueta va en el); en el segundo, lo de siempre
	call PUBLICA			; v1.18e: sprites, casillas de Humphrey y tabla de nombres si hay scroll
					; (IXL = casillas de la cola que van rapidas)
					; (v1.17c: con la columna que entra, fila a fila)
; VACIA (v1.19): la cola y la columna que entra, en la RAM de la pagina 0 (p0.asm, VACIA2)
VACIA:
	call P0_RAM
	call VACIA2
	jp P0_ROM
; NT_PREP (v1.19, de COLA_PRE, antes de esperar el cuadro): si hay paso de scroll, la tabla de nombres
; que no se ve (p0.asm, OCULTA); en el retrazado PUBLICA cambia R#2. Sigue en ESPERA_R.
NT_PREP:
	ld a,(ROFF8)
	ld hl,NT_ROFF8
	cp (hl)
	jp z,ESPERA_R
	call P0_RAM
	call OCULTA
	call DESPLAZA			; v1.20: los sprites que hay en pantalla, corridos 8 px (para PASO_A)
	call P0_ROM
	jp ESPERA_R
; NT_CERO (v1.19, de INVALIDA_S): la tabla de nombres de 1800h otra vez en pantalla (los menus del juego
; escriben ahi) y NT_ROFF8 imposible, para que INVALIDA2 la reescriba entera.
NT_CERO:
	di
	ld a,58h
	ld (NT_HI),a
	xor a
	ld (FLIP),a
	ld a,06h
	out (99h),a
	ld a,82h
	out (99h),a
	ld a,0FFh
	ld (NT_ROFF8),a
	ret
NT_HI:		db 58h			; byte alto (con el bit de escritura) de la tabla que se ve
FLIP:		db 0			; 1: la tabla oculta esta lista (OCULTA): PUBLICA la pone
PILA_C:		dw 0
COLA_INI:
	ld iy,COLA1
	ld a,COLA1_N
	ld (COLA_N),a
	xor a
	ld (COLA_S),a
	ret
; COLA_TOPE (de ENCOLA): no cabe mas. El resto de casillas de esta vuelta, directo.
COLA_TOPE:
	exx
	ld b,1				; el envio directo tiene que dar la direccion
	exx
	ld (PILA_LISTA),sp
	ld sp,(PILA2)
	ex de,hl			; (DIRECTO usa HL; el patron de DE ya esta en la cola)
	call DIRECTO
	ex de,hl
	ld sp,(PILA_LISTA)
	jp ENCOLA.sigue
DIRECTO:				; VUELCA_T.manda como era: EXX / LD A,B / LD B,n
	ld a,0D9h
	ld hl,0678h
PARCHE:
	ld (VUELCA_T.manda),a
	ld (VUELCA_T.manda+1),hl
	ret
; SAT_PON (de PUBLICA): los 32 planos de atributos de esta vuelta a la tabla A (1B00h), si los hay.
SAT_PON:
	call P0_RAM			; (v1.21c: los atributos estan en la RAM de la pagina 0)
	xor a
	out (99h),a
	ld a,(SPR_ATR >> 8) | 40h
	out (99h),a
	ld hl,ATR_BUF
	ld bc,8098h
	otir
	jp P0_ROM
FIN_Z4:					; (sigue en scroll.asm y optim.asm)

; ------------------------------------------------------------------------------------------------
; v1.9 (12-11-2026): Humphrey del salto (figuras 08h y 09h, 40x40; dibujo de 38x38) con 3x3 sprites
; (48x48) en vez de 2x2 (32x32): antes su lado derecho y su parte de abajo se quedaban en silueta negra.
; Ocupa los grupos de patrones 0-2 y 9 planos; el resto de figuras usan los grupos 3-7 (5 en vez de 7).
; En MSX1 caben 4 sprites por linea: con Humphrey grande, una figura a su altura puede perder trozos
; mientras dura el salto (Humphrey tiene prioridad: el sale siempre entero).
ZONA3		equ COLA1+(COLA1_N+1)*4	; en las colas de PLAY del BASIC, hasta FAF4h
ZONA3_LARGO	equ 0FAF5h-ZONA3
	ASSERT ZONA3 == 0F9B5h		; (rom.asm lo copia ahi)
	ASSERT COLA2+(COLA2_N+1)*4 <= 0F660h
	org ZONA3
; H3_PAT (final de H3): DE = patrones del cuadro.
H3_PAT:
	ex de,hl			; DE = patrones del cuadro
	ld a,(JUEGO_PAT)		; lo que tiene cargado este juego de patrones (2 bytes por juego)
	rrca
	rrca
	add a,LOW ULT_PTR
	ld l,a
	ld h,HIGH ULT_PTR
	ld bc,(H3_K)
	ld a,(hl)
	cp c
	jr nz,.carga
	inc hl
	ld a,(hl)
	cp b
	jr z,H3_SAL
	dec hl
.carga:
	ld (hl),c
	inc hl
	ld (hl),b
	ld a,(H3_S0)			; VRAM = 3800h + hueco * 32
	ld b,a
	and 0Fh
	jr z,.primero
	ld (hl),0FFh			; (cuadro que no va en el hueco 0: la proxima vez se manda otra vez)
.primero:
	ld a,b
	rrca
	rrca
	rrca
	ld h,a
	and 0E0h
	out (99h),a
	ld a,h
	and 03h
	or (SPR_PAT >> 8) | 40h
	out (99h),a
	ex de,hl
	ld a,(H3_N)
	ld e,a
	ld c,98h
.s:
	ld b,32
.o:
	outi				; 18 + 13 T: por encima de los 29 que pide el TMS9918
	jr nz,.o
	dec e
	jr nz,.s
H3_SAL:
	ld a,(H3_SLOT)
	ld c,a
	ret
; ESPERA_R (v1.12, de VUELCA_SPR2): espera el comienzo de un cuadro y, si esta vuelta trae un paso de
; scroll, que hayan pasado RITMO cuadros desde el anterior (leccion de The Rise y O Limoeiro: el ojo lee
; como golpes el ritmo irregular, no el tamano del paso). Lo que llegue tarde se descuenta del siguiente,
; como mucho un cuadro. Devuelve C = 99h.
ESPERA_R:
	ld a,(0006h)
	inc a
	ld c,a
	in a,(c)			; aviso viejo: un cuadro que nadie habia leido
	rla
	jr nc,.e
	ld hl,TICS
	inc (hl)
.e:
	in a,(c)
	rla
	jr nc,.e
	ld hl,TICS
	inc (hl)
	; v1.26, LIMITADOR: ninguna vuelta dura menos de 5 cuadros a 50 Hz ni de 6 a 60 Hz (100 ms). Sin el, la
	; vuelta duraba de 2 a 7 cuadros segun lo que se moviera en pantalla (INFORME_velocidad.md): con pocos
	; enemigos el juego corria mas, y «ten piedad» iba mas rapido que la dificultad normal. RITMO = 8 (50 Hz)
	; o 10 (60 Hz): minimo = RITMO / 2 + 1. T_VUE = TICS al acabar la espera de la vuelta anterior.
	ld a,(RITMO)
	rrca
	inc a
	ld b,a
	ld a,(hl)
	ld hl,T_VUE
	sub (hl)
	cp b
	jr c,.e				; aun no han pasado: otro cuadro
	ld a,(ROFF8)
	ld b,a
	ld a,(NT_ROFF8)
	cp b
	jr z,.fin			; esta vuelta no hay paso de scroll
	ld a,(TICS)
	ld hl,T_ULT
	sub (hl)
	ld b,a				; cuadros desde el paso anterior
	ld a,(RITMO)
	ld d,a
	ld a,b
	sub d
	jr c,.e				; aun no toca: otro cuadro
	cp 2
	jr c,.r
	ld a,1
.r:
	ld b,a
	ld a,(TICS)
	sub b
	ld (T_ULT),a
.fin:
	ld a,(TICS)
	ld (T_VUE),a
	ret
T_VUE:		db 0			; (v1.26) TICS de la ultima vuelta ensenada
; PRE_ESPERA (v1.26, de BUCLE 7B41h, en lugar de VUELCA_SPR2, a la que salta al acabar): la espera del limitador se hace aqui, ANTES de volcar, hasta
; que falten dos cuadros; asi las casillas de fondo (que se mandan en el momento) no salen varios cuadros antes
; que los sprites y la cola. ESPERA_R espera despues el comienzo de cuadro que toca.
PRE_ESPERA:
	ei				; (TICS lo cuenta la interrupcion)
	ld a,(RITMO)
	rrca
	dec a
	ld b,a				; minimo - 2: el volcado que viene ahora tarda entre uno y dos cuadros
.l:
	ld a,(TICS)
	ld hl,T_VUE
	sub (hl)
	cp b
	jr c,.l
	jp VUELCA_SPR2
; v1.18e (24-11-2026): sprite y silueta de Humphrey en los pasos de scroll. Con scroll, la tabla de nombres
; tarda 0,68 ms por fila (14 ms) y la cola llega a 115-126 casillas (los enemigos van en las casillas):
; VACIA mandaba las de Humphrey con el barrido ya pasado y el sprite (lo primero del retrazado) salia un
; cuadro antes que su silueta. Dos intentos fallidos: mandar la cola fila a fila con la tabla de nombres
; (la tabla se quedaba detras del barrido) y mandar asi solo las filas de Humphrey (50-60 casillas: tampoco
; llegaban). Ahora COLA_PRE, antes de esperar el cuadro (tiempo libre), aparta en H3_L las casillas de la
; cola que caen en el cuadro de Humphrey (6 filas desde H3_FILA y 6 columnas desde su X), y H3_PRIMERO las
; manda nada mas escribir los sprites, en el retrazado, antes que la tabla de nombres. VACIA las repite
; despues con el resto.
; COLA_PRE (de VUELCA_SPR2, en lugar de CALL ESPERA_R): llena H3_L y sigue en ESPERA_R.
; (v1.20: COLA_PRE ya no hace falta: en la cola solo van las casillas de Humphrey. Ver ENCOLA.)
FIN_Z6:
ZONA3_B:

; ------------------------------------------------------------------------------------------------
; v1.12 (17-11-2026): reloj de cuadros y final de DIBUJA_FIGURA. ZONA4 = F39Ah-F3DAh (USRTAB y la tabla
; de bases de pantalla del BASIC: solo las usa CHGMOD, que va antes; vigilado en tres maquinas).
ZONA4		equ 0F39Ah
ZONA4_LARGO	equ 65
	org ZONA4
TICK:					; H.KEYI (lo pone el arranque). Lee el VDP antes que la BIOS: si es el aviso de
	in a,(99h)			; cuadro, un cuadro mas, y la BIOS ya no ve el aviso y se salta el resto (teclado
	rla				; y H.TIMI): la interrupcion sale casi gratis. El juego lee las teclas con SNSMAT.
	ret nc
	jp TICK2			; v1.17e: cuenta y cambia de tabla de sprites (optim.asm)
	nop				; (RITMO tiene que seguir en F3A5h: lo pone el arranque)
	nop
TICS:		db 0			; cuadros (los cuenta la interrupcion, o quien lea el aviso del VDP)
T_ULT:		db 0			; TICS del ultimo paso de scroll enseñado
RITMO:		db 8			; cuadros entre pasos: 8 a 50 Hz, 10 a 60 Hz (lo pone el arranque)
; Plantilla de DIBUJA_FIGURA en modo NORMAL o RECORTE. Se cambia solo cuando hace falta (de una figura
; con sprite a una sin el, o al reves): cambiarla en cada figura costaba 5 ms por vuelta. En RECORTE el
; bucle que la restaura al final (77A4h) escribe C1 79 B0 desde 759Eh (sus POP anulados) y 74EDh anula
; el POP de 759Eh; en NORMAL, C1 A1 B0 desde 759Fh, como el original.
A_REC:
	ld a,(MODO)
	or a
	ret nz
	inc a
	ld hl,RECORTE
	ld bc,9E79h
	ld de,3E16h			; (v1.15c: filas de abajo sin dibujo, CAMBIA2)
	jr CAMBIA
A_NOR:
	ld a,(MODO)
	or a
	ret z
	xor a
	ld hl,NORMAL
	ld bc,9FA1h
	ld de,1815h
CAMBIA:
	ld (MODO),a
	ld a,b
	ld (74EEh),a			; fila sin datos: POP que se anula
	ld (779Dh),a			; donde empieza la restauracion
	ld a,c
	ld (77A8h),a			; su segundo byte
	jp CAMBIA2
FIN_Z7:
	ASSERT FIN_Z7 <= ZONA4+ZONA4_LARGO
	org ZONA3_B			; (sigue en ZONA3, tras ESPERA_R)
; PON4: HL = 4 bytes, a 759Eh + 7k (k = 0-7). Usa BC y DE.
PON4:
	ld de,759Eh
	ld b,8
.l:
	push bc
	push hl
	ld bc,4
	ldir
	pop hl
	inc de
	inc de
	inc de
	pop bc
	djnz .l
	ret
; FILA_TP (de FIN_FILA, dentro de VUELCA_T, con la pila prestada: sin CALL): el volcado dura mas de un
; cuadro con las interrupciones cerradas; aqui se mira el aviso para no perder la cuenta.
FILA_TP:
	in a,(99h)
	rla
	jr nc,.n
	ld a,(TICS)
	inc a
	ld (TICS),a
.n:
	jp FILA_T
A_NOR_V:				; (L_7979, el juego pide solo la silueta): plantilla normal antes
	call A_NOR
	jp VISIBLE
FIN_DIB:				; (77AFh) final de DIBUJA_FIGURA: pila de verdad e interrupciones abiertas
	ld sp,(PILA2)
	ei
	ret
MODO:		db 0			; plantilla: 0 NORMAL, 1 RECORTE
; AUTO_CTRL (v1.27, de MENU_DESP, al elegir EMPEZAR o REEMPEZAR): el control de la partida es el aparato con
; el que se ha confirmado. Con el boton del joystick, joystick; con el espacio, teclado. Hace lo mismo que
; MODO_JOYSTICK y MODO_TECLADO, sin el efecto ni el repintado, y deja marcada la opcion en el menu.
AUTO_CTRL:
	ld a,(L_4B30)
	cp 0C3h				; (JP: las rutinas de teclas apuntan al joystick)
	ld a,(M_SRC)
	jr z,.esjoy
	or a
	ret z				; teclado y espacio: nada que cambiar
	ld hl,JOY_DERECHA
	ld ix,L_4B30
	ld b,5
.l:
	ld (ix+0),0C3h
	ld (ix+1),l
	ld (ix+2),h
	ld de,8
	add ix,de
	ld de,4
	add hl,de
	djnz .l
	ld bc,D_4A32
.col:
	ld a,7
	ld (D_4A24),a
	ld (D_4A32),a
	ld a,5
	ld (bc),a
	ret
.esjoy:
	or a
	ret nz				; joystick y boton: nada que cambiar
	call PON_TECLAS
	db 80h,08h,10h,08h,40h,08h,20h,08h,01h,08h	; cursores y espacio (como MODO_TECLADO)
	ld bc,D_4A24
	jr .col
M_SRC:		db 0			; 1 = lo ultimo pulsado fue el boton del joystick; 0 = el espacio
FIN_Z8:
	ASSERT FIN_Z8 <= 0FAF5h
	ASSERT TICK == 0F39Ah && RITMO == 0F3A5h	; (rom.asm)
	org 77AFh			; DIBUJA_FIGURA: LD SP,(PILA2) / RET
	jp FIN_DIB
	org 7544h+1			; bufer lleno: tambien por la restauracion de la plantilla (antes la saltaba
	dw 779Ch			; y quedaban POP anulados para la figura siguiente)
	org 7979h			; L_7979 (silueta pedida por el juego): CALL VISIBLE
	call A_NOR_V
	; v1.13: dificultad y moscas
	org 7B2Fh			; BUCLE: CALL MUEVE_MOSCAS
	call MOSCAS_G
	org 7A86h			; EMPIEZA_FASE: CALL PREPARA_GRAFICOS
	call PREP_G
	org 7A46h			; EMPIEZA_FASE: LD HL,FASE_MARCADOR / LD B,2 / CALL PINTA_CIFRAS
	call CARGA_V			; v1.16b: numero de fase alineado con «FASE»
	call FASE_X
	nop
	nop
	org 79ECh			; MENU: LD A,05h / LD (VIDAS),A
	call VIDAS_I
	nop
	nop
	org 4A78h			; PANTALLA_MENU: RET
	jp MENU_S
; v1.25: MARCA_OPCION rehecha en 4A7Bh. El JP de arriba (3 bytes sobre un RET de 1) pisaba desde la v1.13
; su primera instruccion, LD A,07h (4A79h): los colores de las opciones del menu salian con lo que hubiera en
; A, y al elegir T o J desaparecian lineas (color 0) o salian con basura. Caben los 2 bytes porque ya no hay
; que poner el color de R-REDEFINIR ni el de C-CURSOR. BC = color de la opcion elegida (dentro de TEXTO_MENU).
MARCA_OP2:
	ld a,07h
	ld (D_4A24),a			; T-TECLADO
	ld (D_4A32),a			; J-JOYSTICK
	ld a,05h
	ld (bc),a
	jp PANTALLA_MENU
	ASSERT $ <= 4A8Dh
	org 4ACCh+1			; (MODO_TECLADO, MODO_JOYSTICK...: CALL MARCA_OPCION)
	dw MARCA_OP2
; ------------------------------------------------------------------------------------------------
; v1.27 (2-12-2026) = Humphrey Enhanced MSX1 v1.1: MENU CON CURSOR. Las opciones se eligen con una flecha
; (sprite 0) que sube y baja con los cursores o el joystick 1 y se confirma con espacio o el boton, en lugar
; de las teclas T, J, D, E y A. El codigo va donde estaba MODO_REDEFINIR (4BF9h-4CB0h, sin uso desde la v1.24).
	org 4CD0h			; OPCIONES_MENU: en lugar de mirar las teclas una a una
	call MENU_LEE
	jp MENU_DESP
	org 4BF9h
; MENU_DESP: A = 0 (nada) o la opcion elegida: 1 teclado, 2 joystick, 3 dificultad, 4 empezar, 5 reempezar.
MENU_DESP:
	or a
	jr nz,.op
	ld a,5				; nada con el cursor: siguen valiendo las teclas de antes, como atajos
	call SNSMAT			; (T aqui; E, J, D y A en el codigo original, desde 4CDAh)
	and 2
	jp z,MODO_TECLADO
	jp 4CDAh
.op:
	dec a
	jp z,MODO_TECLADO
	dec a
	jp z,MODO_JOYSTICK
	dec a
	jp z,DIF_X
	push af
	call AUTO_CTRL			; teclado o joystick, segun con que se ha confirmado
	pop af
	dec a
	jp z,4CE3h			; empezar (lo que hacia la tecla E)
	jp L_4A8D			; reempezar (la tecla A)
; MENU_LEE: lee cursores, joystick 1, espacio y boton; mueve el cursor y lo pinta. Solo cuenta lo recien
; pulsado (M_ANT), para que una tecla mantenida no repita. Devuelve A como MENU_DESP.
MENU_LEE:
	ld hl,M_CNT			; v1.27b: solo una pasada de cada 16 (unos 27 ms). El bucle del menu marca el
	inc (hl)			; ritmo de la musica: leyendo el joystick y pintando la flecha en todas las
	ld a,(hl)			; pasadas, la musica iba un 40 % mas lenta
	and 0Fh
	jr z,.lee
	xor a
	ret
.lee:
	ld a,8				; cursores: la fila 8 del teclado, directa (GTSTCK(0) mira el bufer que
	call SNSMAT			; rellena la interrupcion de la BIOS, y aqui esa parte no corre)
	cpl
	ld b,a				; B: bit 5 = arriba, bit 6 = abajo
	push bc
	ld a,1
	call GTSTCK			; joystick 1 (lee el PSG)
	pop bc
	ld e,a
	ld c,0
	bit 5,b
	jr nz,.u
	ld a,e
	cp 1
	jr nz,.nu
.u:
	inc c				; bit 0: arriba
.nu:
	bit 6,b
	jr nz,.d
	ld a,e
	cp 5
	jr nz,.nd
.d:
	set 1,c				; bit 1: abajo
.nd:
	call TECLA_SALTO2		; (conserva BC)
	jr nz,.nf
	set 2,c				; bit 2: espacio o boton
.nf:
	ld hl,M_ANT
	ld a,(hl)
	cpl
	and c
	ld (hl),c
	ld c,a				; C = lo recien pulsado
	ld hl,M_CUR
	rra
	jr nc,.c1
	ld a,(hl)
	or a
	jr z,.c1
	dec (hl)
.c1:
	bit 1,c
	jr z,.c2
	ld a,(hl)
	cp 4
	jr z,.c2
	inc (hl)
.c2:
	call MENU_PINTA			; (la flecha, si se ha movido o se ha repintado el menu)
	xor a
	bit 2,c
	ret z
	ld a,(M_CUR)
	inc a
	ret
M_Y:		db 4*8-1, 6*8-1, 8*8-1, 14*8-1, 16*8-1	; filas de T, J, D, E y A
M_CUR:		db 3			; opcion del cursor (al arrancar, EMPEZAR)
M_ANT:		db 7			; lo que estaba pulsado en la pasada anterior
M_CNT:		db 0
M_SAT:		db 40,0,15,0D0h
M_PINTA:	db 1
	ASSERT $ <= 4CB1h		; (ESPERA_TECLA)
	org 4A25h			; TEXTO_MENU sin las letras de las teclas: hueco para la flecha
	db 5Ch,5Ch
	org 4A33h
	db 5Ch,5Ch
	org 4A5Fh
	db 5Ch,5Ch
	org 4A6Dh
	db 5Ch,5Ch
	org 5532h+1			; ESPERA (pantallas y rotulos): sus dos CALL TECLA_SALTO miran tambien el boton.
	dw TECLA_SALTO2			; (TECLA_SALTO, 4B4Eh, no se puede tocar: el menu reescribe sus bytes al
	org 554Ch+1			; elegir teclado o joystick)
	dw TECLA_SALTO2
	org 4150h			; MUSICA_HASTA_TECLA: CALL MUSICA
	call MUS_BOT
	org 4D0Eh			; OPCIONES_MENU: la tecla C (sin uso desde la v1.0) pasa a ser la D
	and 02h
	jp z,DIF_X

; ------------------------------------------------------------------------------------------------
; v1.13 (21-11-2026). ZONA5 = F660h-F6E3h (variables del interprete BASIC) y ZONA6 = FBDAh-FC47h
; (bufer y matriz del teclado de la BIOS: la interrupcion ya no lee el teclado, H.KEYI). Vigiladas en
; tres maquinas. Las copia el arranque de la ROM (ZONA6 al final, con las interrupciones cerradas).
ZONA5		equ 0F660h
ZONA5_LARGO	equ 132
ZONA6		equ 0FBDAh
ZONA6_LARGO	equ 110
	org ZONA5
FACIL:		db 0			; dificultad: 0 normal, 1 «ten piedad»
; ENCOLA (salto puesto en VUELCA_T.manda mientras vuelca VUELCA_SPR2): HL = direccion de VRAM (con el
; bit de escritura), DE = patron, IY = hueco libre de la cola. La pila es la lista: sin CALL ni PUSH.
; v1.20: a la cola (que se manda con los sprites, al empezar el cuadro) van solo las casillas de la caja de
; Humphrey (limites que escribe MAPA_F en .r0, .rn, .c0 y .cn) y las de la columna que entra. Las demas
; (enemigos, baldosas animadas, marcas) se mandan ya: no tienen que coincidir con ningun sprite, y asi la
; cola nunca se llena ni se alarga (en las fases con muchas baldosas animadas pasaba de 126 casillas: lo que
; no cabia iba directo, la silueta incluida, antes que su sprite, y la cola tardaba varios cuadros en
; salir). Con esto sobran COLA_PRE y H3_PRIMERO (v1.18e).
ENCOLA:
	ld (.hl+1),hl
	ld a,(ROFF8)
	neg
	add a,l
	rrca
	rrca
	rrca
	and 1Fh
	ld l,a				; L = columna de pantalla
	ld a,h
	and 1Fh				; fila
.r0:	sub 0
.rn:	cp 0
	jp nc,ENCOLA_F
	ld a,l
.c0:	sub 0
.cn:	cp 0
	jp nc,ENCOLA_F
.hl:	ld hl,0
	ld (iy+0),l
	ld (iy+1),h
	ld (iy+2),e
	ld (iy+3),d
	inc iy
	inc iy
	inc iy
	inc iy
	ld a,(COLA_N)
	dec a
	ld (COLA_N),a
	jr z,.llena
.sigue:
	ld a,l				; como los 8 INC L del envio directo (Z si da la vuelta)
	add a,8
	ld l,a
	jp VUELCA_T.tras
.llena:
	ld a,(COLA_S)
	or a
	jp nz,COLA_TOPE
	inc a
	ld (COLA_S),a
	ld (iy+1),a			; H = 1: la cola sigue en COLA2
	ld iy,COLA2
	ld a,COLA2_N
	ld (COLA_N),a
	jr .sigue
CARGA_V:				; v1.19: de la RAM de la pagina 0 (3000h): 1C00h es la segunda tabla de nombres
	di
	call P0_RAM
	ld hl,3000h
	ld de,8300h
	ld bc,ZONA_V_LARGO
	ldir
	call P0_ROM
	ei
	ret
FIN_Z9:
	ASSERT FIN_Z9 <= ZONA5+ZONA5_LARGO
	ASSERT HIGH REQ == HIGH (REQ+MAX_FIG*8)

	org ZONA6
; NT_YA2 (VUELCA_SPR2): IXL = casillas de la cola que caben con OUTI en el retrazado: 80 a 50 Hz y 40 a
; 60 Hz; si ademas se escribe la tabla de nombres (paso de scroll), ninguna (no queda retrazado).
NT_YA2:
	ld a,(RITMO)
	cp 9
	ld bc,(80 << 8) | 0
	jr c,.p
	ld bc,(40 << 8) | 0
.p:
	ld a,(ROFF8)
	ld hl,NT_ROFF8
	cp (hl)
	ld a,b
	jr z,.q
	ld a,c
.q:
	ld ixl,a
	call SAT_AB
	jp NT_YA
; SAT_AB (v1.17e): las dos tablas de sprites ya estan al dia (A recien escrita; B en SPR_ENVIA_B): la
; interrupcion ya puede alternarlas
SAT_AB:
	ld a,36h
	ld (SAT2),a
	ret
; MOSCAS_G (BUCLE, 7B2Fh): en «ten piedad», sin moscas hasta la fase 10
MOSCAS_G:
	ld a,(FACIL)
	or a
	jp z,MUEVE_MOSCAS
	ld a,(FASE)
	cp 24				; (v1.22: sin moscas hasta la fase 25; antes, hasta la 10)
	ret c
	jp MUEVE_MOSCAS
; PREP_G (EMPIEZA_FASE, 7A86h): en «ten piedad», un enemigo menos en las fases 1-5 (ZONA_V)
PREP_G:
	call PREPARA_GRAFICOS
	call CARGA_W
	jp COLORES
; CARGA_V: el codigo de ZONA_V (menu y dificultad) a 8300h
; CARGA_W (v1.15): el codigo de empezar fase (ZONA_W), de la VRAM (1F00h) a 8300h
CARGA_W:
	ld hl,1F00h
	ld bc,ZONA_W_LARGO
.va:
	ld de,8300h
	jp LDIRMV
; ASISTE2 (v1.10, de A_COMUN): en el aire, la recolocacion para girar se hace dos veces por vuelta
; (8 px en vez de 4): el salto dura pocas vueltas y no le daba tiempo. ASISTE vuelve a mirar cuanto
; falta cada vez, asi que no se pasa de la casilla.
ASISTE2:
	push hl
	call ASISTE
	pop hl
	ld a,(FASE_SALTO)
	or a
	jr nz,.otra
; v1.17h: tambien dos veces cuando lo que se recoloca es la X (se pedia subir o bajar: C impar, ver
; A_ABAJO/A_ARRIBA). Con un solo paso de 4 px Humphrey quedaba una vuelta a media casilla de 8 px con la
; figura de frente o de espaldas, que no tienen copias corridas (solo la de lado las tiene): DIBUJA_FIGURA
; sumaba el desplazamiento de cuadro (7563h-757Dh) a la figura 2 y salia medio Humphrey de cada una de
; dos figuras vecinas (B82Ch, 4 columnas; grabacion de Ruben). De 8 en 8 la X sigue alineada.
	bit 0,c
.otra:
	jp nz,ASISTE
	ret				; (A = 0, Z, como ASISTE)

; MENU_S (PANTALLA_MENU, 4A78h): opcion D del menu
MENU_S:
	call CARGA_V
	call CUR_PAT			; v1.27: la flecha del cursor
	jp MENU_X
FIN_Z10:
	ASSERT FIN_Z10 <= ZONA6+ZONA6_LARGO

; ZONA_V: codigo que solo hace falta en el menu y al empezar fase. Va en la VRAM (1C00h-1FFFh, libre en
; SCREEN 2; build.py lo mete en la imagen de VRAM) y se trae a 8300h-83FFh (bufer de figuras, libre en
; esos momentos) cuando hace falta.
	org 0EA00h
ZONA_V_ORG:
	disp 8300h
; VIDAS_I (MENU, 79ECh): 5 vidas, u 8 en «ten piedad»
VIDAS_I:
	ld a,(FACIL)
	or a
	ld a,5
	jr z,.n
	ld a,8
.n:
	ld (VIDAS),a
	ret
; MENU_X: «D-DIFICULTAD» (v1.24: fila 8, donde estaba R-REDEFINIR; antes en la 10) y debajo la dificultad elegida.
MENU_X:
	ld b,17
	call TEXTO
	db 16h,08h,05h,10h,07h,5Ch,5Ch,44h,49h,46h,49h,43h,55h,4Ch,54h,41h,44h	; {pos 10,5}{color 7}D-DIFICULTAD
	ld a,(FACIL)
	or a
	jr nz,.f
	ld b,15
	call TEXTO
	db 16h,0Ah,09h,10h,05h,4Eh,4Fh,52h,4Dh,41h,4Ch,5Ch,5Ch,5Ch,5Ch	; {pos 12,7}{color 5}NORMAL
	ret
.f:
	ld b,15
	call TEXTO
	db 16h,0Ah,09h,10h,05h,54h,45h,4Eh,5Ch,50h,49h,45h,44h,41h,44h	; {pos 12,7}{color 5}TEN PIEDAD
	ret
; DIF_X (OPCIONES_MENU, tecla D): cambia la dificultad
DIF_X:
	ld a,(FACIL)
	xor 1
	ld (FACIL),a
	call MENU_X
.s:
	ld a,3
	call SNSMAT
	and 2				; esperar a que se suelte la D
	jr z,.s
	jp 4CD0h
; FASE_X (v1.16b, EMPIEZA_FASE 7A46h, tras CARGA_V): el numero de la fase 4 px mas arriba, centrado con las
; letras grandes de «FASE» (12 px de alto, de la linea 90 a la 101; el numero iba en la fila 12, 96-103).
; Se pinta como siempre y se sube media casilla: en cada casilla (filas 11 y 12, columnas 20 y 21; patrones
; y colores) las 16 lineas giran 4 hacia arriba (las 4 de arriba estan vacias). Bufer en 8000h.
FASE_X:
	ld hl,FASE_MARCADOR
	ld b,2
	call PINTA_CIFRAS
	ld hl,0BA0h			; patrones de la fila 11, columna 20
	call .dos
	ld hl,2BA0h			; sus colores
.dos:	call .una
	ld de,8
	add hl,de			; columna 21
.una:	push hl
	ld de,8000h
	call .lee
	pop hl
	push hl
	inc h				; fila 12
	ld de,8008h
	call .lee
	ld hl,8000h
	ld de,8010h
	ld bc,4
	ldir				; 8004h-8013h = las 16 lineas giradas
	pop de
	push de
	ld hl,8004h
	call .esc
	pop de
	push de
	inc d
	ld hl,800Ch
	call .esc
	pop hl
	ret
.lee:	ld bc,8
	jp LDIRMV
.esc:	ld bc,8
	jp LDIRVM_S
; (v1.17: aqui, en ZONA_V, que sigue cargada desde el menu; antes en ZONA2)
; MOSCAS_INI (en EMPIEZA_PARTIDA, 7A23h, en lugar de LD (VIDAS_INFINITAS),A con A = 0): el juego original
; no devuelve las moscas a su sitio al empezar otra partida; siguen donde estaban y pueden salir las dos
; en la pantalla de salida. Fallo del original; arreglado en la v1.8.
MOSCAS_INI:
	ld (VIDAS_INFINITAS),a
	ld hl,MOSCAS0
	ld de,MOSCAS
	ld bc,12
	ldir
	ret
MOSCAS0:	db 0C0h,00h,80h,22h,00h,26h,00h,06h,0A0h,22h,00h,26h	; como vienen en la imagen (5FA6h)
FIN_ZV:
	ent
ZONA_V_LARGO	equ FIN_ZV-VIDAS_I
	ASSERT ZONA_V_LARGO <= 256

; ZONA_W (v1.15): el codigo de empezar fase, en la VRAM 1F00h (tras la tabla de colores); CARGA_W lo trae
; a 8300h (en vez de ZONA_V, que es la del menu). OJO: 8200h-82FFh no vale: alli estan los datos que el
; juego manda a la VRAM (3700h, colores de la ultima fila) al empezar la partida.
	org 0EB00h
ZONA_W_ORG:
	disp 8300h
; VIDAS_I (MENU, 79ECh): 5 vidas, u 8 en «ten piedad»
VIDAS_I2:			; (copia de VIDAS_I en la misma direccion: 79ECh la llama con cualquiera de las dos cargada)
	ld a,(FACIL)
	or a
	ld a,5
	jr z,.n
	ld a,8
.n:
	ld (VIDAS),a
	ret
; QUITA (tras PREPARA_GRAFICOS, en «ten piedad»): quita enemigos de la fase. v1.22: dos en las fases 1-10 y uno
; en las 11-30 (antes, uno en las fases 1-5). Se quita el que aparece en la zona mas concurrida (el de mayor
; suma de 1 / (distancia + 64) a los demas puntos de aparicion: trabajo/g_spawn.tcl; da los mismos de la
; v1.13 en las fases 1-5) y, en las 10 primeras, tambien el siguiente con la misma cuenta.
QUITA:
	ld a,(FASE)
	cp 30
	ret nc
	ld e,a
	ld d,0
	ld hl,QUITA_T
	add hl,de
	add hl,de
	ld c,(hl)			; C = enemigo que se quita siempre
	inc hl
	ld b,(hl)			; B = el segundo (fases 1-10)
	cp 10
	jr nc,.q
	ld a,b				; dos: primero el de numero mas alto, para que el otro no cambie de sitio
	cp c
	jr c,.cb
	push bc
	ld c,b
	call .q
	pop bc
	jr .q
.cb:
	push bc
	call .q
	pop bc
	ld c,b
.q:
	ld d,0
	ld a,c				; ENEMIGOS: 7 bytes por enemigo, 17 sitios (el ultimo, el FFh)
	add a,a
	add a,a
	add a,a
	sub c
	ld e,a
	ld hl,ENEMIGOS
	add hl,de
	push hl
	ld e,7
	add hl,de
	pop de
	ld a,16
	sub c
	ld b,a				; (16 - k) x 7 bytes
	add a,a
	add a,a
	add a,a
	sub b
	push bc
	ld c,a
	ld b,0
	ldir
	pop bc
	ld a,c				; puntos de aparicion: 3 bytes, 16 sitios
	add a,a
	add a,c
	ld e,a
	ld d,0
	ld hl,D_60A9
	add hl,de
	push hl
	ld e,3
	add hl,de
	pop de
	ld a,15
	sub c
	ld b,a
	add a,a
	add a,b
	ld c,a
	ld b,0
	ret z
	ldir
	ret
QUITA_T:
	db 2,5, 2,7, 3,1, 4,3, 4,3, 0,5, 3,7, 5,8, 2,5, 2,4	; fases 1-10
	db 2,3, 1,4, 5,3, 2,5, 4,6, 3,6, 2,8, 5,4, 5,1, 8,7	; fases 11-20
	db 0,6, 7,10, 3,1, 3,2, 7,8, 7,4, 5,9, 6,5, 5,1, 9,6	; fases 21-30
; COLORES (de PREP_G): colores y disposiciones de las 4 copias de la fase en la tabla de la VRAM (21
; entradas cada copia, a partir de la 396): el color de su tipo (entrada 9 * tipo) y las disposiciones
; de sus 4 cuadros (entradas 9 * tipo + 2, 3, 6, 7; build.py) en las entradas 1, 5, 11 y 16 de la copia,
; detras de las de sus punteros (+0, +90h, +150h, +1E0h). Despues, QUITA en «ten piedad».
COLORES:				; (v1.19, solo Humphrey con sprites: sin tabla de colores en 1D00h)
	ld a,(FACIL)
	or a
	ret z
	jp QUITA
DISPO:	db 2,1, 3,5, 6,11, 7,16, 0
FIN_ZW:
	ent
ZONA_W_LARGO	equ FIN_ZW-VIDAS_I2
	ASSERT VIDAS_I2 == VIDAS_I
	ASSERT ZONA_W_LARGO <= 256

; ZONA_P (v1.15): en la zona de la pila que nunca se usa (en el arranque desde cinta aqui estaba el
; cargador; pila minima medida 87F0h en HB-F900).
	org 8790h
; PUBLICA (v1.18e, de VUELCA_SPR2, recien llegado el aviso de cuadro): lo que tiene que cambiar a la vez.
; - Normal: sprites, casillas de Humphrey (H3_PRIMERO, en NT_YA2) y, si hay paso de scroll, la tabla de
;   nombres fila a fila por delante del barrido (a 50 Hz llega: 7,7 ms de retrazado y 0,68 ms por fila).
; - Paso de scroll a 60 Hz: el retrazado dura 4,5 ms y la tabla de nombres (14 ms) no puede ir por delante
;   del barrido en toda la pantalla: de media pantalla para abajo salia un cuadro tarde, con los sprites ya
;   movidos. Ahora se espera a que empiece la imagen y se escribe todo por DETRAS del barrido: tabla de
;   nombres (acaba con el barrido ya en el borde de abajo), sprites y casillas de Humphrey. Todo aparece
;   junto en el cuadro siguiente.
PUBLICA:
	call SAT_PON
	ld a,(FLIP)			; v1.19: paso de scroll: la otra tabla de nombres ya esta escrita
	or a
	jr z,.nf
	xor a
	ld (FLIP),a
	ld a,(NT_HI)
	xor 04h
	ld (NT_HI),a
	and 3Fh
	rrca
	rrca
	out (99h),a			; R#2 = 06h (1800h) o 07h (1C00h)
	ld a,82h
	out (99h),a
	ld a,(ROFF8)
	ld (NT_ROFF8),a
.nf:
	ld a,(RITMO)			; casillas de la cola con OUTI seguidos (las que caben en el retrazado):
	cp 9				; 70 a 50 Hz y 34 a 60 Hz (v1.19: el salto a la pagina 0 y el JR de VACIA2
	ld bc,(70 << 8) | 0		; cuestan; con 80 se perdian bytes en las ultimas); con columna que
	jr c,.p				; entra, 0 (v1.19c: va entera primero y llena el retrazado)
	ld bc,(34 << 8) | 0
.p:
	ld a,(ENTRA)
	inc a
	ld a,b
	jr z,.q
	ld a,c
.q:
	ld ixl,a
	jp SAT_AB
; CAMBIA3 (de CAMBIA2): 750Fh = 01h (NORMAL, E = 15h) o FFh (RECORTE, E = 16h)
CAMBIA3:
	ld a,e
	rra
	ccf
	sbc a,a
	or 1
	ld (750Fh),a
	jp PON4
FIN_ZP:
	ASSERT FIN_ZP <= 87E0h		; (pila minima medida 87F0h)

