; Humphrey (c) 1988 Zigurat Software / Made in Spain. Programa y graficos: J. Granados.
; Desensamblado de la imagen 4000h-E28Fh cargada por la cinta original (bloque 7 de la .cas).
; Generado por herramientas/traza.py con notas.txt (codigo propio, 5-11-2026).
; Ensamblar: sjasmplus humphrey.asm  -> humphrey.bin identico al bloque de la cinta.
	IFNDEF TURBO
	output "humphrey.bin"
	ENDIF
	org 4000h
V_E292	equ 0E292h
V_E330	equ 0E330h
V_E334	equ 0E334h
V_ED60	equ 0ED60h
V_F260	equ 0F260h
V_F267	equ 0F267h
FILVRM	equ 00056h
LDIRMV	equ 00059h
LDIRVM	equ 0005Ch
GICINI	equ 00090h
WRTPSG	equ 00093h
RDPSG	equ 00096h
GTSTCK	equ 000D5h
GTTRIG	equ 000D8h
SNSMAT	equ 00141h
;------------------------------------------------------------------------------------------
; Punto de entrada: el cargador "todo" salta aqui (JP 4000h) con la pagina 0 en BIOS y 4000h-E28Fh en RAM.
INICIO:
	jp ARRANQUE               ; 4000  C3 8D 79
PIDE_EFECTO:
	ld c,a                    ; 4003  4F
	ld a,(EFECTO_PEDIDO)      ; 4004  3A 48 67
	cp c                      ; 4007  B9
	ret c                     ; 4008  D8
	ld a,c                    ; 4009  79
	ld (EFECTO_PEDIDO),a      ; 400A  32 48 67
	ret                       ; 400D  C9
;------------------------------------------------------------------------------------------
; EFECTO: si hay un efecto pedido en 6748h (4003h guarda el de numero mas bajo) lo lanza con la tabla 4026h.
EFECTO:
	ld a,(EFECTO_PEDIDO)      ; 400E  3A 48 67
	cp 0FFh                   ; 4011  FE FF
	ret z                     ; 4013  C8
	ld l,a                    ; 4014  6F
	ld h,00h                  ; 4015  26 00
	add hl,hl                 ; 4017  29
	ld de,TABLA_EFECTOS       ; 4018  11 26 40
	add hl,de                 ; 401B  19
	ld a,0FFh                 ; 401C  3E FF
	ld (EFECTO_PEDIDO),a      ; 401E  32 48 67
	ld a,(hl)                 ; 4021  7E
	inc hl                    ; 4022  23
	ld h,(hl)                 ; 4023  66
	ld l,a                    ; 4024  6F
	jp (hl)                   ; 4025  E9
TABLA_EFECTOS:
	dw L_405F                 ; 4026
	dw L_407D                 ; 4028
	dw L_4036                 ; 402A
	dw L_40EC                 ; 402C
	dw L_40A7                 ; 402E
	dw L_40C9                 ; 4030
	dw L_410F                 ; 4032
	dw L_4096                 ; 4034
L_4036:
	ld hl,D_4057              ; 4036  21 57 40
	ld b,06h                  ; 4039  06 06
;------------------------------------------------------------------------------------------
; ESCRIBE_PSG: escribe los registros B..13 del PSG con los bytes de HL (en el 7 respeta los bits de E/S).
ESCRIBE_PSG:
	ld e,(hl)                 ; 403B  5E
	ld a,b                    ; 403C  78
	push bc                   ; 403D  C5
	cp 07h                    ; 403E  FE 07
	jr nz,L_404B              ; 4040  20 09
	call RDPSG                ; 4042  CD 96 00
	and 0C0h                  ; 4045  E6 C0
	or e                      ; 4047  B3
	ld e,a                    ; 4048  5F
	ld a,07h                  ; 4049  3E 07
L_404B:
	call WRTPSG               ; 404B  CD 93 00
	pop bc                    ; 404E  C1
	inc hl                    ; 404F  23
	inc b                     ; 4050  04
	ld a,b                    ; 4051  78
	cp 0Eh                    ; 4052  FE 0E
	jr nz,ESCRIBE_PSG         ; 4054  20 E5
	ret                       ; 4056  C9
D_4057:
	db 0Fh,07h,10h,10h,10h,00h,08h,09h	; 4057 ........
L_405F:
	ld hl,D_4066              ; 405F  21 66 40
	ld b,06h                  ; 4062  06 06
	jr ESCRIBE_PSG            ; 4064  18 D5
D_4066:
	db 1Eh,07h,10h,10h,10h,00h,20h,00h,21h,75h,40h,06h,06h,18h,0C6h,0Fh	; 4066 ...... .!u@.....
	db 07h,10h,10h,10h,00h,10h,00h	; 4076 .......
L_407D:
	ld hl,D_408E              ; 407D  21 8E 40
	ld b,06h                  ; 4080  06 06
	call ESCRIBE_PSG          ; 4082  CD 3B 40
	ld bc,L_4E20              ; 4085  01 20 4E
L_4088:
	dec bc                    ; 4088  0B
	inc b                     ; 4089  04
	djnz L_4088               ; 408A  10 FC
	jr L_405F                 ; 408C  18 D1
D_408E:
	db 1Eh,07h,10h,10h,10h,00h,08h,0Fh	; 408E ........
L_4096:
	ld hl,D_409D              ; 4096  21 9D 40
	ld b,04h                  ; 4099  06 04
	jr ESCRIBE_PSG            ; 409B  18 9E
D_409D:
	db 64h,08h,0Ch,1Bh,00h,00h,10h,00h,03h,09h	; 409D d.........
L_40A7:
	ld hl,D_40BF              ; 40A7  21 BF 40
	ld (hl),97h               ; 40AA  36 97
	ld b,64h                  ; 40AC  06 64
L_40AE:
	push bc                   ; 40AE  C5
	ld hl,D_40BF              ; 40AF  21 BF 40
	dec (hl)                  ; 40B2  35
	ld b,04h                  ; 40B3  06 04
	call ESCRIBE_PSG          ; 40B5  CD 3B 40
	pop bc                    ; 40B8  C1
	djnz L_40AE               ; 40B9  10 F3
	call GICINI               ; 40BB  CD 90 00
	ret                       ; 40BE  C9
D_40BF:
	db 32h,00h,00h,3Bh,00h,00h,0Dh,00h,00h,00h	; 40BF 2..;......
L_40C9:
	ld hl,D_40E2              ; 40C9  21 E2 40
	ld (hl),0FFh              ; 40CC  36 FF
	ld b,7Dh                  ; 40CE  06 7D
L_40D0:
	push bc                   ; 40D0  C5
	ld hl,D_40E2              ; 40D1  21 E2 40
	dec (hl)                  ; 40D4  35
	dec (hl)                  ; 40D5  35
	ld b,04h                  ; 40D6  06 04
	call ESCRIBE_PSG          ; 40D8  CD 3B 40
	pop bc                    ; 40DB  C1
	djnz L_40D0               ; 40DC  10 F2
	call GICINI               ; 40DE  CD 90 00
	ret                       ; 40E1  C9
D_40E2:
	db 32h,00h,00h,3Bh,00h,00h,0Dh,00h,00h,00h	; 40E2 2..;......
L_40EC:
	ld hl,D_4105              ; 40EC  21 05 41
	ld (hl),00h               ; 40EF  36 00
	ld b,7Dh                  ; 40F1  06 7D
L_40F3:
	push bc                   ; 40F3  C5
	ld hl,D_4105              ; 40F4  21 05 41
	inc (hl)                  ; 40F7  34
	inc (hl)                  ; 40F8  34
	ld b,04h                  ; 40F9  06 04
	call ESCRIBE_PSG          ; 40FB  CD 3B 40
	pop bc                    ; 40FE  C1
	djnz L_40F3               ; 40FF  10 F2
	call GICINI               ; 4101  CD 90 00
	ret                       ; 4104  C9
D_4105:
	db 32h,00h,00h,3Bh,00h,00h,0Dh,00h,00h,00h	; 4105 2..;......
L_410F:
	ld hl,D_412E              ; 410F  21 2E 41
	ld (hl),0C8h              ; 4112  36 C8
	ld b,0AAh                 ; 4114  06 AA
L_4116:
	push bc                   ; 4116  C5
	ld hl,D_412E              ; 4117  21 2E 41
	dec (hl)                  ; 411A  35
	ld a,(hl)                 ; 411B  7E
	cp 32h                    ; 411C  FE 32
	jr nc,L_4122              ; 411E  30 02
	ld (hl),32h               ; 4120  36 32
L_4122:
	ld b,04h                  ; 4122  06 04
	call ESCRIBE_PSG          ; 4124  CD 3B 40
	pop bc                    ; 4127  C1
	djnz L_4116               ; 4128  10 EC
	call GICINI               ; 412A  CD 90 00
	ret                       ; 412D  C9
D_412E:
	db 32h,00h,00h,3Bh,00h,00h,0Dh,00h,00h,00h	; 412E 2..;......
;------------------------------------------------------------------------------------------
; MUSICA_HASTA_TECLA: toca la melodia de 4D2Eh hasta que se pulsa una tecla o se acaba.
MUSICA_HASTA_TECLA:
	ld b,09h                  ; 4138  06 09
L_413A:
	ld a,b                    ; 413A  78
	call SNSMAT               ; 413B  CD 41 01
	cp 0FFh                   ; 413E  FE FF
	jr nz,MUSICA_HASTA_TECLA  ; 4140  20 F6
	djnz L_413A               ; 4142  10 F6
L_4144:
	ld b,09h                  ; 4144  06 09
L_4146:
	ld a,b                    ; 4146  78
	call SNSMAT               ; 4147  CD 41 01
	cp 0FFh                   ; 414A  FE FF
	jr nz,L_4155              ; 414C  20 07
	djnz L_4146               ; 414E  10 F6
	call MUSICA               ; 4150  CD 5D 41
	jr nz,L_4144              ; 4153  20 EF
L_4155:
	xor a                     ; 4155  AF
	ld (D_42EB),a             ; 4156  32 EB 42
	call GICINI               ; 4159  CD 90 00
	ret                       ; 415C  C9
;------------------------------------------------------------------------------------------
; MUSICA: reproductor de 3 voces; las melodias son tablas de punteros (44B1h, 44C3h, 44D5h).
MUSICA:
	ld a,(D_42EB)             ; 415D  3A EB 42
	and a                     ; 4160  A7
	ld ix,(D_42EC)            ; 4161  DD 2A EC 42
	jp nz,L_4227              ; 4165  C2 27 42
	ld a,01h                  ; 4168  3E 01
	ld (D_42EB),a             ; 416A  32 EB 42
	ld hl,(MELODIA)           ; 416D  2A 2E 4D
	ld de,D_445B              ; 4170  11 5B 44
	ld bc,0012h               ; 4173  01 12 00
	ldir                      ; 4176  ED B0
	call GICINI               ; 4178  CD 90 00
	ld a,07h                  ; 417B  3E 07
	ld (D_445A),a             ; 417D  32 5A 44
	ld iy,D_4427              ; 4180  FD 21 27 44
	ld ix,D_445B              ; 4184  DD 21 5B 44
	ld b,03h                  ; 4188  06 03
L_418A:
	ld l,(ix+0)               ; 418A  DD 6E 00
	ld h,(ix+1)               ; 418D  DD 66 01
	ld (iy+0),l               ; 4190  FD 75 00
	ld (iy+1),h               ; 4193  FD 74 01
	push hl                   ; 4196  E5
	ex (sp),ix                ; 4197  DD E3
	ld a,(ix+1)               ; 4199  DD 7E 01
	ld (iy+2),a               ; 419C  FD 77 02
	ld (iy+10),00h            ; 419F  FD 36 0A 00
	ld a,(ix+0)               ; 41A3  DD 7E 00
	call NOTA                 ; 41A6  CD A1 43
	ld (iy+8),e               ; 41A9  FD 73 08
	ld (iy+9),d               ; 41AC  FD 72 09
	pop ix                    ; 41AF  DD E1
	inc ix                    ; 41B1  DD 23
	inc ix                    ; 41B3  DD 23
	ld de,0011h               ; 41B5  11 11 00
	add iy,de                 ; 41B8  FD 19
	djnz L_418A               ; 41BA  10 CE
	ld ix,D_4434              ; 41BC  DD 21 34 44
	ld iy,D_4461              ; 41C0  FD 21 61 44
	ld b,03h                  ; 41C4  06 03
L_41C6:
	ld c,02h                  ; 41C6  0E 02
L_41C8:
	ld l,(iy+0)               ; 41C8  FD 6E 00
	ld h,(iy+1)               ; 41CB  FD 66 01
	ld (ix+0),l               ; 41CE  DD 75 00
	ld (ix+1),h               ; 41D1  DD 74 01
	push ix                   ; 41D4  DD E5
	ld de,0FFF7h              ; 41D6  11 F7 FF
	add ix,de                 ; 41D9  DD 19
	ld (ix+0),l               ; 41DB  DD 75 00
	ld (ix+1),h               ; 41DE  DD 74 01
	pop ix                    ; 41E1  DD E1
	inc iy                    ; 41E3  FD 23
	inc iy                    ; 41E5  FD 23
	inc ix                    ; 41E7  DD 23
	inc ix                    ; 41E9  DD 23
	dec c                     ; 41EB  0D
	jr nz,L_41C8              ; 41EC  20 DA
	ld de,000Dh               ; 41EE  11 0D 00
	add ix,de                 ; 41F1  DD 19
	djnz L_41C6               ; 41F3  10 D1
	ld b,03h                  ; 41F5  06 03
	ld ix,D_4432              ; 41F7  DD 21 32 44
L_41FB:
	ld h,(ix+3)               ; 41FB  DD 66 03
	ld l,(ix+2)               ; 41FE  DD 6E 02
	ld a,(hl)                 ; 4201  7E
	inc a                     ; 4202  3C
	ld (ix+0),a               ; 4203  DD 77 00
	ld h,(ix+5)               ; 4206  DD 66 05
	ld l,(ix+4)               ; 4209  DD 6E 04
	ld a,(hl)                 ; 420C  7E
	inc a                     ; 420D  3C
	ld (ix+1),a               ; 420E  DD 77 01
	ld de,0011h               ; 4211  11 11 00
	add ix,de                 ; 4214  DD 19
	djnz L_41FB               ; 4216  10 E3
	ld ix,D_4427              ; 4218  DD 21 27 44
	ld a,38h                  ; 421C  3E 38
	ld (DATOS_MUSICA),a       ; 421E  32 AE 43
	ld e,a                    ; 4221  5F
	ld a,07h                  ; 4222  3E 07
	call WRTPSG               ; 4224  CD 93 00
L_4227:
	ld l,(ix+0)               ; 4227  DD 6E 00
	ld h,(ix+1)               ; 422A  DD 66 01
	push hl                   ; 422D  E5
	pop iy                    ; 422E  FD E1
	ld a,(ix+2)               ; 4230  DD 7E 02
	dec a                     ; 4233  3D
	ld (ix+2),a               ; 4234  DD 77 02
	jp nz,L_42EE              ; 4237  C2 EE 42
	ld de,0002h               ; 423A  11 02 00
	add iy,de                 ; 423D  FD 19
	ld a,(iy+0)               ; 423F  FD 7E 00
	cp 0FFh                   ; 4242  FE FF
	jr nz,L_4258              ; 4244  20 12
	ld a,(D_445A)             ; 4246  3A 5A 44
	and (ix+3)                ; 4249  DD A6 03
	ld (D_445A),a             ; 424C  32 5A 44
	ld a,(ix+3)               ; 424F  DD 7E 03
	ld (ix+2),01h             ; 4252  DD 36 02 01
	jr L_42B4                 ; 4256  18 5C
L_4258:
	push iy                   ; 4258  FD E5
	pop hl                    ; 425A  E1
	ld (ix+0),l               ; 425B  DD 75 00
	ld (ix+1),h               ; 425E  DD 74 01
	ld a,(iy+1)               ; 4261  FD 7E 01
	ld (ix+2),a               ; 4264  DD 77 02
	ld a,(iy+0)               ; 4267  FD 7E 00
	call NOTA                 ; 426A  CD A1 43
	ld (ix+8),e               ; 426D  DD 73 08
	ld (ix+9),d               ; 4270  DD 72 09
	ld (ix+10),00h            ; 4273  DD 36 0A 00
	push iy                   ; 4277  FD E5
	ld b,02h                  ; 4279  06 02
	ld a,04h                  ; 427B  3E 04
L_427D:
	ld (D_44E7),a             ; 427D  32 E7 44
	call L_435F               ; 4280  CD 5F 43
	inc a                     ; 4283  3C
	call L_439D               ; 4284  CD 9D 43
	ld a,06h                  ; 4287  3E 06
	djnz L_427D               ; 4289  10 F2
	pop iy                    ; 428B  FD E1
	jr L_42C5                 ; 428D  18 36
L_428F:
	ld a,(ix+3)               ; 428F  DD 7E 03
	xor 07h                   ; 4292  EE 07
	and 0FEh                  ; 4294  E6 FE
	push af                   ; 4296  F5
	inc a                     ; 4297  3C
	srl a                     ; 4298  CB 3F
	add a,08h                 ; 429A  C6 08
	ld e,(ix+10)              ; 429C  DD 5E 0A
	call WRTPSG               ; 429F  CD 93 00
	pop af                    ; 42A2  F1
	push af                   ; 42A3  F5
	ld e,(ix+8)               ; 42A4  DD 5E 08
	call WRTPSG               ; 42A7  CD 93 00
	pop af                    ; 42AA  F1
	inc a                     ; 42AB  3C
	ld e,(ix+9)               ; 42AC  DD 5E 09
	call WRTPSG               ; 42AF  CD 93 00
	jr L_42C5                 ; 42B2  18 11
L_42B4:
	cpl                       ; 42B4  2F
	and 07h                   ; 42B5  E6 07
	ld c,a                    ; 42B7  4F
	ld a,(DATOS_MUSICA)       ; 42B8  3A AE 43
	or c                      ; 42BB  B1
	ld (DATOS_MUSICA),a       ; 42BC  32 AE 43
	ld e,a                    ; 42BF  5F
	ld a,07h                  ; 42C0  3E 07
	call WRTPSG               ; 42C2  CD 93 00
L_42C5:
	ld a,(ix+3)               ; 42C5  DD 7E 03
	cp 03h                    ; 42C8  FE 03
	jr nz,L_42D2              ; 42CA  20 06
	ld ix,D_4427              ; 42CC  DD 21 27 44
	jr L_42D7                 ; 42D0  18 05
L_42D2:
	ld de,0011h               ; 42D2  11 11 00
	add ix,de                 ; 42D5  DD 19
L_42D7:
	ld bc,0190h               ; 42D7  01 90 01
L_42DA:
	dec bc                    ; 42DA  0B
	inc b                     ; 42DB  04
	djnz L_42DA               ; 42DC  10 FC
	ld (D_42EC),ix            ; 42DE  DD 22 EC 42
	ld a,(D_445A)             ; 42E2  3A 5A 44
	and a                     ; 42E5  A7
	ret nz                    ; 42E6  C0
	ld (D_42EB),a             ; 42E7  32 EB 42
	ret                       ; 42EA  C9
D_42EB:
	db 00h	; 42EB .
D_42EC:
	db 00h,00h	; 42EC ..
L_42EE:
	ld a,(iy+0)               ; 42EE  FD 7E 00
	cp 0FEh                   ; 42F1  FE FE
	jr nz,L_42FC              ; 42F3  20 07
	ld (ix+10),00h            ; 42F5  DD 36 0A 00
	jp L_428F                 ; 42F9  C3 8F 42
L_42FC:
	push iy                   ; 42FC  FD E5
	ld h,(ix+5)               ; 42FE  DD 66 05
	ld l,(ix+4)               ; 4301  DD 6E 04
	push hl                   ; 4304  E5
	pop iy                    ; 4305  FD E1
	ld a,(ix+11)              ; 4307  DD 7E 0B
	dec a                     ; 430A  3D
	ld (ix+11),a              ; 430B  DD 77 0B
	jr nz,L_4318              ; 430E  20 08
	ld a,04h                  ; 4310  3E 04
	ld (D_44E7),a             ; 4312  32 E7 44
	call L_4358               ; 4315  CD 58 43
L_4318:
	ld l,(ix+8)               ; 4318  DD 6E 08
	ld h,(ix+9)               ; 431B  DD 66 09
	ld e,(iy+1)               ; 431E  FD 5E 01
	ld d,00h                  ; 4321  16 00
	bit 7,e                   ; 4323  CB 7B
	jr z,L_4329               ; 4325  28 02
	ld d,0FFh                 ; 4327  16 FF
L_4329:
	add hl,de                 ; 4329  19
	ld (ix+8),l               ; 432A  DD 75 08
	ld (ix+9),h               ; 432D  DD 74 09
	ld h,(ix+7)               ; 4330  DD 66 07
	ld l,(ix+6)               ; 4333  DD 6E 06
	push hl                   ; 4336  E5
	pop iy                    ; 4337  FD E1
	ld a,(ix+12)              ; 4339  DD 7E 0C
	dec a                     ; 433C  3D
	ld (ix+12),a              ; 433D  DD 77 0C
	jr nz,L_434A              ; 4340  20 08
	ld a,06h                  ; 4342  3E 06
	ld (D_44E7),a             ; 4344  32 E7 44
	call L_4358               ; 4347  CD 58 43
L_434A:
	ld a,(ix+10)              ; 434A  DD 7E 0A
	add a,(iy+1)              ; 434D  FD 86 01
	ld (ix+10),a              ; 4350  DD 77 0A
	pop iy                    ; 4353  FD E1
	jp L_428F                 ; 4355  C3 8F 42
L_4358:
	ld a,(iy+2)               ; 4358  FD 7E 02
	cp 0FFh                   ; 435B  FE FF
	jr nz,L_4376              ; 435D  20 17
L_435F:
	ld a,(D_44E7)             ; 435F  3A E7 44
	add a,09h                 ; 4362  C6 09
	ld (D_4369),a             ; 4364  32 69 43
	ld l,(ix+13)              ; 4367  DD 6E 0D
	inc a                     ; 436A  3C
	ld (D_4370),a             ; 436B  32 70 43
	ld h,(ix+14)              ; 436E  DD 66 0E
	push hl                   ; 4371  E5
	pop iy                    ; 4372  FD E1
	jr L_437D                 ; 4374  18 07
L_4376:
	inc iy                    ; 4376  FD 23
	inc iy                    ; 4378  FD 23
	push iy                   ; 437A  FD E5
	pop hl                    ; 437C  E1
L_437D:
	ld a,(D_44E7)             ; 437D  3A E7 44
	ld (D_4385),a             ; 4380  32 85 43
	ld (ix+4),l               ; 4383  DD 75 04
	inc a                     ; 4386  3C
	ld (D_438C),a             ; 4387  32 8C 43
	ld (ix+5),h               ; 438A  DD 74 05
	ld c,a                    ; 438D  4F
	bit 1,a                   ; 438E  CB 4F
	jr nz,L_4394              ; 4390  20 02
	xor 01h                   ; 4392  EE 01
L_4394:
	xor 02h                   ; 4394  EE 02
	add a,c                   ; 4396  81
	ld (D_439F),a             ; 4397  32 9F 43
	ld a,(iy+0)               ; 439A  FD 7E 00
L_439D:
	ld (ix+11),a              ; 439D  DD 77 0B
	ret                       ; 43A0  C9
NOTA:
	ld hl,D_43AF              ; 43A1  21 AF 43
	sla a                     ; 43A4  CB 27
	ld e,a                    ; 43A6  5F
	ld d,00h                  ; 43A7  16 00
	add hl,de                 ; 43A9  19
	ld e,(hl)                 ; 43AA  5E
	inc hl                    ; 43AB  23
	ld d,(hl)                 ; 43AC  56
	ret                       ; 43AD  C9
DATOS_MUSICA:
	db 00h	; 43AE .
D_43AF:
	db 78h,07h,0Ch,07h,0A6h,06h,48h,06h,0ECh,05h,98h,05h,48h,05h,0FCh,04h	; 43AF x.....H.....H...
	db 0B4h,04h,70h,04h,30h,04h,0F4h,03h,0BCh,03h,86h,03h,53h,03h,24h,03h	; 43BF ..p.0.......S.$.
	db 0F6h,02h,0CCh,02h,0A4h,02h,7Eh,02h,5Ah,02h,38h,02h,18h,02h,0FAh,01h	; 43CF ......~.Z.8.....
	db 0DEh,01h,0C3h,01h,0AAh,01h,92h,01h,7Bh,01h,66h,01h,52h,01h,3Fh,01h	; 43DF ........{.f.R.?.
	db 2Dh,01h,1Ch,01h,0Ch,01h,0FDh,00h,0EFh,00h,0E1h,00h,0D5h,00h,0C9h,00h	; 43EF -...............
	db 0BEh,00h,0B3h,00h,0A9h,00h,9Fh,00h,96h,00h,8Eh,00h,86h,00h,7Fh,00h	; 43FF ................
	db 77h,00h,71h,00h,6Ah,00h,64h,00h,5Fh,00h,59h,00h,54h,00h,50h,00h	; 440F w.q.j.d._.Y.T.P.
	db 4Bh,00h,47h,00h,43h,00h,3Fh,00h	; 441F K.G.C.?.
D_4427:
	db 0E8h,44h,00h,06h,00h,00h,00h,00h,00h,00h,00h	; 4427 .D.........
D_4432:
	db 00h,00h	; 4432 ..
D_4434:
	db 6Dh,44h,70h,44h,0FDh,44h,00h,05h,00h,00h,00h,00h,00h,00h,00h,00h	; 4434 mDpD.D..........
	db 00h,6Dh,44h,70h,44h,12h,45h,00h,03h,00h,00h,00h,00h,00h,00h,00h	; 4444 .mDpD.E.........
	db 00h,00h,70h,44h,70h,44h	; 4454 ..pDpD
D_445A:
	db 07h	; 445A .
D_445B:
	db 0E8h,44h,0FDh,44h,12h,45h	; 445B .D.D.E
D_4461:
	db 6Dh,44h,70h,44h,6Dh,44h,70h,44h,6Dh,44h,70h,44h,32h,00h,0FFh,01h	; 4461 mDpDmDpDmDpD2...
	db 0Fh,07h,00h,01h,0FFh,07h,00h,01h,0FFh,07h,00h,01h,0FFh,14h,00h,01h	; 4471 ................
	db 0FFh,14h,00h,01h,0FFh,14h,00h,01h,0FFh,14h,00h,01h,0FFh,14h,00h,01h	; 4481 ................
	db 0FFh,14h,00h,01h,0FFh,14h,00h,01h,0FFh,14h,00h,01h,0FFh,14h,00h,01h	; 4491 ................
	db 0FFh,14h,00h,01h,0FFh,14h,00h,01h,0FFh,14h,00h,01h,0FFh,64h,00h,0FFh	; 44A1 .............d..
D_44B1:
	db 0E8h,44h,0FDh,44h,12h,45h,6Dh,44h,70h,44h,6Dh,44h,70h,44h,6Dh,44h	; 44B1 .D.D.EmDpDmDpDmD
	db 6Dh,44h	; 44C1 mD
D_44C3:
	db 15h,45h,68h,46h,57h,47h,6Dh,44h,70h,44h,6Dh,44h,70h,44h,6Dh,44h	; 44C3 .EhFWGmDpDmDpDmD
	db 70h,44h	; 44D3 pD
D_44D5:
	db 42h,48h,0E1h,48h,58h,49h,6Dh,44h,70h,44h,6Dh,44h,70h,44h,6Dh,44h	; 44D5 BH.HXImDpDmDpDmD
	db 70h,44h	; 44E5 pD
D_44E7:
	db 00h,0Fh,19h,0Eh,19h,0Ch,19h,11h,19h,0Fh,19h,0Eh,19h,13h,19h,11h	; 44E7 ................
	db 19h,0Fh,19h,14h,96h,0FFh,1Bh,19h,1Ah,19h,18h,19h,1Dh,19h,1Bh,19h	; 44F7 ................
	db 1Ah,19h,1Fh,19h,1Dh,19h,1Bh,19h,20h,96h,0FFh,02h,01h,0FFh,27h,32h	; 4507 ........ .....'2
	db 2Ah,32h,25h,4Bh,24h,19h,25h,32h,1Eh,19h,21h,19h,23h,19h,25h,32h	; 4517 *2%K$.%2..!.#.%2
	db 23h,19h,25h,32h,28h,32h,23h,4Bh,22h,19h,23h,32h,1Ch,19h,1Eh,19h	; 4527 #.%2(2#K".#2....
	db 20h,19h,23h,19h,20h,19h,1Ch,19h,1Bh,19h,1Ch,19h,1Eh,19h,20h,19h	; 4537  .#. ......... .
	db 21h,19h,23h,19h,27h,19h,25h,32h,17h,19h,19h,19h,1Bh,32h,21h,19h	; 4547 !.#.'.%2.....2!.
	db 20h,19h,1Eh,19h,1Ch,19h,1Dh,19h,1Eh,19h,1Fh,19h,20h,19h,23h,19h	; 4557  ........... .#.
	db 25h,19h,23h,32h,17h,19h,1Ch,19h,20h,32h,20h,19h,23h,32h,27h,32h	; 4567 %.#2.... 2 .#2'2
	db 2Ah,32h,25h,4Bh,24h,19h,25h,32h,1Eh,19h,21h,19h,23h,19h,25h,32h	; 4577 *2%K$.%2..!.#.%2
	db 23h,19h,25h,32h,28h,32h,23h,4Bh,22h,19h,23h,32h,1Ch,19h,20h,19h	; 4587 #.%2(2#K".#2.. .
	db 23h,32h,23h,32h,25h,32h,1Ch,32h,1Eh,32h,1Fh,32h,20h,32h,23h,64h	; 4597 #2#2%2.2.2.2 2#d
	db 21h,32h,20h,64h,1Eh,64h,1Ch,32h,0FEh,32h,28h,32h,0FEh,32h,20h,32h	; 45A7 !2 d.d.2.2(2.2 2
	db 1Eh,19h,1Ch,19h,20h,32h,1Eh,19h,1Ch,19h,1Eh,19h,1Ch,19h,1Eh,19h	; 45B7 .... 2..........
	db 20h,19h,1Ch,32h,23h,19h,20h,19h,23h,19h,20h,19h,25h,19h,23h,32h	; 45C7  ..2#. .#. .%.#2
	db 20h,19h,1Eh,19h,1Ch,19h,20h,19h,1Ch,32h,23h,64h,1Ch,19h,20h,32h	; 45D7  ..... ..2#d.. 2
	db 1Eh,19h,1Ch,19h,20h,32h,1Eh,19h,1Ch,19h,1Eh,19h,1Ch,19h,1Eh,19h	; 45E7 .... 2..........
	db 20h,19h,1Ch,32h,23h,19h,20h,19h,23h,19h,20h,19h,25h,19h,23h,32h	; 45F7  ..2#. .#. .%.#2
	db 20h,19h,1Eh,19h,1Ch,19h,20h,19h,1Ch,19h,1Eh,32h,1Ch,4Bh,1Ch,19h	; 4607  ..... ....2.K..
	db 20h,32h,1Eh,19h,1Ch,19h,20h,32h,1Eh,19h,1Ch,19h,1Eh,19h,1Ch,19h	; 4617  2.... 2........
	db 1Eh,19h,20h,19h,1Ch,32h,23h,19h,20h,19h,23h,19h,20h,19h,25h,19h	; 4627 .. ..2#. .#. .%.
	db 23h,32h,20h,19h,1Eh,19h,1Ch,19h,20h,19h,1Ch,32h,23h,64h,1Ch,19h	; 4637 #2 ..... ..2#d..
	db 20h,32h,1Eh,19h,1Ch,19h,20h,32h,1Eh,19h,1Ch,19h,1Eh,19h,1Ch,19h	; 4647  2.... 2........
	db 1Eh,19h,20h,19h,1Ch,32h,1Fh,32h,20h,32h,0FEh,64h,23h,32h,28h,32h	; 4657 .. ..2.2 2.d#2(2
	db 0FFh,06h,32h,0FEh,32h,0Bh,32h,0FEh,32h,06h,32h,0FEh,32h,0Bh,32h,0FEh	; 4667 ..2.2.2.2.2.2.2.
	db 32h,04h,32h,0FEh,32h,0Bh,32h,0FEh,32h,04h,32h,0FEh,32h,0Bh,32h,0FEh	; 4677 2.2.2.2.2.2.2.2.
	db 32h,06h,32h,0FEh,32h,0Bh,32h,0FEh,32h,06h,32h,0FEh,32h,0Bh,32h,0FEh	; 4687 2.2.2.2.2.2.2.2.
	db 32h,04h,32h,0FEh,32h,0Bh,32h,0FEh,32h,04h,32h,0FEh,32h,05h,64h,06h	; 4697 2.2.2.2.2.2.2.d.
	db 32h,0FEh,32h,0Bh,32h,0FEh,32h,06h,32h,0FEh,32h,0Bh,32h,0FEh,32h,04h	; 46A7 2.2.2.2.2.2.2.2.
	db 32h,0FEh,32h,0Bh,32h,0FEh,32h,04h,32h,0FEh,32h,08h,32h,0FEh,32h,09h	; 46B7 2.2.2.2.2.2.2.2.
	db 64h,09h,32h,0Ah,32h,0Bh,32h,0Dh,64h,06h,32h,0Bh,64h,0Bh,64h,04h	; 46C7 d.2.2.2.d.2.d.d.
	db 32h,0FEh,32h,04h,32h,0FEh,32h,0Bh,32h,0Bh,32h,0Ah,32h,0Ah,32h,09h	; 46D7 2.2.2.2.2.2.2.2.
	db 32h,09h,32h,08h,32h,08h,32h,04h,32h,10h,32h,04h,32h,10h,32h,06h	; 46E7 2.2.2.2.2.2.2.2.
	db 32h,06h,32h,0Bh,32h,0Bh,32h,0Bh,32h,0Bh,32h,0Ah,32h,0Ah,32h,09h	; 46F7 2.2.2.2.2.2.2.2.
	db 32h,09h,32h,08h,32h,08h,32h,04h,32h,10h,32h,04h,32h,10h,32h,0Bh	; 4707 2.2.2.2.2.2.2.2.
	db 32h,0Bh,32h,10h,32h,10h,32h,0Bh,32h,0Bh,32h,0Ah,32h,0Ah,32h,09h	; 4717 2.2.2.2.2.2.2.2.
	db 32h,09h,32h,08h,32h,08h,32h,04h,32h,10h,32h,04h,32h,10h,32h,06h	; 4727 2.2.2.2.2.2.2.2.
	db 32h,06h,32h,0Bh,32h,0Bh,32h,0Bh,32h,0Bh,32h,0Ah,32h,0Ah,32h,09h	; 4737 2.2.2.2.2.2.2.2.
	db 32h,09h,32h,08h,32h,0Ah,32h,0Bh,32h,0FEh,64h,0Bh,32h,04h,32h,0FFh	; 4747 2.2.2.2.2.d.2.2.
	db 21h,32h,21h,32h,21h,64h,21h,19h,1Bh,19h,1Bh,32h,0FEh,64h,20h,32h	; 4757 !2!2!d!....2.d 2
	db 20h,32h,20h,64h,20h,19h,17h,19h,17h,32h,0FEh,96h,17h,32h,0FEh,32h	; 4767  2 d ....2...2.2
	db 17h,32h,0FEh,32h,15h,32h,0FEh,32h,17h,32h,0FEh,32h,14h,32h,0FEh,32h	; 4777 .2.2.2.2.2.2.2.2
	db 14h,32h,0FEh,32h,14h,32h,1Ah,64h,21h,32h,21h,32h,21h,64h,21h,19h	; 4787 .2.2.2.d!2!2!d!.
	db 1Bh,19h,1Bh,32h,0FEh,64h,20h,32h,20h,32h,20h,64h,20h,19h,17h,19h	; 4797 ...2.d 2 2 d ...
	db 17h,32h,0FEh,32h,1Ch,32h,1Ch,64h,1Ch,32h,1Ch,32h,1Ch,32h,1Dh,64h	; 47A7 .2.2.2.d.2.2.2.d
	db 1Eh,32h,0FEh,32h,1Ch,32h,0FEh,32h,1Bh,32h,10h,32h,0FEh,32h,1Ch,32h	; 47B7 .2.2.2.2.2.2.2.2
	db 0FEh,32h,1Ah,32h,1Ah,32h,19h,32h,19h,32h,18h,32h,18h,32h,17h,32h	; 47C7 .2.2.2.2.2.2.2.2
	db 1Ch,32h,0FEh,32h,17h,32h,0FEh,32h,17h,32h,1Ch,19h,1Ch,32h,1Bh,64h	; 47D7 .2.2.2.2.2...2.d
	db 0FEh,19h,1Ah,32h,1Ah,32h,19h,32h,19h,32h,18h,32h,18h,32h,17h,32h	; 47E7 ...2.2.2.2.2.2.2
	db 1Ch,32h,0FEh,32h,17h,32h,0FEh,32h,17h,32h,17h,32h,1Bh,32h,14h,32h	; 47F7 .2.2.2.2.2.2.2.2
	db 0FEh,32h,1Ah,32h,1Ah,32h,19h,32h,19h,32h,18h,32h,18h,32h,17h,32h	; 4807 .2.2.2.2.2.2.2.2
	db 1Ch,32h,0FEh,32h,17h,32h,0FEh,32h,17h,32h,1Ch,19h,1Ch,32h,1Bh,64h	; 4817 .2.2.2.2.2...2.d
	db 0FEh,19h,1Ah,32h,1Ah,32h,19h,32h,19h,32h,18h,32h,18h,32h,17h,32h	; 4827 ...2.2.2.2.2.2.2
	db 1Ch,32h,1Ch,32h,0FEh,64h,21h,32h,20h,32h,0FFh,17h,32h,1Ch,4Bh,1Ch	; 4837 .2.2.d!2 2..2.K.
	db 19h,1Bh,19h,19h,19h,19h,19h,17h,19h,16h,19h,17h,32h,10h,19h,12h	; 4847 ............2...
	db 19h,13h,19h,14h,32h,19h,4Bh,19h,19h,17h,19h,15h,19h,15h,19h,14h	; 4857 ....2.K.........
	db 19h,13h,19h,14h,32h,14h,19h,15h,19h,17h,19h,19h,19h,1Bh,32h,19h	; 4867 ....2.........2.
	db 32h,12h,19h,14h,19h,15h,19h,17h,19h,19h,32h,17h,32h,17h,19h,19h	; 4877 2.........2.2...
	db 19h,1Ah,19h,1Bh,19h,12h,32h,13h,19h,14h,32h,16h,32h,17h,96h,0FEh	; 4887 ......2...2.2...
	db 32h,17h,32h,1Ch,4Bh,1Ch,19h,1Bh,19h,19h,19h,19h,19h,17h,19h,16h	; 4897 2.2.K...........
	db 19h,17h,32h,10h,19h,12h,19h,13h,19h,14h,32h,19h,4Bh,19h,19h,17h	; 48A7 ..2.......2.K...
	db 19h,15h,19h,15h,19h,14h,19h,13h,19h,14h,32h,14h,19h,15h,19h,17h	; 48B7 ..........2.....
	db 19h,19h,32h,10h,32h,12h,32h,13h,32h,14h,32h,17h,64h,15h,32h,14h	; 48C7 ..2.2.2.2.2.d.2.
	db 64h,12h,64h,10h,32h,17h,32h,17h,64h,0FFh,04h,32h,08h,32h,09h,32h	; 48D7 d.d.2.2.d..2.2.2
	db 0Dh,32h,04h,32h,08h,32h,08h,32h,0FEh,32h,0Dh,32h,10h,32h,06h,32h	; 48E7 .2.2.2.2.2.2.2.2
	db 0Dh,32h,0Dh,32h,10h,32h,10h,32h,0FEh,32h,06h,32h,0Fh,32h,0Bh,32h	; 48F7 .2.2.2.2.2.2.2.2
	db 0Fh,32h,04h,32h,0Bh,32h,08h,32h,07h,32h,06h,32h,0Bh,32h,0Dh,32h	; 4907 .2.2.2.2.2.2.2.2
	db 06h,32h,0Bh,32h,09h,32h,08h,32h,06h,32h,04h,32h,08h,32h,09h,32h	; 4917 .2.2.2.2.2.2.2.2
	db 0Dh,32h,04h,32h,08h,32h,08h,32h,0FEh,32h,0Dh,32h,10h,32h,06h,32h	; 4927 .2.2.2.2.2.2.2.2
	db 0Dh,32h,0Dh,32h,10h,32h,10h,32h,0FEh,32h,09h,32h,0Dh,32h,09h,32h	; 4937 .2.2.2.2.2.2.2.2
	db 0Ah,32h,0Bh,32h,0Dh,64h,06h,32h,0Bh,64h,0Bh,64h,04h,64h,0Bh,64h	; 4947 .2.2.d.2.d.d.d.d
	db 0FFh,14h,32h,14h,4Bh,19h,19h,17h,19h,15h,19h,14h,32h,10h,32h,10h	; 4957 ..2.K.......2.2.
	db 32h,0FEh,64h,14h,64h,12h,32h,0FEh,0C8h,15h,19h,15h,32h,15h,4Bh,0FEh	; 4967 2.d.d.2.....2.K.
	db 96h,14h,19h,14h,32h,14h,4Bh,0FEh,96h,11h,32h,10h,32h,0Fh,32h,0FEh	; 4977 ....2.K...2.2.2.
	db 32h,14h,32h,14h,4Bh,19h,19h,17h,19h,15h,19h,14h,32h,10h,32h,10h	; 4987 2.2.K.......2.2.
	db 32h,0FEh,64h,14h,64h,12h,32h,0FEh,0C8h,0FEh,64h,10h,32h,10h,32h,10h	; 4997 2.d.d.2...d.2.2.
	db 32h,11h,64h,12h,32h,0FEh,32h,10h,32h,0FEh,32h,0Fh,32h,0Bh,64h,15h	; 49A7 2.d.2.2.2.2.2.d.
	db 64h,0FFh	; 49B7 d.
D_49B9:
	db 11h,11h,44h,88h,0DDh,22h,77h,0AAh,0FFh,0B8h,0B8h,0B8h,0B8h,0B8h,0B8h,0B8h	; 49B9 ..D.."w.........
	db 0B8h,0B8h,0B8h,0B8h,0B8h,0B8h,0B8h,0FFh,0AAh,77h,22h,0DDh,88h,44h,11h,11h	; 49C9 .........w"..D..
RAYAS_COLOR:
	ld b,03h                  ; 49D9  06 03
L_49DB:
	ld de,D_49B9              ; 49DB  11 B9 49
	push bc                   ; 49DE  C5
	ld b,20h                  ; 49DF  06 20
L_49E1:
	push bc                   ; 49E1  C5
	ld bc,0008h               ; 49E2  01 08 00
	ld a,(de)                 ; 49E5  1A
	call FILVRM               ; 49E6  CD 56 00
	inc de                    ; 49E9  13
	push de                   ; 49EA  D5
	ld de,0008h               ; 49EB  11 08 00
	add hl,de                 ; 49EE  19
	pop de                    ; 49EF  D1
	pop bc                    ; 49F0  C1
	djnz L_49E1               ; 49F1  10 EE
	pop bc                    ; 49F3  C1
	djnz L_49DB               ; 49F4  10 E5
	ret                       ; 49F6  C9
PANTALLA_MENU:
	ld hl,3500h               ; 49F7  21 00 35
	call RAYAS_COLOR          ; 49FA  CD D9 49
	ld de,V_ED60              ; 49FD  11 60 ED
	ld hl,1500h               ; 4A00  21 00 15
	ld bc,0300h               ; 4A03  01 00 03
	call LDIRMV               ; 4A06  CD 59 00
	ld hl,V_ED60              ; 4A09  21 60 ED
	ld de,0000h               ; 4A0C  11 00 00
	ld bc,0300h               ; 4A0F  01 00 03
	call LDIRVM               ; 4A12  CD 5C 00
	ld hl,2000h               ; 4A15  21 00 20
	call RAYAS_COLOR          ; 4A18  CD D9 49
	ld b,58h                  ; 4A1B  06 58
	call TEXTO                ; 4A1D  CD AA 54
TEXTO_MENU:
	db 16h,04h,05h,10h,05h,54h,5Dh,54h,45h,43h,4Ch,41h,44h,4Fh,16h,06h,05h,10h,07h,4Ah,5Dh,4Ah,4Fh,59h,53h,54h,49h,43h,4Bh,16h,08h,05h,10h,07h,52h,5Dh,52h,45h,44h,45h,46h,49h,4Eh,49h,52h,16h,0Ah,05h,10h,07h,43h,5Dh,43h,55h,52h,53h,4Fh,52h,16h,0Eh,05h,10h,06h,45h,5Dh,45h,4Dh,50h,45h,5Ah,41h,52h,16h,10h,05h,10h,04h,41h,5Dh,52h,45h,45h,4Dh,50h,45h,5Ah,41h,52h	; 4A20 cadena: {pos 4,5}{color 5}T/TECLADO{pos 6,5}{color 7}J/JOYSTICK{pos 8,5}{color 7}R/REDEFINIR{pos 10,5}{color 7}C/CURSOR{pos 14,5}{color 6}E/EMPEZAR{pos 16,5}{color 4}A/REEMPEZAR
	ret                       ; 4A78  C9
MARCA_OPCION:
	ld a,07h                  ; 4A79  3E 07
	ld (D_4A24),a             ; 4A7B  32 24 4A
	ld (D_4A32),a             ; 4A7E  32 32 4A
	ld (D_4A41),a             ; 4A81  32 41 4A
	ld (D_4A51),a             ; 4A84  32 51 4A
	ld a,05h                  ; 4A87  3E 05
	ld (bc),a                 ; 4A89  02
	jp PANTALLA_MENU          ; 4A8A  C3 F7 49
L_4A8D:
	call CALLA                ; 4A8D  CD 27 4D
	ld hl,1000h               ; 4A90  21 00 10
	ld (D_4FD0),hl            ; 4A93  22 D0 4F
	ld a,10h                  ; 4A96  3E 10
	ld (D_4FE2),a             ; 4A98  32 E2 4F
	call MARCO_MENU           ; 4A9B  CD E9 4D
	ld a,01h                  ; 4A9E  3E 01
	ld (D_4AA4),a             ; 4AA0  32 A4 4A
	ret                       ; 4AA3  C9
D_4AA4:
	db 00h	; 4AA4 .
MODO_TECLADO:
	call CALLA                ; 4AA5  CD 27 4D
	ld hl,0400h               ; 4AA8  21 00 04
	ld (D_4FD0),hl            ; 4AAB  22 D0 4F
	ld a,04h                  ; 4AAE  3E 04
	ld (D_4FE2),a             ; 4AB0  32 E2 4F
	call MARCO_MENU           ; 4AB3  CD E9 4D
	call BORRA_PANTALLA       ; 4AB6  CD 98 4D
	call PANTALLA_MENU        ; 4AB9  CD F7 49
	call PON_TECLAS           ; 4ABC  CD FB 4A
	db 20h,04h,10h,04h,40h,02h,40h,04h,01h,08h	; 4ABF teclas (mascara,fila): derecha, izquierda, abajo, arriba, salto
	ld bc,D_4A24              ; 4AC9  01 24 4A
L_4ACC:
	call MARCA_OPCION         ; 4ACC  CD 79 4A
	jp L_4CC6                 ; 4ACF  C3 C6 4C
MODO_CURSORES:
	call CALLA                ; 4AD2  CD 27 4D
	ld hl,0A00h               ; 4AD5  21 00 0A
	ld (D_4FD0),hl            ; 4AD8  22 D0 4F
	ld a,0Ah                  ; 4ADB  3E 0A
	ld (D_4FE2),a             ; 4ADD  32 E2 4F
	call MARCO_MENU           ; 4AE0  CD E9 4D
	call BORRA_PANTALLA       ; 4AE3  CD 98 4D
	call PANTALLA_MENU        ; 4AE6  CD F7 49
	call PON_TECLAS           ; 4AE9  CD FB 4A
	db 80h,08h,10h,08h,40h,08h,20h,08h,01h,08h	; 4AEC teclas (mascara,fila): derecha, izquierda, abajo, arriba, salto
	ld bc,D_4A51              ; 4AF6  01 51 4A
	jr L_4ACC                 ; 4AF9  18 D1
;------------------------------------------------------------------------------------------
; PON_TECLAS: copia los 10 bytes que siguen al CALL (mascara, fila) en las cinco rutinas de teclas.
PON_TECLAS:
	ld ix,L_4B30              ; 4AFB  DD 21 30 4B
	ld b,05h                  ; 4AFF  06 05
L_4B01:
	ld (ix+0),0CDh            ; 4B01  DD 36 00 CD
	ld (ix+1),41h             ; 4B05  DD 36 01 41
	ld (ix+2),01h             ; 4B09  DD 36 02 01
	ld de,0008h               ; 4B0D  11 08 00
	add ix,de                 ; 4B10  DD 19
	djnz L_4B01               ; 4B12  10 ED
	pop hl                    ; 4B14  E1
	ld ix,TECLA_DERECHA       ; 4B15  DD 21 2E 4B
	ld b,05h                  ; 4B19  06 05
L_4B1B:
	ld a,(hl)                 ; 4B1B  7E
	ld (ix+6),a               ; 4B1C  DD 77 06
	inc hl                    ; 4B1F  23
	ld a,(hl)                 ; 4B20  7E
	ld (ix+1),a               ; 4B21  DD 77 01
	inc hl                    ; 4B24  23
	ld de,0008h               ; 4B25  11 08 00
	add ix,de                 ; 4B28  DD 19
	djnz L_4B1B               ; 4B2A  10 EF
	push hl                   ; 4B2C  E5
	ret                       ; 4B2D  C9
;------------------------------------------------------------------------------------------
; Cinco rutinas de 8 bytes (fila en +1, mascara en +6) que devuelven Z si la tecla esta pulsada. El menu las reescribe: T = P O A Q, C = cursores, R = redefinir, J = JP a los trozos de joystick de 4B85h.
TECLA_DERECHA:
	ld a,04h                  ; 4B2E  3E 04
L_4B30:
	call SNSMAT               ; 4B30  CD 41 01
	and 20h                   ; 4B33  E6 20
	ret                       ; 4B35  C9
TECLA_IZQUIERDA:
	ld a,04h                  ; 4B36  3E 04
	call SNSMAT               ; 4B38  CD 41 01
	and 10h                   ; 4B3B  E6 10
	ret                       ; 4B3D  C9
TECLA_ABAJO:
	ld a,02h                  ; 4B3E  3E 02
	call SNSMAT               ; 4B40  CD 41 01
	and 40h                   ; 4B43  E6 40
	ret                       ; 4B45  C9
TECLA_ARRIBA:
	ld a,04h                  ; 4B46  3E 04
	call SNSMAT               ; 4B48  CD 41 01
	and 40h                   ; 4B4B  E6 40
	ret                       ; 4B4D  C9
TECLA_SALTO:
	ld a,08h                  ; 4B4E  3E 08
	call SNSMAT               ; 4B50  CD 41 01
	and 01h                   ; 4B53  E6 01
	ret                       ; 4B55  C9
LEE_SALTO:
	call TECLA_SALTO          ; 4B56  CD 4E 4B
	jr z,L_4B60               ; 4B59  28 05
	xor a                     ; 4B5B  AF
	ld (SALTO_PULSADO),a      ; 4B5C  32 83 4B
	ret                       ; 4B5F  C9
L_4B60:
	ld a,(FASE_SALTO)         ; 4B60  3A 84 4B
	and a                     ; 4B63  A7
	jr nz,L_4B6B              ; 4B64  20 05
	ld a,01h                  ; 4B66  3E 01
	ld (SALTO_PULSADO),a      ; 4B68  32 83 4B
L_4B6B:
	ld a,(SALTO_PULSADO)      ; 4B6B  3A 83 4B
	and a                     ; 4B6E  A7
	ret z                     ; 4B6F  C8
	ld a,(FASE_SALTO)         ; 4B70  3A 84 4B
	add a,02h                 ; 4B73  C6 02
	cp 06h                    ; 4B75  FE 06
	jr c,L_4B7F               ; 4B77  38 06
	xor a                     ; 4B79  AF
	ld (SALTO_PULSADO),a      ; 4B7A  32 83 4B
	ld a,06h                  ; 4B7D  3E 06
L_4B7F:
	ld (FASE_SALTO),a         ; 4B7F  32 84 4B
	ret                       ; 4B82  C9
SALTO_PULSADO:
	db 00h	; 4B83 .
FASE_SALTO:
	db 00h	; 4B84 .
;------------------------------------------------------------------------------------------
; Trozos para el joystick (puerto 1): B = mascara de direcciones de GTSTCK (1 bit por direccion 1-8) o 10h = boton.
JOY_DERECHA:
	ld b,0Eh                  ; 4B85  06 0E
	jr LEE_JOYSTICK           ; 4B87  18 4B
JOY_IZQUIERDA:
	ld b,0E0h                 ; 4B89  06 E0
	jr LEE_JOYSTICK           ; 4B8B  18 47
JOY_ABAJO:
	ld b,38h                  ; 4B8D  06 38
	jr LEE_JOYSTICK           ; 4B8F  18 43
JOY_ARRIBA:
	ld b,83h                  ; 4B91  06 83
	jr LEE_JOYSTICK           ; 4B93  18 3F
JOY_SALTO:
	ld b,10h                  ; 4B95  06 10
	jr LEE_JOYSTICK           ; 4B97  18 3B
MODO_JOYSTICK:
	call CALLA                ; 4B99  CD 27 4D
	ld hl,0600h               ; 4B9C  21 00 06
	ld (D_4FD0),hl            ; 4B9F  22 D0 4F
	ld a,06h                  ; 4BA2  3E 06
	ld (D_4FE2),a             ; 4BA4  32 E2 4F
	call MARCO_MENU           ; 4BA7  CD E9 4D
	call BORRA_PANTALLA       ; 4BAA  CD 98 4D
	call PANTALLA_MENU        ; 4BAD  CD F7 49
	ld hl,JOY_DERECHA         ; 4BB0  21 85 4B
	ld ix,L_4B30              ; 4BB3  DD 21 30 4B
	ld b,05h                  ; 4BB7  06 05
L_4BB9:
	ld (ix+0),0C3h            ; 4BB9  DD 36 00 C3
	ld (ix+1),l               ; 4BBD  DD 75 01
	ld (ix+2),h               ; 4BC0  DD 74 02
	ld de,0008h               ; 4BC3  11 08 00
	add ix,de                 ; 4BC6  DD 19
	ld de,0004h               ; 4BC8  11 04 00
	add hl,de                 ; 4BCB  19
	djnz L_4BB9               ; 4BCC  10 EB
	ld bc,D_4A32              ; 4BCE  01 32 4A
	jp L_4ACC                 ; 4BD1  C3 CC 4A
LEE_JOYSTICK:
	ld a,b                    ; 4BD4  78
	ld c,b                    ; 4BD5  48
	cp 10h                    ; 4BD6  FE 10
	ld a,01h                  ; 4BD8  3E 01
	jr z,L_4BF4               ; 4BDA  28 18
	push bc                   ; 4BDC  C5
	call GTSTCK               ; 4BDD  CD D5 00
	pop bc                    ; 4BE0  C1
	and a                     ; 4BE1  A7
	jr nz,L_4BE6              ; 4BE2  20 02
	dec a                     ; 4BE4  3D
	ret                       ; 4BE5  C9
L_4BE6:
	ld b,a                    ; 4BE6  47
	xor a                     ; 4BE7  AF
	scf                       ; 4BE8  37
L_4BE9:
	rl a                      ; 4BE9  CB 17
	djnz L_4BE9               ; 4BEB  10 FC
	cpl                       ; 4BED  2F
	and c                     ; 4BEE  A1
	cp c                      ; 4BEF  B9
	jr z,L_4BF7               ; 4BF0  28 05
	xor a                     ; 4BF2  AF
	ret                       ; 4BF3  C9
L_4BF4:
	call GTTRIG               ; 4BF4  CD D8 00
L_4BF7:
	inc a                     ; 4BF7  3C
	ret                       ; 4BF8  C9
L_4BF9:
	call CALLA                ; 4BF9  CD 27 4D
	ld hl,0800h               ; 4BFC  21 00 08
	ld (D_4FD0),hl            ; 4BFF  22 D0 4F
	ld a,08h                  ; 4C02  3E 08
	ld (D_4FE2),a             ; 4C04  32 E2 4F
	call MARCO_MENU           ; 4C07  CD E9 4D
	call BORRA_PANTALLA       ; 4C0A  CD 98 4D
	call PANTALLA_MENU        ; 4C0D  CD F7 49
	ld a,04h                  ; 4C10  3E 04
	call SNSMAT               ; 4C12  CD 41 01
	and 80h                   ; 4C15  E6 80
	jr z,L_4BF9               ; 4C17  28 E0
MODO_REDEFINIR:
	ld bc,D_4A41              ; 4C19  01 41 4A
	call MARCA_OPCION         ; 4C1C  CD 79 4A
	ld hl,TECLAS_REDEFINIDAS  ; 4C1F  21 6B 4C
	ld b,05h                  ; 4C22  06 05
L_4C24:
	push bc                   ; 4C24  C5
	push hl                   ; 4C25  E5
	ld b,0Dh                  ; 4C26  06 0D
	call TEXTO                ; 4C28  CD AA 54
	db 16h,13h,02h,10h,05h,50h,55h,4Ch,53h,41h,5Ch,10h,04h	; 4C2B cadena: {pos 19,2}{color 5}PULSA {color 4}
	pop hl                    ; 4C38  E1
	pop bc                    ; 4C39  C1
	push bc                   ; 4C3A  C5
	push hl                   ; 4C3B  E5
	call NOMBRE_TECLA         ; 4C3C  CD 78 4C
	call ESPERA_TECLA         ; 4C3F  CD B1 4C
	pop hl                    ; 4C42  E1
	ld (hl),a                 ; 4C43  77
	inc hl                    ; 4C44  23
	ld (hl),c                 ; 4C45  71
	inc hl                    ; 4C46  23
	ld bc,D_9C40              ; 4C47  01 40 9C
L_4C4A:
	dec bc                    ; 4C4A  0B
	ld a,b                    ; 4C4B  78
	or c                      ; 4C4C  B1
	jr nz,L_4C4A              ; 4C4D  20 FB
	pop bc                    ; 4C4F  C1
	djnz L_4C24               ; 4C50  10 D2
	ld b,11h                  ; 4C52  06 11
	call TEXTO                ; 4C54  CD AA 54
	db 16h,13h,02h,5Ch,5Ch,5Ch,5Ch,5Ch,5Ch,5Ch,5Ch,5Ch,5Ch,5Ch,5Ch,5Ch,5Ch	; 4C57 cadena: {pos 19,2}              
	call PON_TECLAS           ; 4C68  CD FB 4A
TECLAS_REDEFINIDAS:
	db 00h,00h,00h,00h,00h,00h,00h,00h,00h,00h	; 4C6B teclas (mascara,fila): derecha, izquierda, abajo, arriba, salto
	jp L_4CC6                 ; 4C75  C3 C6 4C
NOMBRE_TECLA:
	ld de,NOMBRES_TECLAS      ; 4C78  11 89 4C
	ld l,b                    ; 4C7B  68
	dec l                     ; 4C7C  2D
	ld h,00h                  ; 4C7D  26 00
	add hl,hl                 ; 4C7F  29
	add hl,hl                 ; 4C80  29
	add hl,hl                 ; 4C81  29
	add hl,de                 ; 4C82  19
	ld b,07h                  ; 4C83  06 07
	push hl                   ; 4C85  E5
	jp TEXTO                  ; 4C86  C3 AA 54
NOMBRES_TECLAS:
	db 53h,41h,4Ch,54h,4Fh,5Ch,5Ch,0C9h,41h,52h,52h,49h,42h,41h,5Ch,0C9h	; 4C89 SALTO\\.ARRIBA\.
	db 41h,42h,41h,4Ah,4Fh,5Ch,5Ch,0C9h,49h,5Ah,51h,55h,49h,5Ch,5Ch,0C9h	; 4C99 ABAJO\\.IZQUI\\.
	db 44h,45h,52h,45h,43h,48h,41h,0C9h	; 4CA9 DERECHA.
ESPERA_TECLA:
	ld c,00h                  ; 4CB1  0E 00
L_4CB3:
	ld a,c                    ; 4CB3  79
	and 0Fh                   ; 4CB4  E6 0F
	ld c,a                    ; 4CB6  4F
	call SNSMAT               ; 4CB7  CD 41 01
	cpl                       ; 4CBA  2F
	and a                     ; 4CBB  A7
	ret nz                    ; 4CBC  C0
	inc c                     ; 4CBD  0C
	jr L_4CB3                 ; 4CBE  18 F3
OPCIONES_MENU:
	call BORRA_PANTALLA       ; 4CC0  CD 98 4D
	call PANTALLA_MENU        ; 4CC3  CD F7 49
L_4CC6:
	xor a                     ; 4CC6  AF
	ld (D_42EB),a             ; 4CC7  32 EB 42
	ld hl,D_44C3              ; 4CCA  21 C3 44
	ld (MELODIA),hl           ; 4CCD  22 2E 4D
L_4CD0:
	ld a,05h                  ; 4CD0  3E 05
	call SNSMAT               ; 4CD2  CD 41 01
	and 02h                   ; 4CD5  E6 02
	jp z,MODO_TECLADO         ; 4CD7  CA A5 4A
	ld a,03h                  ; 4CDA  3E 03
	call SNSMAT               ; 4CDC  CD 41 01
	and 04h                   ; 4CDF  E6 04
	jr nz,L_4CF5              ; 4CE1  20 12
	call CALLA                ; 4CE3  CD 27 4D
	ld hl,0E00h               ; 4CE6  21 00 0E
	ld (D_4FD0),hl            ; 4CE9  22 D0 4F
	ld a,0Eh                  ; 4CEC  3E 0E
	ld (D_4FE2),a             ; 4CEE  32 E2 4F
	call MARCO_MENU           ; 4CF1  CD E9 4D
	ret                       ; 4CF4  C9
L_4CF5:
	ld a,03h                  ; 4CF5  3E 03
	call SNSMAT               ; 4CF7  CD 41 01
	and 80h                   ; 4CFA  E6 80
	jp z,MODO_JOYSTICK        ; 4CFC  CA 99 4B
	ld a,04h                  ; 4CFF  3E 04
	call SNSMAT               ; 4D01  CD 41 01
	and 80h                   ; 4D04  E6 80
	jp z,L_4BF9               ; 4D06  CA F9 4B
	ld a,03h                  ; 4D09  3E 03
	call SNSMAT               ; 4D0B  CD 41 01
	and 01h                   ; 4D0E  E6 01
	jp z,MODO_CURSORES        ; 4D10  CA D2 4A
	ld a,02h                  ; 4D13  3E 02
	call SNSMAT               ; 4D15  CD 41 01
	and 40h                   ; 4D18  E6 40
	jp z,L_4A8D               ; 4D1A  CA 8D 4A
	call MUSICA               ; 4D1D  CD 5D 41
	jr nz,L_4CD0              ; 4D20  20 AE
	call TABLA_RECORDS        ; 4D22  CD 30 4D
	jr OPCIONES_MENU          ; 4D25  18 99
CALLA:
	xor a                     ; 4D27  AF
	ld (D_42EB),a             ; 4D28  32 EB 42
	jp GICINI                 ; 4D2B  C3 90 00
MELODIA:
	db 00h,00h	; 4D2E ..
TABLA_RECORDS:
	call BORRA_PANTALLA       ; 4D30  CD 98 4D
	ld b,10h                  ; 4D33  06 10
	call TEXTO                ; 4D35  CD AA 54
	db 16h,02h,05h,10h,07h,4Ch,4Fh,53h,5Ch,4Dh,45h,4Ah,4Fh,52h,45h,53h	; 4D38 cadena: {pos 2,5}{color 7}LOS MEJORES
	ld bc,0606h               ; 4D48  01 06 06
	ld ix,RECORDS             ; 4D4B  DD 21 49 67
	ld hl,NOMBRES             ; 4D4F  21 6D 67
L_4D52:
	push bc                   ; 4D52  C5
	push hl                   ; 4D53  E5
	ld a,07h                  ; 4D54  3E 07
	ld (D_50EC),a             ; 4D56  32 EC 50
	ld a,c                    ; 4D59  79
	ld (D_50EB),a             ; 4D5A  32 EB 50
	ld (D_4D7A),a             ; 4D5D  32 7A 4D
	ld a,b                    ; 4D60  78
	inc a                     ; 4D61  3C
	srl a                     ; 4D62  CB 3F
	add a,03h                 ; 4D64  C6 03
	ld (D_50EE),a             ; 4D66  32 EE 50
	ld (D_4D7D),a             ; 4D69  32 7D 4D
	ld b,06h                  ; 4D6C  06 06
	push ix                   ; 4D6E  DD E5
	pop hl                    ; 4D70  E1
	call PINTA_CIFRAS         ; 4D71  CD BA 50
	ld b,05h                  ; 4D74  06 05
	call TEXTO                ; 4D76  CD AA 54
	db 16h,06h,0Fh,10h,06h	; 4D79 cadena: {pos 6,15}{color 6}
	pop hl                    ; 4D7E  E1
	push hl                   ; 4D7F  E5
	call PINTA_NOMBRE         ; 4D80  CD 9E 4D
	pop hl                    ; 4D83  E1
	ld bc,0006h               ; 4D84  01 06 00
	add hl,bc                 ; 4D87  09
	ld bc,0006h               ; 4D88  01 06 00
	add ix,bc                 ; 4D8B  DD 09
	pop bc                    ; 4D8D  C1
	inc c                     ; 4D8E  0C
	inc c                     ; 4D8F  0C
	djnz L_4D52               ; 4D90  10 C0
	ld b,06h                  ; 4D92  06 06
	call ESPERA               ; 4D94  CD 23 55
	ret                       ; 4D97  C9
BORRA_PANTALLA:
	call PREPARA_LISTA_VRAM   ; 4D98  CD 55 72
	jp VUELCA_VRAM            ; 4D9B  C3 93 72
PINTA_NOMBRE:
	ld bc,0006h               ; 4D9E  01 06 00
	ld de,D_4DAB              ; 4DA1  11 AB 4D
	ldir                      ; 4DA4  ED B0
	ld b,06h                  ; 4DA6  06 06
	call TEXTO                ; 4DA8  CD AA 54
D_4DAB:
	db 00h,00h,00h,00h,00h,00h	; 4DAB cadena: <00><00><00><00><00><00>
	ret                       ; 4DB1  C9
;------------------------------------------------------------------------------------------
; Codigo muerto de la version ZX Spectrum: OUT (0FEh),A es el altavoz del Spectrum. Nadie lo llama.
	push de                   ; 4DB2  D5
	xor a                     ; 4DB3  AF
	ld hl,03E8h               ; 4DB4  21 E8 03
L_4DB7:
	ld b,32h                  ; 4DB7  06 32
L_4DB9:
	rrc d                     ; 4DB9  CB 0A
	jp nc,L_4DD7              ; 4DBB  D2 D7 4D
	inc hl                    ; 4DBE  23
	bit 0,(hl)                ; 4DBF  CB 46
	jp z,L_4DE5               ; 4DC1  CA E5 4D
	set 4,a                   ; 4DC4  CB E7
	xor 83h                   ; 4DC6  EE 83
	xor 83h                   ; 4DC8  EE 83
L_4DCA:
	out (0FEh),a              ; 4DCA  D3 FE
L_4DCC:
	nop                       ; 4DCC  00
	dec b                     ; 4DCD  05
	jp nz,L_4DB9              ; 4DCE  C2 B9 4D
	dec e                     ; 4DD1  1D
	jp nz,L_4DB7              ; 4DD2  C2 B7 4D
	pop de                    ; 4DD5  D1
	ret                       ; 4DD6  C9
L_4DD7:
	scf                       ; 4DD7  37
	jp nc,0000h               ; 4DD8  D2 00 00
	jp nc,0000h               ; 4DDB  D2 00 00
	jp nc,0000h               ; 4DDE  D2 00 00
	nop                       ; 4DE1  00
	nop                       ; 4DE2  00
	jr L_4DCC                 ; 4DE3  18 E7
L_4DE5:
	res 4,a                   ; 4DE5  CB A7
	jr L_4DCA                 ; 4DE7  18 E1
MARCO_MENU:
	ld hl,2300h               ; 4DE9  21 00 23
	ld bc,1200h               ; 4DEC  01 00 12
	ld a,0F1h                 ; 4DEF  3E F1
	call FILVRM               ; 4DF1  CD 56 00
	ld a,02h                  ; 4DF4  3E 02
	ld (D_4FE4),a             ; 4DF6  32 E4 4F
	ld de,0F424h              ; 4DF9  11 24 F4
	ld hl,(D_4FD0)            ; 4DFC  2A D0 4F
	ld bc,0200h               ; 4DFF  01 00 02
	call LDIRMV               ; 4E02  CD 59 00
	ld b,05h                  ; 4E05  06 05
L_4E07:
	push bc                   ; 4E07  C5
	ld hl,0F464h              ; 4E08  21 64 F4
	ld de,0F424h              ; 4E0B  11 24 F4
	ld b,02h                  ; 4E0E  06 02
L_4E10:
	push bc                   ; 4E10  C5
	push de                   ; 4E11  D5
	push hl                   ; 4E12  E5
	ld b,08h                  ; 4E13  06 08
L_4E15:
	push bc                   ; 4E15  C5
	ld b,08h                  ; 4E16  06 08
L_4E18:
	push bc                   ; 4E18  C5
	xor a                     ; 4E19  AF
	rld                       ; 4E1A  ED 6F
	call L_4F7A               ; 4E1C  CD 7A 4F
	ld (de),a                 ; 4E1F  12
L_4E20:
	push de                   ; 4E20  D5
	push hl                   ; 4E21  E5
	ld hl,0008h               ; 4E22  21 08 00
	add hl,de                 ; 4E25  19
	ex de,hl                  ; 4E26  EB
	pop hl                    ; 4E27  E1
	xor a                     ; 4E28  AF
	rld                       ; 4E29  ED 6F
	call L_4F7A               ; 4E2B  CD 7A 4F
	ld (de),a                 ; 4E2E  12
	pop de                    ; 4E2F  D1
	inc de                    ; 4E30  13
	inc hl                    ; 4E31  23
	pop bc                    ; 4E32  C1
	djnz L_4E18               ; 4E33  10 E3
	push hl                   ; 4E35  E5
	ld hl,0008h               ; 4E36  21 08 00
	add hl,de                 ; 4E39  19
	ex de,hl                  ; 4E3A  EB
	pop hl                    ; 4E3B  E1
	pop bc                    ; 4E3C  C1
	djnz L_4E15               ; 4E3D  10 D6
	pop hl                    ; 4E3F  E1
	ld de,007Fh               ; 4E40  11 7F 00
	add hl,de                 ; 4E43  19
	pop de                    ; 4E44  D1
	inc d                     ; 4E45  14
	dec de                    ; 4E46  1B
	ld b,08h                  ; 4E47  06 08
L_4E49:
	push bc                   ; 4E49  C5
	ld b,08h                  ; 4E4A  06 08
L_4E4C:
	push bc                   ; 4E4C  C5
	xor a                     ; 4E4D  AF
	rrd                       ; 4E4E  ED 67
	call L_4F7A               ; 4E50  CD 7A 4F
	ld (de),a                 ; 4E53  12
	push de                   ; 4E54  D5
	push hl                   ; 4E55  E5
	ld hl,0008h               ; 4E56  21 08 00
	ex de,hl                  ; 4E59  EB
	and a                     ; 4E5A  A7
	sbc hl,de                 ; 4E5B  ED 52
	ex de,hl                  ; 4E5D  EB
	pop hl                    ; 4E5E  E1
	xor a                     ; 4E5F  AF
	rrd                       ; 4E60  ED 67
	call L_4F7A               ; 4E62  CD 7A 4F
	ld (de),a                 ; 4E65  12
	pop de                    ; 4E66  D1
	dec de                    ; 4E67  1B
	dec hl                    ; 4E68  2B
	pop bc                    ; 4E69  C1
	djnz L_4E4C               ; 4E6A  10 E0
	push hl                   ; 4E6C  E5
	ld hl,0008h               ; 4E6D  21 08 00
	ex de,hl                  ; 4E70  EB
	and a                     ; 4E71  A7
	sbc hl,de                 ; 4E72  ED 52
	ex de,hl                  ; 4E74  EB
	pop hl                    ; 4E75  E1
	pop bc                    ; 4E76  C1
	djnz L_4E49               ; 4E77  10 D0
	ld de,0F524h              ; 4E79  11 24 F5
	ld hl,0F564h              ; 4E7C  21 64 F5
	pop bc                    ; 4E7F  C1
	djnz L_4E10               ; 4E80  10 8E
	jp L_4EAD                 ; 4E82  C3 AD 4E
L_4E85:
	push hl                   ; 4E85  E5
	call L_4F91               ; 4E86  CD 91 4F
	ld hl,V_F260              ; 4E89  21 60 F2
	ld bc,0100h               ; 4E8C  01 00 01
	call LDIRVM               ; 4E8F  CD 5C 00
	pop hl                    ; 4E92  E1
	ld b,0Ah                  ; 4E93  06 0A
L_4E95:
	push bc                   ; 4E95  C5
	ld b,0FFh                 ; 4E96  06 FF
L_4E98:
	djnz L_4E98               ; 4E98  10 FE
	pop bc                    ; 4E9A  C1
	djnz L_4E95               ; 4E9B  10 F8
	ld a,(D_4FE4)             ; 4E9D  3A E4 4F
	sla a                     ; 4EA0  CB 27
	ld (D_4FE4),a             ; 4EA2  32 E4 4F
	pop bc                    ; 4EA5  C1
	dec b                     ; 4EA6  05
	ld a,b                    ; 4EA7  78
	and a                     ; 4EA8  A7
	jp nz,L_4E07              ; 4EA9  C2 07 4E
	ret                       ; 4EAC  C9
L_4EAD:
	ld a,08h                  ; 4EAD  3E 08
	ld (D_4FE6),a             ; 4EAF  32 E6 4F
	ld a,(D_4FE4)             ; 4EB2  3A E4 4F
	ld (D_4FE5),a             ; 4EB5  32 E5 4F
	ld a,(D_4FE2)             ; 4EB8  3A E2 4F
	ld (D_4FE3),a             ; 4EBB  32 E3 4F
	ld hl,0F42Bh              ; 4EBE  21 2B F4
L_4EC1:
	ld de,V_F267              ; 4EC1  11 67 F2
	ld a,(D_4FE5)             ; 4EC4  3A E5 4F
	ld b,08h                  ; 4EC7  06 08
L_4EC9:
	push bc                   ; 4EC9  C5
	push af                   ; 4ECA  F5
	call L_4FB8               ; 4ECB  CD B8 4F
	pop af                    ; 4ECE  F1
	dec a                     ; 4ECF  3D
	ld (D_4FE5),a             ; 4ED0  32 E5 4F
	and a                     ; 4ED3  A7
	jr nz,L_4EE4              ; 4ED4  20 0E
	ld a,(D_4FE6)             ; 4ED6  3A E6 4F
	dec a                     ; 4ED9  3D
	ld (D_4FE6),a             ; 4EDA  32 E6 4F
	dec hl                    ; 4EDD  2B
	ld a,(D_4FE4)             ; 4EDE  3A E4 4F
	ld (D_4FE5),a             ; 4EE1  32 E5 4F
L_4EE4:
	dec de                    ; 4EE4  1B
	pop bc                    ; 4EE5  C1
	djnz L_4EC9               ; 4EE6  10 E1
	ld a,(D_4FE3)             ; 4EE8  3A E3 4F
	dec a                     ; 4EEB  3D
	cp 02h                    ; 4EEC  FE 02
	ld (D_4FE3),a             ; 4EEE  32 E3 4F
	jp z,L_4F0C               ; 4EF1  CA 0C 4F
	ld a,(D_4FE6)             ; 4EF4  3A E6 4F
	and a                     ; 4EF7  A7
	jp z,L_4F0C               ; 4EF8  CA 0C 4F
	push hl                   ; 4EFB  E5
	call L_4F85               ; 4EFC  CD 85 4F
	ld hl,V_F260              ; 4EFF  21 60 F2
	ld bc,0100h               ; 4F02  01 00 01
	call LDIRVM               ; 4F05  CD 5C 00
	pop hl                    ; 4F08  E1
	jp L_4EC1                 ; 4F09  C3 C1 4E
L_4F0C:
	push hl                   ; 4F0C  E5
	call L_4F85               ; 4F0D  CD 85 4F
	ld hl,V_F260              ; 4F10  21 60 F2
	ld bc,0100h               ; 4F13  01 00 01
	call LDIRVM               ; 4F16  CD 5C 00
	pop hl                    ; 4F19  E1
	xor a                     ; 4F1A  AF
	ld (D_4FE6),a             ; 4F1B  32 E6 4F
	ld a,(D_4FE4)             ; 4F1E  3A E4 4F
	ld (D_4FE5),a             ; 4F21  32 E5 4F
	ld a,(D_4FE2)             ; 4F24  3A E2 4F
	inc a                     ; 4F27  3C
	ld (D_4FE3),a             ; 4F28  32 E3 4F
	ld hl,0F524h              ; 4F2B  21 24 F5
L_4F2E:
	ld de,V_F260              ; 4F2E  11 60 F2
	ld a,(D_4FE5)             ; 4F31  3A E5 4F
	ld b,08h                  ; 4F34  06 08
L_4F36:
	push bc                   ; 4F36  C5
	push af                   ; 4F37  F5
	call L_4FB8               ; 4F38  CD B8 4F
	pop af                    ; 4F3B  F1
	dec a                     ; 4F3C  3D
	ld (D_4FE5),a             ; 4F3D  32 E5 4F
	and a                     ; 4F40  A7
	jr nz,L_4F51              ; 4F41  20 0E
	ld a,(D_4FE6)             ; 4F43  3A E6 4F
	inc a                     ; 4F46  3C
	ld (D_4FE6),a             ; 4F47  32 E6 4F
	inc hl                    ; 4F4A  23
	ld a,(D_4FE4)             ; 4F4B  3A E4 4F
	ld (D_4FE5),a             ; 4F4E  32 E5 4F
L_4F51:
	inc de                    ; 4F51  13
	pop bc                    ; 4F52  C1
	djnz L_4F36               ; 4F53  10 E1
	ld a,(D_4FE3)             ; 4F55  3A E3 4F
	inc a                     ; 4F58  3C
	cp 15h                    ; 4F59  FE 15
	ld (D_4FE3),a             ; 4F5B  32 E3 4F
	jp z,L_4E85               ; 4F5E  CA 85 4E
	ld a,(D_4FE6)             ; 4F61  3A E6 4F
	cp 08h                    ; 4F64  FE 08
	jp z,L_4E85               ; 4F66  CA 85 4E
	push hl                   ; 4F69  E5
	call L_4F91               ; 4F6A  CD 91 4F
	ld hl,V_F260              ; 4F6D  21 60 F2
	ld bc,0100h               ; 4F70  01 00 01
	call LDIRVM               ; 4F73  CD 5C 00
	pop hl                    ; 4F76  E1
	jp L_4F2E                 ; 4F77  C3 2E 4F
L_4F7A:
	push hl                   ; 4F7A  E5
	ld c,a                    ; 4F7B  4F
	ld b,00h                  ; 4F7C  06 00
	ld hl,D_4FD2              ; 4F7E  21 D2 4F
	add hl,bc                 ; 4F81  09
	ld a,(hl)                 ; 4F82  7E
	pop hl                    ; 4F83  E1
	ret                       ; 4F84  C9
L_4F85:
	ld de,0000h               ; 4F85  11 00 00
	ld a,(D_4FE3)             ; 4F88  3A E3 4F
	inc a                     ; 4F8B  3C
	ld b,a                    ; 4F8C  47
L_4F8D:
	inc d                     ; 4F8D  14
	djnz L_4F8D               ; 4F8E  10 FD
	ret                       ; 4F90  C9
L_4F91:
	ld de,0000h               ; 4F91  11 00 00
	ld a,(D_4FE3)             ; 4F94  3A E3 4F
	dec a                     ; 4F97  3D
	ld b,a                    ; 4F98  47
	inc d                     ; 4F99  14
	djnz L_4F8D               ; 4F9A  10 F1
	ret                       ; 4F9C  C9
;------------------------------------------------------------------------------------------
; Codigo muerto, probablemente de otra version: usa F424h/F524h, que aqui no son nada. Nadie lo llama.
	push de                   ; 4F9D  D5
	ld hl,0F424h              ; 4F9E  21 24 F4
	ld a,(D_4FE6)             ; 4FA1  3A E6 4F
	dec a                     ; 4FA4  3D
	ld e,a                    ; 4FA5  5F
	ld d,00h                  ; 4FA6  16 00
	add hl,de                 ; 4FA8  19
	pop de                    ; 4FA9  D1
	ret                       ; 4FAA  C9
	push de                   ; 4FAB  D5
	ld hl,0F524h              ; 4FAC  21 24 F5
	ld a,(D_4FE6)             ; 4FAF  3A E6 4F
	ld e,a                    ; 4FB2  5F
	ld d,00h                  ; 4FB3  16 00
	add hl,de                 ; 4FB5  19
	pop de                    ; 4FB6  D1
	ret                       ; 4FB7  C9
L_4FB8:
	push hl                   ; 4FB8  E5
	push de                   ; 4FB9  D5
	ld b,20h                  ; 4FBA  06 20
L_4FBC:
	ld a,(hl)                 ; 4FBC  7E
	ld (de),a                 ; 4FBD  12
	push hl                   ; 4FBE  E5
	ld hl,0008h               ; 4FBF  21 08 00
	add hl,de                 ; 4FC2  19
	ex de,hl                  ; 4FC3  EB
	pop hl                    ; 4FC4  E1
	push de                   ; 4FC5  D5
	ld de,0008h               ; 4FC6  11 08 00
	add hl,de                 ; 4FC9  19
	pop de                    ; 4FCA  D1
	djnz L_4FBC               ; 4FCB  10 EF
	pop de                    ; 4FCD  D1
	pop hl                    ; 4FCE  E1
	ret                       ; 4FCF  C9
D_4FD0:
	db 00h,00h	; 4FD0 ..
D_4FD2:
	db 00h,03h,0Ch,0Fh,30h,33h,3Ch,3Fh,0C0h,0C3h,0CCh,0CFh,0F0h,0F3h,0FCh,0FFh	; 4FD2 ....03<?........
D_4FE2:
	db 00h	; 4FE2 .
D_4FE3:
	db 00h	; 4FE3 .
D_4FE4:
	db 00h	; 4FE4 .
D_4FE5:
	db 00h	; 4FE5 .
D_4FE6:
	db 00h	; 4FE6 .
;------------------------------------------------------------------------------------------
; SUMA_PUNTOS: suma C en la cifra B del contador BCD (una cifra por byte). Se automodifica (5011h INC/DEC) para restar.
SUMA_PUNTOS:
	push ix                   ; 4FE7  DD E5
	ld ix,D_6792              ; 4FE9  DD 21 92 67
	ld a,06h                  ; 4FED  3E 06
	ld (D_5027),a             ; 4FEF  32 27 50
L_4FF2:
	ld a,3Ch                  ; 4FF2  3E 3C
	ld (L_5011),a             ; 4FF4  32 11 50
	ld a,0Ah                  ; 4FF7  3E 0A
	ld (D_5013),a             ; 4FF9  32 13 50
	xor a                     ; 4FFC  AF
L_4FFD:
	ld (D_501C),a             ; 4FFD  32 1C 50
	ld (D_502C),a             ; 5000  32 2C 50
L_5003:
	ld a,c                    ; 5003  79
L_5004:
	ld (D_5010),a             ; 5004  32 10 50
	ld (D_5016),a             ; 5007  32 16 50
	ld (D_501B),a             ; 500A  32 1B 50
	ld d,a                    ; 500D  57
	ld a,(ix+1)               ; 500E  DD 7E 01
L_5011:
	inc a                     ; 5011  3C
	cp 0Ah                    ; 5012  FE 0A
	ld (ix+1),a               ; 5014  DD 77 01
	jr c,L_5031               ; 5017  38 18
	ld (ix+1),00h             ; 5019  DD 36 01 00
	dec d                     ; 501D  15
	ld a,d                    ; 501E  7A
	cp 0FFh                   ; 501F  FE FF
	jr z,L_5025               ; 5021  28 02
	jr L_5004                 ; 5023  18 DF
L_5025:
	push bc                   ; 5025  C5
	ld b,06h                  ; 5026  06 06
	push ix                   ; 5028  DD E5
	pop hl                    ; 502A  E1
L_502B:
	ld (hl),00h               ; 502B  36 00
	inc hl                    ; 502D  23
	djnz L_502B               ; 502E  10 FB
	pop bc                    ; 5030  C1
L_5031:
	djnz L_5003               ; 5031  10 D0
	pop ix                    ; 5033  DD E1
	ret                       ; 5035  C9
RESTA_CIFRAS:
	ld a,3Dh                  ; 5036  3E 3D
	ld (L_5011),a             ; 5038  32 11 50
	ld a,0FFh                 ; 503B  3E FF
	ld (D_5013),a             ; 503D  32 13 50
	ld a,09h                  ; 5040  3E 09
	jr L_4FFD                 ; 5042  18 B9
SUMA_FASE:
	push ix                   ; 5044  DD E5
	ld a,02h                  ; 5046  3E 02
	ld (D_5027),a             ; 5048  32 27 50
	ld ix,FASE_MARCADOR       ; 504B  DD 21 46 67
	ld bc,0101h               ; 504F  01 01 01
	jp L_4FF2                 ; 5052  C3 F2 4F
RESTA_FASE:
	push ix                   ; 5055  DD E5
	ld a,02h                  ; 5057  3E 02
	ld (D_5027),a             ; 5059  32 27 50
	ld ix,FASE_MARCADOR       ; 505C  DD 21 46 67
	ld bc,0101h               ; 5060  01 01 01
	jp RESTA_CIFRAS           ; 5063  C3 36 50
RESTA_VIDA:
	push ix                   ; 5066  DD E5
	ld a,02h                  ; 5068  3E 02
	ld (D_5027),a             ; 506A  32 27 50
	ld ix,VIDAS               ; 506D  DD 21 97 67
	ld bc,0100h               ; 5071  01 00 01
	jp RESTA_CIFRAS           ; 5074  C3 36 50
SUMA_BALDOSA:
	push ix                   ; 5077  DD E5
	ld a,03h                  ; 5079  3E 03
	ld (D_5027),a             ; 507B  32 27 50
	ld ix,BALDOSAS            ; 507E  DD 21 0D 51
	ld bc,0102h               ; 5082  01 02 01
	jp RESTA_CIFRAS           ; 5085  C3 36 50
CUENTA_BALDOSA:
	push ix                   ; 5088  DD E5
	ld a,03h                  ; 508A  3E 03
	ld (D_5027),a             ; 508C  32 27 50
	ld ix,BALDOSAS            ; 508F  DD 21 0D 51
	ld bc,0102h               ; 5093  01 02 01
	jp L_4FF2                 ; 5096  C3 F2 4F
SUMA_VIDA:
	push ix                   ; 5099  DD E5
	ld a,02h                  ; 509B  3E 02
	ld (D_5027),a             ; 509D  32 27 50
	ld ix,VIDAS               ; 50A0  DD 21 97 67
	ld bc,0100h               ; 50A4  01 00 01
	jp L_4FF2                 ; 50A7  C3 F2 4F
PINTA_PUNTOS:
	ld hl,0316h               ; 50AA  21 16 03
	ld (D_50EB),hl            ; 50AD  22 EB 50
	ld hl,D_6792              ; 50B0  21 92 67
	ld b,05h                  ; 50B3  06 05
	ld a,07h                  ; 50B5  3E 07
L_50B7:
	ld (D_50EE),a             ; 50B7  32 EE 50
PINTA_CIFRAS:
	push hl                   ; 50BA  E5
	push bc                   ; 50BB  C5
	ld a,(hl)                 ; 50BC  7E
	call PINTA_CIFRA          ; 50BD  CD E4 50
	pop bc                    ; 50C0  C1
	pop hl                    ; 50C1  E1
	inc hl                    ; 50C2  23
	djnz PINTA_CIFRAS         ; 50C3  10 F5
	ret                       ; 50C5  C9
PINTA_VIDAS:
	ld hl,1E16h               ; 50C6  21 16 1E
	ld (D_50EB),hl            ; 50C9  22 EB 50
	ld hl,VIDAS               ; 50CC  21 97 67
	ld b,01h                  ; 50CF  06 01
	ld a,07h                  ; 50D1  3E 07
	jr L_50B7                 ; 50D3  18 E2
PINTA_CONTADOR:
	ld hl,1916h               ; 50D5  21 16 19
	ld (D_50EB),hl            ; 50D8  22 EB 50
	ld hl,BALDOSAS            ; 50DB  21 0D 51
	ld b,03h                  ; 50DE  06 03
	ld a,07h                  ; 50E0  3E 07
	jr L_50B7                 ; 50E2  18 D3
PINTA_CIFRA:
	push af                   ; 50E4  F5
	ld b,07h                  ; 50E5  06 07
	call TEXTO_PEQ            ; 50E7  CD FF 50
	db 16h,00h,00h,10h,07h,11h,02h	; 50EA cadena: {pos 0,0}{color 7}{c11 2}
	pop af                    ; 50F1  F1
	add a,90h                 ; 50F2  C6 90
	call CARACTER             ; 50F4  CD 5D 55
	ld a,(D_50EC)             ; 50F7  3A EC 50
	inc a                     ; 50FA  3C
	ld (D_50EC),a             ; 50FB  32 EC 50
	ret                       ; 50FE  C9
;------------------------------------------------------------------------------------------
; TEXTO_PEQ: imprime con letra pequena los B bytes que siguen al CALL (cifras = 90h-99h).
TEXTO_PEQ:
	pop hl                    ; 50FF  E1
L_5100:
	ld a,(hl)                 ; 5100  7E
	push bc                   ; 5101  C5
	push hl                   ; 5102  E5
	call CARACTER             ; 5103  CD 5D 55
	pop hl                    ; 5106  E1
	pop bc                    ; 5107  C1
	inc hl                    ; 5108  23
	djnz L_5100               ; 5109  10 F5
	push hl                   ; 510B  E5
	ret                       ; 510C  C9
BALDOSAS:
	db 02h	; 510D .  baldosas que faltan por pintar: 3 cifras decimales
D_510E:
	db 05h	; 510E .
D_510F:
	db 08h	; 510F .
CIFRAS:
	db 38h,44h,92h,92h,92h,92h,44h,38h,1Ch,24h,44h,64h,24h,66h,42h,7Eh	; 5110 8D....D8.$Dd$fB~
	db 38h,44h,92h,0F2h,42h,8Ch,82h,0FEh,38h,44h,0B2h,64h,72h,0B2h,44h,38h	; 5120 8D..B...8D.dr.D8
	db 1Ch,24h,44h,0A6h,82h,0E6h,24h,3Ch,0FEh,82h,9Eh,84h,62h,62h,84h,78h	; 5130 .$D...$<....bb.x
	db 3Ch,44h,9Ch,84h,92h,92h,44h,38h,0FEh,82h,0F2h,12h,24h,24h,24h,3Ch	; 5140 <D....D8....$$$<
	db 38h,44h,92h,44h,92h,92h,44h,38h,38h,44h,92h,92h,42h,72h,44h,78h	; 5150 8D.D..D88D..BrDx
	db 0BAh,0C6h,0C6h,0C6h,0BAh,7Ch,00h,00h,00h,7Ch,3Ah,06h,06h,06h,02h,00h	; 5160 .....|...|:.....
	db 00h,7Ch,0BAh,0C6h,0C6h,0C6h,0BAh,7Ch	; 5170 .|.....|
D_5178:
	db 00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h	; 5178 ................
;------------------------------------------------------------------------------------------
; FIN_PARTIDA: GAME OVER, mira si la puntuacion entra en la tabla y pide el nombre (6 letras con derecha/izquierda y salto).
FIN_PARTIDA:
	call BORRA_PANTALLA       ; 5188  CD 98 4D
	ld b,0Eh                  ; 518B  06 0E
	call TEXTO                ; 518D  CD AA 54
	db 16h,0Bh,08h,10h,06h,47h,41h,4Dh,45h,5Ch,4Fh,56h,45h,52h	; 5190 cadena: {pos 11,8}{color 6}GAME OVER
	ld hl,D_44D5              ; 519E  21 D5 44
	ld (MELODIA),hl           ; 51A1  22 2E 4D
	call MUSICA_HASTA_TECLA   ; 51A4  CD 38 41
	call BORRA_PANTALLA       ; 51A7  CD 98 4D
	ld b,06h                  ; 51AA  06 06
	ld hl,RECORDS             ; 51AC  21 49 67
L_51AF:
	ld de,PUNTOS              ; 51AF  11 91 67
	push hl                   ; 51B2  E5
	ld c,06h                  ; 51B3  0E 06
L_51B5:
	ld a,(de)                 ; 51B5  1A
	cp (hl)                   ; 51B6  BE
	jr c,L_51C3               ; 51B7  38 0A
	jr nz,L_51C0              ; 51B9  20 05
	inc hl                    ; 51BB  23
	inc de                    ; 51BC  13
	dec c                     ; 51BD  0D
	jr nz,L_51B5              ; 51BE  20 F5
L_51C0:
	pop hl                    ; 51C0  E1
	jr L_51FB                 ; 51C1  18 38
L_51C3:
	pop hl                    ; 51C3  E1
	ld de,0006h               ; 51C4  11 06 00
	add hl,de                 ; 51C7  19
	djnz L_51AF               ; 51C8  10 E5
	ld b,24h                  ; 51CA  06 24
	call TEXTO                ; 51CC  CD AA 54
	db 16h,02h,05h,10h,04h,4Dh,41h,4Ch,41h,5Ch,53h,55h,45h,52h,54h,45h,16h,0Ah,01h,10h,05h,4Eh,4Fh,5Ch,45h,53h,5Ch,55h,4Eh,5Ch,52h,45h,43h,4Fh,52h,44h	; 51CF cadena: {pos 2,5}{color 4}MALA SUERTE{pos 10,1}{color 5}NO ES UN RECORD
	ld b,03h                  ; 51F3  06 03
	call ESPERA               ; 51F5  CD 23 55
	jp L_52D4                 ; 51F8  C3 D4 52
L_51FB:
	push hl                   ; 51FB  E5
	ld b,25h                  ; 51FC  06 25
	call TEXTO                ; 51FE  CD AA 54
	db 16h,02h,05h,10h,04h,46h,45h,4Ch,49h,43h,49h,44h,41h,44h,45h,53h,16h,0Ah,00h,10h,05h,54h,49h,45h,4Eh,45h,53h,5Ch,55h,4Eh,5Ch,52h,45h,43h,4Fh,52h,44h	; 5201 cadena: {pos 2,5}{color 4}FELICIDADES{pos 10,0}{color 5}TIENES UN RECORD
	ld hl,D_5252              ; 5226  21 52 52
	ld de,D_5253              ; 5229  11 53 52
	ld (hl),5Dh               ; 522C  36 5D
	ld bc,0005h               ; 522E  01 05 00
	ldir                      ; 5231  ED B0
	ld de,D_5252              ; 5233  11 52 52
	ld a,41h                  ; 5236  3E 41
	ld b,06h                  ; 5238  06 06
L_523A:
	push bc                   ; 523A  C5
L_523B:
	ld b,0FFh                 ; 523B  06 FF
L_523D:
	push bc                   ; 523D  C5
	ld b,96h                  ; 523E  06 96
L_5240:
	djnz L_5240               ; 5240  10 FE
	pop bc                    ; 5242  C1
	djnz L_523D               ; 5243  10 F8
	ld (de),a                 ; 5245  12
	push af                   ; 5246  F5
	push de                   ; 5247  D5
	ld b,0Bh                  ; 5248  06 0B
	call TEXTO                ; 524A  CD AA 54
	db 16h,10h,0Ah,10h,07h,00h,00h,00h,00h,00h,00h	; 524D cadena: {pos 16,10}{color 7}<00><00><00><00><00><00>
	call TECLA_SALTO          ; 5258  CD 4E 4B
	jr z,L_5281               ; 525B  28 24
	call TECLA_IZQUIERDA      ; 525D  CD 36 4B
	jr nz,L_526D              ; 5260  20 0B
	pop de                    ; 5262  D1
	pop af                    ; 5263  F1
	dec a                     ; 5264  3D
	cp 41h                    ; 5265  FE 41
	jr nc,L_523B              ; 5267  30 D2
	ld a,5Ch                  ; 5269  3E 5C
	jr L_523B                 ; 526B  18 CE
L_526D:
	call TECLA_DERECHA        ; 526D  CD 2E 4B
	jr nz,L_527D              ; 5270  20 0B
	pop de                    ; 5272  D1
	pop af                    ; 5273  F1
	inc a                     ; 5274  3C
	cp 5Dh                    ; 5275  FE 5D
	jr c,L_523B               ; 5277  38 C2
	ld a,41h                  ; 5279  3E 41
	jr L_523B                 ; 527B  18 BE
L_527D:
	pop de                    ; 527D  D1
	pop af                    ; 527E  F1
	jr L_523B                 ; 527F  18 BA
L_5281:
	call TECLA_SALTO          ; 5281  CD 4E 4B
	jr z,L_5281               ; 5284  28 FB
	pop de                    ; 5286  D1
	pop af                    ; 5287  F1
	inc de                    ; 5288  13
	pop bc                    ; 5289  C1
	djnz L_523A               ; 528A  10 AE
	ld b,03h                  ; 528C  06 03
	call ESPERA               ; 528E  CD 23 55
	pop hl                    ; 5291  E1
	push hl                   ; 5292  E5
	ld de,0006h               ; 5293  11 06 00
	add hl,de                 ; 5296  19
	ex de,hl                  ; 5297  EB
	ld hl,NOMBRES             ; 5298  21 6D 67
	and a                     ; 529B  A7
	sbc hl,de                 ; 529C  ED 52
	ld b,h                    ; 529E  44
	ld c,l                    ; 529F  4D
	ld hl,D_6766              ; 52A0  21 66 67
	ld de,D_676C              ; 52A3  11 6C 67
	ld a,b                    ; 52A6  78
	or c                      ; 52A7  B1
	jr z,L_52B6               ; 52A8  28 0C
	push bc                   ; 52AA  C5
	lddr                      ; 52AB  ED B8
	pop bc                    ; 52AD  C1
	ld hl,D_678A              ; 52AE  21 8A 67
	ld de,D_6790              ; 52B1  11 90 67
	lddr                      ; 52B4  ED B8
L_52B6:
	pop hl                    ; 52B6  E1
	push hl                   ; 52B7  E5
	ld de,RECORDS             ; 52B8  11 49 67
	and a                     ; 52BB  A7
	sbc hl,de                 ; 52BC  ED 52
	ld de,NOMBRES             ; 52BE  11 6D 67
	add hl,de                 ; 52C1  19
	ld de,D_5252              ; 52C2  11 52 52
	ex de,hl                  ; 52C5  EB
	ld bc,0006h               ; 52C6  01 06 00
	ldir                      ; 52C9  ED B0
	pop de                    ; 52CB  D1
	ld hl,PUNTOS              ; 52CC  21 91 67
	ld bc,0006h               ; 52CF  01 06 00
	ldir                      ; 52D2  ED B0
L_52D4:
	call TABLA_RECORDS        ; 52D4  CD 30 4D
	jp MENU                   ; 52D7  C3 CB 79
LETRAS:
	db 00h,00h,00h,00h,3Ch,62h,31h,61h,0C1h,0C1h,0E1h,7Fh,3Fh,00h,00h,00h	; 52DA ....<b1a....?...
	db 00h,78h,0C8h,0C8h,0C8h,0CCh,0C2h,0C1h,0C1h,0C1h,0C3h,0FEh,0FCh,00h,00h,00h	; 52EA .x..............
	db 00h,00h,00h,00h,3Ch,62h,0C1h,0C2h,0C4h,0C2h,0E3h,7Eh,3Ch,00h,00h,00h	; 52FA ....<b.....~<...
	db 00h,0Fh,19h,19h,19h,19h,61h,0C1h,0C1h,0C1h,0E1h,7Fh,3Eh,00h,00h,00h	; 530A ......a.....>...
	db 00h,00h,00h,00h,1Ch,22h,41h,0C1h,0C7h,0C7h,0E4h,7Ch,3Ch,00h,00h,00h	; 531A ....."A....|<...
	db 00h,3Fh,61h,0C1h,0C7h,0CEh,0C2h,0C2h,0CEh,0C8h,0C8h,0F8h,0F0h,00h,00h,00h	; 532A .?a.............
	db 00h,00h,00h,00h,3Ch,62h,0C1h,0C1h,0C1h,0E1h,79h,39h,11h,33h,3Eh,3Ch	; 533A ....<b....y9.3><
	db 00h,78h,0C8h,0C8h,0C8h,0CCh,0C2h,0C1h,0C1h,0C1h,0C1h,0FFh,0FEh,00h,00h,00h	; 534A .x..............
	db 00h,1Eh,32h,32h,3Eh,32h,32h,32h,32h,32h,32h,3Eh,3Ch,00h,00h,00h	; 535A ..22>222222><...
	db 00h,1Eh,32h,32h,3Eh,32h,32h,32h,62h,62h,62h,62h,66h,7Ch,78h,00h	; 536A ..22>222bbbbf|x.
	db 78h,0C8h,0C8h,0CFh,0C1h,0C2h,0C4h,0C2h,0C2h,0C1h,0C1h,0FFh,0FEh,00h,00h,00h	; 537A x...............
	db 00h,1Eh,32h,32h,32h,32h,32h,32h,32h,32h,32h,3Eh,3Ch,00h,00h,00h	; 538A ..222222222><...
	db 00h,00h,00h,00h,14h,2Ah,41h,0C1h,0C1h,0C1h,0C1h,0FFh,0FEh,00h,00h,00h	; 539A .....*A.........
	db 00h,00h,00h,00h,3Ch,62h,0C1h,0C1h,0C1h,0C1h,0C1h,0FFh,0FEh,00h,00h,00h	; 53AA ....<b..........
	db 00h,00h,00h,00h,3Ch,62h,0C1h,0C1h,0C1h,0C1h,0E3h,7Eh,3Ch,00h,00h,00h	; 53BA ....<b.....~<...
	db 00h,00h,00h,00h,3Ch,42h,0C1h,0C1h,0C1h,0C3h,0CEh,0CCh,0C8h,0F8h,0F0h,00h	; 53CA ....<B..........
	db 00h,00h,00h,00h,3Fh,61h,0C1h,0C1h,0C1h,0E1h,79h,39h,19h,19h,1Fh,1Eh	; 53DA ....?a....y9....
	db 00h,00h,00h,00h,76h,0C9h,0C1h,0C9h,0CEh,0CCh,0C8h,0F8h,0F0h,00h,00h,00h	; 53EA ....v...........
	db 00h,00h,00h,00h,3Ch,62h,0C1h,0C2h,61h,41h,0E3h,7Eh,3Ch,00h,00h,00h	; 53FA ....<b..aA.~<...
	db 78h,0C8h,0C8h,0CFh,0C1h,0C1h,0C7h,0C4h,0C4h,0C4h,64h,7Ch,38h,00h,00h,00h	; 540A x.........d|8...
	db 00h,00h,00h,00h,7Fh,0C1h,0C1h,0C1h,0C1h,0C1h,0E3h,7Eh,3Ch,00h,00h,00h	; 541A ...........~<...
	db 00h,00h,00h,00h,7Fh,0C1h,0C1h,62h,62h,34h,34h,1Ch,18h,00h,00h,00h	; 542A .......bb44.....
	db 00h,00h,00h,00h,7Fh,0C1h,0C1h,0C1h,0C1h,0C1h,0EBh,7Eh,34h,00h,00h,00h	; 543A ...........~4...
	db 00h,00h,00h,00h,7Fh,0C1h,0C1h,62h,62h,0C1h,0C1h,0FFh,0FEh,00h,00h,00h	; 544A .......bb.......
	db 00h,00h,00h,00h,7Fh,0C1h,0C1h,61h,63h,33h,22h,46h,0C4h,0CCh,0F8h,0F0h	; 545A .......ac3"F....
	db 00h,00h,00h,00h,7Fh,0C1h,0C1h,61h,0C2h,0C1h,0C1h,0FFh,0FEh,00h,00h,00h	; 546A .......a........
	db 00h,7Fh,0C1h,0C1h,0FEh,62h,0C1h,0C1h,0C1h,0C1h,0C1h,0FFh,0FEh,00h,00h,00h	; 547A .....b..........
	db 00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h	; 548A ................
	db 00h,00h,00h,00h,00h,00h,3Eh,62h,62h,7Eh,7Ch,00h,00h,00h,00h,00h	; 549A ......>bb~|.....
;------------------------------------------------------------------------------------------
; TEXTO: imprime los B bytes que siguen al CALL. 16h fila,col = posicion; 10h c = color; 13h n = ?; resto = letras grandes (A=41h, espacio=5Ch, /=5Dh).
TEXTO:
	pop hl                    ; 54AA  E1
	ld a,(hl)                 ; 54AB  7E
	inc hl                    ; 54AC  23
	cp 16h                    ; 54AD  FE 16
	jr nz,L_54BE              ; 54AF  20 0D
	ld e,(hl)                 ; 54B1  5E
	inc hl                    ; 54B2  23
	ld d,(hl)                 ; 54B3  56
	inc hl                    ; 54B4  23
	dec b                     ; 54B5  05
	ld (D_54F4),de            ; 54B6  ED 53 F4 54
L_54BA:
	push hl                   ; 54BA  E5
	dec b                     ; 54BB  05
	jr L_5520                 ; 54BC  18 62
L_54BE:
	cp 10h                    ; 54BE  FE 10
	jr nz,L_54CC              ; 54C0  20 0A
	ld a,(hl)                 ; 54C2  7E
	inc hl                    ; 54C3  23
	ld (D_5513),a             ; 54C4  32 13 55
	ld (D_54F7),a             ; 54C7  32 F7 54
	jr L_54BA                 ; 54CA  18 EE
L_54CC:
	cp 13h                    ; 54CC  FE 13
	jr nz,L_54D4              ; 54CE  20 04
	ld a,(hl)                 ; 54D0  7E
	inc hl                    ; 54D1  23
	jr L_54BA                 ; 54D2  18 E6
L_54D4:
	sub 41h                   ; 54D4  D6 41
	push hl                   ; 54D6  E5
	push bc                   ; 54D7  C5
	ld l,a                    ; 54D8  6F
	ld h,00h                  ; 54D9  26 00
	add hl,hl                 ; 54DB  29
	add hl,hl                 ; 54DC  29
	add hl,hl                 ; 54DD  29
	add hl,hl                 ; 54DE  29
	ld bc,LETRAS              ; 54DF  01 DA 52
	add hl,bc                 ; 54E2  09
	ld b,10h                  ; 54E3  06 10
	ld de,D_5178              ; 54E5  11 78 51
L_54E8:
	ld a,(hl)                 ; 54E8  7E
	ld (de),a                 ; 54E9  12
	inc de                    ; 54EA  13
	inc hl                    ; 54EB  23
	djnz L_54E8               ; 54EC  10 FA
	ld b,08h                  ; 54EE  06 08
	call TEXTO_PEQ            ; 54F0  CD FF 50
	db 16h,00h,00h,10h,07h,11h,08h,9Dh	; 54F3 cadena: {pos 0,0}{color 7}{c11 8}<9D>
	ld a,16h                  ; 54FB  3E 16
	call CARACTER             ; 54FD  CD 5D 55
	ld a,(D_54F4)             ; 5500  3A F4 54
	inc a                     ; 5503  3C
	call CARACTER             ; 5504  CD 5D 55
	ld a,(D_54F5)             ; 5507  3A F5 54
	call CARACTER             ; 550A  CD 5D 55
	ld b,05h                  ; 550D  06 05
	call TEXTO_PEQ            ; 550F  CD FF 50
	db 10h,04h,11h,08h,9Eh	; 5512 cadena: {color 4}{c11 8}<9E>
	ld a,(D_54F5)             ; 5517  3A F5 54
	inc a                     ; 551A  3C
	inc a                     ; 551B  3C
	ld (D_54F5),a             ; 551C  32 F5 54
	pop bc                    ; 551F  C1
L_5520:
	djnz TEXTO                ; 5520  10 88
	ret                       ; 5522  C9
;------------------------------------------------------------------------------------------
; ESPERA: espera a soltar el teclado y luego a una tecla o al salto, con un tiempo maximo.
ESPERA:
	push bc                   ; 5523  C5
L_5524:
	ld b,09h                  ; 5524  06 09
L_5526:
	push bc                   ; 5526  C5
	ld a,b                    ; 5527  78
	call SNSMAT               ; 5528  CD 41 01
	cp 0FFh                   ; 552B  FE FF
	pop bc                    ; 552D  C1
	jr nz,L_5524              ; 552E  20 F4
	djnz L_5526               ; 5530  10 F4
	call TECLA_SALTO          ; 5532  CD 4E 4B
	jr z,L_5524               ; 5535  28 ED
	pop bc                    ; 5537  C1
L_5538:
	push bc                   ; 5538  C5
	ld bc,07D0h               ; 5539  01 D0 07
L_553C:
	dec bc                    ; 553C  0B
	push bc                   ; 553D  C5
	ld b,09h                  ; 553E  06 09
L_5540:
	push bc                   ; 5540  C5
	ld a,b                    ; 5541  78
	call SNSMAT               ; 5542  CD 41 01
	cp 0FFh                   ; 5545  FE FF
	pop bc                    ; 5547  C1
	jr nz,L_555A              ; 5548  20 10
	djnz L_5540               ; 554A  10 F4
	call TECLA_SALTO          ; 554C  CD 4E 4B
	jr z,L_555A               ; 554F  28 09
	pop bc                    ; 5551  C1
	ld a,b                    ; 5552  78
	or c                      ; 5553  B1
	jr nz,L_553C              ; 5554  20 E6
	pop bc                    ; 5556  C1
	djnz L_5538               ; 5557  10 DF
	ret                       ; 5559  C9
L_555A:
	pop bc                    ; 555A  C1
	pop bc                    ; 555B  C1
	ret                       ; 555C  C9
CARACTER:
	push af                   ; 555D  F5
	ld a,(D_55EB)             ; 555E  3A EB 55
	cp 01h                    ; 5561  FE 01
	jr z,L_55B3               ; 5563  28 4E
	cp 02h                    ; 5565  FE 02
	jr z,L_55BB               ; 5567  28 52
	cp 03h                    ; 5569  FE 03
	jr z,L_55CB               ; 556B  28 5E
	cp 04h                    ; 556D  FE 04
	jr z,L_55D9               ; 556F  28 68
	pop af                    ; 5571  F1
	cp 16h                    ; 5572  FE 16
	jr z,L_55A5               ; 5574  28 2F
	cp 10h                    ; 5576  FE 10
	jr z,L_55AB               ; 5578  28 31
	cp 11h                    ; 557A  FE 11
	jr z,L_55AF               ; 557C  28 31
	sub 90h                   ; 557E  D6 90
	add a,a                   ; 5580  87
	add a,a                   ; 5581  87
	add a,a                   ; 5582  87
	ld l,a                    ; 5583  6F
	ld h,00h                  ; 5584  26 00
	ld de,CIFRAS              ; 5586  11 10 51
	add hl,de                 ; 5589  19
	ld de,(D_55E9)            ; 558A  ED 5B E9 55
	push de                   ; 558E  D5
	ld bc,0008h               ; 558F  01 08 00
	call LDIRVM               ; 5592  CD 5C 00
	ld (D_55E9),de            ; 5595  ED 53 E9 55
	pop hl                    ; 5599  E1
	set 5,h                   ; 559A  CB EC
	ld a,(D_55E8)             ; 559C  3A E8 55
	ld bc,0008h               ; 559F  01 08 00
	jp FILVRM                 ; 55A2  C3 56 00
L_55A5:
	ld a,01h                  ; 55A5  3E 01
L_55A7:
	ld (D_55EB),a             ; 55A7  32 EB 55
	ret                       ; 55AA  C9
L_55AB:
	ld a,03h                  ; 55AB  3E 03
	jr L_55A7                 ; 55AD  18 F8
L_55AF:
	ld a,04h                  ; 55AF  3E 04
	jr L_55A7                 ; 55B1  18 F4
L_55B3:
	pop af                    ; 55B3  F1
	ld (D_55C4),a             ; 55B4  32 C4 55
	ld a,02h                  ; 55B7  3E 02
	jr L_55A7                 ; 55B9  18 EC
L_55BB:
	pop af                    ; 55BB  F1
	sla a                     ; 55BC  CB 27
	sla a                     ; 55BE  CB 27
	sla a                     ; 55C0  CB 27
	ld l,a                    ; 55C2  6F
	ld h,00h                  ; 55C3  26 00
	ld (D_55E9),hl            ; 55C5  22 E9 55
L_55C8:
	xor a                     ; 55C8  AF
	jr L_55A7                 ; 55C9  18 DC
L_55CB:
	pop af                    ; 55CB  F1
	ld l,a                    ; 55CC  6F
	ld h,00h                  ; 55CD  26 00
	ld de,D_55EC              ; 55CF  11 EC 55
	add hl,de                 ; 55D2  19
	ld a,(hl)                 ; 55D3  7E
	ld (D_55E8),a             ; 55D4  32 E8 55
	jr L_55C8                 ; 55D7  18 EF
L_55D9:
	pop af                    ; 55D9  F1
	cp 02h                    ; 55DA  FE 02
	jr nz,L_55C8              ; 55DC  20 EA
	ld a,(D_55E8)             ; 55DE  3A E8 55
	add a,05h                 ; 55E1  C6 05
	ld (D_55E8),a             ; 55E3  32 E8 55
	jr L_55C8                 ; 55E6  18 E0
D_55E8:
	db 00h	; 55E8 .
D_55E9:
	db 00h,00h	; 55E9 ..
D_55EB:
	db 00h	; 55EB .
D_55EC:
	db 11h,41h,81h,0D1h,31h,51h,0A1h,0F1h	; 55EC .A..1Q..
D_55F4:
	db 00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h	; 55F4 .............
D_5601:
	db 00h,00h	; 5601 ..
D_5603:
	db 00h,00h	; 5603 ..
D_5605:
	db 00h	; 5605 .
D_5606:
	db 00h	; 5606 .
;------------------------------------------------------------------------------------------
; PREPARA_GRAFICOS: copia los graficos de las figuras de la fase (lista CE7Dh) y los prepara con mascara (56DCh, 679Ah) y volteados (7831h).
PREPARA_GRAFICOS:
	ld hl,D_CE7D              ; 5607  21 7D CE
	ld a,(FASE)               ; 560A  3A 9F 7D
	and a                     ; 560D  A7
	jr z,L_5617               ; 560E  28 07
	ld b,a                    ; 5610  47
L_5611:
	ld e,(hl)                 ; 5611  5E
	ld d,00h                  ; 5612  16 00
	add hl,de                 ; 5614  19
	djnz L_5611               ; 5615  10 FA
L_5617:
	ld de,D_C3FC              ; 5617  11 FC C3
	ld (D_5601),de            ; 561A  ED 53 01 56
	ld a,12h                  ; 561E  3E 12
	ld (D_5606),a             ; 5620  32 06 56
	ld ix,D_7908              ; 5623  DD 21 08 79
	ld (D_5603),ix            ; 5627  DD 22 03 56
	ld iy,ENEMIGOS            ; 562B  FD 21 29 58
L_562F:
	inc hl                    ; 562F  23
	ld a,(hl)                 ; 5630  7E
	and 03h                   ; 5631  E6 03
	inc a                     ; 5633  3C
	ld b,a                    ; 5634  47
	ld a,(hl)                 ; 5635  7E
	and 0FCh                  ; 5636  E6 FC
	rra                       ; 5638  1F
	rra                       ; 5639  1F
	push bc                   ; 563A  C5
	push hl                   ; 563B  E5
	push iy                   ; 563C  FD E5
	ld hl,D_927C              ; 563E  21 7C 92
	and a                     ; 5641  A7
	jr z,L_564B               ; 5642  28 07
	ld de,0120h               ; 5644  11 20 01
	ld b,a                    ; 5647  47
L_5648:
	add hl,de                 ; 5648  19
	djnz L_5648               ; 5649  10 FD
L_564B:
	ld ix,(D_5603)            ; 564B  DD 2A 03 56
	ld bc,0010h               ; 564F  01 10 00
	add ix,bc                 ; 5652  DD 09
	ld (D_5603),ix            ; 5654  DD 22 03 56
	ld de,(D_5601)            ; 5658  ED 5B 01 56
	call GRAFICO_FIGURA       ; 565C  CD DC 56
	pop iy                    ; 565F  FD E1
	pop hl                    ; 5661  E1
	pop bc                    ; 5662  C1
	inc hl                    ; 5663  23
	ld a,(hl)                 ; 5664  7E
	ld (D_5605),a             ; 5665  32 05 56
L_5668:
	ld a,(D_5605)             ; 5668  3A 05 56
	ld (iy+3),a               ; 566B  FD 77 03
	ld a,(D_5606)             ; 566E  3A 06 56
	ld (iy+4),a               ; 5671  FD 77 04
	ld (iy+5),00h             ; 5674  FD 36 05 00
	ld de,0007h               ; 5678  11 07 00
	add iy,de                 ; 567B  FD 19
	djnz L_5668               ; 567D  10 E9
	ld de,(D_5601)            ; 567F  ED 5B 01 56
	push hl                   ; 5683  E5
	ld hl,02A0h               ; 5684  21 A0 02
	add hl,de                 ; 5687  19
	ex de,hl                  ; 5688  EB
	ld (D_5601),de            ; 5689  ED 53 01 56
	pop hl                    ; 568D  E1
	ld a,(D_5606)             ; 568E  3A 06 56
	add a,04h                 ; 5691  C6 04
	cp 1Fh                    ; 5693  FE 1F
	jr nc,L_569D              ; 5695  30 06
	ld (D_5606),a             ; 5697  32 06 56
	jp L_562F                 ; 569A  C3 2F 56
L_569D:
	ld iy,D_60A9              ; 569D  FD 21 A9 60
	inc hl                    ; 56A1  23
	ld b,(hl)                 ; 56A2  46
	ld ix,ENEMIGOS            ; 56A3  DD 21 29 58
L_56A7:
	push bc                   ; 56A7  C5
	inc hl                    ; 56A8  23
	ld a,(hl)                 ; 56A9  7E
	and 1Fh                   ; 56AA  E6 1F
	push hl                   ; 56AC  E5
	ld hl,0000h               ; 56AD  21 00 00
	jr z,L_56B9               ; 56B0  28 07
	ld b,a                    ; 56B2  47
	ld de,0040h               ; 56B3  11 40 00
L_56B6:
	add hl,de                 ; 56B6  19
	djnz L_56B6               ; 56B7  10 FD
L_56B9:
	ld (iy+0),l               ; 56B9  FD 75 00
	ld (iy+1),h               ; 56BC  FD 74 01
	pop hl                    ; 56BF  E1
	ld a,(hl)                 ; 56C0  7E
	and 0E0h                  ; 56C1  E6 E0
	ld (iy+2),a               ; 56C3  FD 77 02
	ld bc,0003h               ; 56C6  01 03 00
	add iy,bc                 ; 56C9  FD 09
	ld bc,0007h               ; 56CB  01 07 00
	ld (ix+0),00h             ; 56CE  DD 36 00 00
	add ix,bc                 ; 56D2  DD 09
	pop bc                    ; 56D4  C1
	djnz L_56A7               ; 56D5  10 D0
	ld (ix+0),0FFh            ; 56D7  DD 36 00 FF
	ret                       ; 56DB  C9
GRAFICO_FIGURA:
	push de                   ; 56DC  D5
	ld (ix+0),l               ; 56DD  DD 75 00
	ld (ix+1),h               ; 56E0  DD 74 01
	ld bc,0090h               ; 56E3  01 90 00
	ldir                      ; 56E6  ED B0
	ld (ix+4),l               ; 56E8  DD 75 04
	ld (ix+5),h               ; 56EB  DD 74 05
	call HAZ_MASCARA          ; 56EE  CD 9A 67
	ex de,hl                  ; 56F1  EB
	pop hl                    ; 56F2  E1
	ld bc,0150h               ; 56F3  01 50 01
	ldir                      ; 56F6  ED B0
	ld ix,D_55F4              ; 56F8  DD 21 F4 55
	ld (ix+8),03h             ; 56FC  DD 36 08 03
	ld (ix+9),18h             ; 5700  DD 36 09 18
	ld (ix+10),l              ; 5704  DD 75 0A
	ld (ix+11),h              ; 5707  DD 74 0B
	ld a,04h                  ; 570A  3E 04
	ld (D_78A1),a             ; 570C  32 A1 78
	call VOLTEA_FIGURA        ; 570F  CD 31 78
	ld a,08h                  ; 5712  3E 08
	ld (D_78A1),a             ; 5714  32 A1 78
	ret                       ; 5717  C9
;------------------------------------------------------------------------------------------
; MUEVE_ENEMIGOS: hasta 16 enemigos de 7 bytes en 5829h; el tipo (+3) elige la rutina con el JR automodificado de 5752h.
MUEVE_ENEMIGOS:
	ld iy,ENEMIGOS            ; 5718  FD 21 29 58
	xor a                     ; 571C  AF
	ld (D_60E5),a             ; 571D  32 E5 60
L_5720:
	ld ix,ENEMIGO_ACTUAL      ; 5720  DD 21 B5 58
	ld a,(iy+0)               ; 5724  FD 7E 00
	cp 0FFh                   ; 5727  FE FF
	ret z                     ; 5729  C8
	ld (ix+0),a               ; 572A  DD 77 00
	ld a,(iy+1)               ; 572D  FD 7E 01
	ld (ix+1),a               ; 5730  DD 77 01
	ld a,(iy+2)               ; 5733  FD 7E 02
	ld (ix+2),a               ; 5736  DD 77 02
	ld a,(iy+4)               ; 5739  FD 7E 04
	ld (ix+12),a              ; 573C  DD 77 0C
	ld a,(iy+6)               ; 573F  FD 7E 06
	and a                     ; 5742  A7
	jp nz,ENEMIGO_MUERTO      ; 5743  C2 C0 5F
	ld a,(D_6FC9)             ; 5746  3A C9 6F
	and a                     ; 5749  A7
	jr nz,L_576C              ; 574A  20 20
	ld a,(iy+3)               ; 574C  FD 7E 03
	ld (D_5753),a             ; 574F  32 53 57
SALTO_ENEMIGO:
	jr SALTO_ENEMIGO          ; 5752  18 FE
	jp L_59AE                 ; 5754  C3 AE 59
	jp L_59E6                 ; 5757  C3 E6 59
	jp L_5B19                 ; 575A  C3 19 5B
	jp L_5CB7                 ; 575D  C3 B7 5C
	jp L_5CB7                 ; 5760  C3 B7 5C
	jp L_5CB7                 ; 5763  C3 B7 5C
	jp L_5DE2                 ; 5766  C3 E2 5D
	jp L_5DED                 ; 5769  C3 ED 5D
L_576C:
	call DIBUJA_FIGURA        ; 576C  CD 37 74
	ld a,(D_77BC)             ; 576F  3A BC 77
	and a                     ; 5772  A7
	jr nz,L_57E2              ; 5773  20 6D
	ld a,(FASE_SALTO)         ; 5775  3A 84 4B
	and a                     ; 5778  A7
	jr nz,L_57E2              ; 5779  20 67
	ld a,(D_6FC7)             ; 577B  3A C7 6F
	and a                     ; 577E  A7
	jr nz,L_57E2              ; 577F  20 61
	ld a,(JUGANDO)            ; 5781  3A DE 7B
	and a                     ; 5784  A7
	jr z,L_57E2               ; 5785  28 5B
	ld a,(iy+6)               ; 5787  FD 7E 06
	and a                     ; 578A  A7
	jr nz,L_57E2              ; 578B  20 55
	push ix                   ; 578D  DD E5
	push iy                   ; 578F  FD E5
	call L_580E               ; 5791  CD 0E 58
	ld ix,D_58C2              ; 5794  DD 21 C2 58
	ld (ix+1),h               ; 5798  DD 74 01
	ld (ix+2),a               ; 579B  DD 77 02
	ld (ix+0),l               ; 579E  DD 75 00
	ld (ix+8),02h             ; 57A1  DD 36 08 02
	ld (ix+9),10h             ; 57A5  DD 36 09 10
	push ix                   ; 57A9  DD E5
	ld ix,HUMPHREY            ; 57AB  DD 21 25 67
	call L_580E               ; 57AF  CD 0E 58
	ld iy,D_58CF              ; 57B2  FD 21 CF 58
	ld (iy+1),h               ; 57B6  FD 74 01
	ld (iy+2),a               ; 57B9  FD 77 02
	ld (iy+0),l               ; 57BC  FD 75 00
	ld (iy+8),02h             ; 57BF  FD 36 08 02
	ld (iy+9),10h             ; 57C3  FD 36 09 10
	pop ix                    ; 57C7  DD E1
	call CHOQUE               ; 57C9  CD ED 60
	pop iy                    ; 57CC  FD E1
	pop ix                    ; 57CE  DD E1
	jr nc,L_57E2              ; 57D0  30 10
	ld a,(D_6FC8)             ; 57D2  3A C8 6F
	and a                     ; 57D5  A7
	jr nz,L_57DE              ; 57D6  20 06
	xor a                     ; 57D8  AF
	ld (JUGANDO),a            ; 57D9  32 DE 7B
	jr L_57E2                 ; 57DC  18 04
L_57DE:
	ld (iy+6),01h             ; 57DE  FD 36 06 01
L_57E2:
	ld a,(ix+0)               ; 57E2  DD 7E 00
	ld (iy+0),a               ; 57E5  FD 77 00
	ld a,(ix+1)               ; 57E8  DD 7E 01
	ld (iy+1),a               ; 57EB  FD 77 01
	ld a,(ix+2)               ; 57EE  DD 7E 02
	ld (iy+2),a               ; 57F1  FD 77 02
	ld a,(ix+12)              ; 57F4  DD 7E 0C
	cp 12h                    ; 57F7  FE 12
	jr c,L_57FE               ; 57F9  38 03
	ld (iy+4),a               ; 57FB  FD 77 04
L_57FE:
	ld bc,0007h               ; 57FE  01 07 00
	add iy,bc                 ; 5801  FD 09
	ld a,(D_60E5)             ; 5803  3A E5 60
	add a,03h                 ; 5806  C6 03
	ld (D_60E5),a             ; 5808  32 E5 60
	jp L_5720                 ; 580B  C3 20 57
L_580E:
	ld l,(ix+0)               ; 580E  DD 6E 00
	ld h,(ix+1)               ; 5811  DD 66 01
	ld de,0004h               ; 5814  11 04 00
	add hl,de                 ; 5817  19
	ld a,l                    ; 5818  7D
	and 1Fh                   ; 5819  E6 1F
	cp 18h                    ; 581B  FE 18
	jr nc,L_5823              ; 581D  30 04
	ld de,0008h               ; 581F  11 08 00
	add hl,de                 ; 5822  19
L_5823:
	ld a,(ix+2)               ; 5823  DD 7E 02
	add a,04h                 ; 5826  C6 04
	ret                       ; 5828  C9
ENEMIGOS:
	db 00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h	; 5829 ................
	db 00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h	; 5839 ................
	db 00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h	; 5849 ................
	db 00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h	; 5859 ................
	db 00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h	; 5869 ................
	db 00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h	; 5879 ................
	db 00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h	; 5889 ................
	db 00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h	; 5899 ................
	db 00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h	; 58A9 ............
ENEMIGO_ACTUAL:
	db 00h,00h	; 58B5 ..
D_58B7:
	db 00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h	; 58B7 ...........
D_58C2:
	db 00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h	; 58C2 .............
D_58CF:
	db 00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h	; 58CF .............
L_58DC:
	ld l,(ix+0)               ; 58DC  DD 6E 00
	ld h,(ix+1)               ; 58DF  DD 66 01
	dec hl                    ; 58E2  2B
	dec hl                    ; 58E3  2B
	ld a,l                    ; 58E4  7D
	and 1Fh                   ; 58E5  E6 1F
	cp 18h                    ; 58E7  FE 18
	jr c,L_58F0               ; 58E9  38 05
	ld de,0008h               ; 58EB  11 08 00
	sbc hl,de                 ; 58EE  ED 52
L_58F0:
	ld a,l                    ; 58F0  7D
	and 07h                   ; 58F1  E6 07
	and a                     ; 58F3  A7
	jr z,L_58FC               ; 58F4  28 06
	ld a,l                    ; 58F6  7D
	and 0F8h                  ; 58F7  E6 F8
	add a,02h                 ; 58F9  C6 02
	ld l,a                    ; 58FB  6F
L_58FC:
	ld (ix+0),l               ; 58FC  DD 75 00
	ld (ix+1),h               ; 58FF  DD 74 01
L_5902:
	jp L_576C                 ; 5902  C3 6C 57
L_5905:
	ld l,(ix+0)               ; 5905  DD 6E 00
	ld h,(ix+1)               ; 5908  DD 66 01
	inc hl                    ; 590B  23
	inc hl                    ; 590C  23
	ld a,l                    ; 590D  7D
	and 07h                   ; 590E  E6 07
	cp 04h                    ; 5910  FE 04
	jr nz,L_5927              ; 5912  20 13
	ld de,0008h               ; 5914  11 08 00
	add hl,de                 ; 5917  19
	ld a,l                    ; 5918  7D
	and 1Fh                   ; 5919  E6 1F
	cp 18h                    ; 591B  FE 18
	jr c,L_5923               ; 591D  38 04
	ld de,0008h               ; 591F  11 08 00
	add hl,de                 ; 5922  19
L_5923:
	ld a,l                    ; 5923  7D
	and 0F8h                  ; 5924  E6 F8
	ld l,a                    ; 5926  6F
L_5927:
	ld (ix+0),l               ; 5927  DD 75 00
	ld (ix+1),h               ; 592A  DD 74 01
L_592D:
	jp L_576C                 ; 592D  C3 6C 57
L_5930:
	ld a,(ix+12)              ; 5930  DD 7E 0C
	xor 01h                   ; 5933  EE 01
	ld (ix+12),a              ; 5935  DD 77 0C
L_5938:
	ld l,(ix+2)               ; 5938  DD 6E 02
	dec l                     ; 593B  2D
	dec l                     ; 593C  2D
	dec l                     ; 593D  2D
	dec l                     ; 593E  2D
	ld a,l                    ; 593F  7D
	and 1Fh                   ; 5940  E6 1F
	cp 18h                    ; 5942  FE 18
	jr c,L_594A               ; 5944  38 04
	ld a,l                    ; 5946  7D
	sub 08h                   ; 5947  D6 08
	ld l,a                    ; 5949  6F
L_594A:
	ld (ix+2),l               ; 594A  DD 75 02
L_594D:
	jp L_576C                 ; 594D  C3 6C 57
L_5950:
	ld a,(ix+12)              ; 5950  DD 7E 0C
	xor 01h                   ; 5953  EE 01
	ld (ix+12),a              ; 5955  DD 77 0C
L_5958:
	ld l,(ix+2)               ; 5958  DD 6E 02
	inc l                     ; 595B  2C
	inc l                     ; 595C  2C
	inc l                     ; 595D  2C
	inc l                     ; 595E  2C
	ld a,l                    ; 595F  7D
	and 1Fh                   ; 5960  E6 1F
	cp 18h                    ; 5962  FE 18
	jr c,L_596A               ; 5964  38 04
	ld a,l                    ; 5966  7D
	add a,08h                 ; 5967  C6 08
	ld l,a                    ; 5969  6F
L_596A:
	ld (ix+2),l               ; 596A  DD 75 02
L_596D:
	jp L_576C                 ; 596D  C3 6C 57
L_5970:
	call CASILLA_DE           ; 5970  CD CC 67
	ld a,(D_6736)             ; 5973  3A 36 67
	jr L_598E                 ; 5976  18 16
L_5978:
	call CASILLA_DE           ; 5978  CD CC 67
	ld a,(D_6738)             ; 597B  3A 38 67
	jr L_598E                 ; 597E  18 0E
L_5980:
	call CASILLA_DE           ; 5980  CD CC 67
	ld a,(D_6733)             ; 5983  3A 33 67
	jr L_598E                 ; 5986  18 06
L_5988:
	call CASILLA_DE           ; 5988  CD CC 67
	ld a,(D_673B)             ; 598B  3A 3B 67
L_598E:
	cp 0Bh                    ; 598E  FE 0B
	ret z                     ; 5990  C8
	cp 1Ch                    ; 5991  FE 1C
	ret z                     ; 5993  C8
	cp 1Dh                    ; 5994  FE 1D
	ret z                     ; 5996  C8
	cp 1Eh                    ; 5997  FE 1E
	ret z                     ; 5999  C8
	cp 21h                    ; 599A  FE 21
	ret z                     ; 599C  C8
	cp 22h                    ; 599D  FE 22
	ret z                     ; 599F  C8
	cp 26h                    ; 59A0  FE 26
	ret z                     ; 59A2  C8
	cp 20h                    ; 59A3  FE 20
	ret z                     ; 59A5  C8
	cp 29h                    ; 59A6  FE 29
	ret c                     ; 59A8  D8
	cp 32h                    ; 59A9  FE 32
	ret nc                    ; 59AB  D0
	xor a                     ; 59AC  AF
	ret                       ; 59AD  C9
L_59AE:
	ld a,(iy+5)               ; 59AE  FD 7E 05
	and a                     ; 59B1  A7
	jr nz,L_59CD              ; 59B2  20 19
	ld a,(ix+0)               ; 59B4  DD 7E 00
	and 1Fh                   ; 59B7  E6 1F
	jr nz,L_59CA              ; 59B9  20 0F
	call L_5970               ; 59BB  CD 70 59
	jr nz,L_59CA              ; 59BE  20 0A
	ld (iy+5),01h             ; 59C0  FD 36 05 01
	inc (ix+12)               ; 59C4  DD 34 0C
	jp L_576C                 ; 59C7  C3 6C 57
L_59CA:
	jp L_58DC                 ; 59CA  C3 DC 58
L_59CD:
	ld a,(ix+0)               ; 59CD  DD 7E 00
	and 1Fh                   ; 59D0  E6 1F
	jr nz,L_59E3              ; 59D2  20 0F
	call L_5978               ; 59D4  CD 78 59
	jr nz,L_59E3              ; 59D7  20 0A
	ld (iy+5),00h             ; 59D9  FD 36 05 00
	dec (ix+12)               ; 59DD  DD 35 0C
	jp L_576C                 ; 59E0  C3 6C 57
L_59E3:
	jp L_5905                 ; 59E3  C3 05 59
L_59E6:
	ld a,(iy+5)               ; 59E6  FD 7E 05
	and a                     ; 59E9  A7
	jp z,L_5A86               ; 59EA  CA 86 5A
	dec a                     ; 59ED  3D
	jp z,L_5AD0               ; 59EE  CA D0 5A
	dec a                     ; 59F1  3D
	jr z,L_5A3D               ; 59F2  28 49
	ld a,(ix+2)               ; 59F4  DD 7E 02
	and 1Fh                   ; 59F7  E6 1F
	jp nz,L_5930              ; 59F9  C2 30 59
	call L_6175               ; 59FC  CD 75 61
	and 03h                   ; 59FF  E6 03
	cp 02h                    ; 5A01  FE 02
	jr z,L_5A12               ; 5A03  28 0D
	cp 03h                    ; 5A05  FE 03
	jr nz,L_5A1C              ; 5A07  20 13
	call L_5970               ; 5A09  CD 70 59
	jr z,L_5A1C               ; 5A0C  28 0E
L_5A0E:
	xor a                     ; 5A0E  AF
	jp L_5C40                 ; 5A0F  C3 40 5C
L_5A12:
	call L_5978               ; 5A12  CD 78 59
	jr z,L_5A1C               ; 5A15  28 05
L_5A17:
	ld a,01h                  ; 5A17  3E 01
	jp L_5C40                 ; 5A19  C3 40 5C
L_5A1C:
	call L_5980               ; 5A1C  CD 80 59
	jp nz,L_5930              ; 5A1F  C2 30 59
	call L_6175               ; 5A22  CD 75 61
	and 01h                   ; 5A25  E6 01
	jr z,L_5A2E               ; 5A27  28 05
	call L_5978               ; 5A29  CD 78 59
	jr nz,L_5A17              ; 5A2C  20 E9
L_5A2E:
	call L_5970               ; 5A2E  CD 70 59
	jr nz,L_5A0E              ; 5A31  20 DB
	call L_5978               ; 5A33  CD 78 59
	jr nz,L_5A17              ; 5A36  20 DF
	ld a,02h                  ; 5A38  3E 02
	jp L_5C40                 ; 5A3A  C3 40 5C
L_5A3D:
	ld a,(ix+2)               ; 5A3D  DD 7E 02
	and 1Fh                   ; 5A40  E6 1F
	jp nz,L_5950              ; 5A42  C2 50 59
	call L_6175               ; 5A45  CD 75 61
	and 03h                   ; 5A48  E6 03
	cp 02h                    ; 5A4A  FE 02
	jr z,L_5A5A               ; 5A4C  28 0C
	cp 03h                    ; 5A4E  FE 03
	jr nz,L_5A62              ; 5A50  20 10
	call L_5970               ; 5A52  CD 70 59
	jr z,L_5A62               ; 5A55  28 0B
	jp L_5A0E                 ; 5A57  C3 0E 5A
L_5A5A:
	call L_5978               ; 5A5A  CD 78 59
	jr z,L_5A62               ; 5A5D  28 03
	jp L_5A17                 ; 5A5F  C3 17 5A
L_5A62:
	call L_5988               ; 5A62  CD 88 59
	jp nz,L_5950              ; 5A65  C2 50 59
	call L_6175               ; 5A68  CD 75 61
	and 01h                   ; 5A6B  E6 01
	jr z,L_5A75               ; 5A6D  28 06
	call L_5978               ; 5A6F  CD 78 59
	jp nz,L_5A17              ; 5A72  C2 17 5A
L_5A75:
	call L_5970               ; 5A75  CD 70 59
	jp nz,L_5A0E              ; 5A78  C2 0E 5A
	call L_5978               ; 5A7B  CD 78 59
	jp nz,L_5A17              ; 5A7E  C2 17 5A
	ld a,03h                  ; 5A81  3E 03
	jp L_5C40                 ; 5A83  C3 40 5C
L_5A86:
	ld a,(ix+0)               ; 5A86  DD 7E 00
	and 1Fh                   ; 5A89  E6 1F
	jp nz,L_58DC              ; 5A8B  C2 DC 58
	call L_6175               ; 5A8E  CD 75 61
	and 03h                   ; 5A91  E6 03
	cp 02h                    ; 5A93  FE 02
	jr z,L_5AA5               ; 5A95  28 0E
	cp 03h                    ; 5A97  FE 03
	jr nz,L_5AAF              ; 5A99  20 14
	call L_5988               ; 5A9B  CD 88 59
	jr z,L_5AAF               ; 5A9E  28 0F
L_5AA0:
	ld a,02h                  ; 5AA0  3E 02
	jp L_5C40                 ; 5AA2  C3 40 5C
L_5AA5:
	call L_5980               ; 5AA5  CD 80 59
	jr z,L_5AAF               ; 5AA8  28 05
L_5AAA:
	ld a,03h                  ; 5AAA  3E 03
	jp L_5C40                 ; 5AAC  C3 40 5C
L_5AAF:
	call L_5970               ; 5AAF  CD 70 59
	jp nz,L_58DC              ; 5AB2  C2 DC 58
	call L_6175               ; 5AB5  CD 75 61
	and 01h                   ; 5AB8  E6 01
	jr z,L_5AC1               ; 5ABA  28 05
	call L_5980               ; 5ABC  CD 80 59
	jr nz,L_5AAA              ; 5ABF  20 E9
L_5AC1:
	call L_5988               ; 5AC1  CD 88 59
	jr nz,L_5AA0              ; 5AC4  20 DA
	call L_5980               ; 5AC6  CD 80 59
	jr nz,L_5AAA              ; 5AC9  20 DF
	ld a,01h                  ; 5ACB  3E 01
	jp L_5C40                 ; 5ACD  C3 40 5C
L_5AD0:
	ld a,(ix+0)               ; 5AD0  DD 7E 00
	and 1Fh                   ; 5AD3  E6 1F
	jp nz,L_5905              ; 5AD5  C2 05 59
	call L_6175               ; 5AD8  CD 75 61
	and 03h                   ; 5ADB  E6 03
	cp 02h                    ; 5ADD  FE 02
	jr z,L_5AEF               ; 5ADF  28 0E
	cp 03h                    ; 5AE1  FE 03
	jr nz,L_5AF9              ; 5AE3  20 14
	call L_5988               ; 5AE5  CD 88 59
	jr z,L_5AF9               ; 5AE8  28 0F
L_5AEA:
	ld a,02h                  ; 5AEA  3E 02
	jp L_5C40                 ; 5AEC  C3 40 5C
L_5AEF:
	call L_5980               ; 5AEF  CD 80 59
	jr z,L_5AF9               ; 5AF2  28 05
L_5AF4:
	ld a,03h                  ; 5AF4  3E 03
	jp L_5C40                 ; 5AF6  C3 40 5C
L_5AF9:
	call L_5978               ; 5AF9  CD 78 59
	jp nz,L_5905              ; 5AFC  C2 05 59
	call L_6175               ; 5AFF  CD 75 61
	and 01h                   ; 5B02  E6 01
	jr z,L_5B0B               ; 5B04  28 05
	call L_5980               ; 5B06  CD 80 59
	jr nz,L_5AF4              ; 5B09  20 E9
L_5B0B:
	call L_5988               ; 5B0B  CD 88 59
	jr nz,L_5AEA              ; 5B0E  20 DA
	call L_5980               ; 5B10  CD 80 59
	jr nz,L_5AF4              ; 5B13  20 DF
	xor a                     ; 5B15  AF
	jp L_5C40                 ; 5B16  C3 40 5C
L_5B19:
	ld a,(ix+0)               ; 5B19  DD 7E 00
	and 1Fh                   ; 5B1C  E6 1F
	jr nz,L_5B27              ; 5B1E  20 07
	ld a,(ix+2)               ; 5B20  DD 7E 02
	and 1Fh                   ; 5B23  E6 1F
	jr z,L_5B2D               ; 5B25  28 06
L_5B27:
	ld a,(iy+5)               ; 5B27  FD 7E 05
	jp L_5C40                 ; 5B2A  C3 40 5C
L_5B2D:
	ld a,00h                  ; 5B2D  3E 00
	ld (D_5CB0),a             ; 5B2F  32 B0 5C
	ld hl,D_5CAD              ; 5B32  21 AD 5C
	push hl                   ; 5B35  E5
	ld b,03h                  ; 5B36  06 03
L_5B38:
	ld (hl),05h               ; 5B38  36 05
	inc hl                    ; 5B3A  23
	djnz L_5B38               ; 5B3B  10 FB
	pop de                    ; 5B3D  D1
	ld a,(iy+5)               ; 5B3E  FD 7E 05
	push af                   ; 5B41  F5
	cp 01h                    ; 5B42  FE 01
	jr z,L_5B54               ; 5B44  28 0E
	push de                   ; 5B46  D5
	call L_5970               ; 5B47  CD 70 59
	pop de                    ; 5B4A  D1
	jr z,L_5B54               ; 5B4B  28 07
	xor a                     ; 5B4D  AF
	ld (de),a                 ; 5B4E  12
	inc de                    ; 5B4F  13
	ld hl,D_5CB0              ; 5B50  21 B0 5C
	inc (hl)                  ; 5B53  34
L_5B54:
	pop af                    ; 5B54  F1
	push af                   ; 5B55  F5
	and a                     ; 5B56  A7
	jr z,L_5B68               ; 5B57  28 0F
	push de                   ; 5B59  D5
	call L_5978               ; 5B5A  CD 78 59
	pop de                    ; 5B5D  D1
	jr z,L_5B68               ; 5B5E  28 08
	ld a,01h                  ; 5B60  3E 01
	ld (de),a                 ; 5B62  12
	inc de                    ; 5B63  13
	ld hl,D_5CB0              ; 5B64  21 B0 5C
	inc (hl)                  ; 5B67  34
L_5B68:
	pop af                    ; 5B68  F1
	push af                   ; 5B69  F5
	cp 03h                    ; 5B6A  FE 03
	jr z,L_5B7D               ; 5B6C  28 0F
	push de                   ; 5B6E  D5
	call L_5988               ; 5B6F  CD 88 59
	pop de                    ; 5B72  D1
	jr z,L_5B7D               ; 5B73  28 08
	ld a,02h                  ; 5B75  3E 02
	ld (de),a                 ; 5B77  12
	inc de                    ; 5B78  13
	ld hl,D_5CB0              ; 5B79  21 B0 5C
	inc (hl)                  ; 5B7C  34
L_5B7D:
	pop af                    ; 5B7D  F1
	cp 02h                    ; 5B7E  FE 02
	jr z,L_5B91               ; 5B80  28 0F
	push de                   ; 5B82  D5
	call L_5980               ; 5B83  CD 80 59
	pop de                    ; 5B86  D1
	jr z,L_5B91               ; 5B87  28 08
	ld a,03h                  ; 5B89  3E 03
	ld (de),a                 ; 5B8B  12
	inc de                    ; 5B8C  13
	ld hl,D_5CB0              ; 5B8D  21 B0 5C
	inc (hl)                  ; 5B90  34
L_5B91:
	ld a,(D_5CB0)             ; 5B91  3A B0 5C
	and a                     ; 5B94  A7
	jr nz,L_5B9F              ; 5B95  20 08
	ld a,(iy+5)               ; 5B97  FD 7E 05
	xor 01h                   ; 5B9A  EE 01
	jp L_5C40                 ; 5B9C  C3 40 5C
L_5B9F:
	cp 01h                    ; 5B9F  FE 01
	jr nz,L_5BA9              ; 5BA1  20 06
	ld a,(D_5CAD)             ; 5BA3  3A AD 5C
	jp L_5C40                 ; 5BA6  C3 40 5C
L_5BA9:
	ld a,(D_5CB3)             ; 5BA9  3A B3 5C
	ld (D_5CB1),a             ; 5BAC  32 B1 5C
	ld de,(HUMPHREY)          ; 5BAF  ED 5B 25 67
	ld hl,(ENEMIGO_ACTUAL)    ; 5BB3  2A B5 58
	and a                     ; 5BB6  A7
	sbc hl,de                 ; 5BB7  ED 52
	jr nc,L_5BCB              ; 5BB9  30 10
	ld de,(ENEMIGO_ACTUAL)    ; 5BBB  ED 5B B5 58
	ld hl,(HUMPHREY)          ; 5BBF  2A 25 67
	and a                     ; 5BC2  A7
	sbc hl,de                 ; 5BC3  ED 52
	ld a,(D_5CB4)             ; 5BC5  3A B4 5C
	ld (D_5CB1),a             ; 5BC8  32 B1 5C
L_5BCB:
	push hl                   ; 5BCB  E5
	ld a,(D_5CB5)             ; 5BCC  3A B5 5C
	ld (D_5CB2),a             ; 5BCF  32 B2 5C
	ld de,(D_6727)            ; 5BD2  ED 5B 27 67
	ld d,00h                  ; 5BD6  16 00
	ld a,e                    ; 5BD8  7B
	cp 0C8h                   ; 5BD9  FE C8
	jr c,L_5BDF               ; 5BDB  38 02
	xor a                     ; 5BDD  AF
	ld e,a                    ; 5BDE  5F
L_5BDF:
	ld hl,(D_58B7)            ; 5BDF  2A B7 58
	ld h,00h                  ; 5BE2  26 00
	and a                     ; 5BE4  A7
	sbc hl,de                 ; 5BE5  ED 52
	ex de,hl                  ; 5BE7  EB
	jr nc,L_5BFF              ; 5BE8  30 15
	ld a,(D_5CB6)             ; 5BEA  3A B6 5C
	ld (D_5CB2),a             ; 5BED  32 B2 5C
	ld de,(D_58B7)            ; 5BF0  ED 5B B7 58
	ld d,00h                  ; 5BF4  16 00
	ld hl,(D_6727)            ; 5BF6  2A 27 67
	ld h,00h                  ; 5BF9  26 00
	and a                     ; 5BFB  A7
	sbc hl,de                 ; 5BFC  ED 52
	ex de,hl                  ; 5BFE  EB
L_5BFF:
	pop hl                    ; 5BFF  E1
	and a                     ; 5C00  A7
	sbc hl,de                 ; 5C01  ED 52
	jr c,L_5C0E               ; 5C03  38 09
	ld a,(D_5CB2)             ; 5C05  3A B2 5C
	ld c,a                    ; 5C08  4F
	ld a,(D_5CB1)             ; 5C09  3A B1 5C
	jr L_5C15                 ; 5C0C  18 07
L_5C0E:
	ld a,(D_5CB1)             ; 5C0E  3A B1 5C
	ld c,a                    ; 5C11  4F
	ld a,(D_5CB2)             ; 5C12  3A B2 5C
L_5C15:
	ld b,03h                  ; 5C15  06 03
	ld hl,D_5CAD              ; 5C17  21 AD 5C
L_5C1A:
	ld e,(hl)                 ; 5C1A  5E
	cp e                      ; 5C1B  BB
	jp z,L_5C40               ; 5C1C  CA 40 5C
	inc hl                    ; 5C1F  23
	djnz L_5C1A               ; 5C20  10 F8
	ld a,c                    ; 5C22  79
	ld b,03h                  ; 5C23  06 03
	ld hl,D_5CAD              ; 5C25  21 AD 5C
L_5C28:
	ld e,(hl)                 ; 5C28  5E
	cp e                      ; 5C29  BB
	jp z,L_5C40               ; 5C2A  CA 40 5C
	inc hl                    ; 5C2D  23
	djnz L_5C28               ; 5C2E  10 F8
	call L_6175               ; 5C30  CD 75 61
	and 01h                   ; 5C33  E6 01
	jr z,L_5C3D               ; 5C35  28 06
	ld a,(D_5CAD)             ; 5C37  3A AD 5C
	jp L_5C40                 ; 5C3A  C3 40 5C
L_5C3D:
	ld a,(D_5CAE)             ; 5C3D  3A AE 5C
L_5C40:
	ld (iy+5),a               ; 5C40  FD 77 05
	and a                     ; 5C43  A7
	jr nz,L_5C55              ; 5C44  20 0F
	ld a,(ix+12)              ; 5C46  DD 7E 0C
	add a,02h                 ; 5C49  C6 02
	and 0FCh                  ; 5C4B  E6 FC
	sub 02h                   ; 5C4D  D6 02
	ld (ix+12),a              ; 5C4F  DD 77 0C
	jp L_58DC                 ; 5C52  C3 DC 58
L_5C55:
	dec a                     ; 5C55  3D
	jr nz,L_5C66              ; 5C56  20 0E
	ld a,(ix+12)              ; 5C58  DD 7E 0C
	add a,02h                 ; 5C5B  C6 02
	and 0FCh                  ; 5C5D  E6 FC
	dec a                     ; 5C5F  3D
	ld (ix+12),a              ; 5C60  DD 77 0C
	jp L_5905                 ; 5C63  C3 05 59
L_5C66:
	dec a                     ; 5C66  3D
	jr nz,L_5C8B              ; 5C67  20 22
	ld a,(ix+2)               ; 5C69  DD 7E 02
	and 07h                   ; 5C6C  E6 07
	jr z,L_5C7E               ; 5C6E  28 0E
	ld a,(ix+12)              ; 5C70  DD 7E 0C
	add a,02h                 ; 5C73  C6 02
	and 0FCh                  ; 5C75  E6 FC
	inc a                     ; 5C77  3C
	ld (ix+12),a              ; 5C78  DD 77 0C
	jp L_5950                 ; 5C7B  C3 50 59
L_5C7E:
	ld a,(ix+12)              ; 5C7E  DD 7E 0C
	add a,02h                 ; 5C81  C6 02
	and 0FCh                  ; 5C83  E6 FC
	ld (ix+12),a              ; 5C85  DD 77 0C
	jp L_5950                 ; 5C88  C3 50 59
L_5C8B:
	ld a,(ix+2)               ; 5C8B  DD 7E 02
	and 07h                   ; 5C8E  E6 07
	jr z,L_5CA0               ; 5C90  28 0E
	ld a,(ix+12)              ; 5C92  DD 7E 0C
	add a,02h                 ; 5C95  C6 02
	and 0FCh                  ; 5C97  E6 FC
	inc a                     ; 5C99  3C
	ld (ix+12),a              ; 5C9A  DD 77 0C
	jp L_5930                 ; 5C9D  C3 30 59
L_5CA0:
	ld a,(ix+12)              ; 5CA0  DD 7E 0C
	add a,02h                 ; 5CA3  C6 02
	and 0FCh                  ; 5CA5  E6 FC
	ld (ix+12),a              ; 5CA7  DD 77 0C
	jp L_5930                 ; 5CAA  C3 30 59
D_5CAD:
	db 00h	; 5CAD .
D_5CAE:
	db 00h,00h	; 5CAE ..
D_5CB0:
	db 00h	; 5CB0 .
D_5CB1:
	db 00h	; 5CB1 .
D_5CB2:
	db 00h	; 5CB2 .
D_5CB3:
	db 00h	; 5CB3 .
D_5CB4:
	db 01h	; 5CB4 .
D_5CB5:
	db 03h	; 5CB5 .
D_5CB6:
	db 02h	; 5CB6 .
L_5CB7:
	ld a,(iy+5)               ; 5CB7  FD 7E 05
	cp 02h                    ; 5CBA  FE 02
	jr c,L_5CE6               ; 5CBC  38 28
	ld de,(HUMPHREY)          ; 5CBE  ED 5B 25 67
	ld hl,(ENEMIGO_ACTUAL)    ; 5CC2  2A B5 58
	and a                     ; 5CC5  A7
	sbc hl,de                 ; 5CC6  ED 52
	ld de,001Fh               ; 5CC8  11 1F 00
	and a                     ; 5CCB  A7
	sbc hl,de                 ; 5CCC  ED 52
	jp c,L_5D6F               ; 5CCE  DA 6F 5D
	ld de,(ENEMIGO_ACTUAL)    ; 5CD1  ED 5B B5 58
	ld hl,(HUMPHREY)          ; 5CD5  2A 25 67
	sbc hl,de                 ; 5CD8  ED 52
	ld de,0013h               ; 5CDA  11 13 00
	and a                     ; 5CDD  A7
	sbc hl,de                 ; 5CDE  ED 52
	jp c,L_5D6F               ; 5CE0  DA 6F 5D
	jp L_5DD2                 ; 5CE3  C3 D2 5D
L_5CE6:
	ld de,(D_6727)            ; 5CE6  ED 5B 27 67
	ld d,00h                  ; 5CEA  16 00
	ld a,e                    ; 5CEC  7B
	cp 0C8h                   ; 5CED  FE C8
	jr c,L_5CF2               ; 5CEF  38 01
	xor a                     ; 5CF1  AF
L_5CF2:
	ld e,a                    ; 5CF2  5F
	ld hl,(D_58B7)            ; 5CF3  2A B7 58
	ld h,00h                  ; 5CF6  26 00
	and a                     ; 5CF8  A7
	sbc hl,de                 ; 5CF9  ED 52
	ld de,001Dh               ; 5CFB  11 1D 00
	and a                     ; 5CFE  A7
	sbc hl,de                 ; 5CFF  ED 52
	jr c,L_5D19               ; 5D01  38 16
	ld de,(D_58B7)            ; 5D03  ED 5B B7 58
	ld d,00h                  ; 5D07  16 00
	ld hl,(D_6727)            ; 5D09  2A 27 67
	ld h,00h                  ; 5D0C  26 00
	sbc hl,de                 ; 5D0E  ED 52
	ld de,0015h               ; 5D10  11 15 00
	and a                     ; 5D13  A7
	sbc hl,de                 ; 5D14  ED 52
	jp nc,L_5DD2              ; 5D16  D2 D2 5D
L_5D19:
	ld de,(ENEMIGO_ACTUAL)    ; 5D19  ED 5B B5 58
	ld hl,(HUMPHREY)          ; 5D1D  2A 25 67
	and a                     ; 5D20  A7
	sbc hl,de                 ; 5D21  ED 52
	jr c,L_5D4A               ; 5D23  38 25
	ld a,(iy+5)               ; 5D25  FD 7E 05
	and a                     ; 5D28  A7
	jp z,L_5DD2               ; 5D29  CA D2 5D
	call L_5978               ; 5D2C  CD 78 59
	jp z,L_5DD2               ; 5D2F  CA D2 5D
	ld a,0C9h                 ; 5D32  3E C9
	ld (L_592D),a             ; 5D34  32 2D 59
	call L_5905               ; 5D37  CD 05 59
	call L_5978               ; 5D3A  CD 78 59
	jr z,L_5D42               ; 5D3D  28 03
	call L_5905               ; 5D3F  CD 05 59
L_5D42:
	ld a,0C3h                 ; 5D42  3E C3
	ld (L_592D),a             ; 5D44  32 2D 59
	jp L_5DD2                 ; 5D47  C3 D2 5D
L_5D4A:
	ld a,(iy+5)               ; 5D4A  FD 7E 05
	and a                     ; 5D4D  A7
	jp nz,L_5DD2              ; 5D4E  C2 D2 5D
	call L_5970               ; 5D51  CD 70 59
	jp z,L_5DD2               ; 5D54  CA D2 5D
	ld a,0C9h                 ; 5D57  3E C9
	ld (L_5902),a             ; 5D59  32 02 59
	call L_58DC               ; 5D5C  CD DC 58
	call L_5970               ; 5D5F  CD 70 59
	jr z,L_5D67               ; 5D62  28 03
	call L_58DC               ; 5D64  CD DC 58
L_5D67:
	ld a,0C3h                 ; 5D67  3E C3
	ld (L_5902),a             ; 5D69  32 02 59
	jp L_5DD2                 ; 5D6C  C3 D2 5D
L_5D6F:
	ld de,(D_58B7)            ; 5D6F  ED 5B B7 58
	ld d,00h                  ; 5D73  16 00
	ld hl,(D_6727)            ; 5D75  2A 27 67
	ld h,00h                  ; 5D78  26 00
	ld a,l                    ; 5D7A  7D
	cp 0C8h                   ; 5D7B  FE C8
	jr c,L_5D81               ; 5D7D  38 02
	xor a                     ; 5D7F  AF
	ld l,a                    ; 5D80  6F
L_5D81:
	and a                     ; 5D81  A7
	sbc hl,de                 ; 5D82  ED 52
	jr c,L_5DAC               ; 5D84  38 26
	ld a,(iy+5)               ; 5D86  FD 7E 05
	cp 02h                    ; 5D89  FE 02
	jp nz,L_5DD2              ; 5D8B  C2 D2 5D
	call L_5988               ; 5D8E  CD 88 59
	jp z,L_5DD2               ; 5D91  CA D2 5D
	ld a,0C9h                 ; 5D94  3E C9
	ld (L_596D),a             ; 5D96  32 6D 59
	call L_5950               ; 5D99  CD 50 59
	call L_5988               ; 5D9C  CD 88 59
	jr z,L_5DA4               ; 5D9F  28 03
	call L_5950               ; 5DA1  CD 50 59
L_5DA4:
	ld a,0C3h                 ; 5DA4  3E C3
	ld (L_596D),a             ; 5DA6  32 6D 59
	jp L_5DD2                 ; 5DA9  C3 D2 5D
L_5DAC:
	ld a,(iy+5)               ; 5DAC  FD 7E 05
	cp 03h                    ; 5DAF  FE 03
	jp nz,L_5DD2              ; 5DB1  C2 D2 5D
	call L_5980               ; 5DB4  CD 80 59
	jp z,L_5DD2               ; 5DB7  CA D2 5D
	ld a,0C9h                 ; 5DBA  3E C9
	ld (L_594D),a             ; 5DBC  32 4D 59
	call L_5930               ; 5DBF  CD 30 59
	call L_5980               ; 5DC2  CD 80 59
	jr z,L_5DCA               ; 5DC5  28 03
	call L_5930               ; 5DC7  CD 30 59
L_5DCA:
	ld a,0C3h                 ; 5DCA  3E C3
	ld (L_594D),a             ; 5DCC  32 4D 59
	jp L_5DD2                 ; 5DCF  C3 D2 5D
L_5DD2:
	ld a,(iy+3)               ; 5DD2  FD 7E 03
	cp 09h                    ; 5DD5  FE 09
	jp z,L_5B19               ; 5DD7  CA 19 5B
	cp 0Ch                    ; 5DDA  FE 0C
	jp z,L_59AE               ; 5DDC  CA AE 59
	jp L_59E6                 ; 5DDF  C3 E6 59
L_5DE2:
	call L_6175               ; 5DE2  CD 75 61
	and 01h                   ; 5DE5  E6 01
	jp z,L_59E6               ; 5DE7  CA E6 59
	jp L_5B19                 ; 5DEA  C3 19 5B
L_5DED:
	call L_6175               ; 5DED  CD 75 61
	and 03h                   ; 5DF0  E6 03
	jp z,L_5B19               ; 5DF2  CA 19 5B
	jp L_59E6                 ; 5DF5  C3 E6 59
;------------------------------------------------------------------------------------------
; MUEVE_MOSCAS: segunda lista de figuras (5FA6h), las moscas.
MUEVE_MOSCAS:
	ld a,(D_5FA5)             ; 5DF8  3A A5 5F
	xor 03h                   ; 5DFB  EE 03
	ld (D_5FA5),a             ; 5DFD  32 A5 5F
	ld iy,MOSCAS              ; 5E00  FD 21 A6 5F
L_5E04:
	ld ix,D_5FB3              ; 5E04  DD 21 B3 5F
	ld a,(iy+0)               ; 5E08  FD 7E 00
	cp 0FFh                   ; 5E0B  FE FF
	ret z                     ; 5E0D  C8
	ld (ix+0),a               ; 5E0E  DD 77 00
	ld a,(iy+1)               ; 5E11  FD 7E 01
	ld (ix+1),a               ; 5E14  DD 77 01
	ld a,(iy+2)               ; 5E17  FD 7E 02
	ld (ix+2),a               ; 5E1A  DD 77 02
	ld a,(iy+3)               ; 5E1D  FD 7E 03
	ld (ix+12),a              ; 5E20  DD 77 0C
	call L_6175               ; 5E23  CD 75 61
	and 1Fh                   ; 5E26  E6 1F
	jr nz,L_5E4A              ; 5E28  20 20
	ld a,(iy+4)               ; 5E2A  FD 7E 04
	and a                     ; 5E2D  A7
	jr z,L_5E3E               ; 5E2E  28 0E
	ld (iy+4),00h             ; 5E30  FD 36 04 00
	ld (ix+12),22h            ; 5E34  DD 36 0C 22
	ld (iy+5),26h             ; 5E38  FD 36 05 26
	jr L_5E4A                 ; 5E3C  18 0C
L_5E3E:
	ld (iy+4),01h             ; 5E3E  FD 36 04 01
	ld (ix+12),24h            ; 5E42  DD 36 0C 24
	ld (iy+5),28h             ; 5E46  FD 36 05 28
L_5E4A:
	ld hl,(D_5FB3)            ; 5E4A  2A B3 5F
	ld de,07A8h               ; 5E4D  11 A8 07
	and a                     ; 5E50  A7
	sbc hl,de                 ; 5E51  ED 52
	jr nc,L_5E6E              ; 5E53  30 19
	ld hl,(D_5FB3)            ; 5E55  2A B3 5F
	ld de,0030h               ; 5E58  11 30 00
	and a                     ; 5E5B  A7
	sbc hl,de                 ; 5E5C  ED 52
	jr nc,L_5E7A              ; 5E5E  30 1A
	ld (iy+4),01h             ; 5E60  FD 36 04 01
	ld (ix+12),24h            ; 5E64  DD 36 0C 24
	ld (iy+5),28h             ; 5E68  FD 36 05 28
	jr L_5E7A                 ; 5E6C  18 0C
L_5E6E:
	ld (iy+4),00h             ; 5E6E  FD 36 04 00
	ld (ix+12),22h            ; 5E72  DD 36 0C 22
	ld (iy+5),26h             ; 5E76  FD 36 05 26
L_5E7A:
	ld a,(iy+4)               ; 5E7A  FD 7E 04
	and a                     ; 5E7D  A7
	jr nz,L_5E92              ; 5E7E  20 12
	ld a,0C9h                 ; 5E80  3E C9
	ld (L_5902),a             ; 5E82  32 02 59
	call L_58DC               ; 5E85  CD DC 58
	call L_58DC               ; 5E88  CD DC 58
	ld a,0C3h                 ; 5E8B  3E C3
	ld (L_5902),a             ; 5E8D  32 02 59
	jr L_5EA2                 ; 5E90  18 10
L_5E92:
	ld a,0C9h                 ; 5E92  3E C9
	ld (L_592D),a             ; 5E94  32 2D 59
	call L_5905               ; 5E97  CD 05 59
	call L_5905               ; 5E9A  CD 05 59
	ld a,0C3h                 ; 5E9D  3E C3
	ld (L_592D),a             ; 5E9F  32 2D 59
L_5EA2:
	call L_6175               ; 5EA2  CD 75 61
	and 07h                   ; 5EA5  E6 07
	ld c,a                    ; 5EA7  4F
	ld a,(D_5FA5)             ; 5EA8  3A A5 5F
	cp c                      ; 5EAB  B9
	jr z,L_5ECC               ; 5EAC  28 1E
	ld a,(D_5FA5)             ; 5EAE  3A A5 5F
	xor 03h                   ; 5EB1  EE 03
	cp c                      ; 5EB3  B9
	jr nz,L_5EDF              ; 5EB4  20 29
	ld a,(ix+2)               ; 5EB6  DD 7E 02
	cp 0C0h                   ; 5EB9  FE C0
	jr nc,L_5EDF              ; 5EBB  30 22
	ld a,0C9h                 ; 5EBD  3E C9
	ld (L_596D),a             ; 5EBF  32 6D 59
	call L_5958               ; 5EC2  CD 58 59
	ld a,0C3h                 ; 5EC5  3E C3
	ld (L_596D),a             ; 5EC7  32 6D 59
	jr L_5EDF                 ; 5ECA  18 13
L_5ECC:
	ld a,(ix+2)               ; 5ECC  DD 7E 02
	and a                     ; 5ECF  A7
	jr z,L_5EDF               ; 5ED0  28 0D
	ld a,0C9h                 ; 5ED2  3E C9
	ld (L_594D),a             ; 5ED4  32 4D 59
	call L_5938               ; 5ED7  CD 38 59
	ld a,0C3h                 ; 5EDA  3E C3
	ld (L_594D),a             ; 5EDC  32 4D 59
L_5EDF:
	ld a,(ix+12)              ; 5EDF  DD 7E 0C
	xor 01h                   ; 5EE2  EE 01
	ld (ix+12),a              ; 5EE4  DD 77 0C
	call DIBUJA_FIGURA        ; 5EE7  CD 37 74
	ld a,(D_77BC)             ; 5EEA  3A BC 77
	and a                     ; 5EED  A7
	jr nz,L_5F5F              ; 5EEE  20 6F
	ld a,(FASE_SALTO)         ; 5EF0  3A 84 4B
	cp 02h                    ; 5EF3  FE 02
	jr c,L_5F5F               ; 5EF5  38 68
	push ix                   ; 5EF7  DD E5
	push iy                   ; 5EF9  FD E5
	call L_580E               ; 5EFB  CD 0E 58
	ld ix,D_58C2              ; 5EFE  DD 21 C2 58
	ld (ix+1),h               ; 5F02  DD 74 01
	ld (ix+2),a               ; 5F05  DD 77 02
	ld (ix+0),l               ; 5F08  DD 75 00
	ld (ix+8),02h             ; 5F0B  DD 36 08 02
	ld (ix+9),10h             ; 5F0F  DD 36 09 10
	push ix                   ; 5F13  DD E5
	ld ix,HUMPHREY            ; 5F15  DD 21 25 67
	call L_580E               ; 5F19  CD 0E 58
	ld iy,D_58CF              ; 5F1C  FD 21 CF 58
	ld (iy+1),h               ; 5F20  FD 74 01
	ld (iy+0),l               ; 5F23  FD 75 00
	cp 0C8h                   ; 5F26  FE C8
	jr c,L_5F38               ; 5F28  38 0E
	xor a                     ; 5F2A  AF
	ld (iy+2),a               ; 5F2B  FD 77 02
	ld (iy+8),04h             ; 5F2E  FD 36 08 04
	ld (iy+9),18h             ; 5F32  FD 36 09 18
	jr L_5F43                 ; 5F36  18 0B
L_5F38:
	ld (iy+2),a               ; 5F38  FD 77 02
	ld (iy+8),04h             ; 5F3B  FD 36 08 04
	ld (iy+9),20h             ; 5F3F  FD 36 09 20
L_5F43:
	pop ix                    ; 5F43  DD E1
	call CHOQUE               ; 5F45  CD ED 60
	pop iy                    ; 5F48  FD E1
	pop ix                    ; 5F4A  DD E1
	jr nc,L_5F5F              ; 5F4C  30 11
	xor a                     ; 5F4E  AF
	ld (JUGANDO),a            ; 5F4F  32 DE 7B
	ld (SALTO_PULSADO),a      ; 5F52  32 83 4B
	ld a,02h                  ; 5F55  3E 02
	ld (FASE_SALTO),a         ; 5F57  32 84 4B
	ld a,06h                  ; 5F5A  3E 06
	call PIDE_EFECTO          ; 5F5C  CD 03 40
L_5F5F:
	ld a,(ix+0)               ; 5F5F  DD 7E 00
	ld (iy+0),a               ; 5F62  FD 77 00
	ld a,(ix+1)               ; 5F65  DD 7E 01
	ld (iy+1),a               ; 5F68  FD 77 01
	ld a,(ix+2)               ; 5F6B  DD 7E 02
	ld (iy+2),a               ; 5F6E  FD 77 02
	ld a,(ix+12)              ; 5F71  DD 7E 0C
	ld (iy+3),a               ; 5F74  FD 77 03
	ld l,(iy+0)               ; 5F77  FD 6E 00
	ld h,(iy+1)               ; 5F7A  FD 66 01
	ld de,0020h               ; 5F7D  11 20 00
	add hl,de                 ; 5F80  19
	ld (ix+0),l               ; 5F81  DD 75 00
	ld (ix+1),h               ; 5F84  DD 74 01
	ld a,(iy+2)               ; 5F87  FD 7E 02
	add a,20h                 ; 5F8A  C6 20
	ld (ix+2),a               ; 5F8C  DD 77 02
	ld a,(iy+5)               ; 5F8F  FD 7E 05
	xor 01h                   ; 5F92  EE 01
	ld (iy+5),a               ; 5F94  FD 77 05
	ld (ix+12),a              ; 5F97  DD 77 0C
	call L_7979               ; 5F9A  CD 79 79
	ld bc,0006h               ; 5F9D  01 06 00
	add iy,bc                 ; 5FA0  FD 09
	jp L_5E04                 ; 5FA2  C3 04 5E
D_5FA5:
	db 03h	; 5FA5 .
MOSCAS:
	db 0C0h,00h,80h,22h,00h,26h,00h,06h,0A0h,22h,00h,26h,0FFh	; 5FA6 ...".&...".&.
D_5FB3:
	db 00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h	; 5FB3 .............
ENEMIGO_MUERTO:
	ld a,(iy+6)               ; 5FC0  FD 7E 06
	cp 05h                    ; 5FC3  FE 05
	jr nc,L_6027              ; 5FC5  30 60
	dec a                     ; 5FC7  3D
	jr nz,L_5FE5              ; 5FC8  20 1B
	call L_60E7               ; 5FCA  CD E7 60
	ld a,02h                  ; 5FCD  3E 02
	call PIDE_EFECTO          ; 5FCF  CD 03 40
	ld (iy+6),02h             ; 5FD2  FD 36 06 02
	ld a,(ix+0)               ; 5FD6  DD 7E 00
	and 0F8h                  ; 5FD9  E6 F8
	ld (ix+0),a               ; 5FDB  DD 77 00
	ld (ix+12),0Fh            ; 5FDE  DD 36 0C 0F
	jp L_576C                 ; 5FE2  C3 6C 57
L_5FE5:
	dec a                     ; 5FE5  3D
	jr nz,L_5FF3              ; 5FE6  20 0B
	ld (iy+6),03h             ; 5FE8  FD 36 06 03
	ld (ix+12),10h            ; 5FEC  DD 36 0C 10
	jp L_576C                 ; 5FF0  C3 6C 57
L_5FF3:
	dec a                     ; 5FF3  3D
	jr nz,L_6001              ; 5FF4  20 0B
	ld (iy+6),04h             ; 5FF6  FD 36 06 04
	ld (ix+12),11h            ; 5FFA  DD 36 0C 11
	jp L_576C                 ; 5FFE  C3 6C 57
L_6001:
	inc (iy+6)                ; 6001  FD 34 06
	ld bc,(D_60E5)            ; 6004  ED 4B E5 60
	push iy                   ; 6008  FD E5
	ld iy,D_60A9              ; 600A  FD 21 A9 60
	add iy,bc                 ; 600E  FD 09
	ld a,(iy+0)               ; 6010  FD 7E 00
	ld (ix+0),a               ; 6013  DD 77 00
	ld a,(iy+1)               ; 6016  FD 7E 01
	ld (ix+1),a               ; 6019  DD 77 01
	ld a,(iy+2)               ; 601C  FD 7E 02
	ld (ix+2),a               ; 601F  DD 77 02
	pop iy                    ; 6022  FD E1
	jp L_57E2                 ; 6024  C3 E2 57
L_6027:
	cp 12h                    ; 6027  FE 12
	jr nc,L_6031              ; 6029  30 06
	inc (iy+6)                ; 602B  FD 34 06
	jp L_57E2                 ; 602E  C3 E2 57
L_6031:
	sub 12h                   ; 6031  D6 12
	jr nz,L_6086              ; 6033  20 51
	ld bc,(D_60E5)            ; 6035  ED 4B E5 60
	push iy                   ; 6039  FD E5
	ld iy,D_60A9              ; 603B  FD 21 A9 60
	add iy,bc                 ; 603F  FD 09
	ld l,(iy+0)               ; 6041  FD 6E 00
	ld h,(iy+1)               ; 6044  FD 66 01
	ld de,0020h               ; 6047  11 20 00
	and a                     ; 604A  A7
	sbc hl,de                 ; 604B  ED 52
	ld de,(HUMPHREY)          ; 604D  ED 5B 25 67
	ex de,hl                  ; 6051  EB
	and a                     ; 6052  A7
	sbc hl,de                 ; 6053  ED 52
	jr c,L_6079               ; 6055  38 22
	ld a,h                    ; 6057  7C
	and a                     ; 6058  A7
	jr nz,L_6079              ; 6059  20 1E
	ld a,l                    ; 605B  7D
	cp 40h                    ; 605C  FE 40
	jr nc,L_6079              ; 605E  30 19
	ld a,(iy+2)               ; 6060  FD 7E 02
	cp 18h                    ; 6063  FE 18
	jr c,L_6069               ; 6065  38 02
	sub 20h                   ; 6067  D6 20
L_6069:
	ld c,a                    ; 6069  4F
	ld a,(D_6727)             ; 606A  3A 27 67
	sub c                     ; 606D  91
	jr c,L_6079               ; 606E  38 09
	cp 40h                    ; 6070  FE 40
	jr nc,L_6079              ; 6072  30 05
	pop iy                    ; 6074  FD E1
	jp L_57E2                 ; 6076  C3 E2 57
L_6079:
	ld (ix+12),0Fh            ; 6079  DD 36 0C 0F
	pop iy                    ; 607D  FD E1
	ld (iy+6),13h             ; 607F  FD 36 06 13
	jp L_576C                 ; 6083  C3 6C 57
L_6086:
	dec a                     ; 6086  3D
	jr nz,L_6094              ; 6087  20 0B
	ld (iy+6),14h             ; 6089  FD 36 06 14
	ld (ix+12),10h            ; 608D  DD 36 0C 10
	jp L_576C                 ; 6091  C3 6C 57
L_6094:
	dec a                     ; 6094  3D
	jr nz,L_60A2              ; 6095  20 0B
	ld (iy+6),15h             ; 6097  FD 36 06 15
	ld (ix+12),11h            ; 609B  DD 36 0C 11
	jp L_576C                 ; 609F  C3 6C 57
L_60A2:
	ld (iy+6),00h             ; 60A2  FD 36 06 00
	jp L_576C                 ; 60A6  C3 6C 57
D_60A9:
	db 00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h	; 60A9 ................
	db 00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h	; 60B9 ................
	db 00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h	; 60C9 ................
	db 00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h	; 60D9 ............
D_60E5:
	db 00h,00h	; 60E5 ..
L_60E7:
	ld bc,0502h               ; 60E7  01 02 05
	jp SUMA_PUNTOS            ; 60EA  C3 E7 4F
CHOQUE:
	call SOLAPA               ; 60ED  CD F2 60
	ccf                       ; 60F0  3F
	ret                       ; 60F1  C9
SOLAPA:
	ld e,(ix+0)               ; 60F2  DD 5E 00
	ld d,(ix+1)               ; 60F5  DD 56 01
	ld l,(iy+0)               ; 60F8  FD 6E 00
	ld h,(iy+1)               ; 60FB  FD 66 01
	and a                     ; 60FE  A7
	sbc hl,de                 ; 60FF  ED 52
	jr c,L_6120               ; 6101  38 1D
	ld a,h                    ; 6103  7C
	and a                     ; 6104  A7
	jr nz,L_6173              ; 6105  20 6C
	ld a,(ix+0)               ; 6107  DD 7E 00
	and 1Fh                   ; 610A  E6 1F
	ld c,a                    ; 610C  4F
	ld a,(ix+8)               ; 610D  DD 7E 08
L_6110:
	add a,a                   ; 6110  87
	add a,a                   ; 6111  87
	add a,a                   ; 6112  87
	ld b,a                    ; 6113  47
	add a,c                   ; 6114  81
	cp 19h                    ; 6115  FE 19
	ld a,b                    ; 6117  78
	jr c,L_611C               ; 6118  38 02
	add a,08h                 ; 611A  C6 08
L_611C:
	cp l                      ; 611C  BD
	ret c                     ; 611D  D8
	jr L_6136                 ; 611E  18 16
L_6120:
	ld a,l                    ; 6120  7D
	cpl                       ; 6121  2F
	ld l,a                    ; 6122  6F
	ld a,h                    ; 6123  7C
	cpl                       ; 6124  2F
	ld h,a                    ; 6125  67
	inc hl                    ; 6126  23
	ld a,h                    ; 6127  7C
	and a                     ; 6128  A7
	jr nz,L_6173              ; 6129  20 48
	ld a,(iy+0)               ; 612B  FD 7E 00
	and 1Fh                   ; 612E  E6 1F
	ld c,a                    ; 6130  4F
	ld a,(iy+8)               ; 6131  FD 7E 08
	jr L_6110                 ; 6134  18 DA
L_6136:
	ld e,(ix+2)               ; 6136  DD 5E 02
	ld d,00h                  ; 6139  16 00
	ld l,(iy+2)               ; 613B  FD 6E 02
	ld h,00h                  ; 613E  26 00
	and a                     ; 6140  A7
	sbc hl,de                 ; 6141  ED 52
	jr c,L_615D               ; 6143  38 18
	ld a,h                    ; 6145  7C
	and a                     ; 6146  A7
	jr nz,L_6173              ; 6147  20 2A
	ld a,(ix+2)               ; 6149  DD 7E 02
	and 1Fh                   ; 614C  E6 1F
	ld c,a                    ; 614E  4F
	ld a,(ix+9)               ; 614F  DD 7E 09
L_6152:
	ld b,a                    ; 6152  47
	add a,c                   ; 6153  81
	cp 19h                    ; 6154  FE 19
	ld a,b                    ; 6156  78
	jr c,L_615B               ; 6157  38 02
	add a,08h                 ; 6159  C6 08
L_615B:
	cp l                      ; 615B  BD
	ret                       ; 615C  C9
L_615D:
	ld a,l                    ; 615D  7D
	cpl                       ; 615E  2F
	ld l,a                    ; 615F  6F
	ld a,h                    ; 6160  7C
	cpl                       ; 6161  2F
	ld h,a                    ; 6162  67
	inc hl                    ; 6163  23
	ld a,h                    ; 6164  7C
	and a                     ; 6165  A7
	jr nz,L_6173              ; 6166  20 0B
	ld a,(iy+2)               ; 6168  FD 7E 02
	and 1Fh                   ; 616B  E6 1F
	ld c,a                    ; 616D  4F
	ld a,(iy+9)               ; 616E  FD 7E 09
	jr L_6152                 ; 6171  18 DF
L_6173:
	scf                       ; 6173  37
	ret                       ; 6174  C9
L_6175:
	ld hl,(D_6184)            ; 6175  2A 84 61
	inc hl                    ; 6178  23
	ld a,h                    ; 6179  7C
	and 1Fh                   ; 617A  E6 1F
	or 40h                    ; 617C  F6 40
	ld h,a                    ; 617E  67
	ld (D_6184),hl            ; 617F  22 84 61
	ld a,(hl)                 ; 6182  7E
	ret                       ; 6183  C9
D_6184:
	db 00h,00h	; 6184 ..
L_6186:
	ld a,r                    ; 6186  ED 5F
	ld l,a                    ; 6188  6F
	ld a,r                    ; 6189  ED 5F
	and 1Fh                   ; 618B  E6 1F
	ld h,a                    ; 618D  67
	ld (D_6184),hl            ; 618E  22 84 61
	ret                       ; 6191  C9
;------------------------------------------------------------------------------------------
; MUEVE_HUMPHREY: lee las cinco teclas y mueve a Humphrey por la rejilla; el salto (4B56h) va por fases en 4B84h.
MUEVE_HUMPHREY:
	ld ix,HUMPHREY            ; 6192  DD 21 25 67
	ld l,(ix+0)               ; 6196  DD 6E 00
	ld h,(ix+1)               ; 6199  DD 66 01
	push hl                   ; 619C  E5
	ld a,(ix+2)               ; 619D  DD 7E 02
	push af                   ; 61A0  F5
	ld a,01h                  ; 61A1  3E 01
	ld (D_657A),a             ; 61A3  32 7A 65
	push hl                   ; 61A6  E5
	call TECLA_DERECHA        ; 61A7  CD 2E 4B
	pop hl                    ; 61AA  E1
	jr nz,L_61EA              ; 61AB  20 3D
	xor a                     ; 61AD  AF
	ld (D_66E8),a             ; 61AE  32 E8 66
	ld (D_6BFA),a             ; 61B1  32 FA 6B
	ld a,(D_6579)             ; 61B4  3A 79 65
	and a                     ; 61B7  A7
	jr z,L_61BE               ; 61B8  28 04
	xor a                     ; 61BA  AF
	ld (D_657A),a             ; 61BB  32 7A 65
L_61BE:
	call L_6689               ; 61BE  CD 89 66
	call L_661D               ; 61C1  CD 1D 66
	ld ix,HUMPHREY            ; 61C4  DD 21 25 67
	jr z,L_622D               ; 61C8  28 63
	inc hl                    ; 61CA  23
	inc hl                    ; 61CB  23
	inc hl                    ; 61CC  23
	inc hl                    ; 61CD  23
	ld a,(FASE_SALTO)         ; 61CE  3A 84 4B
	and a                     ; 61D1  A7
	jr z,L_61DA               ; 61D2  28 06
	ld a,l                    ; 61D4  7D
	add a,08h                 ; 61D5  C6 08
	and 0F8h                  ; 61D7  E6 F8
	ld l,a                    ; 61D9  6F
L_61DA:
	ld a,l                    ; 61DA  7D
	and 1Fh                   ; 61DB  E6 1F
	cp 18h                    ; 61DD  FE 18
	jr c,L_622D               ; 61DF  38 4C
	ld a,l                    ; 61E1  7D
	add a,08h                 ; 61E2  C6 08
	ld l,a                    ; 61E4  6F
	jr nc,L_622D              ; 61E5  30 46
	inc h                     ; 61E7  24
	jr L_622D                 ; 61E8  18 43
L_61EA:
	push hl                   ; 61EA  E5
	call TECLA_IZQUIERDA      ; 61EB  CD 36 4B
	pop hl                    ; 61EE  E1
	jr nz,L_623A              ; 61EF  20 49
	ld a,01h                  ; 61F1  3E 01
	ld (D_66E8),a             ; 61F3  32 E8 66
	ld (D_6BFA),a             ; 61F6  32 FA 6B
	ld a,(D_6579)             ; 61F9  3A 79 65
	and a                     ; 61FC  A7
	jr nz,L_6208              ; 61FD  20 09
	ld a,(D_657A)             ; 61FF  3A 7A 65
	inc a                     ; 6202  3C
	and 01h                   ; 6203  E6 01
	ld (D_657A),a             ; 6205  32 7A 65
L_6208:
	call L_6689               ; 6208  CD 89 66
	call L_65F9               ; 620B  CD F9 65
	ld ix,HUMPHREY            ; 620E  DD 21 25 67
	jr z,L_622D               ; 6212  28 19
	dec hl                    ; 6214  2B
	dec hl                    ; 6215  2B
	dec hl                    ; 6216  2B
	dec hl                    ; 6217  2B
	ld a,(FASE_SALTO)         ; 6218  3A 84 4B
	and a                     ; 621B  A7
	jr z,L_6222               ; 621C  28 04
	ld a,l                    ; 621E  7D
	and 0F8h                  ; 621F  E6 F8
	ld l,a                    ; 6221  6F
L_6222:
	ld a,l                    ; 6222  7D
	and 1Fh                   ; 6223  E6 1F
	cp 18h                    ; 6225  FE 18
	jr c,L_622D               ; 6227  38 04
	ld a,l                    ; 6229  7D
	sub 08h                   ; 622A  D6 08
	ld l,a                    ; 622C  6F
L_622D:
	ld (ix+0),l               ; 622D  DD 75 00
	ld (ix+1),h               ; 6230  DD 74 01
	ld (ix+12),80h            ; 6233  DD 36 0C 80
	jp L_62EC                 ; 6237  C3 EC 62
L_623A:
	push hl                   ; 623A  E5
	call TECLA_ABAJO          ; 623B  CD 3E 4B
	pop hl                    ; 623E  E1
	jr nz,L_6292              ; 623F  20 51
	ld a,(D_66E8)             ; 6241  3A E8 66
	cp 02h                    ; 6244  FE 02
	call c,L_66F7             ; 6246  DC F7 66
	ld a,02h                  ; 6249  3E 02
	ld (D_66E8),a             ; 624B  32 E8 66
	ld (D_6BFA),a             ; 624E  32 FA 6B
	call L_6689               ; 6251  CD 89 66
	call L_6665               ; 6254  CD 65 66
	ld ix,HUMPHREY            ; 6257  DD 21 25 67
	jp z,L_62EC               ; 625B  CA EC 62
	ld l,(ix+2)               ; 625E  DD 6E 02
	inc hl                    ; 6261  23
	inc hl                    ; 6262  23
	inc hl                    ; 6263  23
	inc hl                    ; 6264  23
	ld a,(FASE_SALTO)         ; 6265  3A 84 4B
	and a                     ; 6268  A7
	jr z,L_6271               ; 6269  28 06
	inc hl                    ; 626B  23
	inc hl                    ; 626C  23
	inc hl                    ; 626D  23
	inc hl                    ; 626E  23
	jr L_6285                 ; 626F  18 14
L_6271:
	ld a,l                    ; 6271  7D
	and 04h                   ; 6272  E6 04
	jr z,L_6280               ; 6274  28 0A
	ld a,(D_657B)             ; 6276  3A 7B 65
	xor 02h                   ; 6279  EE 02
	ld (D_657B),a             ; 627B  32 7B 65
	jr L_6282                 ; 627E  18 02
L_6280:
	ld a,02h                  ; 6280  3E 02
L_6282:
	ld (ix+12),a              ; 6282  DD 77 0C
L_6285:
	ld a,l                    ; 6285  7D
	and 1Fh                   ; 6286  E6 1F
	cp 18h                    ; 6288  FE 18
	jr c,L_62E9               ; 628A  38 5D
	ld a,l                    ; 628C  7D
	add a,08h                 ; 628D  C6 08
	ld l,a                    ; 628F  6F
	jr L_62E9                 ; 6290  18 57
L_6292:
	push hl                   ; 6292  E5
	call TECLA_ARRIBA         ; 6293  CD 46 4B
	pop hl                    ; 6296  E1
	jr nz,L_62EC              ; 6297  20 53
	ld a,(D_66E8)             ; 6299  3A E8 66
	cp 02h                    ; 629C  FE 02
	call c,L_66F7             ; 629E  DC F7 66
	ld a,03h                  ; 62A1  3E 03
	ld (D_66E8),a             ; 62A3  32 E8 66
	ld (D_6BFA),a             ; 62A6  32 FA 6B
	call L_6689               ; 62A9  CD 89 66
	call L_6641               ; 62AC  CD 41 66
	ld ix,HUMPHREY            ; 62AF  DD 21 25 67
	jr z,L_62EC               ; 62B3  28 37
	ld l,(ix+2)               ; 62B5  DD 6E 02
	dec hl                    ; 62B8  2B
	dec hl                    ; 62B9  2B
	dec hl                    ; 62BA  2B
	dec hl                    ; 62BB  2B
	ld a,(FASE_SALTO)         ; 62BC  3A 84 4B
	and a                     ; 62BF  A7
	jr z,L_62C8               ; 62C0  28 06
	dec hl                    ; 62C2  2B
	dec hl                    ; 62C3  2B
	dec hl                    ; 62C4  2B
	dec hl                    ; 62C5  2B
	jr L_62DE                 ; 62C6  18 16
L_62C8:
	ld a,l                    ; 62C8  7D
	and 04h                   ; 62C9  E6 04
	jr z,L_62D7               ; 62CB  28 0A
	ld a,(D_657C)             ; 62CD  3A 7C 65
	xor 02h                   ; 62D0  EE 02
	ld (D_657C),a             ; 62D2  32 7C 65
	jr L_62D9                 ; 62D5  18 02
L_62D7:
	ld a,02h                  ; 62D7  3E 02
L_62D9:
	add a,03h                 ; 62D9  C6 03
	ld (ix+12),a              ; 62DB  DD 77 0C
L_62DE:
	ld a,l                    ; 62DE  7D
	and 1Fh                   ; 62DF  E6 1F
	cp 18h                    ; 62E1  FE 18
	jr c,L_62E9               ; 62E3  38 04
	ld a,l                    ; 62E5  7D
	sub 08h                   ; 62E6  D6 08
	ld l,a                    ; 62E8  6F
L_62E9:
	ld (ix+2),l               ; 62E9  DD 75 02
L_62EC:
	push hl                   ; 62EC  E5
	call LEE_SALTO            ; 62ED  CD 56 4B
	pop hl                    ; 62F0  E1
	ld a,(FASE_SALTO)         ; 62F1  3A 84 4B
	and a                     ; 62F4  A7
	jp z,L_6437               ; 62F5  CA 37 64
	dec a                     ; 62F8  3D
	ld (FASE_SALTO),a         ; 62F9  32 84 4B
	cp 02h                    ; 62FC  FE 02
	jp nc,L_63A4              ; 62FE  D2 A4 63
	ld a,(D_6578)             ; 6301  3A 78 65
	and a                     ; 6304  A7
	jr z,L_6355               ; 6305  28 4E
	xor a                     ; 6307  AF
	ld (D_6578),a             ; 6308  32 78 65
	pop af                    ; 630B  F1
	pop hl                    ; 630C  E1
	push hl                   ; 630D  E5
	push af                   ; 630E  F5
	ld (ix+2),a               ; 630F  DD 77 02
	ld (ix+1),h               ; 6312  DD 74 01
	ld (ix+0),l               ; 6315  DD 75 00
	call PINTA_BALDOSAS       ; 6318  CD 98 64
	ld a,05h                  ; 631B  3E 05
	call PIDE_EFECTO          ; 631D  CD 03 40
	ld l,(ix+0)               ; 6320  DD 6E 00
	ld h,(ix+1)               ; 6323  DD 66 01
	ld a,l                    ; 6326  7D
	sub 06h                   ; 6327  D6 06
	jr nc,L_632C              ; 6329  30 01
	dec h                     ; 632B  25
L_632C:
	and 0F8h                  ; 632C  E6 F8
	ld l,a                    ; 632E  6F
	and 1Fh                   ; 632F  E6 1F
	cp 18h                    ; 6331  FE 18
	jr c,L_6339               ; 6333  38 04
	ld a,l                    ; 6335  7D
	sub 08h                   ; 6336  D6 08
	ld l,a                    ; 6338  6F
L_6339:
	ld (ix+0),l               ; 6339  DD 75 00
	ld (ix+1),h               ; 633C  DD 74 01
	ld l,(ix+2)               ; 633F  DD 6E 02
	ld a,l                    ; 6342  7D
	and 0F8h                  ; 6343  E6 F8
	sub 08h                   ; 6345  D6 08
	ld l,a                    ; 6347  6F
	and 1Fh                   ; 6348  E6 1F
	cp 18h                    ; 634A  FE 18
	jr c,L_6352               ; 634C  38 04
	ld a,l                    ; 634E  7D
	sub 08h                   ; 634F  D6 08
	ld l,a                    ; 6351  6F
L_6352:
	ld (ix+2),l               ; 6352  DD 75 02
L_6355:
	ld a,(FASE_SALTO)         ; 6355  3A 84 4B
	and a                     ; 6358  A7
	jp z,L_63FD               ; 6359  CA FD 63
	ld (ix+12),07h            ; 635C  DD 36 0C 07
	ld iy,D_66E9              ; 6360  FD 21 E9 66
	ld l,(ix+0)               ; 6364  DD 6E 00
	ld h,(ix+1)               ; 6367  DD 66 01
	ld a,l                    ; 636A  7D
	and 1Fh                   ; 636B  E6 1F
	jr z,L_6374               ; 636D  28 05
	ld de,0018h               ; 636F  11 18 00
	jr L_6377                 ; 6372  18 03
L_6374:
	ld de,0010h               ; 6374  11 10 00
L_6377:
	add hl,de                 ; 6377  19
	ld (iy+0),l               ; 6378  FD 75 00
	ld (iy+1),h               ; 637B  FD 74 01
	ld l,(ix+2)               ; 637E  DD 6E 02
	ld a,l                    ; 6381  7D
	and 1Fh                   ; 6382  E6 1F
	jr z,L_638B               ; 6384  28 05
	ld de,0018h               ; 6386  11 18 00
	jr L_638E                 ; 6389  18 03
L_638B:
	ld de,0010h               ; 638B  11 10 00
L_638E:
	add hl,de                 ; 638E  19
	ld (iy+2),l               ; 638F  FD 75 02
	ld ix,D_66E9              ; 6392  DD 21 E9 66
	ld (ix+12),0Ah            ; 6396  DD 36 0C 0A
	call L_7979               ; 639A  CD 79 79
	ld ix,HUMPHREY            ; 639D  DD 21 25 67
	jp L_6437                 ; 63A1  C3 37 64
L_63A4:
	ld a,(D_66E4)             ; 63A4  3A E4 66
	xor 01h                   ; 63A7  EE 01
	ld (D_66E4),a             ; 63A9  32 E4 66
	ld (ix+12),a              ; 63AC  DD 77 0C
	ld iy,D_66E9              ; 63AF  FD 21 E9 66
	ld l,(ix+0)               ; 63B3  DD 6E 00
	ld h,(ix+1)               ; 63B6  DD 66 01
	ld a,l                    ; 63B9  7D
	and 1Fh                   ; 63BA  E6 1F
	cp 10h                    ; 63BC  FE 10
	jr nz,L_63C5              ; 63BE  20 05
	ld de,0030h               ; 63C0  11 30 00
	jr L_63C8                 ; 63C3  18 03
L_63C5:
	ld de,0028h               ; 63C5  11 28 00
L_63C8:
	add hl,de                 ; 63C8  19
	ld (iy+0),l               ; 63C9  FD 75 00
	ld (iy+1),h               ; 63CC  FD 74 01
	ld l,(ix+2)               ; 63CF  DD 6E 02
	ld a,l                    ; 63D2  7D
	and 1Fh                   ; 63D3  E6 1F
	cp 10h                    ; 63D5  FE 10
	jr nz,L_63DE              ; 63D7  20 05
	ld de,0030h               ; 63D9  11 30 00
	jr L_63E1                 ; 63DC  18 03
L_63DE:
	ld de,0028h               ; 63DE  11 28 00
L_63E1:
	add hl,de                 ; 63E1  19
	ld (iy+2),l               ; 63E2  FD 75 02
	ld ix,D_66E9              ; 63E5  DD 21 E9 66
	ld a,(D_66F6)             ; 63E9  3A F6 66
	xor 01h                   ; 63EC  EE 01
	ld (D_66F6),a             ; 63EE  32 F6 66
	ld (ix+12),a              ; 63F1  DD 77 0C
	call L_7979               ; 63F4  CD 79 79
	ld ix,HUMPHREY            ; 63F7  DD 21 25 67
	jr L_6437                 ; 63FB  18 3A
L_63FD:
	ld a,01h                  ; 63FD  3E 01
	ld (D_6578),a             ; 63FF  32 78 65
	ld l,(ix+0)               ; 6402  DD 6E 00
	ld h,(ix+1)               ; 6405  DD 66 01
	ld a,l                    ; 6408  7D
	add a,08h                 ; 6409  C6 08
	ld l,a                    ; 640B  6F
	and 1Fh                   ; 640C  E6 1F
	cp 18h                    ; 640E  FE 18
	jr c,L_6419               ; 6410  38 07
	ld a,l                    ; 6412  7D
	add a,08h                 ; 6413  C6 08
	ld l,a                    ; 6415  6F
	jr nc,L_6419              ; 6416  30 01
	inc h                     ; 6418  24
L_6419:
	ld (ix+0),l               ; 6419  DD 75 00
	ld (ix+1),h               ; 641C  DD 74 01
	ld l,(ix+2)               ; 641F  DD 6E 02
	ld a,l                    ; 6422  7D
	add a,08h                 ; 6423  C6 08
	ld l,a                    ; 6425  6F
	and 1Fh                   ; 6426  E6 1F
	cp 18h                    ; 6428  FE 18
	jr c,L_6430               ; 642A  38 04
	ld a,l                    ; 642C  7D
	add a,08h                 ; 642D  C6 08
	ld l,a                    ; 642F  6F
L_6430:
	ld (ix+2),l               ; 6430  DD 75 02
	ld (ix+12),80h            ; 6433  DD 36 0C 80
L_6437:
	pop af                    ; 6437  F1
	pop hl                    ; 6438  E1
	ld e,(ix+2)               ; 6439  DD 5E 02
	xor e                     ; 643C  AB
	jr z,L_6456               ; 643D  28 17
	call L_64EB               ; 643F  CD EB 64
	ld a,(FASE_SALTO)         ; 6442  3A 84 4B
	and a                     ; 6445  A7
	jr nz,L_6494              ; 6446  20 4C
	ld a,(ix+2)               ; 6448  DD 7E 02
	and 07h                   ; 644B  E6 07
	jr nz,L_6494              ; 644D  20 45
	ld a,07h                  ; 644F  3E 07
	call PIDE_EFECTO          ; 6451  CD 03 40
	jr L_6494                 ; 6454  18 3E
L_6456:
	ld a,(ix+0)               ; 6456  DD 7E 00
	xor l                     ; 6459  AD
	jr z,L_6473               ; 645A  28 17
	call L_64D0               ; 645C  CD D0 64
	ld a,(FASE_SALTO)         ; 645F  3A 84 4B
	and a                     ; 6462  A7
	jr nz,L_6494              ; 6463  20 2F
	ld a,(ix+0)               ; 6465  DD 7E 00
	and 07h                   ; 6468  E6 07
	jr nz,L_6494              ; 646A  20 28
	ld a,07h                  ; 646C  3E 07
	call PIDE_EFECTO          ; 646E  CD 03 40
	jr L_6494                 ; 6471  18 21
L_6473:
	ld a,(FASE_SALTO)         ; 6473  3A 84 4B
	and a                     ; 6476  A7
	jr nz,L_6494              ; 6477  20 1B
	ld a,(ix+0)               ; 6479  DD 7E 00
	and 07h                   ; 647C  E6 07
	jr z,L_6485               ; 647E  28 05
	ld a,07h                  ; 6480  3E 07
	call PIDE_EFECTO          ; 6482  CD 03 40
L_6485:
	ld (ix+12),80h            ; 6485  DD 36 0C 80
	ld l,(ix+0)               ; 6489  DD 6E 00
	ld a,(D_66E8)             ; 648C  3A E8 66
	cp 02h                    ; 648F  FE 02
	call c,L_66F7             ; 6491  DC F7 66
L_6494:
	call DIBUJA_FIGURA        ; 6494  CD 37 74
	ret                       ; 6497  C9
;------------------------------------------------------------------------------------------
; PINTA_BALDOSAS: mira las casillas que pisa Humphrey y las pinta (650Ah): suma puntos y descuenta del contador.
PINTA_BALDOSAS:
	call CASILLA_DE           ; 6498  CD CC 67
	ld hl,(CASILLA)           ; 649B  2A 42 67
	ld de,0041h               ; 649E  11 41 00
	add hl,de                 ; 64A1  19
	call PINTA_CASILLA        ; 64A2  CD 0A 65
	ld a,(ix+0)               ; 64A5  DD 7E 00
	and 1Fh                   ; 64A8  E6 1F
	jr z,L_64C2               ; 64AA  28 16
	inc hl                    ; 64AC  23
	call PINTA_CASILLA        ; 64AD  CD 0A 65
	ld a,(ix+2)               ; 64B0  DD 7E 02
	and 1Fh                   ; 64B3  E6 1F
	ret z                     ; 64B5  C8
	ld de,003Fh               ; 64B6  11 3F 00
	add hl,de                 ; 64B9  19
	call PINTA_CASILLA        ; 64BA  CD 0A 65
	inc hl                    ; 64BD  23
	call PINTA_CASILLA        ; 64BE  CD 0A 65
	ret                       ; 64C1  C9
L_64C2:
	ld a,(ix+2)               ; 64C2  DD 7E 02
	and 1Fh                   ; 64C5  E6 1F
	ret z                     ; 64C7  C8
	ld de,0040h               ; 64C8  11 40 00
	add hl,de                 ; 64CB  19
	call PINTA_CASILLA        ; 64CC  CD 0A 65
	ret                       ; 64CF  C9
L_64D0:
	ld a,(ix+0)               ; 64D0  DD 7E 00
	and 1Fh                   ; 64D3  E6 1F
	ret nz                    ; 64D5  C0
	call CASILLA_DE           ; 64D6  CD CC 67
	ld hl,(CASILLA)           ; 64D9  2A 42 67
	ld a,(FASE_SALTO)         ; 64DC  3A 84 4B
	and a                     ; 64DF  A7
	jr z,L_64E3               ; 64E0  28 01
	ret                       ; 64E2  C9
L_64E3:
	ld a,(D_6579)             ; 64E3  3A 79 65
	and a                     ; 64E6  A7
	jr z,L_651B               ; 64E7  28 32
	jr L_652D                 ; 64E9  18 42
L_64EB:
	ld a,(ix+2)               ; 64EB  DD 7E 02
	and 1Fh                   ; 64EE  E6 1F
	ret nz                    ; 64F0  C0
	call CASILLA_DE           ; 64F1  CD CC 67
	ld hl,(CASILLA)           ; 64F4  2A 42 67
	ld a,(FASE_SALTO)         ; 64F7  3A 84 4B
	and a                     ; 64FA  A7
	jr z,L_64FE               ; 64FB  28 01
	ret                       ; 64FD  C9
L_64FE:
	ld a,(D_66E8)             ; 64FE  3A E8 66
	cp 02h                    ; 6501  FE 02
	ret c                     ; 6503  D8
	dec a                     ; 6504  3D
	dec a                     ; 6505  3D
	jr z,L_6541               ; 6506  28 39
	jr L_654F                 ; 6508  18 45
PINTA_CASILLA:
	ld a,(hl)                 ; 650A  7E
	cp 0Bh                    ; 650B  FE 0B
	ret nc                    ; 650D  D0
	add a,40h                 ; 650E  C6 40
	ld (hl),a                 ; 6510  77
	call SUMA_BALDOSA         ; 6511  CD 77 50
	ld bc,0504h               ; 6514  01 04 05
	call SUMA_PUNTOS          ; 6517  CD E7 4F
	ret                       ; 651A  C9
L_651B:
	ld e,40h                  ; 651B  1E 40
	ld d,00h                  ; 651D  16 00
	add hl,de                 ; 651F  19
	ld a,(ix+2)               ; 6520  DD 7E 02
	and 1Fh                   ; 6523  E6 1F
	jr z,PINTA_CASILLA        ; 6525  28 E3
	call L_6563               ; 6527  CD 63 65
	add hl,de                 ; 652A  19
	jr PINTA_CASILLA          ; 652B  18 DD
L_652D:
	ld e,40h                  ; 652D  1E 40
	ld d,00h                  ; 652F  16 00
	add hl,de                 ; 6531  19
	inc hl                    ; 6532  23
	inc hl                    ; 6533  23
	ld a,(ix+2)               ; 6534  DD 7E 02
	and 1Fh                   ; 6537  E6 1F
	jr z,PINTA_CASILLA        ; 6539  28 CF
	call L_6563               ; 653B  CD 63 65
	add hl,de                 ; 653E  19
	jr PINTA_CASILLA          ; 653F  18 C9
L_6541:
	inc hl                    ; 6541  23
	ld a,(ix+0)               ; 6542  DD 7E 00
	and 1Fh                   ; 6545  E6 1F
	jr z,PINTA_CASILLA        ; 6547  28 C1
	call L_6563               ; 6549  CD 63 65
	inc hl                    ; 654C  23
	jr PINTA_CASILLA          ; 654D  18 BB
L_654F:
	ld e,40h                  ; 654F  1E 40
	ld d,00h                  ; 6551  16 00
	add hl,de                 ; 6553  19
	add hl,de                 ; 6554  19
	inc hl                    ; 6555  23
	ld a,(ix+0)               ; 6556  DD 7E 00
	and 1Fh                   ; 6559  E6 1F
	jr z,PINTA_CASILLA        ; 655B  28 AD
	call L_6563               ; 655D  CD 63 65
	inc hl                    ; 6560  23
	jr PINTA_CASILLA          ; 6561  18 A7
L_6563:
	ld a,(hl)                 ; 6563  7E
	cp 0Bh                    ; 6564  FE 0B
	ret nc                    ; 6566  D0
	add a,40h                 ; 6567  C6 40
	ld (hl),a                 ; 6569  77
	push de                   ; 656A  D5
	push hl                   ; 656B  E5
	call SUMA_BALDOSA         ; 656C  CD 77 50
	ld bc,0504h               ; 656F  01 04 05
	call SUMA_PUNTOS          ; 6572  CD E7 4F
	pop hl                    ; 6575  E1
	pop de                    ; 6576  D1
	ret                       ; 6577  C9
D_6578:
	db 01h	; 6578 .
D_6579:
	db 01h	; 6579 .
D_657A:
	db 01h	; 657A .
D_657B:
	db 01h	; 657B .
D_657C:
	db 01h	; 657C .
;------------------------------------------------------------------------------------------
; MIRA_BORDES: si Humphrey se acerca a un borde de la pantalla pide desplazar 12 pasos.
MIRA_BORDES:
	ld ix,HUMPHREY            ; 657D  DD 21 25 67
	ld l,(ix+4)               ; 6581  DD 6E 04
	ld h,(ix+5)               ; 6584  DD 66 05
	ld de,0041h               ; 6587  11 41 00
	and a                     ; 658A  A7
	sbc hl,de                 ; 658B  ED 52
	jr c,L_659E               ; 658D  38 0F
	ld l,(ix+4)               ; 658F  DD 6E 04
	ld h,(ix+5)               ; 6592  DD 66 05
	ld de,00D8h               ; 6595  11 D8 00
	and a                     ; 6598  A7
	sbc hl,de                 ; 6599  ED 52
	jr nc,L_65A9              ; 659B  30 0C
	ret                       ; 659D  C9
L_659E:
	ld a,(PASOS_IZQ)          ; 659E  3A F7 65
	and a                     ; 65A1  A7
	ret nz                    ; 65A2  C0
	ld a,0Ch                  ; 65A3  3E 0C
	ld (PASOS_IZQ),a          ; 65A5  32 F7 65
	ret                       ; 65A8  C9
L_65A9:
	ld a,(PASOS_DER)          ; 65A9  3A F8 65
	and a                     ; 65AC  A7
	ret nz                    ; 65AD  C0
	ld a,0Ch                  ; 65AE  3E 0C
	ld (PASOS_DER),a          ; 65B0  32 F8 65
	ret                       ; 65B3  C9
DESPLAZA_IZQ:
	ld a,(PASOS_IZQ)          ; 65B4  3A F7 65
	and a                     ; 65B7  A7
	ret z                     ; 65B8  C8
	dec a                     ; 65B9  3D
	ld (PASOS_IZQ),a          ; 65BA  32 F7 65
	ld a,(DESPLAZAMIENTO)     ; 65BD  3A 98 67
	and a                     ; 65C0  A7
	ret z                     ; 65C1  C8
	dec a                     ; 65C2  3D
	push af                   ; 65C3  F5
	and 03h                   ; 65C4  E6 03
	cp 03h                    ; 65C6  FE 03
	jr nz,L_65D0              ; 65C8  20 06
	pop af                    ; 65CA  F1
	dec a                     ; 65CB  3D
	ld (DESPLAZAMIENTO),a     ; 65CC  32 98 67
	ret                       ; 65CF  C9
L_65D0:
	pop af                    ; 65D0  F1
	ld (DESPLAZAMIENTO),a     ; 65D1  32 98 67
	ret                       ; 65D4  C9
DESPLAZA_DER:
	ld a,(PASOS_DER)          ; 65D5  3A F8 65
	and a                     ; 65D8  A7
	ret z                     ; 65D9  C8
	dec a                     ; 65DA  3D
	ld (PASOS_DER),a          ; 65DB  32 F8 65
	ld a,(DESPLAZAMIENTO)     ; 65DE  3A 98 67
	cp 0C8h                   ; 65E1  FE C8
	ret z                     ; 65E3  C8
	inc a                     ; 65E4  3C
	push af                   ; 65E5  F5
	and 03h                   ; 65E6  E6 03
	cp 03h                    ; 65E8  FE 03
	jr nz,L_65F2              ; 65EA  20 06
	pop af                    ; 65EC  F1
	inc a                     ; 65ED  3C
	ld (DESPLAZAMIENTO),a     ; 65EE  32 98 67
	ret                       ; 65F1  C9
L_65F2:
	pop af                    ; 65F2  F1
	ld (DESPLAZAMIENTO),a     ; 65F3  32 98 67
	ret                       ; 65F6  C9
PASOS_IZQ:
	db 00h	; 65F7 .
PASOS_DER:
	db 00h	; 65F8 .
L_65F9:
	ld a,(ix+0)               ; 65F9  DD 7E 00
	and 1Fh                   ; 65FC  E6 1F
	ret nz                    ; 65FE  C0
	push hl                   ; 65FF  E5
	call CASILLA_DE           ; 6600  CD CC 67
	pop hl                    ; 6603  E1
	ld iy,D_6732              ; 6604  FD 21 32 67
	ld a,(iy+4)               ; 6608  FD 7E 04
	cp 0Bh                    ; 660B  FE 0B
	ret z                     ; 660D  C8
	ld a,(ix+2)               ; 660E  DD 7E 02
	and 1Fh                   ; 6611  E6 1F
	jr nz,L_6617              ; 6613  20 02
	inc a                     ; 6615  3C
	ret                       ; 6616  C9
L_6617:
	ld a,(iy+8)               ; 6617  FD 7E 08
	cp 0Bh                    ; 661A  FE 0B
	ret                       ; 661C  C9
L_661D:
	ld a,(ix+0)               ; 661D  DD 7E 00
	and 1Fh                   ; 6620  E6 1F
	ret nz                    ; 6622  C0
	push hl                   ; 6623  E5
	call CASILLA_DE           ; 6624  CD CC 67
	pop hl                    ; 6627  E1
	ld iy,D_6732              ; 6628  FD 21 32 67
	ld a,(iy+6)               ; 662C  FD 7E 06
	cp 0Bh                    ; 662F  FE 0B
	ret z                     ; 6631  C8
	ld a,(ix+2)               ; 6632  DD 7E 02
	and 1Fh                   ; 6635  E6 1F
	jr nz,L_663B              ; 6637  20 02
	inc a                     ; 6639  3C
	ret                       ; 663A  C9
L_663B:
	ld a,(iy+10)              ; 663B  FD 7E 0A
	cp 0Bh                    ; 663E  FE 0B
	ret                       ; 6640  C9
L_6641:
	ld a,(ix+2)               ; 6641  DD 7E 02
	and 1Fh                   ; 6644  E6 1F
	ret nz                    ; 6646  C0
	push hl                   ; 6647  E5
	call CASILLA_DE           ; 6648  CD CC 67
	pop hl                    ; 664B  E1
	ld iy,D_6732              ; 664C  FD 21 32 67
	ld a,(iy+1)               ; 6650  FD 7E 01
	cp 0Bh                    ; 6653  FE 0B
	ret z                     ; 6655  C8
	ld a,(ix+0)               ; 6656  DD 7E 00
	and 1Fh                   ; 6659  E6 1F
	jr nz,L_665F              ; 665B  20 02
	inc a                     ; 665D  3C
	ret                       ; 665E  C9
L_665F:
	ld a,(iy+2)               ; 665F  FD 7E 02
	cp 0Bh                    ; 6662  FE 0B
	ret                       ; 6664  C9
L_6665:
	ld a,(ix+2)               ; 6665  DD 7E 02
	and 1Fh                   ; 6668  E6 1F
	ret nz                    ; 666A  C0
	push hl                   ; 666B  E5
	call CASILLA_DE           ; 666C  CD CC 67
	pop hl                    ; 666F  E1
	ld iy,D_6732              ; 6670  FD 21 32 67
	ld a,(iy+9)               ; 6674  FD 7E 09
	cp 0Bh                    ; 6677  FE 0B
	ret z                     ; 6679  C8
	ld a,(ix+0)               ; 667A  DD 7E 00
	and 1Fh                   ; 667D  E6 1F
	jr nz,L_6683              ; 667F  20 02
	inc a                     ; 6681  3C
	ret                       ; 6682  C9
L_6683:
	ld a,(iy+10)              ; 6683  FD 7E 0A
	cp 0Bh                    ; 6686  FE 0B
	ret                       ; 6688  C9
L_6689:
	ld iy,D_66E5              ; 6689  FD 21 E5 66
	ld a,(FASE_SALTO)         ; 668D  3A 84 4B
	and a                     ; 6690  A7
	jr nz,L_66AA              ; 6691  20 17
	ld a,(ix+0)               ; 6693  DD 7E 00
	ld (iy+0),a               ; 6696  FD 77 00
	ld a,(ix+1)               ; 6699  DD 7E 01
	ld (iy+1),a               ; 669C  FD 77 01
	ld a,(ix+2)               ; 669F  DD 7E 02
	ld (iy+2),a               ; 66A2  FD 77 02
	ld ix,D_66E5              ; 66A5  DD 21 E5 66
	ret                       ; 66A9  C9
L_66AA:
	ld e,(ix+0)               ; 66AA  DD 5E 00
	ld d,(ix+1)               ; 66AD  DD 56 01
	ld a,e                    ; 66B0  7B
	and 1Fh                   ; 66B1  E6 1F
	cp 10h                    ; 66B3  FE 10
	jr nc,L_66BE              ; 66B5  30 07
	ld a,e                    ; 66B7  7B
	add a,08h                 ; 66B8  C6 08
	jr c,L_66C3               ; 66BA  38 07
	jr L_66C4                 ; 66BC  18 06
L_66BE:
	ld a,e                    ; 66BE  7B
	add a,10h                 ; 66BF  C6 10
	jr nc,L_66C4              ; 66C1  30 01
L_66C3:
	inc d                     ; 66C3  14
L_66C4:
	ld (iy+0),a               ; 66C4  FD 77 00
	ld (iy+1),d               ; 66C7  FD 72 01
	ld e,(ix+2)               ; 66CA  DD 5E 02
	ld a,e                    ; 66CD  7B
	and 1Fh                   ; 66CE  E6 1F
	cp 10h                    ; 66D0  FE 10
	jr nc,L_66D9              ; 66D2  30 05
	ld a,e                    ; 66D4  7B
	add a,08h                 ; 66D5  C6 08
	jr L_66DC                 ; 66D7  18 03
L_66D9:
	ld a,e                    ; 66D9  7B
	add a,10h                 ; 66DA  C6 10
L_66DC:
	ld (iy+2),a               ; 66DC  FD 77 02
	ld ix,D_66E5              ; 66DF  DD 21 E5 66
	ret                       ; 66E3  C9
D_66E4:
	db 08h	; 66E4 .
D_66E5:
	db 00h,00h,00h	; 66E5 ...
D_66E8:
	db 00h	; 66E8 .
D_66E9:
	db 00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h	; 66E9 .............
D_66F6:
	db 0Ah	; 66F6 .
L_66F7:
	ld a,l                    ; 66F7  7D
	and 1Fh                   ; 66F8  E6 1F
	ret z                     ; 66FA  C8
	ld a,(D_6579)             ; 66FB  3A 79 65
	and a                     ; 66FE  A7
	jr nz,L_6718              ; 66FF  20 17
	ld a,l                    ; 6701  7D
	add a,04h                 ; 6702  C6 04
	ld l,a                    ; 6704  6F
	and 1Fh                   ; 6705  E6 1F
	cp 18h                    ; 6707  FE 18
	jr c,L_6718               ; 6709  38 0D
	ld a,l                    ; 670B  7D
	add a,08h                 ; 670C  C6 08
	ld l,a                    ; 670E  6F
	jr nc,L_6718              ; 670F  30 07
	ld h,(ix+1)               ; 6711  DD 66 01
	inc h                     ; 6714  24
	ld (ix+1),h               ; 6715  DD 74 01
L_6718:
	ld a,l                    ; 6718  7D
	and 0F8h                  ; 6719  E6 F8
	ld l,a                    ; 671B  6F
	and 1Fh                   ; 671C  E6 1F
	ld (ix+0),l               ; 671E  DD 75 00
	call z,L_64D0             ; 6721  CC D0 64
	ret                       ; 6724  C9
HUMPHREY:
	db 00h,00h	; 6725 ..  objeto de Humphrey: +0/+1 x en el mapa, +2 y, +4/+5 x en pantalla...
D_6727:
	db 00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h	; 6727 ...........
D_6732:
	db 00h	; 6732 .
D_6733:
	db 00h,00h,00h	; 6733 ...
D_6736:
	db 00h,00h	; 6736 ..
D_6738:
	db 00h,00h,00h	; 6738 ...
D_673B:
	db 00h,00h,00h,00h,00h,00h,00h	; 673B .......
CASILLA:
	db 00h,00h,00h,00h	; 6742 ....
FASE_MARCADOR:
	db 00h	; 6746 .
D_6747:
	db 00h	; 6747 .
EFECTO_PEDIDO:
	db 0FFh	; 6748 .
RECORDS:
	db 00h,03h,00h,00h,00h,00h,00h,02h,05h,00h,00h,00h,00h,02h,00h,00h	; 6749 ................
	db 00h,00h,00h,01h,05h,00h,00h,00h,00h,01h,00h,00h,00h	; 6759 .............
D_6766:
	db 00h,00h,00h,05h,00h,00h	; 6766 ......
D_676C:
	db 00h	; 676C .
NOMBRES:
	db 4Ah,4Fh,52h,47h,45h,5Ch,50h,4Ch,41h,59h,5Ch,5Ch,49h,54h,5Ch,5Ch	; 676D JORGE\PLAY\\IT\\  JORGE / PLAY / IT / AGAIN / SAM / ZIGUR ("Play it again, Sam")
	db 5Ch,5Ch,41h,47h,41h,49h,4Eh,5Ch,53h,41h,4Dh,5Ch,5Ch	; 677D \\AGAIN\SAM\\
D_678A:
	db 5Ch,5Ah,49h,47h,55h,52h	; 678A \ZIGUR
D_6790:
	db 5Ch	; 6790 \
PUNTOS:
	db 01h	; 6791 .
D_6792:
	db 05h,04h,06h,07h,09h	; 6792 .....
VIDAS:
	db 05h	; 6797 .
DESPLAZAMIENTO:
	db 00h,00h	; 6798 ..
HAZ_MASCARA:
	push de                   ; 679A  D5
	push hl                   ; 679B  E5
	ld hl,0030h               ; 679C  21 30 00
	add hl,de                 ; 679F  19
	ex de,hl                  ; 67A0  EB
	pop hl                    ; 67A1  E1
	ld bc,0090h               ; 67A2  01 90 00
	ldir                      ; 67A5  ED B0
	pop de                    ; 67A7  D1
	push de                   ; 67A8  D5
	ld b,30h                  ; 67A9  06 30
	ld a,0FFh                 ; 67AB  3E FF
L_67AD:
	ld (de),a                 ; 67AD  12
	cpl                       ; 67AE  2F
	inc de                    ; 67AF  13
	djnz L_67AD               ; 67B0  10 FB
	ex de,hl                  ; 67B2  EB
	pop de                    ; 67B3  D1
	ld b,48h                  ; 67B4  06 48
L_67B6:
	ld a,0FFh                 ; 67B6  3E FF
	rld                       ; 67B8  ED 6F
	ld c,a                    ; 67BA  4F
	ld a,(de)                 ; 67BB  1A
	and c                     ; 67BC  A1
	ld (de),a                 ; 67BD  12
	inc de                    ; 67BE  13
	inc hl                    ; 67BF  23
	xor a                     ; 67C0  AF
	rld                       ; 67C1  ED 6F
	ld c,a                    ; 67C3  4F
	ld a,(de)                 ; 67C4  1A
	or c                      ; 67C5  B1
	ld (de),a                 ; 67C6  12
	inc de                    ; 67C7  13
	inc hl                    ; 67C8  23
	djnz L_67B6               ; 67C9  10 EB
	ret                       ; 67CB  C9
;------------------------------------------------------------------------------------------
; CASILLA_DE: direccion en el mapa (6742h) de la casilla donde esta el objeto IX.
CASILLA_DE:
	ld a,(ix+0)               ; 67CC  DD 7E 00
	and 0E0h                  ; 67CF  E6 E0
	ld l,a                    ; 67D1  6F
	ld h,(ix+1)               ; 67D2  DD 66 01
	srl h                     ; 67D5  CB 3C
	rr l                      ; 67D7  CB 1D
	srl h                     ; 67D9  CB 3C
	rr l                      ; 67DB  CB 1D
	srl h                     ; 67DD  CB 3C
	rr l                      ; 67DF  CB 1D
	srl l                     ; 67E1  CB 3D
	srl l                     ; 67E3  CB 3D
	ld a,(ix+2)               ; 67E5  DD 7E 02
	and 0E0h                  ; 67E8  E6 E0
	ld e,a                    ; 67EA  5F
	ld d,00h                  ; 67EB  16 00
	sla e                     ; 67ED  CB 23
	rl d                      ; 67EF  CB 12
	add hl,de                 ; 67F1  19
	ld de,D_D2BF              ; 67F2  11 BF D2
	add hl,de                 ; 67F5  19
	ld (CASILLA),hl           ; 67F6  22 42 67
	ld de,D_6732              ; 67F9  11 32 67
	ld b,04h                  ; 67FC  06 04
L_67FE:
	push bc                   ; 67FE  C5
	ld bc,0004h               ; 67FF  01 04 00
	ldir                      ; 6802  ED B0
	ld bc,003Ch               ; 6804  01 3C 00
	add hl,bc                 ; 6807  09
	pop bc                    ; 6808  C1
	djnz L_67FE               ; 6809  10 F3
	ret                       ; 680B  C9
BORDES_MAPA:
	ld hl,MAPA                ; 680C  21 00 D3
	ld de,MAPA                ; 680F  11 00 D3
	ld b,3Fh                  ; 6812  06 3F
L_6814:
	inc hl                    ; 6814  23
	ld a,(hl)                 ; 6815  7E
	cp 01h                    ; 6816  FE 01
	jr nz,L_6826              ; 6818  20 0C
	add a,05h                 ; 681A  C6 05
	ld (hl),a                 ; 681C  77
	ld a,(de)                 ; 681D  1A
	cp 0Bh                    ; 681E  FE 0B
	jr nz,L_6826              ; 6820  20 04
	ld a,(hl)                 ; 6822  7E
	add a,02h                 ; 6823  C6 02
	ld (hl),a                 ; 6825  77
L_6826:
	inc de                    ; 6826  13
	djnz L_6814               ; 6827  10 EB
	inc hl                    ; 6829  23
	ld de,MAPA                ; 682A  11 00 D3
	exx                       ; 682D  D9
	ld de,MAPA                ; 682E  11 00 D3
	ld hl,0040h               ; 6831  21 40 00
	add hl,de                 ; 6834  19
	ex de,hl                  ; 6835  EB
	exx                       ; 6836  D9
	ld b,06h                  ; 6837  06 06
L_6839:
	push bc                   ; 6839  C5
	ld b,40h                  ; 683A  06 40
L_683C:
	inc hl                    ; 683C  23
	ld a,(hl)                 ; 683D  7E
	cp 01h                    ; 683E  FE 01
	jr nz,L_686A              ; 6840  20 28
	ld a,(de)                 ; 6842  1A
	cp 0Bh                    ; 6843  FE 0B
	jr nz,L_684B              ; 6845  20 04
	ld a,(hl)                 ; 6847  7E
	add a,04h                 ; 6848  C6 04
	ld (hl),a                 ; 684A  77
L_684B:
	inc de                    ; 684B  13
	ld a,(de)                 ; 684C  1A
	cp 0Bh                    ; 684D  FE 0B
	jr nz,L_6854              ; 684F  20 03
	ld a,(hl)                 ; 6851  7E
	inc a                     ; 6852  3C
	ld (hl),a                 ; 6853  77
L_6854:
	push hl                   ; 6854  E5
	exx                       ; 6855  D9
	pop hl                    ; 6856  E1
	ld a,(de)                 ; 6857  1A
	cp 0Bh                    ; 6858  FE 0B
	jr nz,L_6860              ; 685A  20 04
	ld a,(hl)                 ; 685C  7E
	add a,02h                 ; 685D  C6 02
	ld (hl),a                 ; 685F  77
L_6860:
	inc de                    ; 6860  13
	exx                       ; 6861  D9
	ld a,(hl)                 ; 6862  7E
	cp 01h                    ; 6863  FE 01
	jr nz,L_686E              ; 6865  20 07
	ld (hl),a                 ; 6867  77
	jr L_686E                 ; 6868  18 04
L_686A:
	inc de                    ; 686A  13
	exx                       ; 686B  D9
	inc de                    ; 686C  13
	exx                       ; 686D  D9
L_686E:
	djnz L_683C               ; 686E  10 CC
	pop bc                    ; 6870  C1
	djnz L_6839               ; 6871  10 C6
	ret                       ; 6873  C9
COPIA_ENEMIGOS:
	ld hl,D_DF0B              ; 6874  21 0B DF
	ld de,D_DF14              ; 6877  11 14 DF
	ld b,07h                  ; 687A  06 07
L_687C:
	push bc                   ; 687C  C5
	ld b,09h                  ; 687D  06 09
L_687F:
	ld a,(de)                 ; 687F  1A
	cp 0F0h                   ; 6880  FE F0
	jr nc,L_6886              ; 6882  30 02
	ld a,(hl)                 ; 6884  7E
	ld (de),a                 ; 6885  12
L_6886:
	inc hl                    ; 6886  23
	inc de                    ; 6887  13
	djnz L_687F               ; 6888  10 F5
	ld bc,0009h               ; 688A  01 09 00
	and a                     ; 688D  A7
	sbc hl,bc                 ; 688E  ED 42
	pop bc                    ; 6890  C1
	djnz L_687C               ; 6891  10 E9
	ret                       ; 6893  C9
PREPARA_MAPA2:
	ld hl,D_DF0B              ; 6894  21 0B DF
	push hl                   ; 6897  E5
	call L_68EE               ; 6898  CD EE 68
	ld de,D_DE88              ; 689B  11 88 DE
	ld c,55h                  ; 689E  0E 55
	ld b,08h                  ; 68A0  06 08
L_68A2:
	ld a,(hl)                 ; 68A2  7E
	and c                     ; 68A3  A1
	ld (de),a                 ; 68A4  12
	inc hl                    ; 68A5  23
	inc de                    ; 68A6  13
	scf                       ; 68A7  37
	rr c                      ; 68A8  CB 19
	djnz L_68A2               ; 68AA  10 F6
	ld bc,0007h               ; 68AC  01 07 00
	ex de,hl                  ; 68AF  EB
	add hl,bc                 ; 68B0  09
	ex de,hl                  ; 68B1  EB
	ld c,0AAh                 ; 68B2  0E AA
	dec hl                    ; 68B4  2B
	ld b,08h                  ; 68B5  06 08
L_68B7:
	ld a,(hl)                 ; 68B7  7E
	and c                     ; 68B8  A1
	ld (de),a                 ; 68B9  12
	dec hl                    ; 68BA  2B
	dec de                    ; 68BB  1B
	scf                       ; 68BC  37
	rl c                      ; 68BD  CB 11
	djnz L_68B7               ; 68BF  10 F6
	ld bc,0009h               ; 68C1  01 09 00
	ex de,hl                  ; 68C4  EB
	add hl,bc                 ; 68C5  09
	ex de,hl                  ; 68C6  EB
	inc hl                    ; 68C7  23
	ld c,55h                  ; 68C8  0E 55
	ld b,08h                  ; 68CA  06 08
	call L_68E0               ; 68CC  CD E0 68
	ld b,07h                  ; 68CF  06 07
L_68D1:
	pop hl                    ; 68D1  E1
	inc hl                    ; 68D2  23
	push hl                   ; 68D3  E5
	call L_68EE               ; 68D4  CD EE 68
	push bc                   ; 68D7  C5
	call L_68E0               ; 68D8  CD E0 68
	pop bc                    ; 68DB  C1
	djnz L_68D1               ; 68DC  10 F3
	pop hl                    ; 68DE  E1
	ret                       ; 68DF  C9
L_68E0:
	ld b,08h                  ; 68E0  06 08
L_68E2:
	ld a,(hl)                 ; 68E2  7E
	and c                     ; 68E3  A1
	ld (de),a                 ; 68E4  12
	ld a,0FFh                 ; 68E5  3E FF
	xor c                     ; 68E7  A9
	ld c,a                    ; 68E8  4F
	inc hl                    ; 68E9  23
	inc de                    ; 68EA  13
	djnz L_68E2               ; 68EB  10 F5
	ret                       ; 68ED  C9
L_68EE:
	push de                   ; 68EE  D5
	ld l,(hl)                 ; 68EF  6E
	ld h,00h                  ; 68F0  26 00
	add hl,hl                 ; 68F2  29
	add hl,hl                 ; 68F3  29
	add hl,hl                 ; 68F4  29
	ld de,D_D700              ; 68F5  11 00 D7
	add hl,de                 ; 68F8  19
	pop de                    ; 68F9  D1
	ret                       ; 68FA  C9
L_68FB:
	ld ix,HUMPHREY            ; 68FB  DD 21 25 67
	call CASILLA_DE           ; 68FF  CD CC 67
	ld iy,HUMPHREY            ; 6902  FD 21 25 67
	ld ix,D_6732              ; 6906  DD 21 32 67
	ld bc,0005h               ; 690A  01 05 00
	add ix,bc                 ; 690D  DD 09
	ld a,(iy+2)               ; 690F  FD 7E 02
	and 1Fh                   ; 6912  E6 1F
	cp 09h                    ; 6914  FE 09
	jr c,L_691D               ; 6916  38 05
	ld bc,0004h               ; 6918  01 04 00
	add ix,bc                 ; 691B  DD 09
L_691D:
	ld a,(iy+0)               ; 691D  FD 7E 00
	and 1Fh                   ; 6920  E6 1F
	cp 0Ch                    ; 6922  FE 0C
	ret c                     ; 6924  D8
	inc ix                    ; 6925  DD 23
	ret                       ; 6927  C9
;------------------------------------------------------------------------------------------
; MIRA_CASILLA: segun el tipo de casilla que pisa Humphrey (15h-28h) salta por la tabla de 6949h.
MIRA_CASILLA:
	call L_68FB               ; 6928  CD FB 68
	ld a,(ix+0)               ; 692B  DD 7E 00
	and 3Fh                   ; 692E  E6 3F
	cp 29h                    ; 6930  FE 29
	jr c,L_6936               ; 6932  38 02
	ld a,20h                  ; 6934  3E 20
L_6936:
	sub 15h                   ; 6936  D6 15
	cp 14h                    ; 6938  FE 14
	jp nc,L_6985              ; 693A  D2 85 69
	ld c,a                    ; 693D  4F
	add a,a                   ; 693E  87
	add a,c                   ; 693F  81
	ld ix,SALTO_CASILLA       ; 6940  DD 21 47 69
	ld (ix+1),a               ; 6944  DD 77 01
SALTO_CASILLA:
	jr SALTO_CASILLA          ; 6947  18 FE
	jp L_703C                 ; 6949  C3 3C 70
	jp L_6F5A                 ; 694C  C3 5A 6F
	jp L_6F68                 ; 694F  C3 68 6F
	jp L_6E57                 ; 6952  C3 57 6E
	jp L_6EAB                 ; 6955  C3 AB 6E
	jp L_6F86                 ; 6958  C3 86 6F
	jp L_6F73                 ; 695B  C3 73 6F
	jp L_698A                 ; 695E  C3 8A 69
	jp L_698A                 ; 6961  C3 8A 69
	jp L_698A                 ; 6964  C3 8A 69
	jp L_6A83                 ; 6967  C3 83 6A
	jp L_6AD8                 ; 696A  C3 D8 6A
	jp L_6F02                 ; 696D  C3 02 6F
	jp L_6EF6                 ; 6970  C3 F6 6E
	jp L_6985                 ; 6973  C3 85 69
	jp L_6985                 ; 6976  C3 85 69
	jp L_6985                 ; 6979  C3 85 69
	jp L_6A04                 ; 697C  C3 04 6A
	jp L_6F22                 ; 697F  C3 22 6F
	jp L_6F0E                 ; 6982  C3 0E 6F
L_6985:
	xor a                     ; 6985  AF
	ld (D_6A5B),a             ; 6986  32 5B 6A
L_6989:
	ret                       ; 6989  C9
L_698A:
	ld ix,HUMPHREY            ; 698A  DD 21 25 67
	call PINTA_BALDOSAS       ; 698E  CD 98 64
	call CUENTA_PISADA        ; 6991  CD 61 6A
	ld a,0Fh                  ; 6994  3E 0F
	ld (ALTURA),a             ; 6996  32 CA 69
	ld a,03h                  ; 6999  3E 03
	call PIDE_EFECTO          ; 699B  CD 03 40
	jp L_6985                 ; 699E  C3 85 69
L_69A1:
	ld ix,HUMPHREY            ; 69A1  DD 21 25 67
	ld a,(ALTURA)             ; 69A5  3A CA 69
	dec a                     ; 69A8  3D
	ld (ALTURA),a             ; 69A9  32 CA 69
	ld (ix+12),a              ; 69AC  DD 77 0C
	cp 0Ch                    ; 69AF  FE 0C
	jr c,L_69B9               ; 69B1  38 06
	call DIBUJA_FIGURA        ; 69B3  CD 37 74
	jp L_7B29                 ; 69B6  C3 29 7B
L_69B9:
	cp 08h                    ; 69B9  FE 08
	jp nz,L_7B29              ; 69BB  C2 29 7B
	ld a,10h                  ; 69BE  3E 10
	ld (ALTURA),a             ; 69C0  32 CA 69
	xor a                     ; 69C3  AF
	ld (JUGANDO),a            ; 69C4  32 DE 7B
	jp L_7B29                 ; 69C7  C3 29 7B
ALTURA:
	db 10h	; 69CA .
L_69CB:
	ld ix,HUMPHREY            ; 69CB  DD 21 25 67
	ld a,(ix+0)               ; 69CF  DD 7E 00
	and 0F8h                  ; 69D2  E6 F8
	ld (ix+0),a               ; 69D4  DD 77 00
	ld a,(CAIDA)              ; 69D7  3A 03 6A
	inc a                     ; 69DA  3C
	cp 0Fh                    ; 69DB  FE 0F
	jr nz,L_69E6              ; 69DD  20 07
	ld a,01h                  ; 69DF  3E 01
	call PIDE_EFECTO          ; 69E1  CD 03 40
	ld a,0Fh                  ; 69E4  3E 0F
L_69E6:
	ld (CAIDA),a              ; 69E6  32 03 6A
	ld (ix+12),a              ; 69E9  DD 77 0C
	cp 12h                    ; 69EC  FE 12
	jr nc,L_69F6              ; 69EE  30 06
	call DIBUJA_FIGURA        ; 69F0  CD 37 74
	jp L_7B29                 ; 69F3  C3 29 7B
L_69F6:
	cp 16h                    ; 69F6  FE 16
	jp nz,L_7B29              ; 69F8  C2 29 7B
	ld a,0Eh                  ; 69FB  3E 0E
	ld (CAIDA),a              ; 69FD  32 03 6A
	jp PIERDE_VIDA            ; 6A00  C3 C5 7B
CAIDA:
	db 0Eh	; 6A03 .
L_6A04:
	call DESPLAZA_IZQ         ; 6A04  CD B4 65
	call DESPLAZA_DER         ; 6A07  CD D5 65
	ld a,(D_6A5B)             ; 6A0A  3A 5B 6A
	and a                     ; 6A0D  A7
	jp nz,L_6989              ; 6A0E  C2 89 69
	inc a                     ; 6A11  3C
	ld (D_6A5B),a             ; 6A12  32 5B 6A
	ld (D_6A5C),a             ; 6A15  32 5C 6A
	ld ix,HUMPHREY            ; 6A18  DD 21 25 67
	call PINTA_BALDOSAS       ; 6A1C  CD 98 64
	call CUENTA_PISADA        ; 6A1F  CD 61 6A
	ld l,(ix+0)               ; 6A22  DD 6E 00
	ld h,(ix+1)               ; 6A25  DD 66 01
	ld de,(D_6A5D)            ; 6A28  ED 5B 5D 6A
	push hl                   ; 6A2C  E5
	and a                     ; 6A2D  A7
	sbc hl,de                 ; 6A2E  ED 52
	jr nc,L_6A47              ; 6A30  30 15
	pop hl                    ; 6A32  E1
	add hl,de                 ; 6A33  19
	ld (ix+0),l               ; 6A34  DD 75 00
	ld (ix+1),h               ; 6A37  DD 74 01
	ld a,(D_6A5F)             ; 6A3A  3A 5F 6A
	ld hl,PASOS_DER           ; 6A3D  21 F8 65
	add a,(hl)                ; 6A40  86
	ld (PASOS_DER),a          ; 6A41  32 F8 65
	jp L_6989                 ; 6A44  C3 89 69
L_6A47:
	pop af                    ; 6A47  F1
	ld (ix+0),l               ; 6A48  DD 75 00
	ld (ix+1),h               ; 6A4B  DD 74 01
	ld a,(D_6A5F)             ; 6A4E  3A 5F 6A
	ld hl,PASOS_IZQ           ; 6A51  21 F7 65
	add a,(hl)                ; 6A54  86
	ld (PASOS_IZQ),a          ; 6A55  32 F7 65
	jp L_6989                 ; 6A58  C3 89 69
D_6A5B:
	db 00h	; 6A5B .
D_6A5C:
	db 00h	; 6A5C .
D_6A5D:
	db 00h,04h	; 6A5D ..
D_6A5F:
	db 60h,00h	; 6A5F `.
CUENTA_PISADA:
	ld ix,HUMPHREY            ; 6A61  DD 21 25 67
	ld a,(ix+0)               ; 6A65  DD 7E 00
	add a,14h                 ; 6A68  C6 14
	jr nc,L_6A73              ; 6A6A  30 07
	ld h,(ix+1)               ; 6A6C  DD 66 01
	inc h                     ; 6A6F  24
	ld (ix+1),h               ; 6A70  DD 74 01
L_6A73:
	and 0E0h                  ; 6A73  E6 E0
	ld (ix+0),a               ; 6A75  DD 77 00
	ld a,(ix+2)               ; 6A78  DD 7E 02
	add a,14h                 ; 6A7B  C6 14
	and 0E0h                  ; 6A7D  E6 E0
	ld (ix+2),a               ; 6A7F  DD 77 02
	ret                       ; 6A82  C9
L_6A83:
	ld de,(DESPLAZAMIENTO)    ; 6A83  ED 5B 98 67
	srl e                     ; 6A87  CB 3B
	srl e                     ; 6A89  CB 3B
	ld hl,MAPA                ; 6A8B  21 00 D3
	ld d,00h                  ; 6A8E  16 00
	add hl,de                 ; 6A90  19
	ld b,07h                  ; 6A91  06 07
L_6A93:
	push bc                   ; 6A93  C5
	ld b,0Bh                  ; 6A94  06 0B
L_6A96:
	inc hl                    ; 6A96  23
	ld a,(hl)                 ; 6A97  7E
	cp 3Fh                    ; 6A98  FE 3F
	jr c,L_6AA6               ; 6A9A  38 0A
	and 3Fh                   ; 6A9C  E6 3F
	ld (hl),a                 ; 6A9E  77
	push bc                   ; 6A9F  C5
	push hl                   ; 6AA0  E5
	call CUENTA_BALDOSA       ; 6AA1  CD 88 50
	pop hl                    ; 6AA4  E1
	pop bc                    ; 6AA5  C1
L_6AA6:
	djnz L_6A96               ; 6AA6  10 EE
	ld de,0035h               ; 6AA8  11 35 00
	add hl,de                 ; 6AAB  19
	pop bc                    ; 6AAC  C1
	djnz L_6A93               ; 6AAD  10 E4
	jp L_6985                 ; 6AAF  C3 85 69
L_6AB2:
	ld ix,HUMPHREY            ; 6AB2  DD 21 25 67
CAMBIA_CASILLA:
	ld iy,D_6BCE              ; 6AB6  FD 21 CE 6B
	ld a,(ix+0)               ; 6ABA  DD 7E 00
	ld h,(ix+1)               ; 6ABD  DD 66 01
	add a,14h                 ; 6AC0  C6 14
	jr nc,L_6AC5              ; 6AC2  30 01
	inc h                     ; 6AC4  24
L_6AC5:
	ld (iy+1),h               ; 6AC5  FD 74 01
	and 0E0h                  ; 6AC8  E6 E0
	ld (iy+0),a               ; 6ACA  FD 77 00
	ld a,(ix+2)               ; 6ACD  DD 7E 02
	add a,14h                 ; 6AD0  C6 14
	and 0E0h                  ; 6AD2  E6 E0
	ld (iy+2),a               ; 6AD4  FD 77 02
	ret                       ; 6AD7  C9
L_6AD8:
	call L_6AB2               ; 6AD8  CD B2 6A
	ld ix,LISTA_ELECTRICOS2   ; 6ADB  DD 21 D1 6B
L_6ADF:
	ld a,(ix+0)               ; 6ADF  DD 7E 00
	cp 04h                    ; 6AE2  FE 04
	jp z,L_6B20               ; 6AE4  CA 20 6B
	ld c,(iy+0)               ; 6AE7  FD 4E 00
	xor c                     ; 6AEA  A9
	jr nz,L_6AFF              ; 6AEB  20 12
	ld a,(ix+1)               ; 6AED  DD 7E 01
	ld c,(iy+1)               ; 6AF0  FD 4E 01
	xor c                     ; 6AF3  A9
	jr nz,L_6AFF              ; 6AF4  20 09
	ld a,(ix+2)               ; 6AF6  DD 7E 02
	ld c,(iy+2)               ; 6AF9  FD 4E 02
	xor c                     ; 6AFC  A9
	jr z,L_6B06               ; 6AFD  28 07
L_6AFF:
	ld bc,0007h               ; 6AFF  01 07 00
	add ix,bc                 ; 6B02  DD 09
	jr L_6ADF                 ; 6B04  18 D9
L_6B06:
	ld a,(ix+3)               ; 6B06  DD 7E 03
	and a                     ; 6B09  A7
	jr nz,L_6B20              ; 6B0A  20 14
	ld a,(D_6BFA)             ; 6B0C  3A FA 6B
	inc a                     ; 6B0F  3C
	ld (ix+3),a               ; 6B10  DD 77 03
	ld (D_6BF9),a             ; 6B13  32 F9 6B
	ld ix,HUMPHREY            ; 6B16  DD 21 25 67
	call PINTA_BALDOSAS       ; 6B1A  CD 98 64
	jp L_6985                 ; 6B1D  C3 85 69
L_6B20:
	ld ix,HUMPHREY            ; 6B20  DD 21 25 67
	ld a,(ix+2)               ; 6B24  DD 7E 02
	cp 08h                    ; 6B27  FE 08
	jp c,L_6BB0               ; 6B29  DA B0 6B
	cp 0B1h                   ; 6B2C  FE B1
	jp nc,L_6BBF              ; 6B2E  D2 BF 6B
L_6B31:
	ld a,(D_6BF9)             ; 6B31  3A F9 6B
	dec a                     ; 6B34  3D
	ld (D_6BFA),a             ; 6B35  32 FA 6B
	inc a                     ; 6B38  3C
L_6B39:
	dec a                     ; 6B39  3D
	jr z,L_6B90               ; 6B3A  28 54
	dec a                     ; 6B3C  3D
	jr z,L_6B70               ; 6B3D  28 31
	dec a                     ; 6B3F  3D
	jr z,L_6B59               ; 6B40  28 17
	ld a,(ix+2)               ; 6B42  DD 7E 02
	sub 08h                   ; 6B45  D6 08
	ld c,a                    ; 6B47  4F
	and 1Fh                   ; 6B48  E6 1F
	cp 18h                    ; 6B4A  FE 18
	jr c,L_6B52               ; 6B4C  38 04
	ld a,c                    ; 6B4E  79
	sub 08h                   ; 6B4F  D6 08
	ld c,a                    ; 6B51  4F
L_6B52:
	ld a,c                    ; 6B52  79
	ld (ix+2),a               ; 6B53  DD 77 02
	jp L_6985                 ; 6B56  C3 85 69
L_6B59:
	ld a,(ix+2)               ; 6B59  DD 7E 02
	add a,08h                 ; 6B5C  C6 08
	ld c,a                    ; 6B5E  4F
	and 1Fh                   ; 6B5F  E6 1F
	cp 18h                    ; 6B61  FE 18
	jr c,L_6B69               ; 6B63  38 04
	ld a,c                    ; 6B65  79
	add a,08h                 ; 6B66  C6 08
	ld c,a                    ; 6B68  4F
L_6B69:
	ld a,c                    ; 6B69  79
	ld (ix+2),a               ; 6B6A  DD 77 02
	jp L_6985                 ; 6B6D  C3 85 69
L_6B70:
	ld a,(ix+0)               ; 6B70  DD 7E 00
	sub 08h                   ; 6B73  D6 08
	jr nc,L_6B7E              ; 6B75  30 07
	ld h,(ix+1)               ; 6B77  DD 66 01
	dec h                     ; 6B7A  25
	ld (ix+1),h               ; 6B7B  DD 74 01
L_6B7E:
	ld c,a                    ; 6B7E  4F
	and 1Fh                   ; 6B7F  E6 1F
	cp 18h                    ; 6B81  FE 18
	jr c,L_6B89               ; 6B83  38 04
	ld a,c                    ; 6B85  79
	sub 08h                   ; 6B86  D6 08
	ld c,a                    ; 6B88  4F
L_6B89:
	ld a,c                    ; 6B89  79
	ld (ix+0),a               ; 6B8A  DD 77 00
	jp L_6985                 ; 6B8D  C3 85 69
L_6B90:
	ld a,(ix+0)               ; 6B90  DD 7E 00
	add a,08h                 ; 6B93  C6 08
	ld c,a                    ; 6B95  4F
	and 1Fh                   ; 6B96  E6 1F
	cp 18h                    ; 6B98  FE 18
	jr c,L_6BA9               ; 6B9A  38 0D
	ld a,c                    ; 6B9C  79
	add a,08h                 ; 6B9D  C6 08
	ld c,a                    ; 6B9F  4F
	jr nc,L_6BA9              ; 6BA0  30 07
	ld h,(ix+1)               ; 6BA2  DD 66 01
	inc h                     ; 6BA5  24
	ld (ix+1),h               ; 6BA6  DD 74 01
L_6BA9:
	ld a,c                    ; 6BA9  79
	ld (ix+0),a               ; 6BAA  DD 77 00
	jp L_6985                 ; 6BAD  C3 85 69
L_6BB0:
	ld a,(D_6BF9)             ; 6BB0  3A F9 6B
	cp 04h                    ; 6BB3  FE 04
	jp nz,L_6B31              ; 6BB5  C2 31 6B
	ld (ix+2),00h             ; 6BB8  DD 36 02 00
	jp L_6985                 ; 6BBC  C3 85 69
L_6BBF:
	ld a,(D_6BF9)             ; 6BBF  3A F9 6B
	cp 03h                    ; 6BC2  FE 03
	jp nz,L_6B31              ; 6BC4  C2 31 6B
	ld (ix+2),0C0h            ; 6BC7  DD 36 02 C0
	jp L_6985                 ; 6BCB  C3 85 69
D_6BCE:
	db 00h,00h	; 6BCE ..
D_6BD0:
	db 00h	; 6BD0 .
LISTA_ELECTRICOS2:
	db 00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h	; 6BD1 ................
	db 00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h	; 6BE1 ................
	db 00h,00h,00h,00h,00h,00h,00h,00h	; 6BF1 ........
D_6BF9:
	db 00h	; 6BF9 .
D_6BFA:
	db 00h	; 6BFA .
;------------------------------------------------------------------------------------------
; ELECTRICOS: recorre la lista 6BD1h de casillas electrificadas y las enciende y apaga.
ELECTRICOS:
	ld a,28h                  ; 6BFB  3E 28
	ld (D_6E07),a             ; 6BFD  32 07 6E
	ld ix,LISTA_ELECTRICOS2   ; 6C00  DD 21 D1 6B
L_6C04:
	ld a,(ix+0)               ; 6C04  DD 7E 00
	cp 04h                    ; 6C07  FE 04
	jr z,L_6C19               ; 6C09  28 0E
	ld a,(ix+3)               ; 6C0B  DD 7E 03
	and a                     ; 6C0E  A7
	call nz,L_6C1A            ; 6C0F  C4 1A 6C
	ld bc,0007h               ; 6C12  01 07 00
	add ix,bc                 ; 6C15  DD 09
	jr L_6C04                 ; 6C17  18 EB
L_6C19:
	ret                       ; 6C19  C9
L_6C1A:
	ld a,(ix+4)               ; 6C1A  DD 7E 04
	and a                     ; 6C1D  A7
	jp z,L_6D04               ; 6C1E  CA 04 6D
L_6C21:
	ld a,(ix+3)               ; 6C21  DD 7E 03
	dec a                     ; 6C24  3D
	jr z,L_6C66               ; 6C25  28 3F
	dec a                     ; 6C27  3D
	jr z,L_6C9A               ; 6C28  28 70
	dec a                     ; 6C2A  3D
	jp z,L_6CD1               ; 6C2B  CA D1 6C
	ld a,(ix+4)               ; 6C2E  DD 7E 04
	dec a                     ; 6C31  3D
	cp 03h                    ; 6C32  FE 03
	jr c,L_6C38               ; 6C34  38 02
	ld a,02h                  ; 6C36  3E 02
L_6C38:
	ld (ix+4),a               ; 6C38  DD 77 04
	and a                     ; 6C3B  A7
	call nz,L_6D57            ; 6C3C  C4 57 6D
	call CASILLA_DE           ; 6C3F  CD CC 67
	ld hl,(CASILLA)           ; 6C42  2A 42 67
	ld de,0041h               ; 6C45  11 41 00
	add hl,de                 ; 6C48  19
	ld de,0040h               ; 6C49  11 40 00
	and a                     ; 6C4C  A7
	sbc hl,de                 ; 6C4D  ED 52
	call L_6E08               ; 6C4F  CD 08 6E
	ld a,(ix+4)               ; 6C52  DD 7E 04
	and a                     ; 6C55  A7
	ret nz                    ; 6C56  C0
	ld de,0020h               ; 6C57  11 20 00
	ld l,(ix+2)               ; 6C5A  DD 6E 02
	ld h,00h                  ; 6C5D  26 00
	and a                     ; 6C5F  A7
	sbc hl,de                 ; 6C60  ED 52
	ld (ix+2),l               ; 6C62  DD 75 02
	ret                       ; 6C65  C9
L_6C66:
	ld a,(ix+4)               ; 6C66  DD 7E 04
	inc a                     ; 6C69  3C
	cp 03h                    ; 6C6A  FE 03
	jr c,L_6C6F               ; 6C6C  38 01
	xor a                     ; 6C6E  AF
L_6C6F:
	ld (ix+4),a               ; 6C6F  DD 77 04
	and a                     ; 6C72  A7
	call nz,L_6D85            ; 6C73  C4 85 6D
	call CASILLA_DE           ; 6C76  CD CC 67
	ld hl,(CASILLA)           ; 6C79  2A 42 67
	ld de,0041h               ; 6C7C  11 41 00
	add hl,de                 ; 6C7F  19
	inc hl                    ; 6C80  23
	call L_6E08               ; 6C81  CD 08 6E
	ld a,(ix+4)               ; 6C84  DD 7E 04
	and a                     ; 6C87  A7
	ret nz                    ; 6C88  C0
	ld de,0020h               ; 6C89  11 20 00
	ld l,(ix+0)               ; 6C8C  DD 6E 00
	ld h,(ix+1)               ; 6C8F  DD 66 01
	add hl,de                 ; 6C92  19
	ld (ix+0),l               ; 6C93  DD 75 00
	ld (ix+1),h               ; 6C96  DD 74 01
	ret                       ; 6C99  C9
L_6C9A:
	ld a,(ix+4)               ; 6C9A  DD 7E 04
	dec a                     ; 6C9D  3D
	cp 03h                    ; 6C9E  FE 03
	jr c,L_6CA4               ; 6CA0  38 02
	ld a,02h                  ; 6CA2  3E 02
L_6CA4:
	ld (ix+4),a               ; 6CA4  DD 77 04
	and a                     ; 6CA7  A7
	call nz,L_6D85            ; 6CA8  C4 85 6D
	call CASILLA_DE           ; 6CAB  CD CC 67
	ld hl,(CASILLA)           ; 6CAE  2A 42 67
	ld de,0041h               ; 6CB1  11 41 00
	add hl,de                 ; 6CB4  19
	dec hl                    ; 6CB5  2B
	call L_6E08               ; 6CB6  CD 08 6E
	ld a,(ix+4)               ; 6CB9  DD 7E 04
	and a                     ; 6CBC  A7
	ret nz                    ; 6CBD  C0
	ld de,0020h               ; 6CBE  11 20 00
	ld l,(ix+0)               ; 6CC1  DD 6E 00
	ld h,(ix+1)               ; 6CC4  DD 66 01
	and a                     ; 6CC7  A7
	sbc hl,de                 ; 6CC8  ED 52
	ld (ix+0),l               ; 6CCA  DD 75 00
	ld (ix+1),h               ; 6CCD  DD 74 01
	ret                       ; 6CD0  C9
L_6CD1:
	ld a,(ix+4)               ; 6CD1  DD 7E 04
	inc a                     ; 6CD4  3C
	cp 03h                    ; 6CD5  FE 03
	jr c,L_6CDA               ; 6CD7  38 01
	xor a                     ; 6CD9  AF
L_6CDA:
	ld (ix+4),a               ; 6CDA  DD 77 04
	and a                     ; 6CDD  A7
	call nz,L_6D57            ; 6CDE  C4 57 6D
	call CASILLA_DE           ; 6CE1  CD CC 67
	ld hl,(CASILLA)           ; 6CE4  2A 42 67
	ld de,0041h               ; 6CE7  11 41 00
	add hl,de                 ; 6CEA  19
	ld de,0040h               ; 6CEB  11 40 00
	add hl,de                 ; 6CEE  19
	call L_6E08               ; 6CEF  CD 08 6E
	ld a,(ix+4)               ; 6CF2  DD 7E 04
	and a                     ; 6CF5  A7
	ret nz                    ; 6CF6  C0
	ld de,0020h               ; 6CF7  11 20 00
	ld l,(ix+2)               ; 6CFA  DD 6E 02
	ld h,00h                  ; 6CFD  26 00
	add hl,de                 ; 6CFF  19
	ld (ix+2),l               ; 6D00  DD 75 02
	ret                       ; 6D03  C9
L_6D04:
	call CASILLA_DE           ; 6D04  CD CC 67
	ld iy,D_6732              ; 6D07  FD 21 32 67
	ld a,(ix+3)               ; 6D0B  DD 7E 03
	dec a                     ; 6D0E  3D
	jr nz,L_6D16              ; 6D0F  20 05
	ld a,(iy+6)               ; 6D11  FD 7E 06
	jr L_6D29                 ; 6D14  18 13
L_6D16:
	dec a                     ; 6D16  3D
	jr nz,L_6D1E              ; 6D17  20 05
	ld a,(iy+4)               ; 6D19  FD 7E 04
	jr L_6D29                 ; 6D1C  18 0B
L_6D1E:
	dec a                     ; 6D1E  3D
	jr nz,L_6D26              ; 6D1F  20 05
	ld a,(iy+9)               ; 6D21  FD 7E 09
	jr L_6D29                 ; 6D24  18 03
L_6D26:
	ld a,(iy+1)               ; 6D26  FD 7E 01
L_6D29:
	ld c,a                    ; 6D29  4F
	sub 1Ch                   ; 6D2A  D6 1C
	cp 03h                    ; 6D2C  FE 03
	jp c,L_6D36               ; 6D2E  DA 36 6D
	ld (ix+3),00h             ; 6D31  DD 36 03 00
	ret                       ; 6D35  C9
L_6D36:
	ld a,(ix+3)               ; 6D36  DD 7E 03
	and 01h                   ; 6D39  E6 01
	jr z,L_6D4A               ; 6D3B  28 0D
	ld a,c                    ; 6D3D  79
	ld b,(ix+6)               ; 6D3E  DD 46 06
	ld (ix+5),b               ; 6D41  DD 70 05
	ld (ix+6),a               ; 6D44  DD 77 06
	jp L_6C21                 ; 6D47  C3 21 6C
L_6D4A:
	ld a,c                    ; 6D4A  79
	ld b,(ix+5)               ; 6D4B  DD 46 05
	ld (ix+6),b               ; 6D4E  DD 70 06
	ld (ix+5),a               ; 6D51  DD 77 05
	jp L_6C21                 ; 6D54  C3 21 6C
L_6D57:
	ld b,(ix+5)               ; 6D57  DD 46 05
	call L_6DE6               ; 6D5A  CD E6 6D
	ld b,(ix+6)               ; 6D5D  DD 46 06
	call L_6DE6               ; 6D60  CD E6 6D
	ld a,(D_6E07)             ; 6D63  3A 07 6E
	dec a                     ; 6D66  3D
	ld b,a                    ; 6D67  47
	ld hl,D_DF02              ; 6D68  21 02 DF
	ld de,0009h               ; 6D6B  11 09 00
L_6D6E:
	add hl,de                 ; 6D6E  19
	djnz L_6D6E               ; 6D6F  10 FD
	ld b,(ix+4)               ; 6D71  DD 46 04
	ld de,0003h               ; 6D74  11 03 00
L_6D77:
	add hl,de                 ; 6D77  19
	djnz L_6D77               ; 6D78  10 FD
	ex de,hl                  ; 6D7A  EB
	ld hl,D_E022              ; 6D7B  21 22 E0
	ld b,00h                  ; 6D7E  06 00
	ld c,09h                  ; 6D80  0E 09
	ldir                      ; 6D82  ED B0
	ret                       ; 6D84  C9
L_6D85:
	ld b,(ix+5)               ; 6D85  DD 46 05
	call L_6DE6               ; 6D88  CD E6 6D
	ld b,(ix+6)               ; 6D8B  DD 46 06
	call L_6DE6               ; 6D8E  CD E6 6D
	ld a,(D_6E07)             ; 6D91  3A 07 6E
	dec a                     ; 6D94  3D
	ld b,a                    ; 6D95  47
	ld hl,D_DF02              ; 6D96  21 02 DF
	ld de,0009h               ; 6D99  11 09 00
L_6D9C:
	add hl,de                 ; 6D9C  19
	djnz L_6D9C               ; 6D9D  10 FD
	ld a,(ix+4)               ; 6D9F  DD 7E 04
	dec a                     ; 6DA2  3D
	jr nz,L_6DC5              ; 6DA3  20 20
	inc hl                    ; 6DA5  23
	ex de,hl                  ; 6DA6  EB
	ld hl,D_E022              ; 6DA7  21 22 E0
	ld b,03h                  ; 6DAA  06 03
L_6DAC:
	ld a,(hl)                 ; 6DAC  7E
	ld (de),a                 ; 6DAD  12
	inc hl                    ; 6DAE  23
	inc de                    ; 6DAF  13
	ld a,(hl)                 ; 6DB0  7E
	ld (de),a                 ; 6DB1  12
	inc hl                    ; 6DB2  23
	push hl                   ; 6DB3  E5
	ld hl,0007h               ; 6DB4  21 07 00
	add hl,de                 ; 6DB7  19
	ex de,hl                  ; 6DB8  EB
	pop hl                    ; 6DB9  E1
	ld a,(hl)                 ; 6DBA  7E
	ld (de),a                 ; 6DBB  12
	dec de                    ; 6DBC  1B
	dec de                    ; 6DBD  1B
	dec de                    ; 6DBE  1B
	dec de                    ; 6DBF  1B
	dec de                    ; 6DC0  1B
	inc hl                    ; 6DC1  23
	djnz L_6DAC               ; 6DC2  10 E8
	ret                       ; 6DC4  C9
L_6DC5:
	inc hl                    ; 6DC5  23
	inc hl                    ; 6DC6  23
	ex de,hl                  ; 6DC7  EB
	ld hl,D_E022              ; 6DC8  21 22 E0
	ld b,03h                  ; 6DCB  06 03
L_6DCD:
	ld a,(hl)                 ; 6DCD  7E
	ld (de),a                 ; 6DCE  12
	inc hl                    ; 6DCF  23
	push hl                   ; 6DD0  E5
	ld hl,0007h               ; 6DD1  21 07 00
	add hl,de                 ; 6DD4  19
	ex de,hl                  ; 6DD5  EB
	pop hl                    ; 6DD6  E1
	ld a,(hl)                 ; 6DD7  7E
	ld (de),a                 ; 6DD8  12
	inc hl                    ; 6DD9  23
	inc de                    ; 6DDA  13
	ld a,(hl)                 ; 6DDB  7E
	ld (de),a                 ; 6DDC  12
	dec de                    ; 6DDD  1B
	dec de                    ; 6DDE  1B
	dec de                    ; 6DDF  1B
	dec de                    ; 6DE0  1B
	dec de                    ; 6DE1  1B
	inc hl                    ; 6DE2  23
	djnz L_6DCD               ; 6DE3  10 E8
	ret                       ; 6DE5  C9
L_6DE6:
	ld hl,D_DF02              ; 6DE6  21 02 DF
	ld de,0009h               ; 6DE9  11 09 00
L_6DEC:
	add hl,de                 ; 6DEC  19
	djnz L_6DEC               ; 6DED  10 FD
	push hl                   ; 6DEF  E5
	ld hl,D_DF02              ; 6DF0  21 02 DF
	ld a,(D_6E07)             ; 6DF3  3A 07 6E
	inc a                     ; 6DF6  3C
	ld (D_6E07),a             ; 6DF7  32 07 6E
	ld b,a                    ; 6DFA  47
L_6DFB:
	add hl,de                 ; 6DFB  19
	djnz L_6DFB               ; 6DFC  10 FD
	ex de,hl                  ; 6DFE  EB
	pop hl                    ; 6DFF  E1
	ld b,00h                  ; 6E00  06 00
	ld c,09h                  ; 6E02  0E 09
	ldir                      ; 6E04  ED B0
	ret                       ; 6E06  C9
D_6E07:
	db 00h	; 6E07 .
L_6E08:
	ld a,(ix+3)               ; 6E08  DD 7E 03
	and 01h                   ; 6E0B  E6 01
	jr z,L_6E23               ; 6E0D  28 14
	ld a,(ix+4)               ; 6E0F  DD 7E 04
	and a                     ; 6E12  A7
	jr z,L_6E38               ; 6E13  28 23
	ld a,(D_6E07)             ; 6E15  3A 07 6E
	ld (hl),a                 ; 6E18  77
	dec a                     ; 6E19  3D
	ld hl,(CASILLA)           ; 6E1A  2A 42 67
	ld de,0041h               ; 6E1D  11 41 00
	add hl,de                 ; 6E20  19
	ld (hl),a                 ; 6E21  77
	ret                       ; 6E22  C9
L_6E23:
	ld a,(ix+4)               ; 6E23  DD 7E 04
	and a                     ; 6E26  A7
	jr z,L_6E47               ; 6E27  28 1E
	ld a,(D_6E07)             ; 6E29  3A 07 6E
	dec a                     ; 6E2C  3D
	ld (hl),a                 ; 6E2D  77
	inc a                     ; 6E2E  3C
	ld hl,(CASILLA)           ; 6E2F  2A 42 67
	ld de,0041h               ; 6E32  11 41 00
	add hl,de                 ; 6E35  19
	ld (hl),a                 ; 6E36  77
	ret                       ; 6E37  C9
L_6E38:
	ld a,20h                  ; 6E38  3E 20
	ld (hl),a                 ; 6E3A  77
	ld a,(ix+5)               ; 6E3B  DD 7E 05
	ld hl,(CASILLA)           ; 6E3E  2A 42 67
	ld de,0041h               ; 6E41  11 41 00
	add hl,de                 ; 6E44  19
	ld (hl),a                 ; 6E45  77
	ret                       ; 6E46  C9
L_6E47:
	ld a,20h                  ; 6E47  3E 20
	ld (hl),a                 ; 6E49  77
	ld a,(ix+6)               ; 6E4A  DD 7E 06
	ld hl,(CASILLA)           ; 6E4D  2A 42 67
	ld de,0041h               ; 6E50  11 41 00
	add hl,de                 ; 6E53  19
	ld (hl),a                 ; 6E54  77
	ret                       ; 6E55  C9
	db 00h	; 6E56 .
L_6E57:
	ld a,(VIDAS)              ; 6E57  3A 97 67
	cp 09h                    ; 6E5A  FE 09
	jr nc,L_6E61              ; 6E5C  30 03
	call SUMA_VIDA            ; 6E5E  CD 99 50
L_6E61:
	call L_6E67               ; 6E61  CD 67 6E
	jp L_6985                 ; 6E64  C3 85 69
L_6E67:
	call L_6AB2               ; 6E67  CD B2 6A
L_6E6A:
	ld ix,D_6BCE              ; 6E6A  DD 21 CE 6B
	call CASILLA_DE           ; 6E6E  CD CC 67
	ld ix,(CASILLA)           ; 6E71  DD 2A 42 67
	ld (ix+65),41h            ; 6E75  DD 36 41 41
	ld a,(ix+64)              ; 6E79  DD 7E 40
	cp 0Bh                    ; 6E7C  FE 0B
	jr nz,L_6E88              ; 6E7E  20 08
	ld a,(ix+65)              ; 6E80  DD 7E 41
	add a,02h                 ; 6E83  C6 02
	ld (ix+65),a              ; 6E85  DD 77 41
L_6E88:
	ld a,(ix+1)               ; 6E88  DD 7E 01
	cp 0Bh                    ; 6E8B  FE 0B
	jr nz,L_6E96              ; 6E8D  20 07
	ld a,(ix+65)              ; 6E8F  DD 7E 41
	inc a                     ; 6E92  3C
	ld (ix+65),a              ; 6E93  DD 77 41
L_6E96:
	ld a,(ix+0)               ; 6E96  DD 7E 00
	cp 0Bh                    ; 6E99  FE 0B
	jr nz,L_6EA5              ; 6E9B  20 08
	ld a,(ix+65)              ; 6E9D  DD 7E 41
	add a,04h                 ; 6EA0  C6 04
	ld (ix+65),a              ; 6EA2  DD 77 41
L_6EA5:
	ld a,04h                  ; 6EA5  3E 04
	call PIDE_EFECTO          ; 6EA7  CD 03 40
	ret                       ; 6EAA  C9
L_6EAB:
	ld bc,0502h               ; 6EAB  01 02 05
	call SUMA_PUNTOS          ; 6EAE  CD E7 4F
	call L_6E67               ; 6EB1  CD 67 6E
	jp L_6985                 ; 6EB4  C3 85 69
ANIMA_COLORES:
	ld de,0009h               ; 6EB7  11 09 00
	ld a,(D_6EF4)             ; 6EBA  3A F4 6E
	dec a                     ; 6EBD  3D
	jr nz,L_6EC2              ; 6EBE  20 02
	ld a,03h                  ; 6EC0  3E 03
L_6EC2:
	ld (D_6EF4),a             ; 6EC2  32 F4 6E
	ld b,a                    ; 6EC5  47
	ld hl,D_E034              ; 6EC6  21 34 E0
L_6EC9:
	add hl,de                 ; 6EC9  19
	djnz L_6EC9               ; 6ECA  10 FD
	ld de,D_E02B              ; 6ECC  11 2B E0
	ld bc,0009h               ; 6ECF  01 09 00
	ldir                      ; 6ED2  ED B0
	ld de,0009h               ; 6ED4  11 09 00
	ld a,(D_6EF5)             ; 6ED7  3A F5 6E
	inc a                     ; 6EDA  3C
	cp 04h                    ; 6EDB  FE 04
	jr nz,L_6EE1              ; 6EDD  20 02
	ld a,01h                  ; 6EDF  3E 01
L_6EE1:
	ld (D_6EF5),a             ; 6EE1  32 F5 6E
	ld b,a                    ; 6EE4  47
	ld hl,D_E034              ; 6EE5  21 34 E0
L_6EE8:
	add hl,de                 ; 6EE8  19
	djnz L_6EE8               ; 6EE9  10 FD
	ld de,D_E034              ; 6EEB  11 34 E0
	ld bc,0009h               ; 6EEE  01 09 00
	ldir                      ; 6EF1  ED B0
	ret                       ; 6EF3  C9
D_6EF4:
	db 03h	; 6EF4 .
D_6EF5:
	db 03h	; 6EF5 .
L_6EF6:
	ld ix,HUMPHREY            ; 6EF6  DD 21 25 67
	call PINTA_BALDOSAS       ; 6EFA  CD 98 64
	ld a,01h                  ; 6EFD  3E 01
	jp L_6B39                 ; 6EFF  C3 39 6B
L_6F02:
	ld ix,HUMPHREY            ; 6F02  DD 21 25 67
	call PINTA_BALDOSAS       ; 6F06  CD 98 64
	ld a,02h                  ; 6F09  3E 02
	jp L_6B39                 ; 6F0B  C3 39 6B
L_6F0E:
	ld a,0F1h                 ; 6F0E  3E F1
	ld (D_D577),a             ; 6F10  32 77 D5
	ld a,07h                  ; 6F13  3E 07
	ld (D_6F21),a             ; 6F15  32 21 6F
	ld a,23h                  ; 6F18  3E 23
	ld (D_6F20),a             ; 6F1A  32 20 6F
	jp L_6985                 ; 6F1D  C3 85 69
D_6F20:
	db 00h	; 6F20 .
D_6F21:
	db 06h	; 6F21 .
L_6F22:
	ld a,(D_D577)             ; 6F22  3A 77 D5
	cp 0F1h                   ; 6F25  FE F1
	jp z,L_6985               ; 6F27  CA 85 69
	xor a                     ; 6F2A  AF
	ld (JUGANDO),a            ; 6F2B  32 DE 7B
	jp L_6985                 ; 6F2E  C3 85 69
PARPADEO:
	ld a,(D_6F20)             ; 6F31  3A 20 6F
	and a                     ; 6F34  A7
	jr z,L_6F3C               ; 6F35  28 05
	dec a                     ; 6F37  3D
	ld (D_6F20),a             ; 6F38  32 20 6F
	ret                       ; 6F3B  C9
L_6F3C:
	ld a,(D_6F21)             ; 6F3C  3A 21 6F
	dec a                     ; 6F3F  3D
	ld (D_6F21),a             ; 6F40  32 21 6F
	ld hl,D_55EC              ; 6F43  21 EC 55
	ld e,a                    ; 6F46  5F
	ld d,00h                  ; 6F47  16 00
	add hl,de                 ; 6F49  19
	ld a,(hl)                 ; 6F4A  7E
	cp 20h                    ; 6F4B  FE 20
	jr nc,L_6F56              ; 6F4D  30 07
	ld a,06h                  ; 6F4F  3E 06
	ld (D_6F21),a             ; 6F51  32 21 6F
	ld a,0A1h                 ; 6F54  3E A1
L_6F56:
	ld (D_D577),a             ; 6F56  32 77 D5
	ret                       ; 6F59  C9
L_6F5A:
	ld a,(D_6FC6)             ; 6F5A  3A C6 6F
	and a                     ; 6F5D  A7
	jp z,L_6985               ; 6F5E  CA 85 69
	xor a                     ; 6F61  AF
	ld (D_6FC6),a             ; 6F62  32 C6 6F
	jp L_6FA0                 ; 6F65  C3 A0 6F
L_6F68:
	ld a,01h                  ; 6F68  3E 01
	ld (D_6FC6),a             ; 6F6A  32 C6 6F
	call L_6E67               ; 6F6D  CD 67 6E
	jp L_6985                 ; 6F70  C3 85 69
L_6F73:
	xor a                     ; 6F73  AF
	ld (D_6FC8),a             ; 6F74  32 C8 6F
	ld (D_6FC9),a             ; 6F77  32 C9 6F
	ld a,0FFh                 ; 6F7A  3E FF
	ld (D_6FC7),a             ; 6F7C  32 C7 6F
	ld a,0FDh                 ; 6F7F  3E FD
	ld (D_6FCA),a             ; 6F81  32 CA 6F
	jr L_6F97                 ; 6F84  18 11
L_6F86:
	xor a                     ; 6F86  AF
	ld (D_6FC7),a             ; 6F87  32 C7 6F
	ld (D_6FC8),a             ; 6F8A  32 C8 6F
	ld a,0FFh                 ; 6F8D  3E FF
	ld (D_6FC9),a             ; 6F8F  32 C9 6F
	ld a,0F2h                 ; 6F92  3E F2
	ld (D_6FCA),a             ; 6F94  32 CA 6F
L_6F97:
	call L_6E67               ; 6F97  CD 67 6E
	call FIN_DESTELLO         ; 6F9A  CD 17 70
	jp L_6985                 ; 6F9D  C3 85 69
L_6FA0:
	xor a                     ; 6FA0  AF
	ld (D_6FC7),a             ; 6FA1  32 C7 6F
	ld (D_6FC9),a             ; 6FA4  32 C9 6F
	ld a,0FFh                 ; 6FA7  3E FF
	ld (D_6FC8),a             ; 6FA9  32 C8 6F
	ld a,01h                  ; 6FAC  3E 01
	ld (D_5CB3),a             ; 6FAE  32 B3 5C
	xor a                     ; 6FB1  AF
	ld (D_5CB4),a             ; 6FB2  32 B4 5C
	ld a,02h                  ; 6FB5  3E 02
	ld (D_5CB5),a             ; 6FB7  32 B5 5C
	ld a,03h                  ; 6FBA  3E 03
	ld (D_5CB6),a             ; 6FBC  32 B6 5C
	ld a,0F8h                 ; 6FBF  3E F8
	ld (D_6FCA),a             ; 6FC1  32 CA 6F
	jr L_6F97                 ; 6FC4  18 D1
D_6FC6:
	db 00h	; 6FC6 .
D_6FC7:
	db 00h	; 6FC7 .
D_6FC8:
	db 00h	; 6FC8 .
D_6FC9:
	db 00h	; 6FC9 .
D_6FCA:
	db 00h	; 6FCA .
TEMPORIZADOR1:
	ld a,(D_6FC9)             ; 6FCB  3A C9 6F
	and a                     ; 6FCE  A7
	ret z                     ; 6FCF  C8
	dec a                     ; 6FD0  3D
	ld (D_6FC9),a             ; 6FD1  32 C9 6F
L_6FD4:
	and a                     ; 6FD4  A7
	jr z,PREPARA_TEMPORIZADORES; 6FD5  28 31
	cp 1Eh                    ; 6FD7  FE 1E
	jr c,L_700F               ; 6FD9  38 34
	ret                       ; 6FDB  C9
TEMPORIZADOR2:
	ld a,(D_6FC8)             ; 6FDC  3A C8 6F
	and a                     ; 6FDF  A7
	jr z,L_6FE8               ; 6FE0  28 06
	dec a                     ; 6FE2  3D
	ld (D_6FC8),a             ; 6FE3  32 C8 6F
	jr L_6FD4                 ; 6FE6  18 EC
L_6FE8:
	xor a                     ; 6FE8  AF
	ld (D_5CB3),a             ; 6FE9  32 B3 5C
	ld a,01h                  ; 6FEC  3E 01
	ld (D_5CB4),a             ; 6FEE  32 B4 5C
	ld a,03h                  ; 6FF1  3E 03
	ld (D_5CB5),a             ; 6FF3  32 B5 5C
	ld a,02h                  ; 6FF6  3E 02
	ld (D_5CB6),a             ; 6FF8  32 B6 5C
	xor a                     ; 6FFB  AF
	ret                       ; 6FFC  C9
TEMPORIZADOR3:
	ld a,(D_6FC7)             ; 6FFD  3A C7 6F
	and a                     ; 7000  A7
	ret z                     ; 7001  C8
	dec a                     ; 7002  3D
	ld (D_6FC7),a             ; 7003  32 C7 6F
	jr L_6FD4                 ; 7006  18 CC
PREPARA_TEMPORIZADORES:
	ld a,0F4h                 ; 7008  3E F4
	ld (D_6FCA),a             ; 700A  32 CA 6F
	jr FIN_DESTELLO           ; 700D  18 08
L_700F:
	ld a,(D_6FCA)             ; 700F  3A CA 6F
	xor 0Ah                   ; 7012  EE 0A
	ld (D_6FCA),a             ; 7014  32 CA 6F
FIN_DESTELLO:
	ld hl,3548h               ; 7017  21 48 35
	ld bc,0070h               ; 701A  01 70 00
	ld a,(D_6FCA)             ; 701D  3A CA 6F
	call FILVRM               ; 7020  CD 56 00
	ld hl,3648h               ; 7023  21 48 36
	ld bc,0070h               ; 7026  01 70 00
	ld a,(D_6FCA)             ; 7029  3A CA 6F
	call FILVRM               ; 702C  CD 56 00
	ld hl,3748h               ; 702F  21 48 37
	ld bc,0070h               ; 7032  01 70 00
	ld a,(D_6FCA)             ; 7035  3A CA 6F
	call FILVRM               ; 7038  CD 56 00
	ret                       ; 703B  C9
L_703C:
	ld a,(D_709E)             ; 703C  3A 9E 70
	and a                     ; 703F  A7
	jp nz,L_6985              ; 7040  C2 85 69
	ld a,14h                  ; 7043  3E 14
	ld (D_709E),a             ; 7045  32 9E 70
	ld ix,HUMPHREY            ; 7048  DD 21 25 67
	ld iy,D_719A              ; 704C  FD 21 9A 71
	ld a,(ix+0)               ; 7050  DD 7E 00
	ld (iy+0),a               ; 7053  FD 77 00
	ld a,(ix+1)               ; 7056  DD 7E 01
	ld (iy+1),a               ; 7059  FD 77 01
	ld a,(ix+2)               ; 705C  DD 7E 02
	ld (iy+2),a               ; 705F  FD 77 02
	ld ix,D_719A              ; 7062  DD 21 9A 71
	call CAMBIA_CASILLA       ; 7066  CD B6 6A
	ld hl,(D_6BCE)            ; 7069  2A CE 6B
	ld (D_71C1),hl            ; 706C  22 C1 71
	ld de,0010h               ; 706F  11 10 00
	and a                     ; 7072  A7
	sbc hl,de                 ; 7073  ED 52
	ld (D_71A7),hl            ; 7075  22 A7 71
	ld (D_71DB),hl            ; 7078  22 DB 71
	ld de,0018h               ; 707B  11 18 00
	add hl,de                 ; 707E  19
	ld (D_71B4),hl            ; 707F  22 B4 71
	ld (D_71CE),hl            ; 7082  22 CE 71
	ld a,(D_6BD0)             ; 7085  3A D0 6B
	ld (D_71C3),a             ; 7088  32 C3 71
	sub 10h                   ; 708B  D6 10
	ld (D_71A9),a             ; 708D  32 A9 71
	ld (D_71B6),a             ; 7090  32 B6 71
	add a,18h                 ; 7093  C6 18
	ld (D_71D0),a             ; 7095  32 D0 71
	ld (D_71DD),a             ; 7098  32 DD 71
	jp L_6985                 ; 709B  C3 85 69
D_709E:
	db 00h	; 709E .
DESTELLO:
	ld a,(D_709E)             ; 709F  3A 9E 70
	and a                     ; 70A2  A7
	ret z                     ; 70A3  C8
	cp 06h                    ; 70A4  FE 06
	jr c,L_70BB               ; 70A6  38 13
	dec a                     ; 70A8  3D
	ld (D_709E),a             ; 70A9  32 9E 70
	ld a,(D_D565)             ; 70AC  3A 65 D5
	add a,10h                 ; 70AF  C6 10
	cp 0F0h                   ; 70B1  FE F0
	jr c,L_70B7               ; 70B3  38 02
	ld a,21h                  ; 70B5  3E 21
L_70B7:
	ld (D_D565),a             ; 70B7  32 65 D5
	ret                       ; 70BA  C9
L_70BB:
	dec a                     ; 70BB  3D
	jr nz,L_70CD              ; 70BC  20 0F
	ld (D_709E),a             ; 70BE  32 9E 70
	ld ix,D_71C1              ; 70C1  DD 21 C1 71
	ld (ix+12),11h            ; 70C5  DD 36 0C 11
	call DIBUJA_FIGURA        ; 70C9  CD 37 74
	ret                       ; 70CC  C9
L_70CD:
	dec a                     ; 70CD  3D
	jr nz,L_70F7              ; 70CE  20 27
	ld a,01h                  ; 70D0  3E 01
	ld (D_709E),a             ; 70D2  32 9E 70
	ld ix,D_71B4              ; 70D5  DD 21 B4 71
	ld (ix+12),11h            ; 70D9  DD 36 0C 11
	call DIBUJA_FIGURA        ; 70DD  CD 37 74
	ld ix,D_71CE              ; 70E0  DD 21 CE 71
	ld (ix+12),11h            ; 70E4  DD 36 0C 11
	call DIBUJA_FIGURA        ; 70E8  CD 37 74
	ld ix,D_71C1              ; 70EB  DD 21 C1 71
	ld (ix+12),10h            ; 70EF  DD 36 0C 10
	call DIBUJA_FIGURA        ; 70F3  CD 37 74
	ret                       ; 70F6  C9
L_70F7:
	dec a                     ; 70F7  3D
	jr nz,L_7137              ; 70F8  20 3D
	ld a,02h                  ; 70FA  3E 02
	ld (D_709E),a             ; 70FC  32 9E 70
	ld ix,D_71A7              ; 70FF  DD 21 A7 71
	ld (ix+12),11h            ; 7103  DD 36 0C 11
	call DIBUJA_FIGURA        ; 7107  CD 37 74
	ld ix,D_71DB              ; 710A  DD 21 DB 71
	ld (ix+12),11h            ; 710E  DD 36 0C 11
	call DIBUJA_FIGURA        ; 7112  CD 37 74
	ld ix,D_71B4              ; 7115  DD 21 B4 71
	ld (ix+12),10h            ; 7119  DD 36 0C 10
	call DIBUJA_FIGURA        ; 711D  CD 37 74
	ld ix,D_71CE              ; 7120  DD 21 CE 71
	ld (ix+12),10h            ; 7124  DD 36 0C 10
	call DIBUJA_FIGURA        ; 7128  CD 37 74
	ld ix,D_71C1              ; 712B  DD 21 C1 71
	ld (ix+12),0Fh            ; 712F  DD 36 0C 0F
	call DIBUJA_FIGURA        ; 7133  CD 37 74
	ret                       ; 7136  C9
L_7137:
	dec a                     ; 7137  3D
	jr nz,L_716C              ; 7138  20 32
	ld a,03h                  ; 713A  3E 03
	ld (D_709E),a             ; 713C  32 9E 70
	ld ix,D_71A7              ; 713F  DD 21 A7 71
	ld (ix+12),10h            ; 7143  DD 36 0C 10
	call DIBUJA_FIGURA        ; 7147  CD 37 74
	ld ix,D_71DB              ; 714A  DD 21 DB 71
	ld (ix+12),10h            ; 714E  DD 36 0C 10
	call DIBUJA_FIGURA        ; 7152  CD 37 74
	ld ix,D_71B4              ; 7155  DD 21 B4 71
	ld (ix+12),0Fh            ; 7159  DD 36 0C 0F
	call DIBUJA_FIGURA        ; 715D  CD 37 74
	ld ix,D_71CE              ; 7160  DD 21 CE 71
	ld (ix+12),0Fh            ; 7164  DD 36 0C 0F
	call DIBUJA_FIGURA        ; 7168  CD 37 74
	ret                       ; 716B  C9
L_716C:
	dec a                     ; 716C  3D
	ld a,04h                  ; 716D  3E 04
	ld (D_709E),a             ; 716F  32 9E 70
	ld ix,D_719A              ; 7172  DD 21 9A 71
	call CAMBIA_CASILLA       ; 7176  CD B6 6A
	call L_6E6A               ; 7179  CD 6A 6E
	call L_71E8               ; 717C  CD E8 71
	ld ix,D_71A7              ; 717F  DD 21 A7 71
	ld (ix+12),0Fh            ; 7183  DD 36 0C 0F
	call DIBUJA_FIGURA        ; 7187  CD 37 74
	ld ix,D_71DB              ; 718A  DD 21 DB 71
	ld (ix+12),0Fh            ; 718E  DD 36 0C 0F
	call DIBUJA_FIGURA        ; 7192  CD 37 74
	xor a                     ; 7195  AF
	call PIDE_EFECTO          ; 7196  CD 03 40
	ret                       ; 7199  C9
D_719A:
	db 00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h	; 719A .............
D_71A7:
	db 0D0h,00h	; 71A7 ..
D_71A9:
	db 70h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h	; 71A9 p..........
D_71B4:
	db 0E8h,00h	; 71B4 ..
D_71B6:
	db 70h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h	; 71B6 p..........
D_71C1:
	db 0E0h,00h	; 71C1 ..
D_71C3:
	db 80h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h	; 71C3 ...........
D_71CE:
	db 0D0h,00h	; 71CE ..
D_71D0:
	db 88h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h	; 71D0 ...........
D_71DB:
	db 0E8h,00h	; 71DB ..
D_71DD:
	db 88h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h	; 71DD ...........
L_71E8:
	ld ix,ENEMIGOS            ; 71E8  DD 21 29 58
	ld a,01h                  ; 71EC  3E 01
	ld (D_7254),a             ; 71EE  32 54 72
L_71F1:
	ld a,(ix+0)               ; 71F1  DD 7E 00
	cp 0FFh                   ; 71F4  FE FF
	jp z,L_7244               ; 71F6  CA 44 72
	ld e,a                    ; 71F9  5F
	ld d,(ix+1)               ; 71FA  DD 56 01
	push de                   ; 71FD  D5
	ld hl,(D_71C1)            ; 71FE  2A C1 71
	ld de,003Bh               ; 7201  11 3B 00
	and a                     ; 7204  A7
	sbc hl,de                 ; 7205  ED 52
	pop de                    ; 7207  D1
	ex de,hl                  ; 7208  EB
	and a                     ; 7209  A7
	sbc hl,de                 ; 720A  ED 52
	jr c,L_7237               ; 720C  38 29
	ld a,h                    ; 720E  7C
	and a                     ; 720F  A7
	jr nz,L_7237              ; 7210  20 25
	ld a,l                    ; 7212  7D
	cp 78h                    ; 7213  FE 78
	jr nc,L_7237              ; 7215  30 20
	ld a,(D_71C3)             ; 7217  3A C3 71
	sub 3Bh                   ; 721A  D6 3B
	ld c,a                    ; 721C  4F
	ld a,(ix+2)               ; 721D  DD 7E 02
	and a                     ; 7220  A7
	sbc a,c                   ; 7221  99
	jr c,L_7237               ; 7222  38 13
	cp 78h                    ; 7224  FE 78
	jr nc,L_7237              ; 7226  30 0F
	ld a,(D_7254)             ; 7228  3A 54 72
	and a                     ; 722B  A7
	jr nz,L_7233              ; 722C  20 05
	xor a                     ; 722E  AF
	ld (JUGANDO),a            ; 722F  32 DE 7B
	ret                       ; 7232  C9
L_7233:
	ld (ix+6),01h             ; 7233  DD 36 06 01
L_7237:
	ld a,(D_7254)             ; 7237  3A 54 72
	and a                     ; 723A  A7
	ret z                     ; 723B  C8
	ld bc,0007h               ; 723C  01 07 00
	add ix,bc                 ; 723F  DD 09
	jp L_71F1                 ; 7241  C3 F1 71
L_7244:
	ld a,(FASE_SALTO)         ; 7244  3A 84 4B
	and a                     ; 7247  A7
	ret nz                    ; 7248  C0
	ld ix,HUMPHREY            ; 7249  DD 21 25 67
	xor a                     ; 724D  AF
	ld (D_7254),a             ; 724E  32 54 72
	jp L_71F1                 ; 7251  C3 F1 71
D_7254:
	db 00h	; 7254 .
;------------------------------------------------------------------------------------------
; PREPARA_LISTA_VRAM: construye en E330h la lista de volcado (21 filas x 32 casillas, 4 bytes cada una).
PREPARA_LISTA_VRAM:
	ld hl,INICIO              ; 7255  21 00 40
	ld bc,2015h               ; 7258  01 15 20
	ld ix,V_E330              ; 725B  DD 21 30 E3
L_725F:
	push bc                   ; 725F  C5
L_7260:
	push bc                   ; 7260  C5
	ld de,D_7970              ; 7261  11 70 79
	ld (ix+0),01h             ; 7264  DD 36 00 01
	ld (ix+2),e               ; 7268  DD 73 02
	ld (ix+3),d               ; 726B  DD 72 03
	ld (ix+1),89h             ; 726E  DD 36 01 89
	ld bc,0004h               ; 7272  01 04 00
	add ix,bc                 ; 7275  DD 09
	pop bc                    ; 7277  C1
	djnz L_7260               ; 7278  10 E6
	ld (ix-3),07h             ; 727A  DD 36 FD 07
	ld bc,0014h               ; 727E  01 14 00
	add ix,bc                 ; 7281  DD 09
	inc h                     ; 7283  24
	ld (ix-7),l               ; 7284  DD 75 F9
	ld (ix-3),h               ; 7287  DD 74 FD
	pop bc                    ; 728A  C1
	dec c                     ; 728B  0D
	jr nz,L_725F              ; 728C  20 D1
	ld (ix-23),00h            ; 728E  DD 36 E9 00
	ret                       ; 7292  C9
;------------------------------------------------------------------------------------------
; VUELCA_VRAM: recorre la lista de E330h con la pila (POP) y manda a la VRAM los 8 bytes de patron (y de color si hace falta) de cada casilla. El puerto sale de 0006h de la BIOS. Los NOP dan tiempo al TMS9918 entre escrituras de color.
VUELCA_VRAM:
	ld (PILA_GUARDADA),sp     ; 7293  ED 73 1D 73
	di                        ; 7297  F3
	ld sp,V_E330              ; 7298  31 30 E3	; la pila apunta a la lista de casillas
	ld hl,INICIO              ; 729B  21 00 40
	jp L_732A                 ; 729E  C3 2A 73
L_72A1:
	pop de                    ; 72A1  D1
	ld a,d                    ; 72A2  7A
	ld (D_7317),a             ; 72A3  32 17 73
	bit 2,e                   ; 72A6  CB 53
	jr nz,L_72EE              ; 72A8  20 44
	set 5,h                   ; 72AA  CB EC
	inc c                     ; 72AC  0C
	out (c),l                 ; 72AD  ED 69
	set 6,h                   ; 72AF  CB F4
	out (c),h                 ; 72B1  ED 61
	dec c                     ; 72B3  0D
	nop                       ; 72B4  00
	nop                       ; 72B5  00
	nop                       ; 72B6  00
	out (c),e                 ; 72B7  ED 59
	nop                       ; 72B9  00
	nop                       ; 72BA  00
	nop                       ; 72BB  00
	nop                       ; 72BC  00
	out (c),e                 ; 72BD  ED 59
	nop                       ; 72BF  00
	nop                       ; 72C0  00
	nop                       ; 72C1  00
	nop                       ; 72C2  00
	out (c),e                 ; 72C3  ED 59
	nop                       ; 72C5  00
	nop                       ; 72C6  00
	nop                       ; 72C7  00
	nop                       ; 72C8  00
	out (c),e                 ; 72C9  ED 59
	nop                       ; 72CB  00
	nop                       ; 72CC  00
	nop                       ; 72CD  00
	nop                       ; 72CE  00
	out (c),e                 ; 72CF  ED 59
	nop                       ; 72D1  00
	nop                       ; 72D2  00
	nop                       ; 72D3  00
	nop                       ; 72D4  00
	out (c),e                 ; 72D5  ED 59
	nop                       ; 72D7  00
	nop                       ; 72D8  00
	nop                       ; 72D9  00
	nop                       ; 72DA  00
	out (c),e                 ; 72DB  ED 59
	nop                       ; 72DD  00
	nop                       ; 72DE  00
	nop                       ; 72DF  00
	nop                       ; 72E0  00
	out (c),e                 ; 72E1  ED 59
	nop                       ; 72E3  00
	res 5,h                   ; 72E4  CB AC
	inc c                     ; 72E6  0C
	out (c),l                 ; 72E7  ED 69
	set 6,h                   ; 72E9  CB F4
	out (c),h                 ; 72EB  ED 61
	dec c                     ; 72ED  0D
L_72EE:
	pop de                    ; 72EE  D1
	ld a,(de)                 ; 72EF  1A
	out (c),a                 ; 72F0  ED 79
	inc e                     ; 72F2  1C
	inc l                     ; 72F3  2C
	ld a,(de)                 ; 72F4  1A
	out (c),a                 ; 72F5  ED 79
	inc e                     ; 72F7  1C
	inc l                     ; 72F8  2C
	ld a,(de)                 ; 72F9  1A
	out (c),a                 ; 72FA  ED 79
	inc e                     ; 72FC  1C
	inc l                     ; 72FD  2C
	ld a,(de)                 ; 72FE  1A
	out (c),a                 ; 72FF  ED 79
	inc e                     ; 7301  1C
	inc l                     ; 7302  2C
	ld a,(de)                 ; 7303  1A
	out (c),a                 ; 7304  ED 79
	inc e                     ; 7306  1C
	inc l                     ; 7307  2C
	ld a,(de)                 ; 7308  1A
	out (c),a                 ; 7309  ED 79
	inc e                     ; 730B  1C
	inc l                     ; 730C  2C
	ld a,(de)                 ; 730D  1A
	out (c),a                 ; 730E  ED 79
	inc e                     ; 7310  1C
	inc l                     ; 7311  2C
	ld a,(de)                 ; 7312  1A
	out (c),a                 ; 7313  ED 79
	inc l                     ; 7315  2C
SALTO_VRAM:
	jr SALTO_VRAM             ; 7316  18 FE
	ld sp,(PILA_GUARDADA)     ; 7318  ED 7B 1D 73
	ret                       ; 731C  C9
PILA_GUARDADA:
	db 00h,00h	; 731D ..
	ld hl,000Ch               ; 731F  21 0C 00
	add hl,sp                 ; 7322  39
	ld sp,hl                  ; 7323  F9
	pop hl                    ; 7324  E1
	ld a,h                    ; 7325  7C
	pop bc                    ; 7326  C1
	pop hl                    ; 7327  E1
	ld l,a                    ; 7328  6F
	pop bc                    ; 7329  C1
L_732A:
	ld bc,(0006h)             ; 732A  ED 4B 06 00	; C = puerto de datos del VDP leido de la BIOS (0006h)
	inc c                     ; 732E  0C
	out (c),l                 ; 732F  ED 69
	set 6,h                   ; 7331  CB F4
	out (c),h                 ; 7333  ED 61
	dec c                     ; 7335  0D
	jp L_72A1                 ; 7336  C3 A1 72
	db 00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h	; 7339 ................
	db 00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h	; 7349 ................
	db 00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h	; 7359 ................
	db 00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h	; 7369 ................
D_7379:
	db 00h,00h	; 7379 ..
;------------------------------------------------------------------------------------------
; DIBUJA_DECORADO: pasa a la lista de volcado las 32 columnas visibles del mapa segun el desplazamiento (6798h).
DIBUJA_DECORADO:
	ld (PILA_GUARDADA),sp     ; 737B  ED 73 1D 73
	di                        ; 737F  F3
	ld hl,V_E334              ; 7380  21 34 E3
	ld a,(DESPLAZAMIENTO)     ; 7383  3A 98 67
	and 03h                   ; 7386  E6 03
	jr z,L_7393               ; 7388  28 09
L_738A:
	and a                     ; 738A  A7
	ld de,0004h               ; 738B  11 04 00
	sbc hl,de                 ; 738E  ED 52
	dec a                     ; 7390  3D
	jr nz,L_738A              ; 7391  20 F7
L_7393:
	ld sp,hl                  ; 7393  F9
	ld hl,(DESPLAZAMIENTO)    ; 7394  2A 98 67
	srl h                     ; 7397  CB 3C
	rr l                      ; 7399  CB 1D
	srl h                     ; 739B  CB 3C
	rr l                      ; 739D  CB 1D
	inc l                     ; 739F  2C
	ld a,h                    ; 73A0  7C
	add a,0D3h                ; 73A1  C6 D3
	ld h,a                    ; 73A3  67
	exx                       ; 73A4  D9
	ld hl,0000h               ; 73A5  21 00 00
	add hl,sp                 ; 73A8  39
	exx                       ; 73A9  D9
	ld c,07h                  ; 73AA  0E 07
L_73AC:
	ld b,0Ch                  ; 73AC  06 0C
L_73AE:
	ld a,(hl)                 ; 73AE  7E
	ld e,l                    ; 73AF  5D
	ld d,h                    ; 73B0  54
	exx                       ; 73B1  D9
	ld (D_7435),hl            ; 73B2  22 35 74
	ld hl,D_D550              ; 73B5  21 50 D5
	ld e,a                    ; 73B8  5F
	ld d,00h                  ; 73B9  16 00
	add hl,de                 ; 73BB  19
	ex af,af'                 ; 73BC  08
	ld a,(hl)                 ; 73BD  7E
	ex af,af'                 ; 73BE  08
	and 3Fh                   ; 73BF  E6 3F
	exx                       ; 73C1  D9
	ld l,a                    ; 73C2  6F
	ld h,00h                  ; 73C3  26 00
	add hl,hl                 ; 73C5  29
	add hl,hl                 ; 73C6  29
	add hl,hl                 ; 73C7  29
	add a,l                   ; 73C8  85
	ld l,a                    ; 73C9  6F
	jr nc,L_73CD              ; 73CA  30 01
	inc h                     ; 73CC  24
L_73CD:
	ld a,h                    ; 73CD  7C
	add a,0DFh                ; 73CE  C6 DF
	ld h,a                    ; 73D0  67
	inc hl                    ; 73D1  23
	inc hl                    ; 73D2  23
	ld (D_77B6),bc            ; 73D3  ED 43 B6 77
	ld c,03h                  ; 73D7  0E 03
L_73D9:
	ld b,03h                  ; 73D9  06 03
L_73DB:
	ld a,(hl)                 ; 73DB  7E
	exx                       ; 73DC  D9
	ld l,a                    ; 73DD  6F
	ld h,00h                  ; 73DE  26 00
	add hl,hl                 ; 73E0  29
	add hl,hl                 ; 73E1  29
	add hl,hl                 ; 73E2  29
	ld a,h                    ; 73E3  7C
	add a,0D7h                ; 73E4  C6 D7
	ld h,a                    ; 73E6  67
	push hl                   ; 73E7  E5
	dec sp                    ; 73E8  3B
	dec sp                    ; 73E9  3B
	ex (sp),hl                ; 73EA  E3
	res 2,l                   ; 73EB  CB 95
	ex af,af'                 ; 73ED  08
	cp l                      ; 73EE  BD
	ld l,a                    ; 73EF  6F
	jr nz,L_73F4              ; 73F0  20 02
	set 2,l                   ; 73F2  CB D5
L_73F4:
	ex af,af'                 ; 73F4  08
	ex (sp),hl                ; 73F5  E3
	ld hl,0008h               ; 73F6  21 08 00
	add hl,sp                 ; 73F9  39
	ld sp,hl                  ; 73FA  F9
	exx                       ; 73FB  D9
	inc hl                    ; 73FC  23
	djnz L_73DB               ; 73FD  10 DC
	exx                       ; 73FF  D9
	ld hl,0088h               ; 7400  21 88 00
	add hl,sp                 ; 7403  39
	ld sp,hl                  ; 7404  F9
	exx                       ; 7405  D9
	dec c                     ; 7406  0D
	jr nz,L_73D9              ; 7407  20 D0
	ld bc,(D_77B6)            ; 7409  ED 4B B6 77
	ld l,e                    ; 740D  6B
	ld h,d                    ; 740E  62
	inc l                     ; 740F  2C
	exx                       ; 7410  D9
	ld sp,(D_7435)            ; 7411  ED 7B 35 74
	ld hl,000Ch               ; 7415  21 0C 00
	add hl,sp                 ; 7418  39
	ld sp,hl                  ; 7419  F9
	exx                       ; 741A  D9
	djnz L_73AE               ; 741B  10 91
	exx                       ; 741D  D9
	ld sp,(D_7435)            ; 741E  ED 7B 35 74
	ld hl,0138h               ; 7422  21 38 01
	add hl,sp                 ; 7425  39
	ld sp,hl                  ; 7426  F9
	exx                       ; 7427  D9
	ld de,0034h               ; 7428  11 34 00
	add hl,de                 ; 742B  19
	dec c                     ; 742C  0D
	jp nz,L_73AC              ; 742D  C2 AC 73
	ld sp,(PILA_GUARDADA)     ; 7430  ED 7B 1D 73
	ret                       ; 7434  C9
D_7435:
	db 00h,00h	; 7435 ..
;------------------------------------------------------------------------------------------
; DIBUJA_FIGURA: dibuja la figura IX (Humphrey o enemigo) sobre las casillas del fondo con su mascara, si esta dentro de la ventana.
DIBUJA_FIGURA:
	call VISIBLE              ; 7437  CD BD 77
	ret nz                    ; 743A  C0
DIBUJA_FIGURA_YA:
	ld a,(ix+12)              ; 743B  DD 7E 0C
	and 7Fh                   ; 743E  E6 7F
	ld l,a                    ; 7440  6F
	ld h,00h                  ; 7441  26 00
	add hl,hl                 ; 7443  29
	add hl,hl                 ; 7444  29
	ld de,TABLA_FIGURAS       ; 7445  11 C8 78
	add hl,de                 ; 7448  19
	ld a,(hl)                 ; 7449  7E
	ld (ix+10),a              ; 744A  DD 77 0A
	inc hl                    ; 744D  23
	ld a,(hl)                 ; 744E  7E
	ld (ix+11),a              ; 744F  DD 77 0B
	inc hl                    ; 7452  23
	ld a,(hl)                 ; 7453  7E
	ld (ix+9),a               ; 7454  DD 77 09
	inc hl                    ; 7457  23
	ld a,(hl)                 ; 7458  7E
	ld (ix+8),a               ; 7459  DD 77 08
	ld a,(ix+12)              ; 745C  DD 7E 0C
	and 7Fh                   ; 745F  E6 7F
	jr nz,L_746C              ; 7461  20 09
	ld a,(D_657A)             ; 7463  3A 7A 65
	and a                     ; 7466  A7
	jr nz,L_746C              ; 7467  20 03
	call L_7826               ; 7469  CD 26 78
L_746C:
	ld hl,(D_7379)            ; 746C  2A 79 73
	ld (ix+6),l               ; 746F  DD 75 06
	ld (ix+7),h               ; 7472  DD 74 07
	ld (PILA_GUARDADA),sp     ; 7475  ED 73 1D 73
	di                        ; 7479  F3
	ld a,(ix+3)               ; 747A  DD 7E 03
	and 0F8h                  ; 747D  E6 F8
	rra                       ; 747F  1F
	rra                       ; 7480  1F
	rra                       ; 7481  1F
	ld hl,V_E292              ; 7482  21 92 E2
	ld de,0094h               ; 7485  11 94 00
	jr z,L_748E               ; 7488  28 04
L_748A:
	add hl,de                 ; 748A  19
	dec a                     ; 748B  3D
	jr nz,L_748A              ; 748C  20 FC
L_748E:
	ld a,(ix+3)               ; 748E  DD 7E 03
	and 06h                   ; 7491  E6 06
	ld (D_77BA),a             ; 7493  32 BA 77
	ld a,(ix+4)               ; 7496  DD 7E 04
	and 0F8h                  ; 7499  E6 F8
	ld e,a                    ; 749B  5F
	ld d,(ix+5)               ; 749C  DD 56 05
	srl d                     ; 749F  CB 3A
	rr e                      ; 74A1  CB 1B
	add hl,de                 ; 74A3  19
	ld a,(DESPLAZAMIENTO)     ; 74A4  3A 98 67
	and 03h                   ; 74A7  E6 03
	jr z,L_74B4               ; 74A9  28 09
L_74AB:
	and a                     ; 74AB  A7
	ld de,0004h               ; 74AC  11 04 00
	sbc hl,de                 ; 74AF  ED 52
	dec a                     ; 74B1  3D
	jr nz,L_74AB              ; 74B2  20 F7
L_74B4:
	ld sp,hl                  ; 74B4  F9
	ld a,(D_77BA)             ; 74B5  3A BA 77
	add a,(ix+9)              ; 74B8  DD 86 09
	ld (D_74FC),a             ; 74BB  32 FC 74
	add a,07h                 ; 74BE  C6 07
	and 0F8h                  ; 74C0  E6 F8
	ld (D_74FA),a             ; 74C2  32 FA 74
	rra                       ; 74C5  1F
	rra                       ; 74C6  1F
	rra                       ; 74C7  1F
	dec a                     ; 74C8  3D
	ld de,L_75E5              ; 74C9  11 E5 75
	jr z,L_74D9               ; 74CC  28 0B
L_74CE:
	ld bc,0054h               ; 74CE  01 54 00
	ld hl,L_7591              ; 74D1  21 91 75
	ldir                      ; 74D4  ED B0
	dec a                     ; 74D6  3D
	jr nz,L_74CE              ; 74D7  20 F5
L_74D9:
	ex de,hl                  ; 74D9  EB
	ld (D_7500),hl            ; 74DA  22 00 75
	ld a,0C3h                 ; 74DD  3E C3
	ld (hl),a                 ; 74DF  77
	ld de,L_778C              ; 74E0  11 8C 77
	inc hl                    ; 74E3  23
	ld (hl),e                 ; 74E4  73
	inc hl                    ; 74E5  23
	ld (hl),d                 ; 74E6  72
	ld a,(D_77BA)             ; 74E7  3A BA 77
	and a                     ; 74EA  A7
	jr z,L_74F9               ; 74EB  28 0C
	ld hl,L_759F              ; 74ED  21 9F 75
	ld de,0007h               ; 74F0  11 07 00
L_74F3:
	ld (hl),00h               ; 74F3  36 00
	add hl,de                 ; 74F5  19
	dec a                     ; 74F6  3D
	jr nz,L_74F3              ; 74F7  20 FA
L_74F9:
	ld a,00h                  ; 74F9  3E 00
	sub 00h                   ; 74FB  D6 00
	jr z,L_7516               ; 74FD  28 17
	ld hl,0000h               ; 74FF  21 00 00
	ld de,0015h               ; 7502  11 15 00
	and a                     ; 7505  A7
	sbc hl,de                 ; 7506  ED 52
	ld de,0008h               ; 7508  11 08 00
L_750B:
	ld (hl),18h               ; 750B  36 18
	inc hl                    ; 750D  23
	ld (hl),01h               ; 750E  36 01
	and a                     ; 7510  A7
	sbc hl,de                 ; 7511  ED 52
	dec a                     ; 7513  3D
	jr nz,L_750B              ; 7514  20 F5
L_7516:
	ld b,(ix+8)               ; 7516  DD 46 08
	ld a,(ix+4)               ; 7519  DD 7E 04
	and 06h                   ; 751C  E6 06
	jr z,L_7521               ; 751E  28 01
	inc b                     ; 7520  04
L_7521:
	ld a,b                    ; 7521  78
	ld (D_77BB),a             ; 7522  32 BB 77
	exx                       ; 7525  D9
	ld a,(D_77BB)             ; 7526  3A BB 77
	ld b,a                    ; 7529  47
	ld a,(D_74FA)             ; 752A  3A FA 74
	ld e,a                    ; 752D  5F
	ld d,00h                  ; 752E  16 00
	ld hl,0000h               ; 7530  21 00 00
L_7533:
	add hl,de                 ; 7533  19
	djnz L_7533               ; 7534  10 FD
	ld de,(D_7379)            ; 7536  ED 5B 79 73
	add hl,de                 ; 753A  19
	ld (D_7379),hl            ; 753B  22 79 73
	ld de,D_84DC              ; 753E  11 DC 84
	and a                     ; 7541  A7
	sbc hl,de                 ; 7542  ED 52
	jp nc,L_77AF              ; 7544  D2 AF 77
	ld l,(ix+10)              ; 7547  DD 6E 0A
	ld h,(ix+11)              ; 754A  DD 66 0B
	ld e,(ix+9)               ; 754D  DD 5E 09
	ld b,(ix+8)               ; 7550  DD 46 08
	xor a                     ; 7553  AF
	inc b                     ; 7554  04
L_7555:
	add a,e                   ; 7555  83
	djnz L_7555               ; 7556  10 FD
	ld e,a                    ; 7558  5F
	ld d,00h                  ; 7559  16 00
	ld a,(ix+4)               ; 755B  DD 7E 04
	and 06h                   ; 755E  E6 06
	rra                       ; 7560  1F
	jr z,L_757F               ; 7561  28 1C
	ld b,a                    ; 7563  47
	bit 7,(ix+12)             ; 7564  DD CB 0C 7E
	jr z,L_7573               ; 7568  28 09
	ld a,(D_7978)             ; 756A  3A 78 79
	xor 03h                   ; 756D  EE 03
	ld (D_7978),a             ; 756F  32 78 79
	ld b,a                    ; 7572  47
L_7573:
	add hl,de                 ; 7573  19
	add hl,de                 ; 7574  19
	djnz L_7573               ; 7575  10 FC
	ld e,(ix+9)               ; 7577  DD 5E 09
	and a                     ; 757A  A7
	sbc hl,de                 ; 757B  ED 52
	sbc hl,de                 ; 757D  ED 52
L_757F:
	exx                       ; 757F  D9
	ld e,(ix+6)               ; 7580  DD 5E 06
	ld d,(ix+7)               ; 7583  DD 56 07
L_7586:
	ld (D_77B8),sp            ; 7586  ED 73 B8 77
	ld (D_77B6),bc            ; 758A  ED 43 B6 77
	ld bc,00FFh               ; 758E  01 FF 00
L_7591:
	pop hl                    ; 7591  E1
	bit 7,l                   ; 7592  CB 7D
	jr L_7596                 ; 7594  18 00
L_7596:
	push de                   ; 7596  D5
	ld (D_7435),sp            ; 7597  ED 73 35 74
	exx                       ; 759B  D9
	ld sp,hl                  ; 759C  F9
	exx                       ; 759D  D9
	ld a,(hl)                 ; 759E  7E
L_759F:
	pop bc                    ; 759F  C1
	and c                     ; 75A0  A1
L_75A1:
	or b                      ; 75A1  B0
	ld (de),a                 ; 75A2  12
	inc l                     ; 75A3  2C
	inc e                     ; 75A4  1C
	ld a,(hl)                 ; 75A5  7E
	pop bc                    ; 75A6  C1
	and c                     ; 75A7  A1
	or b                      ; 75A8  B0
	ld (de),a                 ; 75A9  12
	inc l                     ; 75AA  2C
	inc e                     ; 75AB  1C
	ld a,(hl)                 ; 75AC  7E
	pop bc                    ; 75AD  C1
	and c                     ; 75AE  A1
	or b                      ; 75AF  B0
	ld (de),a                 ; 75B0  12
	inc l                     ; 75B1  2C
	inc e                     ; 75B2  1C
	ld a,(hl)                 ; 75B3  7E
	pop bc                    ; 75B4  C1
	and c                     ; 75B5  A1
	or b                      ; 75B6  B0
	ld (de),a                 ; 75B7  12
	inc l                     ; 75B8  2C
	inc e                     ; 75B9  1C
	ld a,(hl)                 ; 75BA  7E
	pop bc                    ; 75BB  C1
	and c                     ; 75BC  A1
	or b                      ; 75BD  B0
	ld (de),a                 ; 75BE  12
	inc l                     ; 75BF  2C
	inc e                     ; 75C0  1C
	ld a,(hl)                 ; 75C1  7E
	pop bc                    ; 75C2  C1
	and c                     ; 75C3  A1
	or b                      ; 75C4  B0
	ld (de),a                 ; 75C5  12
	inc l                     ; 75C6  2C
	inc e                     ; 75C7  1C
	ld a,(hl)                 ; 75C8  7E
	pop bc                    ; 75C9  C1
	and c                     ; 75CA  A1
	or b                      ; 75CB  B0
	ld (de),a                 ; 75CC  12
	inc l                     ; 75CD  2C
	inc e                     ; 75CE  1C
	ld a,(hl)                 ; 75CF  7E
	pop bc                    ; 75D0  C1
	and c                     ; 75D1  A1
	or b                      ; 75D2  B0
	ld (de),a                 ; 75D3  12
	inc l                     ; 75D4  2C
	inc de                    ; 75D5  13
	exx                       ; 75D6  D9
	ld hl,0000h               ; 75D7  21 00 00
	add hl,sp                 ; 75DA  39
	exx                       ; 75DB  D9
	ld sp,(D_7435)            ; 75DC  ED 7B 35 74
	ld hl,0094h               ; 75E0  21 94 00
	add hl,sp                 ; 75E3  39
	ld sp,hl                  ; 75E4  F9
L_75E5:
	nop                       ; 75E5  00
	nop                       ; 75E6  00
	nop                       ; 75E7  00
	nop                       ; 75E8  00
	nop                       ; 75E9  00
	nop                       ; 75EA  00
	nop                       ; 75EB  00
	nop                       ; 75EC  00
	nop                       ; 75ED  00
	nop                       ; 75EE  00
	nop                       ; 75EF  00
	nop                       ; 75F0  00
	nop                       ; 75F1  00
	nop                       ; 75F2  00
	nop                       ; 75F3  00
	nop                       ; 75F4  00
	nop                       ; 75F5  00
	nop                       ; 75F6  00
	nop                       ; 75F7  00
	nop                       ; 75F8  00
	nop                       ; 75F9  00
	nop                       ; 75FA  00
	nop                       ; 75FB  00
	nop                       ; 75FC  00
	nop                       ; 75FD  00
	nop                       ; 75FE  00
	nop                       ; 75FF  00
	nop                       ; 7600  00
	nop                       ; 7601  00
	nop                       ; 7602  00
	nop                       ; 7603  00
	nop                       ; 7604  00
	nop                       ; 7605  00
	nop                       ; 7606  00
	nop                       ; 7607  00
	nop                       ; 7608  00
	nop                       ; 7609  00
	nop                       ; 760A  00
	nop                       ; 760B  00
	nop                       ; 760C  00
	nop                       ; 760D  00
	nop                       ; 760E  00
	nop                       ; 760F  00
	nop                       ; 7610  00
	nop                       ; 7611  00
	nop                       ; 7612  00
	nop                       ; 7613  00
	nop                       ; 7614  00
	nop                       ; 7615  00
	nop                       ; 7616  00
	nop                       ; 7617  00
	nop                       ; 7618  00
	nop                       ; 7619  00
	nop                       ; 761A  00
	nop                       ; 761B  00
	nop                       ; 761C  00
	nop                       ; 761D  00
	nop                       ; 761E  00
	nop                       ; 761F  00
	nop                       ; 7620  00
	nop                       ; 7621  00
	nop                       ; 7622  00
	nop                       ; 7623  00
	nop                       ; 7624  00
	nop                       ; 7625  00
	nop                       ; 7626  00
	nop                       ; 7627  00
	nop                       ; 7628  00
	nop                       ; 7629  00
	nop                       ; 762A  00
	nop                       ; 762B  00
	nop                       ; 762C  00
	nop                       ; 762D  00
	nop                       ; 762E  00
	nop                       ; 762F  00
	nop                       ; 7630  00
	nop                       ; 7631  00
	nop                       ; 7632  00
	nop                       ; 7633  00
	nop                       ; 7634  00
	nop                       ; 7635  00
	nop                       ; 7636  00
	nop                       ; 7637  00
	nop                       ; 7638  00
	nop                       ; 7639  00
	nop                       ; 763A  00
	nop                       ; 763B  00
	nop                       ; 763C  00
	nop                       ; 763D  00
	nop                       ; 763E  00
	nop                       ; 763F  00
	nop                       ; 7640  00
	nop                       ; 7641  00
	nop                       ; 7642  00
	nop                       ; 7643  00
	nop                       ; 7644  00
	nop                       ; 7645  00
	nop                       ; 7646  00
	nop                       ; 7647  00
	nop                       ; 7648  00
	nop                       ; 7649  00
	nop                       ; 764A  00
	nop                       ; 764B  00
	nop                       ; 764C  00
	nop                       ; 764D  00
	nop                       ; 764E  00
	nop                       ; 764F  00
	nop                       ; 7650  00
	nop                       ; 7651  00
	nop                       ; 7652  00
	nop                       ; 7653  00
	nop                       ; 7654  00
	nop                       ; 7655  00
	nop                       ; 7656  00
	nop                       ; 7657  00
	nop                       ; 7658  00
	nop                       ; 7659  00
	nop                       ; 765A  00
	nop                       ; 765B  00
	nop                       ; 765C  00
	nop                       ; 765D  00
	nop                       ; 765E  00
	nop                       ; 765F  00
	nop                       ; 7660  00
	nop                       ; 7661  00
	nop                       ; 7662  00
	nop                       ; 7663  00
	nop                       ; 7664  00
	nop                       ; 7665  00
	nop                       ; 7666  00
	nop                       ; 7667  00
	nop                       ; 7668  00
	nop                       ; 7669  00
	nop                       ; 766A  00
	nop                       ; 766B  00
	nop                       ; 766C  00
	nop                       ; 766D  00
	nop                       ; 766E  00
	nop                       ; 766F  00
	nop                       ; 7670  00
	nop                       ; 7671  00
	nop                       ; 7672  00
	nop                       ; 7673  00
	nop                       ; 7674  00
	nop                       ; 7675  00
	nop                       ; 7676  00
	nop                       ; 7677  00
	nop                       ; 7678  00
	nop                       ; 7679  00
	nop                       ; 767A  00
	nop                       ; 767B  00
	nop                       ; 767C  00
	nop                       ; 767D  00
	nop                       ; 767E  00
	nop                       ; 767F  00
	nop                       ; 7680  00
	nop                       ; 7681  00
	nop                       ; 7682  00
	nop                       ; 7683  00
	nop                       ; 7684  00
	nop                       ; 7685  00
	nop                       ; 7686  00
	nop                       ; 7687  00
	nop                       ; 7688  00
	nop                       ; 7689  00
	nop                       ; 768A  00
	nop                       ; 768B  00
	nop                       ; 768C  00
	nop                       ; 768D  00
	nop                       ; 768E  00
	nop                       ; 768F  00
	nop                       ; 7690  00
	nop                       ; 7691  00
	nop                       ; 7692  00
	nop                       ; 7693  00
	nop                       ; 7694  00
	nop                       ; 7695  00
	nop                       ; 7696  00
	nop                       ; 7697  00
	nop                       ; 7698  00
	nop                       ; 7699  00
	nop                       ; 769A  00
	nop                       ; 769B  00
	nop                       ; 769C  00
	nop                       ; 769D  00
	nop                       ; 769E  00
	nop                       ; 769F  00
	nop                       ; 76A0  00
	nop                       ; 76A1  00
	nop                       ; 76A2  00
	nop                       ; 76A3  00
	nop                       ; 76A4  00
	nop                       ; 76A5  00
	nop                       ; 76A6  00
	nop                       ; 76A7  00
	nop                       ; 76A8  00
	nop                       ; 76A9  00
	nop                       ; 76AA  00
	nop                       ; 76AB  00
	nop                       ; 76AC  00
	nop                       ; 76AD  00
	nop                       ; 76AE  00
	nop                       ; 76AF  00
	nop                       ; 76B0  00
	nop                       ; 76B1  00
	nop                       ; 76B2  00
	nop                       ; 76B3  00
	nop                       ; 76B4  00
	nop                       ; 76B5  00
	nop                       ; 76B6  00
	nop                       ; 76B7  00
	nop                       ; 76B8  00
	nop                       ; 76B9  00
	nop                       ; 76BA  00
	nop                       ; 76BB  00
	nop                       ; 76BC  00
	nop                       ; 76BD  00
	nop                       ; 76BE  00
	nop                       ; 76BF  00
	nop                       ; 76C0  00
	nop                       ; 76C1  00
	nop                       ; 76C2  00
	nop                       ; 76C3  00
	nop                       ; 76C4  00
	nop                       ; 76C5  00
	nop                       ; 76C6  00
	nop                       ; 76C7  00
	nop                       ; 76C8  00
	nop                       ; 76C9  00
	nop                       ; 76CA  00
	nop                       ; 76CB  00
	nop                       ; 76CC  00
	nop                       ; 76CD  00
	nop                       ; 76CE  00
	nop                       ; 76CF  00
	nop                       ; 76D0  00
	nop                       ; 76D1  00
	nop                       ; 76D2  00
	nop                       ; 76D3  00
	nop                       ; 76D4  00
	nop                       ; 76D5  00
	nop                       ; 76D6  00
	nop                       ; 76D7  00
	nop                       ; 76D8  00
	nop                       ; 76D9  00
	nop                       ; 76DA  00
	nop                       ; 76DB  00
	nop                       ; 76DC  00
	nop                       ; 76DD  00
	nop                       ; 76DE  00
	nop                       ; 76DF  00
	nop                       ; 76E0  00
	nop                       ; 76E1  00
	nop                       ; 76E2  00
	nop                       ; 76E3  00
	nop                       ; 76E4  00
	nop                       ; 76E5  00
	nop                       ; 76E6  00
	nop                       ; 76E7  00
	nop                       ; 76E8  00
	nop                       ; 76E9  00
	nop                       ; 76EA  00
	nop                       ; 76EB  00
	nop                       ; 76EC  00
	nop                       ; 76ED  00
	nop                       ; 76EE  00
	nop                       ; 76EF  00
	nop                       ; 76F0  00
	nop                       ; 76F1  00
	nop                       ; 76F2  00
	nop                       ; 76F3  00
	nop                       ; 76F4  00
	nop                       ; 76F5  00
	nop                       ; 76F6  00
	nop                       ; 76F7  00
	nop                       ; 76F8  00
	nop                       ; 76F9  00
	nop                       ; 76FA  00
	nop                       ; 76FB  00
	nop                       ; 76FC  00
	nop                       ; 76FD  00
	nop                       ; 76FE  00
	nop                       ; 76FF  00
	nop                       ; 7700  00
	nop                       ; 7701  00
	nop                       ; 7702  00
	nop                       ; 7703  00
	nop                       ; 7704  00
	nop                       ; 7705  00
	nop                       ; 7706  00
	nop                       ; 7707  00
	nop                       ; 7708  00
	nop                       ; 7709  00
	nop                       ; 770A  00
	nop                       ; 770B  00
	nop                       ; 770C  00
	nop                       ; 770D  00
	nop                       ; 770E  00
	nop                       ; 770F  00
	nop                       ; 7710  00
	nop                       ; 7711  00
	nop                       ; 7712  00
	nop                       ; 7713  00
	nop                       ; 7714  00
	nop                       ; 7715  00
	nop                       ; 7716  00
	nop                       ; 7717  00
	nop                       ; 7718  00
	nop                       ; 7719  00
	nop                       ; 771A  00
	nop                       ; 771B  00
	nop                       ; 771C  00
	nop                       ; 771D  00
	nop                       ; 771E  00
	nop                       ; 771F  00
	nop                       ; 7720  00
	nop                       ; 7721  00
	nop                       ; 7722  00
	nop                       ; 7723  00
	nop                       ; 7724  00
	nop                       ; 7725  00
	nop                       ; 7726  00
	nop                       ; 7727  00
	nop                       ; 7728  00
	nop                       ; 7729  00
	nop                       ; 772A  00
	nop                       ; 772B  00
	nop                       ; 772C  00
	nop                       ; 772D  00
	nop                       ; 772E  00
	nop                       ; 772F  00
	nop                       ; 7730  00
	nop                       ; 7731  00
	nop                       ; 7732  00
	nop                       ; 7733  00
	nop                       ; 7734  00
	nop                       ; 7735  00
	nop                       ; 7736  00
	nop                       ; 7737  00
	nop                       ; 7738  00
	nop                       ; 7739  00
	nop                       ; 773A  00
	nop                       ; 773B  00
	nop                       ; 773C  00
	nop                       ; 773D  00
	nop                       ; 773E  00
	nop                       ; 773F  00
	nop                       ; 7740  00
	nop                       ; 7741  00
	nop                       ; 7742  00
	nop                       ; 7743  00
	nop                       ; 7744  00
	nop                       ; 7745  00
	nop                       ; 7746  00
	nop                       ; 7747  00
	nop                       ; 7748  00
	nop                       ; 7749  00
	nop                       ; 774A  00
	nop                       ; 774B  00
	nop                       ; 774C  00
	nop                       ; 774D  00
	nop                       ; 774E  00
	nop                       ; 774F  00
	nop                       ; 7750  00
	nop                       ; 7751  00
	nop                       ; 7752  00
	nop                       ; 7753  00
	nop                       ; 7754  00
	nop                       ; 7755  00
	nop                       ; 7756  00
	nop                       ; 7757  00
	nop                       ; 7758  00
	nop                       ; 7759  00
	nop                       ; 775A  00
	nop                       ; 775B  00
	nop                       ; 775C  00
	nop                       ; 775D  00
	nop                       ; 775E  00
	nop                       ; 775F  00
	nop                       ; 7760  00
	nop                       ; 7761  00
	nop                       ; 7762  00
	nop                       ; 7763  00
	nop                       ; 7764  00
	nop                       ; 7765  00
	nop                       ; 7766  00
	nop                       ; 7767  00
	nop                       ; 7768  00
	nop                       ; 7769  00
	nop                       ; 776A  00
	nop                       ; 776B  00
	nop                       ; 776C  00
	nop                       ; 776D  00
	nop                       ; 776E  00
	nop                       ; 776F  00
	nop                       ; 7770  00
	nop                       ; 7771  00
	nop                       ; 7772  00
	nop                       ; 7773  00
	nop                       ; 7774  00
	nop                       ; 7775  00
	nop                       ; 7776  00
	nop                       ; 7777  00
	nop                       ; 7778  00
	nop                       ; 7779  00
	nop                       ; 777A  00
	nop                       ; 777B  00
	nop                       ; 777C  00
	nop                       ; 777D  00
	nop                       ; 777E  00
	nop                       ; 777F  00
	nop                       ; 7780  00
	nop                       ; 7781  00
	nop                       ; 7782  00
	nop                       ; 7783  00
	nop                       ; 7784  00
	nop                       ; 7785  00
	nop                       ; 7786  00
	nop                       ; 7787  00
	nop                       ; 7788  00
	jp L_778C                 ; 7789  C3 8C 77
L_778C:
	ld hl,(D_77B8)            ; 778C  2A B8 77
	ld bc,0004h               ; 778F  01 04 00
	add hl,bc                 ; 7792  09
	ld sp,hl                  ; 7793  F9
	ld bc,(D_77B6)            ; 7794  ED 4B B6 77
	dec b                     ; 7798  05
	jp nz,L_7586              ; 7799  C2 86 75
	ld hl,L_759F              ; 779C  21 9F 75
	ld de,0005h               ; 779F  11 05 00
	ld b,08h                  ; 77A2  06 08
L_77A4:
	ld (hl),0C1h              ; 77A4  36 C1
	inc hl                    ; 77A6  23
	ld (hl),0A1h              ; 77A7  36 A1
	inc hl                    ; 77A9  23
	ld (hl),0B0h              ; 77AA  36 B0
	add hl,de                 ; 77AC  19
	djnz L_77A4               ; 77AD  10 F5
L_77AF:
	ld sp,(PILA_GUARDADA)     ; 77AF  ED 7B 1D 73
	ret                       ; 77B3  C9
	db 00h,00h	; 77B4 ..
D_77B6:
	db 00h,00h	; 77B6 ..
D_77B8:
	db 00h,00h	; 77B8 ..
D_77BA:
	db 00h	; 77BA .
D_77BB:
	db 00h	; 77BB .
D_77BC:
	db 00h	; 77BC .
VISIBLE:
	call CALCULA_VISIBLE      ; 77BD  CD C5 77
	ld a,(D_77BC)             ; 77C0  3A BC 77
	and a                     ; 77C3  A7
	ret                       ; 77C4  C9
CALCULA_VISIBLE:
	ld a,01h                  ; 77C5  3E 01
	ld (D_77BC),a             ; 77C7  32 BC 77
	ld hl,(DESPLAZAMIENTO)    ; 77CA  2A 98 67
	ld a,l                    ; 77CD  7D
	and 0FCh                  ; 77CE  E6 FC
	ld l,a                    ; 77D0  6F
	add hl,hl                 ; 77D1  29
	add hl,hl                 ; 77D2  29
	add hl,hl                 ; 77D3  29
	ld e,(ix+0)               ; 77D4  DD 5E 00
	ld d,(ix+1)               ; 77D7  DD 56 01
	ex de,hl                  ; 77DA  EB
	and a                     ; 77DB  A7
	sbc hl,de                 ; 77DC  ED 52
	ret c                     ; 77DE  D8
	ld de,0188h               ; 77DF  11 88 01
	and a                     ; 77E2  A7
	sbc hl,de                 ; 77E3  ED 52
	ret nc                    ; 77E5  D0
	add hl,de                 ; 77E6  19
	call L_780B               ; 77E7  CD 0B 78
	ld (ix+4),l               ; 77EA  DD 75 04
	ld (ix+5),h               ; 77ED  DD 74 05
	ld l,(ix+2)               ; 77F0  DD 6E 02
	ld h,00h                  ; 77F3  26 00
	ld a,l                    ; 77F5  7D
	cp 0F0h                   ; 77F6  FE F0
	jr c,L_77FE               ; 77F8  38 04
	add a,10h                 ; 77FA  C6 10
	jr L_7803                 ; 77FC  18 05
L_77FE:
	call L_780B               ; 77FE  CD 0B 78
	add a,08h                 ; 7801  C6 08
L_7803:
	ld (ix+3),a               ; 7803  DD 77 03
	xor a                     ; 7806  AF
	ld (D_77BC),a             ; 7807  32 BC 77
	ret                       ; 780A  C9
L_780B:
	ld a,l                    ; 780B  7D
	and 1Fh                   ; 780C  E6 1F
	ld b,a                    ; 780E  47
	ld a,l                    ; 780F  7D
	and 0E0h                  ; 7810  E6 E0
	ld l,a                    ; 7812  6F
	srl h                     ; 7813  CB 3C
	rr l                      ; 7815  CB 1D
	srl l                     ; 7817  CB 3D
	ld de,0000h               ; 7819  11 00 00
	ex de,hl                  ; 781C  EB
	add hl,de                 ; 781D  19
	add hl,de                 ; 781E  19
	add hl,de                 ; 781F  19
	ld e,b                    ; 7820  58
	ld d,00h                  ; 7821  16 00
	add hl,de                 ; 7823  19
	ld a,l                    ; 7824  7D
	ret                       ; 7825  C9
L_7826:
	ld a,(D_6579)             ; 7826  3A 79 65
	inc a                     ; 7829  3C
	and 01h                   ; 782A  E6 01
	ld (D_6579),a             ; 782C  32 79 65
	ld a,01h                  ; 782F  3E 01
VOLTEA_FIGURA:
	ld (D_78B0),a             ; 7831  32 B0 78
	ld l,(ix+10)              ; 7834  DD 6E 0A
	ld h,(ix+11)              ; 7837  DD 66 0B
	ld b,02h                  ; 783A  06 02
L_783C:
	push bc                   ; 783C  C5
	ld c,(ix+9)               ; 783D  DD 4E 09
	push hl                   ; 7840  E5
	sla c                     ; 7841  CB 21
	ld b,00h                  ; 7843  06 00
	ld (D_78B2),bc            ; 7845  ED 43 B2 78
	ld a,(ix+8)               ; 7849  DD 7E 08
	push hl                   ; 784C  E5
L_784D:
	dec a                     ; 784D  3D
	jr z,L_7853               ; 784E  28 03
	add hl,bc                 ; 7850  09
	jr L_784D                 ; 7851  18 FA
L_7853:
	ex de,hl                  ; 7853  EB
	pop hl                    ; 7854  E1
	ld a,(ix+8)               ; 7855  DD 7E 08
	srl a                     ; 7858  CB 3F
	adc a,00h                 ; 785A  CE 00
	ld b,a                    ; 785C  47
L_785D:
	ld c,(ix+9)               ; 785D  DD 4E 09
	sla c                     ; 7860  CB 21
L_7862:
	push bc                   ; 7862  C5
	ld a,(de)                 ; 7863  1A
	call ESPEJO_BYTE          ; 7864  CD A9 78
	ld c,a                    ; 7867  4F
	ld a,(hl)                 ; 7868  7E
	ld (hl),c                 ; 7869  71
	call ESPEJO_BYTE          ; 786A  CD A9 78
	ld (de),a                 ; 786D  12
	inc hl                    ; 786E  23
	inc de                    ; 786F  13
	pop bc                    ; 7870  C1
	dec c                     ; 7871  0D
	jr nz,L_7862              ; 7872  20 EE
	ex de,hl                  ; 7874  EB
	push bc                   ; 7875  C5
	ld bc,(D_78B2)            ; 7876  ED 4B B2 78
	and a                     ; 787A  A7
	sbc hl,bc                 ; 787B  ED 42
	and a                     ; 787D  A7
	sbc hl,bc                 ; 787E  ED 42
	pop bc                    ; 7880  C1
	ex de,hl                  ; 7881  EB
	djnz L_785D               ; 7882  10 D9
	pop hl                    ; 7884  E1
	ld b,(ix+9)               ; 7885  DD 46 09
	xor a                     ; 7888  AF
L_7889:
	add a,(ix+8)              ; 7889  DD 86 08
	djnz L_7889               ; 788C  10 FB
	add a,a                   ; 788E  87
	ld e,a                    ; 788F  5F
	ld d,00h                  ; 7890  16 00
	add hl,de                 ; 7892  19
	pop bc                    ; 7893  C1
	ld a,(D_78B0)             ; 7894  3A B0 78
	and a                     ; 7897  A7
	jr z,L_78A2               ; 7898  28 08
	xor a                     ; 789A  AF
	ld (D_78B0),a             ; 789B  32 B0 78
	ld (ix+8),08h             ; 789E  DD 36 08 08
L_78A2:
	djnz L_783C               ; 78A2  10 98
	ld (ix+8),03h             ; 78A4  DD 36 08 03
	ret                       ; 78A8  C9
ESPEJO_BYTE:
	push hl                   ; 78A9  E5
	ld l,a                    ; 78AA  6F
	ld h,7Fh                  ; 78AB  26 7F
	ld a,(hl)                 ; 78AD  7E
	pop hl                    ; 78AE  E1
	ret                       ; 78AF  C9
D_78B0:
	db 00h,00h	; 78B0 ..
D_78B2:
	db 00h,00h	; 78B2 ..
;------------------------------------------------------------------------------------------
; TABLA_ESPEJO: 7F00h-7FFFh = cada byte con los bits al reves (para voltear graficos).
TABLA_ESPEJO:
	ld hl,D_7F00              ; 78B4  21 00 7F
	ld b,00h                  ; 78B7  06 00
L_78B9:
	xor a                     ; 78B9  AF
	sub b                     ; 78BA  90
	ld c,08h                  ; 78BB  0E 08
L_78BD:
	srl a                     ; 78BD  CB 3F
	rl (hl)                   ; 78BF  CB 16
	dec c                     ; 78C1  0D
	jr nz,L_78BD              ; 78C2  20 F9
	inc hl                    ; 78C4  23
	djnz L_78B9               ; 78C5  10 F2
	ret                       ; 78C7  C9
TABLA_FIGURAS:
	db 3Ch,0B4h,18h,03h,6Ch,0B7h,18h,03h,0DCh,0B6h,18h,03h,0FCh,0B7h,18h,03h	; 78C8 <...l...........
	db 1Ch,0B9h,18h,03h,8Ch,0B8h,18h,03h,0ACh,0B9h,18h,03h,3Ch,0BAh,20h,04h	; 78D8 ............<. .
	db 3Ch,0BBh,28h,05h,0CCh,0BCh,28h,05h,4Ch,0B6h,18h,03h,4Dh,0B6h,18h,03h	; 78E8 <.(...(.L...M...
	db 2Ch,0C1h,18h,03h,9Ch,0C0h,18h,03h,0Ch,0C0h,18h,03h,5Ch,0BEh,18h,03h	; 78F8 ,...........\...
D_7908:
	db 0ECh,0BEh,18h,03h,7Ch,0BFh,18h,03h,0FCh,0C3h,18h,03h,4Ch,0C5h,18h,03h	; 7908 ....|.......L...
	db 9Ch,0C6h,18h,03h,0ECh,0C7h,18h,03h,9Ch,0C6h,18h,03h,0ECh,0C7h,18h,03h	; 7918 ................
	db 0E0h,0A4h,18h,03h,40h,0A6h,18h,03h,3Ch,0C9h,18h,03h,8Ch,0CAh,18h,03h	; 7928 ....@...<.......
	db 60h,0AAh,18h,03h,0C0h,0ABh,18h,03h,0DCh,0CBh,18h,03h,2Ch,0CDh,18h,03h	; 7938 `...........,...
	db 00h,00h,18h,03h,00h,00h,18h,03h,9Ch,0A5h,18h,03h,2Ch,0A6h,18h,03h	; 7948 ............,...
	db 0BCh,0C1h,18h,03h,4Ch,0C2h,18h,03h,0DCh,0C2h,18h,03h,0DDh,0C2h,18h,03h	; 7958 ....L...........
	db 6Ch,0C3h,18h,03h,6Dh,0C3h,18h,03h	; 7968 l...m...
D_7970:
	db 00h,00h,00h,00h,00h,00h,00h,00h	; 7970 ........
D_7978:
	db 01h	; 7978 .
L_7979:
	call VISIBLE              ; 7979  CD BD 77
	ret nz                    ; 797C  C0
	ld hl,L_75A1              ; 797D  21 A1 75
	ld de,0007h               ; 7980  11 07 00
	ld b,08h                  ; 7983  06 08
L_7985:
	ld (hl),00h               ; 7985  36 00
	add hl,de                 ; 7987  19
	djnz L_7985               ; 7988  10 FB
	jp DIBUJA_FIGURA_YA       ; 798A  C3 3B 74
;------------------------------------------------------------------------------------------
; ARRANQUE: pila en 8852h, fase 0, musica de titulo y pregunta COLOR o B/N (tecla B = blanco y negro).
ARRANQUE:
	di                        ; 798D  F3	; el juego no vuelve a activar las interrupciones (solo lo hacen de paso WRTPSG y GICINI de la BIOS)
	ld sp,PILA                ; 798E  31 52 88
	xor a                     ; 7991  AF
	ld (FASE),a               ; 7992  32 9F 7D
	inc a                     ; 7995  3C
	ld (D_6579),a             ; 7996  32 79 65
	call L_7C8A               ; 7999  CD 8A 7C
	call ESPERA               ; 799C  CD 23 55
	call BORRA_PANTALLA       ; 799F  CD 98 4D
	ld b,10h                  ; 79A2  06 10
	call TEXTO                ; 79A4  CD AA 54
	db 16h,0Bh,05h,10h,07h,43h,4Fh,4Ch,4Fh,52h,5Ch,4Fh,5Ch,42h,5Dh,4Eh	; 79A7 cadena: {pos 11,5}{color 7}COLOR O B/N
	call ESPERA_TECLA         ; 79B7  CD B1 4C	; espera una tecla y devuelve fila (C) y mascara (A)
	cp 80h                    ; 79BA  FE 80	; 80h en la fila 2 es la tecla B
	jr nz,L_79C8              ; 79BC  20 0A
	ld a,c                    ; 79BE  79
	cp 02h                    ; 79BF  FE 02
	jr nz,L_79C8              ; 79C1  20 05
	ld a,01h                  ; 79C3  3E 01
	ld (MODO_BN),a            ; 79C5  32 4F 7E	; MODO_BN = 1: todas las fases usan los colores de la tabla de la fase 1
L_79C8:
	call TABLA_ESPEJO         ; 79C8  CD B4 78
;------------------------------------------------------------------------------------------
; MENU: guarda la tabla de nombres, presenta el menu de teclas/joystick y prepara la partida.
MENU:
	ld hl,3500h               ; 79CB  21 00 35
	ld de,BUFER               ; 79CE  11 00 80
	ld bc,0300h               ; 79D1  01 00 03
	call LDIRMV               ; 79D4  CD 59 00
	call OPCIONES_MENU        ; 79D7  CD C0 4C
	ld de,3500h               ; 79DA  11 00 35
	ld hl,BUFER               ; 79DD  21 00 80
	ld bc,0300h               ; 79E0  01 00 03
	call LDIRVM               ; 79E3  CD 5C 00
	call PREPARA_LISTA_VRAM   ; 79E6  CD 55 72
	call L_6186               ; 79E9  CD 86 61
	ld a,05h                  ; 79EC  3E 05
	ld (VIDAS),a              ; 79EE  32 97 67
	ld hl,PUNTOS              ; 79F1  21 91 67
	ld de,D_6792              ; 79F4  11 92 67
	ld (hl),00h               ; 79F7  36 00
	ld bc,0005h               ; 79F9  01 05 00
	ldir                      ; 79FC  ED B0
	ld a,(D_4AA4)             ; 79FE  3A A4 4A
	and a                     ; 7A01  A7
	jr z,L_7A17               ; 7A02  28 13
	xor a                     ; 7A04  AF
	ld (D_4AA4),a             ; 7A05  32 A4 4A
	ld a,(FASE)               ; 7A08  3A 9F 7D
	and a                     ; 7A0B  A7
	jr z,L_7A17               ; 7A0C  28 09
	dec a                     ; 7A0E  3D
	ld (FASE),a               ; 7A0F  32 9F 7D
	call RESTA_FASE           ; 7A12  CD 55 50
	jr L_7A22                 ; 7A15  18 0B
L_7A17:
	xor a                     ; 7A17  AF
	ld (FASE_MARCADOR),a      ; 7A18  32 46 67
	ld (FASE),a               ; 7A1B  32 9F 7D
	inc a                     ; 7A1E  3C
	ld (D_6747),a             ; 7A1F  32 47 67
L_7A22:
	xor a                     ; 7A22  AF
	ld (VIDAS_INFINITAS),a    ; 7A23  32 DF 7B
	inc a                     ; 7A26  3C
	ld (JUGANDO),a            ; 7A27  32 DE 7B
;------------------------------------------------------------------------------------------
; EMPIEZA_FASE: "FASE nn", musica corta, monta el mapa de la fase (7C9Dh), colores y enemigos.
EMPIEZA_FASE:
	call BORRA_PANTALLA       ; 7A2A  CD 98 4D
	ld b,09h                  ; 7A2D  06 09
	call TEXTO                ; 7A2F  CD AA 54
	db 16h,0Bh,09h,10h,07h,46h,41h,53h,45h	; 7A32 cadena: {pos 11,9}{color 7}FASE
	ld hl,140Ch               ; 7A3B  21 0C 14
	ld (D_50EB),hl            ; 7A3E  22 EB 50
	ld a,07h                  ; 7A41  3E 07
	ld (D_50EE),a             ; 7A43  32 EE 50
	ld hl,FASE_MARCADOR       ; 7A46  21 46 67
	ld b,02h                  ; 7A49  06 02
	call PINTA_CIFRAS         ; 7A4B  CD BA 50
	ld hl,D_44B1              ; 7A4E  21 B1 44
	ld (MELODIA),hl           ; 7A51  22 2E 4D
	call MUSICA_HASTA_TECLA   ; 7A54  CD 38 41
	xor a                     ; 7A57  AF
	ld (D_6F20),a             ; 7A58  32 20 6F
	ld (D_6FC7),a             ; 7A5B  32 C7 6F
	ld (D_6FC8),a             ; 7A5E  32 C8 6F
	ld (D_6FC9),a             ; 7A61  32 C9 6F
	ld (D_709E),a             ; 7A64  32 9E 70
	ld (FASE_SALTO),a         ; 7A67  32 84 4B
	ld (D_6FC6),a             ; 7A6A  32 C6 6F
	inc a                     ; 7A6D  3C
	ld (D_6578),a             ; 7A6E  32 78 65
	call PREPARA_TEMPORIZADORES; 7A71  CD 08 70
	call MONTA_MAPA           ; 7A74  CD 9D 7C
	call BUSCA_ELECTRICOS     ; 7A77  CD A0 7D
	call COLORES_FASE         ; 7A7A  CD 1A 7D
	call COPIA_ENEMIGOS       ; 7A7D  CD 74 68
	call PREPARA_MAPA2        ; 7A80  CD 94 68
	call BORDES_MAPA          ; 7A83  CD 0C 68
	call PREPARA_GRAFICOS     ; 7A86  CD 07 56
;------------------------------------------------------------------------------------------
; EMPIEZA_VIDA: coloca a Humphrey en la casilla inicial, pone el desplazamiento a 0 y reinicia los enemigos.
EMPIEZA_VIDA:
	ld hl,0000h               ; 7A89  21 00 00
	ld (DESPLAZAMIENTO),hl    ; 7A8C  22 98 67
	xor a                     ; 7A8F  AF
	ld (PASOS_IZQ),a          ; 7A90  32 F7 65
	ld (PASOS_DER),a          ; 7A93  32 F8 65
	ld (FASE_SALTO),a         ; 7A96  32 84 4B
	ld a,10h                  ; 7A99  3E 10
	ld (ALTURA),a             ; 7A9B  32 CA 69
	ld a,0Eh                  ; 7A9E  3E 0E
	ld (CAIDA),a              ; 7AA0  32 03 6A
	ld hl,0080h               ; 7AA3  21 80 00
	ld ix,HUMPHREY            ; 7AA6  DD 21 25 67
	ld (ix+0),l               ; 7AAA  DD 75 00
	ld (ix+1),h               ; 7AAD  DD 74 01
	ld (ix+2),l               ; 7AB0  DD 75 02
	ld iy,ENEMIGOS            ; 7AB3  FD 21 29 58
	ld b,10h                  ; 7AB7  06 10
L_7AB9:
	push bc                   ; 7AB9  C5
	ld (iy+6),04h             ; 7ABA  FD 36 06 04
	ld bc,0007h               ; 7ABE  01 07 00
	add iy,bc                 ; 7AC1  FD 09
	pop bc                    ; 7AC3  C1
	djnz L_7AB9               ; 7AC4  10 F3
	call PREPARA_ELECTRICOS   ; 7AC6  CD EE 7D
;------------------------------------------------------------------------------------------
; BUCLE principal (una vuelta por cuadro dibujado; no hay espera a la interrupcion, la velocidad depende de la CPU).
BUCLE:
	ld hl,BUFER               ; 7AC9  21 00 80
	ld (D_7379),hl            ; 7ACC  22 79 73
	call ELECTRICOS           ; 7ACF  CD FB 6B
	call ANIMA_COLORES        ; 7AD2  CD B7 6E
	call PARPADEO             ; 7AD5  CD 31 6F
	call DIBUJA_DECORADO      ; 7AD8  CD 7B 73
	call MUEVE_ENEMIGOS       ; 7ADB  CD 18 57
	ld a,(FASE_SALTO)         ; 7ADE  3A 84 4B
	and a                     ; 7AE1  A7
	jr nz,L_7AEB              ; 7AE2  20 07
	ld a,(JUGANDO)            ; 7AE4  3A DE 7B
	and a                     ; 7AE7  A7
	jp z,L_69CB               ; 7AE8  CA CB 69
L_7AEB:
	ld a,(ALTURA)             ; 7AEB  3A CA 69
	cp 10h                    ; 7AEE  FE 10
	jp nz,L_69A1              ; 7AF0  C2 A1 69
	ld a,(FASE_SALTO)         ; 7AF3  3A 84 4B
	and a                     ; 7AF6  A7
	jr nz,L_7B26              ; 7AF7  20 2D
	call MIRA_CASILLA         ; 7AF9  CD 28 69
	ld a,(D_6A5C)             ; 7AFC  3A 5C 6A
	and a                     ; 7AFF  A7
	jr z,L_7B13               ; 7B00  28 11
	ld a,(PASOS_IZQ)          ; 7B02  3A F7 65
	ld hl,PASOS_DER           ; 7B05  21 F8 65
	add a,(hl)                ; 7B08  86
	jr nz,L_7B2C              ; 7B09  20 21
	ld a,(DESPLAZAMIENTO)     ; 7B0B  3A 98 67
	and 0FCh                  ; 7B0E  E6 FC
	ld (DESPLAZAMIENTO),a     ; 7B10  32 98 67
L_7B13:
	xor a                     ; 7B13  AF
	ld (D_6A5C),a             ; 7B14  32 5C 6A
	ld a,(ALTURA)             ; 7B17  3A CA 69
	cp 10h                    ; 7B1A  FE 10
	jp nz,L_69A1              ; 7B1C  C2 A1 69
	ld a,(JUGANDO)            ; 7B1F  3A DE 7B
	and a                     ; 7B22  A7
	jp z,L_69CB               ; 7B23  CA CB 69
L_7B26:
	call MUEVE_HUMPHREY       ; 7B26  CD 92 61
L_7B29:
	call MIRA_BORDES          ; 7B29  CD 7D 65
L_7B2C:
	call DESTELLO             ; 7B2C  CD 9F 70
	call MUEVE_MOSCAS         ; 7B2F  CD F8 5D
	call DESPLAZA_IZQ         ; 7B32  CD B4 65
	call DESPLAZA_DER         ; 7B35  CD D5 65
	call TEMPORIZADOR1        ; 7B38  CD CB 6F
	call TEMPORIZADOR2        ; 7B3B  CD DC 6F
	call TEMPORIZADOR3        ; 7B3E  CD FD 6F
	call VUELCA_VRAM          ; 7B41  CD 93 72
	call PINTA_PUNTOS         ; 7B44  CD AA 50
	call PINTA_VIDAS          ; 7B47  CD C6 50
	call PINTA_CONTADOR       ; 7B4A  CD D5 50
	call EFECTO               ; 7B4D  CD 0E 40
	ld hl,BALDOSAS            ; 7B50  21 0D 51
	ld a,(hl)                 ; 7B53  7E
	and a                     ; 7B54  A7
	jr nz,L_7B62              ; 7B55  20 0B
	inc hl                    ; 7B57  23
	ld a,(hl)                 ; 7B58  7E
	and a                     ; 7B59  A7
	jr nz,L_7B62              ; 7B5A  20 06
	inc hl                    ; 7B5C  23
	ld a,(hl)                 ; 7B5D  7E
	and a                     ; 7B5E  A7
	jp z,FASE_TERMINADA       ; 7B5F  CA E0 7B
L_7B62:
	ld a,03h                  ; 7B62  3E 03	; truco: E + A + S + Y pulsadas a la vez -> VIDAS_INFINITAS = 1
	call SNSMAT               ; 7B64  CD 41 01
	and 04h                   ; 7B67  E6 04
	jr nz,L_7B8B              ; 7B69  20 20
	ld a,02h                  ; 7B6B  3E 02
	call SNSMAT               ; 7B6D  CD 41 01
	and 40h                   ; 7B70  E6 40
	jr nz,L_7B8B              ; 7B72  20 17
	ld a,05h                  ; 7B74  3E 05
	call SNSMAT               ; 7B76  CD 41 01
	and 01h                   ; 7B79  E6 01
	jr nz,L_7B8B              ; 7B7B  20 0E
	ld a,05h                  ; 7B7D  3E 05
	call SNSMAT               ; 7B7F  CD 41 01
	and 40h                   ; 7B82  E6 40
	jr nz,L_7B8B              ; 7B84  20 05
	ld a,01h                  ; 7B86  3E 01
	ld (VIDAS_INFINITAS),a    ; 7B88  32 DF 7B
L_7B8B:
	ld a,07h                  ; 7B8B  3E 07	; ESC = pausa; ESC + SHIFT = abandonar la partida
	call SNSMAT               ; 7B8D  CD 41 01
	and 04h                   ; 7B90  E6 04
	jp nz,BUCLE               ; 7B92  C2 C9 7A
	ld a,06h                  ; 7B95  3E 06
	call SNSMAT               ; 7B97  CD 41 01
	and 01h                   ; 7B9A  E6 01
	jp z,FIN_PARTIDA          ; 7B9C  CA 88 51
L_7B9F:
	ld a,07h                  ; 7B9F  3E 07
	call SNSMAT               ; 7BA1  CD 41 01
	and 04h                   ; 7BA4  E6 04
	jr z,L_7B9F               ; 7BA6  28 F7
	call TECLA_SALTO          ; 7BA8  CD 4E 4B
	jr z,L_7B9F               ; 7BAB  28 F2
L_7BAD:
	ld b,09h                  ; 7BAD  06 09
L_7BAF:
	ld a,b                    ; 7BAF  78
	call SNSMAT               ; 7BB0  CD 41 01
	cp 0FFh                   ; 7BB3  FE FF
	jp nz,BUCLE               ; 7BB5  C2 C9 7A
	call TECLA_SALTO          ; 7BB8  CD 4E 4B
	jp z,BUCLE                ; 7BBB  CA C9 7A
	djnz L_7BAF               ; 7BBE  10 EF
	jr L_7BAD                 ; 7BC0  18 EB
	db 0C3h,0C9h,7Ah	; 7BC2 ..z
;------------------------------------------------------------------------------------------
; PIERDE_VIDA: si quedan vidas resta una (salvo con el truco EASY) y vuelve a EMPIEZA_VIDA.
PIERDE_VIDA:
	ld a,01h                  ; 7BC5  3E 01
	ld (JUGANDO),a            ; 7BC7  32 DE 7B
	ld a,(VIDAS)              ; 7BCA  3A 97 67
	and a                     ; 7BCD  A7
	jp z,FIN_PARTIDA          ; 7BCE  CA 88 51
	ld a,(VIDAS_INFINITAS)    ; 7BD1  3A DF 7B
	and a                     ; 7BD4  A7
	call z,RESTA_VIDA         ; 7BD5  CC 66 50	; sin el truco, resta una vida
	call VUELCA_VRAM          ; 7BD8  CD 93 72
	jp EMPIEZA_VIDA           ; 7BDB  C3 89 7A
JUGANDO:
	db 01h	; 7BDE .
VIDAS_INFINITAS:
	db 00h	; 7BDF .
;------------------------------------------------------------------------------------------
; FASE_TERMINADA: ya no queda ninguna baldosa por pintar (contador 510Dh-510Fh a 000). Tras la fase 39 (27h) sale el final.
FASE_TERMINADA:
	ld a,(FASE)               ; 7BE0  3A 9F 7D
	cp 27h                    ; 7BE3  FE 27
	jp z,FINAL                ; 7BE5  CA 24 7C
	inc a                     ; 7BE8  3C
	ld (FASE),a               ; 7BE9  32 9F 7D
	and 01h                   ; 7BEC  E6 01	; una vida extra al pasar a cada fase par si hay menos de 9
	jr nz,L_7BFA              ; 7BEE  20 0A
	ld a,(VIDAS)              ; 7BF0  3A 97 67
	cp 09h                    ; 7BF3  FE 09
	jr nc,L_7BFA              ; 7BF5  30 03
	call SUMA_VIDA            ; 7BF7  CD 99 50
L_7BFA:
	ld bc,0101h               ; 7BFA  01 01 01
	call SUMA_PUNTOS          ; 7BFD  CD E7 4F
	call SUMA_FASE            ; 7C00  CD 44 50
	call BORRA_PANTALLA       ; 7C03  CD 98 4D
	ld b,13h                  ; 7C06  06 13
	call TEXTO                ; 7C08  CD AA 54
	db 16h,0Bh,02h,10h,06h,46h,41h,53h,45h,5Ch,54h,45h,52h,4Dh,49h,4Eh,41h,44h,41h	; 7C0B cadena: {pos 11,2}{color 6}FASE TERMINADA
	call ESPERA               ; 7C1E  CD 23 55
	jp EMPIEZA_FASE           ; 7C21  C3 2A 7A
FINAL:
	call BORRA_PANTALLA       ; 7C24  CD 98 4D
	ld b,58h                  ; 7C27  06 58
	call TEXTO                ; 7C29  CD AA 54
	db 16h,00h,05h,10h,04h,45h,4Eh,48h,4Fh,52h,41h,42h,55h,45h,4Eh,41h,16h,05h,02h,10h,06h,48h,41h,53h,5Ch,43h,4Fh,4Eh,53h,45h,47h,55h,49h,44h,4Fh,16h,08h,02h,50h,49h,4Eh,54h,41h,52h,5Ch,54h,4Fh,44h,41h,5Ch,4Ch,41h,16h,0Bh,02h,43h,41h,53h,41h,16h,0Eh,02h,50h,4Fh,52h,5Ch,46h,49h,4Eh,5Ch,50h,4Fh,44h,52h,41h,53h,16h,11h,02h,44h,45h,53h,43h,41h,4Eh,53h,41h,52h	; 7C2C cadena: {pos 0,5}{color 4}ENHORABUENA{pos 5,2}{color 6}HAS CONSEGUIDO{pos 8,2}PINTAR TODA LA{pos 11,2}CASA{pos 14,2}POR FIN PODRAS{pos 17,2}DESCANSAR
	call L_7C8A               ; 7C84  CD 8A 7C
	jp FIN_PARTIDA            ; 7C87  C3 88 51
L_7C8A:
	ld hl,D_44D5              ; 7C8A  21 D5 44
	ld (MELODIA),hl           ; 7C8D  22 2E 4D
	call MUSICA_HASTA_TECLA   ; 7C90  CD 38 41
	ld hl,D_44C3              ; 7C93  21 C3 44
	ld (MELODIA),hl           ; 7C96  22 2E 4D
	call MUSICA_HASTA_TECLA   ; 7C99  CD 38 41
	ret                       ; 7C9C  C9
;------------------------------------------------------------------------------------------
; MONTA_MAPA: el mapa ocupa D300h-D4BFh (64 columnas x 7 filas). Cada fase de la lista 8855h es una serie de bloques; cada bloque (tabla 8D05h, 14 bytes) pone 2 columnas x 7 filas de baldosas. Cuenta las baldosas de tipo 1 (por pintar).
MONTA_MAPA:
	ld hl,MAPA_BORDE          ; 7C9D  21 C0 D2
	ld bc,0240h               ; 7CA0  01 40 02
L_7CA3:
	ld (hl),0Bh               ; 7CA3  36 0B
	inc hl                    ; 7CA5  23
	dec bc                    ; 7CA6  0B
	ld a,b                    ; 7CA7  78
	and a                     ; 7CA8  A7
	jr nz,L_7CA3              ; 7CA9  20 F8
	ld a,c                    ; 7CAB  79
	and a                     ; 7CAC  A7
	jr nz,L_7CA3              ; 7CAD  20 F4
	ld hl,FASES               ; 7CAF  21 55 88
	ld a,(FASE)               ; 7CB2  3A 9F 7D
	and a                     ; 7CB5  A7
	jr z,L_7CC3               ; 7CB6  28 0B
	ld b,a                    ; 7CB8  47
	ld hl,FASES               ; 7CB9  21 55 88
L_7CBC:
	ld e,(hl)                 ; 7CBC  5E
	ld d,00h                  ; 7CBD  16 00
	inc de                    ; 7CBF  13
	add hl,de                 ; 7CC0  19
	djnz L_7CBC               ; 7CC1  10 F9
L_7CC3:
	ld b,(hl)                 ; 7CC3  46
	inc hl                    ; 7CC4  23
	ld de,D_D302              ; 7CC5  11 02 D3
L_7CC8:
	push bc                   ; 7CC8  C5
	push hl                   ; 7CC9  E5
	push de                   ; 7CCA  D5
	ld a,(hl)                 ; 7CCB  7E
	ld hl,BLOQUES             ; 7CCC  21 05 8D
	and a                     ; 7CCF  A7
	jr z,L_7CD9               ; 7CD0  28 07
	ld b,a                    ; 7CD2  47
	ld de,000Eh               ; 7CD3  11 0E 00
L_7CD6:
	add hl,de                 ; 7CD6  19
	djnz L_7CD6               ; 7CD7  10 FD
L_7CD9:
	pop de                    ; 7CD9  D1
	push de                   ; 7CDA  D5
	ld b,07h                  ; 7CDB  06 07
L_7CDD:
	ld a,(hl)                 ; 7CDD  7E
	ld (de),a                 ; 7CDE  12
	inc hl                    ; 7CDF  23
	inc de                    ; 7CE0  13
	ld a,(hl)                 ; 7CE1  7E
	ld (de),a                 ; 7CE2  12
	push hl                   ; 7CE3  E5
	ld hl,003Fh               ; 7CE4  21 3F 00
	add hl,de                 ; 7CE7  19
	ex de,hl                  ; 7CE8  EB
	pop hl                    ; 7CE9  E1
	inc hl                    ; 7CEA  23
	djnz L_7CDD               ; 7CEB  10 F0
	pop de                    ; 7CED  D1
	inc de                    ; 7CEE  13
	inc de                    ; 7CEF  13
	pop hl                    ; 7CF0  E1
	inc hl                    ; 7CF1  23
	pop bc                    ; 7CF2  C1
	djnz L_7CC8               ; 7CF3  10 D3
	xor a                     ; 7CF5  AF
	ld (BALDOSAS),a           ; 7CF6  32 0D 51
	ld (D_510E),a             ; 7CF9  32 0E 51
	ld (D_510F),a             ; 7CFC  32 0F 51
	ld hl,MAPA                ; 7CFF  21 00 D3
	ld bc,01C0h               ; 7D02  01 C0 01
L_7D05:
	ld a,(hl)                 ; 7D05  7E
	inc hl                    ; 7D06  23
	cp 01h                    ; 7D07  FE 01
	jr nz,L_7D10              ; 7D09  20 05
	push bc                   ; 7D0B  C5
	call CUENTA_BALDOSA       ; 7D0C  CD 88 50
	pop bc                    ; 7D0F  C1
L_7D10:
	dec bc                    ; 7D10  0B
	ld a,b                    ; 7D11  78
	and a                     ; 7D12  A7
	jr nz,L_7D05              ; 7D13  20 F0
	ld a,c                    ; 7D15  79
	and a                     ; 7D16  A7
	jr nz,L_7D05              ; 7D17  20 EC
	ret                       ; 7D19  C9
;------------------------------------------------------------------------------------------
; COLORES_FASE: 6 bytes por fase en D5A2h: colores del decorado (D551h, D55Bh, D591h, D565h) y tipo de los dos enemigos (DF0Bh y DF65h).
COLORES_FASE:
	ld hl,TABLA_FASES         ; 7D1A  21 A2 D5
	ld a,(FASE)               ; 7D1D  3A 9F 7D
	and a                     ; 7D20  A7
	jr z,L_7D2A               ; 7D21  28 07
	ld b,a                    ; 7D23  47
	ld de,0006h               ; 7D24  11 06 00
L_7D27:
	add hl,de                 ; 7D27  19
	djnz L_7D27               ; 7D28  10 FD
L_7D2A:
	push hl                   ; 7D2A  E5
	ld a,(MODO_BN)            ; 7D2B  3A 4F 7E
	and a                     ; 7D2E  A7
	jr z,L_7D34               ; 7D2F  28 03
	ld hl,D_D5A8              ; 7D31  21 A8 D5
L_7D34:
	ld a,(hl)                 ; 7D34  7E
	ld b,08h                  ; 7D35  06 08
	ld de,D_D551              ; 7D37  11 51 D5
	call L_7D92               ; 7D3A  CD 92 7D
	inc hl                    ; 7D3D  23
	ld a,(hl)                 ; 7D3E  7E
	ld (D_D55B),a             ; 7D3F  32 5B D5
	inc hl                    ; 7D42  23
	ld a,(hl)                 ; 7D43  7E
	ld b,08h                  ; 7D44  06 08
	ld de,D_D591              ; 7D46  11 91 D5
	call L_7D92               ; 7D49  CD 92 7D
	inc hl                    ; 7D4C  23
	ld a,(hl)                 ; 7D4D  7E
	ld b,28h                  ; 7D4E  06 28
	ld de,D_D565              ; 7D50  11 65 D5
	call L_7D92               ; 7D53  CD 92 7D
	ld a,0A1h                 ; 7D56  3E A1
	ld (D_D577),a             ; 7D58  32 77 D5
	ld a,06h                  ; 7D5B  3E 06
	ld (D_6F21),a             ; 7D5D  32 21 6F
	ld a,0F8h                 ; 7D60  3E F8
	ld (D_D56B),a             ; 7D62  32 6B D5
	pop hl                    ; 7D65  E1
	ld de,0003h               ; 7D66  11 03 00
	add hl,de                 ; 7D69  19
	inc hl                    ; 7D6A  23
	ld a,(hl)                 ; 7D6B  7E
	push hl                   ; 7D6C  E5
	ld hl,D_DF02              ; 7D6D  21 02 DF
	call L_7D97               ; 7D70  CD 97 7D
	ld de,D_DF0B              ; 7D73  11 0B DF
	ld bc,0009h               ; 7D76  01 09 00
	ldir                      ; 7D79  ED B0
	pop hl                    ; 7D7B  E1
	inc hl                    ; 7D7C  23
	ld a,(hl)                 ; 7D7D  7E
	push hl                   ; 7D7E  E5
	ld hl,D_DF02              ; 7D7F  21 02 DF
	and a                     ; 7D82  A7
	jr z,L_7D88               ; 7D83  28 03
	call L_7D97               ; 7D85  CD 97 7D
L_7D88:
	ld de,D_DF65              ; 7D88  11 65 DF
	ld bc,0009h               ; 7D8B  01 09 00
	ldir                      ; 7D8E  ED B0
	pop hl                    ; 7D90  E1
	ret                       ; 7D91  C9
L_7D92:
	ld (de),a                 ; 7D92  12
	inc de                    ; 7D93  13
	djnz L_7D92               ; 7D94  10 FC
	ret                       ; 7D96  C9
L_7D97:
	ld b,a                    ; 7D97  47
	ld de,0009h               ; 7D98  11 09 00
L_7D9B:
	add hl,de                 ; 7D9B  19
	djnz L_7D9B               ; 7D9C  10 FD
	ret                       ; 7D9E  C9
FASE:
	db 00h	; 7D9F .  fase actual, 0-39 (el cargador de Micromania la cambia)
;------------------------------------------------------------------------------------------
; BUSCA_ELECTRICOS: apunta en 7E50h las casillas 20h del mapa (suelo electrificado).
BUSCA_ELECTRICOS:
	ld hl,MAPA                ; 7DA0  21 00 D3
	ld de,0000h               ; 7DA3  11 00 00
	xor a                     ; 7DA6  AF
	ld iy,LISTA_ELECTRICOS    ; 7DA7  FD 21 50 7E
	ld b,07h                  ; 7DAB  06 07
L_7DAD:
	push bc                   ; 7DAD  C5
	push af                   ; 7DAE  F5
	ld b,40h                  ; 7DAF  06 40
L_7DB1:
	ld a,(hl)                 ; 7DB1  7E
	inc hl                    ; 7DB2  23
	cp 20h                    ; 7DB3  FE 20
	jr nz,L_7DD1              ; 7DB5  20 1A
	pop af                    ; 7DB7  F1
	ld (iy+0),e               ; 7DB8  FD 73 00
	ld (iy+1),d               ; 7DBB  FD 72 01
	ld (iy+2),a               ; 7DBE  FD 77 02
	dec hl                    ; 7DC1  2B
	ld (iy+3),l               ; 7DC2  FD 75 03
	ld (iy+4),h               ; 7DC5  FD 74 04
	inc hl                    ; 7DC8  23
	push af                   ; 7DC9  F5
	push bc                   ; 7DCA  C5
	ld bc,0005h               ; 7DCB  01 05 00
	add iy,bc                 ; 7DCE  FD 09
	pop bc                    ; 7DD0  C1
L_7DD1:
	push hl                   ; 7DD1  E5
	ld hl,0020h               ; 7DD2  21 20 00
	add hl,de                 ; 7DD5  19
	ex de,hl                  ; 7DD6  EB
	pop hl                    ; 7DD7  E1
	djnz L_7DB1               ; 7DD8  10 D7
	pop af                    ; 7DDA  F1
	add a,20h                 ; 7DDB  C6 20
	ld de,0000h               ; 7DDD  11 00 00
	pop bc                    ; 7DE0  C1
	djnz L_7DAD               ; 7DE1  10 CA
	ld (iy+0),04h             ; 7DE3  FD 36 00 04
	ret                       ; 7DE7  C9
L_7DE8:
	dec hl                    ; 7DE8  2B
	ld (hl),1Ch               ; 7DE9  36 1C
	inc hl                    ; 7DEB  23
	jr L_7E05                 ; 7DEC  18 17
PREPARA_ELECTRICOS:
	ld hl,MAPA                ; 7DEE  21 00 D3
	ld bc,01C0h               ; 7DF1  01 C0 01
L_7DF4:
	ld a,(hl)                 ; 7DF4  7E
	inc hl                    ; 7DF5  23
	cp 20h                    ; 7DF6  FE 20
	jr z,L_7DE8               ; 7DF8  28 EE
	cp 29h                    ; 7DFA  FE 29
	jr c,L_7E05               ; 7DFC  38 07
	cp 32h                    ; 7DFE  FE 32
	jr nc,L_7E05              ; 7E00  30 03
	jp L_7DE8                 ; 7E02  C3 E8 7D
L_7E05:
	dec bc                    ; 7E05  0B
	ld a,b                    ; 7E06  78
	and a                     ; 7E07  A7
	jr nz,L_7DF4              ; 7E08  20 EA
	ld a,c                    ; 7E0A  79
	and a                     ; 7E0B  A7
	jr nz,L_7DF4              ; 7E0C  20 E6
	ld iy,LISTA_ELECTRICOS    ; 7E0E  FD 21 50 7E
	ld ix,LISTA_ELECTRICOS2   ; 7E12  DD 21 D1 6B
L_7E16:
	ld a,(iy+0)               ; 7E16  FD 7E 00
	ld (ix+0),a               ; 7E19  DD 77 00
	cp 04h                    ; 7E1C  FE 04
	ret z                     ; 7E1E  C8
	ld a,(iy+1)               ; 7E1F  FD 7E 01
	ld (ix+1),a               ; 7E22  DD 77 01
	ld a,(iy+2)               ; 7E25  FD 7E 02
	ld (ix+2),a               ; 7E28  DD 77 02
	ld (ix+3),00h             ; 7E2B  DD 36 03 00
	ld (ix+4),00h             ; 7E2F  DD 36 04 00
	ld (ix+5),1Ch             ; 7E33  DD 36 05 1C
	ld (ix+6),1Dh             ; 7E37  DD 36 06 1D
	ld l,(iy+3)               ; 7E3B  FD 6E 03
	ld h,(iy+4)               ; 7E3E  FD 66 04
	ld (hl),20h               ; 7E41  36 20
	ld bc,0005h               ; 7E43  01 05 00
	add iy,bc                 ; 7E46  FD 09
	ld bc,0007h               ; 7E48  01 07 00
	add ix,bc                 ; 7E4B  DD 09
	jr L_7E16                 ; 7E4D  18 C7
;------------------------------------------------------------------------------------------
; Desde aqui solo hay datos: tablas de figuras, mapas de las 40 fases (8855h), bloques (8D05h), graficos y colores.
MODO_BN:
	db 00h	; 7E4F .
LISTA_ELECTRICOS:
	db 00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h	; 7E50 ................
	db 0FBh,0FBh,0FBh,0FBh,0FBh,0FBh,0FBh,0FBh,0FBh,0FBh,0FBh,0FBh,0FBh,0FBh,0FBh,0FBh	; 7E60 ................
	db 00h,0F8h,00h,0CEh,01h,0F0h,0Fh,00h,0Fh,60h,9Fh,00h,0FFh,00h,0FFh,00h	; 7E70 .........`......
	db 0FEh,00h,0FEh,00h,0FEh,00h,0FFh,00h,0FFh,00h,0FEh,00h,0FCh,01h,0FCh,01h	; 7E80 ................
	db 0FCh,01h,0F8h,03h,0F8h,03h,0F8h,03h,0F8h,03h,0F8h,03h,0F8h,03h,0FCh,01h	; 7E90 ................
	db 0FEh,00h,0FFh,00h,0FFh,00h,0FFh,00h,0FFh,00h,0FFh,00h,8Fh,00h,03h,70h	; 7EA0 ...............p
	db 01h,8Ch,00h,82h,00h,89h,00h,55h,00h,77h,00h,0BFh,00h,0FEh,01h,0F8h	; 7EB0 .......U.w......
	db 01h,0E0h,00h,0CEh,00h,9Fh,00h,0BFh,00h,7Fh,00h,7Dh,00h,0FEh,00h,0FEh	; 7EC0 ...........}....
	db 00h,3Dh,00h,7Bh,00h,72h,80h,39h,0C0h,1Dh,0E2h,00h,0FFh,00h,0FFh,00h	; 7ED0 .=.{.r.9........
	db 0FFh,00h,0FFh,00h,7Fh,00h,7Fh,00h,7Fh,00h,7Fh,00h,0FFh,00h,0FFh,00h	; 7EE0 ................
	db 0FFh,00h,4Eh,00h,04h,0B1h,00h,0B8h,00h,0BFh,00h,0D9h,00h,0F9h,00h,0FFh	; 7EF0 ..N.............
D_7F00:
	db 00h,0FFh,00h,0DCh,00h,0BFh,00h,80h,03h,0D8h,27h,00h,0FFh,00h,0FFh,00h	; 7F00 ..........'.....
	db 0FFh,00h,0FFh,00h,0FFh,00h,0FFh,00h,0FFh,00h,0FFh,00h,0FFh,00h,0FFh,00h	; 7F10 ................
	db 0FFh,00h,7Fh,00h,3Fh,80h,3Fh,80h,7Fh,00h,3Fh,80h,1Fh,0C0h,0Fh,0E0h	; 7F20 ....?.?...?.....
	db 0Fh,80h,0Fh,0E0h,1Fh,00h,0FFh,00h,0FFh,00h,0FFh,00h,0FEh,00h,0F8h,01h	; 7F30 ................
	db 0F0h,06h,0F0h,04h,0E0h,0Ch,0C0h,1Ch,0C0h,1Eh,0C0h,1Fh,0C0h,1Eh,80h,00h	; 7F40 ................
	db 80h,21h,80h,23h,80h,03h,0C0h,07h,0C0h,17h,0C0h,10h,0C0h,01h,80h,21h	; 7F50 .!.#...........!
	db 80h,21h,80h,26h,0C0h,13h,0C4h,10h,0EFh,00h,0FFh,00h,00h,00h,00h,0FFh	; 7F60 .!.&............
	db 00h,00h,00h,00h,00h,1Fh,00h,3Fh,00h,7Fh,00h,0FFh,00h,03h,00h,00h	; 7F70 .......?........
	db 00h,21h,00h,21h,00h,83h,00h,0FFh,00h,0DFh,00h,0Eh,00h,01h,00h,03h	; 7F80 .!.!............
	db 00h,01h,00h,0E1h,00h,0F2h,00h,0Ah,0F1h,04h,0FBh,00h,7Fh,00h,0Fh,80h	; 7F90 ................
	db 07h,70h,03h,08h,01h,0F4h,00h,82h,00h,02h,00h,82h,01h,0E0h,01h,1Ch	; 7FA0 .p..............
	db 00h,0F6h,00h,0F6h,00h,0F6h,00h,0FEh,01h,6Ch,03h,0F0h,07h,0F0h,07h,0F0h	; 7FB0 .........l......
	db 07h,0F0h,0Fh,0E0h,1Fh,00h,0FFh,00h,0FFh,00h,0FFh,00h,0FFh,00h,0FFh,00h	; 7FC0 ................
	db 0FFh,00h,0FFh,00h,0FEh,00h,0FCh,01h,0FCh,01h,0FCh,01h,0FCh,01h,0F8h,00h	; 7FD0 ................
	db 0F8h,02h,0F8h,02h,0F8h,00h,0FCh,00h,0FCh,01h,0FCh,01h,0FCh,00h,0F8h,02h	; 7FE0 ................
	db 0F8h,02h,0F8h,02h,0FCh,01h,0FCh,01h,0FEh,00h,0FFh,00h,0E0h,00h,80h,1Fh	; 7FF0 ................
BUFER:
	db 00h,0Ah,80h,03h,00h,0BDh,20h,2Ch,12h,00h,18h,80h,04h,00h,92h,20h	; 8000 ...... ,....... 
	db 12h,2Ch,1Dh,45h,34h,29h,90h,00h,2Ah,80h,05h,00h,97h,0DDh,0EFh,0Ch	; 8010 .,.E4)..*.......
	db 41h,00h,3Ah,41h,0EFh,0DDh,28h,11h,29h,00h,56h,80h,06h,00h,0CFh,20h	; 8020 A.:A..(.).V.... 
	db 22h,63h,6Fh,64h,31h,36h,22h,3Ah,0CFh,20h,22h,74h,6Fh,64h,6Fh,22h	; 8030 "cod16":. "todo"
	db 2Ch,0F2h,1Ch,0A4h,06h,3Ah,97h,0DDh,0EFh,1Dh,45h,34h,53h,80h,3Ah,41h	; 8040 ,....:....E4S.:A
	db 0EFh,0DDh,28h,11h,29h,00h,0C9h,80h,07h,00h,0CFh,20h,22h,42h,4Ch,4Fh	; 8050 ..(.)...... "BLO
	db 4Bh,45h,32h,22h,2Ch,0F2h,1Ch,0C4h,09h,3Ah,0CFh,20h,22h,42h,49h,43h	; 8060 KE2",....:. "BIC
	db 48h,4Fh,53h,22h,2Ch,1Ch,2Dh,0Bh,3Ah,0CFh,20h,22h,4Bh,4Fh,4Ch,4Fh	; 8070 HOS",.-.:. "KOLO
	db 52h,45h,53h,22h,2Ch,1Ch,52h,12h,3Ah,97h,0DDh,13h,0EFh,1Dh,45h,34h	; 8080 RES",.R.:.....E4
	db 56h,10h,3Ah,41h,0EFh,0DDh,13h,28h,11h,29h,3Ah,0CFh,20h,22h,42h,4Ch	; 8090 V.:A...(.):. "BL
	db 4Fh,4Bh,45h,31h,22h,2Ch,0F2h,1Ch,0C4h,09h,3Ah,0CFh,22h,50h,41h,4Eh	; 80A0 OKE1",....:."PAN
	db 59h,42h,4Ch,4Fh,22h,2Ch,0F2h,1Ch,0ECh,13h,3Ah,0CFh,20h,22h,73h,63h	; 80B0 YBLO",....:. "sc
	db 72h,70h,72h,65h,73h,22h,2Ch,53h,00h,0DFh,80h,08h,00h,97h,0DDh,12h	; 80C0 rpres",S........
	db 0EFh,1Dh,45h,34h,58h,10h,3Ah,41h,0EFh,0DDh,12h,28h,11h,29h,00h,03h	; 80D0 ..E4X.:A...(.)..
	db 81h,09h,00h,0C5h,20h,11h,3Ah,91h,20h,22h,70h,75h,6Ch,73h,61h,20h	; 80E0 .... .:. "pulsa 
	db 74h,65h,63h,6Ch,61h,20h,70h,61h,72h,61h,20h,67h,72h,61h,62h,61h	; 80F0 tecla para graba
	db 72h,22h,00h,14h,81h,0Ah,00h,8Bh,20h,0ECh,0EFh,22h,22h,20h,0DAh,20h	; 8100 r"...... .."" . 
	db 0Dh,02h,81h,00h,29h,81h,0Bh,00h,97h,0DDh,20h,0EFh,1Dh,45h,34h,62h	; 8110 ....)..... ..E4b
	db 90h,3Ah,41h,0EFh,0DDh,28h,11h,29h,00h,00h,00h,08h,41h,00h,00h,00h	; 8120 .:A..(.)....A...
	db 00h,00h,00h,00h,00h,00h,70h,22h,63h,61h,73h,3Ah,74h,6Fh,64h,6Fh	; 8130 ......p"cas:todo
	db 00h,55h,81h,0B4h,00h,97h,0DDh,0EFh,1Dh,45h,34h,70h,30h,3Ah,41h,0EFh	; 8140 .U.......E4p0:A.
	db 0DDh,28h,11h,29h,00h,00h,00h,08h	; 8150 .(.)....
	db 4Ah,0ECh,0Ah,8Ch,0AAh,84h,0AAh,98h,9Ah,34h,8Ah,0ECh,0F2h,74h,0Ah,00h	; 8158 J........4...t..  8158h-8851h: zona de pila y bufer; su contenido es basura del volcado (difiere en la cinta de 5 Estrellas)
	db 0AAh,0CDh,0AAh,0CDh,0A8h,0C2h,0A5h,0CAh,95h,0CAh,95h,0CAh,0A0h,0DBh,0A6h,55h	; 8168 ...............U
	db 55h,77h,77h,77h,33h,88h,1Dh,0BDh,25h,98h,00h,88h,00h,88h,00h,88h	; 8178 Uwww3...%.......
	db 01h,55h,2Bh,55h,2Bh,95h,4Bh,0AEh,48h,0A1h,42h,0B5h,6Ah,95h,0C2h,0ECh	; 8188 .U+U+.K.H.B.j...
	db 0EFh,0EFh,0EFh,0E7h,0DBh,1Bh,18h,99h,91h,84h,2Bh,55h,2Bh,55h,2Bh,0FFh	; 8198 ..........+U+U+.
	db 0AAh,4Ch,0AAh,4Ch,0AAh,4Ch,02h,50h,0A8h,54h,0A8h,54h,0A8h,50h,0A2h,08h	; 81A8 .L.L.L.P.T.T.P..
	db 0FBh,98h,6Ah,0B4h,0D2h,98h,1Ah,98h,12h,4Ch,0AAh,4Ch,0AAh,4Ch,0AAh,4Ch	; 81B8 ..j......L.L.L.L
	db 00h,88h,00h,88h,00h,88h,00h,88h,00h,88h,00h,80h,15h,80h,00h,80h	; 81C8 ................
	db 55h,80h,00h,80h,05h,88h,00h,88h,01h,55h,2Bh,55h,0Bh,05h,03h,0AFh	; 81D8 U........U+U....
	db 02h,05h,0Ah,00h,5Fh,05h,0Ah,00h,0DFh,55h,0AAh,00h,0FFh,55h,0AAh,55h	; 81E8 ...._....U...U.U
	db 00h,08h,00h,08h,58h,14h,2Ah,00h,0FFh,54h,0AAh,0Ch,0EAh,4Ch,0AAh,4Ch	; 81F8 ....X.*..T...L.L
	db 0FFh,0D5h,0AAh,0C0h,0AFh,0CDh,0AAh,0CDh,0Ah,8Dh,02h,8Dh,02h,8Dh,0Ah,8Dh	; 8208 ................
	db 0Ah,8Dh,0Ah,80h,9Fh,0D5h,0AAh,80h,0FFh,0D5h,0AAh,0C0h,0AFh,0CDh,0AAh,0CDh	; 8218 ................
	db 0D6h,0F6h,0F6h,0F6h,0F6h,0F6h,0F6h,0F6h,6Ah,65h,6Ah,65h,6Ah,65h,6Ah,65h	; 8228 ........jejejeje
	db 68h,0E0h,0E0h,00h,0A0h,40h,0A0h,40h,0F4h,0F8h,0F0h,0E1h,02h,0E5h,0EAh,65h	; 8238 h....@.@.......e
	db 6Ah,65h,6Ah,65h,6Ah,65h,6Ah,65h,0F6h,0F6h,0F6h,0F6h,0F6h,0F6h,0F6h,0F6h	; 8248 jejejeje........
	db 76h,0B7h,57h,0B0h,40h,80h,00h,00h,55h,0AAh,55h,0AAh,50h,0B3h,77h,0F6h	; 8258 v.W.@...U.U.P.w.
	db 0F6h,0F6h,0F6h,0F6h,0F6h,0F6h,0F6h,0F6h,7Eh,0BDh,0DAh,0E5h,0E2h,0D1h,0A8h,54h	; 8268 ........~......T
	db 00h,0FFh,5Fh,00h,02h,05h,0Ah,15h,7Fh,0BFh,5Fh,0BFh,00h,0BFh,0FFh,00h	; 8278 .._......._.....
	db 7Eh,0BDh,0DAh,0E5h,0E2h,0D1h,0A8h,54h,2Ah,0Ch,2Ah,0Ch,0Ah,0Ch,0Ah,0Ch	; 8288 ~......T*.*.....
	db 2Ah,0Ch,0Ah,0Ch,0FAh,54h,0AAh,00h,0FFh,54h,0AAh,0Ch,0EAh,4Ch,0AAh,4Ch	; 8298 *....T...T...L.L
	db 0AAh,4Ch,0AAh,4Ch,0AAh,4Ch,0AAh,4Ch,0AAh,0CDh,0AAh,0CDh,0AAh,0CDh,0AAh,0C8h	; 82A8 .L.L.L.L........
	db 0A0h,0C8h,00h,80h,15h,80h,00h,80h,55h,0AAh,55h,0EBh,0D0h,0F7h,0F7h,0F6h	; 82B8 ........U.U.....
	db 0F6h,0F6h,0F6h,0F6h,0F6h,0F6h,0F6h,0F6h,01h,55h,2Bh,55h,2Bh,55h,2Bh,0FFh	; 82C8 .........U+U+U+.
	db 2Ah,15h,2Ah,00h,5Fh,15h,0Ah,00h,7Fh,0BFh,5Fh,0BFh,00h,0FFh,0FFh,00h	; 82D8 *.*._....._.....
	db 7Eh,0BDh,0DAh,0E5h,0E2h,0D1h,0A8h,54h,0AAh,0CDh,0AAh,0C0h,0BFh,0D5h,0Ah,80h	; 82E8 ~......T........
	db 07h,83h,08h,08h,43h,0B4h,07h,83h,2Ah,0Ch,0AAh,0Ch,7Ah,14h,0Ah,00h	; 82F8 ....C...*...z...
	db 00h,00h,40h,00h,00h,00h,00h,00h,0A8h,0CBh,0A7h,0C7h,0B6h,0D4h,0A4h,84h	; 8308 ..@.............
	db 0AAh,4Ch,0AAh,0Ch,0FAh,54h,0AAh,00h,0B4h,46h,43h,20h,0EAh,5Fh,0EAh,5Fh	; 8318 .L...T...FC ._._
	db 0EAh,5Fh,0B6h,5Fh,0EAh,5Fh,0EAh,5Fh,0EAh,5Fh,0B6h,5Fh,2Bh,60h,9Ch,9Fh	; 8328 ._._._._._._+`..
	db 92h,0F3h,14h,0FCh,14h,03h,0C8h,0FCh,0C0h,0FCh,1Ah,12h,0AEh,0Ch,0E8h,0Ch	; 8338 ................
	db 0EAh,5Fh,0EAh,5Fh,0EAh,5Fh,0EAh,5Fh,0EAh,5Fh,0B6h,5Fh,0EAh,5Fh,0EAh,5Fh	; 8348 ._._._._._._._._
	db 0EAh,5Fh,0B6h,5Fh,2Bh,60h,9Ch,9Fh,92h,0F3h,14h,0FCh,14h,03h,0C8h,0FCh	; 8358 ._._+`..........
	db 0C0h,0FCh,1Ah,12h,0EAh,5Fh,0EAh,5Fh,0EAh,5Fh,0B6h,5Fh,2Bh,60h,9Ch,9Fh	; 8368 ....._._._._+`..
	db 92h,0F3h,14h,0F0h,14h,03h,0C8h,0FCh,0C0h,0F0h,1Ah,12h,0AEh,0Ch,0E8h,0Ch	; 8378 ................
	db 38h,00h,01h,00h,0B4h,0F0h,0FCh,03h,03h,0FCh,59h,01h,04h,44h,00h,00h	; 8388 8.........Y..D..
	db 0EAh,5Fh,0EAh,5Fh,0EAh,5Fh,0EAh,5Fh,0B6h,5Fh,2Bh,60h,0EAh,5Fh,0EAh,5Fh	; 8398 ._._._._._+`._._
	db 0EAh,5Fh,0B6h,5Fh,2Bh,60h,5Ch,0Fh,9Dh,0Dh,00h,02h,47h,01h,0FEh,03h	; 83A8 ._._+`\.....G...
	db 0EDh,0FBh,0E2h,0FBh,5Eh,0Dh,0E8h,0Ch,0FAh,4Bh,14h,03h,80h,80h,4Ch,1Ah	; 83B8 ....^....K....L.
	db 36h,1Ah,5Ah,87h,0CCh,83h,0C2h,5Eh,97h,32h,28h,81h,73h,4Ch,2Eh,00h	; 83C8 6.Z....^.2(.sL..
	db 91h,48h,0AAh,08h,2Eh,81h,01h,46h,00h,00h,0FFh,20h,0FFh,0E9h,83h,0F2h	; 83D8 .H.....F... ....
	db 84h,00h,92h,0DEh,00h,00h,0FFh,00h,00h,00h,00h,00h,00h,00h,00h,00h	; 83E8 ................
	db 00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h	; 83F8 ................
	db 00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h	; 8408 ................
	db 00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h	; 8418 ................
	db 00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h	; 8428 ................
	db 00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h	; 8438 ................
	db 00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h	; 8448 ................
	db 00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h	; 8458 ................
	db 00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h	; 8468 ................
	db 00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h	; 8478 ................
	db 00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h	; 8488 ................
	db 00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h	; 8498 ................
	db 00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h	; 84A8 ................
	db 00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h	; 84B8 ................
	db 00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h	; 84C8 ................
	db 00h,00h,00h,00h	; 84D8 ....
D_84DC:
	db 00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h	; 84DC ................
	db 00h,00h,00h,00h,00h,00h,00h,00h,0FFh,00h,0FFh,00h,0FFh,00h,0FFh,00h	; 84EC ................
	db 0FFh,00h,0FFh,00h,0FDh,0FFh,00h,0FFh,00h,0FFh,00h,0FFh,00h,0FFh,00h,0FFh	; 84FC ................
	db 00h,0FFh,00h,0FFh,00h,0FFh,00h,0FFh,00h,0FFh,00h,0FFh,00h,0FFh,00h,0FFh	; 850C ................
	db 00h,0FFh,00h,0FFh,00h,0FFh,00h,0FFh,00h,0FFh,00h,0FFh,00h,0FFh,00h,0FFh	; 851C ................
	db 00h,0FFh,00h,0FFh,00h,0FFh,00h,0FFh,00h,0FFh,00h,0FFh,00h,0FFh,00h,0FFh	; 852C ................
	db 00h,0FFh,00h,0FFh,00h,0FFh,00h,0FFh,00h,0FFh,00h,0FFh,00h,0FFh,00h,0FFh	; 853C ................
	db 00h,0FFh,00h,0FFh,00h,0FFh,00h,0FFh,00h,0FFh,00h,0FFh,00h,0FFh,00h,0FFh	; 854C ................
	db 00h,0FFh,00h,0FFh,00h,0FFh,00h,0FFh,00h,0FFh,00h,0FFh,00h,0FFh,00h,0FFh	; 855C ................
	db 00h,0FFh,00h,0FFh,00h,0FFh,00h,0FFh,00h,0FFh,00h,0FFh,00h,0FFh,00h,0FFh	; 856C ................
	db 00h,0FFh,00h,0FFh,80h,00h,0FFh,00h,0FFh,00h,0FFh,00h,0FFh,00h,0FFh,00h	; 857C ................
	db 0FFh,00h,0FFh,00h,0FFh,00h,0FFh,00h,0FFh,00h,0FFh,00h,0FFh,00h,0FFh,00h	; 858C ................
	db 0FFh,00h,0FFh,00h,0FFh,00h,0FFh,00h,0FFh,00h,0FFh,00h,0FFh,00h,0FFh,00h	; 859C ................
	db 0FFh,00h,0FFh,00h,0FFh,00h,0FFh,00h,0FFh,00h,0FFh,00h,0FFh,00h,0FFh,00h	; 85AC ................
	db 0FFh,00h,0FFh,00h,0FFh,00h,0FFh,00h,0FFh,00h,0FFh,00h,0FFh,00h,0FFh,00h	; 85BC ................
	db 0FFh,00h,0FFh,00h,0FFh,00h,0FFh,00h,0FFh,00h,0FFh,00h,0FFh,00h,0FFh,00h	; 85CC ................
	db 0FFh,00h,0FFh,00h,0FFh,00h,0FFh,00h,0FFh,00h,0FFh,00h,0FFh,00h,0FFh,00h	; 85DC ................
	db 0FFh,00h,0FFh,00h,0FFh,00h,0FFh,00h,0FFh,00h,0FFh,00h,0FFh,00h,0FFh,00h	; 85EC ................
	db 0C3h,0FAh,87h,26h,40h,3Ah,32h,0F9h,18h,53h,26h,40h,3Ah,0C2h,0FCh,18h	; 85FC ...&@:2..S&@:...
	db 4Ch,26h,00h,3Ah,31h,0F9h,18h,45h,26h,00h,3Ah,0C1h,0FCh,18h,3Eh,00h	; 860C L&.:1..E&.:...>.
	db 00h,26h,40h,0CDh,34h,86h,0DAh,00h,00h,32h,32h,0F9h,26h,00h,0CDh,34h	; 861C .&@.4....22.&..4
	db 86h,0DAh,00h,00h,32h,31h,0F9h,0C9h,06h,10h,0C5h,78h,3Dh,0FEh,04h,38h	; 862C ....21.....x=..8
	db 02h,0CBh,0FFh,32h,58h,86h,1Eh,0AAh,0CDh,14h,00h,3Ah,58h,86h,0CDh,0Ch	; 863C ...2X......:X...
	db 00h,0FEh,0AAh,0C1h,3Ah,58h,86h,0C8h,10h,0E0h,37h,0C9h,8Bh,0CDh,0ADh,86h	; 864C ....:X....7.....
	db 0FAh,66h,86h,0DBh,0A8h,0A1h,0B0h,0D3h,0A8h,0C9h,0E5h,0CDh,79h,86h,4Fh,06h	; 865C .f..........y.O.
	db 00h,7Dh,0A4h,0B2h,21h,0C5h,0FCh,09h,77h,0E1h,79h,18h,0E0h,0F5h,7Ah,0E6h	; 866C .}..!...w.y...z.
	db 0C0h,4Fh,0F1h,0F5h,57h,0DBh,0A8h,47h,0E6h,3Fh,0B1h,0D3h,0A8h,7Ah,0Fh,0Fh	; 867C .O..W..G.?...z..
	db 0E6h,03h,57h,3Eh,0ABh,0C6h,55h,15h,0F2h,91h,86h,0A3h,57h,7Bh,2Fh,67h	; 868C ..W>..U.....W{/g
	db 3Ah,0FFh,0FFh,2Fh,6Fh,0A0h,0B2h,32h,0FFh,0FFh,78h,0D3h,0A8h,0F1h,0E6h,03h	; 869C :../o..2..x.....
	db 0C9h,0F3h,0F5h,7Ch,07h,07h,0E6h,03h,5Fh,3Eh,0C0h,07h,07h,1Dh,0F2h,0B7h	; 86AC ...|...._>......
	db 86h,5Fh,2Fh,4Fh,0F1h,0F5h,0E6h,03h,3Ch,47h,3Eh,0ABh,0C6h,55h,10h,0FCh	; 86BC ._/O....<G>..U..
	db 57h,0A3h,47h,0F1h,0A7h,0C9h,21h,00h,00h,11h,00h,40h,01h,00h,40h,0C5h	; 86CC W.G...!....@..@.
	db 1Ah,4Eh,77h,79h,12h,23h,13h,0C1h,0Bh,78h,0B1h,20h,0F2h,0C9h,0F3h,0CDh	; 86DC .Nwy.#...x. ....
	db 1Dh,86h,0CDh,0Dh,86h,21h,0A0h,8Ch,11h,00h,00h,01h,00h,40h,0EDh,0B0h	; 86EC .....!.......@..
	db 0CDh,14h,86h,0FBh,0C9h,0F3h,0CDh,0FFh,85h,21h,7Ch,92h,11h,00h,40h,01h	; 86FC .........!|...@.
	db 0A3h,27h,0EDh,0B0h,0CDh,06h,86h,0FBh,0C9h,0F3h,0CDh,0FFh,85h,11h,8Ch,0B9h	; 870C .'..............
	db 21h,00h,40h,01h,0A3h,27h,0EDh,0B0h,11h,00h,40h,21h,00h,00h,01h,00h	; 871C !.@..'....@!....
	db 40h,0CDh,59h,00h,0CDh,0Dh,86h,0CDh,0D2h,86h,0CDh,14h,86h,0CDh,06h,86h	; 872C @.Y.............
	db 0FBh,0C9h,0F3h,0CDh,0FFh,85h,0C3h,00h,40h,0F3h,0CDh,0FFh,85h,3Eh,01h,0CDh	; 873C ........@....>..
	db 0EAh,00h,21h,00h,40h,01h,90h,0A2h,0C5h,0E5h,7Eh,0CDh,0EDh,00h,0E1h,23h	; 874C ..!.@.....~....#
	db 0C1h,0Bh,78h,0B1h,20h,0F2h,0CDh,0F0h,00h,0CDh,0Dh,86h,0CDh,0D2h,86h,0CDh	; 875C ..x. ...........
	db 14h,86h,3Eh,01h,0CDh,0EAh,00h,21h,00h,40h,01h,00h,40h,0C5h,0E5h,7Eh	; 876C ..>....!.@..@..~
	db 0CDh,0EDh,00h,0E1h,23h,0C1h,0Bh,78h,0B1h,20h,0F2h,0CDh,0F0h,00h,0CDh,06h	; 877C ....#..x. ......
	db 86h,0FBh,0C9h,0F3h,31h,30h,0F2h,0CDh,1Dh,86h,21h,0A0h,8Ch,11h,00h,00h	; 878C ....10....!.....
	db 01h,00h,40h,0CDh,5Ch,00h,0CDh,0FFh,85h,0CDh,0E1h,00h,21h,00h,40h,01h	; 879C ..@.\.......!.@.
	db 90h,0A2h,0C5h,0E5h,0CDh,0E4h,00h,0E1h,77h,23h,0C1h,0Bh,78h,0B1h,20h,0F2h	; 87AC ........w#..x. .
	db 0CDh,0E7h,00h,0CDh,0Dh,86h,0CDh,0D2h,86h,0CDh,14h,86h,0CDh,0E1h,00h,21h	; 87BC ...............!
	db 00h,40h,01h,00h,40h,0C5h,0E5h,0CDh,0E4h,00h,0E1h,77h,23h,0C1h,0Bh,78h	; 87CC .@..@......w#..x
	db 0B1h,20h,0F2h,0CDh,0E7h,00h,21h,00h,40h,11h,00h,00h,01h,00h,40h,0CDh	; 87DC . ....!.@.....@.
	db 5Ch,00h,0CDh,0Dh,86h,0CDh,0D2h,86h,0CDh,14h,86h,0C3h,00h,40h,0C9h,0FBh	; 87EC \............@..
	db 0FBh,0FBh,0FBh,0FBh,0FBh,0FBh,0FBh,0FBh,0FBh,0FBh,0FBh,0FBh,0FBh,0FBh,0FBh,77h	; 87FC ...............w
	db 01h,11h,11h,00h,0DDh,19h,10h,0E3h,0DDh,21h,27h,44h,3Eh,38h,32h,0AEh	; 880C .........!'D>82.
	db 43h,5Fh,3Eh,07h,0CDh,93h,00h,0FCh,00h,0FFh,56h,06h,22h,0FBh,0EAh,0FBh	; 881C C_>.......V."...
	db 23h,0Dh,0E8h,0Ch,25h,67h,25h,67h,62h,71h,0C0h,00h,18h,00h,8Ch,0CAh	; 882C #...%g%gbq......
	db 00h,0FFh,04h,00h,42h,67h,80h,00h,53h,4Bh,59h,4Bh,01h,78h,0C0h,77h	; 883C ....Bg..SKYK.x.w
	db 7Ch,79h,9Dh,5Fh,32h,7Bh	; 884C |y._2{
PILA:
	db 00h,0FFh,00h	; 8852 ...
FASES:
	db 0Eh,06h,0Eh,0Fh,00h,0Ah,10h,11h,12h,12h,13h,14h,15h,16h,17h,10h	; 8855 ................
	db 00h,01h,02h,03h,04h,05h,06h,07h,08h,09h,0Ah,0Ah,0Bh,0Bh,0Ch,0Dh	; 8865 ................
	db 0Fh,18h,19h,1Ah,1Bh,18h,1Ch,18h,1Dh,18h,1Eh,18h,1Fh,20h,21h,18h	; 8875 ............. !.
	db 11h,22h,1Eh,18h,0Fh,0Ch,0Dh,13h,01h,0Eh,0Fh,08h,23h,24h,24h,24h	; 8885 ."..........#$$$
	db 0Fh,00h,13h,12h,25h,01h,26h,27h,0Eh,01h,28h,00h,24h,24h,00h,03h	; 8895 ....%.&'..(.$$..
	db 29h,2Ah,2Bh,05h,25h,0Bh,14h,2Ch,2Ch,02h,06h,2Dh,2Eh,2Fh,18h,18h	; 88A5 )*+.%..,,..-./..
	db 30h,18h,31h,26h,27h,26h,0Ah,32h,0Bh,03h,05h,16h,33h,0Eh,0Eh,18h	; 88B5 0.1&'&.2....3...
	db 25h,0Eh,34h,31h,0Dh,34h,35h,36h,34h,31h,0Dh,34h,33h,0Eh,0Eh,0Eh	; 88C5 %.41.45641.43...
	db 25h,05h,15h,18h,37h,0Bh,38h,18h,35h,04h,2Bh,0Bh,28h,13h,32h,0Ah	; 88D5 %...7.8.5.+.(.2.
	db 39h,34h,27h,24h,30h,3Ah,3Bh,3Ch,19h,08h,33h,03h,05h,05h,05h,05h	; 88E5 94'$0:;<..3.....
	db 05h,19h,12h,0Dh,24h,24h,00h,35h,00h,28h,33h,37h,14h,17h,30h,1Dh	; 88F5 ....$$.5.(37..0.
	db 18h,03h,13h,44h,3Dh,3Eh,3Fh,05h,30h,40h,18h,40h,18h,24h,18h,40h	; 8905 ...D=>?.0@.@.$.@
	db 18h,41h,42h,43h,18h,22h,19h,00h,15h,16h,17h,05h,29h,2Bh,32h,0Bh	; 8915 .ABC."......)+2.
	db 02h,06h,2Dh,3Ah,30h,18h,45h,46h,18h,2Fh,18h,30h,18h,31h,2Ch,2Ch	; 8925 ..-:0.EF./.0.1,,
	db 14h,47h,48h,47h,48h,47h,48h,26h,03h,23h,49h,49h,49h,49h,40h,06h	; 8935 .GHGHGH&.#IIII@.
	db 37h,38h,0Bh,3Ah,2Ah,0Eh,0Eh,0Fh,08h,27h,07h,31h,0Ch,27h,0Fh,12h	; 8945 78.:*....'.1.'..
	db 26h,35h,04h,0Dh,15h,18h,4Dh,40h,40h,05h,37h,0Bh,38h,39h,39h,16h	; 8955 &5....M@@.7.899.
	db 23h,30h,18h,49h,49h,4Ah,05h,3Ah,01h,00h,18h,18h,47h,3Ah,06h,4Bh	; 8965 #0.IIJ.:....G:.K
	db 06h,4Bh,06h,4Bh,06h,4Bh,06h,38h,03h,04h,05h,0Bh,40h,04h,05h,40h	; 8975 .K.K.K.8....@..@
	db 19h,05h,18h,19h,08h,33h,0Eh,34h,35h,36h,12h,25h,1Bh,18h,18h,1Eh	; 8985 .....3.456.%....
	db 18h,18h,37h,4Bh,2Ch,33h,0Dh,0Eh,0Eh,0Eh,0Eh,25h,34h,1Dh,4Ah,05h	; 8995 ..7K,3.....%4.J.
	db 23h,49h,24h,49h,49h,30h,18h,46h,4Bh,2Dh,2Fh,18h,40h,06h,4Ch,18h	; 89A5 #I$II0.FK-/.@.L.
	db 18h,18h,4Bh,2Dh,48h,06h,0Bh,06h,0Bh,06h,48h,14h,12h,12h,12h,00h	; 89B5 ..K-H.....H.....
	db 0Ah,0Ah,16h,29h,2Ah,2Bh,40h,19h,34h,3Ah,0Eh,00h,35h,0Bh,37h,0Bh	; 89C5 ...)*+@.4:..5.7.
	db 14h,3Ah,37h,38h,18h,37h,38h,18h,37h,38h,18h,4Dh,4Eh,18h,4Fh,4Fh	; 89D5 .:78.78.78.MN.OO
	db 30h,1Fh,20h,21h,18h,14h,0Dh,12h,25h,0Eh,0Eh,01h,28h,00h,16h,00h	; 89E5 0. !....%...(...
	db 00h,27h,50h,0Eh,0Eh,0Fh,35h,00h,25h,00h,15h,51h,51h,51h,51h,51h	; 89F5 .'P...5.%..QQQQQ
	db 51h,34h,3Ah,26h,06h,52h,53h,00h,02h,18h,18h,40h,18h,18h,03h,3Ah	; 8A05 Q4:&.RS....@...:
	db 19h,37h,52h,37h,38h,0Bh,52h,19h,4Dh,4Eh,53h,00h,53h,37h,4Bh,06h	; 8A15 .7R78.R.MNS.S7K.
	db 00h,40h,40h,47h,48h,47h,06h,52h,05h,40h,14h,00h,0Eh,00h,0Eh,00h	; 8A25 .@@GHG.R.@......
	db 39h,0Bh,0Ah,12h,12h,12h,13h,12h,12h,13h,09h,39h,00h,00h,00h,16h	; 8A35 9..........9....
	db 18h,19h,00h,54h,55h,19h,00h,54h,55h,19h,00h,54h,55h,19h,00h,54h	; 8A45 ...TU..TU..TU..T
	db 55h,30h,18h,18h,18h,22h,14h,12h,56h,56h,36h,56h,12h,56h,56h,35h	; 8A55 U0..."..VV6V.VV5
	db 56h,0Ch,0Dh,36h,56h,08h,56h,56h,35h,56h,0Fh,19h,51h,2Ch,02h,18h	; 8A65 V..6V.VV5V..Q,..
	db 18h,1Ch,37h,57h,4Bh,18h,1Dh,40h,1Eh,40h,1Eh,40h,1Eh,18h,18h,12h	; 8A75 ..7WK..@.@.@....
	db 0Eh,58h,12h,0Eh,58h,14h,59h,59h,59h,59h,59h,00h,5Ah,53h,46h,4Ch	; 8A85 .X..X.YYYYY.ZSFL
	db 4Bh,30h,38h,0Ah,0Ah,37h,10h,4Bh,4Ch,00h,14h,5Bh,5Bh,5Bh,5Bh,5Bh	; 8A95 K08..7.KL..[[[[[
	db 5Bh,5Bh,5Bh,1Eh,1Eh,1Eh,5Bh,5Bh,5Bh,5Bh,5Bh,5Bh,5Bh,5Bh,5Bh,14h	; 8AA5 [[[...[[[[[[[[[.
	db 19h,3Eh,3Eh,3Eh,3Fh,5Bh,3Eh,3Eh,3Fh,5Bh,0Eh,12h,28h,18h,01h,00h	; 8AB5 .>>>?[>>?[..(...
	db 5Ch,5Ch,5Ch,5Ch,19h,33h,3Eh,12h,00h,5Dh,25h,56h,0Dh,12h,0Fh,56h	; 8AC5 \\\\.3>..]%V...V
	db 5Dh,00h,0Bh,00h,28h,33h,00h,36h,3Ch,12h,25h,08h,0Eh,00h,19h,18h	; 8AD5 ]...(3.6<.%.....
	db 19h,00h,1Bh,18h,18h,18h,30h,18h,2Fh,18h,18h,4Ah,26h,27h,58h,0Dh	; 8AE5 ......0./..J&'X.
	db 3Eh,12h,01h,0Fh,0Dh,5Ch,26h,16h,19h,12h,0Eh,0Eh,0Eh,0Eh,0Eh,00h	; 8AF5 >....\&.........
	db 0Ah,0Ah,12h,0Eh,0Eh,0Eh,0Eh,0Eh,00h,39h,39h,12h,0Eh,0Eh,0Eh,0Eh	; 8B05 .........99.....
	db 0Eh,00h,1Ah,58h,12h,01h,01h,12h,0Fh,34h,24h,24h,59h,32h,0Bh,1Eh	; 8B15 ...X.....4$$Y2..
	db 1Eh,1Ah,48h,00h,00h,52h,30h,18h,57h,53h,53h,3Ah,40h,0Fh,00h,00h	; 8B25 ..H..R0.WSS:@...
	db 00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,1Bh,58h,58h	; 8B35 ..............XX
	db 58h,0Bh,00h,38h,23h,49h,49h,24h,24h,40h,57h,57h,18h,18h,06h,4Bh	; 8B45 X..8#II$$@WW...K
	db 06h,4Bh,06h,4Bh,06h,18h,18h,52h,00h,18h,00h,00h,0Bh,14h,29h,2Bh	; 8B55 .K.K...R......)+
	db 3Ah,30h,18h,18h,18h,18h,4Ah,40h,19h,19h,04h,04h,05h,18h,40h,00h	; 8B65 :0....J@......@.
	db 00h,00h,19h,08h,07h,5Bh,56h,0Dh,0Ch,27h,26h,0Eh,56h,56h,36h,39h	; 8B75 .....[V..'&.VV69
	db 39h,22h,57h,18h,06h,52h,37h,0Bh,59h,59h,0Bh,59h,16h,5Bh,00h,08h	; 8B85 9"W..R7.YY.Y.[..
	db 01h,01h,01h,01h,01h,01h,01h,01h,01h,01h,0Dh,00h,39h,12h,00h,0Fh	; 8B95 ............9...
	db 0Fh,0Fh,0Fh,1Dh,12h,13h,01h,08h,0Dh,2Ch,5Ch,0Ch,3Ah,16h,30h,46h	; 8BA5 .........,\.:.0F
	db 2Dh,2Eh,03h,19h,24h,24h,57h,4Bh,0Ah,0Ah,12h,0Fh,00h,00h,19h,54h	; 8BB5 -...$$WK.......T
	db 28h,17h,18h,22h,5Eh,60h,5Fh,18h,4Dh,4Eh,18h,59h,57h,18h,18h,59h	; 8BC5 (.."^`_.MN.YW..Y
	db 57h,18h,61h,62h,18h,37h,52h,18h,3Ah,00h,00h,00h,00h,00h,00h,00h	; 8BD5 W.ab.7R.:.......
	db 00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h	; 8BE5 ................
	db 00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h	; 8BF5 ................
	db 00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h	; 8C05 ................
	db 00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h	; 8C15 ................
	db 00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h	; 8C25 ................
	db 00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h	; 8C35 ................
	db 00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h	; 8C45 ................
	db 00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h	; 8C55 ................
	db 00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h	; 8C65 ................
	db 00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h	; 8C75 ................
	db 00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h	; 8C85 ................
	db 00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h	; 8C95 ................
	db 00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h	; 8CA5 ................
	db 00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h	; 8CB5 ................
	db 00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h	; 8CC5 ................
	db 00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h	; 8CD5 ................
	db 00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h	; 8CE5 ................
	db 00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h	; 8CF5 ................
BLOQUES:
	db 01h,01h,01h,01h,01h,01h,01h,01h,01h,01h,01h,01h,01h,01h,01h,01h	; 8D05 ................
	db 0Bh,0Bh,01h,01h,01h,01h,01h,01h,0Bh,0Bh,01h,01h,01h,01h,0Bh,01h	; 8D15 ................
	db 01h,1Eh,01h,1Ch,01h,20h,0Bh,01h,01h,01h,01h,1Eh,1Ch,1Dh,1Dh,1Eh	; 8D25 ..... ..........
	db 1Ch,01h,1Eh,1Ch,1Dh,1Eh,01h,1Dh,1Eh,1Ch,1Dh,01h,01h,01h,01h,0Bh	; 8D35 ................
	db 01h,01h,1Ch,01h,1Eh,1Dh,1Eh,1Dh,1Ch,1Eh,01h,1Ch,01h,01h,01h,1Eh	; 8D45 ................
	db 1Ch,1Dh,1Dh,1Ch,01h,01h,1Dh,01h,1Eh,1Ch,1Dh,1Ch,1Eh,1Dh,1Ch,01h	; 8D55 ................
	db 01h,01h,0Bh,0Bh,01h,01h,01h,01h,1Fh,1Fh,01h,01h,01h,0Bh,0Bh,0Bh	; 8D65 ................
	db 01h,01h,01h,01h,0Bh,01h,0Bh,01h,0Bh,01h,0Bh,01h,17h,01h,01h,01h	; 8D75 ................
	db 01h,01h,1Dh,1Ch,1Ch,1Eh,01h,01h,15h,01h,01h,01h,1Eh,1Ch,22h,22h	; 8D85 ..............""
	db 1Dh,1Ch,1Eh,1Ch,1Dh,1Eh,21h,21h,1Eh,1Dh,01h,01h,01h,01h,1Dh,1Ch	; 8D95 ......!!........
	db 01h,01h,1Eh,1Dh,01h,01h,01h,01h,01h,01h,01h,01h,01h,01h,28h,0Bh	; 8DA5 ..............(.
	db 01h,01h,27h,27h,27h,27h,01h,01h,16h,01h,0Bh,01h,0Bh,0Bh,0Bh,01h	; 8DB5 ..''''..........
	db 27h,01h,27h,01h,01h,01h,0Bh,0Bh,01h,01h,0Bh,0Bh,01h,01h,0Bh,0Bh	; 8DC5 '.'.............
	db 01h,01h,01h,01h,0Bh,0Bh,01h,0Bh,01h,0Bh,01h,0Bh,01h,0Bh,01h,01h	; 8DD5 ................
	db 1Eh,1Ch,27h,1Dh,1Ch,1Eh,1Dh,1Ch,1Eh,1Dh,21h,21h,1Eh,1Ch,1Ch,1Eh	; 8DE5 ..'.......!!....
	db 01h,01h,1Ch,1Dh,1Eh,1Ch,1Dh,1Eh,01h,01h,1Eh,1Dh,01h,01h,01h,0Bh	; 8DF5 ................
	db 01h,01h,01h,0Bh,01h,01h,01h,0Bh,01h,01h,01h,01h,01h,0Bh,15h,01h	; 8E05 ................
	db 01h,0Bh,01h,01h,01h,0Bh,01h,01h,01h,01h,01h,1Eh,1Ch,01h,1Dh,27h	; 8E15 ...............'
	db 1Eh,01h,01h,1Ch,01h,01h,1Ch,01h,01h,01h,01h,1Eh,27h,1Dh,01h,1Ch	; 8E25 ............'...
	db 01h,01h,1Dh,01h,1Fh,01h,1Fh,01h,1Ch,1Dh,1Ah,1Ch,1Eh,1Eh,1Fh,01h	; 8E35 ................
	db 1Fh,01h,1Dh,1Ch,01h,1Dh,01h,01h,27h,27h,01h,01h,01h,1Ch,1Eh,1Dh	; 8E45 ........''......
	db 1Eh,1Dh,1Ch,1Eh,1Eh,1Ch,1Dh,1Eh,1Ch,1Dh,1Dh,1Ch,1Eh,1Dh,1Ch,1Dh	; 8E55 ................
	db 1Dh,01h,01h,01h,01h,01h,01h,01h,1Eh,01h,1Dh,1Ch,01h,01h,01h,0Bh	; 8E65 ................
	db 01h,01h,01h,01h,01h,01h,01h,01h,01h,01h,01h,1Ch,01h,01h,01h,1Dh	; 8E75 ................
	db 1Eh,1Ch,01h,1Dh,01h,01h,20h,1Ch,1Ch,1Dh,1Eh,1Ch,1Dh,1Eh,01h,01h	; 8E85 ...... .........
	db 01h,28h,1Ch,1Dh,1Eh,1Ch,1Eh,1Dh,1Ch,1Eh,1Dh,1Ch,27h,27h,27h,27h	; 8E95 .(..........''''
	db 1Ch,1Eh,1Dh,1Ch,1Eh,1Ch,1Dh,1Eh,1Ch,1Dh,01h,01h,01h,01h,1Eh,1Ch	; 8EA5 ................
	db 1Dh,1Eh,1Ch,01h,01h,01h,01h,0Bh,01h,01h,01h,01h,1Dh,01h,1Eh,01h	; 8EB5 ................
	db 01h,01h,01h,01h,01h,01h,01h,01h,1Ch,1Dh,01h,01h,1Dh,01h,1Eh,1Ch	; 8EC5 ................
	db 01h,1Dh,0Bh,01h,01h,01h,1Dh,01h,01h,01h,1Ch,01h,18h,1Ch,1Fh,1Dh	; 8ED5 ................
	db 1Fh,1Eh,1Fh,20h,1Fh,1Ch,1Fh,1Dh,19h,1Eh,1Dh,1Ch,1Eh,1Dh,1Ch,1Eh	; 8EE5 ... ............
	db 28h,1Eh,1Dh,1Ch,1Eh,1Dh,1Ch,1Eh,1Eh,1Dh,1Ch,1Eh,1Dh,1Ch,27h,27h	; 8EF5 (.............''
	db 1Ch,1Dh,1Ch,1Eh,1Dh,1Ch,01h,01h,01h,0Bh,01h,0Bh,0Bh,0Bh,01h,01h	; 8F05 ................
	db 0Bh,0Bh,26h,01h,01h,01h,0Bh,01h,0Bh,01h,0Bh,01h,0Bh,01h,0Bh,01h	; 8F15 ..&.............
	db 0Bh,01h,0Bh,01h,0Bh,01h,0Bh,01h,0Bh,01h,0Bh,01h,01h,01h,01h,01h	; 8F25 ................
	db 01h,01h,0Bh,0Bh,01h,0Bh,1Bh,0Bh,01h,0Bh,0Bh,0Bh,01h,01h,0Bh,0Bh	; 8F35 ................
	db 0Bh,01h,0Bh,1Eh,1Fh,01h,0Bh,1Dh,0Bh,01h,0Bh,0Bh,0Bh,0Bh,01h,01h	; 8F45 ................
	db 1Ch,1Fh,01h,01h,1Fh,1Dh,01h,01h,0Bh,0Bh,0Bh,0Bh,01h,0Bh,1Dh,0Bh	; 8F55 ................
	db 01h,1Fh,1Ch,0Bh,01h,0Bh,0Bh,0Bh,01h,1Fh,1Fh,01h,01h,1Fh,1Fh,01h	; 8F65 ................
	db 01h,1Fh,1Fh,01h,01h,1Fh,01h,01h,01h,1Eh,1Fh,1Dh,1Fh,1Ch,1Dh,1Eh	; 8F75 ................
	db 01h,1Ch,01h,1Dh,1Fh,1Fh,1Ch,1Dh,01h,01h,01h,01h,1Eh,1Ch,1Fh,1Fh	; 8F85 ................
	db 1Ch,1Dh,01h,01h,1Ch,01h,1Eh,1Fh,1Ch,1Fh,1Ch,01h,01h,01h,1Eh,1Dh	; 8F95 ................
	db 1Dh,1Ch,1Eh,1Dh,1Ch,1Eh,20h,1Dh,1Eh,1Ch,1Dh,1Eh,1Ch,1Dh,1Eh,01h	; 8FA5 ...... .........
	db 01h,01h,0Bh,01h,0Bh,01h,0Bh,0Bh,27h,27h,1Ch,27h,1Ch,01h,01h,01h	; 8FB5 ........''.'....
	db 01h,1Eh,01h,19h,01h,1Ch,01h,01h,1Dh,01h,26h,01h,01h,01h,01h,01h	; 8FC5 ..........&.....
	db 0Bh,0Bh,01h,01h,01h,01h,01h,01h,01h,01h,01h,01h,01h,01h,0Bh,0Bh	; 8FD5 ................
	db 01h,01h,28h,01h,01h,01h,0Bh,01h,01h,01h,0Bh,01h,0Bh,0Bh,01h,0Bh	; 8FE5 ..(.............
	db 01h,0Bh,01h,0Bh,0Bh,01h,0Bh,01h,0Bh,01h,0Bh,0Bh,01h,0Bh,01h,01h	; 8FF5 ................
	db 01h,0Bh,1Eh,1Dh,01h,01h,01h,1Ch,01h,1Dh,01h,1Eh,01h,01h,1Ch,1Dh	; 9005 ................
	db 1Ch,1Dh,01h,01h,1Dh,01h,1Ch,01h,1Eh,01h,01h,01h,1Dh,1Ch,1Ch,1Dh	; 9015 ................
	db 21h,21h,1Dh,1Eh,1Ch,1Dh,1Eh,1Ch,22h,22h,1Dh,1Ch,27h,27h,27h,27h	; 9025 !!......""..''''
	db 27h,27h,1Ch,1Dh,27h,27h,27h,27h,27h,27h,27h,27h,1Ch,19h,1Dh,27h	; 9035 ''..''''''''...'
	db 1Eh,1Ch,27h,1Dh,27h,1Eh,27h,27h,01h,27h,1Ch,27h,1Dh,27h,1Dh,1Eh	; 9045 ..'.'.''.'.'.'..
	db 27h,27h,20h,27h,27h,27h,0Bh,0Bh,1Eh,01h,1Fh,01h,0Bh,01h,1Fh,01h	; 9055 '' '''..........
	db 1Dh,01h,0Bh,0Bh,0Bh,0Bh,01h,01h,01h,0Bh,0Bh,0Bh,01h,0Bh,01h,01h	; 9065 ................
	db 0Bh,0Bh,1Eh,1Ch,01h,1Dh,01h,01h,0Bh,01h,01h,01h,01h,1Dh,1Ch,1Eh	; 9075 ................
	db 1Dh,1Ch,1Eh,1Dh,1Ch,1Eh,01h,01h,1Ch,1Dh,1Ch,1Eh,1Ch,1Dh,1Ch,1Dh	; 9085 ................
	db 1Fh,1Ch,1Dh,01h,01h,27h,01h,01h,1Ch,01h,1Eh,1Dh,1Eh,1Ch,1Ch,1Dh	; 9095 .....'..........
	db 01h,01h,01h,01h,01h,01h,1Ch,1Dh,01h,01h,1Eh,1Ch,1Dh,1Fh,01h,1Dh	; 90A5 ................
	db 27h,01h,01h,01h,01h,1Ch,1Dh,1Eh,1Eh,1Ch,1Dh,1Eh,1Ch,1Fh,1Fh,0Bh	; 90B5 '...............
	db 1Dh,1Fh,1Ch,1Ch,1Dh,1Eh,1Eh,27h,1Ch,01h,1Dh,27h,1Ch,1Dh,01h,27h	; 90C5 .......'...'...'
	db 1Dh,01h,1Ch,27h,1Ch,1Dh,1Eh,1Ch,01h,27h,1Ch,01h,1Dh,1Ch,27h,1Dh	; 90D5 ...'.....'....'.
	db 1Eh,1Ch,01h,01h,01h,1Dh,01h,1Ch,01h,1Dh,01h,1Eh,01h,1Ch,01h,1Dh	; 90E5 ................
	db 01h,1Ch,01h,1Dh,01h,1Eh,01h,1Ch,01h,1Dh,01h,1Eh,01h,01h,1Ch,1Dh	; 90F5 ................
	db 1Eh,1Ch,1Dh,1Eh,27h,1Ch,1Dh,1Eh,1Ch,1Dh,1Eh,1Ch,1Dh,27h,27h,27h	; 9105 ....'........'''
	db 27h,27h,1Ch,01h,27h,27h,27h,27h,1Dh,27h,1Ch,01h,01h,01h,1Dh,1Eh	; 9115 ''..''''.'......
	db 1Ch,1Dh,1Eh,1Ch,01h,01h,1Dh,01h,1Eh,1Ch,1Dh,01h,1Ch,01h,1Dh,01h	; 9125 ................
	db 1Ch,01h,01h,01h,1Dh,1Ch,1Dh,1Dh,01h,1Ch,01h,1Dh,01h,01h,01h,1Ch	; 9135 ................
	db 01h,1Dh,1Eh,1Ch,1Dh,1Ch,1Eh,01h,1Ch,01h,01h,01h,1Dh,01h,1Ch,01h	; 9145 ................
	db 1Dh,1Eh,1Dh,1Ch,01h,1Eh,01h,1Ch,01h,1Dh,1Ch,1Eh,01h,1Ch,1Dh,1Eh	; 9155 ................
	db 0Bh,01h,0Bh,01h,0Bh,01h,0Bh,0Bh,01h,01h,0Bh,0Bh,01h,01h,27h,01h	; 9165 ..............'.
	db 28h,27h,27h,01h,0Bh,0Bh,01h,01h,1Eh,0Bh,01h,01h,1Ch,1Dh,01h,1Eh	; 9175 (''.............
	db 01h,01h,1Ch,01h,01h,01h,01h,1Dh,1Eh,1Ch,1Dh,1Ch,1Eh,1Dh,01h,01h	; 9185 ................
	db 1Ch,1Eh,01h,01h,1Dh,1Ch,1Eh,1Dh,01h,1Dh,01h,01h,01h,01h,01h,01h	; 9195 ................
	db 01h,01h,01h,01h,01h,1Eh,1Ch,1Eh,1Dh,1Ch,01h,1Dh,01h,1Eh,01h,1Ch	; 91A5 ................
	db 1Dh,1Eh,1Dh,1Ch,01h,01h,01h,01h,01h,01h,0Bh,0Bh,01h,01h,01h,01h	; 91B5 ................
	db 01h,01h,1Eh,1Ch,01h,01h,1Dh,1Eh,20h,1Ch,1Dh,1Eh,01h,01h,1Ch,1Eh	; 91C5 ........ .......
	db 01h,01h,01h,0Bh,01h,0Bh,0Bh,0Bh,01h,0Bh,01h,0Bh,01h,01h,1Ch,1Dh	; 91D5 ................
	db 01h,01h,01h,1Eh,01h,01h,01h,1Ch,01h,01h,1Ch,1Dh,1Ch,1Dh,01h,01h	; 91E5 ................
	db 1Dh,1Eh,20h,1Ch,1Dh,1Eh,01h,01h,1Eh,1Dh,0Bh,0Bh,0Bh,0Bh,0Bh,0Bh	; 91F5 .. .............
	db 0Bh,0Bh,01h,01h,0Bh,0Bh,0Bh,0Bh,1Fh,01h,1Fh,01h,1Fh,01h,1Fh,01h	; 9205 ................
	db 1Fh,01h,1Fh,01h,1Fh,01h,01h,0Bh,01h,0Bh,01h,0Bh,01h,0Bh,01h,0Bh	; 9215 ................
	db 01h,0Bh,01h,0Bh,1Ch,1Dh,1Eh,01h,1Ch,1Dh,1Eh,1Ch,1Dh,1Eh,1Ch,1Dh	; 9225 ................
	db 1Eh,1Ch,1Dh,1Ch,01h,01h,1Eh,1Dh,1Ch,1Eh,1Dh,1Ch,1Eh,1Dh,1Ch,1Eh	; 9235 ................
	db 1Eh,1Ch,01h,01h,1Dh,01h,1Eh,01h,1Ch,01h,1Dh,01h,1Eh,1Ch,1Dh,1Ch	; 9245 ................
	db 01h,1Eh,01h,01h,01h,01h,01h,1Eh,01h,1Ch,1Dh,1Eh,1Eh,1Ch,1Dh,01h	; 9255 ................
	db 1Ch,01h,01h,01h,01h,01h,1Dh,01h,1Ch,1Eh,00h,00h,00h,00h,00h,00h	; 9265 ................
	db 00h,00h,00h,00h,00h,00h,00h	; 9275 .......
D_927C:
	db 0FEh,00h,0FCh,01h,0FCh,01h,0F8h,02h,0F8h,02h,0F0h,04h,0E0h,0Fh,0E0h,0Dh	; 927C ................
	db 0E0h,07h,0C0h,18h,80h,33h,00h,67h,00h,60h,00h,67h,80h,33h,0C0h,1Ah	; 928C .....3.g.`.g.3..
	db 0E0h,0Dh,0F0h,01h,0FCh,01h,0FEh,00h,0FEh,00h,0FEh,00h,0FFh,00h,0FFh,00h	; 929C ................
	db 0AFh,00h,07h,50h,07h,50h,0Fh,0A0h,0Fh,0A0h,0Fh,40h,07h,0B0h,00h,0E0h	; 92AC ...P.P.....@....
	db 00h,0Fh,00h,0B6h,00h,8Dh,00h,0F0h,00h,0FFh,00h,00h,00h,83h,00h,45h	; 92BC ...............E
	db 00h,44h,00h,28h,00h,28h,00h,90h,00h,0A9h,00h,0C6h,00h,7Fh,80h,00h	; 92CC .D.(.(..........
	db 0FFh,00h,0FFh,00h,0FFh,00h,0FFh,00h,0FFh,00h,0C7h,00h,83h,38h,01h,0Ch	; 92DC .............8..
	db 00h,0E6h,08h,0E2h,00h,86h,00h,66h,01h,8Ch,01h,6Ch,03h,0E8h,03h,0C8h	; 92EC .......f...l....
	db 07h,0C0h,07h,50h,07h,50h,07h,90h,07h,10h,0Fh,20h,1Fh,0C0h,3Fh,00h	; 92FC ...P.P..... ..?.
	db 0FFh,00h,0FFh,00h,0FFh,00h,0FFh,00h,0FFh,00h,0E3h,00h,0C1h,1Ch,80h,30h	; 930C ...............0
	db 00h,67h,10h,47h,00h,61h,00h,66h,80h,31h,80h,36h,0C0h,17h,0C0h,12h	; 931C .g.G.a.f.1.6....
	db 0E0h,02h,0E0h,09h,0E0h,09h,0E0h,08h,0E0h,09h,0F0h,06h,0F8h,03h,0FCh,00h	; 932C ................
	db 0FFh,00h,0FAh,00h,0F0h,05h,0E0h,08h,0F0h,05h,0F0h,02h,0E0h,0Dh,00h,07h	; 933C ................
	db 00h,0F0h,00h,6Dh,00h,0B1h,00h,0Fh,00h,0FFh,00h,00h,00h,1Fh,00h,2Fh	; 934C ...m.........../
	db 00h,26h,00h,42h,00h,42h,00h,85h,00h,49h,00h,31h,00h,0FEh,01h,00h	; 935C .&.B.B...I.1....
	db 0FFh,00h,7Fh,00h,3Fh,80h,1Fh,40h,1Fh,40h,0Fh,20h,07h,0F0h,07h,0B0h	; 936C ....?..@.@. ....
	db 07h,0E0h,03h,18h,01h,0CCh,00h,0E6h,10h,06h,00h,86h,01h,4Ch,03h,58h	; 937C .............L.X
	db 07h,0B0h,0Fh,80h,3Fh,80h,7Fh,00h,7Fh,00h,7Fh,00h,0FFh,00h,0FFh,00h	; 938C ....?...........
	db 0FFh,00h,0FFh,00h,0FFh,00h,0FFh,00h,0FCh,00h,0E0h,03h,0C0h,1Fh,80h,23h	; 939C ...............#
	db 80h,26h,00h,4Fh,00h,4Dh,00h,4Fh,00h,7Bh,80h,1Eh,80h,3Ah,80h,3Eh	; 93AC .&.O.M.O.{...:.>
	db 80h,2Ch,80h,3Ch,0C0h,19h,0E0h,02h,0FDh,00h,0FFh,00h,0FFh,00h,0FFh,00h	; 93BC .,.<............
	db 0FFh,00h,0FFh,00h,0FFh,00h,0FFh,00h,7Fh,00h,2Ah,80h,00h,95h,00h,0BFh	; 93CC ..........*.....
	db 00h,0AAh,00h,0AAh,00h,2Ah,00h,2Ah,00h,2Ah,00h,4Ah,00h,4Ah,00h,49h	; 93DC .....*.*.*.J.J.I
	db 00h,49h,00h,49h,00h,0CBh,00h,0BDh,02h,48h,0B7h,00h,0FFh,00h,0FFh,00h	; 93EC .I.I.....H......
	db 0FFh,00h,0FFh,00h,0FFh,00h,0CFh,00h,87h,30h,03h,60h,01h,7Ch,00h,0B2h	; 93FC .........0.`.|..
	db 00h,0B2h,00h,0B2h,00h,0BAh,00h,0BAh,00h,0BEh,01h,5Ch,01h,5Ch,00h,5Eh	; 940C ...........\.\.^
	db 00h,5Eh,01h,4Ch,01h,4Ch,03h,68h,17h,80h,7Fh,00h,0FFh,00h,0FFh,00h	; 941C .^.L.L.h........
	db 0FFh,00h,0FFh,00h,0FFh,00h,0FFh,00h,0FCh,00h,0F0h,03h,0E0h,0Fh,0C0h,17h	; 942C ................
	db 0C0h,17h,80h,26h,80h,27h,80h,27h,80h,26h,0C0h,17h,0C0h,17h,0E0h,0Eh	; 943C ...&.'.'.&......
	db 0F0h,07h,0F0h,07h,0F0h,06h,0F0h,07h,0F0h,06h,0F8h,03h,0FCh,00h,0FFh,00h	; 944C ................
	db 0FFh,00h,0FFh,00h,0FFh,00h,0FFh,00h,7Fh,00h,2Ah,80h,00h,95h,00h,0BFh	; 945C ..........*.....
	db 00h,0BFh,00h,0AAh,00h,0AAh,00h,0AAh,00h,0AAh,00h,0AAh,00h,0AAh,00h,0AAh	; 946C ................
	db 00h,0AAh,00h,0AAh,00h,0AAh,00h,0BFh,00h,0BFh,00h,95h,6Ah,00h,0FFh,00h	; 947C ............j...
	db 0FFh,00h,0FFh,00h,0FFh,00h,0FFh,00h,0CFh,00h,83h,30h,01h,3Ch,00h,0BAh	; 948C ...........0.<..
	db 00h,0BAh,00h,0BAh,00h,0BAh,00h,0BAh,00h,0BAh,00h,0BAh,00h,0BAh,00h,0BAh	; 949C ................
	db 01h,0BCh,03h,0B8h,03h,0B8h,03h,0B8h,03h,0B8h,07h,30h,0CFh,00h,0FFh,00h	; 94AC ...........0....
	db 0FEh,00h,0FCh,01h,0F8h,03h,0F0h,04h,0F0h,00h,0E0h,08h,0C0h,1Ch,80h,3Fh	; 94BC ...............?
	db 80h,3Dh,00h,7Dh,00h,7Bh,00h,7Bh,00h,78h,00h,7Eh,80h,3Ch,80h,3Fh	; 94CC .=.}.{.{.x.~.<.?
	db 0C0h,1Eh,0E0h,0Fh,0F0h,03h,0FCh,00h,0FFh,00h,0FFh,00h,0FFh,00h,0FFh,00h	; 94DC ................
	db 11h,00h,00h,0EEh,00h,0DFh,00h,0A7h,00h,03h,00h,03h,00h,46h,00h,0E1h	; 94EC .............F..
	db 00h,0FFh,00h,0FFh,00h,0FFh,00h,0FDh,00h,0Eh,00h,02h,00h,07h,00h,0FEh	; 94FC ................
	db 00h,70h,00h,01h,00h,0FEh,00h,00h,80h,00h,00h,00h,00h,00h,80h,00h	; 950C .p..............
	db 0FFh,00h,0FFh,00h,7Fh,00h,3Fh,80h,1Fh,80h,0Fh,60h,07h,0D0h,03h,88h	; 951C ......?....`....
	db 03h,0C8h,01h,0C4h,01h,0C4h,01h,0C4h,01h,84h,03h,88h,03h,88h,07h,10h	; 952C ................
	db 0Fh,60h,1Fh,80h,7Fh,00h,3Fh,00h,0Fh,00h,07h,00h,07h,00h,0Fh,00h	; 953C .`....?.........
	db 0FFh,00h,0FFh,00h,0FFh,00h,0FFh,00h,0FFh,00h,0FFh,00h,0FFh,00h,0FEh,00h	; 954C ................
	db 0FCh,01h,0F8h,03h,0F0h,04h,0F0h,00h,0E0h,08h,0C0h,1Ch,80h,3Fh,80h,3Dh	; 955C .............?.=
	db 00h,7Dh,00h,7Bh,00h,7Bh,00h,78h,00h,7Fh,80h,3Eh,0C0h,0Fh,0F0h,00h	; 956C .}.{.{.x...>....
	db 0FFh,00h,0FFh,00h,0FFh,00h,0FFh,00h,0FFh,00h,0FFh,00h,0FFh,00h,11h,00h	; 957C ................
	db 00h,0EEh,00h,0DFh,00h,0A7h,00h,03h,00h,03h,00h,46h,00h,0E1h,00h,0FFh	; 958C ...........F....
	db 00h,0FFh,00h,0FFh,00h,0FDh,00h,0Eh,00h,0F2h,00h,3Fh,00h,0FFh,00h,00h	; 959C ...........?....
	db 0FFh,00h,0FFh,00h,0FFh,00h,0FFh,00h,0FFh,00h,0FFh,00h,0FFh,00h,0FFh,00h	; 95AC ................
	db 0FFh,00h,7Fh,00h,1Fh,80h,0Fh,0A0h,07h,70h,03h,0C8h,01h,0C4h,01h,0E4h	; 95BC .........p......
	db 00h,0E2h,00h,0E2h,00h,0C2h,00h,0C2h,00h,0C2h,01h,0BCh,03h,0C0h,3Fh,00h	; 95CC ..............?.
	db 0FFh,00h,0FEh,00h,0F8h,01h,0F0h,06h,0E0h,08h,0E0h,08h,0E0h,08h,0E0h,09h	; 95DC ................
	db 0F0h,05h,0F0h,04h,0F0h,04h,0F8h,02h,0F8h,02h,0FCh,01h,0F8h,02h,0F0h,05h	; 95EC ................
	db 0F0h,05h,0F0h,05h,0E0h,09h,0E0h,0Eh,0F0h,01h,0FCh,01h,0FCh,01h,0FEh,00h	; 95FC ................
	db 0FFh,00h,3Fh,00h,13h,0C0h,01h,2Ch,00h,14h,00h,15h,00h,15h,00h,56h	; 960C ..?....,.......V
	db 00h,4Bh,00h,0Bh,00h,0Bh,00h,1Fh,00h,3Ch,00h,73h,00h,0FFh,00h,0FBh	; 961C .K.......<.s....
	db 00h,0FBh,00h,0F7h,00h,0F9h,00h,06h,00h,57h,00h,0D8h,00h,0FFh,00h,00h	; 962C .........W......
	db 0FFh,00h,0FFh,00h,0FFh,00h,0FFh,00h,0CFh,00h,07h,30h,0Fh,0E0h,0Fh,0E0h	; 963C ...........0....
	db 1Fh,0C0h,3Fh,80h,7Fh,00h,7Fh,00h,0FFh,00h,7Fh,00h,3Fh,80h,3Fh,80h	; 964C ..?.........?.?.
	db 1Fh,0C0h,1Fh,0C0h,3Fh,80h,1Fh,00h,0Fh,0A0h,0Fh,60h,0Fh,0E0h,1Fh,00h	; 965C ....?......`....
	db 0FEh,00h,0F8h,01h,0F0h,06h,0E0h,08h,0E0h,08h,0E0h,08h,0E0h,09h,0F0h,05h	; 966C ................
	db 0F0h,04h,0F0h,04h,0F8h,02h,0F8h,02h,0FCh,01h,0F8h,02h,0FCh,01h,0FCh,01h	; 967C ................
	db 0F8h,03h,0F8h,03h,0FCh,00h,0FCh,01h,0F8h,03h,0F8h,03h,0F8h,03h,0FCh,00h	; 968C ................
	db 3Fh,00h,13h,0C0h,01h,2Ch,00h,14h,00h,15h,00h,15h,00h,56h,00h,4Bh	; 969C ?....,.......V.K
	db 00h,0Bh,00h,0Bh,00h,1Fh,00h,3Ch,00h,73h,00h,0FFh,00h,0FBh,00h,0E7h	; 96AC .......<.s......
	db 00h,0DFh,00h,0E6h,00h,18h,00h,5Eh,00h,0A1h,00h,0FFh,00h,0FFh,00h,00h	; 96BC .......^........
	db 0FFh,00h,0FFh,00h,0FFh,00h,0CFh,00h,07h,30h,0Fh,0E0h,0Fh,0E0h,1Fh,0C0h	; 96CC .........0......
	db 3Fh,80h,7Fh,00h,7Fh,00h,0FFh,00h,7Fh,00h,3Fh,80h,3Fh,80h,7Fh,00h	; 96DC ?.........?.?...
	db 7Fh,00h,7Fh,00h,3Fh,80h,3Fh,80h,3Fh,80h,3Fh,80h,7Fh,00h,0FFh,00h	; 96EC ....?.?.?.?.....
	db 0FFh,00h,0FFh,00h,0FFh,00h,0FFh,00h,0FFh,00h,0FFh,00h,0FFh,00h,0F8h,00h	; 96FC ................
	db 0E0h,07h,0C0h,1Fh,80h,3Fh,80h,00h,00h,7Fh,80h,3Fh,0C0h,1Fh,0E0h,07h	; 970C .....?.....?....
	db 0F8h,00h,0FFh,00h,0FFh,00h,0FFh,00h,0FFh,00h,0FFh,00h,0FFh,00h,0FFh,00h	; 971C ................
	db 0FFh,00h,0FFh,00h,0FFh,00h,0FFh,00h,0FFh,00h,0FFh,00h,0FFh,00h,3Fh,00h	; 972C ..............?.
	db 0Eh,0C0h,04h,0F1h,00h,0FBh,00h,06h,00h,0FDh,00h,0FBh,04h,0F1h,0Eh,0C0h	; 973C ................
	db 3Fh,00h,0FFh,00h,0FFh,00h,0FFh,00h,0FFh,00h,0FFh,00h,0FFh,00h,0FFh,00h	; 974C ?...............
	db 0FFh,00h,0FFh,00h,0FFh,00h,0FFh,00h,0FFh,00h,0FFh,00h,83h,00h,01h,7Ch	; 975C ...............|
	db 00h,0C6h,10h,82h,00h,0C6h,01h,0FCh,01h,00h,00h,0FEh,00h,82h,00h,0C6h	; 976C ................
	db 01h,7Ch,83h,00h,0FFh,00h,0FFh,00h,0FFh,00h,0FFh,00h,0FFh,00h,0FFh,00h	; 977C .|..............
	db 0FFh,00h,0FFh,00h,0FFh,00h,0F8h,00h,0F0h,07h,0F8h,03h,0FCh,01h,0FEh,00h	; 978C ................
	db 0FFh,00h,0FFh,00h,0FFh,00h,0FFh,00h,0FFh,00h,0FFh,00h,0FFh,00h,0FFh,00h	; 979C ................
	db 0FEh,00h,0FCh,01h,0F8h,03h,0F0h,07h,0F8h,00h,0FFh,00h,0FFh,00h,0FFh,00h	; 97AC ................
	db 0FFh,00h,0FFh,00h,0FFh,00h,7Fh,00h,0Fh,80h,06h,0F0h,02h,0F8h,00h,0F9h	; 97BC ................
	db 00h,7Bh,80h,3Bh,0C0h,1Ah,0E0h,06h,0E0h,0Ch,0C0h,1Dh,80h,3Dh,00h,7Bh	; 97CC .{.;.........=.{
	db 00h,0F9h,02h,0F8h,06h,0F0h,0Fh,80h,7Fh,00h,0FFh,00h,0FFh,00h,0FFh,00h	; 97DC ................
	db 0FFh,00h,0FFh,00h,0FFh,00h,0C7h,00h,03h,38h,03h,0E8h,03h,88h,03h,98h	; 97EC .........8......
	db 07h,30h,0Fh,0E0h,1Fh,00h,0FFh,00h,0FFh,00h,1Fh,00h,0Fh,0E0h,07h,30h	; 97FC .0.............0
	db 03h,98h,03h,88h,03h,0E8h,03h,38h,0C7h,00h,0FFh,00h,0FFh,00h,0FFh,00h	; 980C .......8........
	db 0FFh,00h,0FFh,00h,0FEh,00h,0F0h,01h,0E0h,00h,0C0h,0Bh,80h,16h,00h,2Dh	; 981C ...............-
	db 00h,5Ah,00h,01h,0C0h,10h,0C0h,13h,0C0h,17h,0C0h,11h,0C0h,11h,0C0h,08h	; 982C .Z..............
	db 80h,1Dh,80h,36h,80h,23h,80h,21h,80h,38h,0C0h,0Fh,0F0h,00h,0FFh,00h	; 983C ...6.#.!.8......
	db 0FFh,00h,80h,00h,00h,7Fh,00h,0E1h,00h,0Fh,00h,4Fh,00h,0A3h,00h,54h	; 984C ...........O...T
	db 00h,0AAh,00h,55h,00h,0Ah,00h,31h,00h,78h,00h,18h,00h,11h,00h,82h	; 985C ...U...1.x......
	db 00h,54h,00h,03h,00h,0FFh,00h,0FFh,00h,0Fh,00h,0F8h,00h,00h,0FFh,00h	; 986C .T..............
	db 0FFh,00h,0FFh,00h,3Fh,00h,0Fh,0C0h,07h,0F0h,03h,0F8h,01h,0FCh,01h,0FCh	; 987C ....?...........
	db 00h,7Eh,00h,3Ah,00h,9Ch,00h,5Ah,00h,9Ch,00h,3Ah,00h,34h,00h,68h	; 988C .~.:...Z...:.4.h
	db 00h,0D4h,01h,0E8h,03h,0D0h,07h,0A0h,0Fh,00h,1Fh,00h,0FFh,00h,0FFh,00h	; 989C ................
	db 0FFh,00h,0FFh,00h,0FEh,00h,0FCh,01h,0F8h,03h,0F0h,07h,0F0h,06h,0E0h,0Eh	; 98AC ................
	db 00h,0Fh,00h,61h,00h,2Ah,00h,75h,00h,2Ah,00h,71h,00h,20h,00h,49h	; 98BC ...a.*.u.*.q. .I
	db 00h,1Ch,80h,36h,80h,23h,80h,21h,80h,38h,0C0h,0Fh,0F0h,00h,0FFh,00h	; 98CC ...6.#.!.8......
	db 0FFh,00h,80h,00h,00h,7Fh,00h,0E1h,00h,8Fh,00h,3Fh,00h,7Fh,00h,7Fh	; 98DC ...........?....
	db 00h,0FFh,00h,0FFh,00h,0Fh,00h,53h,00h,0A8h,00h,15h,00h,0Ah,00h,15h	; 98EC .......S........
	db 00h,0A8h,00h,03h,00h,0FFh,00h,0FFh,00h,0Fh,00h,0F8h,00h,00h,0FFh,00h	; 98FC ................
	db 0FFh,00h,0FFh,00h,3Fh,00h,0Fh,0C0h,07h,0F0h,03h,0F8h,01h,0FCh,01h,0FCh	; 990C ....?...........
	db 00h,0FEh,00h,0FAh,00h,0FCh,00h,0FAh,00h,0FCh,00h,3Ah,00h,0B4h,00h,68h	; 991C ...........:...h
	db 00h,0D4h,01h,0E8h,03h,0D0h,07h,0A0h,0Fh,00h,1Fh,00h,0FFh,00h,0FFh,00h	; 992C ................
	db 0FFh,00h,0FFh,00h,0FEh,00h,0FEh,00h,0FEh,00h,0FFh,00h,0FFh,00h,0FEh,00h	; 993C ................
	db 0FEh,00h,0FEh,00h,0FFh,00h,0FFh,00h,0FFh,00h,0FFh,00h,0FFh,00h,0FFh,00h	; 994C ................
	db 0FFh,00h,0FFh,00h,0FFh,00h,0FFh,00h,0FFh,00h,0FFh,00h,0FFh,00h,0FFh,00h	; 995C ................
	db 80h,00h,00h,7Fh,00h,80h,00h,80h,00h,80h,00h,5Eh,00h,7Fh,00h,01h	; 996C ...........^....
	db 00h,20h,00h,21h,00h,7Fh,80h,0Fh,80h,3Ch,0C0h,02h,0E0h,0Dh,0E0h,0Ah	; 997C . .!.....<......
	db 0C0h,05h,80h,38h,0C0h,1Fh,0C0h,10h,80h,3Fh,80h,3Bh,0C0h,07h,0F8h,00h	; 998C ...8.....?.;....
	db 0FFh,00h,3Fh,00h,1Fh,0C0h,0Fh,20h,0Fh,20h,0Fh,20h,0Fh,20h,1Fh,0C0h	; 999C ..?.... . . . ..
	db 1Fh,00h,0Fh,0E0h,0Fh,0E0h,0Fh,60h,07h,70h,07h,70h,07h,30h,07h,0B0h	; 99AC .......`.p.p.0..
	db 07h,30h,07h,0F0h,07h,0B0h,07h,70h,0Fh,0E0h,0Fh,0E0h,1Fh,0C0h,3Fh,00h	; 99BC .0.....p......?.
	db 0FFh,00h,0FFh,00h,0FEh,00h,0FEh,00h,0FEh,00h,0FFh,00h,0FFh,00h,0FEh,00h	; 99CC ................
	db 0FEh,00h,0FEh,00h,0FFh,00h,0FFh,00h,0FFh,00h,0FFh,00h,0FFh,00h,0FFh,00h	; 99DC ................
	db 0FFh,00h,0FFh,00h,0FFh,00h,0FFh,00h,0FFh,00h,0FFh,00h,0FFh,00h,0FFh,00h	; 99EC ................
	db 80h,00h,00h,7Fh,00h,80h,00h,80h,00h,80h,00h,5Eh,00h,7Fh,00h,01h	; 99FC ...........^....
	db 00h,20h,00h,21h,00h,7Fh,80h,0Fh,80h,3Fh,0C0h,03h,80h,3Ch,0C0h,07h	; 9A0C . .!.....?...<..
	db 0C0h,19h,80h,3Fh,00h,7Fh,00h,7Fh,00h,5Fh,80h,3Fh,0C0h,1Fh,0E0h,00h	; 9A1C ...?....._.?....
	db 0FFh,00h,3Fh,00h,1Fh,0C0h,0Fh,20h,0Fh,20h,0Fh,20h,0Fh,20h,1Fh,0C0h	; 9A2C ..?.... . . . ..
	db 1Fh,00h,0Fh,0E0h,0Fh,0E0h,0Fh,0E0h,0Fh,0E0h,0Fh,0E0h,0Fh,0E0h,0Fh,0E0h	; 9A3C ................
	db 1Fh,0C0h,1Fh,0C0h,1Fh,0C0h,3Fh,80h,3Fh,80h,3Fh,80h,7Fh,00h,0FFh,00h	; 9A4C ......?.?.?.....
	db 0FFh,00h,0FFh,00h,0FFh,00h,0FFh,00h,0FFh,00h,0FFh,00h,0F9h,00h,0F0h,06h	; 9A5C ................
	db 0F0h,00h,0E0h,0Dh,0E0h,0Dh,0E0h,09h,0F0h,06h,0F0h,07h,0E0h,0Fh,0E0h,0Fh	; 9A6C ................
	db 0C0h,18h,0E0h,07h,0F8h,00h,0FCh,01h,0F8h,02h,0F0h,06h,0F8h,00h,0FFh,00h	; 9A7C ................
	db 0FFh,00h,0FFh,00h,0FFh,00h,0FFh,00h,0FFh,00h,0FFh,00h,3Fh,00h,1Fh,0C0h	; 9A8C ............?...
	db 0Fh,60h,0Fh,0A0h,0Fh,0C0h,04h,60h,00h,0DBh,00h,3Bh,00h,0FFh,00h,0FFh	; 9A9C .`.....`...;....
	db 00h,7Fh,00h,0DEh,00h,09h,00h,11h,00h,23h,00h,40h,00h,0DFh,00h,00h	; 9AAC .........#.@....
	db 0FFh,00h,0FFh,00h,0FFh,00h,0FFh,00h,0FFh,00h,0FFh,00h,0FFh,00h,0FFh,00h	; 9ABC ................
	db 0FFh,00h,0FFh,00h,1Fh,00h,07h,0E0h,03h,0F8h,01h,0FCh,01h,0FCh,01h,9Ch	; 9ACC ................
	db 01h,7Ch,03h,0F8h,07h,0F0h,03h,88h,01h,0FCh,03h,78h,07h,0F0h,0Fh,00h	; 9ADC .|.........x....
	db 0E4h,00h,0C0h,1Bh,0C0h,01h,80h,36h,80h,37h,80h,25h,0C0h,1Bh,0C0h,1Ch	; 9AEC .......6.7.%....
	db 80h,3Fh,80h,3Fh,00h,60h,00h,11h,0C0h,1Eh,80h,38h,0C0h,02h,0F8h,02h	; 9AFC .?.?.`.....8....
	db 0F8h,02h,0F8h,03h,0FCh,01h,0FEh,00h,0FFh,00h,0FEh,00h,0FFh,00h,0FFh,00h	; 9B0C ................
	db 0FFh,00h,7Fh,00h,3Fh,80h,3Fh,80h,7Fh,00h,10h,80h,00h,6Fh,00h,0EFh	; 9B1C ....?.?......o..
	db 00h,0FFh,00h,0FFh,00h,0FFh,00h,0FEh,00h,0D6h,00h,55h,00h,2Dh,00h,2Dh	; 9B2C ...........U.-.-
	db 00h,20h,00h,4Eh,00h,6Fh,00h,06h,00h,31h,00h,0EFh,10h,00h,0FFh,00h	; 9B3C . .N.o...1......
	db 0FFh,00h,0FFh,00h,0FFh,00h,0FFh,00h,0FFh,00h,7Fh,00h,3Fh,80h,1Fh,0C0h	; 9B4C ............?...
	db 0Fh,0E0h,0Fh,0E0h,07h,0F0h,07h,0F0h,07h,0F0h,07h,0F0h,07h,0F0h,0Fh,0E0h	; 9B5C ................
	db 0Fh,0E0h,1Fh,0C0h,0Fh,60h,07h,30h,07h,0F0h,0Fh,0E0h,1Fh,00h,0FFh,00h	; 9B6C .....`.0........
	db 0F8h,00h,0F0h,07h,0E0h,0Fh,0E0h,0Fh,0E0h,0Fh,0E0h,08h,0E0h,0Fh,0C0h,1Fh	; 9B7C ................
	db 0E0h,00h,0F0h,00h,0E0h,0Dh,0E0h,0Dh,0C0h,1Bh,0E0h,08h,0E0h,05h,0E0h,08h	; 9B8C ................
	db 0E0h,07h,0E0h,0Bh,0E0h,04h,0E0h,0Ah,0F0h,01h,0F8h,02h,0FCh,00h,0FFh,00h	; 9B9C ................
	db 00h,00h,00h,0FFh,00h,0FFh,00h,0FFh,00h,0FFh,00h,1Fh,00h,0FFh,00h,0FFh	; 9BAC ................
	db 00h,81h,00h,0C3h,00h,0FFh,00h,0FFh,00h,0EFh,00h,17h,00h,6Bh,00h,14h	; 9BBC .............k..
	db 00h,0C5h,00h,0FAh,00h,35h,00h,0AAh,00h,40h,01h,0A0h,0Fh,00h,0FFh,00h	; 9BCC .....5...@......
	db 7Fh,00h,3Fh,80h,1Fh,0C0h,07h,0C0h,03h,98h,01h,0FCh,01h,0ECh,03h,0E8h	; 9BDC ..?.............
	db 03h,0F8h,03h,0E0h,03h,90h,03h,0A0h,03h,90h,03h,0A0h,03h,50h,07h,20h	; 9BEC .............P. 
	db 0Fh,00h,3Fh,00h,7Fh,00h,7Fh,00h,0FFh,00h,0FFh,00h,0FFh,00h,0FFh,00h	; 9BFC ..?.............
	db 0F8h,00h,0F0h,07h,0E0h,0Fh,0E0h,0Fh,0E0h,0Fh,0E0h,08h,0E0h,0Fh,0C0h,1Fh	; 9C0C ................
	db 0E0h,00h,0F0h,00h,0E0h,0Dh,0E0h,0Dh,0C0h,1Bh,0E0h,08h,0E0h,05h,0E0h,08h	; 9C1C ................
	db 0E0h,00h,0E0h,08h,0E0h,07h,0E0h,0Bh,0F0h,00h,0F8h,02h,0FCh,01h,0FEh,00h	; 9C2C ................
	db 00h,00h,00h,0FFh	; 9C3C ....
D_9C40:
	db 00h,0FFh,00h,0FFh,00h,0FFh,00h,1Fh,00h,0FFh,00h,0FFh,00h,81h,00h,0C3h	; 9C40 ................
	db 00h,0FFh,00h,0FFh,00h,0EFh,00h,17h,00h,6Bh,00h,14h,00h,05h,00h,1Ah	; 9C50 .........k......
	db 00h,0F5h,00h,0EAh,00h,14h,01h,0A0h,03h,50h,07h,00h,7Fh,00h,3Fh,80h	; 9C60 .........P....?.
	db 1Fh,0C0h,07h,0C0h,03h,98h,01h,0FCh,01h,0ECh,03h,0E8h,03h,0F8h,03h,0E0h	; 9C70 ................
	db 03h,90h,03h,0A0h,03h,90h,03h,0A0h,03h,50h,07h,20h,0Fh,00h,3Fh,00h	; 9C80 .........P. ..?.
	db 7Fh,00h,7Fh,00h,0FFh,00h,0FFh,00h,0FFh,00h,0FFh,00h,0FEh,00h,0FCh,01h	; 9C90 ................
	db 0FEh,00h,0FCh,01h,0F8h,03h,0F8h,03h,0F8h,02h,0FDh,00h,0FEh,00h,0FCh,01h	; 9CA0 ................
	db 0F8h,03h,0F8h,03h,0F0h,06h,0F0h,07h,0F0h,07h,0F0h,07h,0F0h,07h,0F0h,03h	; 9CB0 ................
	db 0E0h,0Bh,0C0h,1Dh,0C2h,00h,0FFh,00h,0FFh,00h,0FFh,00h,0FFh,00h,7Fh,00h	; 9CC0 ................
	db 0Fh,00h,01h,0F0h,00h,0F6h,00h,82h,18h,42h,00h,00h,00h,7Ch,00h,0FFh	; 9CD0 .........B...|..
	db 00h,0FBh,00h,0DFh,00h,0DFh,00h,0DCh,00h,0E3h,00h,0FFh,00h,0FEh,00h,0FFh	; 9CE0 ................
	db 00h,0BFh,00h,0FFh,00h,7Ch,80h,01h,0FEh,00h,0FFh,00h,0FFh,00h,0FFh,00h	; 9CF0 .....|..........
	db 0FFh,00h,0FFh,00h,8Bh,00h,01h,74h,03h,0F8h,01h,3Ch,81h,1Ch,01h,4Ch	; 9D00 .......t...<...L
	db 23h,88h,37h,80h,1Fh,0C0h,1Fh,40h,1Fh,0C0h,1Fh,0C0h,1Fh,0C0h,3Fh,80h	; 9D10 #.7....@......?.
	db 3Fh,80h,7Fh,00h,3Fh,80h,3Fh,80h,3Fh,80h,3Fh,00h,0FFh,00h,0FFh,00h	; 9D20 ?...?.?.?.?.....
	db 0FFh,00h,0BFh,00h,02h,40h,80h,3Ch,00h,7Eh,00h,78h,02h,70h,00h,65h	; 9D30 .....@.<.~.x.p.e
	db 88h,23h,0D8h,03h,0F0h,07h,0F0h,07h,0F0h,07h,0F0h,07h,0F0h,06h,0F8h,03h	; 9D40 .#..............
	db 0F8h,03h,0FCh,01h,0F8h,02h,0F8h,03h,0F8h,02h,0F9h,00h,0FFh,00h,0FEh,00h	; 9D50 ................
	db 0E0h,00h,00h,1Fh,00h,0DFh,00h,83h,18h,84h,01h,00h,00h,7Ch,00h,0F7h	; 9D60 .............|..
	db 00h,0B7h,00h,0F7h,00h,0EEh,00h,6Fh,00h,9Fh,00h,0FFh,00h,0FFh,00h,0FFh	; 9D70 .......o........
	db 00h,0FBh,00h,0FFh,00h,7Ch,03h,00h,0FFh,00h,0FFh,00h,7Fh,00h,3Fh,80h	; 9D80 .....|........?.
	db 7Fh,00h,7Fh,00h,3Fh,80h,3Fh,80h,3Fh,80h,7Fh,00h,0FFh,00h,7Fh,00h	; 9D90 ....?.?.?.......
	db 3Fh,80h,3Fh,80h,1Fh,0C0h,1Fh,0C0h,1Fh,0C0h,1Fh,0C0h,1Fh,0C0h,1Fh,80h	; 9DA0 ?.?.............
	db 0Fh,0A0h,07h,70h,87h,00h,0FFh,00h,0FFh,00h,0FFh,00h,0FFh,00h,0FFh,00h	; 9DB0 ...p............
	db 0FFh,00h,0FCh,00h,0F8h,03h,0F0h,07h,0E0h,0Eh,0E0h,0Fh,0C0h,1Fh,0C0h,1Eh	; 9DC0 ................
	db 0E0h,01h,0F8h,02h,0F0h,05h,0E0h,0Bh,0C0h,1Bh,80h,3Dh,80h,3Eh,80h,2Bh	; 9DD0 ...........=.>.+
	db 80h,15h,0C0h,00h,0FFh,00h,0FFh,00h,0FFh,00h,0FFh,00h,0FFh,00h,0FFh,00h	; 9DE0 ................
	db 0FFh,00h,07h,00h,00h,0F8h,00h,0DFh,00h,0AEh,00h,2Dh,00h,31h,00h,0FFh	; 9DF0 ...........-.1..
	db 00h,07h,00h,0FBh,00h,8Dh,00h,6Dh,00h,03h,00h,0EBh,00h,0Ah,00h,0F6h	; 9E00 .......m........
	db 00h,5Dh,00h,0AAh,01h,00h,0FFh,00h,0FFh,00h,0FFh,00h,0FFh,00h,0FFh,00h	; 9E10 .]..............
	db 0FFh,00h,0FFh,00h,0Fh,00h,07h,0F0h,03h,0F8h,01h,6Ch,01h,34h,00h,0B6h	; 9E20 ...........l.4..
	db 00h,72h,00h,7Eh,01h,80h,03h,88h,03h,08h,03h,08h,03h,18h,07h,60h	; 9E30 .r.~...........`
	db 1Fh,80h,7Fh,00h,0FFh,00h,0FFh,00h,0FFh,00h,0FFh,00h,0FFh,00h,0FFh,00h	; 9E40 ................
	db 0FFh,00h,0FFh,00h,0FCh,00h,0F0h,03h,0E0h,0Fh,0C0h,1Fh,80h,3Ch,80h,3Fh	; 9E50 .............<.?
	db 80h,3Fh,00h,79h,00h,66h,00h,7Dh,80h,02h,0F0h,05h,0E0h,0Bh,0C0h,1Bh	; 9E60 .?.y.f.}........
	db 80h,3Dh,80h,3Eh,80h,2Bh,80h,15h,0C0h,00h,0FFh,00h,0FFh,00h,0F8h,00h	; 9E70 .=.>.+..........
	db 0C0h,07h,00h,3Eh,00h,0FFh,00h,0F7h,00h,0F6h,00h,0EDh,00h,8Fh,00h,20h	; 9E80 ...>........... 
	db 0Ch,21h,00h,31h,00h,0FFh,00h,07h,00h,0FBh,00h,8Dh,00h,6Dh,00h,03h	; 9E90 .!.1.........m..
	db 00h,0EBh,00h,0Ah,00h,0F6h,00h,5Dh,00h,0AAh,01h,00h,0FFh,00h,3Fh,00h	; 9EA0 .......]......?.
	db 1Fh,0C0h,0Fh,20h,07h,0D0h,03h,18h,07h,0F0h,0Fh,0C0h,3Fh,00h,0FFh,00h	; 9EB0 ... ........?...
	db 7Fh,00h,7Fh,00h,0Fh,80h,07h,0F0h,03h,88h,03h,88h,03h,88h,03h,08h	; 9EC0 ................
	db 03h,08h,03h,18h,07h,60h,1Fh,80h,7Fh,00h,0FFh,00h,0FEh,00h,0FCh,01h	; 9ED0 .....`..........
	db 0FCh,01h,0FCh,01h,0FCh,01h,0FCh,01h,0FEh,00h,0FEh,00h,0FFh,00h,0FEh,00h	; 9EE0 ................
	db 0FFh,00h,0F8h,00h,0F0h,06h,0E0h,08h,0C0h,11h,0C0h,10h,0E0h,0Fh,0F0h,00h	; 9EF0 ................
	db 0F8h,02h,0F8h,02h,0FCh,01h,0FCh,01h,0FEh,00h,0FFh,00h,0FEh,00h,7Ch,01h	; 9F00 ..............|.
	db 3Ch,81h,38h,83h,38h,83h,10h,0C7h,10h,0C6h,10h,0C6h,00h,2Eh,00h,0FDh	; 9F10 <.8.8...........
	db 00h,58h,00h,0FBh,00h,0B8h,00h,6Bh,00h,94h,00h,0F3h,00h,0Ch,00h,0F0h	; 9F20 .X.....k........
	db 00h,00h,00h,30h,00h,0C0h,00h,00h,00h,0FFh,00h,00h,0FFh,00h,7Fh,00h	; 9F30 ...0............
	db 7Fh,00h,7Fh,00h,7Fh,00h,7Fh,00h,0FFh,00h,0FFh,00h,1Fh,00h,0Fh,0E0h	; 9F40 ................
	db 07h,10h,03h,88h,07h,90h,0Fh,20h,07h,0D0h,07h,10h,03h,88h,03h,88h	; 9F50 ....... ........
	db 03h,88h,03h,48h,03h,48h,07h,50h,0Fh,0E0h,1Fh,00h,0FFh,00h,0FFh,00h	; 9F60 ...H.H.P........
	db 0FFh,00h,0FFh,00h,0FFh,00h,0FCh,00h,0F0h,03h,0E0h,0Ch,0C0h,11h,80h,22h	; 9F70 ..............."
	db 0C0h,11h,0E0h,0Ch,0F0h,03h,0F8h,00h,0F8h,02h,0F8h,02h,0F8h,02h,0F8h,02h	; 9F80 ................
	db 0F8h,02h,0F8h,02h,0F0h,04h,0F0h,04h,0F8h,03h,0FCh,00h,0FFh,00h,0FFh,00h	; 9F90 ................
	db 0FFh,00h,0FFh,00h,0FFh,00h,00h,00h,00h,0FFh,00h,00h,00h,0FFh,00h,00h	; 9FA0 ................
	db 00h,0FFh,00h,00h,00h,81h,00h,7Eh,00h,00h,00h,00h,00h,00h,00h,00h	; 9FB0 .......~........
	db 00h,01h,00h,01h,00h,01h,00h,01h,00h,0FFh,00h,00h,0FFh,00h,0FFh,00h	; 9FC0 ................
	db 0FFh,00h,0FFh,00h,0FFh,00h,3Fh,00h,0Fh,0C0h,07h,30h,03h,88h,01h,44h	; 9FD0 ......?....0...D
	db 03h,88h,07h,30h,07h,0C0h,07h,10h,07h,90h,07h,90h,03h,88h,03h,88h	; 9FE0 ...0............
	db 03h,08h,03h,08h,03h,08h,07h,10h,0Fh,0E0h,1Fh,00h,0FFh,00h,0FFh,00h	; 9FF0 ................
	db 0FFh,00h,0C0h,00h,80h,3Fh,80h,3Ch,0C0h,03h,0E0h,0Fh,0C0h,1Ah,0C0h,14h	; A000 .....?.<........
	db 0C0h,01h,0C0h,0Ah,0C0h,14h,0C0h,01h,0C0h,0Ah,0E0h,00h,0F0h,00h,0F0h,07h	; A010 ................
	db 0E0h,0Fh,0E0h,0Ah,0E0h,05h,0F0h,00h,0F8h,00h,0FFh,00h,0FFh,00h,0FFh,00h	; A020 ................
	db 0FFh,00h,7Fh,00h,1Fh,80h,0Fh,60h,03h,0F0h,01h,5Ch,00h,0AEh,00h,3Fh	; A030 .......`...\...?
	db 00h,5Fh,00h,0AFh,00h,07h,00h,57h,00h,8Fh,00h,1Fh,00h,7Fh,00h,0FFh	; A040 ._.....W........
	db 00h,0D7h,00h,0AAh,00h,05h,00h,02h,30h,00h,0F8h,00h,0FFh,00h,0FFh,00h	; A050 ........0.......
	db 0FFh,00h,0FFh,00h,0FFh,00h,0FFh,00h,0FFh,00h,0FFh,00h,7Fh,00h,3Fh,80h	; A060 ..............?.
	db 1Fh,0C0h,07h,0E0h,03h,0F8h,03h,0F8h,01h,0FCh,01h,0FCh,01h,0FCh,01h,0FCh	; A070 ................
	db 01h,0D4h,01h,0A8h,01h,50h,01h,88h,23h,00h,77h,00h,0FFh,00h,0FFh,00h	; A080 .....P..#.w.....
	db 0FFh,00h,0FFh,00h,0FCh,00h,0F8h,03h,0F0h,04h,0E0h,0Bh,0C0h,17h,80h,2Eh	; A090 ................
	db 00h,6Ch,00h,68h,80h,05h,80h,28h,80h,31h,80h,00h,80h,2Ch,80h,0Fh	; A0A0 .l.h...(.1...,..
	db 0E0h,0Bh,0E0h,05h,0F0h,00h,0F8h,00h,0FEh,00h,0FFh,00h,0FFh,00h,0FFh,00h	; A0B0 ................
	db 0FFh,00h,0FFh,00h,0FFh,00h,0Fh,00h,03h,0F0h,01h,0FCh,00h,5Eh,00h,0AFh	; A0C0 .............^..
	db 00h,1Fh,00h,9Fh,00h,0Fh,00h,2Fh,00h,5Fh,00h,3Fh,00h,3Fh,00h,0FFh	; A0D0 ......./._.?.?..
	db 00h,0FEh,00h,55h,00h,0AAh,00h,00h,00h,00h,0FFh,00h,0FFh,00h,0FFh,00h	; A0E0 ...U............
	db 0FFh,00h,0FFh,00h,0FFh,00h,0FFh,00h,0FFh,00h,0FFh,00h,7Fh,00h,3Fh,80h	; A0F0 ..............?.
	db 1Fh,0C0h,07h,0E0h,03h,0F8h,03h,0F8h,01h,0FCh,01h,0FCh,01h,0FCh,01h,0DCh	; A100 ................
	db 01h,0A8h,01h,54h,01h,80h,21h,00h,7Bh,00h,0FFh,00h,0FFh,00h,0FFh,00h	; A110 ...T..!.{.......
	db 0FFh,00h,0FFh,00h,0FFh,00h,0FFh,00h,0E4h,00h,0C0h,1Bh,80h,37h,80h,01h	; A120 .............7..
	db 80h,09h,00h,78h,00h,7Fh,00h,4Fh,80h,3Fh,0C0h,00h,0FFh,00h,0FFh,00h	; A130 ...x...O.?......
	db 0FFh,00h,0FFh,00h,0FFh,00h,0FFh,00h,0FFh,00h,0FFh,00h,0FFh,00h,0FFh,00h	; A140 ................
	db 0FFh,00h,0FFh,00h,0FFh,00h,0FFh,00h,0FFh,00h,78h,00h,20h,87h,00h,9Fh	; A150 ..........x. ...
	db 00h,7Fh,00h,0FFh,00h,0FFh,00h,0FEh,00h,0E1h,1Eh,00h,0FFh,00h,0FFh,00h	; A160 ................
	db 0FFh,00h,0FFh,00h,0FFh,00h,0FFh,00h,0FFh,00h,0FFh,00h,0FFh,00h,0FFh,00h	; A170 ................
	db 0FFh,00h,0FFh,00h,0FFh,00h,0FFh,00h,0FFh,00h,7Fh,00h,1Fh,80h,0Fh,0E0h	; A180 ................
	db 03h,0F0h,01h,0FCh,00h,0FEh,00h,0FEh,01h,0FCh,03h,00h,0FFh,00h,0FFh,00h	; A190 ................
	db 0FFh,00h,0FFh,00h,0FFh,00h,0FFh,00h,0FFh,00h,0FFh,00h,0FFh,00h,0FFh,00h	; A1A0 ................
	db 0FFh,00h,0FFh,00h,0FFh,00h,0FFh,00h,0FEh,00h,0FCh,01h,0F8h,03h,0F8h,00h	; A1B0 ................
	db 0F8h,00h,0F0h,07h,0F0h,07h,0F0h,04h,0F8h,03h,0FCh,00h,0FFh,00h,0FFh,00h	; A1C0 ................
	db 0FFh,00h,0FFh,00h,0FFh,00h,0FFh,00h,0FFh,00h,0FFh,00h,0FFh,00h,0FFh,00h	; A1D0 ................
	db 0FFh,00h,0FFh,00h,0FEh,00h,0FCh,01h,00h,03h,00h,0B7h,00h,7Bh,00h,1Bh	; A1E0 .............{..
	db 00h,97h,00h,8Fh,00h,0FFh,00h,0FEh,01h,0FCh,03h,00h,0FFh,00h,0FFh,00h	; A1F0 ................
	db 0FFh,00h,0FFh,00h,0FFh,00h,0FFh,00h,0FFh,00h,0FFh,00h,0FFh,00h,0FFh,00h	; A200 ................
	db 0FFh,00h,0FFh,00h,3Fh,00h,1Fh,0C0h,0Fh,0E0h,0Fh,0E0h,07h,70h,07h,70h	; A210 ....?........p.p
	db 03h,78h,01h,7Ch,00h,7Eh,00h,0FEh,01h,7Ch,83h,00h,0FFh,00h,0FFh,00h	; A220 .x.|.~...|......
	db 0FFh,00h,0FFh,00h,0FFh,00h,0FFh,00h,0FFh,00h,0FFh,00h,0F0h,00h,0C0h,0Fh	; A230 ................
	db 80h,38h,0C0h,06h,0C0h,1Eh,0C0h,12h,0E0h,00h,0F0h,07h,0E0h,0Fh,0E0h,0Fh	; A240 .8..............
	db 0E0h,0Fh,0E0h,0Fh,0E0h,0Fh,0F0h,07h,0F8h,00h,0FFh,00h,0FFh,00h,0FFh,00h	; A250 ................
	db 0FFh,00h,0FFh,00h,0FFh,00h,0FFh,00h,0FFh,00h,0FFh,00h,87h,00h,03h,78h	; A260 ...............x
	db 01h,1Ch,00h,0EEh,00h,0F6h,00h,9Ah,00h,0Ah,00h,0Ch,00h,0C3h,00h,0FFh	; A270 ................
	db 00h,0E7h,00h,0DCh,00h,0C3h,00h,8Fh,40h,1Fh,0C0h,1Eh,0C0h,15h,0E0h,0Ah	; A280 ........@.......
	db 0F0h,00h,0FCh,00h,0F8h,00h,0F0h,00h,0F0h,00h,0F8h,00h,0FFh,00h,0FFh,00h	; A290 ................
	db 0FFh,00h,0FFh,00h,0FFh,00h,0FFh,00h,0FFh,00h,3Fh,00h,1Fh,0C0h,07h,0E0h	; A2A0 ..........?.....
	db 03h,0D0h,03h,0E0h,03h,0D0h,03h,0A0h,07h,50h,0Fh,80h,3Fh,00h,3Fh,80h	; A2B0 .........P..?.?.
	db 0Fh,00h,07h,00h,07h,00h,07h,00h,0Fh,00h,1Fh,00h,0F0h,00h,0C0h,0Fh	; A2C0 ................
	db 80h,38h,0C0h,06h,0C0h,1Eh,0C0h,12h,0E0h,00h,0F0h,07h,0E0h,0Fh,0E0h,0Fh	; A2D0 .8..............
	db 0E0h,0Fh,0E0h,0Fh,0E0h,0Fh,0F0h,07h,0F8h,00h,0FFh,00h,0FFh,00h,0FFh,00h	; A2E0 ................
	db 0FFh,00h,0FFh,00h,0FFh,00h,0FFh,00h,0FFh,00h,0FFh,00h,87h,00h,03h,78h	; A2F0 ...............x
	db 01h,1Ch,00h,0EEh,00h,0F6h,00h,9Ah,00h,0Ah,00h,0Ch,00h,0C1h,00h,0FFh	; A300 ................
	db 00h,0EFh,00h,0DFh,00h,0D7h,00h,0BFh,00h,3Eh,80h,3Fh,80h,3Eh,80h,3Fh	; A310 .........>.?.>.?
	db 00h,7Eh,00h,7Dh,00h,7Ah,00h,55h,80h,2Ah,0C0h,00h,0FFh,00h,0FFh,00h	; A320 .~.}.z.U.*......
	db 0FFh,00h,0FFh,00h,0FFh,00h,0FFh,00h,0FFh,00h,0FFh,00h,7Fh,00h,3Fh,00h	; A330 ..............?.
	db 3Fh,00h,3Fh,00h,3Fh,00h,1Fh,80h,1Fh,80h,1Fh,00h,1Fh,80h,1Fh,00h	; A340 ?.?.?...........
	db 1Fh,80h,1Fh,00h,3Fh,00h,3Fh,00h,7Fh,00h,0FFh,00h,0FFh,00h,0FFh,00h	; A350 ....?.?.........
	db 0FCh,00h,0F8h,03h,0F8h,03h,0F0h,07h,0F0h,07h,0F0h,07h,0E0h,0Fh,0E0h,01h	; A360 ................
	db 0F0h,03h,0F0h,03h,0E0h,07h,0E0h,0Dh,0E0h,07h,0E0h,08h,0E0h,02h,0E0h,08h	; A370 ................
	db 0E0h,02h,0E0h,0Ch,0E0h,0Fh,0F0h,07h,0F8h,00h,0FFh,00h,0FFh,00h,80h,00h	; A380 ................
	db 00h,7Fh,00h,0FFh,00h,0FFh,00h,0FFh,00h,0FFh,00h,0FFh,00h,0FFh,00h,9Fh	; A390 ................
	db 00h,0Fh,00h,0Dh,00h,9Dh,00h,0F3h,00h,0CBh,00h,27h,00h,8Fh,00h,27h	; A3A0 ...........'...'
	db 00h,9Eh,00h,7Eh,01h,0F0h,0Fh,80h,7Fh,00h,0FFh,00h,0FFh,00h,3Fh,00h	; A3B0 ...~..........?.
	db 1Fh,0C0h,0Fh,0E0h,07h,0F0h,03h,0F8h,03h,0F8h,03h,0F8h,07h,0B0h,07h,70h	; A3C0 ...............p
	db 0Fh,60h,1Fh,40h,3Fh,00h,7Fh,00h,7Fh,00h,7Fh,00h,7Fh,00h,7Fh,00h	; A3D0 .`.@?...........
	db 0FFh,00h,0FFh,00h,0FFh,00h,0FFh,00h,0FFh,00h,0FFh,00h,0FFh,00h,0FFh,00h	; A3E0 ................
	db 0FCh,00h,0F8h,03h,0F8h,03h,0F0h,07h,0F0h,07h,0F0h,07h,0E0h,0Fh,0E0h,01h	; A3F0 ................
	db 0F0h,03h,0F0h,03h,0E0h,07h,0E0h,0Dh,0E0h,07h,0E0h,08h,0E0h,02h,0E0h,00h	; A400 ................
	db 0E0h,08h,0E0h,02h,0E0h,08h,0E0h,0Fh,0F0h,07h,0F8h,00h,0FFh,00h,80h,00h	; A410 ................
	db 00h,7Fh,00h,0FFh,00h,0FFh,00h,0FFh,00h,0FFh,00h,0FFh,00h,0FFh,00h,9Fh	; A420 ................
	db 00h,0Eh,00h,0Dh,00h,9Dh,00h,0F1h,00h,0CBh,00h,23h,00h,87h,00h,0Fh	; A430 ...........#....
	db 00h,27h,00h,9Eh,00h,7Eh,01h,0F0h,0Fh,80h,7Fh,00h,0FFh,00h,3Fh,00h	; A440 .'...~........?.
	db 1Fh,0C0h,0Fh,0E0h,07h,0F0h,03h,0F8h,03h,0F8h,03h,0F8h,07h,0B0h,07h,70h	; A450 ...............p
	db 0Fh,60h,1Fh,40h,3Fh,00h,7Fh,00h,7Fh,00h,7Fh,00h,7Fh,00h,7Fh,00h	; A460 .`.@?...........
	db 7Fh,00h,0FFh,00h,0FFh,00h,0FFh,00h,0FFh,00h,0FFh,00h,0FFh,00h,0F2h,00h	; A470 ................
	db 0E0h,0Dh,80h,0Dh,00h,76h,00h,7Bh,80h,1Ch,0E0h,0Bh,0E0h,0Bh,0F0h,04h	; A480 .....v.{........
	db 0F8h,03h,0F0h,06h,0E1h,0Ch,0C2h,18h,0C2h,18h,0C0h,1Ch,0E0h,0Dh,0E0h,0Bh	; A490 ................
	db 0F0h,07h,0E0h,0Eh,0E0h,0Ch,0E0h,0Ch,0F0h,07h,0F8h,00h,0FFh,00h,3Eh,00h	; A4A0 ..............>.
	db 1Ch,0C1h,0Ch,0E1h,06h,70h,07h,0B0h,04h,10h,08h,0E3h,00h,0F3h,04h,0F0h	; A4B0 .....p..........
	db 0Fh,00h,99h,00h,00h,66h,00h,0EFh,00h,23h,00h,22h,00h,11h,00h,0FFh	; A4C0 .....f...#."....
	db 00h,07h,00h,13h,00h,29h,00h,01h,00h,0FFh,00h,00h,0CFh,00h,03h,30h	; A4D0 .....).........0
	db 01h,0ACh,00h,0AEh,00h,0D6h,00h,56h,00h,6Eh,00h,8Eh,00h,0FEh,01h,0FCh	; A4E0 .......V.n......
	db 03h,30h,0C3h,18h,0E1h,0Ch,61h,0Ch,21h,0Ch,03h,0D8h,07h,0B0h,03h,0C8h	; A4F0 .0....a.!.......
	db 01h,0F4h,01h,0E8h,01h,0F4h,01h,0A8h,03h,50h,07h,00h,0FFh,00h,0FCh,00h	; A500 .........P......
	db 0F8h,03h,0E0h,03h,0C0h,1Dh,0C0h,1Eh,0E0h,07h,0F8h,02h,0F8h,02h,0FCh,00h	; A510 ................
	db 0FEh,00h,0FCh,01h,0F8h,03h,0F0h,06h,0E0h,0Ch,0E0h,0Ch,0E0h,0Ch,0E0h,0Dh	; A520 ................
	db 0E0h,0Bh,0F0h,07h,0E0h,0Eh,0E0h,0Fh,0F0h,07h,0F8h,00h,0FFh,00h,88h,00h	; A530 ................
	db 00h,76h,00h,76h,00h,9Bh,00h,0EDh,00h,01h,00h,0EEh,00h,0EFh,00h,33h	; A540 .v.v...........3
	db 0Ch,0C0h,3Fh,80h,19h,00h,00h,66h,00h,0EFh,00h,23h,00h,22h,00h,11h	; A550 ..?....f...#."..
	db 00h,0FFh,00h,07h,00h,0FBh,00h,9Fh,00h,0FEh,00h,00h,3Fh,00h,0Fh,0C0h	; A560 ............?...
	db 07h,0B0h,03h,0B8h,03h,58h,03h,58h,03h,0B8h,03h,38h,03h,0F8h,07h,0F0h	; A570 .....X.X...8....
	db 0Fh,0C0h,0Fh,60h,87h,30h,0C3h,18h,43h,18h,03h,18h,03h,0D8h,03h,0B0h	; A580 ...`.0..C.......
	db 01h,0C8h,01h,0F4h,01h,0E8h,01h,54h,03h,0A8h,0Fh,00h,0F8h,00h,0F0h,02h	; A590 .......T........
	db 0E0h,05h,0C0h,0Ah,0C0h,15h,0C0h,0Ah,0C0h,15h,0C0h,0Ah,0E0h,00h,0C0h,1Bh	; A5A0 ................
	db 80h,26h,00h,55h,00h,55h,00h,77h,00h,77h,00h,77h,80h,33h,0C0h,08h	; A5B0 .&.U.U.w.w.w.3..
	db 0C0h,1Dh,80h,3Dh,80h,25h,0C2h,18h,0E7h,00h,0FFh,00h,3Fh,00h,1Fh,80h	; A5C0 ...=.%......?...
	db 0Fh,40h,0Eh,0A0h,0Ch,40h,08h,0A1h,00h,42h,00h,0B5h,00h,6Ah,00h,95h	; A5D0 .@...@...B...j..
	db 00h,0C2h,00h,0ECh,00h,0EFh,00h,0EFh,00h,0EFh,00h,0E7h,00h,0DBh,00h,1Bh	; A5E0 ................
	db 00h,18h,00h,99h,04h,91h,2Eh,80h,7Fh,00h,0FFh,00h,0FFh,00h,0FFh,00h	; A5F0 ................
	db 07h,00h,03h,50h,01h,0A8h,01h,54h,01h,0A8h,01h,54h,01h,0A8h,03h,50h	; A600 ...P...T...T...P
	db 07h,0A0h,03h,08h,03h,0F8h,03h,98h,03h,68h,07h,0B0h,07h,0D0h,03h,98h	; A610 .........h......
	db 03h,18h,03h,98h,47h,10h,0EFh,00h,0FFh,00h,0FFh,00h,0FFh,00h,0FFh,00h	; A620 ....G...........
	db 0FFh,00h,0F0h,00h,0E0h,05h,0C0h,0Ah,0C0h,15h,0C0h,0Ah,0E0h,00h,0C0h,1Bh	; A630 ................
	db 80h,26h,00h,55h,00h,55h,00h,77h,00h,77h,00h,77h,80h,23h,0C0h,18h	; A640 .&.U.U.w.w.w.#..
	db 80h,3Dh,00h,79h,00h,49h,86h,30h,0CFh,00h,0FFh,00h,0FFh,00h,0FFh,00h	; A650 .=.y.I.0........
	db 0FFh,00h,7Fh,00h,3Fh,00h,11h,80h,00h,4Eh,00h,0B1h,00h,6Ah,00h,91h	; A660 ....?....N...j..
	db 00h,0CEh,00h,0EFh,00h,0EFh,00h,0EFh,00h,0EFh,00h,0E7h,00h,0DBh,00h,1Bh	; A670 ................
	db 00h,18h,00h,99h,04h,91h,2Eh,80h,7Fh,00h,0FFh,00h,0FFh,00h,0FFh,00h	; A680 ................
	db 0FFh,00h,0FFh,00h,0FFh,00h,0FFh,00h,07h,00h,00h,50h,00h,0AAh,00h,54h	; A690 ...........P...T
	db 01h,00h,03h,0F8h,03h,0F8h,03h,98h,03h,68h,07h,0B0h,07h,0D0h,03h,98h	; A6A0 .........h......
	db 03h,18h,03h,98h,47h,10h,0EFh,00h,0FFh,00h,0FFh,00h,0FEh,00h,0FCh,01h	; A6B0 ....G...........
	db 0FCh,01h,0FCh,01h,0FEh,00h,0FEh,00h,0FCh,01h,0F8h,03h,0F0h,07h,0F0h,06h	; A6C0 ................
	db 0F0h,07h,0F8h,00h,0FEh,00h,0FEh,00h,0FEh,00h,0FCh,01h,0F8h,02h,0FCh,01h	; A6D0 ................
	db 0FEh,00h,0FFh,00h,0FFh,00h,0FFh,00h,0FFh,00h,0FFh,00h,0FFh,00h,78h,00h	; A6E0 ..............x.
	db 00h,87h,00h,0BBh,00h,5Fh,00h,0EFh,00h,0E7h,00h,0E1h,00h,0F3h,00h,0FFh	; A6F0 ....._..........
	db 00h,0FFh,00h,7Fh,00h,9Fh,00h,87h,00h,93h,00h,07h,00h,3Eh,00h,0FDh	; A700 .............>..
	db 00h,0EAh,00h,00h,0E0h,00h,0C0h,00h,0C0h,00h,0E0h,00h,0FBh,00h,0F1h,04h	; A710 ................
	db 71h,04h,20h,8Eh,00h,0DAh,00h,0BAh,00h,0B6h,00h,0AEh,00h,6Eh,01h,6Ch	; A720 q. ..........n.l
	db 01h,0ECh,01h,0DCh,03h,0F8h,03h,0E0h,03h,0F8h,03h,0D0h,03h,0A0h,07h,40h	; A730 ...............@
	db 0Fh,00h,3Fh,00h,07h,00h,03h,00h,03h,00h,07h,00h,0FFh,00h,0FFh,00h	; A740 ..?.............
	db 0FFh,00h,0FFh,00h,0FFh,00h,0FEh,00h,0FCh,01h,0FCh,01h,0FCh,01h,0FEh,00h	; A750 ................
	db 0FEh,00h,0FCh,01h,0F8h,03h,0F0h,07h,0F0h,05h,0F0h,07h,0F8h,00h,0F8h,03h	; A760 ................
	db 0F8h,03h,0FCh,01h,0FEh,00h,0FFh,00h,0FFh,00h,0FFh,00h,0FFh,00h,0FFh,00h	; A770 ................
	db 0FFh,00h,0FFh,00h,0FFh,00h,0FFh,00h,78h,00h,00h,87h,00h,0BBh,00h,5Fh	; A780 ........x......_
	db 00h,0EFh,00h,0E7h,00h,0E1h,00h,0F3h,00h,0FFh,00h,0FFh,00h,7Fh,00h,9Fh	; A790 ................
	db 00h,0E7h,00h,0FBh,00h,0FFh,00h,2Ah,0C0h,05h,0F0h,00h,0FFh,00h,0FFh,00h	; A7A0 .......*........
	db 0FFh,00h,0FFh,00h,0FFh,00h,0FBh,00h,0F1h,04h,71h,04h,20h,8Eh,00h,0DAh	; A7B0 ..........q. ...
	db 00h,0BAh,00h,0B6h,00h,0AEh,00h,6Eh,01h,6Ch,01h,0ECh,01h,0DCh,03h,0F8h	; A7C0 .......n.l......
	db 07h,0E0h,03h,0F8h,03h,0D0h,07h,0A0h,0Fh,40h,3Fh,00h,0FFh,00h,0FFh,00h	; A7D0 .........@?.....
	db 0C6h,00h,80h,39h,00h,7Bh,00h,18h,00h,08h,00h,04h,00h,0Ch,80h,1Eh	; A7E0 ...9.{..........
	db 0C0h,1Fh,0C0h,1Fh,0C0h,1Fh,0C0h,1Fh,80h,3Fh,80h,3Fh,80h,3Ch,0C0h,03h	; A7F0 .........?.?.<..
	db 0F0h,07h,0F8h,01h,0F8h,02h,0F8h,03h,0FCh,00h,0FFh,00h,0FFh,00h,0FFh,00h	; A800 ................
	db 3Fh,00h,13h,0C0h,01h,0ECh,00h,0EEh,00h,6Dh,00h,6Dh,00h,6Dh,00h,0DDh	; A810 ?........m.m.m..
	db 00h,3Dh,00h,0FDh,00h,0FBh,00h,0FAh,00h,0FBh,00h,0F6h,00h,7Fh,00h,0FDh	; A820 .=..............
	db 00h,0EEh,00h,0EFh,00h,37h,00h,0C7h,18h,0C3h,3Ch,00h,0FFh,00h,0FFh,00h	; A830 .....7....<.....
	db 0FFh,00h,0FDh,00h,0F0h,02h,0E0h,0Eh,41h,1Ch,00h,9Ah,00h,5Ah,00h,0F6h	; A840 ........A....Z..
	db 01h,5Ch,03h,0F8h,01h,5Ch,00h,0FEh,00h,0D6h,01h,0B8h,00h,0FEh,00h,0AEh	; A850 .\...\..........
	db 10h,42h,1Dh,80h,0Fh,0E0h,1Fh,0C0h,1Fh,0C0h,3Fh,00h,0FFh,00h,0FFh,00h	; A860 .B........?.....
	db 0C6h,00h,80h,39h,00h,7Bh,00h,18h,00h,08h,00h,04h,00h,1Ch,00h,3Eh	; A870 ...9.{.........>
	db 00h,7Fh,00h,7Fh,80h,0Fh,80h,21h,80h,20h,0C0h,10h,0C0h,11h,0C0h,12h	; A880 .......!. ......
	db 0C0h,11h,80h,20h,80h,23h,0C0h,1Fh,0E0h,00h,0FFh,00h,0FFh,00h,0FFh,00h	; A890 ... .#..........
	db 3Fh,00h,13h,0C0h,01h,0ECh,00h,0EEh,00h,6Dh,00h,6Dh,00h,6Dh,00h,0DDh	; A8A0 ?........m.m.m..
	db 00h,3Dh,00h,0FDh,00h,0FBh,00h,0FAh,00h,0FBh,00h,76h,00h,7Dh,00h,0BEh	; A8B0 .=.........v.}..
	db 00h,6Fh,00h,0EFh,00h,0F7h,08h,81h,7Eh,00h,0FFh,00h,0FFh,00h,0FFh,00h	; A8C0 .o......~.......
	db 0FFh,00h,0FFh,00h,0FDh,00h,0F0h,02h,60h,0Eh,00h,9Eh,01h,58h,00h,0F6h	; A8D0 ........`....X..
	db 00h,5Eh,01h,0FCh,03h,58h,01h,0FCh,00h,0DEh,00h,0B6h,00h,0FAh,01h,2Ch	; A8E0 .^...X.........,
	db 00h,0CEh,00h,0F6h,00h,0F2h,0Dh,0E0h,1Fh,00h,0FFh,00h,0FFh,00h,0FFh,00h	; A8F0 ................
	db 0FFh,00h,0FFh,00h,0FFh,00h,0FFh,00h,0FEh,00h,0FEh,00h,0FFh,00h,0FFh,00h	; A900 ................
	db 0FFh,00h,0FFh,00h,0FFh,00h,0FFh,00h,0FFh,00h,0FFh,00h,0FFh,00h,0FEh,00h	; A910 ................
	db 0FCh,01h,0F8h,03h,0F0h,07h,0F0h,07h,0F8h,03h,0FCh,00h,0E6h,00h,0C0h,19h	; A920 ................
	db 80h,3Bh,80h,08h,80h,08h,00h,44h,00h,0FFh,00h,0F3h,00h,7Fh,80h,03h	; A930 .;.....D........
	db 0F8h,01h,0FCh,01h,0FEh,00h,0FCh,00h,0F0h,03h,0C0h,0Fh,80h,3Dh,00h,74h	; A940 .............=.t
	db 00h,7Bh,00h,7Fh,00h,0BFh,00h,0FEh,00h,0F5h,00h,00h,7Fh,00h,3Fh,80h	; A950 .{............?.
	db 1Fh,0C0h,0Fh,0C0h,07h,0B0h,03h,78h,07h,0F0h,0Fh,0E0h,1Fh,80h,3Fh,80h	; A960 .......x......?.
	db 1Fh,0C0h,0Fh,0C0h,0Fh,0E0h,0Fh,0C0h,0Fh,0A0h,1Fh,40h,3Fh,00h,0Fh,0C0h	; A970 ...........@?...
	db 07h,0F0h,03h,0E8h,03h,0D0h,03h,0A8h,03h,50h,07h,00h,0FFh,00h,0F9h,00h	; A980 .........P......
	db 0F0h,06h,0E0h,0Eh,0E0h,02h,0E0h,02h,0C0h,11h,80h,3Fh,80h,30h,0C0h,10h	; A990 ...........?.0..
	db 0E0h,08h,0F0h,07h,0F8h,00h,0FFh,00h,0FFh,00h,0FFh,00h,0FFh,00h,0FFh,00h	; A9A0 ................
	db 0FFh,00h,0FEh,00h,0FCh,01h,0FCh,01h,0FEh,00h,0FFh,00h,0FFh,00h,9Fh,00h	; A9B0 ................
	db 0Fh,60h,07h,0F0h,03h,30h,01h,2Ch,00h,1Eh,01h,0FCh,03h,38h,01h,6Ch	; A9C0 .`...0.,.....8.l
	db 00h,5Eh,20h,8Fh,70h,06h,0F8h,03h,0F8h,03h,0F0h,07h,0F0h,06h,80h,0Fh	; A9D0 .^ .p...........
	db 00h,6Eh,00h,0F7h,00h,0FFh,00h,0FFh,00h,0FDh,00h,00h,0FFh,00h,0FFh,00h	; A9E0 .n..............
	db 0FFh,00h,0FFh,00h,0FFh,00h,0FFh,00h,0FFh,00h,0FFh,00h,0FFh,00h,0FFh,00h	; A9F0 ................
	db 0FFh,00h,7Fh,00h,7Fh,00h,3Fh,80h,3Fh,00h,3Fh,80h,0Fh,00h,03h,70h	; AA00 ......?.?.?....p
	db 01h,7Ch,00h,7Ah,00h,0F4h,00h,0AAh,00h,54h,01h,00h,0FEh,00h,0F8h,01h	; AA10 .|.z.....T......
	db 0F0h,06h,0F0h,04h,0E0h,0Ch,0C0h,1Ch,0C0h,1Eh,0C0h,1Fh,0C0h,1Eh,80h,00h	; AA20 ................
	db 80h,21h,80h,23h,80h,03h,0C0h,07h,0C0h,17h,0C0h,10h,0C0h,01h,80h,21h	; AA30 .!.#...........!
	db 80h,21h,80h,26h,0C0h,13h,0C4h,10h,0EFh,00h,0FFh,00h,00h,00h,00h,0FFh	; AA40 .!.&............
	db 00h,00h,00h,00h,00h,1Fh,00h,3Fh,00h,7Fh,00h,0FFh,00h,03h,00h,00h	; AA50 .......?........
	db 00h,21h,00h,21h,00h,83h,00h,0FFh,00h,0DFh,00h,0Eh,00h,01h,00h,03h	; AA60 .!.!............
	db 00h,01h,00h,0E1h,00h,0F2h,00h,0Ah,0F1h,04h,0FBh,00h,7Fh,00h,0Fh,80h	; AA70 ................
	db 07h,70h,03h,08h,01h,0F4h,00h,82h,00h,02h,00h,82h,01h,0E0h,01h,1Ch	; AA80 .p..............
	db 00h,0F6h,00h,0F6h,00h,0F6h,00h,0FEh,01h,6Ch,03h,0F0h,07h,0F0h,07h,0F0h	; AA90 .........l......
	db 07h,0F0h,0Fh,0E0h,1Fh,00h,0FFh,00h,0FFh,00h,0FFh,00h,0FEh,00h,0F8h,01h	; AAA0 ................
	db 0F0h,06h,0F0h,04h,0E0h,0Ch,0C0h,1Ch,0C0h,1Eh,0C0h,1Fh,0C0h,1Eh,80h,00h	; AAB0 ................
	db 80h,21h,80h,23h,80h,03h,0C0h,07h,0C0h,17h,0C0h,10h,0C0h,01h,80h,21h	; AAC0 .!.#...........!
	db 80h,21h,80h,24h,0C0h,14h,0C0h,14h,0E0h,07h,0F8h,00h,00h,00h,00h,0FFh	; AAD0 .!.$............
	db 00h,00h,00h,00h,00h,1Fh,00h,3Fh,00h,7Fh,00h,0FFh,00h,03h,00h,00h	; AAE0 .......?........
	db 00h,21h,00h,21h,00h,83h,00h,0FFh,00h,0DFh,00h,0Fh,00h,01h,00h,03h	; AAF0 .!.!............
	db 00h,01h,00h,61h,00h,32h,00h,6Ah,11h,0C4h,3Bh,00h,7Fh,00h,0Fh,80h	; AB00 ...a.2.j..;.....
	db 07h,70h,03h,08h,01h,0F4h,00h,82h,00h,02h,00h,82h,01h,0E0h,01h,1Ch	; AB10 .p..............
	db 00h,0F6h,00h,0F6h,00h,0F6h,00h,0FEh,01h,0ECh,03h,0F0h,07h,0F0h,07h,0F0h	; AB20 ................
	db 07h,0F0h,0Fh,0E0h,1Fh,00h,0FFh,00h,0FFh,00h,0FFh,00h,0FFh,00h,0FFh,00h	; AB30 ................
	db 0FFh,00h,0F2h,00h,0E0h,0Dh,0C0h,1Bh,0C0h,04h,0C0h,00h,0E0h,04h,0E0h,0Fh	; AB40 ................
	db 0C0h,1Fh,0C0h,11h,0E0h,0Fh,0F0h,07h,0F8h,01h,0F8h,03h,0F8h,03h,0FCh,00h	; AB50 ................
	db 0FEh,00h,0FCh,01h,0FCh,01h,0FEh,00h,0FFh,00h,0FFh,00h,0FFh,00h,0FFh,00h	; AB60 ................
	db 0FFh,00h,7Fh,00h,3Fh,80h,1Fh,0C0h,1Fh,0C0h,1Fh,80h,0Ch,60h,08h,0E3h	; AB70 ....?........`..
	db 00h,0E5h,00h,0EEh,00h,0EAh,00h,0DEh,00h,0BDh,00h,0C5h,00h,0BBh,00h,7Bh	; AB80 ...............{
	db 00h,0F8h,00h,0FBh,00h,50h,0Fh,00h,0FFh,00h,0FFh,00h,0FFh,00h,0FFh,00h	; AB90 .....P..........
	db 0FFh,00h,0FFh,00h,0FFh,00h,0FFh,00h,0FFh,00h,0FFh,00h,7Fh,00h,1Fh,80h	; ABA0 ................
	db 0Fh,0A0h,07h,70h,03h,0D8h,03h,0D8h,01h,7Ch,01h,0A0h,00h,5Eh,00h,0DEh	; ABB0 ...p.....|...^..
	db 00h,3Eh,00h,7Eh,01h,54h,83h,00h,0FFh,00h,0FFh,00h,0FFh,00h,0FFh,00h	; ABC0 .>.~.T..........
	db 0FFh,00h,0C9h,00h,80h,36h,00h,6Fh,00h,13h,00h,02h,80h,11h,80h,3Fh	; ABD0 .....6.o.......?
	db 00h,7Fh,00h,47h,00h,47h,80h,3Fh,0C0h,06h,0E0h,0Fh,0E0h,0Eh,0F0h,01h	; ABE0 ...G.G.?........
	db 0FCh,01h,0FCh,01h,0FEh,00h,0FFh,00h,0FFh,00h,0FFh,00h,0FFh,00h,0FFh,00h	; ABF0 ................
	db 0FFh,00h,0FFh,00h,0FFh,00h,7Fh,00h,7Fh,00h,7Fh,00h,31h,80h,20h,8Eh	; AC00 ............1. .
	db 00h,96h,00h,0B9h,00h,0ABh,00h,7Bh,00h,0F5h,00h,1Eh,00h,0EDh,00h,0EFh	; AC10 .......{........
	db 00h,0F0h,00h,0FAh,00h,0A8h,07h,00h,0FFh,00h,0FFh,00h,0FFh,00h,0FFh,00h	; AC20 ................
	db 0FFh,00h,0FFh,00h,0FFh,00h,0FFh,00h,0FFh,00h,0FFh,00h,0FFh,00h,7Fh,00h	; AC30 ................
	db 3Fh,80h,1Fh,0C0h,0Fh,60h,0Fh,60h,07h,0F0h,0Fh,80h,07h,70h,03h,78h	; AC40 ?....`.`.....p.x
	db 01h,0FCh,00h,0FEh,00h,56h,81h,00h,0FFh,00h,0FFh,00h,0FFh,00h,0FFh,00h	; AC50 .....V..........
	db 0FFh,00h,0FFh,00h,0FFh,00h,0FFh,00h,0FEh,00h,0FCh,01h,0F8h,03h,0F8h,03h	; AC60 ................
	db 0E0h,00h,0C0h,1Bh,80h,37h,80h,09h,80h,01h,0C0h,1Ch,80h,3Fh,00h,7Fh	; AC70 .....7.......?..
	db 00h,63h,00h,63h,80h,1Fh,0E0h,00h,0FFh,00h,0FFh,00h,0FFh,00h,0FFh,00h	; AC80 .c.c............
	db 0FFh,00h,0FDh,00h,0F8h,02h,0C0h,07h,00h,3Ah,00h,0DCh,00h,59h,00h,66h	; AC90 .........:...Y.f
	db 00h,5Fh,00h,3Fh,00h,0B8h,00h,0B7h,00h,0Fh,00h,0DBh,00h,0DBh,00h,0DBh	; ACA0 ._.?............
	db 00h,9Bh,20h,87h,70h,07h,0F0h,06h,0F0h,06h,0F9h,00h,0FFh,00h,0FFh,00h	; ACB0 .. .p...........
	db 0FFh,00h,0FFh,00h,0C7h,00h,03h,38h,01h,0FCh,00h,0FEh,00h,0FEh,00h,0F2h	; ACC0 .......8........
	db 01h,4Ch,01h,2Ch,00h,6Eh,00h,6Ah,00h,66h,00h,66h,00h,66h,00h,6Eh	; ACD0 .L.,.n.j.f.f.f.n
	db 00h,6Eh,00h,6Eh,01h,64h,1Bh,40h,0BFh,00h,0FFh,00h,0FFh,00h,0FFh,00h	; ACE0 .n.n.d.@........
	db 0FFh,00h,0FFh,00h,0FFh,00h,0FFh,00h,0F8h,00h,0F0h,07h,0E0h,0Eh,0E0h,00h	; ACF0 ................
	db 0C0h,1Bh,80h,37h,80h,09h,80h,01h,0C0h,1Ch,80h,3Fh,00h,7Fh,00h,67h	; AD00 ...7.......?...g
	db 00h,7Fh,80h,1Fh,0E0h,00h,0FFh,00h,0FFh,00h,0FFh,00h,0FFh,00h,0FFh,00h	; AD10 ................
	db 0FFh,00h,0F1h,00h,0E0h,0Eh,80h,07h,00h,7Ah,00h,0A8h,00h,0C6h,00h,5Fh	; AD20 .........z....._
	db 00h,3Fh,00h,0BEh,00h,0A1h,00h,2Dh,00h,0DDh,00h,0DDh,00h,0DDh,00h,9Dh	; AD30 .?.....-........
	db 00h,9Dh,40h,19h,0C0h,19h,0C0h,19h,0E2h,08h,0F7h,00h,0FFh,00h,0FFh,00h	; AD40 ..@.............
	db 0FFh,00h,0C7h,00h,83h,38h,01h,7Ch,00h,0FEh,00h,0FEh,00h,0FEh,00h,62h	; AD50 .....8.|.......b
	db 00h,5Ch,00h,0BCh,00h,0BCh,00h,0B4h,00h,0B4h,00h,0B2h,01h,0B4h,03h,0B0h	; AD60 .\..............
	db 07h,0B0h,07h,0B0h,07h,0B0h,0Fh,20h,0DFh,00h,0FFh,00h,0FFh,00h,0FFh,00h	; AD70 ....... ........
	db 0FEh,00h,0FCh,01h,0FCh,01h,0FEh,00h,0FEh,00h,0FCh,01h,0FCh,01h,0F8h,03h	; AD80 ................
	db 0F8h,03h,0F8h,03h,0F8h,03h,0FCh,01h,0FCh,01h,0FEh,00h,0FEh,00h,0FEh,00h	; AD90 ................
	db 0FFh,00h,0FFh,00h,0FFh,00h,0FFh,00h,0FFh,00h,0FFh,00h,0FCh,00h,0F8h,03h	; ADA0 ................
	db 10h,04h,00h,0EFh,00h,0EFh,00h,5Eh,00h,19h,00h,0C7h,00h,0BFh,00h,0BFh	; ADB0 .......^........
	db 00h,0BFh,00h,0FFh,00h,0BFh,00h,0BFh,00h,5Fh,00h,6Fh,00h,0EEh,00h,0F7h	; ADC0 ........._.o....
	db 00h,7Ah,00h,5Dh,00h,6Fh,80h,2Eh,0C0h,1Ch,0E1h,00h,0FFh,00h,7Fh,00h	; ADD0 .z.].o..........
	db 3Fh,80h,3Fh,80h,7Fh,00h,0FFh,00h,1Fh,00h,0Fh,40h,07h,0A0h,07h,0D0h	; ADE0 ?.?........@....
	db 07h,0A0h,07h,0D0h,07h,0A0h,07h,0C0h,0Fh,0A0h,0Fh,40h,0Fh,80h,1Fh,40h	; ADF0 ...........@...@
	db 1Fh,80h,3Fh,00h,3Fh,00h,7Fh,00h,0FFh,00h,0FFh,00h,0FFh,00h,0FEh,00h	; AE00 ..?.?...........
	db 0FCh,01h,0FCh,01h,0FEh,00h,0FCh,00h,0F8h,03h,0F0h,07h,0E0h,0Fh,0E0h,0Eh	; AE10 ................
	db 0C0h,1Eh,0C0h,1Fh,0C0h,1Fh,0C0h,1Fh,0E0h,0Fh,0E0h,0Eh,0F0h,06h,0F8h,02h	; AE20 ................
	db 0FCh,01h,0FCh,01h,0FEh,00h,0FEh,00h,0FFh,00h,0FFh,00h,0FCh,00h,38h,03h	; AE30 ..............8.
	db 10h,0C4h,00h,0EFh,00h,6Eh,00h,19h,00h,0C7h,00h,0BFh,00h,7Fh,00h,0FFh	; AE40 .....n..........
	db 00h,0FFh,00h,0FFh,00h,0FFh,00h,7Fh,00h,7Fh,00h,0BFh,00h,0DFh,00h,0DEh	; AE50 ................
	db 00h,0EFh,00h,0F0h,00h,0BFh,00h,0DFh,00h,6Eh,90h,00h,0FFh,00h,7Fh,00h	; AE60 .........n......
	db 3Fh,80h,1Fh,80h,0Fh,00h,07h,0A0h,03h,50h,01h,0A8h,01h,0D4h,01h,0E8h	; AE70 ?........P......
	db 01h,0D4h,01h,0E8h,01h,0D0h,03h,0A8h,03h,0D0h,03h,0A0h,07h,50h,07h,0A0h	; AE80 .............P..
	db 0Fh,40h,1Fh,80h,3Fh,80h,3Fh,00h,7Fh,00h,0FFh,00h,0FFh,00h,0FCh,00h	; AE90 .@..?.?.........
	db 0F8h,03h,0F0h,03h,0E0h,0Dh,0C0h,1Eh,80h,37h,00h,7Fh,00h,7Fh,00h,78h	; AEA0 .........7.....x
	db 00h,77h,88h,23h,0DCh,00h,0FFh,00h,0FFh,00h,0FFh,00h,0FFh,00h,0FFh,00h	; AEB0 .w.#............
	db 0FFh,00h,0FFh,00h,0FFh,00h,0FFh,00h,0FFh,00h,0FFh,00h,0C1h,00h,00h,3Eh	; AEC0 ...............>
	db 00h,0FFh,00h,0CFh,00h,0A7h,00h,87h,00h,4Fh,00h,7Fh,00h,1Bh,00h,0EBh	; AED0 .........O......
	db 00h,0EBh,00h,0D7h,00h,16h,80h,37h,0C0h,1Bh,80h,0Ch,00h,71h,00h,7Bh	; AEE0 .......7.....q.{
	db 00h,53h,08h,43h,0B8h,03h,0FCh,00h,0FFh,00h,0FFh,00h,0FFh,00h,7Fh,00h	; AEF0 .S.C............
	db 3Fh,80h,1Fh,0C0h,1Fh,0C0h,0Fh,0E0h,0Fh,0E0h,0Fh,0E0h,07h,0F0h,0Fh,80h	; AF00 ?...............
	db 07h,0F0h,03h,0F8h,01h,0DCh,00h,6Eh,01h,0B4h,03h,00h,01h,0ECh,00h,0F6h	; AF10 .......n........
	db 00h,0C6h,10h,46h,30h,06h,0F8h,02h,0F8h,02h,0FDh,00h,0FFh,00h,0FFh,00h	; AF20 ...F0...........
	db 0FFh,00h,0FFh,00h,0FEh,00h,0E0h,01h,0C0h,1Eh,80h,3Fh,00h,7Bh,00h,7Fh	; AF30 ...........?.{..
	db 00h,73h,0Ch,40h,0BEh,00h,0F8h,01h,0F0h,07h,0F8h,03h,0FCh,00h,0FFh,00h	; AF40 .s.@............
	db 0FFh,00h,0FEh,00h,0FCh,01h,0F8h,03h,0FCh,00h,0FFh,00h,0FFh,00h,0FFh,00h	; AF50 ................
	db 0FFh,00h,0E0h,00h,00h,1Fh,00h,0FFh,00h,0E7h,00h,53h,00h,43h,00h,0A7h	; AF60 ...........S.C..
	db 00h,0BFh,00h,3Fh,00h,0DBh,00h,0DBh,00h,0DBh,00h,0D7h,00h,36h,80h,37h	; AF70 ...?.........6.7
	db 80h,3Bh,00h,1Ch,00h,0C3h,00h,3Fh,00h,6Ah,95h,00h,0FFh,00h,0FFh,00h	; AF80 .;.....?.j......
	db 0FFh,00h,0FFh,00h,7Fh,00h,3Fh,80h,1Fh,0C0h,1Fh,0C0h,0Fh,0E0h,0Fh,0E0h	; AF90 ......?.........
	db 07h,0F0h,07h,0F0h,07h,0F0h,07h,10h,0Fh,0E0h,07h,0F0h,03h,0D8h,01h,6Ch	; AFA0 ...............l
	db 00h,0B6h,01h,00h,03h,38h,01h,98h,00h,0CEh,31h,00h,0FFh,00h,0FFh,00h	; AFB0 .....8....1.....
	db 0FFh,00h,0FFh,00h,0FFh,00h,0FFh,00h,0FFh,00h,0FFh,00h,0FFh,00h,0E1h,00h	; AFC0 ................
	db 80h,1Eh,00h,6Bh,00h,7Fh,80h,01h,80h,3Eh,0C0h,0Fh,0F0h,00h,0FFh,00h	; AFD0 ...k.....>......
	db 0FFh,00h,0FFh,00h,0FFh,00h,0FFh,00h,0FFh,00h,0FFh,00h,0FFh,00h,0FFh,00h	; AFE0 ................
	db 0FFh,00h,0F9h,00h,0F0h,06h,0E0h,0Dh,0F0h,02h,0F0h,02h,0E0h,08h,0E0h,0Fh	; AFF0 ................
	db 00h,07h,00h,0FFh,00h,0FFh,00h,0F0h,00h,0Fh,00h,0FFh,00h,00h,0FFh,00h	; B000 ................
	db 0FFh,00h,0FFh,00h,0FFh,00h,0FFh,00h,0FFh,00h,0FFh,00h,0FFh,00h,0FFh,00h	; B010 ................
	db 0FFh,00h,3Fh,00h,1Fh,0C0h,0Fh,0E0h,03h,60h,01h,4Ch,00h,2Eh,00h,0FEh	; B020 ..?......`.L....
	db 00h,86h,00h,0EAh,00h,8Eh,00h,7Eh,00h,0FEh,00h,0F6h,01h,0ECh,03h,18h	; B030 .......~........
	db 0E7h,00h,0FFh,00h,0FFh,00h,0FFh,00h,0FFh,00h,0FFh,00h,0FFh,00h,0FFh,00h	; B040 ................
	db 0FFh,00h,0FFh,00h,0FFh,00h,0FFh,00h,0FFh,00h,0FFh,00h,0E1h,00h,80h,1Eh	; B050 ................
	db 00h,6Bh,00h,7Fh,80h,01h,0FEh,00h,0FEh,00h,0F8h,01h,0F0h,04h,0E0h,0Bh	; B060 .k..............
	db 0F0h,04h,0E0h,08h,0F0h,07h,0F8h,00h,0FFh,00h,0FFh,00h,0FFh,00h,0FFh,00h	; B070 ................
	db 0FFh,00h,0F9h,00h,0F0h,06h,0E0h,0Dh,0F0h,02h,0F0h,02h,0E0h,08h,00h,0Fh	; B080 ................
	db 00h,0FFh,00h,0FFh,00h,0F0h,00h,00h,00h,50h,00h,21h,00h,0C4h,00h,13h	; B090 .........P.!....
	db 00h,8Fh,00h,7Eh,01h,0F0h,0Fh,00h,0FFh,00h,0FFh,00h,0FFh,00h,0FFh,00h	; B0A0 ...~............
	db 0FFh,00h,3Fh,00h,1Fh,0C0h,0Fh,0E0h,03h,60h,01h,4Ch,00h,2Eh,00h,0FEh	; B0B0 ..?......`.L....
	db 00h,86h,00h,0EAh,00h,0Eh,00h,2Eh,00h,5Eh,00h,3Eh,01h,0FCh,03h,0F8h	; B0C0 .........^.>....
	db 07h,0C0h,3Fh,00h,0FFh,00h,0FFh,00h,0FFh,00h,0FFh,00h,0FFh,00h,0FFh,00h	; B0D0 ..?.............
	db 0FFh,00h,0FFh,00h,0FFh,00h,0FFh,00h,0FFh,00h,0FFh,00h,0FFh,00h,0FFh,00h	; B0E0 ................
	db 0FFh,00h,0E7h,00h,0C2h,18h,0C0h,11h,0E0h,0Fh,0C0h,19h,80h,39h,00h,7Fh	; B0F0 .............9..
	db 00h,1Fh,00h,73h,80h,0Fh,0F0h,00h,0F0h,06h,0F9h,00h,0FEh,00h,0F0h,01h	; B100 ...s............
	db 0E0h,0Eh,0E0h,08h,0C0h,16h,0C0h,1Dh,0C0h,1Fh,0C0h,1Fh,0E0h,0Fh,0F0h,03h	; B110 ................
	db 0FCh,00h,30h,00h,00h,0CFh,00h,0DFh,00h,0DFh,00h,0BFh,00h,0FFh,00h,0FDh	; B120 ..0.............
	db 00h,0FDh,00h,0BEh,00h,77h,00h,60h,00h,0E6h,19h,00h,1Fh,00h,0Fh,0E0h	; B130 .....w.`........
	db 07h,10h,07h,10h,0Fh,60h,1Fh,80h,07h,00h,03h,0F8h,01h,0FCh,01h,0FCh	; B140 .....`..........
	db 00h,1Eh,0E0h,0Eh,60h,0Eh,20h,8Eh,01h,9Ch,03h,0F8h,07h,0E0h,07h,0F0h	; B150 ....`. .........
	db 03h,0F8h,01h,0FCh,00h,0Eh,0E0h,0Eh,0C1h,1Ch,0E3h,00h,0FFh,00h,0FFh,00h	; B160 ................
	db 0FFh,00h,0FFh,00h,0FFh,00h,0FFh,00h,0FFh,00h,0FFh,00h,0FFh,00h,0FFh,00h	; B170 ................
	db 0FFh,00h,0E7h,00h,0C2h,18h,0C0h,11h,0E0h,0Fh,0C0h,19h,80h,39h,00h,7Fh	; B180 .............9..
	db 00h,1Fh,00h,73h,80h,0Fh,0F0h,00h,0FCh,01h,0FEh,00h,0FFh,00h,0FCh,00h	; B190 ...s............
	db 0F8h,03h,0F0h,04h,0E0h,09h,0E0h,0Ah,0E0h,0Eh,0E0h,0Fh,0F0h,07h,0F8h,01h	; B1A0 ................
	db 0F8h,00h,20h,07h,00h,0DFh,00h,0DFh,00h,0DFh,00h,0BBh,00h,0F7h,00h,0F7h	; B1B0 .. .............
	db 00h,0FBh,00h,0BDh,00h,0D4h,00h,19h,00h,0BBh,44h,00h,1Fh,00h,0Fh,0E0h	; B1C0 ..........D.....
	db 07h,10h,07h,10h,07h,10h,0Fh,0A0h,0Fh,0E0h,07h,0D0h,03h,0F8h,03h,0F8h	; B1D0 ................
	db 03h,78h,01h,3Ch,01h,9Ch,01h,0DCh,01h,0ECh,01h,0ECh,01h,0FCh,03h,0F8h	; B1E0 .x.<............
	db 07h,0C0h,0Fh,0E0h,0Fh,0E0h,1Fh,0C0h,3Fh,80h,7Fh,00h,0FFh,00h,0FCh,00h	; B1F0 ........?.......
	db 0F0h,03h,0E0h,0Ch,0C0h,10h,0C0h,10h,0C0h,10h,0C0h,10h,0C0h,16h,0E0h,0Bh	; B200 ................
	db 0E0h,09h,0C0h,0Ch,80h,27h,00h,4Eh,00h,5Ch,80h,3Fh,00h,7Fh,00h,40h	; B210 .....'.N.\.?...@
	db 80h,3Fh,00h,60h,80h,3Fh,0C0h,01h,0FEh,00h,0FFh,00h,0C0h,00h,00h,3Fh	; B220 .?.`.?.........?
	db 00h,0C0h,00h,00h,00h,00h,00h,40h,00h,80h,00h,80h,00h,0Ch,00h,7Ah	; B230 .......@.......z
	db 00h,0E2h,00h,0C4h,00h,0FCh,00h,0B8h,00h,9Fh,00h,0FFh,00h,0FFh,00h,0Fh	; B240 ................
	db 00h,0F3h,00h,1Ch,00h,0FFh,00h,0FFh,00h,00h,0FFh,00h,7Fh,00h,1Fh,80h	; B250 ................
	db 0Fh,60h,07h,10h,03h,08h,01h,04h,01h,04h,00h,42h,01h,8Ch,00h,1Eh	; B260 .`.........B....
	db 00h,1Ah,00h,0Ah,00h,0Eh,01h,0Ch,00h,02h,01h,84h,00h,0C2h,00h,0C2h	; B270 ................
	db 00h,0C2h,00h,0C2h,00h,5Ah,21h,84h,7Bh,00h,0FFh,00h,0FFh,00h,0FCh,00h	; B280 .....Z!.{.......
	db 0F0h,03h,0E0h,0Ch,0C0h,10h,0C0h,10h,0C0h,10h,0C0h,10h,0C0h,16h,0E0h,0Bh	; B290 ................
	db 0E0h,09h,0C0h,0Ch,80h,27h,00h,4Eh,00h,5Ch,80h,3Fh,00h,78h,00h,60h	; B2A0 .....'.N.\.?.x.`
	db 00h,60h,00h,61h,80h,20h,0C0h,13h,0E0h,0Fh,0F0h,00h,0C0h,00h,00h,3Fh	; B2B0 .`.a. .........?
	db 00h,0C0h,00h,00h,00h,00h,00h,40h,00h,80h,00h,80h,00h,0Ch,00h,7Ah	; B2C0 .......@.......z
	db 00h,0E2h,00h,0C4h,00h,0FCh,00h,0B8h,00h,9Fh,00h,0FFh,00h,07h,00h,03h	; B2D0 ................
	db 00h,0A9h,00h,55h,00h,09h,00h,0E1h,00h,7Fh,80h,00h,7Fh,00h,1Fh,80h	; B2E0 ...U............
	db 0Fh,60h,07h,10h,03h,08h,01h,04h,01h,04h,00h,42h,01h,8Ch,00h,1Eh	; B2F0 .`.........B....
	db 00h,1Ah,00h,0Ah,00h,0Eh,01h,0Ch,00h,02h,01h,84h,00h,0C2h,00h,0C2h	; B300 ................
	db 00h,0C2h,00h,0C2h,00h,0DAh,21h,84h,7Bh,00h,0FFh,00h,0FFh,00h,0FFh,00h	; B310 ......!.{.......
	db 0FFh,00h,0CEh,00h,84h,31h,00h,7Bh,00h,18h,04h,10h,8Eh,00h,8Eh,20h	; B320 .....1.{....... 
	db 8Eh,20h,8Eh,20h,8Eh,20h,8Ch,21h,84h,31h,80h,33h,80h,33h,80h,33h	; B330 . . . .!.1.3.3.3
	db 0C0h,03h,80h,3Fh,00h,7Fh,00h,4Fh,80h,3Fh,0C0h,00h,0FFh,00h,0FFh,00h	; B340 ...?...O.?......
	db 0FFh,00h,7Fh,00h,3Fh,80h,10h,0C0h,00h,0CEh,00h,0BFh,00h,0Fh,00h,0B7h	; B350 ....?...........
	db 00h,0BAh,00h,0BCh,00h,0BBh,00h,0BBh,00h,0BAh,00h,0BDh,00h,42h,00h,7Fh	; B360 .............B..
	db 00h,1Fh,00h,67h,00h,0F8h,00h,0FFh,00h,0FFh,00h,00h,0FFh,00h,0FFh,00h	; B370 ...g............
	db 0FFh,00h,0FFh,00h,0FFh,00h,7Fh,00h,1Fh,80h,0Fh,60h,07h,70h,07h,70h	; B380 ...........`.p.p
	db 03h,28h,03h,0D8h,03h,48h,03h,0A8h,07h,10h,03h,0D8h,07h,00h,03h,78h	; B390 .(...H.........x
	db 01h,0B4h,00h,0AEh,00h,1Eh,00h,0FEh,01h,0FCh,03h,00h,0FFh,00h,0FFh,00h	; B3A0 ................
	db 0FFh,00h,0E4h,00h,0C0h,1Bh,80h,37h,80h,09h,80h,09h,0C4h,00h,0C4h,11h	; B3B0 .......7........
	db 0C4h,11h,0C4h,11h,0C4h,11h,0C4h,11h,84h,31h,80h,33h,80h,33h,80h,33h	; B3C0 .........1.3.3.3
	db 80h,0Fh,00h,7Fh,00h,47h,00h,47h,80h,3Fh,0C0h,00h,0FFh,00h,0FFh,00h	; B3D0 .....G.G.?......
	db 0F0h,00h,0C0h,0Eh,00h,3Fh,00h,8Fh,00h,0B7h,00h,3Ah,00h,7Ch,00h,7Bh	; B3E0 .....?.....:.|.{
	db 00h,7Bh,00h,3Ah,00h,45h,00h,7Eh,00h,7Fh,00h,1Fh,00h,67h,00h,78h	; B3F0 .{.:.E.~.....g.x
	db 00h,0FFh,00h,0FBh,00h,0FBh,00h,0F3h,0Ch,0C1h,3Eh,00h,0FFh,00h,0FFh,00h	; B400 ..........>.....
	db 7Fh,00h,1Fh,80h,0Fh,60h,07h,70h,07h,70h,03h,28h,03h,0D8h,03h,48h	; B410 .....`.p.p.(...H
	db 03h,0A8h,03h,10h,03h,0D8h,03h,00h,03h,78h,07h,0B0h,0Fh,0A0h,1Fh,00h	; B420 .........x......
	db 0Fh,0E0h,07h,0F0h,03h,0F8h,03h,0F8h,07h,0F0h,0Fh,00h,0FCh,00h,0F8h,03h	; B430 ................
	db 0F0h,07h,0F8h,01h,0F8h,00h,0F8h,00h,0F8h,00h,0FCh,00h,0F8h,02h,0F0h,07h	; B440 ................
	db 0F8h,00h,0FCh,01h,0FCh,01h,0E0h,01h,0C0h,15h,0C0h,19h,0C0h,19h,0E0h,0Ch	; B450 ................
	db 0F0h,01h,0F0h,07h,0E0h,0Fh,0E0h,0Eh,0F0h,00h,0FFh,00h,43h,00h,01h,0BCh	; B460 ............C...
	db 00h,7Eh,00h,1Eh,00h,8Ch,00h,83h,00h,1Fh,00h,4Fh,00h,2Eh,00h,0AFh	; B470 .~.........O....
	db 00h,0AFh,00h,6Eh,00h,27h,00h,47h,00h,70h,00h,67h,00h,27h,00h,25h	; B480 ...n.'.G.p.g.'.%
	db 00h,0A3h,00h,90h,00h,74h,00h,0F0h,00h,0FFh,00h,00h,0FFh,00h,0FFh,00h	; B490 .....t..........
	db 0FFh,00h,3Fh,00h,1Fh,0C0h,3Fh,80h,3Fh,80h,3Fh,80h,3Fh,00h,1Fh,0C0h	; B4A0 ..?...?.?.?.?...
	db 1Fh,0C0h,0Fh,0E0h,07h,70h,07h,30h,07h,0F0h,0Fh,60h,0Fh,40h,0Fh,80h	; B4B0 .....p.0...`.@..
	db 07h,90h,07h,30h,07h,70h,0Fh,00h,1Fh,0C0h,3Fh,00h,0FFh,00h,0FFh,00h	; B4C0 ...0.p....?.....
	db 0FFh,00h,0FFh,00h,0FFh,00h,0FFh,00h,0FFh,00h,0FFh,00h,0FFh,00h,0FFh,00h	; B4D0 ................
	db 0FFh,00h,0FFh,00h,0F8h,00h,0F0h,05h,0F0h,06h,0F0h,06h,0F8h,03h,0F8h,03h	; B4E0 ................
	db 0FCh,00h,0FFh,00h,0FFh,00h,0FFh,00h,0FFh,00h,0FFh,00h,0FFh,00h,0C4h,00h	; B4F0 ................
	db 80h,3Bh,00h,77h,80h,11h,80h,08h,80h,08h,80h,01h,0C0h,04h,80h,22h	; B500 .;.w..........."
	db 00h,7Ah,80h,0Ah,40h,16h,00h,93h,00h,0D4h,00h,0D7h,00h,47h,00h,31h	; B510 .z..@........G.1
	db 00h,5Ch,00h,2Eh,00h,57h,00h,2Bh,80h,15h,0C0h,00h,0FFh,00h,3Fh,00h	; B520 .\...W.+......?.
	db 1Fh,0C0h,0Fh,0E0h,03h,0E0h,01h,0CCh,03h,38h,03h,0F8h,03h,0F8h,00h,0F0h	; B530 .........8......
	db 00h,0EFh,00h,0FFh,00h,70h,00h,7Dh,00h,7Ch,00h,73h,00h,67h,00h,66h	; B540 .....p.}.|.s.g.f
	db 00h,71h,00h,78h,00h,3Eh,01h,80h,3Fh,80h,7Fh,00h,0FFh,00h,0FFh,00h	; B550 .q.x.>..?.......
	db 0FFh,00h,0FFh,00h,0FFh,00h,0FFh,00h,0FFh,00h,0FFh,00h,0FFh,00h,0FFh,00h	; B560 ................
	db 7Fh,00h,3Fh,80h,3Fh,80h,3Fh,80h,3Fh,80h,3Fh,00h,1Fh,0C0h,1Fh,0C0h	; B570 ..?.?.?.?.?.....
	db 3Fh,80h,7Fh,00h,0FFh,00h,0FFh,00h,0FFh,00h,0FFh,00h,0FFh,00h,0FFh,00h	; B580 ?...............
	db 0FFh,00h,0FFh,00h,0FFh,00h,0FFh,00h,0FFh,00h,0FFh,00h,0FFh,00h,0FFh,00h	; B590 ................
	db 0FFh,00h,0FFh,00h,0FFh,00h,0FFh,00h,0FFh,00h,0FFh,00h,0FFh,00h,0FEh,00h	; B5A0 ................
	db 0FEh,00h,0FEh,00h,0FEh,00h,0FFh,00h,0FFh,00h,0FFh,00h,0FFh,00h,0C4h,00h	; B5B0 ................
	db 80h,3Bh,00h,77h,80h,11h,80h,08h,80h,08h,80h,01h,0C0h,04h,80h,22h	; B5C0 .;.w..........."
	db 00h,78h,80h,10h,0E0h,06h,0F0h,07h,0E0h,0Bh,80h,0Eh,00h,66h,00h,90h	; B5D0 .x...........f..
	db 00h,4Bh,00h,0ADh,00h,54h,00h,2Ah,80h,00h,0FCh,00h,0FFh,00h,3Fh,00h	; B5E0 .K...T.*......?.
	db 1Fh,0C0h,0Fh,0E0h,03h,0E0h,01h,0CCh,03h,38h,03h,0F8h,03h,0F8h,01h,0FCh	; B5F0 .........8......
	db 01h,0F4h,00h,0DAh,00h,0DAh,00h,1Ah,00h,5Ah,00h,0F3h,00h,07h,00h,07h	; B600 .........Z......
	db 00h,0B9h,00h,3Fh,00h,1Fh,00h,20h,00h,7Fh,00h,00h,0FFh,00h,0FFh,00h	; B610 ...?... ........
	db 0FFh,00h,0FFh,00h,0FFh,00h,0FFh,00h,0FFh,00h,0FFh,00h,0FFh,00h,0FFh,00h	; B620 ................
	db 0FFh,00h,0FFh,00h,0FFh,00h,0FFh,00h,0FFh,00h,7Fh,00h,7Fh,00h,3Fh,80h	; B630 ..............?.
	db 3Fh,80h,1Fh,0C0h,3Fh,00h,3Fh,80h,7Fh,00h,0FFh,00h,0FFh,0FFh,0FFh,0FFh	; B640 ?...?.?.........
	db 0FFh,0FFh,0FFh,0FFh,0FFh,0FFh,0FEh,0FEh,0FDh,0FDh,0FAh,0FAh,0FDh,0FDh,0FAh,0AAh	; B650 ................
	db 0D5h,55h,0AAh,0AAh,55h,55h,0AAh,0AAh,55h,0D5h,0AAh,0EAh,0F5h,0FDh,0FAh,0FAh	; B660 .U..UU..U.......
	db 0FDh,0FDh,0FEh,0FEh,0FDh,0FDh,0FEh,0FEh,0FFh,0FFh,0FFh,0FFh,0D7h,0D7h,0ABh,0ABh	; B670 ................
	db 55h,55h,0AAh,0AAh,55h,55h,0AAh,0AAh,55h,55h,0AAh,0AAh,55h,55h,0AAh,0AAh	; B680 UU..UU..UU..UU..
	db 55h,55h,0AAh,0AAh,55h,55h,0AAh,0AAh,55h,55h,0AAh,0AAh,55h,55h,0AAh,0AAh	; B690 UU..UU..UU..UU..
	db 55h,55h,0AAh,0AAh,55h,55h,0BAh,0BAh,7Dh,7Dh,0FFh,0FFh,0FFh,0FFh,0FFh,0FFh	; B6A0 UU..UU..}}......
	db 0FFh,0FFh,0FFh,0FFh,0FFh,0FFh,0FFh,0FFh,75h,5Fh,0ABh,0BFh,55h,5Fh,0ABh,0ABh	; B6B0 ........u_..U_..
	db 55h,55h,0ABh,0AAh,57h,55h,0AFh,0AAh,5Fh,55h,0BFh,0ABh,5Fh,5Fh,0BFh,0BFh	; B6C0 UU..WU.._U..__..
	db 5Fh,5Fh,0BFh,0BFh,7Fh,7Fh,0FFh,0FFh,0FFh,0FFh,0FFh,0FFh,0FFh,00h,0FEh,00h	; B6D0 __..............
	db 0FCh,01h,0FCh,01h,0F8h,01h,0F0h,05h,0E0h,08h,0E0h,0Ch,0C0h,0Eh,80h,3Dh	; B6E0 ...............=
	db 80h,3Dh,00h,76h,00h,76h,00h,66h,00h,76h,80h,0Eh,00h,76h,00h,7Ah	; B6F0 .=.v.v.f.v...v.z
	db 00h,7Ah,00h,61h,80h,27h,0C0h,0Fh,0E0h,0Fh,0F0h,00h,11h,00h,00h,0EEh	; B700 .z.a.'..........
	db 00h,0EFh,00h,29h,00h,29h,00h,29h,00h,0EEh,00h,11h,00h,0FEh,00h,0FEh	; B710 ...).).)........
	db 00h,0C6h,00h,0FEh,00h,0C6h,00h,82h,00h,82h,00h,0FEh,00h,0FEh,00h,0FEh	; B720 ................
	db 00h,7Ch,00h,93h,00h,0EFh,00h,0EFh,00h,0EFh,10h,00h,0FFh,00h,0FFh,00h	; B730 .|..............
	db 7Fh,00h,7Fh,00h,3Fh,00h,0Fh,40h,07h,70h,0Fh,40h,07h,0A0h,03h,78h	; B740 ....?..@.p.@...x
	db 03h,0F8h,01h,0DCh,01h,0DCh,01h,0CCh,01h,0DCh,03h,0E0h,01h,0DCh,01h,0BCh	; B750 ................
	db 01h,0BCh,01h,0Ch,03h,0C8h,07h,0E0h,0Fh,0E0h,1Fh,00h,0FFh,00h,0FEh,00h	; B760 ................
	db 0FCh,01h,0FCh,00h,0F8h,00h,0F0h,04h,0E0h,08h,0E0h,0Ch,0C0h,1Eh,80h,3Dh	; B770 ...............=
	db 00h,7Dh,00h,46h,00h,76h,80h,0Eh,00h,6Eh,00h,6Eh,00h,6Eh,80h,2Ch	; B780 .}.F.v...n.n.n.,
	db 0C0h,09h,0F0h,02h,0F0h,04h,0F0h,05h,0F0h,02h,0F8h,00h,11h,00h,00h,0EEh	; B790 ................
	db 00h,0EFh,00h,63h,00h,63h,00h,63h,00h,0EEh,00h,11h,00h,0FEh,00h,0FEh	; B7A0 ...c.c.c........
	db 00h,0C6h,00h,0FEh,00h,0C6h,00h,0BAh,00h,0FEh,00h,0FEh,00h,0FEh,00h,3Eh	; B7B0 ...............>
	db 00h,0DCh,00h,23h,00h,97h,00h,57h,00h,0A0h,1Fh,00h,0FFh,00h,0FFh,00h	; B7C0 ...#...W........
	db 7Fh,00h,7Fh,00h,3Fh,00h,0Fh,40h,07h,70h,0Fh,40h,07h,0A0h,03h,78h	; B7D0 ....?..@.p.@...x
	db 03h,0F8h,01h,0DCh,01h,0DCh,03h,0C0h,01h,0BCh,01h,0BCh,01h,0DCh,03h,0D8h	; B7E0 ................
	db 07h,0C0h,0Fh,20h,1Fh,0C0h,1Fh,0C0h,3Fh,00h,0FFh,00h,0FFh,00h,0FEh,00h	; B7F0 ... ....?.......
	db 0FCh,01h,0FCh,01h,0F8h,01h,0F0h,05h,0E0h,08h,0E0h,0Ch,0C0h,0Eh,80h,3Dh	; B800 ...............=
	db 80h,3Dh,00h,76h,00h,76h,80h,06h,00h,7Ah,00h,7Ah,00h,76h,80h,36h	; B810 .=.v.v...z.z.v.6
	db 0C0h,06h,0E0h,09h,0F0h,07h,0F0h,07h,0F8h,00h,0FFh,00h,11h,00h,00h,0EEh	; B820 ................
	db 00h,0EFh,00h,8Ch,00h,8Ch,00h,8Ch,00h,0EEh,00h,11h,00h,0FEh,00h,0FEh	; B830 ................
	db 00h,0C6h,00h,0FEh,00h,0C6h,00h,0BAh,00h,0FEh,00h,0FEh,00h,0FEh,00h,0F8h	; B840 ................
	db 00h,77h,00h,0A8h,00h,0D2h,00h,0D5h,00h,0Ah,0F0h,00h,0FFh,00h,0FFh,00h	; B850 .w..............
	db 7Fh,00h,7Fh,00h,3Fh,00h,0Fh,40h,07h,70h,0Fh,40h,07h,0B0h,03h,78h	; B860 ....?..@.p.@...x
	db 01h,0FCh,01h,0C4h,01h,0DCh,03h,0E0h,01h,0ECh,01h,0ECh,01h,0ECh,03h,68h	; B870 ...............h
	db 07h,20h,1Fh,80h,1Fh,40h,1Fh,40h,1Fh,80h,3Fh,00h,0FFh,00h,0FEh,00h	; B880 . ...@.@..?.....
	db 0FCh,01h,0F4h,01h,0E0h,09h,0E0h,0Ch,0E0h,0Fh,0F0h,06h,0C0h,0Fh,80h,3Bh	; B890 ...............;
	db 00h,77h,00h,77h,00h,57h,00h,77h,00h,77h,80h,0Fh,00h,6Fh,00h,6Fh	; B8A0 .w.w.W.w.w...o.o
	db 00h,6Fh,80h,2Fh,0C0h,0Fh,0F0h,00h,0F8h,03h,0FCh,00h,11h,00h,00h,0C6h	; B8B0 .o./............
	db 00h,0EFh,00h,0EFh,00h,0EFh,00h,00h,00h,0FFh,00h,0FEh,00h,0ABh,00h,0FFh	; B8C0 ................
	db 00h,0FFh,00h,0FFh,00h,0FFh,00h,0FFh,00h,0FFh,00h,0EFh,00h,0C7h,00h,0BBh	; B8D0 ................
	db 00h,0C7h,00h,0EFh,00h,0EFh,00h,00h,10h,0C7h,38h,00h,0FFh,00h,0FFh,00h	; B8E0 ..........8.....
	db 7Fh,00h,5Fh,00h,0Fh,20h,0Fh,60h,0Fh,0E0h,1Fh,0C0h,07h,0E0h,03h,0B8h	; B8F0 .._.. .`........
	db 01h,0DCh,01h,0DCh,01h,0D4h,01h,0DCh,01h,0DCh,03h,0C0h,01h,0ECh,01h,0ECh	; B900 ................
	db 01h,0ECh,03h,0E8h,07h,0E0h,1Fh,00h,3Fh,80h,7Fh,00h,0FFh,00h,0FEh,00h	; B910 ........?.......
	db 0FCh,01h,0F4h,01h,0E0h,09h,0E0h,0Ch,0E0h,0Fh,0F0h,06h,0C0h,0Fh,80h,3Fh	; B920 ...............?
	db 00h,7Fh,00h,77h,00h,77h,80h,27h,00h,57h,00h,6Fh,80h,0Fh,0E0h,0Fh	; B930 ...w.w.'.W.o....
	db 0E0h,0Fh,0F0h,07h,0F0h,00h,0F0h,07h,0F8h,03h,0FCh,00h,11h,00h,00h,0C6h	; B940 ................
	db 00h,0EFh,00h,0EFh,00h,0EFh,00h,00h,00h,0FFh,00h,0FEh,00h,0ABh,00h,0FFh	; B950 ................
	db 00h,0FFh,00h,0FFh,00h,0FFh,00h,0FFh,00h,0DFh,00h,0E3h,00h,0DBh,00h,0A3h	; B960 ................
	db 00h,0CFh,00h,0E0h,00h,07h,08h,0E0h,1Fh,0C0h,3Fh,00h,0FFh,00h,0FFh,00h	; B970 ..........?.....
	db 7Fh,00h,5Fh,00h,0Fh,20h,0Fh,60h,0Fh,0E0h,07h,0C0h,03h,0F8h,01h,0BCh	; B980 .._.. .`........
	db 01h,0D4h,01h,0DCh,01h,0DCh,03h,0C0h,01h,0BCh,01h,0BCh,01h,0DCh,03h,0D8h	; B990 ................
	db 07h,0C0h,3Fh,00h,3Fh,80h,7Fh,00h,0FFh,00h,0FFh,00h,0FFh,00h,0FEh,00h	; B9A0 ..?.?...........
	db 0FCh,01h,0F4h,01h,0E0h,09h,0E0h,0Ch,0E0h,0Fh,0C0h,06h,80h,3Fh,00h,7Bh	; B9B0 .............?.{
	db 00h,57h,00h,77h,00h,77h,80h,07h,00h,7Bh,00h,7Bh,00h,77h,80h,37h	; B9C0 .W.w.w...{.{.w.7
	db 0C0h,07h,0F8h,00h,0F8h,03h,0FCh,00h,0FFh,00h,0FFh,00h,11h,00h,00h,0C6h	; B9D0 ................
	db 00h,0EFh,00h,0EFh,00h,0EFh,00h,00h,00h,0FFh,00h,0FEh,00h,0ABh,00h,0FFh	; B9E0 ................
	db 00h,0FFh,00h,0FFh,00h,0FFh,00h,0FFh,00h,0F7h,00h,8Fh,00h,0B7h,00h,0CBh	; B9F0 ................
	db 00h,0E7h,00h,0Fh,00h,0C0h,20h,0Fh,0F0h,07h,0F8h,00h,0FFh,00h,0FFh,00h	; BA00 ...... .........
	db 7Fh,00h,5Fh,00h,0Fh,20h,0Fh,60h,0Fh,0E0h,1Fh,0C0h,07h,0E0h,03h,0F8h	; BA10 .._.. .`........
	db 01h,0FCh,01h,0DCh,01h,0DCh,03h,0C8h,01h,0D4h,01h,0ECh,03h,0E0h,0Fh,0E0h	; BA20 ................
	db 0Fh,0E0h,1Fh,0C0h,1Fh,00h,1Fh,0C0h,3Fh,80h,7Fh,00h,0FFh,00h,0FFh,00h	; BA30 ........?.......
	db 0FFh,00h,0FFh,00h,0FFh,00h,0FFh,00h,0FFh,00h,0FFh,00h,0FFh,00h,80h,00h	; BA40 ................
	db 00h,56h,00h,56h,00h,56h,00h,56h,00h,45h,80h,3Dh,80h,33h,80h,2Fh	; BA50 .V.V.V.V.E.=.3./
	db 80h,3Eh,0C0h,00h,0C0h,12h,0E0h,0Dh,0F0h,02h,0E0h,0Dh,0F0h,01h,0FCh,01h	; BA60 .>..............
	db 0FCh,01h,0FCh,01h,0FCh,01h,0FEh,00h,0FFh,00h,0FFh,00h,0FFh,00h,0FFh,00h	; BA70 ................
	db 0F9h,00h,0F0h,06h,0E0h,0Fh,0C0h,19h,0C0h,11h,80h,11h,00h,51h,00h,91h	; BA80 .............Q..
	db 00h,0DEh,00h,61h,00h,0DFh,00h,3Eh,00h,0BFh,00h,0BCh,00h,38h,00h,30h	; BA90 ...a...>.....8.0
	db 00h,0B0h,00h,0BFh,00h,9Fh,00h,6Fh,00h,0F7h,00h,0FBh,00h,0FBh,00h,0FDh	; BAA0 .......o........
	db 00h,0FCh,01h,0FCh,01h,0FCh,01h,0FCh,03h,78h,87h,00h,0FFh,00h,0FFh,00h	; BAB0 .........x......
	db 0E7h,00h,0C3h,18h,01h,3Ch,01h,64h,01h,44h,00h,44h,00h,45h,00h,45h	; BAC0 .....<.d.D.D.E.E
	db 00h,7Bh,00h,84h,00h,0FDh,00h,7Bh,00h,0FBh,00h,75h,00h,35h,00h,16h	; BAD0 .{.....{...u.5..
	db 00h,16h,00h,16h,00h,0FBh,00h,0F5h,00h,0EDh,00h,0DEh,00h,0BEh,00h,7Fh	; BAE0 ................
	db 00h,7Fh,00h,7Fh,00h,7Fh,80h,3Fh,0C0h,1Eh,0E1h,00h,0FFh,00h,0FFh,00h	; BAF0 .......?........
	db 0FFh,00h,0FFh,00h,0FFh,00h,0FFh,00h,0FFh,00h,3Fh,00h,1Fh,0C0h,37h,80h	; BB00 ..........?...7.
	db 61h,08h,00h,1Ah,00h,0DAh,00h,0B4h,00h,30h,00h,3Eh,00h,06h,00h,7Eh	; BB10 a........0.>...~
	db 01h,0FCh,03h,0E0h,1Fh,00h,3Fh,80h,1Fh,0C0h,3Fh,00h,0FFh,00h,7Fh,00h	; BB20 ......?...?.....
	db 7Fh,00h,7Fh,00h,7Fh,00h,7Fh,00h,0FFh,00h,0FFh,00h,0FFh,00h,0FFh,00h	; BB30 ................
	db 0FFh,00h,0FFh,00h,0FFh,00h,0FFh,00h,0FFh,00h,0FFh,00h,0FFh,00h,0FFh,00h	; BB40 ................
	db 0FFh,00h,0FFh,00h,81h,00h,00h,56h,00h,57h,00h,57h,80h,2Bh,80h,2Dh	; BB50 .......V.W.W.+.-
	db 80h,2Dh,0C0h,11h,0C0h,0Eh,80h,39h,80h,37h,80h,3Fh,80h,37h,0C0h,00h	; BB60 .-.....9.7.?.7..
	db 0C0h,1Bh,0E0h,06h,0E0h,09h,0C0h,1Fh,0C0h,1Fh,0C0h,18h,0E2h,08h,0F6h,00h	; BB70 ................
	db 0FEh,00h,0FEh,00h,0FFh,00h,0FFh,00h,0FFh,00h,0FFh,00h,0FCh,00h,0F8h,03h	; BB80 ................
	db 0F0h,07h,0F0h,06h,0F0h,04h,0F0h,04h,0F0h,04h,0C0h,04h,80h,34h,00h,46h	; BB90 .............4.F
	db 00h,43h,00h,64h,00h,7Bh,00h,77h,00h,6Fh,00h,6Fh,00h,0AFh,00h,0AFh	; BBA0 .C.d.{.w.o.o....
	db 00h,8Fh,00h,76h,00h,0F4h,00h,0F4h,00h,84h,00h,0B4h,00h,0B7h,00h,77h	; BBB0 ...v...........w
	db 00h,6Fh,00h,0C3h,00h,0BDh,00h,7Eh,00h,7Fh,00h,0FFh,00h,0FFh,00h,0FFh	; BBC0 .o.....~........
	db 00h,0FFh,00h,0FFh,00h,7Fh,00h,7Fh,80h,3Eh,0C1h,00h,71h,00h,20h,8Eh	; BBD0 .........>..q. .
	db 20h,8Eh,00h,0DBh,00h,51h,00h,51h,00h,51h,00h,51h,00h,51h,00h,0DBh	; BBE0  ....Q.Q.Q.Q.Q..
	db 00h,0AEh,00h,71h,00h,0FFh,00h,0FFh,00h,6Fh,00h,9Fh,00h,0FFh,00h,0FFh	; BBF0 ...q.....o......
	db 00h,07h,00h,03h,00h,01h,00h,01h,00h,01h,00h,0C1h,00h,0F3h,00h,0FFh	; BC00 ................
	db 00h,0FFh,00h,0FEh,00h,0FDh,00h,0FBh,00h,77h,00h,8Fh,20h,8Fh,20h,8Fh	; BC10 .........w.. . .
	db 20h,8Fh,20h,8Fh,70h,07h,70h,07h,0F8h,03h,0FCh,00h,0FFh,00h,0FFh,00h	; BC20  . .p.p.........
	db 0FFh,00h,7Fh,00h,7Eh,00h,7Ch,01h,78h,03h,48h,03h,00h,33h,00h,73h	; BC30 ....~.|.x.H..3.s
	db 08h,0E3h,08h,63h,1Ch,80h,00h,83h,00h,0B7h,00h,6Fh,00h,6Eh,00h,70h	; BC40 ...c.......o.n.p
	db 00h,7Eh,00h,7Fh,00h,7Fh,00h,7Ch,01h,60h,01h,7Ch,00h,7Eh,00h,3Fh	; BC50 .~.....|.`.|.~.?
	db 00h,3Fh,00h,1Eh,00h,0EDh,02h,0F0h,07h,0F0h,07h,0F0h,03h,0F8h,03h,0F8h	; BC60 .?..............
	db 03h,0F8h,03h,0F8h,07h,0F0h,07h,0F0h,0Fh,0E0h,1Fh,00h,0FFh,00h,0FFh,00h	; BC70 ................
	db 0FFh,00h,0FFh,00h,4Fh,00h,03h,0B0h,01h,0B4h,01h,0ACh,03h,68h,03h,68h	; BC80 ....O........h.h
	db 01h,04h,00h,0FEh,00h,1Eh,00h,0EEh,00h,0FEh,01h,0ECh,03h,10h,07h,10h	; BC90 ................
	db 07h,10h,0Fh,20h,1Fh,0C0h,3Fh,00h,0FFh,00h,0FFh,00h,0FFh,00h,7Fh,00h	; BCA0 ... ..?.........
	db 3Fh,80h,3Fh,80h,7Fh,00h,7Fh,00h,0FFh,00h,0FFh,00h,0FFh,00h,0FFh,00h	; BCB0 ?.?.............
	db 0FFh,00h,0FFh,00h,0FFh,00h,0FFh,00h,0FFh,00h,0FFh,00h,0FFh,00h,0FFh,00h	; BCC0 ................
	db 0FFh,00h,0FFh,00h,0FFh,00h,0FFh,00h,0FFh,00h,0FFh,00h,81h,00h,00h,56h	; BCD0 ...............V
	db 00h,57h,00h,5Bh,80h,2Bh,80h,2Dh,80h,2Dh,0C0h,15h,0C0h,0Eh,80h,39h	; BCE0 .W.[.+.-.-.....9
	db 80h,37h,80h,3Fh,80h,37h,0C0h,00h,0C0h,1Bh,0E0h,06h,0F8h,01h,0F8h,03h	; BCF0 .7.?.7..........
	db 0F0h,07h,0E0h,0Fh,0E0h,0Fh,0C0h,1Fh,0C0h,1Fh,0C0h,18h,0E2h,08h,0F6h,00h	; BD00 ................
	db 0FEh,00h,0FEh,00h,0FFh,00h,0FFh,00h,0FFh,00h,0FFh,00h,0FCh,00h,0F8h,03h	; BD10 ................
	db 0F0h,07h,0F0h,07h,0F0h,06h,0F0h,04h,0F0h,04h,0C0h,04h,80h,34h,00h,46h	; BD20 .............4.F
	db 00h,43h,00h,60h,00h,0BBh,00h,0B7h,00h,8Fh,00h,77h,00h,0F7h,00h,0F7h	; BD30 .C.`.......w....
	db 00h,8Fh,00h,0B6h,00h,0B4h,00h,74h,00h,77h,00h,0F7h,00h,0F7h,00h,0F7h	; BD40 .......t.w......
	db 00h,0E7h,00h,0C3h,00h,0BDh,00h,7Eh,00h,7Fh,00h,0FFh,00h,0FFh,00h,0FFh	; BD50 .......~........
	db 00h,0FFh,00h,0FFh,00h,7Fh,00h,7Fh,80h,3Eh,0C1h,00h,71h,00h,20h,8Eh	; BD60 .........>..q. .
	db 20h,8Eh,00h,0DFh,00h,0DBh,00h,51h,00h,51h,00h,51h,00h,51h,00h,0DBh	; BD70  ......Q.Q.Q.Q..
	db 00h,0AEh,00h,71h,00h,0FFh,00h,0FFh,00h,6Fh,00h,9Fh,00h,0FFh,00h,0FFh	; BD80 ...q.....o......
	db 00h,07h,00h,03h,00h,01h,00h,0F9h,00h,0FFh,00h,0FFh,00h,0FFh,00h,0FFh	; BD90 ................
	db 00h,0FFh,00h,0FEh,00h,0FDh,00h,0FBh,00h,77h,00h,8Fh,20h,8Fh,20h,8Fh	; BDA0 .........w.. . .
	db 20h,8Fh,20h,8Fh,70h,07h,70h,07h,0F8h,03h,0FCh,00h,0FFh,00h,0FFh,00h	; BDB0  . .p.p.........
	db 0FFh,00h,7Fh,00h,7Fh,00h,7Fh,00h,7Fh,00h,4Fh,00h,06h,30h,04h,71h	; BDC0 ..........O..0.q
	db 08h,0E3h,08h,63h,18h,83h,08h,83h,00h,0B3h,00h,7Bh,00h,78h,00h,7Bh	; BDD0 ...c.......{.x.{
	db 00h,77h,00h,6Fh,00h,6Eh,00h,70h,00h,7Eh,00h,67h,00h,78h,00h,3Fh	; BDE0 .w.o.n.p.~.g.x.?
	db 00h,3Fh,00h,1Eh,00h,0EDh,00h,0F0h,07h,0F0h,07h,0F0h,03h,0F8h,03h,0F8h	; BDF0 .?..............
	db 03h,0F8h,03h,0F8h,07h,0F0h,07h,0F0h,0Fh,0E0h,1Fh,00h,0FFh,00h,0FFh,00h	; BE00 ................
	db 0FFh,00h,0FFh,00h,0FFh,00h,0FFh,00h,0FFh,00h,0FFh,00h,0Fh,00h,03h,0B0h	; BE10 ................
	db 01h,0B4h,01h,0ACh,03h,68h,03h,68h,01h,04h,00h,0FEh,00h,1Eh,00h,0EEh	; BE20 .....h.h........
	db 00h,0FEh,01h,0ECh,03h,10h,07h,10h,07h,10h,0Fh,20h,1Fh,0C0h,3Fh,00h	; BE30 ........... ..?.
	db 3Fh,80h,3Fh,80h,7Fh,00h,0FFh,00h,0FFh,00h,0FFh,00h,0FFh,00h,0FFh,00h	; BE40 ?.?.............
	db 0FFh,00h,0FFh,00h,0FFh,00h,0FFh,00h,0FFh,00h,0FFh,00h,0FFh,00h,0FFh,00h	; BE50 ................
	db 0FFh,00h,0FFh,00h,0FFh,00h,0FFh,00h,0FFh,00h,0FFh,00h,0FFh,00h,0FFh,00h	; BE60 ................
	db 0FEh,00h,0FCh,01h,0FCh,01h,0FCh,01h,0FEh,00h,0FFh,00h,0FFh,00h,0FFh,00h	; BE70 ................
	db 0FFh,00h,0FFh,00h,0FFh,00h,0FFh,00h,0FFh,00h,0FFh,00h,0FFh,00h,0FFh,00h	; BE80 ................
	db 0FFh,00h,0FFh,00h,0FFh,00h,0FFh,00h,0E3h,00h,0C1h,1Ch,80h,3Eh,80h,3Eh	; BE90 .............>.>
	db 00h,66h,00h,0DDh,00h,0DFh,00h,7Eh,00h,0F7h,00h,2Fh,0C0h,0Fh,0F0h,06h	; BEA0 .f.....~.../....
	db 0F9h,00h,0FFh,00h,0FFh,00h,0FFh,00h,0FFh,00h,0FFh,00h,0FFh,00h,0FFh,00h	; BEB0 ................
	db 0FFh,00h,0FFh,00h,0FFh,00h,0FFh,00h,0FFh,00h,0FFh,00h,0FFh,00h,0FFh,00h	; BEC0 ................
	db 0FFh,00h,3Fh,00h,1Fh,0C0h,1Fh,0C0h,3Fh,80h,7Fh,00h,7Fh,00h,0FFh,00h	; BED0 ..?.....?.......
	db 0FFh,00h,0FFh,00h,0FFh,00h,0FFh,00h,0FFh,00h,0FFh,00h,0FFh,00h,0FFh,00h	; BEE0 ................
	db 0FFh,00h,0FFh,00h,0FFh,00h,0FFh,00h,0FCh,00h,0E0h,03h,0C0h,1Dh,80h,3Fh	; BEF0 ...............?
	db 00h,7Fh,00h,7Fh,00h,7Fh,80h,3Fh,80h,3Dh,80h,3Dh,0C0h,1Eh,0C0h,1Fh	; BF00 .......?.=.=....
	db 0E0h,0Fh,0F0h,07h,0F8h,01h,0FEh,00h,0FFh,00h,0FFh,00h,0E0h,00h,0C0h,1Ah	; BF10 ................
	db 80h,3Dh,80h,3Eh,00h,7Dh,00h,7Eh,00h,9Fh,00h,0E7h,00h,0FFh,00h,0FEh	; BF20 .=.>.}.~........
	db 00h,0FEh,00h,0FEh,00h,0EFh,00h,0F7h,00h,0EBh,00h,0F7h,00h,6Bh,00h,0D7h	; BF30 .............k..
	db 00h,0AFh,00h,4Eh,30h,85h,78h,02h,0FCh,00h,0FFh,00h,0FFh,00h,7Fh,00h	; BF40 ...N0.x.........
	db 7Fh,00h,7Fh,00h,3Fh,00h,07h,0C0h,03h,0D0h,01h,0E8h,01h,74h,01h,0F8h	; BF50 ....?........t..
	db 01h,0F4h,01h,0F8h,01h,34h,01h,0E8h,03h,0D0h,07h,0A0h,0Fh,0C0h,1Fh,80h	; BF60 .....4..........
	db 0Fh,40h,0Fh,0A0h,0Fh,40h,1Fh,80h,3Fh,00h,0FFh,00h,0FFh,00h,0FFh,00h	; BF70 .@...@..?.......
	db 0FCh,00h,0F8h,03h,0F0h,07h,0F0h,06h,0F0h,05h,0E0h,0Dh,0E0h,0Fh,0F0h,07h	; BF80 ................
	db 0F8h,00h,0FFh,00h,0FFh,00h,0FFh,00h,0FFh,00h,0E3h,00h,0C1h,1Ch,0C0h,12h	; BF90 ................
	db 80h,3Eh,80h,3Eh,0C1h,0Ch,0F3h,00h,0FFh,00h,0FFh,00h,0FFh,00h,0FFh,00h	; BFA0 .>.>............
	db 0FFh,00h,7Fh,00h,3Eh,80h,1Ch,0C1h,18h,0C3h,18h,0C2h,38h,83h,7Ch,01h	; BFB0 ....>.......8.|.
	db 9Eh,00h,0Fh,60h,05h,70h,88h,22h,0D0h,07h,0E0h,0Eh,0E0h,0Fh,0E0h,0Bh	; BFC0 ...`.p."........
	db 0F0h,07h,0F8h,03h,0FCh,00h,0FFh,00h,0FFh,00h,0FFh,00h,0FFh,00h,0FFh,00h	; BFD0 ................
	db 0FFh,00h,0FFh,00h,0FFh,00h,3Fh,00h,1Fh,0C0h,0Fh,0E0h,07h,70h,07h,0F0h	; BFE0 ......?......p..
	db 0Fh,60h,9Fh,00h,0FFh,00h,7Fh,00h,3Fh,80h,1Fh,40h,0Fh,0E0h,0Fh,0E0h	; BFF0 .`......?..@....
	db 1Fh,0C0h,3Fh,00h,0FFh,00h,0FFh,00h,0FFh,00h,0FFh,00h,0FFh,00h,0FFh,00h	; C000 ..?.............
	db 0FFh,00h,0FFh,00h,0FEh,00h,0FEh,00h,0F4h,00h,0C0h,0Ah,80h,29h,80h,28h	; C010 .............).(
	db 80h,16h,80h,3Eh,80h,38h,0C0h,06h,0C0h,1Eh,0E0h,06h,0F0h,06h,0E0h,0Eh	; C020 ...>.8..........
	db 0E0h,0Dh,0E0h,09h,0F4h,01h,0FEh,00h,0FFh,00h,0FFh,00h,0FFh,00h,0FFh,00h	; C030 ................
	db 0BBh,00h,11h,44h,00h,0EEh,00h,0AAh,00h,0AAh,00h,0EEh,00h,54h,00h,0BAh	; C040 ...D.........T..
	db 00h,0FEh,00h,0C6h,00h,0FEh,00h,0C6h,00h,82h,00h,0C6h,00h,7Ch,00h,0BAh	; C050 .............|..
	db 00h,0D7h,00h,0EFh,00h,0EFh,10h,0C6h,39h,00h,0FFh,00h,0FFh,00h,0FFh,00h	; C060 ........9.......
	db 0FFh,00h,0FFh,00h,77h,00h,21h,88h,00h,4Ah,00h,4Ah,00h,84h,00h,0BEh	; C070 ....w.!..J.J....
	db 00h,0BEh,01h,0CCh,03h,0F0h,0Fh,0E0h,1Fh,0C0h,1Fh,0C0h,1Fh,0C0h,0Fh,0E0h	; C080 ................
	db 07h,70h,0Fh,00h,7Fh,00h,0FFh,00h,0FFh,00h,0FFh,00h,0FFh,00h,0FFh,00h	; C090 .p..............
	db 0FFh,00h,0FFh,00h,0FFh,00h,0FFh,00h,0FFh,00h,0FFh,00h,0FFh,00h,0FFh,00h	; C0A0 ................
	db 0FEh,00h,0FCh,01h,0FEh,00h,0FEh,00h,0FEh,00h,0FEh,00h,0FFh,00h,0FFh,00h	; C0B0 ................
	db 0FFh,00h,0FFh,00h,0FFh,00h,0FFh,00h,0FFh,00h,0FFh,00h,0FFh,00h,0FFh,00h	; C0C0 ................
	db 0FFh,00h,0FFh,00h,0FFh,00h,0FFh,00h,0EBh,00h,0C1h,14h,80h,2Ah,00h,2Ah	; C0D0 .............*.*
	db 00h,94h,00h,0A2h,00h,3Eh,00h,0A2h,00h,0B6h,00h,9Ch,00h,22h,80h,36h	; C0E0 .....>.......".6
	db 0C9h,00h,0FFh,00h,0FFh,00h,0FFh,00h,0FFh,00h,0FFh,00h,0FFh,00h,0FFh,00h	; C0F0 ................
	db 0FFh,00h,0FFh,00h,0FFh,00h,0FFh,00h,0FFh,00h,0FFh,00h,0FFh,00h,7Fh,00h	; C100 ................
	db 3Fh,80h,1Fh,0C0h,3Fh,00h,3Fh,80h,3Fh,80h,3Fh,80h,7Fh,00h,0FFh,00h	; C110 ?...?.?.?.?.....
	db 0FFh,00h,0FFh,00h,0FFh,00h,0FFh,00h,0FFh,00h,0FFh,00h,0FFh,00h,0FFh,00h	; C120 ................
	db 0FFh,00h,0FFh,00h,0FFh,00h,0FFh,00h,0FFh,00h,0FFh,00h,0FFh,00h,0FFh,00h	; C130 ................
	db 0FFh,00h,0FFh,00h,0FFh,00h,0FFh,00h,0FFh,00h,0FFh,00h,0FFh,00h,0FFh,00h	; C140 ................
	db 0FFh,00h,0FFh,00h,0FFh,00h,0FFh,00h,0FFh,00h,0FFh,00h,0FFh,00h,0FFh,00h	; C150 ................
	db 0FFh,00h,0FFh,00h,0FFh,00h,0FFh,00h,0FFh,00h,0FFh,00h,0FFh,00h,0FFh,00h	; C160 ................
	db 0E7h,00h,0C3h,18h,0C3h,18h,0E7h,00h,0FFh,00h,0FFh,00h,0FFh,00h,0FFh,00h	; C170 ................
	db 0FFh,00h,0FFh,00h,0FFh,00h,0FFh,00h,0FFh,00h,0FFh,00h,0FFh,00h,0FFh,00h	; C180 ................
	db 0FFh,00h,0FFh,00h,0FFh,00h,0FFh,00h,0FFh,00h,0FFh,00h,0FFh,00h,0FFh,00h	; C190 ................
	db 0FFh,00h,0FFh,00h,0FFh,00h,0FFh,00h,0FFh,00h,0FFh,00h,0FFh,00h,0FFh,00h	; C1A0 ................
	db 0FFh,00h,0FFh,00h,0FFh,00h,0FFh,00h,0FFh,00h,0FFh,00h,0FFh,00h,0FFh,00h	; C1B0 ................
	db 0E0h,00h,0C0h,0Ah,80h,15h,80h,2Ah,80h,15h,80h,2Ah,80h,15h,0C0h,0Ah	; C1C0 .......*...*....
	db 0E0h,05h,0C0h,10h,0C0h,1Fh,0C0h,19h,0C0h,16h,0E0h,0Dh,0E0h,0Bh,0C0h,19h	; C1D0 ................
	db 0C0h,18h,0C0h,19h,0E2h,08h,0F7h,00h,0FFh,00h,0FFh,00h,0FCh,00h,0F8h,01h	; C1E0 ................
	db 0F0h,02h,70h,05h,30h,02h,00h,85h,00h,42h,00h,0ADh,00h,56h,00h,0A9h	; C1F0 ..p.0....B...V..
	db 00h,43h,00h,37h,00h,0F7h,00h,0F7h,00h,0F7h,00h,0E7h,00h,0DBh,00h,0D8h	; C200 .C.7............
	db 00h,18h,00h,99h,20h,89h,74h,01h,0FEh,00h,0FFh,00h,1Fh,00h,0Fh,40h	; C210 .... .t........@
	db 07h,0A0h,03h,50h,03h,0A8h,03h,50h,03h,0A8h,03h,50h,07h,00h,03h,0D8h	; C220 ...P...P...P....
	db 01h,64h,00h,0AAh,00h,0AAh,00h,0EEh,00h,0EEh,00h,0EEh,01h,0CCh,03h,10h	; C230 .d..............
	db 03h,0B8h,01h,0BCh,01h,0A4h,43h,18h,0E7h,00h,0FFh,00h,0FFh,00h,0FFh,00h	; C240 ......C.........
	db 0FFh,00h,0FFh,00h,0FFh,00h,0FFh,00h,0E0h,00h,00h,0Ah,00h,55h,00h,2Ah	; C250 .............U.*
	db 80h,00h,0C0h,1Fh,0C0h,1Fh,0C0h,19h,0C0h,16h,0E0h,0Dh,0E0h,0Bh,0C0h,19h	; C260 ................
	db 0C0h,18h,0C0h,19h,0E2h,08h,0F7h,00h,0FFh,00h,0FFh,00h,0FFh,00h,0FFh,00h	; C270 ................
	db 0FFh,00h,0FEh,00h,0FCh,00h,88h,01h,00h,72h,00h,8Dh,00h,56h,00h,89h	; C280 .........r...V..
	db 00h,73h,00h,0F7h,00h,0F7h,00h,0F7h,00h,0F7h,00h,0E7h,00h,0DBh,00h,0D8h	; C290 .s..............
	db 00h,18h,00h,99h,20h,89h,74h,01h,0FEh,00h,0FFh,00h,0FFh,00h,0FFh,00h	; C2A0 .... .t.........
	db 0FFh,00h,0Fh,00h,07h,0A0h,03h,50h,03h,0A8h,03h,50h,07h,00h,03h,0D8h	; C2B0 .......P...P....
	db 01h,64h,00h,0AAh,00h,0AAh,00h,0EEh,00h,0EEh,00h,0EEh,01h,0C4h,03h,18h	; C2C0 .d..............
	db 01h,0BCh,00h,9Eh,00h,92h,61h,0Ch,0F3h,00h,0FFh,00h,0FFh,0FFh,0FFh,0FFh	; C2D0 ......a.........
	db 0FFh,0FFh,0FAh,0FFh,0F5h,0FDh,0FAh,0FAh,0F5h,0F5h,0EAh,0FAh,0F5h,0F5h,0EAh,0EAh	; C2E0 ................
	db 0F5h,0F5h,0EAh,0EAh,0F5h,0F5h,0FAh,0FAh,0F5h,0F5h,0EBh,0EBh,0F7h,0F7h,0FFh,0FFh	; C2F0 ................
	db 0FFh,0FFh,0FFh,0FFh,0FFh,0FFh,0FFh,0FFh,0FFh,0FFh,0FFh,0FFh,0FFh,0FFh,0FFh,0FFh	; C300 ................
	db 0FFh,0FFh,0FFh,0FFh,7Fh,7Fh,0BAh,0BFh,55h,5Fh,0AAh,0BAh,55h,55h,0AAh,0AAh	; C310 ........U_..UU..
	db 55h,55h,0AAh,0AAh,55h,55h,0AAh,0AAh,55h,55h,0ABh,0AAh,5Dh,57h,0BFh,0BBh	; C320 UU..UU..UU..]W..
	db 7Fh,7Fh,0FFh,0FFh,0FFh,0FFh,0FFh,0FFh,0FFh,0FFh,0FFh,0FFh,0FFh,0FFh,0FFh,0FFh	; C330 ................
	db 0FFh,0FFh,0FFh,0FFh,5Fh,0FFh,0AFh,0FFh,57h,5Fh,0AFh,0AFh,57h,57h,0AFh,0AFh	; C340 ...._...W_..WW..
	db 5Fh,5Fh,0BFh,0BFh,5Fh,7Fh,0AFh,0BFh,5Fh,5Fh,0BFh,0BFh,0DFh,7Fh,0FFh,0BFh	; C350 __.._...__......
	db 0FFh,0FFh,0FFh,0FFh,0FFh,0FFh,0FFh,0FFh,0FFh,0FFh,0FFh,0FFh,0FFh,0FFh,0FFh,0FFh	; C360 ................
	db 0FFh,0FFh,0EBh,0FFh,0D5h,0FFh,0AAh,0FFh,0D5h,0D5h,0AAh,0AAh,0D5h,0D5h,0EAh,0EAh	; C370 ................
	db 0F5h,0F5h,0EAh,0EAh,0F5h,0F5h,0EAh,0EAh,0F5h,0F5h,0FBh,0FAh,0FDh,0FDh,0FFh,0FBh	; C380 ................
	db 0FFh,0FFh,0FFh,0FFh,0FFh,0FFh,0FFh,0FFh,0FFh,0FFh,0FFh,0FFh,0FFh,0FFh,0FFh,0FFh	; C390 ................
	db 0FFh,0FFh,0FAh,0FFh,0F5h,0FFh,0EAh,0FAh,55h,0F5h,0AAh,0AAh,55h,55h,0AAh,0AAh	; C3A0 ........U...UU..
	db 55h,55h,0AAh,0AAh,55h,55h,0AAh,0AAh,55h,55h,0EBh,0AAh,0DDh,57h,0FFh,0BBh	; C3B0 UU..UU..UU...W..
	db 0FFh,0DFh,0FFh,0FFh,0FFh,0FFh,0FFh,0FFh,0FFh,0FFh,0FFh,0FFh,0FFh,0FFh,0FFh,0FFh	; C3C0 ................
	db 0FFh,0FFh,0FFh,0FFh,7Fh,0FFh,0BFh,0FFh,7Fh,7Fh,0BFh,0BFh,5Fh,7Fh,0BFh,0BFh	; C3D0 ............_...
	db 5Fh,5Fh,0BFh,0BFh,7Fh,5Fh,0BFh,0BFh,5Fh,7Fh,0BFh,0BFh,0FFh,5Fh,0FFh,0BFh	; C3E0 __..._.._...._..
	db 0FFh,0FFh,0FFh,0FFh,0FFh,0FFh,0FFh,0FFh,0FFh,0FFh,0FFh,0FFh	; C3F0 ............
D_C3FC:
	db 00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h	; C3FC ................
	db 00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h	; C40C ................
	db 00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h	; C41C ................
	db 00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h	; C42C ................
	db 00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h	; C43C ................
	db 00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h	; C44C ................
	db 00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h	; C45C ................
	db 00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h	; C46C ................
	db 00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h	; C47C ................
	db 00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h	; C48C ................
	db 00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h	; C49C ................
	db 00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h	; C4AC ................
	db 00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h	; C4BC ................
	db 00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h	; C4CC ................
	db 00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h	; C4DC ................
	db 00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h	; C4EC ................
	db 00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h	; C4FC ................
	db 00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h	; C50C ................
	db 00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h	; C51C ................
	db 00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h	; C52C ................
	db 00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h	; C53C ................
	db 00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h	; C54C ................
	db 00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h	; C55C ................
	db 00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h	; C56C ................
	db 00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h	; C57C ................
	db 00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h	; C58C ................
	db 00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h	; C59C ................
	db 00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h	; C5AC ................
	db 00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h	; C5BC ................
	db 00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h	; C5CC ................
	db 00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h	; C5DC ................
	db 00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h	; C5EC ................
	db 00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h	; C5FC ................
	db 00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h	; C60C ................
	db 00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h	; C61C ................
	db 00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h	; C62C ................
	db 00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h	; C63C ................
	db 00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h	; C64C ................
	db 00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h	; C65C ................
	db 00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h	; C66C ................
	db 00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h	; C67C ................
	db 00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h	; C68C ................
	db 00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h	; C69C ................
	db 00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h	; C6AC ................
	db 00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h	; C6BC ................
	db 00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h	; C6CC ................
	db 00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h	; C6DC ................
	db 00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h	; C6EC ................
	db 00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h	; C6FC ................
	db 00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h	; C70C ................
	db 00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h	; C71C ................
	db 00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h	; C72C ................
	db 00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h	; C73C ................
	db 00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h	; C74C ................
	db 00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h	; C75C ................
	db 00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h	; C76C ................
	db 00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h	; C77C ................
	db 00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h	; C78C ................
	db 00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h	; C79C ................
	db 00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h	; C7AC ................
	db 00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h	; C7BC ................
	db 00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h	; C7CC ................
	db 00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h	; C7DC ................
	db 00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h	; C7EC ................
	db 00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h	; C7FC ................
	db 00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h	; C80C ................
	db 00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h	; C81C ................
	db 00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h	; C82C ................
	db 00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h	; C83C ................
	db 00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h	; C84C ................
	db 00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h	; C85C ................
	db 00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h	; C86C ................
	db 00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h	; C87C ................
	db 00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h	; C88C ................
	db 00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h	; C89C ................
	db 00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h	; C8AC ................
	db 00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h	; C8BC ................
	db 00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h	; C8CC ................
	db 00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h	; C8DC ................
	db 00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h	; C8EC ................
	db 00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h	; C8FC ................
	db 00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h	; C90C ................
	db 00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h	; C91C ................
	db 00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h	; C92C ................
	db 00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h	; C93C ................
	db 00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h	; C94C ................
	db 00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h	; C95C ................
	db 00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h	; C96C ................
	db 00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h	; C97C ................
	db 00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h	; C98C ................
	db 00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h	; C99C ................
	db 00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h	; C9AC ................
	db 00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h	; C9BC ................
	db 00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h	; C9CC ................
	db 00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h	; C9DC ................
	db 00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h	; C9EC ................
	db 00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h	; C9FC ................
	db 00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h	; CA0C ................
	db 00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h	; CA1C ................
	db 00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h	; CA2C ................
	db 00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h	; CA3C ................
	db 00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h	; CA4C ................
	db 00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h	; CA5C ................
	db 00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h	; CA6C ................
	db 00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h	; CA7C ................
	db 00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h	; CA8C ................
	db 00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h	; CA9C ................
	db 00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h	; CAAC ................
	db 00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h	; CABC ................
	db 00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h	; CACC ................
	db 00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h	; CADC ................
	db 00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h	; CAEC ................
	db 00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h	; CAFC ................
	db 00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h	; CB0C ................
	db 00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h	; CB1C ................
	db 00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h	; CB2C ................
	db 00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h	; CB3C ................
	db 00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h	; CB4C ................
	db 00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h	; CB5C ................
	db 00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h	; CB6C ................
	db 00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h	; CB7C ................
	db 00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h	; CB8C ................
	db 00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h	; CB9C ................
	db 00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h	; CBAC ................
	db 00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h	; CBBC ................
	db 00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h	; CBCC ................
	db 00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h	; CBDC ................
	db 00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h	; CBEC ................
	db 00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h	; CBFC ................
	db 00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h	; CC0C ................
	db 00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h	; CC1C ................
	db 00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h	; CC2C ................
	db 00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h	; CC3C ................
	db 00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h	; CC4C ................
	db 00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h	; CC5C ................
	db 00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h	; CC6C ................
	db 00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h	; CC7C ................
	db 00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h	; CC8C ................
	db 00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h	; CC9C ................
	db 00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h	; CCAC ................
	db 00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h	; CCBC ................
	db 00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h	; CCCC ................
	db 00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h	; CCDC ................
	db 00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h	; CCEC ................
	db 00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h	; CCFC ................
	db 00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h	; CD0C ................
	db 00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h	; CD1C ................
	db 00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h	; CD2C ................
	db 00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h	; CD3C ................
	db 00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h	; CD4C ................
	db 00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h	; CD5C ................
	db 00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h	; CD6C ................
	db 00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h	; CD7C ................
	db 00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h	; CD8C ................
	db 00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h	; CD9C ................
	db 00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h	; CDAC ................
	db 00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h	; CDBC ................
	db 00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h	; CDCC ................
	db 00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h	; CDDC ................
	db 00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h	; CDEC ................
	db 00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h	; CDFC ................
	db 00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h	; CE0C ................
	db 00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h	; CE1C ................
	db 00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h	; CE2C ................
	db 00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h	; CE3C ................
	db 00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h	; CE4C ................
	db 00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h	; CE5C ................
	db 00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h	; CE6C ................
	db 00h	; CE7C .
D_CE7D:
	db 10h,09h,15h,64h,12h,6Dh,00h,54h,12h,06h,09h,0ACh,64h,04h,0C3h,68h	; CE7D ...d.m.T....d..h
	db 12h,35h,0Ch,29h,03h,21h,06h,49h,12h,08h,02h,0C3h,48h,0Ah,0C9h,6Eh	; CE8D .5.).!.I....H..n
	db 65h,0ADh,10h,25h,03h,40h,06h,5Dh,15h,30h,06h,06h,04h,0Dh,0A4h,44h	; CE9D e..%.@.].0.....D
	db 6Eh,6Ch,10h,74h,0Ch,4Dh,06h,18h,0Fh,11h,12h,06h,08h,6Ah,11h,10h	; CEAD nl.t.M.......j..
	db 88h,0C4h,11h,39h,15h,14h,09h,0Dh,12h,51h,03h,07h,43h,6Fh,47h,04h	; CEBD ...9.....Q..CoG.
	db 30h,51h,6Ch,12h,1Dh,0Fh,25h,15h,2Dh,03h,69h,06h,08h,0Fh,0D2h,02h	; CECD 0Ql...%.-.i.....
	db 0Dh,0A7h,0CEh,12h,0C4h,16h,5Ah,0Ch,3Eh,12h,62h,15h,72h,06h,0Ch,92h	; CEDD ......Z.>.b.r...
	db 12h,86h,46h,0CAh,2Dh,0C3h,50h,06h,2Ah,54h,0B0h,13h,15h,09h,01h,15h	; CEED ..F.-.P.*T......
	db 06h,03h,65h,12h,09h,23h,0CBh,0A4h,26h,0A8h,0Ah,0D0h,2Ch,0CFh,13h,6Dh	; CEFD ..e..#..&...,..m
	db 0Ch,25h,12h,1Dh,06h,32h,15h,09h,64h,2Eh,0AFh,01h,67h,0B0h,6Ah,73h	; CF0D .%...2..d...g.js
	db 0B5h,0Fh,09h,03h,18h,06h,28h,15h,5Ch,06h,05h,0B1h,23h,44h,65h,70h	; CF1D ......(.\...#Dep
	db 0Fh,41h,06h,4Ch,12h,54h,15h,60h,06h,05h,01h,18h,24h,66h,0Ah,16h	; CF2D .A.L.T.`....$f..
	db 4Ah,15h,72h,09h,12h,06h,52h,12h,0Ch,01h,04h,0Fh,0C1h,0C4h,07h,03h	; CF3D J.r...R.........
	db 05h,72h,0C3h,0C5h,74h,10h,69h,06h,21h,15h,28h,03h,0Ch,12h,06h,01h	; CF4D .r..t.i.!.(.....
	db 4Dh,0A5h,0Bh,0A8h,66h,10h,34h,0Ch,39h,03h,3Dh,06h,2Ch,12h,06h,64h	; CF5D M...f.4.9.=.,..d
	db 15h,45h,07h,0D4h,0C7h,15h,1Eh,06h,66h,12h,72h,15h,61h,03h,0Bh,25h	; CF6D .E......f.r.a..%
	db 29h,6Fh,0A5h,0A9h,73h,27h,2Bh,76h,0A7h,0ABh,13h,26h,06h,4Dh,03h,31h	; CF7D )o..s'+v...&.M.1
	db 12h,6Dh,0Ch,09h,43h,08h,30h,0C5h,94h,19h,07h,0C4h,96h,14h,21h,06h	; CF8D .m..C.0.......!.
	db 75h,0Ch,2Ah,03h,06h,15h,0Ah,1Bh,0DBh,19h,0D9h,18h,0D0h,0Ch,2Bh,0B1h	; CF9D u.*...........+.
	db 35h,10h,14h,09h,39h,03h,01h,12h,5Ch,06h,06h,04h,29h,0D1h,12h,0Dh	; CFAD 5...9...\...)...
	db 10h,18h,4Bh,12h,0Bh,03h,72h,12h,56h,15h,0Eh,23h,26h,29h,2Bh,0A6h	; CFBD ..K...r.V..#&)+.
	db 0A9h,0ABh,0B2h,25h,0A3h,12h,31h,0A8h,6Ch,14h,6Eh,0Ch,12h,06h,1Dh,06h	; CFCD ...%..1.l.n.....
	db 69h,06h,0Ah,0C4h,0C8h,0D0h,45h,8Dh,12h,01h,6Ah,4Fh,14h,11h,40h,09h	; CFDD i.....E...jO..@.
	db 65h,15h,31h,06h,51h,15h,07h,0C8h,85h,07h,0Dh,0CAh,22h,4Ch,16h,16h	; CFED e.1.Q......."L..
	db 06h,2Ah,15h,4Eh,12h,5Eh,03h,0Ch,24h,50h,58h,21h,0A8h,0CFh,65h,72h	; CFFD .*.N.^..$PX!..er
	db 79h,73h,69h,6Dh,12h,20h,09h,56h,12h,19h,12h,71h,06h,08h,25h,12h	; D00D ysim. .V...q..%.
	db 0ADh,0AAh,10h,0Bh,0C9h,14h,14h,64h,09h,2Ah,15h,0Eh,12h,3Eh,03h,0Ah	; D01D .......d.*...>..
	db 04h,67h,6Bh,6Fh,69h,6Dh,71h,0CBh,0CFh,0Fh,14h,0Ah,06h,26h,12h,61h	; D02D .gkoimq......&.a
	db 15h,69h,06h,0Ah,03h,0C8h,0D4h,84h,8Dh,13h,28h,30h,2Bh,0B1h,12h,31h	; D03D .i........(0+..1
	db 12h,39h,06h,55h,15h,5Dh,03h,08h,03h,17h,0D7h,91h,14h,6Eh,66h,74h	; D04D .9.U.].......nft
	db 15h,14h,09h,1Eh,06h,4Fh,03h,02h,15h,0Bh,06h,0A5h,0AAh,34h,2Bh,2Dh	; D05D .....O.......4+-
	db 30h,0B2h,0ADh,0B0h,74h,12h,6Dh,0Ch,35h,00h,59h,00h,75h,00h,08h,88h	; D06D 0...t.m.5.Y.u...
	db 94h,92h,8Ch,90h,8Ah,8Eh,86h,12h,71h,06h,05h,12h,19h,15h,41h,03h	; D07D ........q.....A.
	db 08h,25h,0Ch,0A4h,10h,28h,11h,8Bh,12h,1Ah,13h,15h,23h,06h,27h,12h	; D08D .%...(......#.'.
	db 2Bh,03h,10h,04h,09h,0Fh,18h,44h,49h,4Fh,58h,84h,89h,8Fh,98h,0C4h	; D09D +......DIOX.....
	db 0C9h,0CFh,0D8h,14h,5Eh,03h,2Eh,15h,4Ah,12h,40h,09h,0Ah,03h,0Eh,74h	; D0AD ....^...J.@....t
	db 04h,11h,0D0h,44h,18h,0D4h,14h,13h,31h,12h,1Dh,09h,15h,09h,72h,09h	; D0BD ...D....1.....r.
	db 09h,0D0h,55h,07h,19h,10h,79h,0C7h,70h,0D9h,13h,69h,06h,62h,15h,0Dh	; D0CD ..U...y.p..i.b..
	db 12h,3Dh,12h,09h,07h,0Fh,41h,0Ch,0D2h,65h,6Fh,0C3h,71h,14h,77h,0Ch	; D0DD .=....A..eo.q.w.
	db 15h,06h,31h,12h,39h,15h,0Ah,07h,45h,8Ch,0C4h,0Fh,01h,0AAh,0A5h,08h	; D0ED ..1.9...E.......
	db 09h,19h,4Fh,06h,57h,12h,0Bh,15h,66h,03h,0Fh,05h,11h,0D1h,1Bh,45h	; D0FD ..O.W...f......E
	db 13h,0D3h,7Bh,85h,15h,0D5h,0DBh,0C5h,17h,0D7h,12h,28h,09h,62h,12h,41h	; D10D ..{........(.b.A
	db 03h,31h,15h,08h,16h,01h,0C4h,6Eh,03h,70h,0A4h,72h,13h,26h,12h,21h	; D11D .1.....n.p.r.&.!
	db 06h,19h,15h,05h,03h,09h,01h,06h,12h,0C7h,0D5h,0Bh,15h,0AAh,79h,14h	; D12D ..............y.
	db 6Eh,0Ch,0Ch,09h,12h,15h,52h,12h,0Ah,4Ah,67h,85h,11h,02h,0C8h,0D4h	; D13D n.....R..Jg.....
	db 54h,0B1h,64h,1Ah,4Fh,06h,43h,15h,1Fh,12h,17h,09h,10h,01h,0C1h,17h	; D14D T.d.O.C.........
	db 70h,0Dh,05h,1Ch,0DCh,43h,0A8h,58h,98h,1Ah,33h,0B4h,04h,1Ah,0Bh,06h	; D15D p....C.X..3.....
	db 4Bh,06h,5Fh,06h,73h,06h,10h,24h,2Ah,2Eh,0B4h,25h,27h,0AEh,31h,68h	; D16D K._.s..$*..%'.1h
	db 0AAh,6Eh,0B1h,0A7h,0ABh,72h,55h,00h,00h,00h,00h,00h,00h,00h,00h,00h	; D17D .n...rU.........
	db 00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h	; D18D ................
	db 00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h	; D19D ................
	db 00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h	; D1AD ................
	db 00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h	; D1BD ................
	db 00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h	; D1CD ................
	db 00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h	; D1DD ................
	db 00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h	; D1ED ................
	db 00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h	; D1FD ................
	db 00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h	; D20D ................
	db 00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h	; D21D ................
	db 00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h	; D22D ................
	db 00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h	; D23D ................
	db 00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h	; D24D ................
	db 00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h	; D25D ................
	db 00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h	; D26D ................
	db 00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h	; D27D ................
	db 00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h	; D28D ................
	db 00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h	; D29D ................
	db 00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h	; D2AD ................
	db 00h,00h	; D2BD ..
D_D2BF:
	db 00h	; D2BF .
MAPA_BORDE:
	db 00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h	; D2C0 ................
	db 00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h	; D2D0 ................
	db 00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h	; D2E0 ................
	db 00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h	; D2F0 ................
MAPA:
	db 00h,00h	; D300 ..
D_D302:
	db 00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h	; D302 ................
	db 00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h	; D312 ................
	db 00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h	; D322 ................
	db 00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h	; D332 ................
	db 00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h	; D342 ................
	db 00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h	; D352 ................
	db 00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h	; D362 ................
	db 00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h	; D372 ................
	db 00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h	; D382 ................
	db 00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h	; D392 ................
	db 00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h	; D3A2 ................
	db 00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h	; D3B2 ................
	db 00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h	; D3C2 ................
	db 00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h	; D3D2 ................
	db 00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h	; D3E2 ................
	db 00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h	; D3F2 ................
	db 00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h	; D402 ................
	db 00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h	; D412 ................
	db 00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h	; D422 ................
	db 00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h	; D432 ................
	db 00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h	; D442 ................
	db 00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h	; D452 ................
	db 00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h	; D462 ................
	db 00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h	; D472 ................
	db 00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h	; D482 ................
	db 00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h	; D492 ................
	db 00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h	; D4A2 ................
	db 00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h	; D4B2 ................
	db 00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h	; D4C2 ................
	db 00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h	; D4D2 ................
	db 00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h	; D4E2 ................
	db 00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h	; D4F2 ................
	db 00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h	; D502 ................
	db 00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h	; D512 ................
	db 00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h	; D522 ................
	db 00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h	; D532 ................
	db 00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h	; D542 ..............
D_D550:
	db 00h	; D550 .
D_D551:
	db 00h,00h,00h,00h,00h,00h,00h,00h,00h,00h	; D551 ..........
D_D55B:
	db 00h,00h,00h,00h,00h,00h,00h,00h,00h,00h	; D55B ..........
D_D565:
	db 00h,00h,00h,00h,00h,00h	; D565 ......
D_D56B:
	db 00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h	; D56B ............
D_D577:
	db 00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h	; D577 ................
	db 00h,00h,00h,00h,00h,00h,00h,00h,00h,00h	; D587 ..........
D_D591:
	db 00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h	; D591 ................
	db 00h	; D5A1 .
TABLA_FASES:
	db 0E1h,21h,91h,71h,3Ah,12h	; D5A2 .!.q:.
D_D5A8:
	db 0F1h,0D1h,71h,0A1h,36h,0Ch,91h,81h,0E1h,71h,32h,11h,0E1h,21h,71h,91h	; D5A8 ..q.6....q2..!q.
	db 33h,0Eh,0E1h,81h,91h,71h,39h,10h,0E1h,51h,91h,0A1h,38h,13h,0A1h,0D1h	; D5B8 3....q9..Q..8...
	db 0E1h,71h,37h,0Fh,71h,21h,0A1h,0F1h,34h,00h,0E1h,0D1h,0A1h,51h,3Bh,0Dh	; D5C8 .q7.q!..4....Q;.
	db 71h,81h,0E1h,0A1h,35h,14h,0E1h,0D1h,0A1h,0F1h,3Ah,0Eh,51h,0D1h,0A1h,0E1h	; D5D8 q...5.....:.Q...
	db 38h,0Fh,71h,51h,0E1h,31h,32h,12h,31h,81h,51h,0A1h,39h,14h,91h,0D1h	; D5E8 8.qQ.12.1.Q.9...
	db 71h,0E1h,3Bh,0Ch,91h,51h,31h,71h,37h,10h,0E1h,21h,0A1h,51h,32h,11h	; D5F8 q.;..Q1q7..!.Q2.
	db 91h,51h,0E1h,31h,36h,13h,0E1h,21h,91h,51h,34h,0Fh,51h,21h,0A1h,0E1h	; D608 .Q.16..!.Q4.Q!..
	db 35h,14h,0A1h,0D1h,31h,51h,3Ah,0Ch,71h,0D1h,0A1h,0E1h,38h,0Dh,31h,61h	; D618 5...1Q:.q...8.1a
	db 0A1h,51h,37h,12h,0A1h,21h,0E1h,0E1h,3Bh,10h,0E1h,0D1h,31h,51h,33h,0Fh	; D628 .Q7..!..;...1Q3.
	db 51h,0F1h,0A1h,71h,32h,11h,0E1h,21h,71h,0A1h,39h,00h,0E1h,0A1h,31h,0E1h	; D638 Q..q2..!q.9...1.
	db 37h,12h,0A1h,21h,0E1h,91h,3Ah,0Eh,91h,0D1h,0E1h,51h,36h,13h,31h,0A1h	; D648 7..!..:....Q6.1.
	db 51h,71h,34h,0Ch,0E1h,21h,0A1h,51h,33h,0Eh,51h,61h,0A1h,0E1h,37h,00h	; D658 Qq4..!.Q3.Qa..7.
	db 31h,51h,0A1h,0E1h,3Ah,0Dh,91h,21h,71h,0E1h,3Bh,14h,31h,61h,0A1h,0E1h	; D668 1Q..:..!q.;.1a..
	db 38h,0Fh,0A1h,0D1h,0E1h,51h,32h,0Eh,0A1h,21h,51h,0E1h,39h,14h,31h,61h	; D678 8....Q2..!Q.9.1a
	db 51h,0E1h,3Bh,0Eh,0E1h,0D1h,0A1h,51h,3Ah,0Fh,11h,11h,11h,11h,00h,00h	; D688 Q.;....Q:.......
	db 11h,11h,11h,11h,00h,00h,11h,11h,11h,11h,00h,00h,11h,11h,11h,11h	; D698 ................
	db 00h,00h,11h,11h,11h,11h,00h,00h,11h,11h,11h,11h,00h,00h,11h,11h	; D6A8 ................
	db 11h,11h,00h,00h,11h,11h,11h,11h,00h,00h,11h,11h,11h,11h,00h,00h	; D6B8 ................
	db 11h,11h,11h,11h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h	; D6C8 ................
	db 00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h	; D6D8 ................
	db 00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h	; D6E8 ................
	db 00h,00h,00h,00h,00h,00h,00h,00h	; D6F8 ........
D_D700:
	db 00h,00h,00h,00h,00h,00h,00h,00h,0FFh,0D5h,0AAh,0D5h,0AAh,0D5h,0AAh,0D5h	; D700 ................
	db 7Fh,0BFh,0DFh,0EFh,0F7h,0FBh,0FDh,0FEh,0FFh,55h,0AAh,55h,0AAh,55h,0AAh,55h	; D710 .........U.U.U.U
	db 0FEh,0FDh,0FAh,0F5h,0EAh,0D5h,0AAh,55h,0FFh,54h,0AAh,54h,0AAh,54h,0AAh,54h	; D720 .......U.T.T.T.T
	db 0AAh,55h,0AAh,55h,0AAh,55h,0AAh,55h,0AAh,0D5h,0AAh,0D5h,0AAh,0D5h,0AAh,0D5h	; D730 .U.U.U.U........
	db 2Ah,15h,8Ah,45h,0A2h,51h,0A8h,54h,0AAh,0D5h,0AAh,0D5h,0AAh,0D5h,0AAh,80h	; D740 *..E.Q.T........
	db 0FFh,0FFh,0FFh,0FFh,0FFh,0FFh,0FFh,0FFh,0ABh,55h,0AAh,55h,0AAh,55h,0AAh,54h	; D750 .........U.U.U.T
	db 0AAh,54h,0AAh,54h,0AAh,54h,0AAh,54h,00h,7Eh,7Eh,7Eh,7Eh,7Eh,7Eh,00h	; D760 .T.T.T.T.~~~~~~.
	db 0AAh,54h,0AAh,54h,0AAh,54h,0AAh,00h,0AAh,55h,0AAh,55h,0AAh,55h,0AAh,00h	; D770 .T.T.T...U.U.U..
	db 0FAh,4Dh,0AAh,4Dh,0AAh,4Dh,0AAh,4Dh,51h,0A5h,4Eh,9Eh,3Fh,7Fh,3Eh,0CDh	; D780 .M.M.M.MQ.N.?.>.
	db 0AAh,4Dh,0AAh,48h,0AFh,4Dh,0AAh,4Dh,0AAh,54h,0AAh,00h,0FFh,54h,0AAh,54h	; D790 .M.H.M.M.T...T.T
	db 0AAh,4Dh,0AAh,4Dh,0AAh,4Dh,0AAh,0Dh,01h,55h,2Bh,55h,2Bh,55h,2Bh,0FFh	; D7A0 .M.M.M...U+U+U+.
	db 0A9h,55h,0A9h,55h,0A9h,55h,01h,0FFh,85h,0A2h,71h,58h,0FCh,0D6h,7Ch,0B1h	; D7B0 .U.U.U....qX..|.
	db 6Ah,55h,6Ah,55h,6Ah,55h,00h,0FFh,0CDh,3Eh,6Bh,3Fh,1Ah,8Eh,44h,0A1h	; D7C0 jUjUjU...>k?..D.
	db 01h,0FDh,0A9h,55h,0A9h,55h,0A9h,55h,0FFh,0FFh,0FFh,0FFh,7Eh,00h,0FFh,0FFh	; D7D0 ...U.U.U....~...
	db 00h,7Fh,6Ah,55h,6Ah,55h,6Ah,55h,0A9h,53h,0A6h,4Dh,9Ah,35h,6Ah,0D5h	; D7E0 ..jUjUjU.S.M.5j.
	db 0FFh,0FFh,00h,54h,0AAh,55h,0AAh,55h,2Ah,95h,0CAh,65h,0B2h,59h,0ACh,56h	; D7F0 ...T.U.U*..e.Y.V
	db 0CAh,0D5h,0CAh,0D5h,0CAh,0D5h,0CAh,0C5h,0CAh,65h,0B2h,59h,0ACh,56h,0ABh,54h	; D800 .........e.Y.V.T
	db 0F3h,0FBh,0FBh,0FBh,0FBh,0FBh,0FBh,0F3h,0AAh,54h,0A9h,53h,0A6h,4Dh,9Ah,35h	; D810 .........T.S.M.5
	db 80h,14h,2Ah,54h,29h,52h,25h,0Ah,0FEh,0D4h,0AAh,00h,0EFh,4Dh,0AAh,00h	; D820 ..*T)R%......M..
	db 0FFh,4Dh,0AAh,4Dh,0AAh,4Dh,0AAh,4Dh,0AAh,0D5h,0AAh,80h,0FFh,0D5h,0AAh,0D5h	; D830 .M.M.M.M........
	db 0AAh,4Dh,0AAh,4Dh,0AAh,4Dh,0AAh,08h,0FFh,0D5h,0AAh,0C0h,0A3h,0C9h,0ACh,0CEh	; D840 .M.M.M..........
	db 0FFh,54h,0AAh,0Ch,8Ah,2Ch,6Ah,0CCh,0FFh,55h,0AAh,00h,0FFh,55h,0AAh,54h	; D850 .T...,j..U...U.T
	db 29h,93h,0C6h,45h,92h,39h,6Ch,0D6h,0AAh,4Ch,0AAh,4Ch,0AAh,4Ch,0AAh,4Ch	; D860 )..E.9l..L.L.L.L
	db 0ABh,0CDh,0AAh,0CDh,0AAh,0CDh,0AAh,0CCh,0A9h,0C3h,0A6h,0C0h,0BFh,0D5h,0AAh,80h	; D870 ................
	db 0ABh,55h,0AAh,00h,0FFh,55h,0AAh,00h,2Ah,8Ch,0CAh,0Ch,0FAh,54h,0AAh,00h	; D880 .U...U..*....T..
	db 0FFh,0D5h,0AAh,0C0h,0AFh,0CDh,0AAh,0CDh,0FFh,55h,0AAh,00h,0FFh,55h,0AAh,55h	; D890 .........U...U.U
	db 0FFh,54h,0AAh,0Ch,0EAh,4Ch,0AAh,4Ch,0AAh,0CDh,0AAh,0CDh,0AAh,0CDh,0AAh,0CDh	; D8A0 .T...L.L........
	db 0FFh,0D5h,0AAh,0C0h,0AAh,0C5h,0AAh,0C5h,0FFh,55h,0AAh,54h,0E8h,55h,0E8h,0D7h	; D8B0 .........U.T.U..
	db 0FFh,54h,0AAh,0Ch,0AAh,5Ch,0AAh,5Ch,0ABh,0DFh,0AAh,0D5h,0AAh,0D5h,0A0h,0C4h	; D8C0 .T...\.\........
	db 0AAh,0FCh,0AAh,54h,0AAh,54h,0Ah,5Ch,0AAh,0C5h,0AAh,0C5h,0BFh,0D5h,0AAh,80h	; D8D0 ...T.T.\........
	db 28h,15h,0E8h,55h,0EBh,55h,0AAh,00h,0EFh,0EFh,0EFh,0Fh,0F7h,0FBh,0FDh,0FEh	; D8E0 (..U.U..........
	db 0FAh,0F5h,0FAh,0F5h,0FAh,0F5h,0FAh,0F5h,0A7h,57h,0A7h,50h,0AFh,5Fh,0BFh,7Fh	; D8F0 .........W.P._..
	db 0FFh,0FFh,0FFh,0FFh,0AAh,55h,0AAh,55h,7Ah,0B5h,0DBh,0E7h,0A2h,51h,0B8h,74h	; D900 .....U.Uz....Q.t
	db 0AAh,55h,0ABh,57h,0Fh,0EFh,0EFh,0EFh,2Ah,15h,8Ah,45h,0A0h,57h,0A7h,57h	; D910 .U.W....*..E.W.W
	db 7Fh,0BFh,0DFh,0EFh,0F2h,0F1h,0F8h,0F4h,0FFh,0FFh,0FFh,0FFh,0AAh,55h,0AAh,55h	; D920 .............U.U
	db 0FAh,0F5h,0FAh,0F5h,0FAh,0F5h,0FAh,0F5h,0FEh,0FDh,0FAh,0F5h,0AAh,55h,0BAh,75h	; D930 .............U.u
	db 0FAh,0F5h,0FBh,0F7h,0EAh,0D5h,0AAh,55h,7Ah,0B5h,0DAh,0E5h,0A2h,51h,0A8h,54h	; D940 .......Uz....Q.T
	db 0E7h,0EBh,0EDh,0Eh,76h,0B9h,0D8h,0E4h,0FFh,0FFh,0FFh,0FFh,0AAh,55h,80h,7Eh	; D950 ....v........U.~
	db 7Eh,81h,0FFh,0FFh,0AAh,55h,0AAh,55h,0FAh,0F5h,0F9h,0F5h,0F9h,0F5h,0F9h,0F4h	; D960 ~....U.U........
	db 7Ah,0B5h,0BAh,0B5h,0BAh,0B5h,0BAh,75h,81h,30h,40h,42h,00h,04h,10h,81h	; D970 z......u.0@B....
	db 62h,91h,88h,44h,20h,17h,87h,47h,0FEh,0FEh,0FEh,0E0h,0E7h,0EBh,0EDh,0Eh	; D980 b..D ..G........
	db 0FAh,0F5h,0FAh,0F5h,7Ah,0B5h,0DBh,0E7h,7Fh,7Fh,7Fh,07h,0E7h,0D7h,0A7h,50h	; D990 ....z..........P
	db 0F7h,0FBh,0FDh,0FEh,0AAh,55h,0ABh,57h,7Eh,0BDh,0DAh,0E5h,0E2h,0D1h,0A8h,54h	; D9A0 .....U.W~......T
	db 0AFh,5Fh,0BFh,7Fh,2Ah,15h,8Ah,45h,0Eh,0EDh,0EAh,0E5h,0E0h,0FEh,0FEh,0FEh	; D9B0 ._..*..E........
	db 0A2h,51h,0B8h,74h,0FAh,0F5h,0FAh,0F5h,20h,17h,87h,47h,07h,7Fh,7Fh,7Fh	; D9C0 .Q.t.... ..G....
	db 0FCh,0F3h,0ECh,0D0h,0A2h,0A4h,41h,48h,7Eh,81h,00h,00h,00h,0C0h,80h,00h	; D9D0 ......AH~.......
	db 07h,0FBh,0F5h,0EAh,0D4h,6Ah,56h,1Eh,43h,80h,80h,80h,80h,80h,80h,40h	; D9E0 .....jV.C......@
	db 02h,01h,00h,00h,00h,00h,80h,40h,02h,01h,01h,09h,01h,01h,09h,02h	; D9F0 .......@........
	db 78h,7Eh,74h,6Bh,55h,0ABh,0DFh,0E0h,00h,00h,00h,00h,12h,00h,81h,7Eh	; DA00 x~tkU..........~
	db 12h,02h,25h,85h,0Bh,37h,0CFh,3Fh,7Fh,0BFh,0DFh,0EFh,0F0h,0F7h,0F7h,0F6h	; DA10 ..%..7.?........
	db 0FFh,0FFh,0FFh,0FFh,00h,0FFh,0FFh,00h,0FEh,0FDh,0FAh,0F5h,0Ah,0E5h,0EAh,65h	; DA20 ...............e
	db 0F6h,0F6h,0F6h,0F6h,0F6h,0F6h,0F6h,0F6h,6Ah,65h,6Ah,65h,6Ah,65h,6Ah,65h	; DA30 ........jejejeje
	db 0F6h,0F7h,0F7h,0F0h,0EAh,0D5h,0AAh,55h,00h,0FFh,0FFh,00h,0AAh,55h,0AAh,55h	; DA40 .......U.....U.U
	db 6Ah,0E5h,0EAh,05h,0A2h,51h,0A8h,54h,2Ah,01h,0BDh,3Dh,0BDh,3Dh,81h,7Eh	; DA50 j....Q.T*..=.=.~
	db 0F7h,0F7h,0F7h,0F7h,0F2h,0F5h,0F2h,0F5h,0EFh,0AAh,4Dh,0A8h,5Fh,0AAh,55h,00h	; DA60 ..........M._.U.
	db 0AEh,5Dh,0BAh,75h,0Ah,65h,6Bh,07h,77h,0BBh,0DDh,0EEh,70h,0B6h,0D6h,0E0h	; DA70 .].u.ek.w...p...
	db 0A0h,56h,0B6h,70h,0EAh,0D5h,0ABh,57h,02h,61h,68h,04h,22h,11h,88h,44h	; DA80 .V.p...W.ah."..D
	db 0AAh,5Ch,0AAh,5Ch,0FAh,54h,0AAh,00h,0FFh,0FFh,0FFh,0FFh,00h,0F5h,0FAh,0F5h	; DA90 .\.\.T..........
	db 0FAh,0F5h,0FAh,00h,0AAh,55h,0AAh,55h,0C7h,39h,44h,7Dh,28h,29h,28h,45h	; DAA0 .....U.U.9D}()(E
	db 0AAh,0D5h,0AAh,0D2h,0AAh,0D3h,0ABh,0D3h,82h,21h,40h,44h,00h,83h,0FFh,0BBh	; DAB0 .........!@D....
	db 0A1h,0A4h,0A6h,0A6h,0A4h,0A0h,0A1h,0BFh,0FCh,0FCh,7Ch,7Eh,63h,0C1h,88h,9Ch	; DAC0 ..........|~c...
	db 92h,92h,0F2h,0F2h,0F2h,0F2h,0F2h,0F2h,0BFh,0BFh,0BFh,0BFh,0BFh,0BFh,0BFh,80h	; DAD0 ................
	db 9Ch,9Ch,9Ch,88h,0C1h,0E3h,0FFh,00h,0F2h,0F2h,0FEh,0FEh,0FEh,0FEh,0FEh,00h	; DAE0 ................
	db 0AAh,54h,0AAh,94h,0AAh,94h,0AAh,94h,0AAh,0D3h,0ABh,0D2h,0AAh,0D5h,0AAh,80h	; DAF0 .T..............
	db 0AAh,0D7h,0D7h,7Ch,00h,83h,7Ch,00h,0AAh,94h,0AAh,94h,0AAh,54h,0AAh,00h	; DB00 ...|..|......T..
	db 0FFh,80h,0BFh,0A1h,0A0h,0A4h,0A4h,0A0h,0FFh,00h,0FFh,0FCh,0FCh,0FCh,0FCh,0FCh	; DB10 ................
	db 0FFh,00h,0FEh,0F2h,0F2h,62h,62h,02h,0FFh,0D4h,0A9h,0D2h,0AAh,0D3h,0AAh,0D2h	; DB20 .....bb.........
	db 0AAh,0D2h,0AAh,0D2h,0AAh,0D2h,0AAh,0D2h,0AAh,0D2h,0ABh,0D2h,0AAh,0D5h,0AAh,80h	; DB30 ................
	db 83h,7Ch,87h,04h,04h,83h,0FCh,0C0h,0C4h,0C0h,0C4h,0C0h,0C4h,0C0h,0D4h,0C1h	; DB40 .|..............
	db 0C0h,0C0h,0C3h,0FEh,7Ch,0BBh,7Ch,00h,0AAh,94h,0AAh,94h,0AAh,54h,0AAh,00h	; DB50 ....|.|......T..
	db 0AAh,94h,0AAh,94h,0AAh,94h,0AAh,94h,0FFh,54h,2Ah,94h,0AAh,94h,0AAh,94h	; DB60 .........T*.....
	db 0FFh,80h,0BFh,0BFh,0A2h,0AEh,0AEh,0AFh,0FFh,00h,0FFh,0FFh,0A2h,0B6h,0B6h,76h	; DB70 ...............v
	db 0FFh,00h,0FEh,0FEh,76h,0AAh,0AAh,0AAh,0A7h,0AEh,0AEh,0A2h,0BFh,0BFh,0A7h,0A7h	; DB80 ....v...........
	db 76h,0B6h,0B6h,0B6h,0FFh,0FFh,20h,20h,62h,0AAh,0AAh,0AAh,0FEh,0FEh,82h,82h	; DB90 v.....  b.......
	db 0A7h,0A7h,0A7h,0A7h,0A1h,0A1h,0BFh,80h,27h,23h,23h,27h,27h,27h,0FFh,00h	; DBA0 ........'##'''..
	db 9Eh,8Eh,8Eh,9Eh,82h,82h,0FEh,00h,0FFh,80h,0BFh,0BFh,0BFh,0BEh,0BCh,0B8h	; DBB0 ................
	db 0FFh,00h,0FFh,9Ch,9Ch,00h,00h,9Ch,0FFh,00h,0FEh,0FEh,0FEh,3Eh,1Eh,8Eh	; DBC0 .............>..
	db 0B9h,0B9h,0B8h,0BCh,0BEh,0BFh,0BFh,0B9h,9Ch,9Ch,9Ch,00h,00h,9Ch,9Ch,9Ch	; DBD0 ................
	db 0CEh,0FEh,0FEh,3Eh,1Eh,8Eh,0CEh,0CEh,0B8h,0BCh,0BEh,0BFh,0BFh,0BFh,0BFh,80h	; DBE0 ...>............
	db 9Ch,00h,00h,9Ch,9Ch,0FFh,0FFh,00h,8Eh,1Eh,3Eh,0FEh,0FEh,0FEh,0FEh,00h	; DBF0 ..........>.....
	db 0FFh,80h,0BFh,0BFh,0B8h,0B8h,0BFh,0B3h,0FFh,00h,0FFh,0FFh,07h,07h,3Fh,3Fh	; DC00 ..............??
	db 0FFh,00h,0FEh,0FEh,0FEh,86h,82h,92h,0A1h,0A5h,0A7h,0A7h,0A3h,0B1h,0B9h,0B9h	; DC10 ................
	db 31h,20h,24h,24h,24h,24h,24h,24h,92h,92h,92h,82h,86h,9Eh,9Eh,9Eh	; DC20 1 $$$$$$........
	db 0B9h,0A9h,0A1h,0B3h,0BFh,0BFh,0BFh,80h,0E4h,0E4h,0E4h,0E0h,0F1h,0FFh,0FFh,00h	; DC30 ................
	db 9Eh,9Eh,0FEh,0FEh,0FEh,0FEh,0FEh,00h,0FFh,0FFh,00h,00h,00h,00h,00h,00h	; DC40 ................
	db 0C0h,0C0h,0C0h,0C0h,0C0h,0C0h,0C0h,0C0h,03h,03h,03h,03h,03h,03h,03h,03h	; DC50 ................
	db 00h,00h,00h,00h,00h,00h,0FFh,0FFh,41h,41h,49h,7Fh,0FFh,3Fh,0F1h,0E0h	; DC60 ........AAI..?..
	db 06h,86h,0FEh,0FEh,0FEh,0C2h,82h,9Eh,0B3h,0B1h,0B0h,0B0h,0B2h,0B3h,0BFh,80h	; DC70 ................
	db 24h,24h,20h,20h,24h,3Fh,0FFh,00h,9Eh,9Eh,82h,0C2h,0FEh,0FEh,0FEh,00h	; DC80 $$  $?..........
	db 00h,00h,00h,00h,00h,08h,00h,00h,00h,02h,00h,00h,00h,00h,00h,00h	; DC90 ................
	db 00h,00h,40h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,02h,00h,00h	; DCA0 ..@.............
	db 00h,00h,00h,00h,10h,28h,10h,00h,0FFh,80h,0BFh,0B3h,0B1h,0B1h,0B0h,0B0h	; DCB0 .....(..........
	db 0FFh,00h,0FFh,0CEh,0CCh,0C8h,0C9h,0C9h,0FFh,00h,0FEh,1Eh,0Eh,0C6h,0E6h,0E6h	; DCC0 ................
	db 0B2h,0B2h,0B3h,0B3h,0B3h,0B3h,0B3h,0BFh,49h,49h,09h,09h,88h,8Ch,0CEh,0FFh	; DCD0 ........II......
	db 0E6h,0E6h,0E6h,0E6h,0C6h,0Eh,1Eh,0FEh,0A3h,0ADh,0ADh,0A3h,0AFh,0AFh,0BFh,80h	; DCE0 ................
	db 46h,5Dh,4Dh,64h,75h,45h,0FFh,00h,0C6h,5Ah,5Ah,46h,5Ah,5Ah,0FEh,00h	; DCF0 F]MduE...ZZFZZ..
	db 0FFh,80h,0BFh,0BFh,0BFh,0BFh,0BFh,0BFh,0FFh,00h,0FFh,0F7h,0E3h,0C1h,80h,0E3h	; DD00 ................
	db 0FFh,00h,0FEh,0FEh,0FEh,0FEh,0FEh,0FEh,0BFh,0BDh,0B9h,0B0h,0A0h,0B0h,0B9h,0BDh	; DD10 ................
	db 0E3h,0E3h,0E3h,00h,00h,00h,0E3h,0E3h,0FEh,0DEh,0CEh,06h,02h,06h,0CEh,0DEh	; DD20 ................
	db 0BFh,0BFh,0BFh,0BFh,0BFh,0BFh,0BFh,80h,0E3h,0E3h,80h,0C1h,0E3h,0F7h,0FFh,00h	; DD30 ................
	db 0FEh,0FEh,0FEh,0FEh,0FEh,0FEh,0FEh,00h,0BFh,0BFh,0BFh,0BFh,0BFh,0BFh,0BFh,0BFh	; DD40 ................
	db 0E3h,0E3h,0E3h,0E3h,0E3h,0E3h,0E3h,0E3h,0FEh,0FEh,0FEh,0FEh,0FEh,0FEh,0FEh,0FEh	; DD50 ................
	db 0FFh,00h,0FFh,0FFh,0FFh,0FFh,0FFh,0FFh,0FFh,0FFh,0FFh,00h,00h,00h,0FFh,0FFh	; DD60 ................
	db 0FFh,0FFh,0FFh,0FFh,0FFh,0FFh,0FFh,00h,0FFh,55h,0AAh,35h,0AAh,35h,0AAh,35h	; DD70 .........U.5.5.5
	db 0EAh,55h,0AAh,35h,0AAh,35h,0AAh,35h,0FBh,53h,0AAh,50h,0AFh,55h,0AAh,50h	; DD80 .U.5.5.5.S.P.U.P
	db 0BEh,0BCh,0BCh,0BCh,0BCh,0BCh,0BCh,0BEh,39h,18h,98h,98h,98h,99h,19h,39h	; DD90 ........9......9
	db 9Eh,9Eh,9Eh,1Eh,1Eh,1Eh,1Eh,9Eh,0B8h,0B0h,0B2h,0B2h,0B2h,0B2h,0B0h,0B8h	; DDA0 ................
	db 0C1h,41h,4Fh,43h,43h,4Fh,4Fh,0CFh,06h,06h,3Eh,0Eh,0Eh,3Eh,3Eh,3Eh	; DDB0 .AOCCOO...>..>>>
	db 0FFh,80h,0BFh,0BFh,0A0h,0A0h,0B9h,0B9h,0FFh,00h,0FFh,0FFh,7Fh,7Fh,0FFh,04h	; DDC0 ................
	db 0FFh,00h,0FEh,0FEh,82h,82h,9Eh,8Eh,0B9h,0B9h,0B9h,0B9h,0B9h,0BFh,0BFh,0BFh	; DDD0 ................
	db 04h,3Ch,1Ch,1Ch,3Ch,3Ch,04h,04h,8Eh,9Eh,9Eh,82h,82h,0FEh,1Eh,1Eh	; DDE0 .<..<<..........
	db 0BFh,84h,0ADh,0ACh,0ADh,0ADh,0BFh,80h,0FFh,0EDh,54h,0C4h,55h,55h,0FFh,00h	; DDF0 ..........T.UU..
	db 0FEh,0A2h,0AEh,22h,3Ah,0A2h,0FEh,00h,0FFh,80h,80h,81h,80h,80h,80h,80h	; DE00 ...":...........
	db 0FFh,00h,00h,0F8h,0FCh,7Ch,3Eh,1Eh,0FFh,01h,01h,01h,01h,01h,01h,01h	; DE10 .....|>.........
	db 81h,80h,80h,80h,80h,80h,80h,80h,0FFh,0FFh,78h,78h,3Ch,1Ch,0Fh,7Fh	; DE20 ..........xx<...
	db 01h,01h,01h,01h,01h,01h,81h,01h,80h,80h,80h,80h,80h,80h,80h,0FFh	; DE30 ................
	db 3Fh,1Eh,0Eh,04h,00h,00h,00h,0FFh,01h,01h,01h,01h,01h,01h,01h,0FFh	; DE40 ?...............
	db 0EAh,55h,0AAh,35h,0AAh,35h,0AAh,00h,0ABh,53h,0AAh,50h,0AFh,55h,0AAh,50h	; DE50 .U.5.5...S.P.U.P
	db 0ABh,53h,0AAh,50h,0AFh,55h,0AAh,00h,0AAh,0CDh,0AAh,0C0h,0BFh,0D5h,0AAh,80h	; DE60 .S.P.U..........
	db 0AAh,55h,0AAh,00h,0FFh,55h,0AAh,00h,0AAh,4Ch,0AAh,0Ch,0FAh,54h,0AAh,00h	; DE70 .U...U...L...T..
	db 00h,00h,00h,00h,00h,00h,00h,00h	; DE80 ........
D_DE88:
	db 00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h	; DE88 ................
	db 00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h	; DE98 ................
	db 00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h	; DEA8 ................
	db 00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h	; DEB8 ................
	db 00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h	; DEC8 ................
	db 00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h	; DED8 ................
	db 00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h	; DEE8 ................
	db 00h,00h,00h,00h,00h,00h,00h,00h,00h,00h	; DEF8 ..........
D_DF02:
	db 02h,0Ah,04h,0Ah,0Dh,06h,04h,06h,08h	; DF02 .........
D_DF0B:
	db 01h,03h,05h,07h,0Bh,0Ch,09h,0Fh,0Eh	; DF0B .........
D_DF14:
	db 0F1h,0F4h,0F5h,00h,00h,00h,00h,00h,00h,0F2h,00h,00h,0F6h,00h,00h,0F9h	; DF14 ................
	db 00h,00h,0F3h,0F4h,0F5h,0F6h,00h,00h,0F9h,00h,00h,0F3h,00h,00h,00h,00h	; DF24 ................
	db 00h,00h,00h,00h,0F3h,0F4h,0F5h,00h,00h,00h,00h,00h,00h,0F3h,00h,00h	; DF34 ................
	db 0F6h,00h,00h,0F9h,00h,00h,0F3h,0F4h,0F5h,0F6h,00h,00h,0F9h,00h,00h,34h	; DF44 ...............4
	db 26h,32h,27h,15h,13h,33h,28h,35h,36h,37h,38h,39h,0Bh,3Ah,3Bh,3Ch	; DF54 &2'..3(56789.:;<
	db 72h	; DF64 r
D_DF65:
	db 02h,0Ah,04h,0Ah,0Dh,06h,04h,06h,08h,11h,1Bh,17h,22h,0Ah,20h,19h	; DF65 ............". .
	db 1Eh,24h,3Dh,3Eh,3Fh,40h,41h,40h,42h,3Eh,43h,44h,45h,47h,46h,0Dh	; DF75 .$=>?@A@B>CDEGF.
	db 46h,48h,45h,49h,4Ah,4Bh,47h,4Dh,4Fh,4Eh,48h,4Ch,50h,51h,52h,53h	; DF85 FHEIJKGMONHLPQRS
	db 54h,55h,56h,57h,58h,59h,5Ah,5Bh,5Ch,5Dh,00h,5Fh,60h,61h,62h,63h	; DF95 TUVWXYZ[\]._`abc
	db 64h,65h,66h,55h,67h,68h,69h,6Ah,63h,64h,65h,66h,6Bh,67h,68h,69h	; DFA5 defUghijcdefkghi
	db 6Ah,02h,0Ah,04h,0Ah,55h,06h,04h,06h,08h,82h,83h,84h,78h,79h,7Ah	; DFB5 j....U.......xyz
	db 7Bh,7Ch,7Dh,01h,75h,05h,76h,77h,7Eh,7Fh,80h,81h,85h,88h,8Dh,86h	; DFC5 {|}.u.vw~.......
	db 89h,8Ch,87h,8Ah,8Bh,8Eh,8Fh,90h,91h,92h,93h,94h,95h,96h,97h,98h	; DFD5 ................
	db 99h,9Ah,9Bh,9Ch,9Dh,9Eh,9Fh,0A0h,0A1h,0A2h,0A3h,0A4h,0A5h,0A6h,0A7h,0A8h	; DFE5 ................
	db 0Ah,0A9h,0Ah,0AAh,00h,0ABh,0Ah,0ACh,0Ah,0B2h,00h,0B4h,0B3h,0B6h,0B2h,00h	; DFF5 ................
	db 0B4h,0B5h,0B2h,0B5h,00h,00h,0B4h,0B6h,0B3h,0B4h,0B2h,0B6h,00h,0B5h,0B3h,0B4h	; E005 ................
	db 00h,0B2h,0B3h,00h,0B7h,0B8h,0B9h,0BAh,0BBh,0BCh,0BDh,0BEh,0BFh	; E015 .............
D_E022:
	db 0C0h,0C1h,0C2h,0C3h,0C4h,0C5h,0C6h,0C7h,0C8h	; E022 .........
D_E02B:
	db 0C0h,0C1h,0C2h,0C9h,0CAh,0CBh,0C6h,0C7h,0C8h	; E02B .........
D_E034:
	db 0C0h,0CCh,0C2h,0C3h,0CDh,0C5h,0C6h,0CEh,0C8h,0CFh,03h,0D1h,0D0h,06h,0EBh,0EAh	; E034 ................
	db 0Fh,0ECh,0D1h,0CFh,03h,0EBh,0D0h,06h,0ECh,0EAh,0Fh,03h,0D1h,0CFh,06h,0EBh	; E044 ................
	db 0D0h,0Fh,0ECh,0EAh,0D8h,0D9h,0DAh,0DBh,0DCh,0DDh,0DEh,0DFh,0E0h,0E1h,0E2h,0E3h	; E054 ................
	db 0E4h,0E5h,0E6h,0E7h,0E8h,0E9h,0C0h,0CCh,0C2h,0D5h,0D6h,0D7h,0C6h,0CEh,0C8h,00h	; E064 ................
	db 00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h	; E074 ................
	db 00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h	; E084 ................
	db 00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h	; E094 ................
	db 00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h	; E0A4 ................
	db 00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h	; E0B4 ................
	db 01h,03h,05h,07h,06h,0Ch,09h,0Fh,0Eh,01h,10h,0Ch,07h,12h,13h,09h	; E0C4 ................
	db 14h,0Ch,01h,03h,05h,07h,15h,0Ch,09h,0Fh,0Eh,16h,03h,18h,07h,06h	; E0D4 ................
	db 0Ch,1Ah,0Fh,1Ch,1Dh,03h,21h,07h,06h,0Ch,1Fh,0Fh,23h,25h,25h,25h	; E0E4 ......!.....#%%%
	db 25h,25h,25h,25h,25h,25h,01h,26h,05h,27h,15h,13h,09h,28h,0Eh,29h	; E0F4 %%%%%%.&.'...(.)
	db 2Bh,2Ah,2Eh,2Ch,2Dh,2Fh,30h,31h,32h,33h,34h,35h,15h,2Dh,0EDh,0EEh	; E104 +*.,-/012345.-..
	db 0EFh,36h,37h,38h,39h,0Bh,3Ah,3Bh,3Ch,72h,00h,00h,00h,00h,00h,00h	; E114 .6789.:;<r......
	db 00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,0FFh,00h,0FFh,00h,0FFh	; E124 ................
	db 00h,0FFh,00h,0FFh,00h,0FFh,00h,0FFh,00h,0FFh,00h,0FFh,00h,0FFh,00h,0FFh	; E134 ................
	db 00h,0FFh,00h,0FFh,00h,0FFh,00h,0FFh,00h,0FFh,00h,0FFh,00h,0FFh,00h,0FFh	; E144 ................
	db 00h,0FFh,00h,0FFh,00h,0FFh,00h,0FFh,00h,0FFh,00h,0FFh,00h,0FFh,00h,0FFh	; E154 ................
	db 00h,0FFh,00h,0FFh,00h,0FFh,00h,0FFh,00h,0FFh,00h,0FFh,00h,0FFh,00h,0FFh	; E164 ................
	db 00h,0FFh,00h,0FFh,00h,0FFh,00h,0FFh,00h,0FFh,00h,0FFh,7Fh,00h,0FFh,00h	; E174 ................
	db 0FFh,00h,0FFh,00h,0FFh,00h,0FFh,00h,0FFh,00h,0FFh,00h,0FFh,00h,0FFh,00h	; E184 ................
	db 0FFh,00h,0FFh,00h,0FFh,00h,0FFh,00h,0FFh,00h,0FFh,00h,0FFh,00h,0FFh,00h	; E194 ................
	db 0FFh,00h,0FFh,00h,0FFh,00h,0FFh,00h,0FFh,00h,0FFh,00h,0FFh,00h,0FFh,00h	; E1A4 ................
	db 0FFh,00h,0FFh,00h,0FFh,00h,0FFh,00h,0FFh,00h,0FFh,00h,0FFh,00h,0FFh,00h	; E1B4 ................
	db 0FFh,00h,0FFh,00h,0FFh,00h,0FFh,00h,0FFh,00h,0FFh,00h,0FFh,00h,0FFh,00h	; E1C4 ................
	db 0FFh,00h,0FFh,00h,0FFh,00h,0FFh,00h,0FFh,00h,0FFh,00h,0FFh,00h,0FFh,00h	; E1D4 ................
	db 0FFh,00h,0FFh,00h,0FFh,00h,0FFh,00h,0FFh,00h,0FFh,00h,0FFh,00h,0FFh,00h	; E1E4 ................
	db 0FFh,00h,0FFh,00h,0FFh,00h,0FFh,00h,0FFh,00h,0FFh,00h,00h,0FFh,00h,0FFh	; E1F4 ................
	db 00h,0FFh,00h,0FFh,00h,0FFh,00h,0FFh,00h,0FFh,00h,0FFh,00h,0FFh,00h,0FFh	; E204 ................
	db 00h,0FFh,00h,0FFh,00h,0FFh,00h,0FFh,00h,0FFh,00h,0FFh,00h,0FFh,00h,0FFh	; E214 ................
	db 00h,0FFh,00h,0FFh,00h,0FFh,00h,0FFh,00h,0FFh,00h,0FFh,00h,0FFh,00h,0FFh	; E224 ................
	db 00h,0FFh,00h,0FFh,00h,0FFh,00h,0FFh,00h,0FFh,00h,0FFh,00h,0FFh,00h,0FFh	; E234 ................
	db 00h,0FFh,00h,0FFh,00h,0FFh,00h,0FFh,00h,0FFh,00h,0FFh,00h,0FFh,00h,0FFh	; E244 ................
	db 00h,0FFh,00h,0FFh,00h,0FFh,00h,0FFh,00h,0FFh,00h,0FFh,00h,0FFh,00h,0FFh	; E254 ................
	db 00h,0FFh,00h,0FFh,00h,0FFh,00h,0FFh,00h,0FFh,00h,0FFh,00h,0FFh,00h,0FFh	; E264 ................
	db 00h,0FFh,00h,0FFh,00h,0FFh,00h,0FFh,00h,0FFh,00h,0FFh,0FFh,00h,0FFh,00h	; E274 ................
	db 0FFh,00h,0FFh,00h,0FFh,00h,0FFh,00h,0FFh,00h,0FFh,00h	; E284 ............
; etiquetas dentro de instrucciones (operandos que el programa modifica)
D_4369	equ 04369h
D_4370	equ 04370h
D_4385	equ 04385h
D_438C	equ 0438Ch
D_439F	equ 0439Fh
D_4A24	equ 04A24h
D_4A32	equ 04A32h
D_4A41	equ 04A41h
D_4A51	equ 04A51h
D_4D7A	equ 04D7Ah
D_4D7D	equ 04D7Dh
D_5010	equ 05010h
D_5013	equ 05013h
D_5016	equ 05016h
D_501B	equ 0501Bh
D_501C	equ 0501Ch
D_5027	equ 05027h
D_502C	equ 0502Ch
D_50EB	equ 050EBh
D_50EC	equ 050ECh
D_50EE	equ 050EEh
D_5252	equ 05252h
D_5253	equ 05253h
D_54F4	equ 054F4h
D_54F5	equ 054F5h
D_54F7	equ 054F7h
D_5513	equ 05513h
D_55C4	equ 055C4h
D_5753	equ 05753h
D_7317	equ 07317h
D_74FA	equ 074FAh
D_74FC	equ 074FCh
D_7500	equ 07500h
D_78A1	equ 078A1h
