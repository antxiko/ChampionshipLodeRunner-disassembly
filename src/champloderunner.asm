; ==========================================================================
; CHAMPIONSHIP LODE RUNNER - MSX (Sony) - cartucho de 32 KB
; ==========================================================================
; Generado por tools/mkasm.py a partir del trazado de flujo real.
; Los comentarios provienen de tools/../src/*.notes y estan anclados a
; direccion, de modo que sobreviven a un retrazado.
; ==========================================================================

	org 0x04000


; ----------------------------------------------------------------------
; DATOS cabecera: "AB" y la direccion de INIT (0x4004). Las otras tres
;   direcciones de la cabecera no estan: encima de ellas empieza ya el
;   programa
;   0x4000..0x4004  (4 bytes)
DATA_cabecera:
	defb 041h,042h,004h,040h	; 4000

; ======================================================================
; CODIGO 0x4004..0x4035  (49 bytes)
; ======================================================================



; ----------------------------------------------------------------------
; ===== ARRANQUE =====
; ----------------------------------------------------------------------
init:		; INIT: la BIOS salta aqui al encender
	ld sp,0f000h		;4004   ; la pila, por encima de todas las variables (de E000 a E9FF)
	di			;4007   ; sin interrupciones hasta que la portada este pintada
	im 1		;4008
	ld a,000h		;400a
	ld (0e9f4h),a		;400c   ; se escribe y no se lee
	call pagina_2		;400f   ; el cartucho entero a la vista: tambien la pagina 2, donde estan los niveles
	ld a,007h		;4012
	ld e,0beh		;4014   ; mezclador: solo suena el canal A, sin ruido
	call 00093h		;4016   ; BIOS WRTPSG - Writes data to PSG-register | 1011 1110: tono en A, todo lo demas callado
	ld a,001h		;4019   ; registro 1: la parte alta del tono de A
	ld e,000h		;401b   ; cero: cada efecto solo cambia la parte baja
	call 00093h		;401d   ; BIOS WRTPSG - Writes data to PSG-register
	call 0013eh		;4020   ; BIOS RDVDP - Reads VDP status register | lee el estado del VDP para apagar el aviso pendiente
	ld hl,04035h		;4023   ; los ocho registros del VDP
	ld bc,00800h		;4026   ; ocho registros, desde el 0
L_4029:
	push bc			;4029
	ld b,(hl)			;402a   ; lo que le toca a este registro
	call 00047h		;402b   ; BIOS WRTVDP - Writes data in the VDP-register
	pop bc			;402e
	inc c			;402f   ; el registro siguiente
	inc hl			;4030   ; y su valor
	djnz L_4029		;4031
	jr $+10		;4033   ; salta por encima de la tabla

; ----------------------------------------------------------------------
; DATOS registros_vdp: SCREEN 2 con sprites de 16 x 16: dibujos en 0000,
;   colores en 2000, nombres en 3800, atributos en 3B00, dibujos de sprites en
;   1800, borde negro. El registro 1 va con la pantalla apagada
;   0x4035..0x403d  (8 bytes)
DATA_registros_vdp:
	defb 002h,082h,00eh,0ffh,003h,076h,003h,001h	; 4035  .....v..

; ======================================================================
; CODIGO 0x403d..0x4503  (1222 bytes)
; ======================================================================


L_403D:
	xor a			;403d   ; toda la VRAM a cero
	ld hl,00000h		;403e
	ld bc,04000h		;4041   ; los 16 KB
	call 00056h		;4044   ; BIOS FILVRM - Fills VRAM with value
	jr pon_variables		;4047   ; a poner a cero las variables
nombres_seguidos:		; La tabla de nombres con las 768 losetas en orden, tres veces de 0 a 255: desde aqui la pantalla se pinta como si fuera un dibujo
	ld hl,03800h		;4049   ; la tabla de nombres
	ld c,003h		;404c   ; los tres tercios de la pantalla
L_404E:
	xor a			;404e
	ld b,a			;404f
L_4050:
	call escribe_vram		;4050   ; esta casilla ensenia siempre la loseta de su mismo numero
	inc a			;4053
	inc hl			;4054   ; la casilla siguiente
	djnz L_4050		;4055
	dec c			;4057   ; otro tercio
	jr nz,L_404E		;4058
	ret			;405a
pon_variables:		; Variables a cero y valores de partida
	ld bc,00009h		;405b   ; 8 veces 256: de E600 a EDFF (con C = 9, la primera vuelta gasta B = 0)
	ld hl,0e600h		;405e   ; desde la lista de agujeros
	xor a			;4061
L_4062:
	ld (hl),a			;4062
	inc hl			;4063
	djnz L_4062		;4064
	dec c			;4066
	jr nz,L_4062		;4067
	ld a,0c8h		;4069   ; el tono de cada efecto de sonido, en su principio
	ld (0e879h),a		;406b   ; el tono de la muerte
	ld a,032h		;406e   ; el tono con el que empieza cada efecto: 32 el lingote
	ld (0e87ah),a		;4070   ; el tono del lingote
	ld a,03ch		;4073   ; 3C, el pico y la caida
	ld (0e87bh),a		;4075   ; el tono del pico
	ld (0e87dh),a		;4078   ; el tono de la caida
	ld a,0ffh		;407b   ; FF, el nivel acabado y el guardia atrapado
	ld (0e87ch),a		;407d   ; el tono de nivel acabado
	ld (0e87eh),a		;4080   ; el tono del guardia atrapado
	xor a			;4083   ; con sonido
	ld (0e86fh),a		;4084   ; FF: sin sonido, a cero
	ld a,005h		;4087   ; ladrillos de color azul claro, el 5
	ld (0e947h),a		;4089   ; el color de los ladrillos
	ld a,004h		;408c   ; velocidad normal: una vuelta del juego cada cinco cuadros
	ld (0e861h),a		;408e   ; los cuadros que dura una vuelta, menos uno
	ld (0e9f8h),a		;4091   ; la velocidad elegida en el menu
	ld a,050h		;4094   ; el mismo color, en la mitad alta: como lo quiere el VDP
	ld (0e948h),a		;4096   ; el mismo color, en la mitad alta
	ld a,0c3h		;4099   ; el codigo de "jp"
	ld (0fd9ah),a		;409b   ; H.KEYI: la primera cosa que hace la BIOS en cada interrupcion
	ld hl,interrupcion		;409e   ; la rutina de cada cuadro
	ld (0fd9bh),hl		;40a1
	call sin_interrupcion		;40a4   ; pantalla sin interrupciones mientras se carga
	call esconde_sprites		;40a7   ; sin sprites
	ld b,014h		;40aa   ; veinte dibujos
	ld hl,01800h		;40ac   ; la tabla de dibujos de sprites
	ld de,07263h		;40af   ; los dibujos de los moviles
	call carga_sprites		;40b2
portada:		; A donde se vuelve tras la demostracion, el GAME OVER o una clave a medias
	ld hl,demostracion		;40b5   ; si nadie toca nada, a la demostracion
	jp ensenia_portada		;40b8

; ----------------------------------------------------------------------
; ===== LA DEMOSTRACION ===== Juega sola el nivel 61, que en la partida no sale: la lista de mandos de 0x56AC va por la del mando de juego
; ----------------------------------------------------------------------
demostracion:
	ld a,03dh		;40bb   ; el nivel 61, el ultimo de la ROM
	ld (0e866h),a		;40bd   ; el nivel
	ld hl,portada		;40c0   ; al acabar, otra vez la portada
	ld (0e93dh),hl		;40c3   ; a donde ir al acabar la demostracion
	ld hl,056ach		;40c6   ; la lista de mandos grabada
	ld (0e93fh),hl		;40c9   ; por donde va la lista de mandos
	ld a,001h		;40cc   ; un valor cualquiera: lo cambia el primer mando de la lista
	ld (0e8a1h),a		;40ce   ; los contactos del mando (0, apretado)
	ld a,004h		;40d1   ; cuatro vueltas quieto y empieza a leerla
	ld (0e9f5h),a		;40d3   ; las vueltas que le quedan al mando de la demostracion
	jp demo_monta		;40d6   ; monta el nivel
demo_pasa_nivel:		; La demostracion llega arriba: suma los puntos del nivel, espera y se va
	ld hl,0e8a3h		;40d9   ; suena el efecto de nivel acabado
	set 3,(hl)		;40dc
	ld bc,00000h		;40de
L_40E1:
	ld de,00001h		;40e1   ; de uno en uno, para que se vea correr el marcador
	call suma_puntos		;40e4   ; el marcador, con sus cifras
	inc bc			;40e7
	ld a,008h		;40e8
	cp b			;40ea
	jr nz,L_40E1		;40eb
	ld a,098h		;40ed   ; hasta 0x0898 veces: 2.200 puntos
	cp c			;40ef
	jr nz,L_40E1		;40f0
	ld b,03ch		;40f2   ; sesenta cuadros mas
L_40F4:
	ld a,(0e8a3h)		;40f4   ; espera a que se calle el efecto
	and a			;40f7
	jr nz,L_40F4		;40f8
	halt			;40fa   ; un cuadro mas
	djnz L_40F4		;40fb
	call sin_interrupcion		;40fd   ; que la interrupcion no toque el VDP mientras tanto
	call cierra_espiral		;4100   ; la pantalla se cierra en espiral
	ld hl,(0e93dh)		;4103   ; a la portada
	jp (hl)			;4106

; ----------------------------------------------------------------------
; ===== LA PARTIDA =====
; ----------------------------------------------------------------------
partida:		; Una partida nueva: clave, cinco vidas y cero puntos
	xor a			;4107
	ld (0e8a3h),a		;4108   ; calla
	halt			;410b
	call pide_clave		;410c   ; la clave decide el nivel
	ld hl,00000h		;410f   ; el marcador a cero
	ld (0e862h),hl		;4112   ; los puntos, de 0 a 9.999
	ld (0e864h),hl		;4115   ; las decenas de millar de los puntos
	ld d,h			;4118   ; suma cero: solo para pintar las cifras
	ld e,l			;4119
	call suma_puntos		;411a   ; pinta las cifras
	xor a			;411d
	ld (0e8a3h),a		;411e   ; los efectos de sonido pedidos, a cero
	ld hl,00005h		;4121   ; cinco vidas
	ld (0e868h),hl		;4124   ; las vidas
	ld bc,08201h		;4127   ; pantalla apagada
	call 00047h		;412a   ; BIOS WRTVDP - Writes data in the VDP-register
	call borra_zona_nivel		;412d   ; las 640 casillas de la zona del nivel, a la loseta 0
empieza_nivel:		; Aqui se vuelve con cada nivel nuevo y con cada vida
	ld b,07fh		;4130   ; los agujeros abiertos, olvidados
	ld hl,0e600h		;4132   ; la lista de agujeros abiertos
	xor a			;4135
L_4136:
	ld (hl),a			;4136
	inc hl			;4137
	djnz L_4136		;4138
	call pinta_puntos		;413a   ; puntos
	call rotulos		;413d   ; rotulos SCORE, MEN y LEVEL
	call vidas_y_nivel		;4140   ; vidas y nivel
	call monta_nivel		;4143   ; el nivel, montado y dibujado con la pantalla sin nombres
	ld hl,con_mandos		;4146   ; despues de mover o de sostenerse, se sigue por 41A5
	ld (0e94ch),hl		;4149   ; a donde seguir si no se cae
	ld hl,mueve_lo_demas		;414c   ; despues de caer, por 41AB: sin mandos
	ld (0e94eh),hl		;414f   ; a donde seguir si se cae
	call abre_espiral		;4152   ; la pantalla se abre en espiral
	halt			;4155
	call sprites		;4156   ; los sprites
	call con_interrupcion		;4159   ; que entren interrupciones
	halt			;415c
L_415D:
	ld hl,0e9eeh		;415d   ; bit 7, en partida; bit 6, cambiando el color
	set 7,(hl)		;4160   ; en partida
	ld hl,0e8a4h		;4162   ; los avisos entre el juego y la interrupcion
	set 1,(hl)		;4165   ; el corredor parpadea hasta que se toque algo
espera_mando:
	ld a,007h		;4167   ; la fila 7 del teclado
	call 00141h		;4169   ; BIOS SNSMAT - Returns the value of the specified line from the keyboard matrix
	cp 0fbh		;416c   ; solo ESC apretada
	jp z,empieza_ya		;416e
	ld a,0fbh		;4171   ; FB es lo que da el teclado quieto
	ld (0e910h),a		;4173   ; las teclas (0, apretada)
	call lee_mandos		;4176   ; mando y teclas
	ld a,(0e910h)		;4179   ; las teclas (0, apretada)
	cp 0fbh		;417c   ; nada apretado: sigue esperando
	jr z,espera_mando		;417e
empieza_ya:
	ld a,(0e9f8h)		;4180   ; la velocidad que se eligio en el menu
	ld (0e861h),a		;4183   ; los cuadros que dura una vuelta, menos uno
	call con_interrupcion		;4186   ; que entren interrupciones
	halt			;4189

; ----------------------------------------------------------------------
; Una vuelta del juego. Cada vuelta mueve dos puntos al corredor y a la mitad de los guardias, y dura los cuadros de E861 mas uno
; ----------------------------------------------------------------------
vuelta_juego:
	ld hl,0e8a4h		;418a   ; los avisos entre el juego y la interrupcion
	res 1,(hl)		;418d   ; el corredor deja de parpadear
	ld a,007h		;418f
	call 00141h		;4191   ; BIOS SNSMAT - Returns the value of the specified line from the keyboard matrix
	cp 0fbh		;4194
	jp z,menu		;4196   ; ESC: el menu
sigue_juego:
	ld a,(0e8aah)		;4199   ; a medio cavar?
	and a			;419c
	jr nz,con_mandos		;419d   ; no puede caerse: sigue cavando
	call casilla_corredor		;419f   ; en que casilla esta y en que punto de ella
	jp gravedad		;41a2   ; se cae? Vuelve por E94C o por E94E
con_mandos:
	call lee_mandos		;41a5   ; lee los mandos
	call mueve_corredor		;41a8   ; y mueve al corredor
mueve_lo_demas:
	call casilla_guardias		;41ab   ; la casilla de cada guardia
	call mueve_guardias		;41ae   ; los guardias
	call cierra_agujeros		;41b1   ; los agujeros que se cierran
	ld hl,(0e941h)		;41b4   ; los lingotes que quedan
	ld de,00000h		;41b7
	and a			;41ba
	sbc hl,de		;41bb
	call z,salen_escaleras		;41bd   ; ninguno: salen las escaleras escondidas y la cuenta pasa a FFFF
	ld de,0ffffh		;41c0   ; ya han salido las escaleras?
	and a			;41c3
	sbc hl,de		;41c4   ; HL menos FFFF
	jp nz,espera_vuelta		;41c6   ; no: el nivel sigue
	ld a,(0e802h)		;41c9   ; fila 0
	and a			;41cc
	jp nz,espera_vuelta		;41cd
	ld a,(0e804h)		;41d0   ; y en la mitad de arriba de la casilla
	cp 006h		;41d3
	jp nc,espera_vuelta		;41d5
	ld a,(0e866h)		;41d8   ; nivel hecho: el siguiente
	inc a			;41db
	cp 03eh		;41dc   ; tope, el 61
	jr c,una_vida_mas		;41de
	ld a,03dh		;41e0
una_vida_mas:
	ld (0e866h),a		;41e2   ; el nivel
	ld a,(0e868h)		;41e5   ; una vida de regalo
	inc a			;41e8   ; tope, 99 (de 97 pasa a 99)
	cp 062h		;41e9
	jr c,premio_nivel		;41eb
	ld a,063h		;41ed
premio_nivel:
	ld (0e868h),a		;41ef   ; las vidas
	ld hl,0e8a3h		;41f2   ; suena el efecto de nivel acabado
	set 3,(hl)		;41f5
	ld bc,00000h		;41f7
premio_nivel_suma:
	ld de,00001h		;41fa   ; de uno en uno
	call suma_puntos		;41fd
	ld hl,0e8a4h		;4200   ; los avisos entre el juego y la interrupcion
	set 0,(hl)		;4203
	inc bc			;4205   ; una mas
	ld a,008h		;4206   ; hasta 0x0898 veces: 2.200 puntos
	cp b			;4208
	jr nz,premio_nivel_suma		;4209
	ld a,098h		;420b
	cp c			;420d
	jr nz,premio_nivel_suma		;420e
	xor a			;4210
	ld (0e8a3h),a		;4211   ; calla
	halt			;4214   ; al siguiente cuadro
	call sin_interrupcion		;4215   ; que la interrupcion no toque el VDP mientras tanto
	call ensenia_clave		;4218   ; la clave del nivel que viene; si era el ultimo, de ahi no se vuelve
	call con_interrupcion		;421b   ; que entren interrupciones
espera_boton:
	call lee_mandos_clave		;421e
	ld a,(0e9f7h)		;4221   ; espacio, X, Z o DEL. El mando de juego no vale
	and 0f0h		;4224   ; los cuatro bits altos
	cp 0f0h		;4226
	jr z,espera_boton		;4228
	call cierra_espiral		;422a   ; la pantalla se cierra en espiral
	jp empieza_nivel		;422d

; ----------------------------------------------------------------------
; ===== LA CLAVE Y EL FINAL =====
; ----------------------------------------------------------------------
ensenia_clave:		; Escribe PASSWORD y la clave del nivel siguiente. Tras el nivel 60 no vuelve
	ld de,00212h		;4230   ; columna 2, fila 18
	ld hl,05956h		;4233   ; "PASSWORD"
	call texto		;4236
	ld a,(0e866h)		;4239   ; el nivel que viene
	dec a			;423c   ; la tabla empieza en el nivel 2
	dec a			;423d
	ld h,000h		;423e
	ld l,a			;4240
	add hl,hl			;4241   ; por nueve: ocho letras y el FF del final
	add hl,hl			;4242
	add hl,hl			;4243
	ld d,000h		;4244
	ld e,a			;4246
	add hl,de			;4247
	ld de,05ab8h		;4248   ; la lista de claves
	add hl,de			;424b
	ld de,00c12h		;424c   ; columna 12, fila 18
	call texto		;424f
	ld a,(0e866h)		;4252   ; el 61 es el que no existe para la partida: se ha acabado el juego
	cp 03dh		;4255
	ret c			;4257
final:		; Ya no quedan niveles
	call lee_mandos_clave		;4258   ; espera una tecla con la ultima clave en pantalla
	ld a,(0e9f7h)		;425b   ; los mandos (0, apretado)
	and 0f0h		;425e
	cp 0f0h		;4260
	jr z,final		;4262
	xor a			;4264
	ld (0e8a3h),a		;4265   ; los efectos de sonido pedidos, a cero
	ld hl,0e8a4h		;4268   ; sin marcador ni sprites
	set 2,(hl)		;426b
	set 7,(hl)		;426d
	call espera_cuadro		;426f
	ld b,003h		;4272   ; limpia tres filas
	ld e,010h		;4274   ; desde la 16
final_borra_fila:
	ld d,01fh		;4276   ; la columna 0 no la toca
final_borra:
	xor a			;4278   ; loseta vacia
	push de			;4279
	push bc			;427a
	call loseta		;427b   ; pinta el hueco
	pop bc			;427e
	pop de			;427f
	dec d			;4280   ; columna 1 incluida
	jr nz,final_borra		;4281
	inc e			;4283   ; la fila siguiente
	dec b			;4284
	jr nz,final_borra_fila		;4285
	call suelta_espacio		;4287   ; que suelten el espacio
	ld de,00810h		;428a   ; columna 8, fila 16
	ld hl,05971h		;428d   ; "CONGRATULATION"
	call texto		;4290
	ld de,00211h		;4293   ; columna 2, fila 17
	ld hl,05989h		;4296   ; "YOUR NAME": se salta el INPUT que hay delante
	call texto		;4299
	ld de,00c12h		;429c   ; columna 12, fila 18
	ld hl,0595fh		;429f   ; ocho huecos subrayados
	call texto		;42a2
	call borra_nombre		;42a5   ; el nombre, vacio
	ld a,040h		;42a8   ; la primera letra, el hueco
	ld (0e9f1h),a		;42aa   ; la letra del cursor
	ld a,011h		;42ad   ; el cursor, en la fila 17
	ld (0e945h),a		;42af   ; la fila del cursor
	ld a,00ch		;42b2   ; y en la columna 12
	ld (0e944h),a		;42b4   ; la columna del cursor
	ld a,00fh		;42b7   ; quince cuadros para el primer parpadeo
	ld (0e9ebh),a		;42b9   ; los cuadros que faltan para el parpadeo
	ld hl,0e9e0h		;42bc   ; la primera letra
	ld (0e9ech),hl		;42bf   ; que letra es la del cursor
final_nombre:		; El nombre se escribe igual que una clave
	call con_interrupcion		;42c2   ; ya puede entrar la interrupcion
	halt			;42c5   ; una vuelta por cuadro
	call lee_mandos_clave		;42c6   ; mandos
	call letra_teclado		;42c9   ; letras del teclado
	call mueve_letra		;42cc   ; cursores
	call parpadea_letra		;42cf   ; el parpadeo
	ld a,(0e9f7h)		;42d2   ; los mandos (0, apretado)
	and 0b0h		;42d5   ; espacio, X o Z: se acabo
	cp 0b0h		;42d7
	jr z,final_nombre		;42d9
	ld a,(0e9f1h)		;42db   ; la ultima letra, fija
	call letra_fija		;42de
final_parado:		; Aqui se queda el ordenador: un salto a si mismo. El nombre no se guarda ni se usa para nada
	jp final_parado		;42e1   ; para siempre: hay que apagar o RESET

; ----------------------------------------------------------------------
; ===== GAME OVER =====
; ----------------------------------------------------------------------
game_over:		; Sin vidas: el rotulo que da vueltas
	call sin_interrupcion		;42e4   ; que la interrupcion no toque el VDP mientras tanto
	call vidas_y_nivel		;42e7   ; el cero de las vidas
	call con_interrupcion		;42ea   ; ya puede entrar la interrupcion
	ld hl,0e8a4h		;42ed   ; los avisos entre el juego y la interrupcion
	set 7,(hl)		;42f0
	ld a,001h		;42f2   ; la interrupcion pinta el rotulo
	ld (0e8a8h),a		;42f4   ; el rotulo de GAME OVER esta puesto
	ld hl,05497h		;42f7   ; su primer paso
	ld (0e8e4h),hl		;42fa   ; el paso del rotulo
	ld a,009h		;42fd   ; nueve vueltas
	ld (0e8e6h),a		;42ff   ; las vueltas que le quedan al rotulo
game_over_espera:
	ld a,(0e8a8h)		;4302   ; lo quita la interrupcion al acabar
	and a			;4305   ; hay rotulo?
	jr nz,game_over_espera		;4306
	ld b,004h		;4308   ; y luego espera
	ld hl,00000h		;430a
game_over_mira:
	push bc			;430d
	push hl			;430e
	call algo_apretado		;430f
	pop hl			;4312
	pop bc			;4313
	ld a,03fh		;4314   ; el mando
	cp d			;4316   ; algo en el mando
	jr nz,game_over_fin		;4317
	ld a,0ffh		;4319   ; o cualquier tecla
	cp e			;431b
	jr nz,game_over_fin		;431c
game_over_pierde_tiempo:
	add iy,iy		;431e   ; instrucciones que no sirven mas que para gastar tiempo
	add iy,iy		;4320   ; en IY no hay nada que importe
	add iy,iy		;4322
	add iy,iy		;4324
	dec hl			;4326   ; 256 vueltas de esto
	ld a,l			;4327
	and a			;4328
	jr nz,game_over_pierde_tiempo		;4329
	ld a,h			;432b
	and a			;432c   ; y mil veintiseis de lo otro
	jr nz,game_over_mira		;432d
	djnz game_over_mira		;432f   ; cuatro veces mas
game_over_fin:
	call con_interrupcion		;4331   ; ya puede entrar la interrupcion
	call suelta_teclas		;4334   ; que suelten las teclas
	jp portada		;4337

; ----------------------------------------------------------------------
; ===== LO QUE MATA =====
; ----------------------------------------------------------------------
espera_vuelta:		; El nivel no ha acabado: espera al cuadro en que toca la vuelta siguiente
	ld hl,0e8a4h		;433a   ; los avisos entre el juego y la interrupcion
	set 0,(hl)		;433d   ; pide que los sprites se pongan al dia
espera_vuelta_ya:
	ld a,(0e8a4h)		;433f   ; los avisos entre el juego y la interrupcion
	bit 0,a		;4342   ; la interrupcion lo borra cada E861 + 1 cuadros
	jr nz,espera_vuelta_ya		;4344
	jr mira_muerte		;4346
otra_vuelta:
	jp vuelta_juego		;4348
mira_muerte:
	ld a,(0e8a9h)		;434b   ; se ha cerrado un agujero con el corredor dentro?
	and a			;434e
	jp nz,muere		;434f
	ld hl,0e802h		;4352   ; su fila
	ld e,(hl)			;4355
	inc hl			;4356
	ld d,(hl)			;4357
	call casilla		;4358   ; en que casilla esta
	ld a,(hl)			;435b
	cp 002h		;435c   ; un ladrillo cerrado: aplastado
	jr z,muere		;435e
	ld a,(0e800h)		;4360   ; la Y del corredor
	ld e,a			;4363
	ld a,(0e801h)		;4364   ; y la X
	ld d,a			;4367
	ld a,(0e873h)		;4368   ; dos por cada guardia
	srl a		;436b   ; cuantos hay
	ld b,a			;436d
	ld hl,0e810h		;436e   ; las Y y X de los guardias
mira_muerte_guardia:
	ld c,(hl)			;4371
	ld a,e			;4372   ; la Y del corredor
	and a			;4373
	sbc a,c			;4374   ; menos la del guardia
	cp 008h		;4375   ; a menos de ocho puntos de alto?
	jr c,mira_muerte_x		;4377
	ld a,c			;4379
	sbc a,e			;437a   ; o al reves
	cp 008h		;437b
	jr c,mira_muerte_x		;437d
mira_muerte_otro:
	inc hl			;437f
	inc hl			;4380
	djnz mira_muerte_guardia		;4381   ; el siguiente guardia
	jp otra_vuelta		;4383
mira_muerte_x:
	inc hl			;4386
	ld c,(hl)			;4387
	ld a,d			;4388   ; la X del corredor
	and a			;4389
	sbc a,c			;438a   ; menos la del guardia
	cp 005h		;438b   ; y a menos de cinco de ancho?
	jr c,muere		;438d
	ld a,c			;438f
	sbc a,d			;4390   ; o al reves
	cp 005h		;4391
	jr c,muere		;4393
mira_muerte_no:
	dec hl			;4395
	jp mira_muerte_otro		;4396
muere:		; El corredor muere, salvo que el guardia que lo toca este todavia apareciendo
	push hl			;4399
	push bc			;439a
	ld a,(0e873h)		;439b   ; dos por cada guardia
	srl a		;439e   ; el numero de ese guardia, contando al reves
	and a			;43a0
	sbc a,b			;43a1
	ld hl,0e720h		;43a2   ; lo que le falta a cada uno para acabar de aparecer
	ld c,a			;43a5
	ld b,000h		;43a6
	add hl,bc			;43a8
	ld a,(hl)			;43a9
	pop bc			;43aa
	pop hl			;43ab
	and a			;43ac   ; esta apareciendo: no hace nada
	jr nz,mira_muerte_no		;43ad
	xor a			;43af
	ld (0e8a9h),a		;43b0   ; un agujero se ha cerrado con el corredor dentro, a cero
	ld hl,0e8a3h		;43b3   ; los efectos de sonido pedidos
	set 0,(hl)		;43b6   ; suena la muerte
	ld a,(0e861h)		;43b8   ; los cuadros que dura una vuelta, menos uno
	ld b,a			;43bb
	ld a,03ch		;43bc   ; sesenta: por si acaso, nadie se mueve mientras suena
	ld (0e861h),a		;43be   ; los cuadros que dura una vuelta, menos uno
	ld hl,0e8a4h		;43c1   ; los avisos entre el juego y la interrupcion
	set 0,(hl)		;43c4
	bit 0,(hl)		;43c6
	ld a,b			;43c8
	ld (0e861h),a		;43c9   ; los cuadros que dura una vuelta, menos uno
muere_suena:
	ld a,(0e8a3h)		;43cc   ; espera a que acabe el efecto
	and a			;43cf
	jr nz,muere_suena		;43d0
	ld hl,0e868h		;43d2   ; una vida menos
	dec (hl)			;43d5   ; una vida menos
	jp z,game_over		;43d6   ; era la ultima
	call sin_interrupcion		;43d9   ; que la interrupcion no toque el VDP mientras tanto
	ld a,0d0h		;43dc   ; los sprites, fuera
	ld hl,03b00h		;43de
	call escribe_vram		;43e1
	call cierra_espiral		;43e4   ; la pantalla se cierra en espiral
	jp empieza_nivel		;43e7   ; el mismo nivel desde el principio

; ----------------------------------------------------------------------
; ===== LA INTERRUPCION ===== H.KEYI: no vuelve a la BIOS, saca los registros que ella guardo y acaba con ei / ret
; ----------------------------------------------------------------------
interrupcion:
	pop af			;43ea   ; la vuelta a la BIOS, a la basura
	call 0013eh		;43eb   ; BIOS RDVDP - Reads VDP status register | apaga el aviso del VDP
	call sin_interrupcion		;43ee   ; y que no entre otra
	ld hl,0e9f9h		;43f1   ; bit 7: hay una interrupcion en marcha
	bit 7,(hl)		;43f4   ; ya habia una en marcha?
	jp nz,interrupcion_fin		;43f6
	set 7,(hl)		;43f9
	ld a,(0e8a4h)		;43fb   ; los avisos entre el juego y la interrupcion
	bit 7,a		;43fe   ; bit 7: sin sprites
	jr nz,interrupcion_marcador		;4400
	call sprites		;4402   ; los sprites
interrupcion_marcador:
	ld a,(0e8a4h)		;4405   ; los avisos entre el juego y la interrupcion
	bit 2,a		;4408   ; bit 2: sin marcador
	jr nz,interrupcion_sonido		;440a
	call pinta_puntos		;440c   ; los puntos
interrupcion_sonido:
	call sonido		;440f   ; el efecto que toque
	call cuenta_de_tres		;4412   ; uno de cada tres cuadros cuenta para casi todos los efectos
	ld a,(0e8a8h)		;4415   ; el rotulo de GAME OVER esta puesto
	rrc a		;4418   ; hay rotulo de GAME OVER?
	jr nc,interrupcion_cuentas		;441a
	call rotulo_paso		;441c   ; un paso mas
	ld hl,03b00h		;441f   ; y los sprites, fuera
	ld a,0d0h		;4422
	call escribe_vram		;4424
interrupcion_cuentas:
	ld a,(0e860h)		;4427   ; cuenta de cuadros
	inc a			;442a
	ld (0e860h),a		;442b   ; la cuenta de cuadros
	ld a,(0e875h)		;442e   ; y otra de seis en seis, para el rotulo
	inc a			;4431
	cp 006h		;4432
	jr c,interrupcion_seis		;4434
	xor a			;4436
interrupcion_seis:
	ld (0e875h),a		;4437   ; la cuenta de seis cuadros, a cero
interrupcion_fin:
	ld hl,0e9f9h		;443a   ; bit 7: hay una interrupcion en marcha
	res 7,(hl)		;443d
	call con_interrupcion		;443f   ; ya puede entrar la interrupcion
	pop ix		;4442   ; los registros que guardo la BIOS, en su orden
	pop iy		;4444
	pop af			;4446
	pop bc			;4447
	pop de			;4448
	pop hl			;4449
	ex af,af'			;444a   ; y los del otro juego
	exx			;444b
	pop af			;444c
	pop bc			;444d
	pop de			;444e
	pop hl			;444f
	ei			;4450
	ret			;4451

; ----------------------------------------------------------------------
; ===== SPRITES ===== La posicion que se ve solo cambia una vez por vuelta de juego; el orden de los seis sprites gira en cada cuadro para que, si hay cinco en linea, no falte siempre el mismo
; ----------------------------------------------------------------------
sprites:
	ld a,(0e87fh)		;4452   ; los cuadros desde la ultima vuelta
	inc a			;4455
	ld (0e87fh),a		;4456   ; los cuadros desde la ultima vuelta
	ld a,(0e8a4h)		;4459   ; el juego ha acabado su vuelta?
	bit 0,a		;445c
	jp z,sprites_vram		;445e
	ld a,(0e87fh)		;4461   ; los cuadros desde la ultima vuelta
	ld b,a			;4464
	ld a,(0e861h)		;4465   ; los cuadros que dura una vuelta
	cp b			;4468
	jr nc,sprites_vram		;4469   ; todavia no
	xor a			;446b   ; otra cuenta
	ld (0e87fh),a		;446c   ; los cuadros desde la ultima vuelta, a cero
	ld a,(0e801h)		;446f   ; la X del corredor
	sub 003h		;4472   ; el dibujo mide ocho de ancho: tres menos para centrarlo
	ld (0e80dh),a		;4474   ; la X del primer sprite
	ld a,(0e800h)		;4477   ; la Y
	sub 006h		;447a   ; seis menos: mide diez de alto
	ld (0e80ch),a		;447c   ; la Y del primer sprite
	ld a,(0e806h)		;447f   ; el dibujo
	ld (0e80eh),a		;4482   ; el dibujo del primer sprite
	ld b,005h		;4485   ; cinco guardias
	push bc			;4487
	ld hl,0e810h		;4488   ; donde estan
	ld de,0e84ch		;448b   ; donde se ven
sprites_guardia:
	ld a,(hl)			;448e
	sub 006h		;448f
	ld (de),a			;4491
	inc hl			;4492
	inc de			;4493
	ld a,(hl)			;4494
	sub 003h		;4495
	ld (de),a			;4497
	inc hl			;4498
	inc de			;4499
	djnz sprites_guardia		;449a
	pop bc			;449c
	ld hl,0e82eh		;449d   ; sus dibujos
	ld de,0e856h		;44a0   ; los dibujos que se ven de los guardias
sprites_dibujo:
	ld a,(hl)			;44a3
	ld (de),a			;44a4
	inc hl			;44a5
	inc de			;44a6
	djnz sprites_dibujo		;44a7
	ld hl,0e8a4h		;44a9   ; los avisos entre el juego y la interrupcion
	res 0,(hl)		;44ac   ; avisa al juego: ya puede hacer otra vuelta
sprites_vram:
	ld hl,03b00h		;44ae   ; la tabla de atributos
	call 00053h		;44b1   ; BIOS SETWRT - Enables VDP to write
	ld a,(00007h)		;44b4   ; el puerto del VDP, de la BIOS
	ld c,a			;44b7   ; el puerto, en C
	ld a,(0e8a4h)		;44b8   ; los avisos entre el juego y la interrupcion
	bit 1,a		;44bb   ; parpadea?
	jr z,sprites_blanco		;44bd
	ld a,(0e860h)		;44bf   ; la cuenta de cuadros
	bit 3,a		;44c2   ; ocho cuadros si y ocho no
	jr nz,sprites_blanco		;44c4
	xor a			;44c6   ; transparente
	ld (0e80fh),a		;44c7   ; el color del corredor, a cero
	jr sprites_orden		;44ca
sprites_blanco:
	ld a,00fh		;44cc   ; blanco
	ld (0e80fh),a		;44ce   ; el color del corredor
sprites_orden:
	ld a,(0e8abh)		;44d1   ; en cada cuadro se empieza dos sprites mas adelante
	add a,010h		;44d4
	cp 02fh		;44d6   ; da la vuelta
	jr c,sprites_desde		;44d8
	xor a			;44da
sprites_desde:
	ld (0e8abh),a		;44db   ; en que sprite se empieza, a cero
	ld de,04503h		;44de   ; donde esta cada byte de los atributos
	ld l,a			;44e1
	ld h,000h		;44e2
	add hl,de			;44e4
	ld e,006h		;44e5   ; seis sprites
sprites_uno:
	push de			;44e7
	ld b,004h		;44e8   ; Y, X, dibujo y color
sprites_byte:
	ld e,(hl)			;44ea   ; la direccion del byte
	ld a,e			;44eb
	and a			;44ec
	jr nz,sprites_pon		;44ed   ; fin de la lista: vuelve al principio
	ld hl,04503h		;44ef
	ld e,(hl)			;44f2
sprites_pon:
	inc hl			;44f3
	ld d,(hl)			;44f4   ; la parte alta
	ld a,(de)			;44f5   ; el valor, al VDP
	out (c),a		;44f6
	call pausa_vdp		;44f8   ; una pausa para el VDP
	inc hl			;44fb
	djnz sprites_byte		;44fc
	pop de			;44fe
	dec e			;44ff
	jr nz,sprites_uno		;4500
	ret			;4502

; ----------------------------------------------------------------------
; DATOS lista_atributos: Las direcciones de Y, X, dibujo y color del corredor
;   (E80C) y de los cinco guardias. Un 0 la cierra
;   0x4503..0x4535  (50 bytes)
DATA_lista_atributos:
	defw 0e80ch,0e80dh,0e80eh,0e80fh	; 4503
	defw 0e84ch,0e84dh,0e856h,0e85bh	; 450b
	defw 0e84eh,0e84fh,0e857h,0e85ch	; 4513
	defw 0e850h,0e851h,0e858h,0e85dh	; 451b
	defw 0e852h,0e853h,0e859h,0e85eh	; 4523
	defw 0e854h,0e855h,0e85ah,0e85fh	; 452b
	defb 000h,000h	; 4533

; ======================================================================
; CODIGO 0x4535..0x4b34  (1535 bytes)
; ======================================================================



; ----------------------------------------------------------------------
; ===== EL CORREDOR ===== Cada casilla mide 8 puntos de ancho por 10 de alto; se mueve de dos en dos. E804 = 5 y E805 = 3 es estar en el centro de la casilla
; ----------------------------------------------------------------------
mueve_corredor:
	xor a			;4535   ; nadie debajo, de momento
	ld (0e91bh),a		;4536   ; hay un guardia debajo del corredor, a cero
	ld a,(0e8a0h)		;4539   ; que se cava: 1 a la derecha, 2 a la izquierda
	bit 0,a		;453c   ; cavando a la derecha?
	jr z,mueve_corredor_izq		;453e
	call cava_derecha		;4540   ; un paso mas del agujero, y no se mueve
	ret			;4543
mueve_corredor_izq:
	bit 1,a		;4544   ; o a la izquierda?
	jr z,mueve_corredor_mando		;4546
	call cava_izquierda		;4548
	ret			;454b
mueve_corredor_mando:
	ld a,(0e8a1h)		;454c   ; los contactos del mando (0, apretado)
	cp 03fh		;454f   ; el mando de juego, quieto: mira el teclado
	jr z,mueve_teclado		;4551
	ld a,(0e8a1h)		;4553   ; los contactos del mando (0, apretado)
	bit 0,a		;4556   ; arriba (0 es apretado)
	jr nz,mueve_mando_2		;4558
	call corredor_sube		;455a   ; sube; si puede, anula izquierda y derecha
mueve_mando_2:
	ld a,(0e8a1h)		;455d   ; los contactos del mando (0, apretado)
	bit 2,a		;4560   ; izquierda
	jr nz,mueve_mando_3		;4562
	call corredor_izquierda		;4564
mueve_mando_3:
	ld a,(0e8a1h)		;4567   ; los contactos del mando (0, apretado)
	bit 3,a		;456a   ; derecha
	jr nz,mueve_mando_4		;456c
	call corredor_derecha		;456e
mueve_mando_4:
	ld a,(0e8a1h)		;4571   ; los contactos del mando (0, apretado)
	bit 1,a		;4574   ; abajo
	jr nz,mueve_mando_fin		;4576
	call corredor_baja		;4578
mueve_mando_fin:
	ret			;457b
mueve_teclado:		; Lo mismo con las teclas, que llevan otro orden de bits
	ld a,(0e910h)		;457c   ; las teclas (0, apretada)
	bit 5,a		;457f   ; cursor arriba
	jr nz,mueve_teclado_2		;4581
	call corredor_sube		;4583
mueve_teclado_2:
	ld a,(0e910h)		;4586   ; las teclas (0, apretada)
	bit 7,a		;4589   ; cursor derecha
	jr nz,mueve_teclado_3		;458b
	call corredor_derecha		;458d
mueve_teclado_3:
	ld a,(0e910h)		;4590   ; las teclas (0, apretada)
	bit 4,a		;4593   ; cursor izquierda
	jr nz,mueve_teclado_4		;4595
	call corredor_izquierda		;4597
	ret			;459a
mueve_teclado_4:
	ld a,(0e910h)		;459b   ; las teclas (0, apretada)
	bit 6,a		;459e   ; cursor abajo
	jr nz,mueve_teclado_fin		;45a0
	call corredor_baja		;45a2
mueve_teclado_fin:
	ret			;45a5
corredor_sube:
	ld a,(0e804h)		;45a6   ; su punto de alto dentro de la casilla (5 es el centro)
	cp 005h		;45a9   ; en el centro de la casilla?
	jr nz,corredor_sube_ya		;45ab   ; no: ya esta entre dos, sigue
	ld a,(0e803h)		;45ad   ; la columna del corredor
	ld d,a			;45b0
	ld a,(0e802h)		;45b1   ; la fila del corredor
	dec a			;45b4   ; la fila de encima
	ld e,a			;45b5
	call casilla		;45b6   ; su direccion en el mapa
	ld a,(hl)			;45b9
	cp 002h		;45ba   ; ladrillo, piedra o ladrillo trampa: no pasa
	jr z,corredor_no		;45bc
	cp 003h		;45be   ; piedra?
	jr z,corredor_no		;45c0
	cp 001h		;45c2   ; ladrillo trampa?
	jr z,corredor_no		;45c4
	inc e			;45c6
	xor a			;45c7   ; ni por encima de la fila 0
	cp e			;45c8
	jr z,corredor_no		;45c9
	ld de,00020h		;45cb   ; otra vez su casilla
	add hl,de			;45ce
	ld a,(hl)			;45cf
	cp 007h		;45d0   ; un lingote
	call z,coge_lingote		;45d2
	cp 005h		;45d5   ; solo se sube por una escalera
	jr nz,corredor_no		;45d7
	call centra_x		;45d9   ; centrado en ella
corredor_sube_ya:
	ld a,(0e910h)		;45dc   ; las teclas (0, apretada)
	or 090h		;45df   ; anula derecha e izquierda del teclado
	ld (0e910h),a		;45e1   ; las teclas (0, apretada)
	ld a,(0e8a1h)		;45e4   ; los contactos del mando (0, apretado)
	or 00ch		;45e7   ; y las del mando
	ld (0e8a1h),a		;45e9   ; los contactos del mando (0, apretado)
	ld hl,0e800h		;45ec   ; dos puntos arriba
	dec (hl)			;45ef
	dec (hl)			;45f0
anima_escalera:		; Tres dibujos en rueda: 38, 3C y 40
	ld hl,0e807h		;45f1   ; su dibujo en la escalera
	ld a,004h		;45f4
	add a,(hl)			;45f6
	ld (hl),a			;45f7
	cp 044h		;45f8   ; se acabaron: otra vez el primero
	jr nz,anima_escalera_pon		;45fa
	ld a,038h		;45fc
	ld (0e807h),a		;45fe   ; su dibujo en la escalera
anima_escalera_pon:
	ld a,(0e807h)		;4601   ; su dibujo en la escalera
	ld (0e806h),a		;4604   ; el dibujo del corredor
corredor_no:
	ret			;4607
corredor_baja:
	ld a,(0e804h)		;4608   ; su punto de alto dentro de la casilla (5 es el centro)
	cp 005h		;460b
	jr c,corredor_baja_ya		;460d   ; por encima del centro: sigue bajando
	ld a,(0e803h)		;460f   ; la columna del corredor
	ld d,a			;4612
	ld a,(0e802h)		;4613   ; la fila del corredor
	ld e,a			;4616
	inc e			;4617
	call casilla		;4618   ; su direccion en el mapa
	ld a,(hl)			;461b
	cp 002h		;461c   ; ladrillo o piedra debajo: no. El ladrillo trampa no se mira, porque se cae por el
	jr z,corredor_no		;461e
	cp 003h		;4620   ; piedra?
	jr z,corredor_no		;4622
	dec e			;4624
	ld a,e			;4625
	cp 00fh		;4626   ; ni por debajo de la fila 15
	jr z,corredor_no		;4628
	ld de,00020h		;462a   ; su casilla
	and a			;462d
	sbc hl,de		;462e
	ld a,(hl)			;4630
	cp 004h		;4631   ; esta colgado de una cuerda?
	jr nz,corredor_baja_ya		;4633
	ld a,003h		;4635   ; tres vueltas sin poder agarrarse otra vez: asi se suelta
	ld (0e8a6h),a		;4637   ; las vueltas que faltan para poder agarrarse a una cuerda
corredor_baja_ya:
	call centra_x		;463a
	ld hl,0e800h		;463d   ; dos puntos abajo
	inc (hl)			;4640   ; dos puntos abajo
	inc (hl)			;4641
	jp anima_escalera		;4642
pisa_guardia:		; Apunta en E91B si hay un guardia justo en la casilla de debajo: sobre su cabeza no se cae
	ld a,(0e802h)		;4645   ; la fila del corredor
	ld e,a			;4648
	inc e			;4649
	ld a,(0e803h)		;464a   ; la columna del corredor
	ld d,a			;464d
	ld a,(0e873h)		;464e   ; dos por cada guardia
	srl a		;4651
	ld b,a			;4653
	ld hl,0e81bh		;4654   ; la columna de cada guardia
pisa_guardia_otro:
	ld a,(hl)			;4657
	cp d			;4658   ; esta en su columna?
	jr z,pisa_guardia_fila		;4659
L_465B:
	inc hl			;465b
	inc hl			;465c
	djnz pisa_guardia_otro		;465d
	ret			;465f
pisa_guardia_fila:
	dec hl			;4660
	ld a,(hl)			;4661
	inc hl			;4662
	cp e			;4663   ; y justo debajo?
	jr nz,L_465B		;4664
	ld a,001h		;4666   ; hay uno
	ld (0e91bh),a		;4668   ; hay un guardia debajo del corredor
	ret			;466b
corredor_derecha:
	call pisa_guardia		;466c   ; lleva un guardia debajo?
	ld a,(0e803h)		;466f   ; la columna del corredor
	ld d,a			;4672
	ld a,(0e805h)		;4673   ; su punto de ancho dentro de la casilla (3 es el centro)
	cp 005h		;4676   ; pasado el centro, ya mira la casilla de al lado
	jr c,corredor_derecha_mira		;4678
	inc d			;467a
corredor_derecha_mira:
	ld a,(0e802h)		;467b   ; la fila del corredor
	ld e,a			;467e
	call casilla		;467f   ; su direccion en el mapa
	ld a,(0e805h)		;4682   ; su punto de ancho dentro de la casilla (3 es el centro)
	cp 003h		;4685   ; en el centro?
	jr nz,corredor_derecha_ya		;4687   ; no: sigue, ya estaba comprobado
	ld a,(0e805h)		;4689   ; su punto de ancho dentro de la casilla (3 es el centro)
	cp 006h		;468c
	jr nc,corredor_derecha_lado		;468e
	ld a,(hl)			;4690
	cp 007h		;4691   ; un lingote
	call z,coge_lingote		;4693
corredor_derecha_lado:
	inc hl			;4696   ; la casilla de la derecha
	ld a,(hl)			;4697
	cp 001h		;4698   ; los tres que no se atraviesan
	jr z,corredor_derecha_no		;469a
	cp 002h		;469c
	jr z,corredor_derecha_no		;469e
	cp 003h		;46a0
	jr z,corredor_derecha_no		;46a2
	cp 004h		;46a4   ; una cuerda: va colgado
	jr z,corredor_derecha_cuelga		;46a6
	ld a,001h		;46a8   ; andando
	jr corredor_derecha_borde		;46aa
corredor_derecha_cuelga:
	xor a			;46ac
corredor_derecha_borde:
	ld (0e8a5h),a		;46ad   ; 1, corriendo; 0, colgado, a cero
	ld a,(0e803h)		;46b0   ; la columna del corredor
	cp 01dh		;46b3   ; la columna 29 es la ultima
	jr z,corredor_derecha_no		;46b5
	call centra_y		;46b7   ; pegado al suelo de su casilla
corredor_derecha_ya:
	ld a,(0e910h)		;46ba   ; las teclas (0, apretada)
	or 040h		;46bd   ; anula abajo en el teclado
	ld (0e910h),a		;46bf   ; las teclas (0, apretada)
	ld a,(0e8a1h)		;46c2   ; los contactos del mando (0, apretado)
	or 002h		;46c5   ; y en el mando
	ld (0e8a1h),a		;46c7   ; los contactos del mando (0, apretado)
	xor a			;46ca   ; ya puede agarrarse a una cuerda
	ld (0e8a6h),a		;46cb   ; las vueltas que faltan para poder agarrarse a una cuerda, a cero
	ld hl,0e801h		;46ce   ; dos puntos a la derecha
	inc (hl)			;46d1
	inc (hl)			;46d2
	ld a,(0e8a5h)		;46d3   ; 1, corriendo; 0, colgado
	and a			;46d6
	jr z,corredor_derecha_cuerda		;46d7
	ld hl,0e808h		;46d9   ; corriendo: 08, 0C, 10
	ld a,004h		;46dc
	add a,(hl)			;46de
	ld (hl),a			;46df
	cp 014h		;46e0
	jr nz,corredor_derecha_fin		;46e2
	ld a,008h		;46e4
	ld (hl),a			;46e6
corredor_derecha_fin:
	jr corredor_derecha_dibujo		;46e7
corredor_derecha_cuerda:
	ld hl,0e80ah		;46e9   ; colgado: 20, 24, 28
	ld a,004h		;46ec
	add a,(hl)			;46ee
	ld (hl),a			;46ef
	cp 02ch		;46f0
	jr nz,corredor_derecha_dibujo		;46f2
	ld a,020h		;46f4
	ld (hl),a			;46f6
corredor_derecha_dibujo:
	ld (0e806h),a		;46f7   ; el dibujo del corredor
corredor_derecha_no:
	ret			;46fa
corredor_izquierda:		; Lo mismo, hacia el otro lado
	call pisa_guardia		;46fb   ; lleva un guardia debajo?
	ld a,(0e803h)		;46fe   ; la columna del corredor
	ld d,a			;4701
	ld a,(0e802h)		;4702   ; la fila del corredor
	ld e,a			;4705
	call casilla		;4706   ; su direccion en el mapa
	ld a,(0e805h)		;4709   ; su punto de ancho dentro de la casilla (3 es el centro)
	cp 003h		;470c   ; en el centro?
	jr nz,corredor_izquierda_ya		;470e
	ld a,(hl)			;4710
	cp 007h		;4711   ; un lingote
	call z,coge_lingote		;4713
	dec hl			;4716   ; la casilla de la izquierda
	ld a,(hl)			;4717
	cp 001h		;4718   ; los tres que no se atraviesan
	jr z,corredor_izquierda_no		;471a
	cp 002h		;471c
	jr z,corredor_izquierda_no		;471e
	cp 003h		;4720
	jr z,corredor_izquierda_no		;4722
	cp 004h		;4724   ; una cuerda: va colgado
	jr z,corredor_izquierda_cuelga		;4726
	ld a,001h		;4728
	jr corredor_izquierda_borde		;472a
corredor_izquierda_cuelga:
	xor a			;472c
corredor_izquierda_borde:
	ld (0e8a5h),a		;472d   ; 1, corriendo; 0, colgado, a cero
	ld a,(0e803h)		;4730   ; la columna del corredor
	cp 002h		;4733   ; la columna 2 es la primera
	jr z,corredor_izquierda_no		;4735
	call centra_y		;4737
corredor_izquierda_ya:
	ld a,(0e910h)		;473a   ; las teclas (0, apretada)
	or 040h		;473d
	ld (0e910h),a		;473f   ; las teclas (0, apretada)
	ld a,(0e8a1h)		;4742   ; los contactos del mando (0, apretado)
	or 002h		;4745
	ld (0e8a1h),a		;4747   ; los contactos del mando (0, apretado)
	xor a			;474a
	ld (0e8a6h),a		;474b   ; las vueltas que faltan para poder agarrarse a una cuerda, a cero
	ld hl,0e801h		;474e   ; dos puntos a la izquierda
	dec (hl)			;4751
	dec (hl)			;4752
	ld a,(0e8a5h)		;4753   ; 1, corriendo; 0, colgado
	and a			;4756
	jr z,corredor_izquierda_cuerda		;4757
	ld hl,0e809h		;4759   ; corriendo: 14, 18, 1C
	ld a,004h		;475c
	add a,(hl)			;475e
	ld (hl),a			;475f
	cp 020h		;4760
	jr nz,corredor_izquierda_fin		;4762
	ld a,014h		;4764
	ld (hl),a			;4766
corredor_izquierda_fin:
	jr corredor_izquierda_dibujo		;4767
corredor_izquierda_cuerda:
	ld hl,0e80bh		;4769   ; colgado: 2C, 30, 34
	ld a,004h		;476c
	add a,(hl)			;476e
	ld (hl),a			;476f
	cp 038h		;4770
	jr nz,corredor_izquierda_dibujo		;4772
	ld a,02ch		;4774
	ld (hl),a			;4776
corredor_izquierda_dibujo:
	ld (0e806h),a		;4777   ; el dibujo del corredor
corredor_izquierda_no:
	ret			;477a

; ----------------------------------------------------------------------
; Se cae el corredor? Si algo lo sostiene sale por E94C (mandos); si no, baja dos puntos y sale por E94E, sin leer los mandos: cayendo no se controla
; ----------------------------------------------------------------------
gravedad:
	ld a,(0e91bh)		;477b   ; habia un guardia justo debajo?
	and a			;477e
	jp nz,sostenido		;477f
	ld a,(0e801h)		;4782   ; la X del corredor
	sub 002h		;4785   ; mira tambien por posicion: la X
	ld d,a			;4787
	ld a,(0e800h)		;4788   ; y la Y
	ld e,a			;478b
	ld hl,0e811h		;478c   ; la X de cada guardia
	ld b,005h		;478f   ; cinco, esten o no: los que faltan tienen la Y muy abajo
gravedad_guardia:
	ld c,(hl)			;4791
	ld a,d			;4792
	and a			;4793   ; X del corredor menos la del guardia
	sbc a,c			;4794
	cp 006h		;4795   ; a menos de seis u ocho puntos de ancho
	jr c,gravedad_debajo		;4797
	ld a,c			;4799
	sbc a,d			;479a   ; o al reves
	cp 008h		;479b
	jr c,gravedad_debajo		;479d
gravedad_otro:
	inc hl			;479f
	inc hl			;47a0
	djnz gravedad_guardia		;47a1
	jr gravedad_casilla		;47a3
gravedad_debajo:
	dec hl			;47a5
	ld a,(hl)			;47a6
	and a			;47a7
	sbc a,e			;47a8   ; la Y del guardia menos la del corredor
	cp 00ch		;47a9   ; y con la cabeza a menos de doce puntos: lo sostiene
	jp c,sostenido		;47ab
	inc hl			;47ae
	jr gravedad_otro		;47af
gravedad_casilla:
	ld a,(0e802h)		;47b1   ; la fila del corredor
	ld e,a			;47b4
	ld a,(0e803h)		;47b5   ; la columna del corredor
	ld d,a			;47b8
	ld a,(0e805h)		;47b9   ; su punto de ancho dentro de la casilla (3 es el centro)
	cp 005h		;47bc   ; pasado el centro mira la casilla de al lado
	jr c,gravedad_aqui		;47be
	inc d			;47c0   ; y la de abajo
	inc e			;47c1
	call casilla		;47c2   ; su direccion en el mapa
	ld a,(hl)			;47c5
	dec e			;47c6
	and a			;47c7   ; si no hay suelo ahi, cae por la columna de la izquierda
	jr z,gravedad_columna		;47c8
	cp 001h		;47ca
	jr z,gravedad_columna		;47cc
	cp 004h		;47ce
	jr z,gravedad_columna		;47d0
	cp 007h		;47d2
	jr z,gravedad_columna		;47d4
	cp 0ffh		;47d6
	jr nz,gravedad_aqui		;47d8
gravedad_columna:
	dec d			;47da
gravedad_aqui:
	call casilla		;47db   ; su direccion en el mapa
	ld a,(hl)			;47de   ; la casilla en la que esta
	and a			;47df
	jr z,gravedad_alto		;47e0
	ld b,a			;47e2
	ld a,(0e804h)		;47e3   ; su punto de alto dentro de la casilla (5 es el centro)
	cp 003h		;47e6   ; en la parte de arriba?
	jr nc,gravedad_hueco		;47e8
	ld a,b			;47ea
	cp 007h		;47eb   ; al pasar cayendo tambien coge los lingotes
	call z,coge_lingote		;47ed
gravedad_hueco:
	ld a,b			;47f0
	cp 007h		;47f1
	jr z,gravedad_alto		;47f3
	cp 004h		;47f5
	jr z,gravedad_alto		;47f7
	cp 0ffh		;47f9   ; un agujero cavado
	jr z,gravedad_alto		;47fb
	cp 001h		;47fd   ; un ladrillo trampa: es aire
	jr nz,gravedad_suelo		;47ff
gravedad_alto:
	ld a,(0e804h)		;4801   ; su punto de alto dentro de la casilla (5 es el centro)
	cp 005h		;4804   ; por encima del centro, siempre cae
	jr c,cae		;4806
gravedad_suelo:
	push hl			;4808
	ld de,00020h		;4809   ; la casilla de debajo
	add hl,de			;480c   ; lo que hay debajo
	ld a,(hl)			;480d
	pop hl			;480e
	cp 002h		;480f   ; ladrillo, piedra o escalera: lo sostiene
	jr z,sostenido		;4811
	cp 003h		;4813
	jr z,sostenido		;4815
	cp 005h		;4817
	jr z,sostenido		;4819
	ld a,(hl)			;481b
	cp 005h		;481c   ; una escalera en su casilla: tambien
	jr z,sostenido		;481e
	cp 004h		;4820   ; una cuerda
	jr nz,gravedad_fondo		;4822
	ld b,a			;4824
	ld a,(0e8a6h)		;4825   ; y acaba de soltarse?
	and a			;4828
	jr z,sostenido		;4829
	ld a,b			;482b
gravedad_fondo:
	ld a,(0e802h)		;482c   ; la fila del corredor
	cp 00fh		;482f   ; la fila 15 es el fondo
	jr z,sostenido		;4831
cae:
	ld a,(0e8a7h)		;4833   ; ya venia cayendo?
	and a			;4836
	jr nz,cae_baja		;4837
	ld hl,0e8a3h		;4839   ; los efectos de sonido pedidos
	set 4,(hl)		;483c   ; empieza el silbido
	ld a,001h		;483e
	ld (0e8a7h),a		;4840   ; viene cayendo
cae_baja:
	call centra_x		;4843
	ld hl,0e800h		;4846   ; dos puntos abajo
	inc (hl)			;4849
	inc (hl)			;484a
	ld a,(0e8a6h)		;484b   ; las vueltas que faltan para poder agarrarse a una cuerda
	and a			;484e
	jr z,cae_dibujo		;484f
	dec a			;4851   ; una vuelta menos sin agarrarse
	ld (0e8a6h),a		;4852   ; las vueltas que faltan para poder agarrarse a una cuerda
cae_dibujo:
	ld a,044h		;4855   ; los brazos en alto
	ld (0e806h),a		;4857   ; el dibujo del corredor
	call casilla_corredor		;485a
	ld hl,(0e94eh)		;485d   ; sin mandos
	jp (hl)			;4860
sostenido:
	ld hl,0e8a7h		;4861   ; viene cayendo
	ld a,(hl)			;4864
	and a			;4865
	jr z,sostenido_ya		;4866
	xor a			;4868
	ld (hl),a			;4869
	ld hl,0e8a3h		;486a   ; calla el silbido
	res 4,(hl)		;486d
sostenido_ya:
	ld hl,(0e94ch)		;486f   ; con mandos
	jp (hl)			;4872

; ----------------------------------------------------------------------
; ===== CAVAR ===== Solo en un ladrillo (2) con aire o un agujero encima. Son nueve vueltas: cambia el dibujo en la 1, la 3, la 5 y la 7, y en la 9 queda abierto. E8AA cuenta las vueltas
; ----------------------------------------------------------------------
cava_derecha:
	ld a,(0e8aah)		;4873   ; por donde va el agujero que se cava
	and a			;4876   ; ya estaba cavando
	jr nz,cava_derecha_paso		;4877
	ld a,(0e803h)		;4879   ; la columna del corredor
	ld d,a			;487c   ; la casilla de la derecha
	inc d			;487d
	ld a,(0e802h)		;487e   ; la fila del corredor
	ld e,a			;4881
	call casilla		;4882   ; su direccion en el mapa
	ld a,(hl)			;4885   ; tiene que estar vacia
	and a			;4886
	jr z,cava_derecha_centro		;4887
	cp 0ffh		;4889
	jr nz,cava_derecha_no		;488b
cava_derecha_centro:
	ld a,(0e805h)		;488d   ; su punto de ancho dentro de la casilla (3 es el centro)
	cp 005h		;4890   ; pasado el centro: ademas tiene que estar bien apoyado
	jr c,cava_derecha_ladrillo		;4892
	dec hl			;4894
	ld a,(hl)			;4895
	cp 005h		;4896   ; en una escalera o colgado de una cuerda no hace falta suelo
	jr z,cava_derecha_ladrillo		;4898
	cp 004h		;489a   ; cuerda?
	jr z,cava_derecha_ladrillo		;489c
	inc e			;489e
	call casilla		;489f   ; su direccion en el mapa
	dec hl			;48a2
	ld a,(hl)			;48a3
	cp 002h		;48a4   ; si no, ladrillo o piedra bajo los pies
	jr z,cava_derecha_vuelve		;48a6
	cp 003h		;48a8   ; piedra?
	jr nz,cava_derecha_no		;48aa
cava_derecha_vuelve:
	dec e			;48ac
	dec hl			;48ad
cava_derecha_ladrillo:
	inc e			;48ae   ; la de debajo, a la derecha. No mira si esta en la fila 15: ahi leeria la lista de agujeros de E600 como si fuera el mapa
	call casilla		;48af   ; su direccion en el mapa
	ld a,(hl)			;48b2
	cp 002h		;48b3   ; solo se cava en ladrillo: ni piedra ni trampa
	jr nz,cava_derecha_no		;48b5
	dec d			;48b7
	dec e			;48b8
	ld a,d			;48b9
	ld (0e803h),a		;48ba   ; la columna del corredor
	ld a,e			;48bd
	ld (0e802h),a		;48be   ; la fila del corredor
	call centra_x		;48c1   ; centrado en la columna
cava_derecha_paso:
	call guardia_a_la_derecha		;48c4   ; hay un guardia en ese sitio?
	ld a,(0e943h)		;48c7   ; un guardia estorba para cavar
	and a			;48ca
	jp nz,deja_de_cavar		;48cb   ; si: se tapa otra vez
	call centra_y		;48ce
	ld a,(0e803h)		;48d1   ; la columna del corredor
	ld d,a			;48d4
	ld a,(0e802h)		;48d5   ; la fila del corredor
	ld e,a			;48d8
	ld hl,0e8aah		;48d9   ; una vuelta mas
	inc (hl)			;48dc
	ld a,04ch		;48dd   ; el dibujo de cavar a la derecha
	ld (0e806h),a		;48df   ; el dibujo del corredor
	ld a,(hl)			;48e2
	cp 001h		;48e3
	jr z,cava_derecha_1		;48e5
	cp 003h		;48e7
	jr z,cava_derecha_3		;48e9
	cp 005h		;48eb
	jr z,cava_derecha_5		;48ed
	cp 007h		;48ef
	jr z,cava_derecha_7		;48f1
	cp 009h		;48f3
	jr z,cava_derecha_9		;48f5
	jr cava_derecha_fin		;48f7
cava_derecha_no:
	ld a,(0e8a0h)		;48f9   ; que se cava: 1 a la derecha, 2 a la izquierda
	res 0,a		;48fc   ; orden olvidada
	ld (0e8a0h),a		;48fe   ; que se cava: 1 a la derecha, 2 a la izquierda
cava_derecha_fin:
	ret			;4901
cava_derecha_1:
	inc d			;4902
	call casilla		;4903   ; su direccion en el mapa
	ld a,(hl)			;4906   ; lo que habia encima: se tapa con el polvo
	ld (0f000h),a		;4907
	call sin_interrupcion		;490a   ; que la interrupcion no toque el VDP mientras tanto
	ld a,025h		;490d   ; el polvo
	call loseta		;490f   ; el polvo
	inc e			;4912
	ld a,026h		;4913   ; y el ladrillo, a medias
	call loseta		;4915   ; el ladrillo de al lado
	call con_interrupcion		;4918   ; ya puede entrar la interrupcion
	ld hl,0e8a3h		;491b   ; suena el pico
	set 2,(hl)		;491e
	jr cava_derecha_fin		;4920
cava_derecha_3:
	inc d			;4922   ; la fila del corredor, una columna a la derecha
	call sin_interrupcion		;4923   ; que la interrupcion no toque el VDP mientras tanto
	ld a,027h		;4926   ; menos polvo
	call loseta		;4928   ; encima
	inc e			;492b
	ld a,028h		;492c   ; el ladrillo, mas abierto
	call loseta		;492e   ; debajo
	call con_interrupcion		;4931   ; ya puede entrar la interrupcion
	jr cava_derecha_fin		;4934
cava_derecha_5:
	inc d			;4936
	call sin_interrupcion		;4937   ; que la interrupcion no toque el VDP mientras tanto
	ld a,029h		;493a   ; el polvo se va
	call loseta		;493c   ; encima
	inc e			;493f
	ld a,02ah		;4940   ; casi abierto
	call loseta		;4942   ; debajo
	call con_interrupcion		;4945   ; ya puede entrar la interrupcion
	jr cava_derecha_fin		;4948
cava_derecha_7:
	inc d			;494a
	call sin_interrupcion		;494b   ; que la interrupcion no toque el VDP mientras tanto
	xor a			;494e   ; ya sin polvo
	call loseta		;494f   ; encima ya no hay nada
	inc e			;4952
	ld a,02bh		;4953   ; el ultimo resto del ladrillo
	call loseta		;4955   ; debajo
	call con_interrupcion		;4958   ; ya puede entrar la interrupcion
	jr cava_derecha_fin		;495b
cava_derecha_9:
	inc d			;495d
	inc e			;495e
	call sin_interrupcion		;495f   ; el hueco, vacio
	ld a,(0f000h)		;4962   ; lo que habia encima, otra vez
	call loseta		;4965
	call con_interrupcion		;4968   ; ya puede entrar la interrupcion
	xor a			;496b
	ld (0e8aah),a		;496c   ; por donde va el agujero que se cava, a cero
	call casilla		;496f   ; en el mapa
	ld a,0ffh		;4972   ; FF: agujero abierto
	ld (hl),a			;4974
	call apunta_agujero		;4975   ; y a la lista, para que se cierre
	xor a			;4978
	ld (0e8a0h),a		;4979   ; que se cava: 1 a la derecha, 2 a la izquierda, a cero
	jp cava_derecha_no		;497c
cava_izquierda:		; Lo mismo, hacia el otro lado
	ld a,(0e8aah)		;497f   ; por donde va el agujero que se cava
	and a			;4982   ; ya estaba cavando
	jr nz,cava_izquierda_paso		;4983
	ld a,(0e803h)		;4985   ; la columna del corredor
	ld d,a			;4988   ; la casilla de la izquierda
	dec d			;4989
	ld a,(0e802h)		;498a   ; la fila del corredor
	ld e,a			;498d
	call casilla		;498e   ; su direccion en el mapa
	ld a,(hl)			;4991
	and a			;4992
	jr z,cava_izquierda_ladrillo		;4993
	cp 0ffh		;4995
	jr nz,cava_izquierda_no		;4997
cava_izquierda_ladrillo:
	inc e			;4999
	call casilla		;499a   ; su direccion en el mapa
	ld a,(hl)			;499d   ; solo se cava en ladrillo
	cp 002h		;499e   ; ladrillo?
	jr nz,cava_izquierda_no		;49a0
	inc d			;49a2
	dec e			;49a3
	ld a,d			;49a4
	ld (0e803h),a		;49a5   ; la columna del corredor
	ld a,e			;49a8
	ld (0e802h),a		;49a9   ; la fila del corredor
	call centra_x		;49ac
cava_izquierda_paso:
	call guardia_a_la_izquierda		;49af   ; hay un guardia en ese sitio?
	ld a,(0e943h)		;49b2   ; un guardia estorba para cavar
	and a			;49b5
	jp nz,deja_de_cavar		;49b6
	call centra_y		;49b9
	ld a,(0e803h)		;49bc   ; la columna del corredor
	ld d,a			;49bf
	ld a,(0e802h)		;49c0   ; la fila del corredor
	ld e,a			;49c3
	ld hl,0e8aah		;49c4   ; por donde va el agujero que se cava
	inc (hl)			;49c7
	ld a,048h		;49c8   ; el dibujo de cavar a la izquierda
	ld (0e806h),a		;49ca   ; el dibujo del corredor
	ld a,(hl)			;49cd
	cp 001h		;49ce
	jr z,cava_izquierda_1		;49d0
	cp 003h		;49d2
	jr z,cava_izquierda_3		;49d4
	cp 005h		;49d6
	jr z,cava_izquierda_5		;49d8
	cp 007h		;49da
	jr z,cava_izquierda_7		;49dc
	cp 009h		;49de
	jr z,cava_izquierda_9		;49e0
	jr cava_izquierda_fin		;49e2
cava_izquierda_no:
	ld a,(0e8a0h)		;49e4   ; que se cava: 1 a la derecha, 2 a la izquierda
	res 1,a		;49e7
	ld (0e8a0h),a		;49e9   ; que se cava: 1 a la derecha, 2 a la izquierda
cava_izquierda_fin:
	ret			;49ec
cava_izquierda_1:
	dec d			;49ed
	call casilla		;49ee   ; su direccion en el mapa
	ld a,(hl)			;49f1   ; lo que habia encima: se tapa con el polvo
	ld (0f000h),a		;49f2
	call sin_interrupcion		;49f5   ; que la interrupcion no toque el VDP mientras tanto
	ld a,025h		;49f8   ; el polvo
	call loseta		;49fa
	inc e			;49fd
	ld a,026h		;49fe   ; y el ladrillo, a medias
	call loseta		;4a00
	call con_interrupcion		;4a03   ; ya puede entrar la interrupcion
	ld hl,0e8a3h		;4a06   ; suena el pico
	set 2,(hl)		;4a09
	jr cava_izquierda_fin		;4a0b
cava_izquierda_3:
	dec d			;4a0d   ; una columna a la izquierda
	call sin_interrupcion		;4a0e   ; que la interrupcion no toque el VDP mientras tanto
	ld a,027h		;4a11   ; menos polvo
	call loseta		;4a13   ; encima
	inc e			;4a16
	ld a,028h		;4a17   ; el ladrillo, mas abierto
	call loseta		;4a19   ; debajo
	call con_interrupcion		;4a1c   ; ya puede entrar la interrupcion
	jr cava_izquierda_fin		;4a1f
cava_izquierda_5:
	dec d			;4a21
	call sin_interrupcion		;4a22   ; que la interrupcion no toque el VDP mientras tanto
	ld a,029h		;4a25   ; el polvo se va
	call loseta		;4a27   ; encima
	inc e			;4a2a
	ld a,02ah		;4a2b   ; casi abierto
	call loseta		;4a2d   ; debajo
	call con_interrupcion		;4a30   ; ya puede entrar la interrupcion
	jr cava_izquierda_fin		;4a33
cava_izquierda_7:
	dec d			;4a35
	call sin_interrupcion		;4a36   ; que la interrupcion no toque el VDP mientras tanto
	xor a			;4a39   ; encima ya no hay nada
	call loseta		;4a3a   ; pinta el hueco
	inc e			;4a3d
	ld a,02bh		;4a3e   ; el ultimo resto del ladrillo
	call loseta		;4a40   ; debajo
	call con_interrupcion		;4a43   ; ya puede entrar la interrupcion
	jr cava_izquierda_fin		;4a46
cava_izquierda_9:
	dec d			;4a48
	inc e			;4a49
	call sin_interrupcion		;4a4a   ; que la interrupcion no toque el VDP mientras tanto
	ld a,(0f000h)		;4a4d   ; lo que habia encima, otra vez
	call loseta		;4a50
	call con_interrupcion		;4a53   ; ya puede entrar la interrupcion
	xor a			;4a56
	ld (0e8aah),a		;4a57   ; por donde va el agujero que se cava, a cero
	call casilla		;4a5a   ; su direccion en el mapa
	ld a,0ffh		;4a5d   ; FF: agujero abierto
	ld (hl),a			;4a5f
	call apunta_agujero		;4a60   ; y a la lista, para que se cierre
	xor a			;4a63
	ld (0e8a0h),a		;4a64   ; que se cava: 1 a la derecha, 2 a la izquierda, a cero
	jp cava_izquierda_no		;4a67
guardia_a_la_izquierda:		; E943 = 1 si hay un guardia en la casilla de la izquierda del corredor
	ld a,(0e802h)		;4a6a   ; la fila del corredor
	ld e,a			;4a6d
	ld a,(0e803h)		;4a6e   ; la columna del corredor
	ld d,a			;4a71
	dec d			;4a72   ; la columna de al lado
	jr guardia_al_lado		;4a73
guardia_a_la_derecha:
	ld a,(0e802h)		;4a75   ; la fila del corredor
	ld e,a			;4a78
	ld a,(0e803h)		;4a79   ; la columna del corredor
	ld d,a			;4a7c
	inc d			;4a7d   ; la columna de al lado
guardia_al_lado:
	ld a,(0e873h)		;4a7e   ; cuantos guardias
	srl a		;4a81
	ld b,a			;4a83
	ld hl,0e81ah		;4a84   ; fila y columna de cada uno
guardia_al_lado_mira:
	ld a,(hl)			;4a87
	cp e			;4a88   ; en la fila del corredor
	jr z,guardia_al_lado_columna		;4a89
	inc hl			;4a8b
guardia_al_lado_otro:
	inc hl			;4a8c
	djnz guardia_al_lado_mira		;4a8d
	ld a,000h		;4a8f
	ld (0e943h),a		;4a91   ; un guardia estorba para cavar
	ret			;4a94
guardia_al_lado_columna:
	inc hl			;4a95
	ld a,(hl)			;4a96
	cp d			;4a97   ; y en la columna de al lado
	jr z,guardia_al_lado_si		;4a98
	jr guardia_al_lado_otro		;4a9a
guardia_al_lado_si:
	ld a,001h		;4a9c
	ld (0e943h),a		;4a9e   ; un guardia estorba para cavar
	ret			;4aa1
deja_de_cavar:		; Un guardia estorba: el ladrillo vuelve a su sitio
	call sin_interrupcion		;4aa2   ; que la interrupcion no toque el VDP mientras tanto
	ld a,002h		;4aa5   ; un ladrillo entero
	inc e			;4aa7
	call loseta		;4aa8
	ld a,(0e8aah)		;4aab   ; por donde va el agujero que se cava
	and a			;4aae
	jr z,deja_de_cavar_fin		;4aaf   ; habia polvo encima?
	ld a,(0f000h)		;4ab1   ; lo que habia antes
	dec e			;4ab4
	call loseta		;4ab5
deja_de_cavar_fin:
	call con_interrupcion		;4ab8   ; ya puede entrar la interrupcion
	xor a			;4abb
	ld (0e8aah),a		;4abc   ; por donde va el agujero que se cava, a cero
	ld (0e8a0h),a		;4abf   ; que se cava: 1 a la derecha, 2 a la izquierda
	ret			;4ac2
coge_lingote:
	push bc			;4ac3
	push de			;4ac4
	push hl			;4ac5
	ld a,(0e803h)		;4ac6   ; la columna del corredor
	ld d,a			;4ac9
	ld a,(0e802h)		;4aca   ; la fila del corredor
	ld e,a			;4acd
	call casilla		;4ace   ; su direccion en el mapa
	xor a			;4ad1   ; la casilla, vacia
	ld (hl),a			;4ad2
	call loseta		;4ad3
	ld hl,(0e941h)		;4ad6   ; uno menos
	dec hl			;4ad9
	ld (0e941h),hl		;4ada   ; los lingotes que quedan
	ld de,000fah		;4add   ; 250 puntos
	call suma_puntos		;4ae0
	ld hl,0e8a3h		;4ae3   ; suena el lingote
	set 1,(hl)		;4ae6
	pop hl			;4ae8
	pop de			;4ae9
	pop bc			;4aea
	ret			;4aeb
sitio_en_pantalla:		; De casillas a puntos: X = columna * 8 + 3, Y = fila * 10 + 5
	ld hl,0e803h		;4aec   ; el corredor
	ld de,0e805h		;4aef   ; su punto de ancho dentro de la casilla (3 es el centro)
	ld bc,0e801h		;4af2   ; la X del corredor
	call casilla_a_puntos		;4af5
	ld a,(0e873h)		;4af8   ; dos por cada guardia
	ld b,a			;4afb
	srl b		;4afc
	ld hl,04b34h		;4afe   ; las direcciones de cada guardia
sitio_guardia:
	push bc			;4b01
	ld c,(hl)			;4b02
	inc hl			;4b03
	ld b,(hl)			;4b04
	inc hl			;4b05
	ld e,(hl)			;4b06
	inc hl			;4b07
	ld d,(hl)			;4b08
	push hl			;4b09
	push de			;4b0a
	ex de,hl			;4b0b
	inc de			;4b0c
	ld a,(de)			;4b0d
	ld l,a			;4b0e
	inc de			;4b0f
	ld a,(de)			;4b10
	ld h,a			;4b11
	pop de			;4b12
	call casilla_a_puntos		;4b13
	pop hl			;4b16
	inc hl			;4b17
	inc hl			;4b18
	inc hl			;4b19
	pop bc			;4b1a
	djnz sitio_guardia		;4b1b
	ld a,(0e873h)		;4b1d   ; dos por cada guardia
	ld c,a			;4b20
	ld a,00ah		;4b21   ; los guardias que no hay
	sub c			;4b23
	jr z,sitio_fin		;4b24
	ld b,a			;4b26
	ld a,c			;4b27
	ld hl,0e81ah		;4b28   ; fila y columna de los guardias
	add a,l			;4b2b
	ld l,a			;4b2c
	ld a,012h		;4b2d   ; fila y columna 12h: fuera del nivel
sitio_fuera:
	ld (hl),a			;4b2f
	inc hl			;4b30
	djnz sitio_fuera		;4b31
sitio_fin:
	ret			;4b33

; ----------------------------------------------------------------------
; DATOS lista_guardias: De cada guardia, donde estan su X, su posicion dentro
;   de la casilla y su columna
;   0x4b34..0x4b52  (30 bytes)
DATA_lista_guardias:
	defw 0e811h,0e825h,0e81bh	; 4b34
	defw 0e813h,0e827h,0e81dh	; 4b3a
	defw 0e815h,0e829h,0e81fh	; 4b40
	defw 0e817h,0e82bh,0e821h	; 4b46
	defw 0e819h,0e82dh,0e823h	; 4b4c

; ======================================================================
; CODIGO 0x4b52..0x4d3e  (492 bytes)
; ======================================================================



; ----------------------------------------------------------------------
; ===== LOS AGUJEROS QUE SE CIERRAN ===== 27 sitios de tres bytes en E600: vueltas que quedan, fila y columna
; ----------------------------------------------------------------------
apunta_agujero:
	ld b,01bh		;4b52   ; veintisiete sitios
	ld hl,0e600h		;4b54   ; la lista de agujeros abiertos
apunta_agujero_busca:
	ld a,(hl)			;4b57   ; las vueltas que le quedan a este sitio
	and a			;4b58   ; libre?
	jr z,apunta_agujero_pon		;4b59
	inc hl			;4b5b   ; tres bytes por agujero
	inc hl			;4b5c
	inc hl			;4b5d
	djnz apunta_agujero_busca		;4b5e   ; el siguiente
	ret			;4b60   ; todos ocupados: ese agujero no se cerraria nunca
apunta_agujero_pon:
	ld a,0b2h		;4b61   ; 178 vueltas abierto
	ld (hl),a			;4b63
	inc hl			;4b64
	ld (hl),e			;4b65   ; la fila
	inc hl			;4b66
	ld (hl),d			;4b67   ; y la columna
	ret			;4b68
cierra_agujeros:
	ld b,01bh		;4b69   ; los veintisiete
	ld hl,0e600h		;4b6b   ; la lista de agujeros abiertos
cierra_agujeros_uno:
	push bc			;4b6e
	ld a,(hl)			;4b6f
	and a			;4b70
	jr nz,cierra_agujeros_resta		;4b71
cierra_agujeros_salta:
	inc hl			;4b73
	inc hl			;4b74
	inc hl			;4b75
cierra_agujeros_otro:
	pop bc			;4b76
	djnz cierra_agujeros_uno		;4b77
	ret			;4b79
cierra_agujeros_resta:
	dec a			;4b7a   ; una vuelta menos
	ld (hl),a			;4b7b
	and a			;4b7c
	jr nz,cierra_agujeros_medio		;4b7d   ; todavia queda
	inc hl			;4b7f
	ld e,(hl)			;4b80   ; su fila
	inc hl			;4b81
	ld d,(hl)			;4b82   ; y su columna
	push hl			;4b83
	ld a,(0e81bh)		;4b84   ; se cierra: mira si pilla a cada guardia
	cp d			;4b87   ; en la columna del guardia?
	call z,aplasta_1		;4b88
	ld a,(0e81dh)		;4b8b   ; la columna del segundo guardia
	cp d			;4b8e
	call z,aplasta_2		;4b8f
	ld a,(0e81fh)		;4b92   ; la columna del tercero
	cp d			;4b95
	call z,aplasta_3		;4b96
	ld a,(0e821h)		;4b99   ; la columna del cuarto
	cp d			;4b9c
	call z,aplasta_4		;4b9d
	ld a,(0e823h)		;4ba0   ; la columna del quinto
	cp d			;4ba3
	call z,aplasta_5		;4ba4
	ld a,(0e803h)		;4ba7   ; y al corredor
	cp d			;4baa
	call z,aplasta_corredor		;4bab
	call sin_interrupcion		;4bae   ; que la interrupcion no toque el VDP mientras tanto
	call casilla		;4bb1   ; su direccion en el mapa
	ld a,(hl)			;4bb4
	cp 007h		;4bb5   ; habia un lingote dentro?
	jr nz,cierra_agujeros_ladrillo		;4bb7
	push hl			;4bb9
	ld hl,(0e941h)		;4bba   ; los lingotes que quedan
	dec hl			;4bbd   ; se pierde, pero cuenta como cogido
	ld (0e941h),hl		;4bbe   ; los lingotes que quedan
	pop hl			;4bc1
cierra_agujeros_ladrillo:
	ld a,002h		;4bc2   ; otra vez ladrillo
	ld (hl),a			;4bc4
	call loseta		;4bc5
	call con_interrupcion		;4bc8   ; ya puede entrar la interrupcion
	pop hl			;4bcb
	inc hl			;4bcc
	jr cierra_agujeros_otro		;4bcd
cierra_agujeros_medio:
	cp 008h		;4bcf   ; a ocho vueltas del final
	jr nz,cierra_agujeros_pronto		;4bd1
	inc hl			;4bd3
	ld e,(hl)			;4bd4
	inc hl			;4bd5
	ld d,(hl)			;4bd6
	push hl			;4bd7
	call sin_interrupcion		;4bd8   ; que la interrupcion no toque el VDP mientras tanto
	ld a,00bh		;4bdb   ; el ladrillo casi cerrado
	call loseta		;4bdd
	call con_interrupcion		;4be0   ; ya puede entrar la interrupcion
	pop hl			;4be3
	inc hl			;4be4
	jr cierra_agujeros_otro		;4be5
cierra_agujeros_pronto:
	cp 010h		;4be7   ; a dieciseis
	jp nz,cierra_agujeros_salta		;4be9
	inc hl			;4bec
	ld e,(hl)			;4bed
	inc hl			;4bee
	ld d,(hl)			;4bef
	push hl			;4bf0
	call sin_interrupcion		;4bf1   ; que la interrupcion no toque el VDP mientras tanto
	ld a,00ah		;4bf4   ; y a medio cerrar
	call loseta		;4bf6
	call con_interrupcion		;4bf9   ; ya puede entrar la interrupcion
	pop hl			;4bfc
	inc hl			;4bfd
	jp cierra_agujeros_otro		;4bfe

; ----------------------------------------------------------------------
; Un guardia aplastado vuelve a salir arriba. Es la misma rutina escrita cinco veces, una por guardia, con sus direcciones
; ----------------------------------------------------------------------
aplasta_1:
	ld a,(0e81ah)		;4c01   ; fila y columna de los guardias
	cp e			;4c04   ; no es su fila
	ret nz			;4c05
	push de			;4c06
	ld a,01eh		;4c07   ; treinta vueltas para volver a aparecer
	ld (0e720h),a		;4c09   ; lo que falta a cada guardia para aparecer
	call columna_libre		;4c0c   ; una columna libre al azar, lo mas arriba que se pueda
	ld hl,0e81bh		;4c0f   ; la columna del primer guardia
	ld (hl),a			;4c12   ; A la columna, C la fila
	ld a,c			;4c13   ; la fila
	ld (0e81ah),a		;4c14   ; fila y columna de los guardias
	ld bc,0e811h		;4c17   ; y sus puntos en la pantalla
	call casilla_a_puntos		;4c1a
	ld a,050h		;4c1d   ; el dibujo 50: nada, todavia no se le ve
	ld (0e82eh),a		;4c1f   ; el dibujo de cada guardia
	ld de,00001h		;4c22   ; el lingote que llevara, perdido
	call pierde_lingote		;4c25
	pop de			;4c28
	ret			;4c29
aplasta_2:
	ld a,(0e81ch)		;4c2a   ; la fila del segundo guardia
	cp e			;4c2d
	ret nz			;4c2e
	push de			;4c2f
	ld a,01eh		;4c30   ; treinta vueltas para volver a aparecer
	ld (0e721h),a		;4c32   ; lo que falta al segundo guardia para aparecer
	call columna_libre		;4c35   ; una columna libre al azar
	ld hl,0e81dh		;4c38   ; la columna del segundo guardia
	ld (hl),a			;4c3b   ; la columna
	ld a,c			;4c3c   ; la fila
	ld (0e81ch),a		;4c3d   ; la fila del segundo guardia
	ld bc,0e813h		;4c40   ; y sus puntos en la pantalla
	call casilla_a_puntos		;4c43
	ld a,050h		;4c46
	ld (0e82fh),a		;4c48   ; el dibujo del segundo guardia
	ld de,00002h		;4c4b   ; el lingote que llevara, perdido
	call pierde_lingote		;4c4e
	pop de			;4c51
	ret			;4c52
aplasta_3:
	ld a,(0e81eh)		;4c53   ; la fila del tercero
	cp e			;4c56
	ret nz			;4c57
	push de			;4c58
	ld a,01eh		;4c59   ; treinta vueltas para volver a aparecer
	ld (0e722h),a		;4c5b   ; lo que falta al tercero para aparecer
	call columna_libre		;4c5e   ; una columna libre al azar
	ld hl,0e81fh		;4c61   ; la columna del tercero
	ld (hl),a			;4c64   ; la columna
	ld a,c			;4c65   ; la fila
	ld (0e81eh),a		;4c66   ; la fila del tercero
	ld bc,0e815h		;4c69   ; y sus puntos en la pantalla
	call casilla_a_puntos		;4c6c
	ld a,050h		;4c6f
	ld (0e830h),a		;4c71   ; el dibujo del tercero
	ld de,00003h		;4c74   ; el lingote que llevara, perdido
	call pierde_lingote		;4c77
	pop de			;4c7a
	ret			;4c7b
aplasta_4:
	ld a,(0e820h)		;4c7c   ; la fila del cuarto
	cp e			;4c7f
	ret nz			;4c80
	push de			;4c81
	ld a,01eh		;4c82   ; treinta vueltas para volver a aparecer
	ld (0e723h),a		;4c84   ; lo que falta al cuarto para aparecer
	call columna_libre		;4c87   ; una columna libre al azar
	ld hl,0e821h		;4c8a   ; la columna del cuarto
	ld (hl),a			;4c8d   ; la columna
	ld a,c			;4c8e   ; la fila
	ld (0e820h),a		;4c8f   ; la fila del cuarto
	ld bc,0e817h		;4c92   ; y sus puntos en la pantalla
	call casilla_a_puntos		;4c95
	ld a,050h		;4c98
	ld (0e831h),a		;4c9a   ; el dibujo del cuarto
	ld de,00004h		;4c9d   ; el lingote que llevara, perdido
	call pierde_lingote		;4ca0
	pop de			;4ca3
	ret			;4ca4
aplasta_5:
	ld a,(0e822h)		;4ca5   ; la fila del quinto
	cp e			;4ca8
	ret nz			;4ca9
	push de			;4caa
	ld a,01eh		;4cab   ; treinta vueltas para volver a aparecer
	ld (0e724h),a		;4cad   ; lo que falta al quinto para aparecer
	call columna_libre		;4cb0   ; una columna libre al azar
	ld hl,0e823h		;4cb3   ; la columna del quinto
	ld (hl),a			;4cb6   ; la columna
	ld a,c			;4cb7   ; la fila
	ld (0e822h),a		;4cb8   ; la fila del quinto
	ld bc,0e819h		;4cbb   ; y sus puntos en la pantalla
	call casilla_a_puntos		;4cbe
	ld a,050h		;4cc1
	ld (0e832h),a		;4cc3   ; el dibujo del quinto
	ld de,00005h		;4cc6   ; el lingote que llevara, perdido
	call pierde_lingote		;4cc9
	pop de			;4ccc
	ret			;4ccd
aplasta_corredor:
	ld a,(0e802h)		;4cce   ; la fila del corredor
	cp e			;4cd1
	jr nz,aplasta_corredor_no		;4cd2
	ld a,001h		;4cd4   ; el corredor estaba dentro: muere
	ld (0e8a9h),a		;4cd6   ; un agujero se ha cerrado con el corredor dentro
aplasta_corredor_no:
	ret			;4cd9
pierde_lingote:		; El lingote que llevaba un guardia desaparece y deja de contar
	ld hl,0e725h		;4cda   ; lo que lleva cada guardia
	xor a			;4cdd
	ld (hl),a			;4cde
	add hl,de			;4cdf
	ld a,(hl)			;4ce0
	and a			;4ce1   ; no llevaba
	jr z,pierde_lingote_no		;4ce2
	xor a			;4ce4
	ld (hl),a			;4ce5
	ld hl,(0e941h)		;4ce6   ; uno menos que buscar
	dec hl			;4ce9
	ld (0e941h),hl		;4cea   ; los lingotes que quedan
pierde_lingote_no:
	ret			;4ced

; ----------------------------------------------------------------------
; ===== EL MARCADOR =====
; ----------------------------------------------------------------------
rotulos:
	push hl			;4cee
	xor a			;4cef
	ld e,010h		;4cf0   ; fila 16: la raya de separacion
	ld d,a			;4cf2
	call loseta		;4cf3
	inc d			;4cf6
	call loseta		;4cf7
	inc d			;4cfa
	ld a,00ch		;4cfb   ; la loseta de la raya
	ld b,01ch		;4cfd   ; veintiocho, el ancho del nivel
rotulos_raya:
	push bc			;4cff
	call loseta		;4d00   ; un trozo de raya
	pop bc			;4d03
	inc d			;4d04
	djnz rotulos_raya		;4d05
	xor a			;4d07
	call loseta		;4d08
	inc d			;4d0b
	call loseta		;4d0c
	ld d,000h		;4d0f
	ld e,011h		;4d11   ; fila 17
	ld hl,04d3eh		;4d13   ; "SCORE"
	call texto		;4d16
	ld d,00eh		;4d19
	ld e,011h		;4d1b
	ld hl,04d46h		;4d1d   ; "MEN"
	call texto		;4d20
	ld d,015h		;4d23
	ld e,011h		;4d25
	ld hl,04d4bh		;4d27   ; "LEVEL"
	call texto		;4d2a
	ld d,000h		;4d2d
	ld e,012h		;4d2f   ; la fila 18, vacia
	ld b,020h		;4d31
rotulos_vacia:
	xor a			;4d33   ; un hueco
	push bc			;4d34
	call loseta		;4d35   ; en esta columna
	pop bc			;4d38
	inc d			;4d39   ; las 32
	djnz rotulos_vacia		;4d3a
	pop hl			;4d3c
	ret			;4d3d

; ----------------------------------------------------------------------
; DATOS rotulo_score: "SCORE", acabado en FF
;   0x4d3e..0x4d46  (8 bytes)
DATA_rotulo_score:
	defb 000h,000h,053h,043h,04fh,052h,045h,0ffh	; 4d3e  ..SCORE.

; ----------------------------------------------------------------------
; DATOS rotulo_men: "MEN"
;   0x4d46..0x4d4b  (5 bytes)
DATA_rotulo_men:
	defb 000h,04dh,045h,04eh,0ffh	; 4d46

; ----------------------------------------------------------------------
; DATOS rotulo_level: "LEVEL" y cinco huecos
;   0x4d4b..0x4d57  (12 bytes)
DATA_rotulo_level:
	defb 000h,04ch,045h,056h,045h,04ch,000h,000h,000h,000h,000h,0ffh	; 4d4b  .LEVEL......

; ======================================================================
; CODIGO 0x4d57..0x56ac  (2389 bytes)
; ======================================================================


texto:		; Escribe desde HL hasta un FF, en la columna D y la fila E
	push af			;4d57
	push de			;4d58
texto_letra:
	ld a,(hl)			;4d59   ; la letra
	cp 0ffh		;4d5a   ; FF: se acabo
	jr z,texto_fin		;4d5c
	push hl			;4d5e
	call loseta		;4d5f
	pop hl			;4d62   ; columna siguiente
	inc d			;4d63
	inc hl			;4d64
	jr texto_letra		;4d65
texto_fin:
	pop de			;4d67
	pop af			;4d68
	ret			;4d69
colores_guardias:		; Rojo para los que hay; 0 para los que no, que es como se sabe que no estan
	ld a,(0e873h)		;4d6a   ; cuantos guardias
	srl a		;4d6d
	ld b,a			;4d6f
	ld a,005h		;4d70   ; de cinco, los que faltan
	and a			;4d72
	sbc a,b			;4d73
	ld c,a			;4d74
	ld hl,0e85bh		;4d75   ; el color de cada guardia; 0, no existe
	ld a,008h		;4d78   ; rojo
colores_guardias_si:
	ld (hl),a			;4d7a   ; este existe
	inc hl			;4d7b
	djnz colores_guardias_si		;4d7c
	ld a,c			;4d7e   ; los que faltan
	and a			;4d7f
	jr z,colores_guardias_fin		;4d80
	ld b,c			;4d82
	xor a			;4d83
colores_guardias_no:
	ld (hl),a			;4d84
	inc hl			;4d85
	djnz colores_guardias_no		;4d86
colores_guardias_fin:
	ret			;4d88

; ----------------------------------------------------------------------
; ===== LOS MANDOS ===== El boton A del mando o la Z cavan a la izquierda; el boton B o la X, a la derecha. En los bits, 0 es apretado
; ----------------------------------------------------------------------
lee_mandos:
	call sin_interrupcion		;4d89   ; que la interrupcion no toque el VDP mientras tanto
	ld a,00fh		;4d8c   ; registro 15 del PSG: elige el primer mando
	ld e,08fh		;4d8e
	call 00093h		;4d90   ; BIOS WRTPSG - Writes data to PSG-register
	ld a,00eh		;4d93   ; registro 14: sus seis contactos
	call 00096h		;4d95   ; BIOS RDPSG - Reads value from PSG-register
	and 03fh		;4d98
	bit 5,a		;4d9a   ; el boton B
	jr nz,lee_mandos_boton_a		;4d9c
	ld a,(0e8a0h)		;4d9e   ; que se cava: 1 a la derecha, 2 a la izquierda
	and a			;4da1   ; ya hay un agujero a medias: esa orden no cuenta
	jr nz,lee_mandos_guarda		;4da2
	ld a,001h		;4da4   ; 1: cavar a la derecha
	ld (0e8a0h),a		;4da6   ; que se cava: 1 a la derecha, 2 a la izquierda
	jr lee_mandos_guarda		;4da9
lee_mandos_boton_a:
	bit 4,a		;4dab
	jr nz,lee_mandos_guarda		;4dad
	ld a,(0e8a0h)		;4daf   ; que se cava: 1 a la derecha, 2 a la izquierda
	and a			;4db2
	jr nz,lee_mandos_guarda		;4db3
	ld a,002h		;4db5   ; 2: cavar a la izquierda
	ld (0e8a0h),a		;4db7   ; que se cava: 1 a la derecha, 2 a la izquierda
lee_mandos_guarda:
	ld (0e8a1h),a		;4dba   ; los contactos del mando (0, apretado)
	cp 03fh		;4dbd   ; con el mando quieto se mira el teclado
	jr nz,lee_mandos_quieto		;4dbf
	ld a,008h		;4dc1   ; fila 8: los cursores y el espacio
	call 00141h		;4dc3   ; BIOS SNSMAT - Returns the value of the specified line from the keyboard matrix
	and 0f1h		;4dc6   ; cursores y espacio; deja sitio para la X y la Z
	ld b,a			;4dc8
	push bc			;4dc9
	ld a,005h		;4dca   ; fila 5
	call 00141h		;4dcc   ; BIOS SNSMAT - Returns the value of the specified line from the keyboard matrix
	pop bc			;4dcf
	and 0a0h		;4dd0   ; la X y la Z
	rrc a		;4dd2   ; cuatro sitios a la derecha: a los bits 1 y 3
	rrc a		;4dd4
	rrc a		;4dd6
	rrc a		;4dd8
	or b			;4dda   ; todo en un byte
	ld (0e910h),a		;4ddb   ; las teclas (0, apretada)
	bit 1,a		;4dde   ; la X
	jr nz,lee_mandos_z		;4de0
	ld a,(0e8a0h)		;4de2   ; que se cava: 1 a la derecha, 2 a la izquierda
	and a			;4de5
	jr nz,lee_mandos_espacio		;4de6
	ld a,001h		;4de8   ; 1: cavar a la derecha
	ld (0e8a0h),a		;4dea   ; que se cava: 1 a la derecha, 2 a la izquierda
	jr lee_mandos_espacio		;4ded
lee_mandos_z:
	bit 3,a		;4def   ; la Z
	jr nz,lee_mandos_espacio		;4df1
	ld a,(0e8a0h)		;4df3   ; que se cava: 1 a la derecha, 2 a la izquierda
	and a			;4df6
	jr nz,lee_mandos_espacio		;4df7
	ld a,002h		;4df9   ; 2: cavar a la izquierda
	ld (0e8a0h),a		;4dfb   ; que se cava: 1 a la derecha, 2 a la izquierda
lee_mandos_espacio:
	ld a,(0e910h)		;4dfe   ; las teclas (0, apretada)
	bit 0,a		;4e01   ; el espacio: quieto, aunque se apriete un cursor
	jr nz,lee_mandos_fin		;4e03
lee_mandos_quieto:
	ld a,0ffh		;4e05
	ld (0e910h),a		;4e07   ; las teclas (0, apretada)
lee_mandos_fin:
	call con_interrupcion		;4e0a   ; ya puede entrar la interrupcion
	ret			;4e0d

; ----------------------------------------------------------------------
; ===== EL MAPA ===== 16 filas de 32 casillas en E400. Valores: 0 aire, 1 ladrillo trampa, 2 ladrillo, 3 piedra, 4 cuerda, 5 escalera, 6 escalera escondida, 7 lingote, 8 guardia, 9 corredor, FF agujero abierto
; ----------------------------------------------------------------------
salen_escaleras:		; Cogido el ultimo lingote, las escaleras escondidas pasan a ser escaleras
	call sin_interrupcion		;4e0e   ; que la interrupcion no toque el VDP mientras tanto
	ld de,00000h		;4e11
	ld hl,(0e871h)		;4e14   ; los bytes que ocupa la lista
	and a			;4e17
	sbc hl,de		;4e18
	jr z,salen_escaleras_fin		;4e1a   ; no habia ninguna
	srl h		;4e1c   ; dos bytes por escalera
	rr l		;4e1e
	ex de,hl			;4e20
	ld hl,0e000h		;4e21   ; la lista: fila y columna
salen_escaleras_una:
	push de			;4e24   ; cuantas quedan
	ld e,(hl)			;4e25
	inc hl			;4e26
	ld d,(hl)			;4e27
	inc hl			;4e28
	push hl			;4e29
	call casilla		;4e2a   ; su direccion en el mapa
	ld a,005h		;4e2d   ; una escalera como las demas
	ld (hl),a			;4e2f   ; en el mapa
	push bc			;4e30
	call loseta		;4e31   ; y en la pantalla
	pop bc			;4e34
	pop hl			;4e35
	pop de			;4e36
	dec de			;4e37
	ld a,e			;4e38
	and a			;4e39
	jr nz,salen_escaleras_una		;4e3a
	ld a,d			;4e3c
	and a			;4e3d
	jr nz,salen_escaleras_una		;4e3e
salen_escaleras_fin:
	ld hl,0ffffh		;4e40   ; FFFF: ya han salido
	ld (0e941h),hl		;4e43   ; los lingotes que quedan
	call con_interrupcion		;4e46   ; ya puede entrar la interrupcion
	ret			;4e49
carga_nivel:		; Descomprime el nivel y cuenta lingotes y escaleras escondidas
	call desempaqueta		;4e4a   ; del cartucho a E400
	ld hl,00000h		;4e4d   ; cero lingotes
	ld (0e941h),hl		;4e50   ; los lingotes que quedan
	ld (0e871h),hl		;4e53   ; cero escaleras escondidas
	ld hl,0e400h		;4e56   ; el mapa
	ld c,000h		;4e59
carga_nivel_fila:
	ld b,000h		;4e5b
carga_nivel_casilla:
	ld a,(hl)			;4e5d
	call apunta_casilla		;4e5e
	inc hl			;4e61
	inc b			;4e62
	ld a,020h		;4e63   ; 32 columnas
	cp b			;4e65
	jp nz,carga_nivel_casilla		;4e66   ; la columna siguiente
	inc c			;4e69
	ld a,010h		;4e6a   ; 16 filas
	cp c			;4e6c
	jp nz,carga_nivel_fila		;4e6d
	ret			;4e70
apunta_casilla:
	push bc			;4e71
	push de			;4e72
	push hl			;4e73
	push af			;4e74
	cp 006h		;4e75   ; escalera escondida
	jr nz,apunta_casilla_oro		;4e77
	ld de,0e000h		;4e79   ; a la lista de E000
	ld hl,(0e871h)		;4e7c   ; lo que ocupa la lista de escaleras escondidas
	push hl			;4e7f
	add hl,de			;4e80
	ld (hl),c			;4e81   ; su fila
	inc hl			;4e82
	ld (hl),b			;4e83   ; y su columna
	pop hl			;4e84
	inc hl			;4e85
	inc hl			;4e86
	ld (0e871h),hl		;4e87   ; lo que ocupa la lista de escaleras escondidas
	pop af			;4e8a
	xor a			;4e8b
	push af			;4e8c
apunta_casilla_oro:
	pop af			;4e8d
	cp 007h		;4e8e   ; lingote
	jr nz,apunta_casilla_fin		;4e90
	ld hl,(0e941h)		;4e92   ; los lingotes que quedan
	inc hl			;4e95   ; uno mas
	ld (0e941h),hl		;4e96   ; los lingotes que quedan
apunta_casilla_fin:
	pop hl			;4e99
	pop de			;4e9a
	pop bc			;4e9b
	ret			;4e9c
dibuja_nivel:		; Pinta las 512 casillas y saca de ellas al corredor y a los guardias
	call limpia_si_no_hay_nivel		;4e9d   ; la esquina de arriba a la izquierda tiene que estar vacia
	ld d,009h		;4ea0   ; hay corredor?
	call cuenta_casillas		;4ea2
	ld a,000h		;4ea5
	cp e			;4ea7
	jp z,nivel_sin_acabar		;4ea8   ; no: nivel sin acabar, no se puede jugar
	ld d,008h		;4eab   ; y guardias?
	call cuenta_casillas		;4ead
	ld a,000h		;4eb0
	cp e			;4eb2
	jp z,nivel_sin_acabar		;4eb3
	ld a,0d0h		;4eb6   ; los sprites, fuera
	ld hl,03b00h		;4eb8
	call escribe_vram		;4ebb
	ld hl,00000h		;4ebe   ; cero guardias
	ld (0e873h),hl		;4ec1   ; dos por cada guardia
	ld e,l			;4ec4
	ld c,010h		;4ec5   ; 16 filas
dibuja_nivel_fila:
	ld d,000h		;4ec7
	ld b,020h		;4ec9
dibuja_nivel_casilla:
	push bc			;4ecb
	call casilla		;4ecc   ; su direccion en el mapa
	ld a,(hl)			;4ecf
	cp 009h		;4ed0   ; el corredor
	call z,aparta_corredor		;4ed2
	cp 008h		;4ed5   ; un guardia
	call z,aparta_guardia		;4ed7
	cp 006h		;4eda   ; la escalera escondida se pinta como aire
	call z,escalera_a_aire		;4edc
	cp 001h		;4edf   ; el ladrillo trampa se pinta como ladrillo: a la vista son iguales
	call z,trampa_a_ladrillo		;4ee1
	call loseta		;4ee4
	inc d			;4ee7
	pop bc			;4ee8
	djnz dibuja_nivel_casilla		;4ee9
	inc e			;4eeb
	dec c			;4eec
	jr nz,dibuja_nivel_fila		;4eed
	ld b,00ah		;4eef   ; el punto de la casilla de los cinco guardias
	xor a			;4ef1
	ld hl,0e824h		;4ef2   ; el punto de cada guardia dentro de su casilla
dibuja_nivel_centra:
	ld (hl),a			;4ef5
	inc hl			;4ef6
	djnz dibuja_nivel_centra		;4ef7
	call colores_guardias		;4ef9   ; los que hay, en rojo
	call prepara_moviles		;4efc   ; dibujos y cuentas, en su principio
	call sitio_en_pantalla		;4eff   ; y sus puntos en la pantalla
	ret			;4f02
aparta_corredor:		; Apunta donde sale el corredor y deja la casilla vacia
	ld a,d			;4f03
	ld (0e803h),a		;4f04   ; la columna del corredor
	ld a,e			;4f07
	ld (0e802h),a		;4f08   ; la fila del corredor
	call casilla		;4f0b   ; su direccion en el mapa
	xor a			;4f0e
	ld (hl),a			;4f0f
	ld (0e805h),a		;4f10   ; su punto de ancho dentro de la casilla (3 es el centro)
	ld (0e804h),a		;4f13   ; su punto de alto dentro de la casilla (5 es el centro)
	ret			;4f16
aparta_guardia:		; Lo mismo con un guardia. No comprueba que sean mas de cinco: ningun nivel los lleva
	push bc			;4f17
	push hl			;4f18
	call casilla		;4f19   ; su direccion en el mapa
	xor a			;4f1c
	ld (hl),a			;4f1d
	ld hl,(0e873h)		;4f1e   ; dos por cada guardia ya apuntado
	ld bc,0e81bh		;4f21   ; la columna del primer guardia
	push hl			;4f24
	add hl,bc			;4f25
	ld (hl),d			;4f26   ; su columna
	ld bc,0e81ah		;4f27   ; fila y columna de los guardias
	pop hl			;4f2a
	push hl			;4f2b
	add hl,bc			;4f2c   ; y su fila
	ld (hl),e			;4f2d
	pop hl			;4f2e
	inc hl			;4f2f
	inc hl			;4f30
	ld (0e873h),hl		;4f31   ; dos por cada guardia
	xor a			;4f34
	pop hl			;4f35
	pop bc			;4f36
	ret			;4f37
escalera_a_aire:
	ld a,000h		;4f38
	ld (hl),a			;4f3a
	ret			;4f3b
trampa_a_ladrillo:		; Solo cambia lo que se pinta: en el mapa sigue siendo un 1
	ld a,002h		;4f3c
	ret			;4f3e
casilla_a_puntos:		; HL la columna, DE y BC donde van X e Y
	push bc			;4f3f
	ld a,(hl)			;4f40
	sla a		;4f41   ; por ocho
	sla a		;4f43
	sla a		;4f45
	add a,003h		;4f47   ; el centro de la casilla: tres
	pop bc			;4f49
	push hl			;4f4a
	ld h,b			;4f4b
	ld l,c			;4f4c
	ld (hl),a			;4f4d
	pop hl			;4f4e
	dec hl			;4f4f
	dec de			;4f50
	dec bc			;4f51
	push bc			;4f52
	ld a,(hl)			;4f53
	sla a		;4f54   ; por diez
	ld b,a			;4f56
	sla a		;4f57
	sla a		;4f59
	add a,b			;4f5b
	add a,005h		;4f5c   ; y el centro: cinco
	pop hl			;4f5e
	ld (hl),a			;4f5f
	ret			;4f60

; ----------------------------------------------------------------------
; ===== PINTAR =====
; ----------------------------------------------------------------------
carga_sprites:		; B dibujos de diez bytes, cada uno en su hueco de 32
	push af			;4f61
	push bc			;4f62
	push de			;4f63
	push hl			;4f64
carga_sprites_uno:
	call 00053h		;4f65   ; BIOS SETWRT - Enables VDP to write
	ld a,(00007h)		;4f68
	ld c,a			;4f6b
	push bc			;4f6c
	ld b,00ah		;4f6d   ; diez lineas
carga_sprites_linea:
	ld a,(de)			;4f6f   ; una linea
	out (c),a		;4f70   ; al VDP
	call pausa_vdp		;4f72   ; una pausa para el VDP
	inc de			;4f75
	djnz carga_sprites_linea		;4f76
	ld bc,00020h		;4f78   ; el dibujo siguiente
	add hl,bc			;4f7b
	pop bc			;4f7c
	djnz carga_sprites_uno		;4f7d
	pop hl			;4f7f
	pop de			;4f80
	pop bc			;4f81
	pop af			;4f82
	ret			;4f83
casilla:		; HL = la direccion en E400 de la casilla de columna D y fila E
	push af			;4f84
	push de			;4f85
	call casilla_numero		;4f86
	ld de,0e400h		;4f89   ; el mapa
	add hl,de			;4f8c
	pop de			;4f8d
	pop af			;4f8e
	ret			;4f8f
casilla_numero:
	push de			;4f90
	ld l,e			;4f91
	ld h,000h		;4f92
	add hl,hl			;4f94   ; fila por 32
	add hl,hl			;4f95
	add hl,hl			;4f96
	add hl,hl			;4f97
	add hl,hl			;4f98
	ld e,d			;4f99
	ld d,000h		;4f9a
	add hl,de			;4f9c   ; mas la columna
	pop de			;4f9d
	ret			;4f9e
escribe_vram:		; WRTVRM sin estropear los registros
	push af			;4f9f
	push bc			;4fa0
	push de			;4fa1
	push hl			;4fa2
	call 0004dh		;4fa3   ; BIOS WRTVRM - Writes data in VRAM
	pop hl			;4fa6
	pop de			;4fa7
	pop bc			;4fa8
	pop af			;4fa9
	ret			;4faa
sin_interrupcion:		; Registro 1 = C2: pantalla encendida, sin avisar en cada cuadro
	push af			;4fab
	push bc			;4fac
	ld bc,0c201h		;4fad   ; el registro 1
	call 00047h		;4fb0   ; BIOS WRTVDP - Writes data in the VDP-register
	pop bc			;4fb3
	pop af			;4fb4
	ret			;4fb5
con_interrupcion:		; Registro 1 = E2: avisa en cada cuadro
	push af			;4fb6
	push bc			;4fb7
	call 0013eh		;4fb8   ; BIOS RDVDP - Reads VDP status register | olvida el aviso que hubiera pendiente
	ld bc,0e201h		;4fbb   ; el registro 1
	call 00047h		;4fbe   ; BIOS WRTVDP - Writes data in the VDP-register
	pop bc			;4fc1
	pop af			;4fc2
	ret			;4fc3
sitio_loseta:		; HL = donde empieza en la VRAM la loseta de columna D y fila E. Las losetas miden 10 de alto y las de la maquina 8
	push af			;4fc4
	push de			;4fc5
	push de			;4fc6
	ld b,000h		;4fc7
	srl e		;4fc9   ; fila entre cuatro
	rr b		;4fcb
	srl e		;4fcd
	rr b		;4fcf
	srl b		;4fd1
	srl b		;4fd3
	srl b		;4fd5
	srl b		;4fd7
	srl b		;4fd9
	ld a,e			;4fdb
	pop de			;4fdc   ; mas la fila: fila * 10 / 8, el tercio y la fila de ocho
	add a,e			;4fdd
	ld h,a			;4fde
	sla d		;4fdf   ; columna por ocho
	sla d		;4fe1
	sla d		;4fe3
	ld l,d			;4fe5
	ld d,000h		;4fe6
	ld e,b			;4fe8   ; y lo que sobra: en que linea de las ocho empieza (0, 2, 4 o 6)
	add hl,de			;4fe9
	pop de			;4fea
	pop af			;4feb
	ret			;4fec
por_diez:		; HL = BC + A * 10
	push bc			;4fed
	push de			;4fee
	ld h,000h		;4fef
	ld l,a			;4ff1
	add hl,hl			;4ff2   ; por dos
	ld d,h			;4ff3
	ld e,l			;4ff4
	add hl,hl			;4ff5   ; por ocho, y mas dos: por diez
	add hl,hl			;4ff6
	add hl,de			;4ff7
	add hl,bc			;4ff8
	pop de			;4ff9
	pop bc			;4ffa
	ret			;4ffb
pinta_mitad:		; Diez bytes de la loseta A (puntos o colores), repartidos entre dos filas de la pantalla
	ld (0e949h),a		;4ffc   ; la loseta que se pinta
	push af			;4fff
	push bc			;5000
	push de			;5001
	push hl			;5002
	push bc			;5003
	ld b,h			;5004
	ld c,l			;5005
	call por_diez		;5006   ; de donde salen
	pop bc			;5009
	push hl			;500a
	push bc			;500b
	call sitio_loseta		;500c   ; a donde van
	pop de			;500f
	add hl,de			;5010
	pop de			;5011
	ld a,008h		;5012   ; las lineas que caben en la fila de arriba
	and a			;5014
	sbc a,b			;5015
	ld c,a			;5016
	ld b,a			;5017
	push bc			;5018
	call 00053h		;5019   ; BIOS SETWRT - Enables VDP to write
	ex de,hl			;501c
	ld a,(00007h)		;501d
	ld c,a			;5020
	bit 7,(ix+000h)		;5021   ; son colores?
	jr z,pinta_tal_cual		;5025
	ld a,(0e949h)		;5027   ; la loseta que se pinta
	cp 030h		;502a   ; losetas del nivel: el color se puede cambiar
	jp c,pinta_color_nivel		;502c
	cp 0a0h		;502f   ; letras y cifras: su color de la ROM
	jp c,pinta_tal_cual		;5031
pinta_blanco:
	ld a,0f0h		;5034   ; de la A0 en adelante, blanco sobre negro
	out (c),a		;5036
	call pausa_vdp		;5038
	inc hl			;503b
	inc de			;503c
	djnz pinta_blanco		;503d
	jp pinta_resto		;503f
pinta_color_nivel:
	push bc			;5042
	ld a,(hl)			;5043
	ld b,a			;5044
	and 0f0h		;5045
	cp 050h		;5047   ; el azul claro es el de los ladrillos
	jr z,pinta_color_cambia		;5049
	ld a,b			;504b
	jr pinta_color_pon		;504c
pinta_color_cambia:
	ld a,(0e948h)		;504e   ; el que se haya elegido en el menu
pinta_color_pon:
	out (c),a		;5051   ; al VDP
	call pausa_vdp		;5053   ; una pausa para el VDP
	inc hl			;5056
	inc de			;5057
	pop bc			;5058   ; la linea siguiente
	djnz pinta_color_nivel		;5059
	jp pinta_resto		;505b
pinta_tal_cual:
	ld a,(hl)			;505e   ; la linea de la ROM
	out (c),a		;505f   ; al VDP
	call pausa_vdp		;5061   ; una pausa para el VDP
	inc hl			;5064
	inc de			;5065
	djnz pinta_tal_cual		;5066
pinta_resto:
	pop bc			;5068
	ld a,00ah		;5069   ; lo que falta hasta diez
	and a			;506b
	sbc a,c			;506c
	ld b,a			;506d
	ex de,hl			;506e
	push de			;506f
	ld de,00008h		;5070
	and a			;5073   ; vuelve al principio de la fila de losetas
	sbc hl,de		;5074
	pop de			;5076
	inc h			;5077   ; y baja una
	call 00053h		;5078   ; BIOS SETWRT - Enables VDP to write
	ex de,hl			;507b
	ld a,(00007h)		;507c
	ld c,a			;507f
	bit 7,(ix+000h)		;5080   ; lo mismo con las lineas que faltan
	jr z,pinta_resto_tal_cual		;5084
	ld a,(0e949h)		;5086   ; la loseta que se pinta
	cp 030h		;5089   ; losetas del nivel
	jp c,pinta_resto_nivel		;508b
	cp 0a0h		;508e   ; letras y cifras
	jp c,pinta_resto_tal_cual		;5090
pinta_resto_blanco:
	ld a,0f0h		;5093   ; blanco sobre negro
	out (c),a		;5095
	call pausa_vdp		;5097
	inc hl			;509a
	inc de			;509b
	djnz pinta_resto_blanco		;509c
	jp pinta_fin		;509e
pinta_resto_nivel:
	push bc			;50a1
	ld a,(hl)			;50a2
	ld b,a			;50a3
	and 0f0h		;50a4
	cp 050h		;50a6   ; el color de los ladrillos
	jr z,pinta_resto_cambia		;50a8
	ld a,b			;50aa
	jr pinta_resto_pon		;50ab
pinta_resto_cambia:
	ld a,(0e948h)		;50ad   ; el mismo color, en la mitad alta
pinta_resto_pon:
	out (c),a		;50b0   ; al VDP
	call pausa_vdp		;50b2   ; una pausa para el VDP
	inc hl			;50b5
	inc de			;50b6
	pop bc			;50b7
	djnz pinta_resto_nivel		;50b8
	jp pinta_fin		;50ba
pinta_resto_tal_cual:
	ld a,(hl)			;50bd   ; la linea de la ROM
	out (c),a		;50be
	call pausa_vdp		;50c0   ; una pausa para el VDP
	inc hl			;50c3
	djnz pinta_resto_tal_cual		;50c4
pinta_fin:
	pop hl			;50c6
	pop de			;50c7
	pop bc			;50c8
	pop af			;50c9
	ret			;50ca
loseta:		; Pinta la loseta A en la columna D y la fila E: 32 x 19 en la pantalla
	ld ix,0e94ah		;50cb
	res 7,(ix+000h)		;50cf   ; primero los puntos
	ld bc,00000h		;50d3   ; los dibujos, desde 0000
	ld hl,071d7h		;50d6   ; los puntos de las losetas
	call pinta_mitad		;50d9
	set 7,(ix+000h)		;50dc   ; y ahora los colores
	ld bc,02000h		;50e0   ; los colores, desde 2000
	ld hl,07bd7h		;50e3   ; los colores de las losetas
	jp pinta_mitad		;50e6

; ----------------------------------------------------------------------
; No la llama nadie: ni call, ni jp, ni su direccion en ninguna tabla
; ----------------------------------------------------------------------
multiplica:		; HL = HL * DE, a base de desplazar y sumar. Nadie la usa
	push af			;50e9
	push bc			;50ea
	ld c,l			;50eb
	ld b,h			;50ec
	ld hl,00000h		;50ed
	ld a,00fh		;50f0   ; quince vueltas y una suma final
multiplica_bit:
	sla e		;50f2   ; el bit alto de DE
	rl d		;50f4
	jr nc,multiplica_dobla		;50f6
	add hl,bc			;50f8   ; vale uno: suma
multiplica_dobla:
	add hl,hl			;50f9   ; el doble
	dec a			;50fa
	jr nz,multiplica_bit		;50fb
	or d			;50fd   ; el ultimo bit
	jp p,multiplica_fin		;50fe
	add hl,bc			;5101
multiplica_fin:
	pop bc			;5102
	pop af			;5103
	ret			;5104

; ----------------------------------------------------------------------
; ===== PUNTOS =====
; ----------------------------------------------------------------------
suma_puntos:		; Suma DE. El marcador va en dos partes: E862, de 0 a 9999, y E864, de 0 a 999
	push af			;5105
	push bc			;5106
	push de			;5107
	push hl			;5108
	ld hl,(0e862h)		;5109   ; los puntos, de 0 a 9.999
	add hl,de			;510c
	ld b,h			;510d
	ld c,l			;510e
	ld de,02710h		;510f   ; diez mil
	and a			;5112
	sbc hl,de		;5113
	jr c,suma_puntos_baja		;5115   ; no llega: solo cambia la parte baja
	ld (0e862h),hl		;5117   ; los puntos, de 0 a 9.999
	ld hl,(0e864h)		;511a   ; las decenas de millar de los puntos
	inc hl			;511d   ; uno mas en la parte alta
	ld de,003e8h		;511e   ; mil
	and a			;5121
	push hl			;5122
	sbc hl,de		;5123
	pop hl			;5125
	jr c,suma_puntos_alta		;5126
	ld hl,0270fh		;5128   ; a tope: 9.999.999
	ld (0e862h),hl		;512b   ; los puntos, de 0 a 9.999
	ld hl,003e7h		;512e
suma_puntos_alta:
	ld (0e864h),hl		;5131   ; las decenas de millar de los puntos
	jr suma_puntos_cifras		;5134
suma_puntos_baja:
	ld (0e862h),bc		;5136   ; los puntos, de 0 a 9.999
suma_puntos_cifras:
	ld hl,(0e862h)		;513a   ; los puntos, de 0 a 9.999
	ld de,0e886h		;513d   ; las cifras, para que las pinte la interrupcion
	call a_cifras		;5140
	ld hl,(0e864h)		;5143   ; las decenas de millar de los puntos
	ld de,0e880h		;5146   ; las cifras altas de los puntos
	call a_cifras		;5149
	pop hl			;514c
	pop de			;514d
	pop bc			;514e
	pop af			;514f
	ret			;5150
vidas_y_nivel:
	push af			;5151
	push bc			;5152
	push de			;5153
	push hl			;5154
	ld hl,(0e868h)		;5155   ; las vidas
	ld de,0e892h		;5158   ; las cifras de las vidas
	call a_cifras		;515b
	ld hl,(0e866h)		;515e   ; el nivel
	ld de,0e88ch		;5161   ; las cifras del nivel
	call a_cifras		;5164
	ld d,012h		;5167   ; columna 18
	ld e,011h		;5169
	ld hl,0e895h		;516b   ; solo tres cifras
	call pinta_tres		;516e
	ld d,01bh		;5171   ; columna 27
	ld e,011h		;5173
	ld hl,0e88fh		;5175   ; las tres cifras del nivel
	call pinta_tres		;5178
	pop hl			;517b
	pop de			;517c
	pop bc			;517d
	pop af			;517e
	ret			;517f
centra_x:		; La X del corredor, al centro de su columna
	push hl			;5180
	push de			;5181
	ld hl,0e803h		;5182   ; la columna del corredor
	ld de,0e801h		;5185   ; la X del corredor
	call centro_x		;5188
	pop de			;518b
	pop hl			;518c
	ret			;518d
centra_y:		; La Y del corredor, al centro de su fila
	push hl			;518e
	push de			;518f
	ld hl,0e802h		;5190   ; la fila del corredor
	ld de,0e800h		;5193   ; la Y del corredor
	call centro_y		;5196
	pop de			;5199
	pop hl			;519a
	ret			;519b
centra_x_guardia:
	push hl			;519c
	push de			;519d
	ld hl,0e701h		;519e   ; la columna del guardia
	ld de,0e738h		;51a1   ; la X del guardia
	call centro_x		;51a4
	pop de			;51a7
	pop hl			;51a8
	ret			;51a9
centra_y_guardia:
	push hl			;51aa
	push de			;51ab
	ld hl,0e700h		;51ac   ; la fila del guardia
	ld de,0e737h		;51af   ; la Y del guardia
	call centro_y		;51b2
	pop de			;51b5
	pop hl			;51b6
	ret			;51b7
centro_x:
	push af			;51b8
	ld a,(hl)			;51b9
	sla a		;51ba   ; por ocho
	sla a		;51bc
	sla a		;51be
	add a,003h		;51c0   ; mas tres
	ld (de),a			;51c2
	pop af			;51c3
	ret			;51c4
centro_y:
	push af			;51c5
	push bc			;51c6
	ld a,(hl)			;51c7
	sla a		;51c8   ; por diez
	ld b,a			;51ca
	sla a		;51cb
	sla a		;51cd
	add a,b			;51cf
	add a,005h		;51d0   ; mas cinco
	ld (de),a			;51d2
	pop bc			;51d3
	pop af			;51d4
	ret			;51d5
casilla_corredor:		; De puntos a casillas: columna y fila, y lo que sobra dentro de cada una
	ld hl,0e803h		;51d6   ; la columna del corredor
	ld de,0e801h		;51d9   ; la X del corredor
	ld bc,0e805h		;51dc   ; su punto de ancho dentro de la casilla (3 es el centro)
	call entre_ocho		;51df   ; columna y punto (0 a 7)
	ld hl,0e802h		;51e2   ; la fila del corredor
	ld de,0e800h		;51e5   ; la Y del corredor
	ld bc,0e804h		;51e8   ; su punto de alto dentro de la casilla (5 es el centro)
	call entre_diez		;51eb   ; fila y punto (0 a 9)
	ret			;51ee
casilla_guardias:
	ld a,(0e873h)		;51ef   ; dos por cada guardia
	srl a		;51f2
	ld b,a			;51f4
	ld hl,04b34h		;51f5   ; las direcciones de cada uno
casilla_guardia:
	push bc			;51f8   ; las tres direcciones de su ficha
	ld e,(hl)			;51f9   ; la primera, a DE
	inc hl			;51fa
	ld d,(hl)			;51fb
	inc hl			;51fc   ; y la segunda, a BC
	ld c,(hl)			;51fd
	inc hl			;51fe
	ld b,(hl)			;51ff
	inc hl			;5200
	push hl			;5201
	push de			;5202
	ex de,hl			;5203   ; la tercera sale de la primera
	ld a,(de)			;5204   ; byte bajo
	ld l,a			;5205
	inc de			;5206
	ld a,(de)			;5207   ; byte alto
	ld h,a			;5208
	pop de			;5209
	call entre_ocho		;520a   ; la X, entre ocho
	dec de			;520d   ; los tres punteros, un byte atras: de X a Y
	dec hl			;520e
	dec bc			;520f
	call entre_diez		;5210   ; la Y, entre diez
	pop hl			;5213
	inc hl			;5214
	inc hl			;5215
	pop bc			;5216
	djnz casilla_guardia		;5217   ; el guardia siguiente
	ret			;5219
entre_ocho:
	push bc			;521a
	ld a,(de)			;521b
	srl a		;521c   ; los tres bits que salen van a C
	rr c		;521e
	srl a		;5220
	rr c		;5222
	srl a		;5224
	rr c		;5226
	srl c		;5228   ; y se bajan a su sitio
	srl c		;522a
	srl c		;522c
	srl c		;522e
	srl c		;5230
	ld (hl),a			;5232   ; el cociente
	ld a,c			;5233
	pop bc			;5234
	ld (bc),a			;5235   ; y lo que sobra
	ret			;5236
entre_diez:
	push bc			;5237
	ld a,(de)			;5238
	ld c,000h		;5239
	ld b,00ah		;523b
entre_diez_resta:
	sub b			;523d
	inc c			;523e
	jr nc,entre_diez_resta		;523f
	add a,00ah		;5241   ; una de mas
	dec c			;5243
	ld (hl),c			;5244
	pop bc			;5245
	ld (bc),a			;5246
	ret			;5247
prepara_moviles:		; Dibujos, cuentas y marcas de los seis, como al empezar un nivel
	ld a,008h		;5248   ; corriendo a la derecha
	ld (0e808h),a		;524a   ; su dibujo corriendo a la derecha
	ld b,005h		;524d
	ld hl,0e838h		;524f   ; el dibujo de cada guardia corriendo a la derecha
prepara_derecha:
	ld (hl),a			;5252
	inc hl			;5253
	djnz prepara_derecha		;5254
	ld a,014h		;5256   ; corriendo a la izquierda
	ld (0e809h),a		;5258   ; su dibujo corriendo a la izquierda
	ld b,005h		;525b
	ld hl,0e83dh		;525d   ; el dibujo de cada guardia corriendo a la izquierda
prepara_izquierda:
	ld (hl),a			;5260
	inc hl			;5261
	djnz prepara_izquierda		;5262
	ld a,020h		;5264   ; colgado, a la derecha
	ld (0e80ah),a		;5266   ; su dibujo colgado, a la derecha
	ld b,005h		;5269
	ld hl,0e842h		;526b   ; el dibujo de cada guardia colgado, a la derecha
prepara_cuelga_derecha:
	ld (hl),a			;526e
	inc hl			;526f
	djnz prepara_cuelga_derecha		;5270
	ld a,02ch		;5272   ; colgado, a la izquierda
	ld (0e80bh),a		;5274   ; su dibujo colgado, a la izquierda
	ld b,005h		;5277
	ld hl,0e847h		;5279   ; el dibujo de cada guardia colgado, a la izquierda
prepara_cuelga_izquierda:
	ld (hl),a			;527c
	inc hl			;527d
	djnz prepara_cuelga_izquierda		;527e
	ld a,038h		;5280   ; en la escalera
	ld (0e807h),a		;5282   ; su dibujo en la escalera
	ld b,005h		;5285
	ld hl,0e833h		;5287   ; el dibujo de cada guardia en la escalera
prepara_escalera:
	ld (hl),a			;528a
	inc hl			;528b
	djnz prepara_escalera		;528c
	ld a,008h		;528e
	ld (0e806h),a		;5290   ; el dibujo del corredor
	ld a,014h		;5293   ; los guardias miran a la izquierda
	ld (0e82eh),a		;5295   ; el dibujo de cada guardia
	ld (0e82fh),a		;5298   ; el dibujo del segundo guardia
	ld (0e830h),a		;529b   ; el dibujo del tercero
	ld (0e831h),a		;529e   ; el dibujo del cuarto
	ld (0e832h),a		;52a1   ; el dibujo del quinto
	xor a			;52a4
	ld (0e91bh),a		;52a5   ; hay un guardia debajo del corredor, a cero
	ld (0e8a6h),a		;52a8   ; las vueltas que faltan para poder agarrarse a una cuerda
	ld (0e8a7h),a		;52ab   ; viene cayendo
	ld (0e725h),a		;52ae   ; nadie lleva lingotes
	ld (0e726h),a		;52b1   ; el lingote del primer guardia
	ld (0e727h),a		;52b4   ; el del segundo
	ld (0e728h),a		;52b7   ; el del tercero
	ld (0e729h),a		;52ba   ; el del cuarto
	ld (0e72ah),a		;52bd   ; el del quinto
	ld (0e720h),a		;52c0   ; nadie esta apareciendo
	ld (0e721h),a		;52c3   ; lo que falta al segundo guardia para aparecer
	ld (0e722h),a		;52c6   ; lo que falta al tercero para aparecer
	ld (0e723h),a		;52c9   ; lo que falta al cuarto para aparecer
	ld (0e724h),a		;52cc   ; lo que falta al quinto para aparecer
	ld b,005h		;52cf   ; la ultima orden de cada guardia
	ld hl,0e711h		;52d1   ; la ultima orden de cada guardia
prepara_ordenes:
	ld (hl),a			;52d4
	inc hl			;52d5
	djnz prepara_ordenes		;52d6
	ld (0e8aah),a		;52d8   ; nada a medio cavar
	ld (0e8a0h),a		;52db   ; que se cava: 1 a la derecha, 2 a la izquierda
	call esconde_sprites		;52de
	ld a,0b0h		;52e1   ; la X de los guardias que no hay, lejos
	ld (0e812h),a		;52e3   ; la Y del segundo guardia
	ld (0e814h),a		;52e6   ; la Y del tercero
	ld (0e816h),a		;52e9   ; la Y del cuarto
	ld (0e818h),a		;52ec   ; la Y del quinto
	ret			;52ef
esconde_sprites:
	ld hl,03b00h		;52f0   ; la tabla de atributos
	ld a,0d0h		;52f3   ; Y = 208: el VDP deja de pintar sprites ahi
	ld b,01eh		;52f5
esconde_sprites_uno:
	call escribe_vram		;52f7   ; HL no avanza: escribe treinta veces en el primero, que es el que basta
	djnz esconde_sprites_uno		;52fa
	ld a,0d0h		;52fc
	ld (0e84ch),a		;52fe   ; y las copias de los guardias y del corredor
	ld (0e84eh),a		;5301   ; la Y del sprite del segundo
	ld (0e850h),a		;5304   ; la Y del sprite del tercero
	ld (0e852h),a		;5307   ; la Y del sprite del cuarto
	ld (0e854h),a		;530a   ; la Y del sprite del quinto
	ld (0e80ch),a		;530d   ; la Y del primer sprite
	ret			;5310
borra_zona_nivel:		; Las 640 primeras casillas de la tabla de nombres, a la loseta 0
	xor a			;5311
	ld hl,03800h		;5312
	ld bc,00280h		;5315
	call 00056h		;5318   ; BIOS FILVRM - Fills VRAM with value
	ret			;531b
borra_dibujos:		; Los 6.144 bytes de dibujos, a cero
	xor a			;531c
	ld hl,00000h		;531d
	ld bc,01800h		;5320
	call 00056h		;5323   ; BIOS FILVRM - Fills VRAM with value
	ret			;5326
monta_nivel:
	call prepara_moviles		;5327
	call carga_nivel		;532a   ; del cartucho al mapa
	call dibuja_nivel		;532d   ; del mapa a la pantalla
	call vidas_y_nivel		;5330
	call sitio_en_pantalla		;5333   ; los puntos de cada movil
	ld a,001h		;5336   ; que la interrupcion ponga los sprites
	ld (0e8a4h),a		;5338   ; los avisos entre el juego y la interrupcion
	ret			;533b

; ----------------------------------------------------------------------
; ===== LA ESPIRAL ===== El nivel ya esta dibujado, pero la tabla de nombres apunta toda a la loseta 0. Se destapa (o se tapa) casilla a casilla, en espiral desde el centro
; ----------------------------------------------------------------------
abre_espiral:
	call sin_interrupcion		;533c   ; que la interrupcion no toque el VDP mientras tanto
	call sin_sprites		;533f   ; sin sprites
	ld hl,0394fh		;5342   ; la casilla del centro
	ld b,001h		;5345
	ld a,l			;5347
	call 0004dh		;5348   ; BIOS WRTVRM - Writes data in VRAM
abre_espiral_vuelta:
	push bc			;534b
abre_espiral_derecha:
	inc hl			;534c   ; una casilla a la derecha
	call destapa		;534d   ; la destapa
	call espera_espiral		;5350   ; y espera un poco
	djnz abre_espiral_derecha		;5353
	pop bc			;5355
	push bc			;5356
abre_espiral_abajo:
	ld de,00020h		;5357
	add hl,de			;535a   ; una fila abajo
	call destapa		;535b   ; la destapa
	call espera_espiral		;535e
	djnz abre_espiral_abajo		;5361
	pop bc			;5363   ; cada dos lados, una casilla mas largo
	inc b			;5364
	push bc			;5365
abre_espiral_izquierda:
	dec hl			;5366   ; una casilla a la izquierda
	call destapa		;5367   ; la destapa
	call espera_espiral		;536a   ; y espera un poco
	djnz abre_espiral_izquierda		;536d
	pop bc			;536f
	push bc			;5370
abre_espiral_arriba:
	ld de,00020h		;5371
	and a			;5374
	sbc hl,de		;5375   ; una fila arriba
	call destapa		;5377   ; la destapa
	call espera_espiral		;537a
	djnz abre_espiral_arriba		;537d
	pop bc			;537f
	inc b			;5380
	ld a,01eh		;5381   ; treinta de lado
	cp b			;5383
	jr nc,abre_espiral_vuelta		;5384
	call con_interrupcion		;5386   ; ya puede entrar la interrupcion
	ret			;5389
cierra_espiral:		; El camino contrario, de fuera adentro
	call sin_interrupcion		;538a   ; que la interrupcion no toque el VDP mientras tanto
	call sin_sprites		;538d
	ld de,00020h		;5390
	ld hl,03740h		;5393   ; empieza por encima de la pantalla
	ld b,01eh		;5396   ; treinta de lado
cierra_espiral_vuelta:
	push bc			;5398
cierra_espiral_abajo:
	ld de,00020h		;5399   ; una fila abajo
	add hl,de			;539c
	call tapa		;539d   ; la tapa
	call espera_espiral		;53a0   ; y espera un poco
	djnz cierra_espiral_abajo		;53a3
	pop bc			;53a5
	push bc			;53a6
cierra_espiral_derecha:
	inc hl			;53a7   ; una casilla a la derecha
	call tapa		;53a8   ; la tapa
	call espera_espiral		;53ab   ; y espera un poco
	djnz cierra_espiral_derecha		;53ae
	pop bc			;53b0
	dec b			;53b1
	push bc			;53b2
cierra_espiral_arriba:
	ld de,00020h		;53b3
	and a			;53b6
	sbc hl,de		;53b7   ; una fila arriba
	call tapa		;53b9   ; la tapa
	call espera_espiral		;53bc
	djnz cierra_espiral_arriba		;53bf
	pop bc			;53c1
	push bc			;53c2
cierra_espiral_izquierda:
	dec hl			;53c3   ; una casilla a la izquierda
	xor a			;53c4
	call tapa		;53c5   ; la tapa
	call espera_espiral		;53c8   ; y espera un poco
	djnz cierra_espiral_izquierda		;53cb
	pop bc			;53cd
	dec b			;53ce
	jp nz,cierra_espiral_vuelta		;53cf
	ret			;53d2
destapa:		; Pone en HL la loseta que le toca, si cae dentro del nivel
	push hl			;53d3
	ld de,03800h		;53d4   ; por encima de la pantalla: nada
	and a			;53d7
	sbc hl,de		;53d8
	jr c,destapa_fin		;53da
	pop hl			;53dc
	push hl			;53dd
	ld de,03a80h		;53de   ; por debajo del nivel: nada
	and a			;53e1
	sbc hl,de		;53e2
	jr nc,destapa_fin		;53e4
	pop hl			;53e6
	ld a,l			;53e7   ; la loseta lleva el numero de su casilla
	call 0004dh		;53e8   ; BIOS WRTVRM - Writes data in VRAM
	push hl			;53eb
	call espera_espiral		;53ec
destapa_fin:
	pop hl			;53ef
	ret			;53f0
tapa:
	push hl			;53f1
	ld de,03800h		;53f2   ; por encima de la pantalla: nada
	and a			;53f5
	sbc hl,de		;53f6
	jr c,tapa_fin		;53f8
	pop hl			;53fa
	push hl			;53fb
	ld de,03a80h		;53fc   ; por debajo del nivel: nada
	and a			;53ff
	sbc hl,de		;5400
	jr nc,tapa_fin		;5402
	pop hl			;5404
	xor a			;5405   ; la loseta 0, que esta vacia
	call 0004dh		;5406   ; BIOS WRTVRM - Writes data in VRAM
	push hl			;5409
	call espera_espiral		;540a
tapa_fin:
	pop hl			;540d
	ret			;540e
espera_espiral:		; Pierde tiempo: tanto mas cuanto mas larga es la vuelta que falta
	push bc			;540f   ; el lado de la vuelta, por cuatro
	rl b		;5410
	rl b		;5412
espera_espiral_1:
	inc b			;5414
	push bc			;5415
espera_espiral_2:
	inc b			;5416
	push bc			;5417
espera_espiral_3:
	inc b			;5418   ; hasta que de la vuelta a 256
	jr nz,espera_espiral_3		;5419
	pop bc			;541b
	jr nz,espera_espiral_2		;541c   ; y lo mismo la de fuera
	pop bc			;541e
	jr nz,espera_espiral_1		;541f
	pop bc			;5421   ; el lado, intacto
	ret			;5422

; ----------------------------------------------------------------------
; ===== DONDE VUELVE UN GUARDIA =====
; ----------------------------------------------------------------------
columna_libre:		; Una columna al azar entre las libres de la primera fila que tenga alguna. A la columna, C la fila
	call columnas_libres		;5423
	ld a,r		;5426   ; el registro R: el azar del juego
columna_libre_resto:
	cp d			;5428   ; el resto de dividir entre las que hay
	jr c,columna_libre_elige		;5429
	sub d			;542b
	jr columna_libre_resto		;542c
columna_libre_elige:
	ld hl,0e900h		;542e   ; la lista de columnas libres
	add a,l			;5431
	ld l,a			;5432
	ld a,(hl)			;5433
	ld hl,0e91eh		;5434   ; la fila en la que aparece el ultimo guardia aplastado
	ld (hl),c			;5437   ; la fila, para que otro guardia no salga encima
	ret			;5438
columnas_libres:		; La lista de E900: las columnas vacias de la fila 1, o de la 2 si no hay, y asi
	ld hl,0e900h		;5439   ; la lista de columnas libres
	ld (0e91ch),hl		;543c   ; por donde va la lista de columnas libres
	ld hl,0e422h		;543f   ; fila 1, columna 2
	ld de,00000h		;5442
	ld c,001h		;5445
columnas_libres_fila:
	ld b,002h		;5447   ; desde la columna 2
columnas_libres_una:
	ld a,(hl)			;5449
	and a			;544a
	call z,columna_vale		;544b   ; solo si hay aire
	inc b			;544e
	inc hl			;544f
	ld a,01eh		;5450   ; hasta la columna 29
	cp b			;5452
	jr nz,columnas_libres_una		;5453
	inc hl			;5455
	inc hl			;5456
	inc hl			;5457
	inc hl			;5458
	ld a,d			;5459   ; hay alguna en esta fila?
	and a			;545a
	ret nz			;545b   ; con una basta
	inc c			;545c
	jr columnas_libres_fila		;545d
columna_vale:
	push hl			;545f
	jr columna_vale_mira		;5460   ; una escalera escondida tambien es aire en el mapa: hay que mirar la lista
columna_vale_si:
	ld hl,(0e91ch)		;5462   ; por donde va la lista de columnas libres
	ld (hl),b			;5465   ; a la lista. Con mas de 16 columnas pisa E910, las teclas, que se leen de nuevo en cada vuelta. Ningun nivel pasa de 26
	inc hl			;5466
	ld (0e91ch),hl		;5467   ; por donde va la lista de columnas libres
	inc d			;546a
columna_vale_no:
	pop hl			;546b
	ret			;546c
columna_vale_mira:
	ld a,(0e871h)		;546d   ; lo que ocupa la lista de escaleras escondidas
	and a			;5470   ; no hay ninguna escondida
	jr z,columna_vale_si		;5471
	srl a		;5473
	ld e,a			;5475
	ld hl,0e000h		;5476   ; fila y columna de cada una
columna_vale_escalera:
	ld a,(hl)			;5479
	cp c			;547a   ; en esta fila?
	jr z,columna_vale_columna		;547b
	inc hl			;547d
columna_vale_otra:
	inc hl			;547e
	dec e			;547f
	jr nz,columna_vale_escalera		;5480
	jr columna_vale_si		;5482
columna_vale_columna:
	inc hl			;5484
	ld a,(hl)			;5485
	cp b			;5486   ; y en esta columna?
	jr z,columna_vale_no		;5487   ; ahi hay una escalera escondida: no vale
	jr columna_vale_otra		;5489

; ----------------------------------------------------------------------
; ===== EL ROTULO DE GAME OVER ===== Una placa que gira, en doce pasos. Cada paso es una rutina de once bytes; E8E4 lleva la direccion de la que toca y avanza de once en once
; ----------------------------------------------------------------------
rotulo_paso:		; Lo llama la interrupcion mientras E8A8 no es cero
	call sin_sprites		;548b
	ld a,(0e875h)		;548e   ; un paso cada seis cuadros
	and a			;5491
	ret nz			;5492
rotulo_salta:
	ld hl,(0e8e4h)		;5493   ; la rutina de este paso
	jp (hl)			;5496
rotulo_0:
	push hl			;5497
	ld hl,07173h		;5498   ; aplastado: la placa ya se inclina
	call rotulo_pinta		;549b
	pop hl			;549e
	jp rotulo_siguiente		;549f
rotulo_1:
	push hl			;54a2
	ld hl,07187h		;54a3   ; casi de canto: solo se ve una linea de puntos
	call rotulo_pinta		;54a6
	pop hl			;54a9
	jp rotulo_siguiente		;54aa
rotulo_2:
	push hl			;54ad
	ld hl,0719bh		;54ae   ; de canto
	call rotulo_pinta		;54b1
	pop hl			;54b4
	jp rotulo_siguiente		;54b5
rotulo_3:
	push hl			;54b8
	ld hl,07187h		;54b9   ; casi de canto
	call rotulo_pinta		;54bc
	pop hl			;54bf
	jp rotulo_siguiente		;54c0
rotulo_4:
	push hl			;54c3
	ld hl,071afh		;54c4   ; boca abajo, inclinada
	call rotulo_pinta		;54c7
	pop hl			;54ca
	jp rotulo_siguiente		;54cb
rotulo_5:
	push hl			;54ce
	ld hl,071c3h		;54cf   ; boca abajo, de frente
	call rotulo_pinta		;54d2
	pop hl			;54d5
	jp rotulo_siguiente		;54d6
rotulo_6:
	push hl			;54d9
	ld hl,071afh		;54da   ; boca abajo, inclinada
	call rotulo_pinta		;54dd
	pop hl			;54e0
	jp rotulo_siguiente		;54e1
rotulo_7:
	push hl			;54e4
	ld hl,07187h		;54e5   ; casi de canto
	call rotulo_pinta		;54e8
	pop hl			;54eb
	jp rotulo_siguiente		;54ec
rotulo_8:
	push hl			;54ef
	ld hl,0719bh		;54f0   ; de canto
	call rotulo_pinta		;54f3
	pop hl			;54f6
	jp rotulo_siguiente		;54f7
rotulo_9:
	push hl			;54fa
	ld hl,07187h		;54fb   ; casi de canto
	call rotulo_pinta		;54fe
	pop hl			;5501
	jp rotulo_siguiente		;5502
rotulo_10:
	push hl			;5505
	ld hl,07173h		;5506   ; del derecho, inclinada
	call rotulo_pinta		;5509
	pop hl			;550c
	jp rotulo_siguiente		;550d
rotulo_11:
	push hl			;5510
	ld hl,0715fh		;5511   ; del derecho y de frente
	call rotulo_pinta		;5514
	pop hl			;5517
	jp rotulo_siguiente		;5518
rotulo_siguiente:
	push hl			;551b
	call algo_apretado		;551c   ; cualquier tecla o boton
	ld hl,03fffh		;551f   ; nada apretado
	xor a			;5522
	sbc hl,de		;5523
	jr z,rotulo_siguiente_ya		;5525   ; sigue girando
	ld a,001h		;5527   ; apretado: es la ultima vuelta
	ld (0e8e6h),a		;5529   ; las vueltas que le quedan al rotulo
	ld hl,0008ch		;552c   ; esto no llega a servir: 5537 escribe encima del mismo sitio
	ld (0e8e4h),hl		;552f   ; el paso del rotulo
rotulo_siguiente_ya:
	pop hl			;5532
	ld de,0000bh		;5533   ; la rutina siguiente, once bytes mas alla
	add hl,de			;5536
	ld (0e8e4h),hl		;5537   ; el paso del rotulo
	ld hl,rotulo_salta		;553a
	ld de,00084h		;553d   ; doce rutinas de once
	add hl,de			;5540
	ex de,hl			;5541
	ld hl,(0e8e4h)		;5542   ; el paso del rotulo
	and a			;5545
	sbc hl,de		;5546
	ret c			;5548   ; todavia quedan pasos
	ld hl,rotulo_0		;5549   ; otra vuelta
	ld (0e8e4h),hl		;554c   ; el paso del rotulo
	ld a,(0e8e6h)		;554f   ; las vueltas que le quedan al rotulo
	dec a			;5552   ; una menos
	ld (0e8e6h),a		;5553   ; las vueltas que le quedan al rotulo
	ret nz			;5556
	ld (0e8a8h),a		;5557   ; 0: el rotulo ha acabado
	res 0,a		;555a
	ld a,(0e8a8h)		;555c   ; el rotulo de GAME OVER esta puesto
	ld a,009h		;555f
	ld (0e8e6h),a		;5561   ; las vueltas que le quedan al rotulo
	ret			;5564
rotulo_pinta:		; Dos filas de diez losetas en el centro de la pantalla
	ld a,00ah		;5565
	ld d,00bh		;5567   ; desde la columna 11
	add a,d			;5569
	ld (0e86eh),a		;556a   ; la columna en la que se para
	ld e,007h		;556d   ; fila 7
	push hl			;556f
	call pinta_hasta		;5570
	pop hl			;5573
	ld de,0000ah		;5574   ; las diez de debajo
	add hl,de			;5577
	ld a,00ah		;5578
	ld d,00bh		;557a
	add a,d			;557c
	ld (0e86eh),a		;557d   ; la columna en la que se para
	ld e,008h		;5580   ; fila 8
	push hl			;5582
	call pinta_hasta		;5583
	pop hl			;5586
	ret			;5587

; ----------------------------------------------------------------------
; ===== LA PORTADA Y LA DEMOSTRACION =====
; ----------------------------------------------------------------------
algo_apretado:		; D, el mando; E, la primera fila del teclado que no este quieta (FF si lo estan todas)
	ld a,00fh		;5588
	ld e,08fh		;558a
	call 00093h		;558c   ; BIOS WRTPSG - Writes data to PSG-register
	ld a,00eh		;558f
	call 00096h		;5591   ; BIOS RDPSG - Reads value from PSG-register
	and 03fh		;5594
	ld d,a			;5596
	ld b,009h		;5597   ; las diez filas
algo_apretado_fila:
	ld a,b			;5599
	call 00141h		;559a   ; BIOS SNSMAT - Returns the value of the specified line from the keyboard matrix
	cp 0ffh		;559d
	jr nz,algo_apretado_fin		;559f
	dec b			;55a1
	jp p,algo_apretado_fila		;55a2
algo_apretado_fin:
	ld e,a			;55a5
	ret			;55a6
ensenia_portada:		; HL, a donde ir si nadie toca nada
	push hl			;55a7
	ld bc,08201h		;55a8   ; pantalla apagada
	call 00047h		;55ab   ; BIOS WRTVDP - Writes data in the VDP-register
	ld a,0d0h		;55ae
	ld hl,03b00h		;55b0
	call escribe_vram		;55b3
	call borra_dibujos		;55b6
	ld a,084h		;55b9   ; sin sprites ni marcador
	ld (0e8a4h),a		;55bb   ; los avisos entre el juego y la interrupcion
	call portada_dibuja		;55be   ; el titulo y las licencias
	call nombres_seguidos		;55c1   ; las losetas en orden
	call con_interrupcion		;55c4   ; ya puede entrar la interrupcion
	ei			;55c7
	xor a			;55c8
	ld (0e860h),a		;55c9   ; a contar cuadros
portada_espera:
	call algo_apretado		;55cc
	ld a,03fh		;55cf   ; el mando, quieto
	cp d			;55d1
	jr nz,portada_empieza		;55d2
	ld a,0ffh		;55d4   ; y el teclado
	cp e			;55d6
	jr nz,portada_empieza		;55d7
	halt			;55d9
	ld a,(0e860h)		;55da   ; la cuenta de cuadros
	cp 0e6h		;55dd   ; 230 cuadros: menos de cuatro segundos
	jr c,portada_espera		;55df
	pop hl			;55e1
	jp (hl)			;55e2   ; a la demostracion
portada_empieza:
	pop hl			;55e3
	jp partida		;55e4   ; a pedir la clave
demo_monta:		; Monta el nivel 61 y juega con la lista de mandos en vez de con el mando
	call siempre_42		;55e7   ; devuelve siempre 42: la pregunta siguiente no falla nunca
	cp 042h		;55ea
	jp nz,portada		;55ec
	di			;55ef
	ld bc,08201h		;55f0   ; pantalla apagada
	call 00047h		;55f3   ; BIOS WRTVDP - Writes data in the VDP-register
	call borra_zona_nivel		;55f6
	call rotulos		;55f9
	call vidas_y_nivel		;55fc
	ld hl,0e600h		;55ff   ; los agujeros abiertos, olvidados
	ld b,07fh		;5602
	xor a			;5604   ; un cero en cada sitio
demo_monta_borra:
	ld (hl),a			;5605
	inc hl			;5606
	djnz demo_monta_borra		;5607
	xor a			;5609
	ld (0e91ah),a		;560a   ; se escribe y no se lee, a cero
	ld de,00000h		;560d
	call suma_puntos		;5610
	call pinta_puntos		;5613
	ld a,001h		;5616   ; dos cuadros por vuelta: la demostracion va mas deprisa que la partida
	ld (0e861h),a		;5618   ; los cuadros que dura una vuelta, menos uno
	call monta_nivel		;561b
	call 00044h		;561e   ; BIOS ENASCR - Displays the screen
	call sin_interrupcion		;5621   ; que la interrupcion no toque el VDP mientras tanto
	call abre_espiral		;5624
	call sprites		;5627
	call con_interrupcion		;562a   ; ya puede entrar la interrupcion
	ei			;562d
	ld hl,demo_con_mandos		;562e   ; tras mover o sostenerse
	ld (0e94ch),hl		;5631   ; a donde seguir si no se cae
	ld hl,demo_lo_demas		;5634   ; tras caer
	ld (0e94eh),hl		;5637   ; a donde seguir si se cae
demo_vuelta:
	ld b,008h		;563a
	call algo_apretado		;563c   ; el mando
	ld a,03fh		;563f   ; nada en el mando
	cp d			;5641
	jp nz,partida		;5642   ; algo se ha apretado: a pedir la clave
	ld a,0ffh		;5645   ; ni en el teclado
	cp e			;5647
	jp nz,partida		;5648
	call casilla_corredor		;564b   ; lo mismo que en la partida
	jp gravedad		;564e
demo_con_mandos:
	call mueve_corredor		;5651
	call demo_mando		;5654   ; el mando siguiente, para la vuelta que viene
demo_lo_demas:
	call casilla_guardias		;5657
	call mueve_guardias		;565a
	call cierra_agujeros		;565d
	ld a,(0e941h)		;5660   ; los lingotes que quedan (solo mira el byte bajo)
	and a			;5663
	call z,salen_escaleras		;5664
	cp 0ffh		;5667
	jr nz,demo_espera		;5669
	ld a,(0e802h)		;566b   ; fila 0: nivel hecho
	and a			;566e
	jr nz,demo_espera		;566f
	ld a,(0e804h)		;5671   ; su punto de alto dentro de la casilla (5 es el centro)
	cp 006h		;5674
	jp c,demo_pasa_nivel		;5676   ; suma los puntos y se acaba. No mira si el corredor muere: en la demostracion no pasa
demo_espera:
	ld hl,0e8a4h		;5679   ; los avisos entre el juego y la interrupcion
	set 0,(hl)		;567c
demo_espera_ya:
	bit 0,(hl)		;567e
	jr nz,demo_espera_ya		;5680
	jp demo_vuelta		;5682

; ----------------------------------------------------------------------
; La lista son parejas (mando, vueltas). El mando es el byte que daria el mando de juego; si vale 1 o 2 no es una direccion, sino cavar a la derecha o a la izquierda
; ----------------------------------------------------------------------
demo_mando:
	ld a,(0e9f5h)		;5685   ; las vueltas que le quedan al mando de la demostracion
	dec a			;5688   ; todavia dura el de antes
	ld (0e9f5h),a		;5689   ; las vueltas que le quedan al mando de la demostracion
	ret nz			;568c
	ld hl,(0e93fh)		;568d   ; por donde va la lista de mandos
	ld c,(hl)			;5690   ; el mando
	inc hl			;5691
	ld a,(hl)			;5692   ; y cuantas vueltas
	inc hl			;5693
	ld (0e9f5h),a		;5694   ; las vueltas que le quedan al mando de la demostracion
	ld (0e93fh),hl		;5697   ; por donde va la lista de mandos
	ld a,c			;569a
	cp 001h		;569b
	jr z,demo_mando_cava		;569d
	cp 002h		;569f
	jr z,demo_mando_cava		;56a1
	xor a			;56a3
demo_mando_cava:
	ld (0e8a0h),a		;56a4   ; que se cava: 1 a la derecha, 2 a la izquierda, a cero
	ld a,c			;56a7
	ld (0e8a1h),a		;56a8   ; los contactos del mando (0, apretado)
	ret			;56ab

; ----------------------------------------------------------------------
; DATOS demo_lista: Los 117 mandos de la demostracion: 7E arriba, 7D abajo, 7B
;   izquierda, 77 derecha, 7A arriba e izquierda, 7F quieto, 1 cavar a la
;   derecha, 2 cavar a la izquierda
;   0x56ac..0x5796  (234 bytes)
DATA_demo_lista:
	defb 001h,00ch,077h,020h,07eh,020h,077h,026h,07bh,018h,002h,00ch,079h,010h,001h,014h	; 56ac  ..w ~ w&{...y...
	defb 07dh,004h,001h,014h,07dh,013h,07bh,008h,002h,00ch,077h,00ch,07dh,020h,07eh,014h	; 56bc  }...}.{...w.} ~.
	defb 001h,014h,07eh,020h,077h,004h,001h,014h,077h,010h,07bh,020h,07eh,070h,077h,028h	; 56cc  ..~ w...w.{ ~pw(
	defb 001h,010h,07bh,004h,001h,00ah,07bh,008h,077h,010h,001h,010h,07bh,004h,001h,00ah	; 56dc  ..{...{.w...{...
	defb 07bh,008h,077h,00ch,001h,010h,07bh,004h,001h,00ah,07bh,008h,077h,00ch,001h,010h	; 56ec  {.w...{...{.w...
	defb 07bh,004h,001h,00ah,07bh,008h,077h,00ch,001h,010h,07bh,004h,001h,00ah,07bh,008h	; 56fc  {...{.w...{...{.
	defb 077h,00ch,001h,010h,07bh,004h,001h,00ah,07bh,008h,077h,007h,001h,00ah,07bh,020h	; 570c  w...{...{.w...{ 
	defb 077h,004h,07dh,060h,077h,004h,07bh,008h,002h,00ah,077h,008h,002h,00ah,077h,004h	; 571c  w.}`w.{...w...w.
	defb 002h,00ah,07eh,0f0h,07bh,00ch,001h,00ah,07dh,004h,001h,00ah,077h,010h,07eh,004h	; 572c  ..~.{...}...w.~.
	defb 077h,004h,07eh,080h,07ah,028h,07bh,014h,002h,00ah,077h,004h,002h,00ah,077h,004h	; 573c  w.~.z({...w...w.
	defb 002h,00ah,07bh,008h,001h,00ah,07dh,004h,001h,00ah,07eh,004h,07bh,004h,077h,018h	; 574c  ..{...}...~.{.w.
	defb 07eh,060h,07bh,023h,07eh,004h,002h,00ah,07bh,02ch,077h,004h,002h,00ah,07bh,004h	; 575c  ~`{#~...{,w...{.
	defb 077h,023h,07eh,010h,077h,008h,07eh,040h,002h,00ah,07dh,004h,001h,00ah,077h,00ch	; 576c  w#~.w.~@..}...w.
	defb 07eh,004h,077h,01ch,07bh,00ch,07eh,004h,07bh,01ch,07eh,010h,077h,00ch,07eh,010h	; 577c  ~.w.{.~.{.~.w.~.
	defb 077h,008h,07eh,01ch,077h,014h,07eh,030h,07fh,0ffh	; 578c  w.~.w.~0..

; ----------------------------------------------------------------------
; DATOS demo_lista_fin: Dos ceros
;   0x5796..0x5798  (2 bytes)
DATA_demo_lista_fin:
	defb 000h,000h	; 5796

; ======================================================================
; CODIGO 0x5798..0x5950  (440 bytes)
; ======================================================================



; ----------------------------------------------------------------------
; ===== LA CLAVE ===== Ocho letras. Las que no se escriben son 40, el hueco. Sin clave, o con una que no esta en la lista, se empieza en el nivel 1
; ----------------------------------------------------------------------
pide_clave:
	ld hl,0e8a4h		;5798   ; los avisos entre el juego y la interrupcion
	set 7,(hl)		;579b   ; sin sprites
	set 2,(hl)		;579d   ; sin marcador
	call sin_interrupcion		;579f   ; que la interrupcion no toque el VDP mientras tanto
	ld a,0d0h		;57a2
	ld hl,03b00h		;57a4
	call escribe_vram		;57a7
	call borra_dibujos		;57aa   ; los dibujos, a cero
	ld de,00905h		;57ad   ; columna 9, fila 5
	ld hl,05950h		;57b0   ; "INPUT PASSWORD"
	call texto		;57b3
	ld de,00c0ah		;57b6   ; columna 12, fila 10
	ld hl,0595fh		;57b9   ; ocho huecos subrayados
	call texto		;57bc
	call borra_nombre		;57bf   ; las ocho letras, a 40
	call con_interrupcion		;57c2   ; ya puede entrar la interrupcion
	ld a,040h		;57c5   ; la letra del cursor
	ld (0e9f1h),a		;57c7   ; la letra del cursor
	ld a,009h		;57ca   ; el cursor, en la fila 9
	ld (0e945h),a		;57cc   ; la fila del cursor
	ld a,00ch		;57cf   ; columna 12
	ld (0e944h),a		;57d1   ; la columna del cursor
	ld hl,0e9eah		;57d4   ; bit 7: ahora se ve la letra
	res 7,(hl)		;57d7
	ld a,00fh		;57d9   ; quince cuadros para el primer parpadeo
	ld (0e9ebh),a		;57db   ; los cuadros que faltan para el parpadeo
	ld hl,0e9e0h		;57de   ; la primera letra
	ld (0e9ech),hl		;57e1   ; que letra es la del cursor
	call suelta_espacio		;57e4   ; que suelten el espacio
	call con_interrupcion		;57e7   ; ya puede entrar la interrupcion
pide_clave_vuelta:
	halt			;57ea
	call lee_mandos_clave		;57eb   ; mandos
	call letra_teclado		;57ee   ; letras del teclado
	call mueve_letra		;57f1   ; cursores: arriba y abajo cambian la letra, a los lados se mueve
	call parpadea_letra		;57f4   ; el parpadeo
	ld a,(0e9f7h)		;57f7   ; los mandos (0, apretado)
	and 0b0h		;57fa   ; la X, la Z o el espacio
	cp 0b0h		;57fc
	jr z,pide_clave_vuelta		;57fe
	ld hl,(0e9ech)		;5800   ; la letra que hubiera a medias
	ld a,(0e9f1h)		;5803   ; la letra del cursor
	ld (hl),a			;5806
	call letra_fija		;5807
	call suelta_teclas		;580a
	call busca_clave		;580d   ; la clave es de algun nivel?
	ret			;5810
parpadea_letra:		; La letra del cursor, unos cuadros si y otros no
	ld hl,0e9ebh		;5811   ; cuenta atras
	dec (hl)			;5814
	ret nz			;5815
	res 6,(hl)		;5816
	ld (hl),00ah		;5818   ; cada diez cuadros
	ld hl,0e9eah		;581a   ; bit 7: ahora se ve la letra
	ld a,(hl)			;581d
	xor 080h		;581e   ; ahora si, ahora no
	ld (hl),a			;5820
	ld a,(0e9f1h)		;5821   ; la letra del cursor
	bit 7,(hl)		;5824
	jr nz,parpadea_letra_pon		;5826
	ld a,03dh		;5828   ; un cuadro negro
parpadea_letra_pon:
	push af			;582a
	ld a,(0e944h)		;582b   ; la columna del cursor
	ld d,a			;582e
	ld a,(0e945h)		;582f   ; la fila del cursor
	ld e,a			;5832
	pop af			;5833
	call loseta		;5834
	ret			;5837
letra_fija:		; La letra A, donde esta el cursor
	push af			;5838
	ld a,(0e944h)		;5839   ; la columna del cursor
	ld d,a			;583c
	ld a,(0e945h)		;583d   ; la fila del cursor
	ld e,a			;5840
	pop af			;5841
	call loseta		;5842
	ret			;5845
suelta_espacio:
	call con_interrupcion		;5846   ; ya puede entrar la interrupcion
	halt			;5849
	ld a,008h		;584a
	call 00141h		;584c   ; BIOS SNSMAT - Returns the value of the specified line from the keyboard matrix
	bit 0,a		;584f   ; el espacio
	jr z,suelta_espacio		;5851
	ret			;5853
mueve_letra:
	ld hl,0e9eah		;5854   ; bit 7: ahora se ve la letra
	ld a,(0e9f7h)		;5857   ; los mandos (0, apretado)
	bit 6,a		;585a   ; borrar: la letra pasa a hueco y el cursor avanza
	jr nz,mueve_letra_arriba		;585c
	ld a,040h		;585e
	jr mueve_letra_pon		;5860
mueve_letra_arriba:
	bit 0,a		;5862   ; arriba
	jr nz,mueve_letra_abajo		;5864
	ld a,(0e9f1h)		;5866   ; la letra del cursor
	inc a			;5869   ; la letra siguiente
	cp 05bh		;586a   ; detras de la Z, el hueco
	jr c,mueve_letra_pon		;586c
	ld a,040h		;586e
mueve_letra_pon:
	ld (0e9f1h),a		;5870   ; la letra del cursor
	call pausa_letra		;5873   ; cinco cuadros de espera
	jr mueve_letra_derecha		;5876
mueve_letra_abajo:
	ld a,(0e9f7h)		;5878   ; los mandos (0, apretado)
	bit 1,a		;587b   ; abajo
	jr nz,mueve_letra_izquierda		;587d
	ld a,(0e9f1h)		;587f   ; la letra del cursor
	dec a			;5882   ; la letra anterior
	cp 040h		;5883
	jp p,mueve_letra_pon_2		;5885
	ld a,05ah		;5888   ; delante del hueco, la Z
mueve_letra_pon_2:
	ld (0e9f1h),a		;588a   ; la letra del cursor
	call pausa_letra		;588d
	jp mueve_letra_derecha		;5890
mueve_letra_izquierda:
	ld a,(0e9f7h)		;5893   ; los mandos (0, apretado)
	bit 2,a		;5896   ; izquierda
	jr nz,mueve_letra_derecha		;5898
	ld a,(0e9f1h)		;589a   ; la letra del cursor
	call letra_fija		;589d
	ld hl,(0e9ech)		;58a0   ; que letra es la del cursor
	ld (hl),a			;58a3   ; la guarda
	ld a,(0e944h)		;58a4   ; la columna del cursor
	dec hl			;58a7   ; un sitio atras
	dec a			;58a8
	cp 00ch		;58a9   ; de la primera pasa a la ultima
	jp p,mueve_letra_ya		;58ab
	ld a,013h		;58ae
	ld hl,0e9e7h		;58b0   ; la ultima letra
mueve_letra_ya:
	ld (0e944h),a		;58b3   ; la columna del cursor
	ld (0e9ech),hl		;58b6   ; que letra es la del cursor
	ld a,(hl)			;58b9   ; la letra que hubiera ahi
	ld (0e9f1h),a		;58ba   ; la letra del cursor
	call pausa_letra		;58bd
	ret			;58c0
mueve_letra_derecha:
	ld a,(0e9f7h)		;58c1   ; los mandos (0, apretado)
	bit 3,a		;58c4   ; derecha
	jr nz,mueve_letra_fin		;58c6
mueve_letra_avanza:
	ld a,(0e9f1h)		;58c8   ; la letra del cursor
	call letra_fija		;58cb
	ld hl,(0e9ech)		;58ce   ; que letra es la del cursor
	ld (hl),a			;58d1   ; la guarda
	ld a,(0e944h)		;58d2   ; la columna del cursor
	inc a			;58d5   ; un sitio adelante
	inc hl			;58d6
	cp 014h		;58d7   ; de la ultima pasa a la primera
	jr c,mueve_letra_ya		;58d9
	ld hl,0e9e0h		;58db   ; las ocho letras escritas
	ld a,00ch		;58de
	jp mueve_letra_ya		;58e0
mueve_letra_fin:
	ret			;58e3
borra_nombre:
	ld hl,0e9e0h		;58e4   ; las ocho letras escritas
	ld de,0e9e1h		;58e7   ; la segunda letra
	ld (hl),040h		;58ea   ; ocho huecos
	ld bc,00008h		;58ec
	ldir		;58ef
	ld (hl),0ffh		;58f1   ; y el FF del final
	ret			;58f3
espera_mandos:		; A cuadros mirando los mandos. No la llama nadie
	ld (0e9f6h),a		;58f4   ; cuantos cuadros
espera_mandos_uno:
	call con_interrupcion		;58f7   ; ya puede entrar la interrupcion
	halt			;58fa
	call lee_mandos_clave		;58fb
	ld a,(0e9f6h)		;58fe   ; los cuadros que faltan
	dec a			;5901
	ld (0e9f6h),a		;5902   ; uno menos
	jr nz,espera_mandos_uno		;5905
	ret			;5907
pausa_letra:
	ld a,005h		;5908   ; cinco cuadros, parpadeando
	ld (0e9f6h),a		;590a   ; los cuadros que faltan
	call con_interrupcion		;590d   ; ya puede entrar la interrupcion
pausa_letra_uno:
	halt			;5910
	call parpadea_letra		;5911
	ld a,(0e9f6h)		;5914   ; los cuadros que faltan
	dec a			;5917
	ld (0e9f6h),a		;5918   ; los cuadros que faltan
	jr nz,pausa_letra_uno		;591b
	ret			;591d
busca_clave:
	ld b,000h		;591e
	ld hl,05aafh		;5920   ; nueve bytes antes de la lista
busca_clave_una:
	push bc			;5923   ; lo escrito
	ld de,0e9e0h		;5924   ; las ocho letras escritas
	ld bc,00009h		;5927   ; cada clave ocupa nueve
	add hl,bc			;592a
	push hl			;592b
	ld c,008h		;592c   ; ocho letras
busca_clave_letra:
	ld a,(de)			;592e
	cp (hl)			;592f
	jr nz,busca_clave_otra		;5930   ; no es esta
	inc hl			;5932
	inc de			;5933
	dec c			;5934
	jr nz,busca_clave_letra		;5935
	pop hl			;5937
	pop bc			;5938
	jr busca_clave_si		;5939
busca_clave_otra:
	pop hl			;593b
	pop bc			;593c
	inc b			;593d
	ld a,b			;593e
	cp 03bh		;593f   ; busca en 59 de las 60: la ultima, TPOZ, no la mira
	jr c,busca_clave_una		;5941
	jr busca_clave_no		;5943
busca_clave_si:
	ld a,b			;5945
	inc a			;5946   ; la primera es la del nivel 2
	inc a			;5947
	jr busca_clave_nivel		;5948
busca_clave_no:
	ld a,001h		;594a   ; desde el principio
busca_clave_nivel:
	ld (0e866h),a		;594c   ; el nivel
	ret			;594f

; ----------------------------------------------------------------------
; DATOS texto_input_password: "INPUT" y, desde 5956, "PASSWORD": el segundo
;   trozo se usa solo cuando ensenia la clave
;   0x5950..0x595f  (15 bytes)
DATA_texto_input_password:
	defb 049h,04eh,050h,055h,054h,000h,050h,041h,053h,053h,057h,04fh,052h,044h,0ffh	; 5950  INPUT.PASSWORD.

; ----------------------------------------------------------------------
; DATOS texto_huecos: Ocho cuerdas (loseta 4), que hacen de raya
;   0x595f..0x5968  (9 bytes)
DATA_texto_huecos:
	defb 004h,004h,004h,004h,004h,004h,004h,004h,0ffh	; 595f  .........

; ----------------------------------------------------------------------
; DATOS texto_vacios: Ocho huecos y su FF. No lo lee nadie
;   0x5968..0x5971  (9 bytes)
DATA_texto_vacios:
	defb 000h,000h,000h,000h,000h,000h,000h,000h,0ffh	; 5968  .........

; ----------------------------------------------------------------------
; DATOS texto_congratulation: "CONGRATULATION", y tres FF de sobra
;   0x5971..0x5983  (18 bytes)
DATA_texto_congratulation:
	defb 043h,04fh,04eh,047h,052h,041h,054h,055h,04ch,041h,054h,049h,04fh,04eh,0ffh,0ffh	; 5971  CONGRATULATION..
	defb 0ffh,0ffh	; 5981

; ----------------------------------------------------------------------
; DATOS texto_input_sobra: "INPUT " que no lee nadie: el final empieza seis
;   letras mas adelante
;   0x5983..0x5989  (6 bytes)
DATA_texto_input_sobra:
	defb 049h,04eh,050h,055h,054h,020h	; 5983

; ----------------------------------------------------------------------
; DATOS texto_your_name: "YOUR NAME"
;   0x5989..0x5993  (10 bytes)
DATA_texto_your_name:
	defb 059h,04fh,055h,052h,05fh,04eh,041h,04dh,045h,0ffh	; 5989  YOUR_NAME.

; ======================================================================
; CODIGO 0x5993..0x59f8  (101 bytes)
; ======================================================================


espera_cuadro:
	call con_interrupcion		;5993   ; ya puede entrar la interrupcion
	ei			;5996
	halt			;5997   ; al siguiente cuadro
	di			;5998
	call sin_interrupcion		;5999   ; que la interrupcion no toque el VDP mientras tanto
	ret			;599c
portada_dibuja:		; Nueve lineas: seis del titulo y las cuatro de licencia
	ld de,00801h		;599d   ; columna 8, fila 1
	ld hl,05a3fh		;59a0
	call texto		;59a3
	ld de,00802h		;59a6   ; fila 2
	ld hl,05a4fh		;59a9
	call texto		;59ac
	ld de,00803h		;59af   ; fila 3
	ld hl,05a5fh		;59b2
	call texto		;59b5
	ld de,00304h		;59b8   ; columna 3, fila 4
	ld hl,05a30h		;59bb
	call texto		;59be
	ld de,00305h		;59c1   ; fila 5
	ld hl,05a14h		;59c4
	call texto		;59c7
	ld de,00306h		;59ca   ; fila 6
	ld hl,059f8h		;59cd
	call texto		;59d0
	ld de,0090ch		;59d3   ; columna 9, fila 12
	ld hl,05a6eh		;59d6   ; "LICENSED FROM"
	call texto		;59d9
	ld de,0040dh		;59dc   ; fila 13
	ld hl,05a7ch		;59df   ; "BRODERBUND SOFTWARE INC."
	call texto		;59e2
	ld de,00a0fh		;59e5   ; fila 15
	ld hl,05a95h		;59e8   ; "COPYRIGHT BY"
	call texto		;59eb
	ld de,00610h		;59ee   ; fila 16
	ld hl,05aa2h		;59f1   ; "DOUG SMITH 1983 1985"
	call texto		;59f4
	ret			;59f7

; ----------------------------------------------------------------------
; DATOS titulo_6: El titulo, de abajo arriba: losetas A0 a FE en su orden,
;   cada linea acabada en FF
;   0x59f8..0x5a14  (28 bytes)
DATA_titulo_6:
	defb 0a0h,0a1h,0a2h,0a3h,0a4h,0a5h,0a6h,0a7h,0a8h,0a9h,0aah,0abh,0ach,0adh,0aeh,0afh	; 59f8  ................
	defb 0b0h,0b1h,0b2h,0b3h,0b4h,0b5h,0b6h,0b7h,0b8h,0b9h,0bah,0ffh	; 5a08  ............

; ----------------------------------------------------------------------
; DATOS titulo_5: La quinta linea
;   0x5a14..0x5a30  (28 bytes)
DATA_titulo_5:
	defb 0bbh,0bch,0bdh,0beh,0bfh,0c0h,0c1h,0c2h,0c3h,0c4h,0c5h,0c6h,0c7h,0c8h,0c9h,0cah	; 5a14  ................
	defb 0cbh,0cch,0cdh,0ceh,0cfh,0d0h,0d1h,0d2h,0d3h,0d4h,0d5h,0ffh	; 5a24  ............

; ----------------------------------------------------------------------
; DATOS titulo_4: La cuarta, donde acaba "Championship" y asoma "Lode Runner"
;   0x5a30..0x5a3f  (15 bytes)
DATA_titulo_4:
	defb 0d6h,0d7h,0d8h,05fh,05fh,05fh,05fh,0d9h,0dah,05fh,05fh,0dbh,0dch,0ddh,0ffh	; 5a30  ...____..__....

; ----------------------------------------------------------------------
; DATOS titulo_1: La primera
;   0x5a3f..0x5a4f  (16 bytes)
DATA_titulo_1:
	defb 0deh,0dfh,0e0h,0e1h,0e2h,0e3h,0e4h,0e5h,0e6h,0e7h,0e8h,0e9h,0eah,0ebh,0ech,0ffh	; 5a3f  ................

; ----------------------------------------------------------------------
; DATOS titulo_2: La segunda
;   0x5a4f..0x5a5f  (16 bytes)
DATA_titulo_2:
	defb 0edh,0eeh,0efh,0f0h,0f1h,0f2h,0f3h,0f4h,0f5h,0f6h,0f7h,0f8h,0f9h,0fah,0fbh,0ffh	; 5a4f  ................

; ----------------------------------------------------------------------
; DATOS titulo_3: La tercera
;   0x5a5f..0x5a6e  (15 bytes)
DATA_titulo_3:
	defb 0fch,0fdh,05fh,05fh,05fh,05fh,0feh,05fh,05fh,05fh,05fh,05fh,05fh,0ffh,0ffh	; 5a5f  ..____.______..

; ----------------------------------------------------------------------
; DATOS textos_licencia: "LICENSED FROM", "BRODERBUND SOFTWARE INC.",
;   "COPYRIGHT BY" y "DOUG SMITH 1983 1985", y un C9 (la instruccion ret) que
;   se quedo detras
;   0x5a6e..0x5ab8  (74 bytes)
DATA_textos_licencia:
	defb 04ch,049h,043h,045h,04eh,053h,045h,044h,05fh,046h,052h,04fh,04dh,0ffh	; 5a6e  LICENSED_FROM.
	defb 042h,052h,04fh,044h,045h,052h,042h,055h,04eh,044h,05fh,053h,04fh,046h,054h,057h,041h,052h,045h,05fh,049h,04eh,043h,02eh,0ffh	; 5a7c  BRODERBUND_SOFTWARE_INC..
	defb 043h,04fh,050h,059h,052h,049h,047h,048h,054h,05fh,042h,059h,0ffh	; 5a95  COPYRIGHT_BY.
	defb 044h,04fh,055h,047h,05fh,053h,04dh,049h,054h,048h,05fh,031h,039h,038h,033h,05fh,031h,039h,038h,035h,0ffh	; 5aa2  DOUG_SMITH_1983_1985.
	defb 0c9h	; 5ab7

; ----------------------------------------------------------------------
; DATOS claves: Sesenta claves de ocho letras (el 40 es un hueco), de la del
;   nivel 2 a la del 61
;   0x5ab8..0x5cd4  (540 bytes)
DATA_claves:
	defb 04eh,049h,045h,048h,041h,04fh,040h,040h,0ffh	; 5ab8  NIEHAO@@.
	defb 04ch,041h,054h,054h,041h,054h,054h,041h,0ffh	; 5ac1  LATTATTA.
	defb 052h,055h,04eh,052h,055h,04eh,040h,040h,0ffh	; 5aca  RUNRUN@@.
	defb 044h,052h,04fh,04ch,048h,04fh,04ch,045h,0ffh	; 5ad3  DROLHOLE.
	defb 042h,052h,04fh,054h,048h,045h,052h,053h,0ffh	; 5adc  BROTHERS.
	defb 04dh,04fh,055h,04eh,054h,041h,049h,04eh,0ffh	; 5ae5  MOUNTAIN.
	defb 055h,050h,04eh,044h,04fh,057h,04eh,040h,0ffh	; 5aee  UPNDOWN@.
	defb 044h,04dh,041h,04ah,045h,04dh,040h,040h,0ffh	; 5af7  DMAJEM@@.
	defb 04ah,041h,052h,049h,054h,045h,04eh,040h,0ffh	; 5b00  JARITEN@.
	defb 050h,04ch,055h,053h,040h,040h,040h,040h,0ffh	; 5b09  PLUS@@@@.
	defb 049h,042h,04dh,040h,040h,040h,040h,040h,0ffh	; 5b12  IBM@@@@@.
	defb 04bh,041h,049h,054h,041h,040h,040h,040h,0ffh	; 5b1b  KAITA@@@.
	defb 057h,049h,05ah,059h,059h,059h,059h,053h,0ffh	; 5b24  WIZYYYYS.
	defb 048h,045h,059h,048h,045h,059h,040h,040h,0ffh	; 5b2d  HEYHEY@@.
	defb 048h,04fh,059h,04fh,059h,04fh,040h,040h,0ffh	; 5b36  HOYOYO@@.
	defb 048h,049h,04bh,041h,052h,055h,040h,040h,0ffh	; 5b3f  HIKARU@@.
	defb 046h,041h,04ch,04ch,04dh,04eh,054h,040h,0ffh	; 5b48  FALLMNT@.
	defb 057h,048h,041h,054h,040h,040h,040h,040h,0ffh	; 5b51  WHAT@@@@.
	defb 04dh,04eh,049h,049h,054h,041h,04eh,049h,0ffh	; 5b5a  MNIITANI.
	defb 052h,041h,042h,042h,049h,054h,040h,040h,0ffh	; 5b63  RABBIT@@.
	defb 053h,04bh,045h,04ch,054h,04fh,04eh,040h,0ffh	; 5b6c  SKELTON@.
	defb 050h,041h,043h,046h,055h,04ah,049h,040h,0ffh	; 5b75  PACFUJI@.
	defb 054h,052h,049h,042h,04fh,058h,045h,053h,0ffh	; 5b7e  TRIBOXES.
	defb 048h,04fh,04ch,045h,053h,040h,040h,040h,0ffh	; 5b87  HOLES@@@.
	defb 041h,04dh,049h,044h,041h,040h,040h,040h,0ffh	; 5b90  AMIDA@@@.
	defb 054h,041h,052h,055h,040h,040h,040h,040h,0ffh	; 5b99  TARU@@@@.
	defb 050h,041h,043h,04bh,041h,047h,045h,040h,0ffh	; 5ba2  PACKAGE@.
	defb 049h,044h,04fh,04eh,054h,04eh,04fh,040h,0ffh	; 5bab  IDONTNO@.
	defb 046h,04ch,04fh,057h,045h,052h,040h,040h,0ffh	; 5bb4  FLOWER@@.
	defb 043h,041h,053h,054h,04ch,045h,040h,040h,0ffh	; 5bbd  CASTLE@@.
	defb 048h,041h,052h,050h,040h,040h,040h,040h,0ffh	; 5bc6  HARP@@@@.
	defb 057h,041h,04fh,04dh,041h,04fh,040h,040h,0ffh	; 5bcf  WAOMAO@@.
	defb 042h,04fh,04dh,042h,040h,040h,040h,040h,0ffh	; 5bd8  BOMB@@@@.
	defb 041h,050h,050h,04ch,045h,040h,040h,040h,0ffh	; 5be1  APPLE@@@.
	defb 057h,049h,04eh,047h,040h,040h,040h,040h,0ffh	; 5bea  WING@@@@.
	defb 043h,04fh,04dh,050h,049h,04ch,045h,040h,0ffh	; 5bf3  COMPILE@.
	defb 04ch,04fh,044h,045h,04eh,04fh,059h,051h,0ffh	; 5bfc  LODENOYQ.
	defb 049h,04eh,056h,041h,044h,045h,052h,040h,0ffh	; 5c05  INVADER@.
	defb 04ah,041h,04eh,055h,053h,040h,040h,040h,0ffh	; 5c0e  JANUS@@@.
	defb 04ch,041h,053h,054h,04fh,04eh,045h,040h,0ffh	; 5c17  LASTONE@.
	defb 043h,04fh,04ch,04ch,059h,042h,049h,041h,0ffh	; 5c20  COLLYBIA.
	defb 04ch,045h,050h,049h,04fh,054h,041h,040h,0ffh	; 5c29  LEPIOTA@.
	defb 050h,041h,058h,049h,04ch,04ch,055h,053h,0ffh	; 5c32  PAXILLUS.
	defb 045h,043h,043h,049h,04ch,049h,041h,040h,0ffh	; 5c3b  ECCILIA@.
	defb 045h,04eh,054h,04fh,04ch,04fh,04dh,041h,0ffh	; 5c44  ENTOLOMA.
	defb 04ch,045h,04eh,054h,049h,04eh,055h,053h,0ffh	; 5c4d  LENTINUS.
	defb 04ch,049h,04eh,049h,054h,04fh,043h,041h,0ffh	; 5c56  LINITOCA.
	defb 052h,055h,053h,053h,055h,04ch,041h,040h,0ffh	; 5c5f  RUSSULA@.
	defb 04eh,059h,043h,054h,041h,04ch,049h,053h,0ffh	; 5c68  NYCTALIS.
	defb 043h,04fh,050h,052h,049h,04eh,055h,053h,0ffh	; 5c71  COPRINUS.
	defb 050h,048h,04fh,052h,049h,04fh,054h,041h,0ffh	; 5c7a  PHORIOTA.
	defb 050h,053h,041h,054h,048h,059h,052h,041h,0ffh	; 5c83  PSATHYRA.
	defb 041h,04dh,041h,04eh,049h,054h,041h,040h,0ffh	; 5c8c  AMANITA@.
	defb 050h,041h,04eh,055h,053h,040h,040h,040h,0ffh	; 5c95  PANUS@@@.
	defb 04ch,045h,050h,054h,04fh,04eh,049h,041h,0ffh	; 5c9e  LEPTONIA.
	defb 056h,04fh,04ch,056h,041h,052h,049h,041h,0ffh	; 5ca7  VOLVARIA.
	defb 046h,04ch,041h,04dh,04dh,055h,04ch,041h,0ffh	; 5cb0  FLAMMULA.
	defb 041h,047h,041h,052h,049h,043h,055h,053h,0ffh	; 5cb9  AGARICUS.
	defb 053h,045h,046h,04dh,045h,043h,053h,049h,0ffh	; 5cc2  SEFMECSI.
	defb 054h,050h,04fh,05ah,040h,040h,040h,040h,0ffh	; 5ccb  TPOZ@@@@.

; ======================================================================
; CODIGO 0x5cd4..0x5e5e  (394 bytes)
; ======================================================================



; ----------------------------------------------------------------------
; E9F7, los mandos de la clave y del final, 0 apretado: bits 0 a 3, arriba, abajo, izquierda y derecha; 4, la X y el espacio; 5, la Z; 6, borrar. Lee tambien el mando de juego, pero le hace un "or" con FF y se queda en nada: la clave, la espera tras cada nivel y el nombre del final solo van con teclado
; ----------------------------------------------------------------------
lee_mandos_clave:
	ld c,0ffh		;5cd4   ; FF: el "or c" de mas abajo borra lo que diga el mando
	ld a,00fh		;5cd6   ; el primer mando
	ld e,08fh		;5cd8
	call 00093h		;5cda   ; BIOS WRTPSG - Writes data to PSG-register
	ld a,00eh		;5cdd
	call 00096h		;5cdf   ; BIOS RDPSG - Reads value from PSG-register
	or c			;5ce2   ; todo a uno: el mando de juego no cuenta aqui, solo el teclado
	ld hl,0e9f7h		;5ce3   ; los mandos (0, apretado)
	ld (hl),a			;5ce6
	ld a,005h		;5ce7   ; fila 5
	call 00141h		;5ce9   ; BIOS SNSMAT - Returns the value of the specified line from the keyboard matrix
	bit 5,a		;5cec   ; la X
	jr nz,mandos_clave_z		;5cee
	res 4,(hl)		;5cf0   ; el bit 4
mandos_clave_z:
	bit 7,a		;5cf2   ; la Z
	jr nz,mandos_clave_cursores		;5cf4
	res 5,(hl)		;5cf6   ; el bit 5
mandos_clave_cursores:
	ld a,008h		;5cf8
	call 00141h		;5cfa   ; BIOS SNSMAT - Returns the value of the specified line from the keyboard matrix
	bit 5,a		;5cfd   ; cursor arriba
	jr nz,mandos_clave_abajo		;5cff
	res 0,(hl)		;5d01
mandos_clave_abajo:
	bit 6,a		;5d03
	jr nz,mandos_clave_izquierda		;5d05
	res 1,(hl)		;5d07
mandos_clave_izquierda:
	bit 4,a		;5d09
	jr nz,mandos_clave_derecha		;5d0b
	res 2,(hl)		;5d0d
mandos_clave_derecha:
	bit 7,a		;5d0f
	jr nz,mandos_clave_espacio		;5d11
	res 3,(hl)		;5d13
mandos_clave_espacio:
	bit 0,a		;5d15   ; el espacio
	jr nz,mandos_clave_borrar		;5d17
	res 4,(hl)		;5d19
mandos_clave_borrar:
	bit 3,a		;5d1b   ; la tecla DEL
	jr nz,mandos_clave_fin		;5d1d
	res 6,(hl)		;5d1f
mandos_clave_fin:
	ret			;5d21
sin_sprites:		; Y = 208 en el primero: no se pinta ninguno
	ld hl,03b00h		;5d22
	ld a,0d0h		;5d25
	call 0004dh		;5d27   ; BIOS WRTVRM - Writes data in VRAM
	ret			;5d2a
letra_teclado:		; Busca en las filas 2 a 5 una letra apretada
	ld e,002h		;5d2b   ; la fila 2 lleva la A y la B
letra_teclado_fila:
	ld d,000h		;5d2d
	ld a,e			;5d2f
	call 00141h		;5d30   ; BIOS SNSMAT - Returns the value of the specified line from the keyboard matrix
letra_teclado_bit:
	rrca			;5d33
	jr nc,letra_teclado_si		;5d34   ; apretada
	inc d			;5d36   ; el numero de bit
	bit 3,d		;5d37   ; los ocho bits
	jr z,letra_teclado_bit		;5d39
	inc e			;5d3b
	ld a,e			;5d3c   ; hasta la fila 5
	cp 006h		;5d3d
	jr nz,letra_teclado_fila		;5d3f
	ret			;5d41
letra_teclado_si:
	ld a,e			;5d42
	cp 002h		;5d43   ; en la fila 2
	jr nz,letra_teclado_calcula		;5d45
	ld a,d			;5d47
	cp 006h		;5d48   ; lo que hay antes de la A son signos: no valen
	ret c			;5d4a
letra_teclado_calcula:
	ld a,e			;5d4b
	dec a			;5d4c
	dec a			;5d4d
	add a,a			;5d4e   ; ocho por fila
	add a,a			;5d4f
	add a,a			;5d50
	add a,d			;5d51
	add a,03bh		;5d52   ; y la A cae en 41
	ld (0e9f1h),a		;5d54   ; la letra del cursor
	ld hl,0e9f7h		;5d57   ; los mandos (0, apretado)
	cp 058h		;5d5a   ; la X
	jr nz,letra_teclado_z		;5d5c
	set 4,(hl)		;5d5e   ; aqui es una letra, no un boton
	jr letra_teclado_pon		;5d60
letra_teclado_z:
	cp 05ah		;5d62   ; la Z
	jr nz,letra_teclado_pon		;5d64
	set 5,(hl)		;5d66
letra_teclado_pon:
	call pausa_letra		;5d68
	jp mueve_letra_avanza		;5d6b   ; y avanza
pausa_vdp:		; Dos instrucciones para dar tiempo al VDP
	push af			;5d6e
	pop af			;5d6f
	ret			;5d70

; ----------------------------------------------------------------------
; ===== LOS GUARDIAS ===== Se mueven por turnos: en una vuelta los tres primeros y en la siguiente los otros dos. Por eso van a la mitad de velocidad que el corredor. Las variables de cada uno se copian a E700, se mueve ese, y se devuelven a su sitio
; ----------------------------------------------------------------------
mueve_guardias:
	ld a,(0e70eh)		;5d71   ; a quien le toca
	and a			;5d74
	jr z,mueve_guardias_dos		;5d75
	ld hl,05e5eh		;5d77   ; los tres primeros
	ld b,003h		;5d7a
	xor a			;5d7c
	ld (0e70eh),a		;5d7d   ; a que grupo de guardias le toca, a cero
	ld c,a			;5d80
	jr mueve_guardia_uno		;5d81
mueve_guardias_dos:
	ld hl,05ea6h		;5d83   ; el cuarto y el quinto
	ld b,002h		;5d86
	ld a,003h		;5d88
	ld (0e70eh),a		;5d8a   ; a que grupo de guardias le toca
	ld c,000h		;5d8d
mueve_guardia_uno:
	ld a,(0e70eh)		;5d8f   ; a que grupo de guardias le toca
	add a,c			;5d92
	ld (0e710h),a		;5d93   ; su numero, de 0 a 4
	ld e,(hl)			;5d96
	inc hl			;5d97
	ld d,(hl)			;5d98
	inc hl			;5d99
	ld a,(de)			;5d9a   ; su color: 0 es que no existe
	and a			;5d9b
	jp z,mueve_guardia_otro		;5d9c
	ld e,(hl)			;5d9f
	inc hl			;5da0
	ld d,(hl)			;5da1
	inc hl			;5da2
	ld a,(de)			;5da3   ; la fila
	ld (0e700h),a		;5da4   ; la fila del guardia
	ld e,(hl)			;5da7
	inc hl			;5da8
	ld d,(hl)			;5da9
	inc hl			;5daa
	ld a,(de)			;5dab   ; la columna
	ld (0e701h),a		;5dac   ; la columna del guardia
	ld e,(hl)			;5daf
	inc hl			;5db0
	ld d,(hl)			;5db1
	inc hl			;5db2
	ld a,(de)			;5db3   ; el punto dentro de la casilla, de alto
	ld (0e702h),a		;5db4   ; el punto de alto dentro de su casilla (5 es el centro)
	ld e,(hl)			;5db7
	inc hl			;5db8
	ld d,(hl)			;5db9
	inc hl			;5dba
	ld a,(de)			;5dbb   ; y de ancho
	ld (0e703h),a		;5dbc   ; el punto de ancho dentro de su casilla (3 es el centro)
	ld e,(hl)			;5dbf
	inc hl			;5dc0
	ld d,(hl)			;5dc1
	inc hl			;5dc2
	ld a,(de)			;5dc3   ; su dibujo
	ld (0e704h),a		;5dc4   ; el dibujo del guardia
	ld e,(hl)			;5dc7
	inc hl			;5dc8
	ld d,(hl)			;5dc9
	inc hl			;5dca
	ld a,(de)			;5dcb   ; lo que le queda metido en el agujero
	ld (0e70fh),a		;5dcc   ; los turnos que le quedan dentro del agujero
	ld e,(hl)			;5dcf
	inc hl			;5dd0
	ld d,(hl)			;5dd1
	inc hl			;5dd2
	ld a,(de)			;5dd3   ; si lleva un lingote
	ld (0e725h),a		;5dd4   ; lleva un lingote
	ld e,(hl)			;5dd7
	inc hl			;5dd8
	ld d,(hl)			;5dd9
	inc hl			;5dda
	ld a,(de)			;5ddb   ; si le ha cerrado el paso otro guardia
	ld (0e716h),a		;5ddc   ; otro guardia le cierra el paso
	ld e,(hl)			;5ddf
	inc hl			;5de0
	ld d,(hl)			;5de1
	inc hl			;5de2
	ld a,(de)			;5de3   ; si va subiendo
	ld (0e731h),a		;5de4   ; va subiendo
	ld e,(hl)			;5de7
	inc hl			;5de8
	ld d,(hl)			;5de9
	inc hl			;5dea
	ld a,(de)			;5deb   ; la Y
	ld (0e737h),a		;5dec   ; la Y del guardia
	ld e,(hl)			;5def
	inc hl			;5df0
	ld d,(hl)			;5df1
	ld a,(de)			;5df2   ; y la X
	ld (0e738h),a		;5df3   ; la X del guardia
	push bc			;5df6
	push hl			;5df7
	call mueve_guardia		;5df8   ; lo mueve
	pop hl			;5dfb
	pop bc			;5dfc
	ld d,(hl)			;5dfd   ; y ahora todo de vuelta, de atras adelante
	dec hl			;5dfe
	ld e,(hl)			;5dff
	dec hl			;5e00
	ld a,(0e738h)		;5e01   ; la X
	ld (de),a			;5e04
	ld d,(hl)			;5e05
	dec hl			;5e06
	ld e,(hl)			;5e07
	dec hl			;5e08
	ld a,(0e737h)		;5e09   ; la Y
	ld (de),a			;5e0c
	ld d,(hl)			;5e0d
	dec hl			;5e0e
	ld e,(hl)			;5e0f
	dec hl			;5e10
	ld a,(0e731h)		;5e11   ; si va subiendo
	ld (de),a			;5e14
	ld d,(hl)			;5e15
	dec hl			;5e16
	ld e,(hl)			;5e17
	dec hl			;5e18
	ld a,(0e716h)		;5e19   ; si le han cerrado el paso
	ld (de),a			;5e1c
	ld d,(hl)			;5e1d
	dec hl			;5e1e
	ld e,(hl)			;5e1f
	dec hl			;5e20
	ld a,(0e725h)		;5e21   ; su lingote
	ld (de),a			;5e24
	ld d,(hl)			;5e25
	dec hl			;5e26
	ld e,(hl)			;5e27
	dec hl			;5e28
	ld a,(0e70fh)		;5e29   ; lo que le queda en el agujero
	ld (de),a			;5e2c
	ld d,(hl)			;5e2d
	dec hl			;5e2e
	ld e,(hl)			;5e2f
	dec hl			;5e30
	ld a,(0e704h)		;5e31   ; su dibujo
	ld (de),a			;5e34
	ld d,(hl)			;5e35
	dec hl			;5e36
	ld e,(hl)			;5e37
	dec hl			;5e38
	ld a,(0e703h)		;5e39   ; el punto de ancho
	ld (de),a			;5e3c
	ld d,(hl)			;5e3d
	dec hl			;5e3e
	ld e,(hl)			;5e3f
	dec hl			;5e40
	ld a,(0e702h)		;5e41   ; el de alto
	ld (de),a			;5e44
	ld d,(hl)			;5e45
	dec hl			;5e46
	ld e,(hl)			;5e47
	dec hl			;5e48
	ld a,(0e701h)		;5e49   ; la columna
	ld (de),a			;5e4c
	ld d,(hl)			;5e4d
	dec hl			;5e4e
	ld e,(hl)			;5e4f
	ld a,(0e700h)		;5e50   ; y la fila
	ld (de),a			;5e53
mueve_guardia_otro:
	ld de,00016h		;5e54   ; el siguiente de la lista
	add hl,de			;5e57
	inc c			;5e58
	dec b			;5e59
	jp nz,mueve_guardia_uno		;5e5a
	ret			;5e5d

; ----------------------------------------------------------------------
; DATOS lista_guardia: Doce direcciones por guardia, cinco guardias: color,
;   fila, columna, punto de alto, de ancho, dibujo, agujero, lingote, paso
;   cerrado, subiendo, Y y X
;   0x5e5e..0x5ed6  (120 bytes)
DATA_lista_guardia:
	defw 0e85bh,0e81ah,0e81bh,0e824h,0e825h,0e82eh,0e717h,0e726h,0e72bh,0e732h,0e810h,0e811h	; 5e5e
	defw 0e85ch,0e81ch,0e81dh,0e826h,0e827h,0e82fh,0e718h,0e727h,0e72ch,0e733h,0e812h,0e813h	; 5e76
	defw 0e85dh,0e81eh,0e81fh,0e828h,0e829h,0e830h,0e719h,0e728h,0e72dh,0e734h,0e814h,0e815h	; 5e8e
	defw 0e85eh,0e820h,0e821h,0e82ah,0e82bh,0e831h,0e71ah,0e729h,0e72eh,0e735h,0e816h,0e817h	; 5ea6
	defw 0e85fh,0e822h,0e823h,0e82ch,0e82dh,0e832h,0e71bh,0e72ah,0e72fh,0e736h,0e818h,0e819h	; 5ebe

; ======================================================================
; CODIGO 0x5ed6..0x6190  (698 bytes)
; ======================================================================


mueve_guardia:
	xor a			;5ed6
	ld (0e730h),a		;5ed7   ; esta cruzando un agujero abierto, a cero
	jp guardia_aparece		;5eda

; ----------------------------------------------------------------------
; Coger un lingote. El guardia no siempre lo coge: depende del registro R
; ----------------------------------------------------------------------
guardia_coge_bajando:
	ld a,(0e702h)		;5edd   ; el punto de alto dentro de su casilla (5 es el centro)
	cp 003h		;5ee0   ; tres puntos desde arriba
	jr z,guardia_coge_x		;5ee2
	ret			;5ee4
guardia_coge:
	ld a,(0e702h)		;5ee5   ; el punto de alto dentro de su casilla (5 es el centro)
	cp 005h		;5ee8   ; en el centro de la casilla
	ret nz			;5eea
guardia_coge_x:
	ld a,(0e703h)		;5eeb   ; el punto de ancho dentro de su casilla (3 es el centro)
	cp 003h		;5eee   ; en el centro tambien de ancho
	ret nz			;5ef0
	ld a,(0e725h)		;5ef1   ; lleva un lingote
	and a			;5ef4   ; ya lleva uno
	ret nz			;5ef5
	ld a,(0e701h)		;5ef6   ; la columna del guardia
	ld d,a			;5ef9
	ld a,(0e700h)		;5efa   ; la fila del guardia
	ld e,a			;5efd
	call casilla		;5efe   ; su direccion en el mapa
	ld a,(hl)			;5f01
	cp 007h		;5f02   ; hay un lingote?
	ret nz			;5f04
	ld a,r		;5f05
	cp 060h		;5f07   ; 96 veces de cada 128
	ret nc			;5f09
	ld a,001h		;5f0a
	ld (0e725h),a		;5f0c   ; se lo queda
	xor a			;5f0f
	ld (hl),a			;5f10   ; la casilla, vacia
	push de			;5f11
	call sin_interrupcion		;5f12   ; que la interrupcion no toque el VDP mientras tanto
	pop de			;5f15
	xor a			;5f16
	call loseta		;5f17
	call con_interrupcion		;5f1a   ; ya puede entrar la interrupcion
	ret			;5f1d
guardia_aparece:
	ld hl,0e720h		;5f1e   ; lo que le falta para aparecer
	ld a,(0e710h)		;5f21   ; el numero del guardia, de 0 a 4
	ld c,a			;5f24
	ld b,000h		;5f25
	add hl,bc			;5f27
	ld a,(hl)			;5f28
	and a			;5f29
	jr z,guardia_vivo		;5f2a
	cp 001h		;5f2c   ; acaba de aparecer
	jr nz,guardia_crece		;5f2e
	jr guardia_aparece_ya		;5f30
guardia_sitio_libre:		; Aparece cuando no haya otro guardia ya vivo en la misma casilla
	push hl			;5f32
	ld a,(0e710h)		;5f33   ; el numero del guardia, de 0 a 4
	ld c,a			;5f36
	ld b,000h		;5f37
	ld a,(0e701h)		;5f39   ; la columna del guardia
	ld d,a			;5f3c
	ld hl,0e81ah		;5f3d   ; fila y columna de los guardias
L_5F40:
	ld a,b			;5f40
	cp c			;5f41   ; el mismo
	jr z,guardia_sitio_otro		;5f42
	ld e,(hl)			;5f44
	ld a,(0e91eh)		;5f45   ; esta en la fila donde aparece este?
	cp e			;5f48
	jr z,guardia_sitio_fila		;5f49
guardia_sitio_otro:
	inc hl			;5f4b
	inc hl			;5f4c
	inc b			;5f4d
	ld a,(0e873h)		;5f4e   ; dos por cada guardia
	srl a		;5f51
	cp b			;5f53
	jr nz,L_5F40		;5f54
	pop hl			;5f56
	jr guardia_aparece_resta		;5f57
guardia_sitio_fila:
	push bc			;5f59
	push hl			;5f5a
	ld c,b			;5f5b
	ld b,000h		;5f5c
	ld hl,0e720h		;5f5e   ; lo que falta a cada guardia para aparecer
	add hl,bc			;5f61
	ld a,(hl)			;5f62
	pop hl			;5f63
	pop bc			;5f64
	and a			;5f65   ; el otro tambien esta apareciendo
	jr nz,guardia_sitio_otro		;5f66
	inc hl			;5f68
	ld a,(hl)			;5f69
	dec hl			;5f6a
	cp d			;5f6b
	jr nz,guardia_sitio_otro		;5f6c   ; misma columna: espera
	pop hl			;5f6e
	ret			;5f6f
guardia_aparece_ya:
	xor a			;5f70
	ld (0e70fh),a		;5f71   ; los turnos que le quedan dentro del agujero, a cero
	ld (hl),a			;5f74
	call orden_guardia		;5f75
	xor a			;5f78   ; ninguna orden todavia
	ld (hl),a			;5f79
	ld a,044h		;5f7a   ; los brazos en alto
	ld (0e704h),a		;5f7c   ; el dibujo del guardia
	ret			;5f7f
guardia_crece:
	cp 00fh		;5f80   ; en la mitad de la cuenta
	jr nc,guardia_crece_pronto		;5f82
	ld a,004h		;5f84   ; el bulto grande
	ld (0e704h),a		;5f86   ; el dibujo del guardia
	jr guardia_crece_fin		;5f89
guardia_crece_pronto:
	cp 01eh		;5f8b   ; el primer paso
	jr nz,guardia_crece_poco		;5f8d
	ld de,0004bh		;5f8f   ; 75 puntos por haberlo aplastado
	call suma_puntos		;5f92
	dec (hl)			;5f95
guardia_crece_poco:
	xor a			;5f96
	ld (0e704h),a		;5f97   ; el bulto pequenio
guardia_crece_fin:
	jp guardia_sitio_libre		;5f9a
guardia_aparece_resta:
	dec (hl)			;5f9d
	ret			;5f9e
guardia_vivo:
	push hl			;5f9f
	ld a,(0e701h)		;5fa0   ; la columna del guardia
	ld d,a			;5fa3
	ld a,(0e700h)		;5fa4   ; la fila del guardia
	ld e,a			;5fa7
	call casilla		;5fa8   ; su direccion en el mapa
	ld a,(hl)			;5fab
	pop hl			;5fac
	cp 002h		;5fad   ; el ladrillo se ha cerrado con el dentro
	jr nz,guardia_paso		;5faf
	ld a,01eh		;5fb1   ; treinta vueltas para volver a aparecer
	ld (hl),a			;5fb3
	call columna_libre		;5fb4   ; una columna libre
	ld hl,0e701h		;5fb7   ; la columna del guardia
	ld (hl),a			;5fba
	ld a,c			;5fbb
	ld (0e700h),a		;5fbc   ; la fila del guardia
	ld bc,0e738h		;5fbf   ; la X del guardia
	call casilla_a_puntos		;5fc2
	ld a,050h		;5fc5   ; no se le ve
	ld (0e704h),a		;5fc7   ; el dibujo del guardia
	ld a,(0e725h)		;5fca   ; lleva un lingote
	and a			;5fcd
	ret z			;5fce   ; no llevaba lingote
	xor a			;5fcf
	ld (0e725h),a		;5fd0   ; lleva un lingote, a cero
	ld hl,(0e941h)		;5fd3   ; los lingotes que quedan
	dec hl			;5fd6   ; el que llevaba se pierde
	ld (0e941h),hl		;5fd7   ; los lingotes que quedan
	ret			;5fda
guardia_paso:
	ld a,(0e716h)		;5fdb   ; otro guardia le cerro el paso en la vuelta de antes?
	and a			;5fde
	jr z,guardia_sigue		;5fdf
	xor a			;5fe1
	ld (0e716h),a		;5fe2   ; lo olvida, y mira otra vez a donde ir
	jp guardia_cae		;5fe5
guardia_sigue:
	call orden_guardia		;5fe8   ; su ultima orden
	ld a,(hl)			;5feb
	push af			;5fec
	and a			;5fed
	jr z,guardia_decide		;5fee
	cp 003h		;5ff0   ; iba de lado?
	jr nc,guardia_sigue_alto		;5ff2
	ld a,(0e703h)		;5ff4   ; el punto de ancho dentro de su casilla (3 es el centro)
	cp 003h		;5ff7   ; en el centro, o casi: decide otra vez
	jr z,guardia_decide		;5ff9
	cp 002h		;5ffb
	jr z,guardia_decide		;5ffd
	pop af			;5fff
	jp guardia_obedece		;6000   ; entre dos casillas: sigue igual
guardia_sigue_alto:
	ld a,(0e702h)		;6003   ; el punto de alto dentro de su casilla (5 es el centro)
	cp 005h		;6006   ; en el centro: decide otra vez
	jr z,guardia_decide		;6008
	cp 004h		;600a
	jr z,guardia_decide		;600c
	pop af			;600e
	jp guardia_obedece		;600f   ; entre dos casillas: sigue igual
guardia_decide:
	pop af			;6012
guardia_cae:		; Antes de pensar, mira si se cae
	ld a,(0e700h)		;6013   ; la fila del guardia
	ld e,a			;6016
	ld a,(0e701h)		;6017   ; la columna del guardia
	ld d,a			;601a
	call casilla		;601b   ; su direccion en el mapa
	ld a,(hl)			;601e
	ld b,a			;601f
	ld a,(0e731h)		;6020   ; subiendo no se cae
	and a			;6023
	jr nz,guardia_cae_aire		;6024
	ld a,b			;6026
	cp 0ffh		;6027   ; en un agujero
	jp z,guardia_agujero		;6029
guardia_cae_fondo:
	ld a,(0e700h)		;602c   ; la fila del guardia
	cp 00fh		;602f   ; la fila 15 es el fondo
	jp nz,guardia_cae_hueco		;6031
	ld a,(0e702h)		;6034   ; el punto de alto dentro de su casilla (5 es el centro)
	cp 004h		;6037   ; centrado en ella
	jp z,guardia_piensa		;6039
	cp 005h		;603c
	jp z,guardia_piensa		;603e
guardia_cae_hueco:
	ld a,(hl)			;6041
	cp 0ffh		;6042   ; agujero abierto?
	jr z,guardia_cae_debajo		;6044
guardia_cae_aire:
	ld a,(hl)			;6046
	cp 001h		;6047   ; el ladrillo trampa es aire tambien para ellos
	jr z,guardia_cae_debajo		;6049
	and a			;604b
	jr z,guardia_cae_debajo		;604c
	cp 007h		;604e
	jr z,guardia_cae_debajo		;6050
	cp 004h		;6052   ; una cuerda, y centrado: se agarra
	jr nz,guardia_no_cae		;6054
	ld a,(0e702h)		;6056   ; el punto de alto dentro de su casilla (5 es el centro)
	cp 004h		;6059
	jr z,guardia_no_cae		;605b
	cp 005h		;605d
	jr nz,guardia_cae_debajo		;605f
guardia_no_cae:
	jp guardia_piensa		;6061
guardia_cae_debajo:
	ld de,00020h		;6064   ; lo que hay debajo
	add hl,de			;6067
	ld a,(hl)			;6068
	and a			;6069
	jr z,guardia_cae_ya		;606a
	cp 001h		;606c
	jr z,guardia_cae_ya		;606e
	cp 004h		;6070
	jr z,guardia_cae_ya		;6072
	cp 007h		;6074
	jr z,guardia_cae_ya		;6076
	ld b,a			;6078   ; cualquier otra cosa lo sostiene
	ld a,(0e731h)		;6079   ; va subiendo
	and a			;607c
	jp nz,guardia_piensa		;607d
	ld a,b			;6080
	cp 0ffh		;6081   ; un agujero
	jr z,guardia_cae_agujero		;6083
	ld a,(0e702h)		;6085   ; el punto de alto dentro de su casilla (5 es el centro)
	cp 005h		;6088   ; centrado
	jr nz,guardia_cae_ya		;608a
	jp guardia_piensa		;608c
guardia_cae_agujero:
	ld a,(0e70fh)		;608f   ; si acaba de salir de el, no vuelve a caer
	and a			;6092
	jr z,guardia_en_agujero		;6093
	jp guardia_piensa		;6095
guardia_cae_ya:
	ld bc,guardia_cae_aqui		;6098   ; si no hay otro guardia debajo
	jp choca_abajo		;609b
guardia_cae_aqui:
	call centra_x_guardia		;609e   ; recto por su columna
	call orden_guardia		;60a1
	xor a			;60a4
	ld (hl),a			;60a5
	ld (0e731h),a		;60a6   ; va subiendo
	ld a,(0e700h)		;60a9   ; la fila del guardia
	cp 00fh		;60ac
	jr nz,L_60B7		;60ae
	ld a,(0e702h)		;60b0   ; el punto de alto dentro de su casilla (5 es el centro)
	cp 005h		;60b3
	jr nc,guardia_cae_dibujo		;60b5
L_60B7:
	ld hl,0e737h		;60b7   ; dos puntos abajo
	inc (hl)			;60ba
	inc (hl)			;60bb
	call guardia_coge_bajando		;60bc   ; y coge el lingote que pille
guardia_cae_dibujo:
	ld a,044h		;60bf   ; los brazos en alto
	ld (0e704h),a		;60c1   ; el dibujo del guardia
	ret			;60c4
guardia_en_agujero:		; Dentro del agujero, bajando
	ld bc,guardia_en_agujero_ya		;60c5
	jp choca_abajo		;60c8
guardia_en_agujero_ya:
	ld a,(0e716h)		;60cb   ; otro guardia le cierra el paso
	and a			;60ce
	jr nz,guardia_en_agujero_baja		;60cf
	call centra_x_guardia		;60d1
guardia_en_agujero_baja:
	xor a			;60d4
	call orden_guardia		;60d5
	ld (hl),a			;60d8
	jr guardia_baja		;60d9
guardia_atrapado:		; Ha llegado al fondo del agujero
	ld a,(0e725h)		;60db   ; lleva un lingote
	and a			;60de   ; llevaba un lingote?
	jr z,guardia_atrapado_ya		;60df
	xor a			;60e1
	ld (0e725h),a		;60e2   ; lleva un lingote, a cero
	ld a,(0e700h)		;60e5   ; la fila del guardia
	ld e,a			;60e8   ; la casilla de encima
	dec e			;60e9
	ld a,(0e701h)		;60ea   ; la columna del guardia
	ld d,a			;60ed
	call casilla		;60ee   ; su direccion en el mapa
	ld a,(hl)			;60f1
	cp 007h		;60f2   ; ya hay uno ahi
	jr nz,guardia_deja_lingote		;60f4
	push hl			;60f6
	ld hl,(0e941h)		;60f7   ; los lingotes que quedan
	dec hl			;60fa   ; el suyo se pierde
	ld (0e941h),hl		;60fb   ; los lingotes que quedan
	pop hl			;60fe
	jr guardia_atrapado_ya		;60ff
guardia_deja_lingote:
	ld a,007h		;6101   ; lo deja encima, haya lo que haya: si habia una cuerda o una escalera, la borra
	ld (hl),a			;6103
	push de			;6104
	call sin_interrupcion		;6105   ; que la interrupcion no toque el VDP mientras tanto
	pop de			;6108
	ld a,007h		;6109
	call loseta		;610b
	call con_interrupcion		;610e   ; ya puede entrar la interrupcion
guardia_atrapado_ya:
	ld a,0ffh		;6111
	ld (0e87eh),a		;6113   ; el tono del guardia atrapado
	ld a,(0e8a3h)		;6116   ; los efectos de sonido pedidos
	set 5,a		;6119   ; suena que ha caido
	ld (0e8a3h),a		;611b   ; los efectos de sonido pedidos
	ld a,023h		;611e   ; 35 turnos dentro
	ld (0e70fh),a		;6120   ; los turnos que le quedan dentro del agujero
	ld de,0004bh		;6123   ; 75 puntos
	call suma_puntos		;6126
	xor a			;6129
	call orden_guardia		;612a
	ld (hl),a			;612d
	ret			;612e
guardia_baja:
	ld a,(0e700h)		;612f   ; la fila del guardia
	cp 00fh		;6132
	jr nz,guardia_baja_ya		;6134
	ld a,(0e702h)		;6136   ; el punto de alto dentro de su casilla (5 es el centro)
	cp 005h		;6139
	jr nc,guardia_baja_dibujo		;613b
guardia_baja_ya:
	ld hl,0e737h		;613d   ; la Y del guardia
	inc (hl)			;6140
	inc (hl)			;6141
	call guardia_coge_bajando		;6142
guardia_baja_dibujo:
	ld a,044h		;6145
	ld (0e704h),a		;6147   ; el dibujo del guardia
	ret			;614a
guardia_agujero:		; La casilla en la que esta es un agujero
	ld a,(0e70fh)		;614b   ; los turnos que le quedan dentro del agujero
	and a			;614e
	jp nz,guardia_espera		;614f   ; ya estaba atrapado
	push hl			;6152
	call orden_guardia		;6153
	ld a,(hl)			;6156
	pop hl			;6157
	cp 004h		;6158   ; venia bajando o cayendo
	jr z,guardia_agujero_fondo		;615a
	and a			;615c
	jr nz,guardia_agujero_sigue		;615d
guardia_agujero_fondo:
	ld a,(0e702h)		;615f   ; el punto de alto dentro de su casilla (5 es el centro)
	cp 005h		;6162   ; ha llegado al fondo
	jp z,guardia_atrapado		;6164
guardia_agujero_sigue:
	ld a,001h		;6167
	ld (0e730h),a		;6169   ; esta cruzando un agujero abierto
	jp guardia_cae_fondo		;616c
guardia_espera:		; Atrapado: cuenta atras
	ld a,(0e70fh)		;616f   ; los turnos que le quedan dentro del agujero
	cp 001h		;6172   ; se acabo: sale
	jp z,guardia_piensa		;6174
	cp 008h		;6177   ; en los ultimos siete, se agita
	jr c,guardia_se_agita		;6179
	dec a			;617b
	ld (0e70fh),a		;617c   ; los turnos que le quedan dentro del agujero
	ret			;617f
guardia_se_agita:
	dec a			;6180
	ld (0e70fh),a		;6181   ; los turnos que le quedan dentro del agujero
	ld hl,06190h		;6184
	ld c,a			;6187
	ld b,000h		;6188
	add hl,bc			;618a
	ld a,(hl)			;618b
	ld (0e704h),a		;618c   ; el dibujo del guardia
	ret			;618f

; ----------------------------------------------------------------------
; DATOS agita: Los dibujos de los ultimos turnos dentro del agujero: 38, 3C y
;   40, tres veces
;   0x6190..0x6199  (9 bytes)
DATA_agita:
	defb 038h,03ch,040h,038h,03ch,040h,038h,03ch,040h	; 6190  8<@8<@8<@

; ======================================================================
; CODIGO 0x6199..0x62f7  (350 bytes)
; ======================================================================


dibujo_del_otro:		; El dibujo del guardia que se esta mirando: por debajo de 5 es que aun esta apareciendo
	push de			;6199
	push hl			;619a
	ld a,005h		;619b   ; cinco menos lo que falta de la cuenta
	sub b			;619d
	ld hl,0e82eh		;619e   ; el dibujo de cada guardia
	ld e,a			;61a1
	ld d,000h		;61a2
	add hl,de			;61a4
	ld a,(hl)			;61a5
	pop hl			;61a6
	pop de			;61a7
	ret			;61a8
sitio_guardia_actual:		; Y en E, X en D
	ld a,(0e710h)		;61a9   ; su numero
	ld c,a			;61ac
	sla c		;61ad   ; por dos
	ld b,000h		;61af
	ld hl,0e810h		;61b1   ; Y y X de los guardias
	add hl,bc			;61b4
	ld e,(hl)			;61b5
	inc hl			;61b6
	ld d,(hl)			;61b7
	ret			;61b8

; ----------------------------------------------------------------------
; Los guardias no se atraviesan: antes de moverse, cada uno mira si hay otro en esa direccion. Si lo hay, E716 = 1 y no se mueve
; ----------------------------------------------------------------------
choca_izquierda:
	push hl			;61b9
	call sitio_guardia_actual		;61ba
	ld b,005h		;61bd   ; los cinco
	ld hl,0e810h		;61bf   ; Y y X de los guardias
choca_izquierda_uno:
	ld c,(hl)			;61c2
	ld a,e			;61c3
	sub c			;61c4
	cp 008h		;61c5   ; a su misma altura
	jr c,choca_izquierda_x		;61c7
	ld a,c			;61c9
	sub e			;61ca
	cp 009h		;61cb
	jr c,choca_izquierda_x		;61cd
choca_izquierda_otro:
	inc hl			;61cf
	inc hl			;61d0
	djnz choca_izquierda_uno		;61d1
	pop hl			;61d3
	ret			;61d4
choca_izquierda_x:
	inc hl			;61d5
	ld c,(hl)			;61d6
	ld a,d			;61d7
	sub c			;61d8   ; es el mismo
	jr z,choca_izquierda_no		;61d9
	cp 009h		;61db   ; y a la izquierda, a menos de nueve puntos
	jr c,choca_izquierda_si		;61dd
choca_izquierda_no:
	dec hl			;61df
	jr choca_izquierda_otro		;61e0
choca_izquierda_si:
	call dibujo_del_otro		;61e2
	cp 005h		;61e5   ; todavia esta apareciendo: no estorba
	jr c,choca_izquierda_no		;61e7
	jr choca_apunta		;61e9
choca_derecha:
	push hl			;61eb
	call sitio_guardia_actual		;61ec
	ld b,005h		;61ef
	ld hl,0e810h		;61f1   ; Y y X de los guardias
choca_derecha_uno:
	ld c,(hl)			;61f4
	ld a,e			;61f5
	sub c			;61f6
	cp 008h		;61f7   ; a su misma altura
	jr c,choca_derecha_x		;61f9
	ld a,c			;61fb
	sub e			;61fc
	cp 009h		;61fd
	jr c,choca_derecha_x		;61ff
choca_derecha_otro:
	inc hl			;6201
	inc hl			;6202
	djnz choca_derecha_uno		;6203
	pop hl			;6205
	ret			;6206
choca_derecha_x:
	inc hl			;6207
	ld a,(hl)			;6208
	sub d			;6209   ; es el mismo
	jr z,choca_derecha_no		;620a
	cp 009h		;620c   ; y a la derecha, a menos de nueve puntos
	jr c,choca_derecha_si		;620e
choca_derecha_no:
	dec hl			;6210
	jr choca_derecha_otro		;6211
choca_derecha_si:
	call dibujo_del_otro		;6213
	cp 005h		;6216   ; todavia esta apareciendo: no estorba
	jr c,choca_derecha_no		;6218
	jr choca_apunta		;621a
choca_arriba:
	push hl			;621c
	call sitio_guardia_actual		;621d
	ld b,005h		;6220
	ld hl,0e811h		;6222   ; la X del primer guardia
choca_arriba_uno:
	ld c,(hl)			;6225
	ld a,d			;6226
	sub c			;6227
	cp 008h		;6228   ; en su misma columna
	jr c,choca_arriba_y		;622a
	ld a,c			;622c
	sub d			;622d
	cp 008h		;622e
	jr c,choca_arriba_y		;6230
choca_arriba_otro:
	inc hl			;6232
	inc hl			;6233
	djnz choca_arriba_uno		;6234
	pop hl			;6236
	ret			;6237
choca_arriba_y:
	dec hl			;6238
	ld c,(hl)			;6239
	ld a,e			;623a
	and a			;623b
	sbc a,c			;623c
	jr z,choca_arriba_no		;623d   ; es el mismo
	cp 00ah		;623f   ; y encima, a menos de diez puntos
	jr c,choca_arriba_si		;6241
choca_arriba_no:
	inc hl			;6243
	jr choca_arriba_otro		;6244
choca_arriba_si:
	call dibujo_del_otro		;6246
	cp 005h		;6249   ; todavia esta apareciendo: no estorba
	jr c,choca_arriba_no		;624b
choca_apunta:
	jr choca_quieto		;624d
choca_abajo:		; BC, a donde seguir si no hay nadie debajo
	push hl			;624f
	push bc			;6250   ; la direccion a la que se ira, guardada en la pila
	call sitio_guardia_actual		;6251
	ld b,005h		;6254
	ld hl,0e811h		;6256   ; la X del primer guardia
choca_abajo_uno:
	ld c,(hl)			;6259
	ld a,d			;625a
	sub c			;625b
	cp 007h		;625c   ; en su misma columna
	jr c,choca_abajo_y		;625e
	ld a,c			;6260
	sub d			;6261
	cp 007h		;6262
	jr c,choca_abajo_y		;6264
choca_abajo_otro:
	inc hl			;6266
	inc hl			;6267
	djnz choca_abajo_uno		;6268
	pop hl			;626a
	pop de			;626b
	jp (hl)			;626c   ; sin nadie debajo: a la rutina que venia en BC
choca_abajo_y:
	dec hl			;626d
	ld a,(hl)			;626e
	sub e			;626f   ; es el mismo
	jr z,choca_abajo_no		;6270
	cp 00bh		;6272   ; y debajo, a menos de once puntos
	jr c,choca_abajo_si		;6274
choca_abajo_no:
	inc hl			;6276
	jr choca_abajo_otro		;6277
choca_abajo_si:
	call dibujo_del_otro		;6279
	cp 005h		;627c   ; todavia esta apareciendo: no estorba
	jr c,choca_abajo_no		;627e
	pop bc			;6280
	ld hl,060cbh		;6281   ; iba a caer dentro de un agujero?
	and a			;6284
	sbc hl,bc		;6285
	jr z,choca_piensa		;6287
	ld hl,0609eh		;6289   ; iba a caer?
	and a			;628c
	sbc hl,bc		;628d
	jr z,choca_cayendo		;628f
	ld hl,0650bh		;6291   ; iba a bajar por una escalera?
	and a			;6294
	sbc hl,bc		;6295
	jr z,choca_en_escalera		;6297
choca_quieto:
	pop hl			;6299
	ld a,001h		;629a   ; le han cerrado el paso
	ld (0e716h),a		;629c   ; otro guardia le cierra el paso
	ret			;629f
choca_en_escalera:
	ld a,(0e701h)		;62a0   ; la columna del guardia
	ld d,a			;62a3
	ld a,(0e700h)		;62a4   ; la fila del guardia
	ld e,a			;62a7
	call casilla		;62a8   ; su direccion en el mapa
	ld a,(hl)			;62ab
	cp 005h		;62ac   ; en una escalera
	jr nz,choca_quieto		;62ae
	pop hl			;62b0
	call orden_guardia		;62b1
	ld a,003h		;62b4   ; la orden 3: media vuelta, hacia arriba
	ld (hl),a			;62b6
	jr guardia_obedece		;62b7
choca_cayendo:
	ld a,005h		;62b9   ; sobre la cabeza de otro: como si estuviera en el suelo
	ld (0e702h),a		;62bb   ; el punto de alto dentro de su casilla (5 es el centro)
choca_piensa:
	pop hl			;62be

; ----------------------------------------------------------------------
; ===== HACIA DONDE VA UN GUARDIA ===== Ordenes: 1 izquierda, 2 derecha, 3 arriba, 4 abajo, 5 salir del agujero, 0 quieto
; ----------------------------------------------------------------------
guardia_piensa:
	ld a,(0e730h)		;62bf   ; esta cruzando un agujero abierto
	and a			;62c2   ; cruzando un agujero abierto: sigue con la orden que llevaba
	jr z,guardia_piensa_ya		;62c3
	xor a			;62c5
	ld (0e730h),a		;62c6   ; esta cruzando un agujero abierto, a cero
	call orden_guardia		;62c9
	ld a,(hl)			;62cc
	jr guardia_obedece		;62cd
guardia_piensa_ya:
	ld a,(0e701h)		;62cf   ; la columna del guardia
	ld d,a			;62d2
	ld a,(0e700h)		;62d3   ; la fila del guardia
	ld e,a			;62d6
	call elige_orden		;62d7   ; busca el camino
guardia_obedece:
	push af			;62da
	xor a			;62db
	ld (0e730h),a		;62dc   ; esta cruzando un agujero abierto, a cero
	pop af			;62df
	call orden_guardia		;62e0   ; su orden de antes
	ld b,(hl)			;62e3
	cp b			;62e4
	call nz,suelta_lingote		;62e5   ; si cambia de idea puede dejar caer el lingote
	ld (hl),a			;62e8
	ld hl,062f7h		;62e9   ; seis rutinas
	ld e,a			;62ec
	sla e		;62ed
	ld d,000h		;62ef
	add hl,de			;62f1
	ld e,(hl)			;62f2
	inc hl			;62f3
	ld d,(hl)			;62f4
	ex de,hl			;62f5
	jp (hl)			;62f6   ; a la de su orden

; ----------------------------------------------------------------------
; DATOS tabla_ordenes: Quieto, izquierda, derecha, arriba, abajo y salir del
;   agujero
;   0x62f7..0x6303  (12 bytes)
DATA_tabla_ordenes:
	defw 06350h,06358h,063e6h,06474h,064d7h,0647bh	; 62f7

; ======================================================================
; CODIGO 0x6303..0x6a8b  (1928 bytes)
; ======================================================================


orden_guardia:		; HL = donde se guarda la ultima orden de este guardia. Respeta A
	push af			;6303
	ld hl,0e711h		;6304   ; la ultima orden de cada guardia
	ld a,(0e710h)		;6307   ; el numero del guardia, de 0 a 4
	ld e,a			;630a
	ld d,000h		;630b
	add hl,de			;630d
	pop af			;630e
	ret			;630f
suelta_lingote:		; Solo al cambiar de direccion, en una casilla vacia con algo debajo, y 110 veces de cada 128
	push af			;6310
	push hl			;6311
	ld a,(0e725h)		;6312   ; no lleva
	and a			;6315
	jr z,suelta_lingote_no		;6316
	ld a,r		;6318   ; el azar
	cp 06eh		;631a
	jr nc,suelta_lingote_no		;631c
	ld a,(0e701h)		;631e   ; la columna del guardia
	ld d,a			;6321
	ld a,(0e700h)		;6322   ; la fila del guardia
	ld e,a			;6325
	call casilla		;6326   ; su direccion en el mapa
	ld a,(hl)			;6329
	and a			;632a   ; tiene que estar vacia
	jr nz,suelta_lingote_no		;632b
	push hl			;632d
	push de			;632e
	ld de,00020h		;632f
	add hl,de			;6332
	pop de			;6333
	ld a,(hl)			;6334
	pop hl			;6335
	and a			;6336   ; y con algo debajo
	jr z,suelta_lingote_no		;6337
	xor a			;6339   ; ya no lo lleva
	ld (0e725h),a		;633a   ; lleva un lingote, a cero
	ld a,007h		;633d   ; en el mapa
	ld (hl),a			;633f
	push de			;6340
	call sin_interrupcion		;6341   ; que la interrupcion no toque el VDP mientras tanto
	pop de			;6344
	ld a,007h		;6345
	call loseta		;6347
	call con_interrupcion		;634a   ; ya puede entrar la interrupcion
suelta_lingote_no:
	pop hl			;634d
	pop af			;634e
	ret			;634f
orden_quieto:
	xor a			;6350
	ld (0e731h),a		;6351   ; va subiendo, a cero
	ld (0e70fh),a		;6354   ; los turnos que le quedan dentro del agujero
orden_fin:
	ret			;6357
orden_izquierda:
	xor a			;6358
	ld (0e70fh),a		;6359   ; fuera del agujero
	ld (0e731h),a		;635c   ; va subiendo
	ld a,(0e701h)		;635f   ; la columna del guardia
	ld d,a			;6362   ; la casilla de la izquierda
	dec d			;6363
	ld a,(0e700h)		;6364   ; la fila del guardia
	ld e,a			;6367
	call casilla		;6368   ; su direccion en el mapa
	ld a,(0e703h)		;636b   ; el punto de ancho dentro de su casilla (3 es el centro)
	cp 002h		;636e   ; en el centro
	jr z,orden_izquierda_mira		;6370
	cp 003h		;6372
	jr nz,orden_izquierda_anda		;6374
orden_izquierda_mira:
	ld a,(0e701h)		;6376   ; la columna del guardia
	cp 002h		;6379   ; la columna 2 es la primera
	jr z,orden_izquierda_fin		;637b
	ld a,(hl)			;637d
	cp 001h		;637e   ; ladrillo trampa, ladrillo o piedra
	jr z,orden_izquierda_fin		;6380
	cp 002h		;6382   ; ladrillo?
	jr z,orden_izquierda_fin		;6384
	cp 003h		;6386   ; piedra?
	jr z,orden_izquierda_fin		;6388
orden_izquierda_anda:
	call choca_izquierda		;638a   ; otro guardia?
	ld a,(0e716h)		;638d   ; otro guardia le cierra el paso
	and a			;6390
	jr nz,orden_izquierda_fin		;6391   ; si: se queda quieto
	call centra_y_guardia		;6393   ; a la altura de su casilla
	ld a,(0e702h)		;6396   ; el punto de alto dentro de su casilla (5 es el centro)
	cp 004h		;6399   ; si no esta centrado de alto no anda
	jr z,orden_izquierda_ya		;639b
	cp 005h		;639d
	jr nz,orden_izquierda_fin		;639f
orden_izquierda_ya:
	push hl			;63a1
	ld hl,0e738h		;63a2   ; la X del guardia
	dec (hl)			;63a5   ; dos puntos a la izquierda
	dec (hl)			;63a6
	call guardia_coge		;63a7   ; y coge el lingote que pille
	pop hl			;63aa
	inc hl			;63ab
	ld a,(hl)			;63ac
	cp 004h		;63ad   ; su casilla: una cuerda?
	jr z,orden_izquierda_cuerda		;63af
	ld hl,0e83dh		;63b1   ; corriendo: 14, 18, 1C
	ld a,(0e710h)		;63b4   ; el numero del guardia, de 0 a 4
	ld e,a			;63b7
	ld d,000h		;63b8
	add hl,de			;63ba
	ld a,(hl)			;63bb
	ld b,004h		;63bc
	add a,b			;63be
	cp 01fh		;63bf
	jr c,orden_izquierda_dibujo		;63c1
	ld a,014h		;63c3
orden_izquierda_dibujo:
	ld (hl),a			;63c5
	ld (0e704h),a		;63c6   ; el dibujo del guardia
	jr orden_izquierda_fin		;63c9
orden_izquierda_cuerda:
	ld hl,0e847h		;63cb   ; colgado: 2C, 30, 34
	ld a,(0e710h)		;63ce   ; el numero del guardia, de 0 a 4
	ld e,a			;63d1
	ld d,000h		;63d2
	add hl,de			;63d4
	ld a,(hl)			;63d5
	ld b,004h		;63d6
	add a,b			;63d8
	cp 037h		;63d9
	jr c,orden_izquierda_cuelga		;63db
	ld a,02ch		;63dd
orden_izquierda_cuelga:
	ld (hl),a			;63df
	ld (0e704h),a		;63e0   ; el dibujo del guardia
orden_izquierda_fin:
	jp orden_fin		;63e3
orden_derecha:
	xor a			;63e6
	ld (0e70fh),a		;63e7   ; los turnos que le quedan dentro del agujero, a cero
	ld (0e731h),a		;63ea   ; va subiendo
	ld a,(0e701h)		;63ed   ; la columna del guardia
	ld d,a			;63f0
	inc d			;63f1   ; la casilla de la derecha
	ld a,(0e700h)		;63f2   ; la fila del guardia
	ld e,a			;63f5
	call casilla		;63f6   ; su direccion en el mapa
	ld a,(0e703h)		;63f9   ; el punto de ancho dentro de su casilla (3 es el centro)
	cp 002h		;63fc
	jr z,orden_derecha_mira		;63fe
	cp 003h		;6400
	jr nz,orden_derecha_anda		;6402
orden_derecha_mira:
	ld a,(0e701h)		;6404   ; la columna del guardia
	cp 01dh		;6407   ; la columna 29 es la ultima
	jr z,orden_derecha_fin		;6409
	ld a,(hl)			;640b
	cp 001h		;640c   ; ladrillo trampa, ladrillo o piedra
	jr z,orden_derecha_fin		;640e
	cp 002h		;6410   ; ladrillo?
	jr z,orden_derecha_fin		;6412
	cp 003h		;6414   ; piedra?
	jr z,orden_derecha_fin		;6416
orden_derecha_anda:
	call choca_derecha		;6418   ; otro guardia?
	ld a,(0e716h)		;641b   ; otro guardia le cierra el paso
	and a			;641e
	jr nz,orden_derecha_fin		;641f
	call centra_y_guardia		;6421   ; a la altura de su casilla
	ld a,(0e702h)		;6424   ; el punto de alto dentro de su casilla (5 es el centro)
	cp 004h		;6427
	jr z,orden_derecha_ya		;6429
	cp 005h		;642b
	jr nz,orden_derecha_fin		;642d
orden_derecha_ya:
	push hl			;642f
	ld hl,0e738h		;6430   ; la X del guardia
	inc (hl)			;6433   ; dos puntos a la derecha
	inc (hl)			;6434
	call guardia_coge		;6435
	pop hl			;6438
	dec hl			;6439
	ld a,(hl)			;643a
	cp 004h		;643b   ; su casilla: una cuerda?
	jr z,orden_derecha_cuerda		;643d
	ld hl,0e838h		;643f   ; corriendo: 08, 0C, 10
	ld a,(0e710h)		;6442   ; el numero del guardia, de 0 a 4
	ld e,a			;6445
	ld d,000h		;6446
	add hl,de			;6448
	ld a,(hl)			;6449
	ld b,004h		;644a
	add a,b			;644c
	cp 013h		;644d
	jr c,orden_derecha_dibujo		;644f
	ld a,008h		;6451
orden_derecha_dibujo:
	ld (hl),a			;6453
	ld (0e704h),a		;6454   ; el dibujo del guardia
	jr orden_derecha_fin		;6457
orden_derecha_cuerda:
	ld hl,0e842h		;6459   ; colgado: 20, 24, 28
	ld a,(0e710h)		;645c   ; el numero del guardia, de 0 a 4
	ld e,a			;645f
	ld d,000h		;6460
	add hl,de			;6462
	ld a,(hl)			;6463
	ld b,004h		;6464
	add a,b			;6466
	cp 02bh		;6467
	jr c,orden_derecha_cuelga		;6469
	ld a,020h		;646b
orden_derecha_cuelga:
	ld (hl),a			;646d
	ld (0e704h),a		;646e   ; el dibujo del guardia
orden_derecha_fin:
	jp orden_fin		;6471
orden_arriba:
	xor a			;6474
	ld (0e70fh),a		;6475   ; los turnos que le quedan dentro del agujero, a cero
	ld (0e731h),a		;6478   ; va subiendo
orden_sale_agujero:		; Lo mismo que subir, pero sin olvidar el agujero: ahi no hay escalera
	ld a,(0e702h)		;647b   ; el punto de alto dentro de su casilla (5 es el centro)
	cp 004h		;647e
	jr z,orden_arriba_mira		;6480
	cp 005h		;6482
	jr nz,orden_arriba_anda		;6484
orden_arriba_mira:
	ld a,(0e700h)		;6486   ; la fila del guardia
	and a			;6489   ; la fila 0
	jp z,orden_arriba_fin		;648a
	ld e,a			;648d
	dec e			;648e
	ld a,(0e701h)		;648f   ; la columna del guardia
	ld d,a			;6492
	call casilla		;6493   ; su direccion en el mapa
	ld a,(hl)			;6496
	cp 002h		;6497   ; ladrillo o piedra encima: no
	jr z,orden_arriba_fin		;6499
	cp 003h		;649b   ; piedra?
	jr z,orden_arriba_fin		;649d
orden_arriba_anda:
	call choca_arriba		;649f   ; otro guardia encima?
	ld a,(0e716h)		;64a2   ; otro guardia le cierra el paso
	and a			;64a5
	jr nz,orden_arriba_fin		;64a6
	ld a,001h		;64a8   ; subiendo: no se cae
	ld (0e731h),a		;64aa   ; va subiendo
	ld hl,0e737h		;64ad   ; la Y del guardia
	dec (hl)			;64b0   ; dos puntos arriba
	dec (hl)			;64b1
	call centra_x_guardia		;64b2
	call guardia_coge		;64b5
	xor a			;64b8
	ld (0e70fh),a		;64b9   ; ya no esta en el agujero
anima_guardia_escalera:
	ld hl,0e833h		;64bc   ; 38, 3C y 40
	ld a,(0e710h)		;64bf   ; el numero del guardia, de 0 a 4
	ld e,a			;64c2
	ld d,000h		;64c3
	add hl,de			;64c5
	ld a,(hl)			;64c6
	ld b,004h		;64c7
	add a,b			;64c9
	cp 043h		;64ca
	jr c,anima_guardia_pon		;64cc
	ld a,038h		;64ce
anima_guardia_pon:
	ld (hl),a			;64d0
	ld (0e704h),a		;64d1   ; el dibujo del guardia
orden_arriba_fin:
	jp orden_fin		;64d4
orden_abajo:
	xor a			;64d7
	ld (0e70fh),a		;64d8   ; los turnos que le quedan dentro del agujero, a cero
	ld (0e731h),a		;64db   ; va subiendo
	ld a,(0e700h)		;64de   ; la fila del guardia
	ld e,a			;64e1   ; la casilla de debajo
	inc e			;64e2
	ld a,(0e701h)		;64e3   ; la columna del guardia
	ld d,a			;64e6
	call casilla		;64e7   ; su direccion en el mapa
	ld a,(0e702h)		;64ea   ; el punto de alto dentro de su casilla (5 es el centro)
	cp 004h		;64ed
	jr z,orden_abajo_mira		;64ef
	cp 005h		;64f1
	jr nz,orden_abajo_anda		;64f3
orden_abajo_mira:
	ld a,(0e700h)		;64f5   ; la fila del guardia
	cp 00fh		;64f8   ; la fila 15 es el fondo
	jr z,orden_abajo_fin		;64fa
	ld a,(hl)			;64fc
	cp 002h		;64fd   ; ladrillo o piedra: no
	jr z,orden_abajo_fin		;64ff
	cp 003h		;6501   ; piedra?
	jr z,orden_abajo_fin		;6503
orden_abajo_anda:
	ld bc,orden_abajo_ya		;6505   ; si no hay otro guardia debajo
	jp choca_abajo		;6508
orden_abajo_ya:
	ld hl,0e737h		;650b   ; la Y del guardia
	inc (hl)			;650e   ; dos puntos abajo
	inc (hl)			;650f
	call centra_x_guardia		;6510
	call guardia_coge		;6513
	ld a,(de)			;6516   ; DE trae la casilla de debajo, la que 624F guardo en la pila. Pero si 5EE5 acaba de mirar un lingote, DE es (columna, fila) y esto lee la BIOS: solo cambia el dibujo
	and a			;6517
	jr z,orden_abajo_dibujo		;6518
	cp 001h		;651a
	jr z,orden_abajo_dibujo		;651c
	cp 0ffh		;651e
	jr z,orden_abajo_dibujo		;6520
	jp anima_guardia_escalera		;6522
orden_abajo_dibujo:
	ld a,044h		;6525   ; los brazos en alto
	ld (0e704h),a		;6527   ; el dibujo del guardia
orden_abajo_fin:
	jp orden_fin		;652a

; ----------------------------------------------------------------------
; ===== LA CABEZA DEL GUARDIA ===== Si esta en la fila del corredor y puede llegar andando, va hacia el. Si no, recorre las casillas de su fila a las que llega sin caerse y en cada escalera, y en cada sitio por donde bajar, mira a que fila le llevaria. Se queda con la que mas le acerca, y prefiere quedar por encima del corredor que por debajo
; ----------------------------------------------------------------------
elige_orden:		; Columna en D, fila en E. A la orden, en A
	ld a,d			;652d
	ld (0e707h),a		;652e   ; la columna desde la que se busca
	ld a,e			;6531
	ld (0e708h),a		;6532   ; la fila desde la que se busca
	call casilla		;6535   ; su direccion en el mapa
	ld a,(hl)			;6538
	cp 0ffh		;6539   ; en un agujero
	jr nz,elige_misma_fila		;653b
	ld a,(0e70fh)		;653d   ; y se le acabo el tiempo
	cp 001h		;6540
	jp nz,elige_misma_fila		;6542
	xor a			;6545
	ld (0e70fh),a		;6546   ; los turnos que le quedan dentro del agujero, a cero
	ld a,005h		;6549   ; 5: salir
	ret			;654b
elige_misma_fila:
	ld a,(0e802h)		;654c   ; la fila del corredor
	ld b,a			;654f
	ld a,(0e708h)		;6550   ; la fila desde la que se busca
	cp b			;6553   ; el corredor esta en otra fila
	jp nz,elige_busca		;6554
	ld a,(0e707h)		;6557   ; la columna desde la que se busca
	ld (0e70dh),a		;655a   ; la columna que se esta mirando
	ld hl,0e803h		;655d   ; la columna del corredor
	cp (hl)			;6560
	jr nc,elige_ve_izquierda		;6561   ; a que lado queda?
elige_ve_derecha:
	ld hl,0e70dh		;6563   ; la columna que se esta mirando
	inc (hl)			;6566   ; la columna siguiente
	ld a,(0e708h)		;6567   ; la fila desde la que se busca
	ld e,a			;656a
	ld a,(0e70dh)		;656b   ; la columna que se esta mirando
	ld d,a			;656e
	call casilla		;656f   ; su direccion en el mapa
	ld a,(hl)			;6572
	cp 005h		;6573   ; escalera o cuerda: se pasa
	jr z,elige_ve_derecha_paso		;6575
	cp 004h		;6577   ; cuerda?
	jr z,elige_ve_derecha_paso		;6579
	ld a,(0e708h)		;657b   ; la fila desde la que se busca
	cp 00fh		;657e   ; en el fondo se anda siempre
	jr z,elige_ve_derecha_paso		;6580
	ld e,a			;6582
	inc e			;6583   ; si no, tiene que haber suelo
	ld a,(0e70dh)		;6584   ; la columna que se esta mirando
	ld d,a			;6587
	call casilla		;6588   ; su direccion en el mapa
	ld a,(hl)			;658b
	and a			;658c
	jr z,elige_busca		;658d   ; no lo hay: por ahi no llega
	cp 001h		;658f
	jr z,elige_busca		;6591
elige_ve_derecha_paso:
	ld a,(0e803h)		;6593   ; la columna del corredor
	ld b,a			;6596
	ld a,(0e70dh)		;6597   ; la columna que se esta mirando
	cp b			;659a
	jr nz,elige_ve_derecha		;659b   ; hasta llegar a la columna del corredor
	ld a,002h		;659d   ; 2: derecha
	ret			;659f
elige_ve_izquierda:
	ld hl,0e70dh		;65a0   ; la columna que se esta mirando
	dec (hl)			;65a3   ; la columna de antes
	ld a,(0e708h)		;65a4   ; la fila desde la que se busca
	cp 00fh		;65a7
	jr z,elige_ve_izquierda_paso		;65a9
	ld e,a			;65ab
	ld a,(0e70dh)		;65ac   ; la columna que se esta mirando
	ld d,a			;65af
	call casilla		;65b0   ; su direccion en el mapa
	ld a,(hl)			;65b3
	cp 005h		;65b4   ; escalera o cuerda: se pasa
	jr z,elige_ve_izquierda_paso		;65b6
	cp 004h		;65b8   ; cuerda?
	jr z,elige_ve_izquierda_paso		;65ba
	inc e			;65bc
	ld a,(0e70dh)		;65bd   ; la columna que se esta mirando
	ld d,a			;65c0
	call casilla		;65c1   ; su direccion en el mapa
	ld a,(hl)			;65c4
	and a			;65c5
	jr z,elige_busca		;65c6   ; no hay suelo: por ahi no llega
	cp 001h		;65c8
	jr z,elige_busca		;65ca
elige_ve_izquierda_paso:
	ld a,(0e803h)		;65cc   ; la columna del corredor
	ld b,a			;65cf
	ld a,(0e70dh)		;65d0   ; la columna que se esta mirando
	cp b			;65d3
	jr nz,elige_ve_izquierda		;65d4   ; hasta llegar a la columna del corredor
	ld a,001h		;65d6   ; 1: izquierda
	ret			;65d8
elige_busca:
	xor a			;65d9
	ld (0e70ah),a		;65da   ; de momento, quieto
	ld a,0ffh		;65dd   ; la peor nota posible
	ld (0e709h),a		;65df   ; la mejor nota hasta ahora
	ld a,(0e707h)		;65e2   ; la columna desde la que se busca
	ld d,a			;65e5
	ld a,(0e708h)		;65e6   ; la fila desde la que se busca
	ld e,a			;65e9
	call mide_fila		;65ea   ; hasta donde llega a cada lado
	call mira_aqui		;65ed   ; donde esta: subir o bajar
	call mira_izquierda		;65f0   ; por la izquierda
	call mira_derecha		;65f3   ; por la derecha
	ld a,(0e70ah)		;65f6   ; la mejor de todas
	ret			;65f9
mide_fila:		; E70C, la columna mas a la izquierda a la que llega andando; E70B, la mas a la derecha
	ld a,d			;65fa
	ld (0e70ch),a		;65fb   ; el limite por la izquierda
	ld (0e70bh),a		;65fe   ; el limite por la derecha
	ld c,e			;6601
mide_izquierda:
	ld a,(0e70ch)		;6602   ; el limite por la izquierda
	cp 002h		;6605   ; la primera columna
	jr z,mide_derecha		;6607
	ld e,c			;6609
	ld d,a			;660a
	dec d			;660b
	call casilla		;660c   ; su direccion en el mapa
	ld a,(hl)			;660f
	cp 002h		;6610   ; una pared
	jr z,mide_derecha		;6612
	cp 003h		;6614   ; piedra?
	jr z,mide_derecha		;6616
	cp 005h		;6618   ; una escalera o una cuerda: se pasa
	jr z,mide_izquierda_sigue		;661a
	cp 004h		;661c   ; cuerda?
	jr z,mide_izquierda_sigue		;661e
	ld a,c			;6620
	cp 00fh		;6621   ; el fondo
	jr z,mide_izquierda_sigue		;6623
	ld de,00020h		;6625
	add hl,de			;6628
	ld a,(hl)			;6629
	cp 0ffh		;662a   ; con suelo debajo se pasa; los agujeros tambien valen
	jr z,mide_izquierda_sigue		;662c
	cp 002h		;662e   ; ladrillo?
	jr z,mide_izquierda_sigue		;6630
	cp 003h		;6632   ; piedra?
	jr z,mide_izquierda_sigue		;6634
	cp 005h		;6636   ; escalera?
	jr nz,mide_izquierda_cae		;6638
mide_izquierda_sigue:
	ld a,(0e70ch)		;663a   ; el limite por la izquierda
	dec a			;663d
	ld (0e70ch),a		;663e   ; el limite por la izquierda
	cp 002h		;6641
	jp nc,mide_izquierda		;6643
mide_izquierda_cae:
	ld hl,0e70ch		;6646   ; sin suelo: llega hasta ahi, pero no mas
	dec (hl)			;6649
mide_derecha:
	ld a,(0e70bh)		;664a   ; el limite por la derecha
	cp 01dh		;664d   ; la ultima columna
	jr z,mide_fin		;664f
	ld e,c			;6651
	ld a,(0e70bh)		;6652   ; el limite por la derecha
	ld d,a			;6655
	inc d			;6656
	call casilla		;6657   ; su direccion en el mapa
	ld a,(hl)			;665a
	cp 002h		;665b   ; una pared
	jr z,mide_fin		;665d
	cp 003h		;665f   ; piedra?
	jr z,mide_fin		;6661
	cp 005h		;6663   ; escalera?
	jr z,mide_derecha_sigue		;6665
	cp 004h		;6667   ; cuerda?
	jr z,mide_derecha_sigue		;6669
	ld a,c			;666b
	cp 00fh		;666c
	jr z,mide_derecha_sigue		;666e
	ld de,00020h		;6670
	add hl,de			;6673
	ld a,(hl)			;6674
	cp 0ffh		;6675   ; con suelo debajo se pasa
	jr z,mide_derecha_sigue		;6677
	cp 002h		;6679   ; ladrillo?
	jr z,mide_derecha_sigue		;667b
	cp 003h		;667d   ; piedra?
	jr z,mide_derecha_sigue		;667f
	cp 005h		;6681   ; escalera?
	jr nz,mide_derecha_cae		;6683
mide_derecha_sigue:
	ld hl,0e70bh		;6685   ; el limite por la derecha
	inc (hl)			;6688
	jp mide_derecha		;6689
mide_derecha_cae:
	ld hl,0e70bh		;668c   ; el limite por la derecha
	inc (hl)			;668f
mide_fin:
	ret			;6690
nota:		; Lo bueno que es acabar en la fila A. En la del corredor, los pasos de lado; por encima, 100 mas las filas; por debajo, 200 mas las filas. Gana la nota mas baja
	ld c,a			;6691
	ld a,(0e802h)		;6692   ; la fila del corredor
	cp c			;6695   ; la misma?
	jr nz,nota_otra_fila		;6696
	ld a,(0e701h)		;6698   ; la columna del guardia
	cp b			;669b
	jr nc,nota_izquierda		;669c
	ld e,a			;669e
	ld a,b			;669f
	and a			;66a0
	sbc a,e			;66a1
	ret			;66a2
nota_izquierda:
	ld a,(0e701h)		;66a3   ; la columna del guardia
	and a			;66a6
	sbc a,b			;66a7
	ret			;66a8
nota_otra_fila:
	jr nc,nota_encima		;66a9
	ld d,a			;66ab
	ld a,c			;66ac
	and a			;66ad
	sbc a,d			;66ae
	add a,0c8h		;66af   ; por debajo del corredor
	ret			;66b1
nota_encima:
	and a			;66b2
	sbc a,c			;66b3
	add a,064h		;66b4   ; por encima
	ret			;66b6
mira_derecha:
	ld a,(0e70bh)		;66b7   ; el limite por la derecha
	ld hl,0e707h		;66ba   ; la columna desde la que se busca
	cp (hl)			;66bd   ; ha llegado a donde esta el guardia
	ret z			;66be
	ld a,(0e708h)		;66bf   ; la fila desde la que se busca
	cp 00fh		;66c2   ; en el fondo no se baja mas
	jr z,mira_derecha_sube		;66c4
	ld e,a			;66c6
	inc e			;66c7
	ld a,(0e70bh)		;66c8   ; el limite por la derecha
	ld d,a			;66cb
	call casilla		;66cc   ; su direccion en el mapa
	ld a,(hl)			;66cf
	cp 0ffh		;66d0   ; se puede bajar por ahi?
	jr z,mira_derecha_sube		;66d2
	cp 002h		;66d4   ; ladrillo?
	jr z,mira_derecha_sube		;66d6
	cp 003h		;66d8   ; piedra?
	jr z,mira_derecha_sube		;66da
	ld a,(0e70bh)		;66dc   ; el limite por la derecha
	ld d,a			;66df
	ld a,(0e708h)		;66e0   ; la fila desde la que se busca
	ld e,a			;66e3
	call hasta_donde_baja		;66e4   ; hasta que fila
	ld hl,0e70bh		;66e7   ; el limite por la derecha
	ld b,(hl)			;66ea
	call nota		;66eb
	ld hl,0e709h		;66ee   ; la mejor nota hasta ahora
	cp (hl)			;66f1   ; no mejora
	jr nc,mira_derecha_sube		;66f2
	ld (0e709h),a		;66f4   ; la mejor nota hasta ahora
	ld a,002h		;66f7   ; 2: derecha
	ld (0e70ah),a		;66f9   ; la orden de esa nota
mira_derecha_sube:
	ld a,(0e708h)		;66fc   ; la fila desde la que se busca
	and a			;66ff
	jr z,mira_derecha_otra		;6700
	ld e,a			;6702
	ld a,(0e70bh)		;6703   ; el limite por la derecha
	ld d,a			;6706
	call casilla		;6707   ; su direccion en el mapa
	ld a,(hl)			;670a
	cp 005h		;670b   ; hay una escalera?
	jr nz,mira_derecha_otra		;670d
	ld a,(0e708h)		;670f   ; la fila desde la que se busca
	ld e,a			;6712
	ld a,(0e70bh)		;6713   ; el limite por la derecha
	ld d,a			;6716
	call hasta_donde_sube		;6717   ; hasta que fila sube
	ld hl,0e70bh		;671a   ; el limite por la derecha
	ld b,(hl)			;671d
	call nota		;671e
	ld hl,0e709h		;6721   ; la mejor nota hasta ahora
	cp (hl)			;6724   ; no mejora
	jr nc,mira_derecha_otra		;6725
	ld (0e709h),a		;6727   ; la mejor nota hasta ahora
	ld a,002h		;672a   ; 2: derecha
	ld (0e70ah),a		;672c   ; la orden de esa nota
mira_derecha_otra:
	ld hl,0e70bh		;672f   ; el limite por la derecha
	dec (hl)			;6732   ; una columna menos
	jp mira_derecha		;6733
mira_izquierda:
	ld a,(0e70ch)		;6736   ; el limite por la izquierda
	ld hl,0e707h		;6739   ; la columna desde la que se busca
	cp (hl)			;673c   ; ha llegado a donde esta el guardia
	ret z			;673d
	ld a,(0e708h)		;673e   ; la fila desde la que se busca
	cp 00fh		;6741
	jr z,mira_izquierda_sube		;6743
	ld e,a			;6745
	inc e			;6746
	ld a,(0e70ch)		;6747   ; el limite por la izquierda
	ld d,a			;674a
	call casilla		;674b   ; su direccion en el mapa
	ld a,(hl)			;674e
	cp 0ffh		;674f   ; se puede bajar por ahi?
	jr z,mira_izquierda_sube		;6751
	cp 002h		;6753   ; ladrillo?
	jr z,mira_izquierda_sube		;6755
	cp 003h		;6757   ; piedra?
	jr z,mira_izquierda_sube		;6759
	ld a,(0e70ch)		;675b   ; el limite por la izquierda
	ld d,a			;675e
	ld a,(0e708h)		;675f   ; la fila desde la que se busca
	ld e,a			;6762
	call hasta_donde_baja		;6763   ; hasta que fila
	ld hl,0e70ch		;6766   ; el limite por la izquierda
	ld b,(hl)			;6769
	call nota		;676a
	ld hl,0e709h		;676d   ; la mejor nota hasta ahora
	cp (hl)			;6770
	jr nc,mira_izquierda_sube		;6771
	ld (0e709h),a		;6773   ; la mejor nota hasta ahora
	ld a,001h		;6776   ; 1: izquierda
	ld (0e70ah),a		;6778   ; la orden de esa nota
mira_izquierda_sube:
	ld a,(0e708h)		;677b   ; la fila desde la que se busca
	ld e,a			;677e
	and a			;677f
	jr z,mira_izquierda_otra		;6780
	ld a,(0e70ch)		;6782   ; el limite por la izquierda
	ld d,a			;6785
	call casilla		;6786   ; su direccion en el mapa
	ld a,(hl)			;6789
	cp 005h		;678a   ; hay una escalera?
	jr nz,mira_izquierda_otra		;678c
	ld a,(0e708h)		;678e   ; la fila desde la que se busca
	ld e,a			;6791
	ld a,(0e70ch)		;6792   ; el limite por la izquierda
	ld d,a			;6795
	call hasta_donde_sube		;6796   ; hasta que fila sube
	ld hl,0e70ch		;6799   ; el limite por la izquierda
	ld b,(hl)			;679c
	call nota		;679d
	ld hl,0e709h		;67a0   ; la mejor nota hasta ahora
	cp (hl)			;67a3
	jr nc,mira_izquierda_otra		;67a4
	ld (0e709h),a		;67a6   ; la mejor nota hasta ahora
	ld a,001h		;67a9   ; 1: izquierda
	ld (0e70ah),a		;67ab   ; la orden de esa nota
mira_izquierda_otra:
	ld hl,0e70ch		;67ae   ; el limite por la izquierda
	inc (hl)			;67b1   ; una columna mas
	jp mira_izquierda		;67b2
mira_aqui:
	ld a,(0e708h)		;67b5   ; la fila desde la que se busca
	cp 00fh		;67b8
	jp z,mira_aqui_sube		;67ba
	ld e,a			;67bd
	inc e			;67be
	ld a,(0e707h)		;67bf   ; la columna desde la que se busca
	ld d,a			;67c2
	call casilla		;67c3   ; su direccion en el mapa
	ld a,(hl)			;67c6
	cp 0ffh		;67c7   ; se puede bajar?
	jr z,mira_aqui_sube		;67c9
	cp 002h		;67cb   ; ladrillo?
	jr z,mira_aqui_sube		;67cd
	cp 003h		;67cf   ; piedra?
	jr z,mira_aqui_sube		;67d1
	ld a,(0e707h)		;67d3   ; la columna desde la que se busca
	ld d,a			;67d6
	ld a,(0e708h)		;67d7   ; la fila desde la que se busca
	ld e,a			;67da
	call hasta_donde_baja		;67db   ; hasta que fila
	ld hl,0e707h		;67de   ; la columna desde la que se busca
	ld b,(hl)			;67e1
	call nota		;67e2
	ld hl,0e709h		;67e5   ; la mejor nota hasta ahora
	cp (hl)			;67e8
	jr nc,mira_aqui_sube		;67e9
	ld (0e709h),a		;67eb   ; la mejor nota hasta ahora
	ld a,004h		;67ee   ; 4: abajo
	ld (0e70ah),a		;67f0   ; la orden de esa nota
mira_aqui_sube:
	ld a,(0e708h)		;67f3   ; la fila desde la que se busca
	and a			;67f6
	ret z			;67f7
	ld e,a			;67f8
	ld a,(0e707h)		;67f9   ; la columna desde la que se busca
	ld d,a			;67fc
	call casilla		;67fd   ; su direccion en el mapa
	ld a,(hl)			;6800
	cp 005h		;6801   ; hay una escalera?
	ret nz			;6803
	ld a,(0e707h)		;6804   ; la columna desde la que se busca
	ld d,a			;6807
	ld a,(0e708h)		;6808   ; la fila desde la que se busca
	ld e,a			;680b
	call hasta_donde_sube		;680c   ; hasta que fila sube
	ld hl,0e707h		;680f   ; la columna desde la que se busca
	ld b,(hl)			;6812
	call nota		;6813
	ld hl,0e709h		;6816   ; la mejor nota hasta ahora
	cp (hl)			;6819
	ret nc			;681a
	ld (0e709h),a		;681b   ; la mejor nota hasta ahora
	ld a,003h		;681e   ; 3: arriba
	ld (0e70ah),a		;6820   ; la orden de esa nota
	ret			;6823
hasta_donde_sube:		; La fila a la que llega por esta escalera: se para antes si a la altura del corredor puede salir a un lado
	ld b,d			;6824
	ld c,e			;6825
sube_fila:
	ld d,b			;6826
	ld e,c			;6827
	call casilla		;6828   ; su direccion en el mapa
	ld a,(hl)			;682b
	cp 005h		;682c   ; se acabo la escalera
	jr nz,sube_fin		;682e
	ld a,d			;6830
	cp 002h		;6831   ; en la primera columna no hay izquierda
	jr z,sube_derecha		;6833
	dec hl			;6835
	ld a,(hl)			;6836
	cp 0ffh		;6837   ; por la izquierda hay suelo?
	jr z,sube_sale_izquierda		;6839
	cp 002h		;683b   ; ladrillo?
	jr z,sube_sale_izquierda		;683d
	cp 003h		;683f   ; piedra?
	jr z,sube_sale_izquierda		;6841
	cp 005h		;6843   ; escalera?
	jr z,sube_sale_izquierda		;6845
	ld de,00020h		;6847
	and a			;684a
	sbc hl,de		;684b
	ld a,(hl)			;684d
	cp 004h		;684e   ; o una cuerda?
	jr nz,sube_derecha		;6850
sube_sale_izquierda:
	dec c			;6852
	ld a,(0e802h)		;6853   ; la fila del corredor
	cp c			;6856   ; ya esta a la altura del corredor o por encima
	jr nc,sube_fin		;6857
	inc c			;6859
sube_derecha:
	ld a,c			;685a
	cp 01dh		;685b   ; compara la fila con 29, que es un limite de columnas: no se cumple nunca
	jr z,sube_otra		;685d
	ld d,b			;685f
	inc d			;6860
	ld e,c			;6861
	call casilla		;6862   ; su direccion en el mapa
	ld a,(hl)			;6865
	cp 0ffh		;6866   ; por la derecha hay suelo?
	jr z,sube_sale_derecha		;6868
	cp 002h		;686a   ; ladrillo?
	jr z,sube_sale_derecha		;686c
	cp 003h		;686e   ; piedra?
	jr z,sube_sale_derecha		;6870
	cp 005h		;6872   ; escalera?
	jr z,sube_sale_derecha		;6874
	ld de,00020h		;6876
	and a			;6879
	sbc hl,de		;687a
	ld a,(hl)			;687c
	cp 004h		;687d   ; o una cuerda?
	jr nz,sube_otra		;687f
sube_sale_derecha:
	dec c			;6881
	ld a,(0e802h)		;6882   ; la fila del corredor
	cp c			;6885   ; ya esta a la altura del corredor o por encima
	jr nc,sube_fin		;6886
	inc c			;6888
sube_otra:
	ld a,001h		;6889
	cp c			;688b
	jr nc,sube_fin		;688c
	dec c			;688e
	jp sube_fila		;688f
sube_fin:
	ld a,c			;6892
	ret			;6893
hasta_donde_baja:		; La fila a la que llega bajando o cayendo por esta columna
	ld b,d			;6894
	ld c,e			;6895
baja_fila:
	ld d,b			;6896
	ld e,c			;6897
	inc e			;6898
	call casilla		;6899   ; su direccion en el mapa
	ld a,(hl)			;689c
	cp 0ffh		;689d   ; suelo: no baja mas
	jr z,baja_fin		;689f
	cp 002h		;68a1   ; ladrillo?
	jr z,baja_fin		;68a3
	cp 003h		;68a5   ; piedra?
	jr z,baja_fin		;68a7
	ld de,00020h		;68a9
	and a			;68ac
	sbc hl,de		;68ad
	ld a,(hl)			;68af
	and a			;68b0
	jp z,baja_otra		;68b1   ; aire: sigue cayendo
	ld a,c			;68b4
	cp 002h		;68b5   ; compara la fila con 2, que es un limite de columnas: en la fila 2 no mira la izquierda
	jp z,baja_derecha		;68b7
	dec hl			;68ba
	ld a,(hl)			;68bb
	cp 004h		;68bc   ; a la izquierda, una cuerda?
	jr z,baja_sale_izquierda		;68be
	ld de,00020h		;68c0
	add hl,de			;68c3
	ld a,(hl)			;68c4
	cp 0ffh		;68c5   ; o suelo?
	jr z,baja_sale_izquierda		;68c7
	cp 002h		;68c9   ; ladrillo?
	jr z,baja_sale_izquierda		;68cb
	cp 003h		;68cd   ; piedra?
	jr z,baja_sale_izquierda		;68cf
	cp 005h		;68d1   ; escalera?
	jr nz,baja_derecha		;68d3
baja_sale_izquierda:
	ld a,(0e802h)		;68d5   ; la fila del corredor
	cp c			;68d8
	jr z,baja_fin		;68d9   ; ya esta a la altura del corredor o por debajo
	jr c,baja_fin		;68db
baja_derecha:
	ld a,b			;68dd
	cp 01dh		;68de
	jp nc,baja_otra		;68e0   ; la ultima columna no tiene derecha
	inc a			;68e3
	ld d,a			;68e4
	ld e,c			;68e5
	call casilla		;68e6   ; su direccion en el mapa
	ld a,(hl)			;68e9
	cp 004h		;68ea   ; a la derecha, una cuerda?
	jr z,baja_sale_derecha		;68ec
	ld de,00020h		;68ee
	add hl,de			;68f1
	ld a,(hl)			;68f2
	cp 005h		;68f3   ; o suelo?
	jr z,baja_sale_derecha		;68f5
	cp 0ffh		;68f7   ; agujero abierto?
	jr z,baja_sale_derecha		;68f9
	cp 002h		;68fb   ; ladrillo?
	jr z,baja_sale_derecha		;68fd
	cp 003h		;68ff   ; piedra?
	jr nz,baja_otra		;6901
baja_sale_derecha:
	ld a,(0e802h)		;6903   ; la fila del corredor
	cp c			;6906
	jr z,baja_fin		;6907   ; ya esta a la altura del corredor o por debajo
	jr c,baja_fin		;6909
baja_otra:
	inc c			;690b
	ld a,c			;690c
	cp 010h		;690d   ; el fondo
	jr nc,baja_fondo		;690f
	jp baja_fila		;6911
baja_fondo:
	ld a,00fh		;6914
	ret			;6916
baja_fin:
	ld a,c			;6917
	ret			;6918

; ----------------------------------------------------------------------
; ===== EL MENU DE ESC ===== A una vida menos, L mas despacio, H mas deprisa, C otro color de ladrillo, S sonido, ESC sigue
; ----------------------------------------------------------------------
menu:
	ld a,007h		;6919
	call 00141h		;691b   ; BIOS SNSMAT - Returns the value of the specified line from the keyboard matrix
	cp 0ffh		;691e   ; que suelten ESC
	jr nz,menu		;6920
	ld a,(0e8a3h)		;6922   ; el efecto que sonaba, guardado
	ld (0e8e9h),a		;6925   ; el efecto que sonaba al abrir el menu
	call calla		;6928   ; calla
	ld a,(0e8a4h)		;692b   ; los avisos entre el juego y la interrupcion
	or 001h		;692e   ; que nadie espere a los sprites
	ld (0e8a4h),a		;6930   ; los avisos entre el juego y la interrupcion
	ld hl,interrupcion_menu		;6933   ; mientras el menu esta abierto manda otra interrupcion
	ld (0fd9bh),hl		;6936
	ld a,(0e8a4h)		;6939   ; los avisos entre el juego y la interrupcion
	res 0,a		;693c
	ld (0e8a4h),a		;693e   ; los avisos entre el juego y la interrupcion
menu_otra_vez:		; Aqui se vuelve despues de cada tecla que no cierra el menu
	ld a,018h		;6941   ; fuera de la cuenta de seis: el rotulo del final no se mueve
	ld (0e875h),a		;6943   ; la cuenta de seis cuadros
	ld a,005h		;6946   ; las vidas, en la columna 5
	ld (0e86ch),a		;6948   ; la columna donde van las vidas
	ld a,012h		;694b   ; y la fila 18
	ld (0e86dh),a		;694d   ; y su fila
	ld a,061h		;6950   ; que la interrupcion pinte el texto, las vidas y el cursor
	ld (0e8a2h),a		;6952   ; que falta por pintar en el menu
	ld a,040h		;6955   ; y los sprites
	ld (0e9f2h),a		;6957   ; mas cosas que pintar en el menu
	call con_interrupcion		;695a   ; ya puede entrar la interrupcion
	ei			;695d
	ld hl,(0e868h)		;695e   ; las vidas
	ld de,0e892h		;6961   ; las cifras de las vidas
	call a_cifras		;6964
menu_espera:
	call fila_siguiente		;6967   ; una fila del teclado
	ld hl,06a8bh		;696a   ; las seis teclas del menu
	ld de,menu_espera		;696d   ; si no es ninguna, a esperar otra vez
	ld a,008h		;6970   ; dice ocho, pero en la tabla hay seis: las otras dos comparan con el codigo que viene detras, y no se cumplen nunca
	jp busca_tecla		;6972
suelta_teclas:		; Espera a que no quede ninguna tecla apretada
	ld b,009h		;6975   ; las diez filas
suelta_teclas_fila:
	ld a,b			;6977
	call 00141h		;6978   ; BIOS SNSMAT - Returns the value of the specified line from the keyboard matrix
	cp 0ffh		;697b
	jr nz,suelta_teclas		;697d
	dec b			;697f
	jp p,suelta_teclas_fila		;6980
	ret			;6983
fila_siguiente:		; Lee una fila distinta cada vez, de la 8 a la 0. B la fila, C lo que da
	jr fila_siguiente_lee		;6984
fila_siguiente_vuelta:
	ld a,009h		;6986
	ld (0e876h),a		;6988   ; la fila del teclado que toca
fila_siguiente_lee:
	ld a,(0e876h)		;698b   ; la fila del teclado que toca
	sub 001h		;698e
	jr c,fila_siguiente_vuelta		;6990   ; acabada la 0, otra vez arriba
	ld (0e876h),a		;6992   ; la fila del teclado que toca
	ld b,a			;6995
	call 00141h		;6996   ; BIOS SNSMAT - Returns the value of the specified line from the keyboard matrix
	ld c,a			;6999
	ret			;699a
menu_cierra:
	call sin_interrupcion		;699b   ; que la interrupcion no toque el VDP mientras tanto
	call sin_sprites		;699e   ; sin sprites
	ld a,(0e8a4h)		;69a1   ; los avisos entre el juego y la interrupcion
	and 0feh		;69a4
	ld (0e8a4h),a		;69a6   ; los avisos entre el juego y la interrupcion
	call rotulos		;69a9   ; los rotulos, encima del texto del menu
	call vidas_y_nivel		;69ac
	ld hl,043eah		;69af   ; la interrupcion de la partida
	ld (0fd9bh),hl		;69b2
	call con_interrupcion		;69b5   ; ya puede entrar la interrupcion
	ret			;69b8
interrupcion_menu:		; H.KEYI con el menu abierto
	pop af			;69b9   ; la vuelta a la BIOS, a la basura
	call 0013eh		;69ba   ; BIOS RDVDP - Reads VDP status register | apaga el aviso del VDP
	call sin_interrupcion		;69bd   ; que la interrupcion no toque el VDP mientras tanto
	ld hl,0e9f9h		;69c0   ; bit 7: hay una interrupcion en marcha
	bit 7,(hl)		;69c3
	jp nz,interrupcion_menu_fin		;69c5   ; ya habia una en marcha
	set 7,(hl)		;69c8
	call menu_pinta		;69ca   ; texto, vidas y cursor
	call menu_pinta_mas		;69cd   ; y los sprites
	call cuenta_parpadeo		;69d0   ; el parpadeo
	call sonido		;69d3   ; el sonido
	call cuenta_de_tres		;69d6
interrupcion_menu_fin:
	ld hl,0e9f9h		;69d9   ; bit 7: hay una interrupcion en marcha
	res 7,(hl)		;69dc
	call con_interrupcion		;69de   ; ya puede entrar la interrupcion
	pop ix		;69e1   ; los registros que guardo la BIOS, en su orden
	pop iy		;69e3
	pop af			;69e5
	pop bc			;69e6
	pop de			;69e7
	pop hl			;69e8
	ex af,af'			;69e9
	exx			;69ea
	pop af			;69eb
	pop bc			;69ec
	pop de			;69ed
	pop hl			;69ee
	ei			;69ef
	ret			;69f0
menu_pinta:		; Lo que digan los bits de E8A2
	ld a,(0e8a2h)		;69f1   ; que falta por pintar en el menu
	rra			;69f4
	jp c,pinta_menu		;69f5   ; bit 0: las tres lineas del menu
	rra			;69f8
	rra			;69f9
	rra			;69fa
	call c,pinta_puntos_ya		;69fb   ; bit 3: los puntos (nadie lo pone)
	rra			;69fe
	call c,pinta_nivel_ya		;69ff   ; bit 4: el nivel (nadie lo pone)
	rra			;6a02
	call c,pinta_vidas_ya		;6a03   ; bit 5: las vidas
	rra			;6a06
	call c,pinta_cursor_menu		;6a07   ; bit 6: el cursor
	rra			;6a0a
	call c,pinta_cursor_letra		;6a0b   ; bit 7: el cursor de una letra (nadie lo pone)
menu_pinta_fin:
	ret			;6a0e
menu_pinta_mas:		; Lo que digan los de E9F2, que solo vale 40: los demas son restos de un editor de niveles que aqui no esta
	ld a,(0e9f2h)		;6a0f   ; mas cosas que pintar en el menu
	rra			;6a12
	rra			;6a13
	rra			;6a14
	rra			;6a15
	call c,borra_tres_lineas		;6a16   ; bit 3: borra las tres lineas (nadie lo pone)
	rra			;6a19
	call c,pinta_cursor_letra		;6a1a   ; bit 4 (nadie lo pone)
	rra			;6a1d
	call c,borra_once		;6a1e   ; bit 5 (nadie lo pone)
	rra			;6a21
	call c,sprites		;6a22   ; bit 6: los sprites
	ret			;6a25
cuenta_parpadeo:
	ld a,(0e877h)		;6a26   ; la cuenta del parpadeo, de 0 a 31
	inc a			;6a29
	cp 020h		;6a2a   ; de 0 a 31
	jr c,cuenta_parpadeo_pon		;6a2c
	xor a			;6a2e
cuenta_parpadeo_pon:
	ld (0e877h),a		;6a2f   ; la cuenta del parpadeo, de 0 a 31, a cero
	ret			;6a32

; ----------------------------------------------------------------------
; ===== EL SONIDO ===== No hay musica: seis efectos en el canal A, uno cada vez. Cada bit de E8A3 pide uno, y el mas bajo manda
; ----------------------------------------------------------------------
sonido:
	ld a,(0e86fh)		;6a33   ; FF: sin sonido
	rra			;6a36
	jr c,sonido_acaba		;6a37   ; sonido quitado en el menu
	ld a,(0e8a3h)		;6a39   ; los efectos de sonido pedidos
	call nz,envolvente		;6a3c   ; la envolvente de siempre
	rra			;6a3f
	jp c,suena_muerte		;6a40   ; bit 0: la muerte
	rra			;6a43
	jp c,suena_lingote		;6a44   ; bit 1: un lingote
	rra			;6a47
	jp c,suena_pico		;6a48   ; bit 2: el pico
	rra			;6a4b
	jp c,suena_nivel		;6a4c   ; bit 3: nivel acabado
	rra			;6a4f
	jp c,suena_caida		;6a50   ; bit 4: el corredor cayendo
	rra			;6a53
	jp c,suena_guardia		;6a54   ; bit 5: un guardia en el agujero
sonido_acaba:
	call calla		;6a57   ; calla
	call tonos_al_principio		;6a5a
	xor a			;6a5d
	ld (0e8a3h),a		;6a5e   ; nada que tocar
sonido_fin:
	ret			;6a61
tonos_al_principio:
	ld a,03ch		;6a62
	ld (0e87bh),a		;6a64   ; el tono del pico
	ld (0e87dh),a		;6a67   ; el tono de la caida
	ld a,0ffh		;6a6a
	ld (0e87ch),a		;6a6c   ; el tono de nivel acabado
	ld (0e87eh),a		;6a6f   ; el tono del guardia atrapado
	ld a,0a0h		;6a72
	ld (0e879h),a		;6a74   ; el tono de la muerte
	ld a,032h		;6a77
	ld (0e87ah),a		;6a79   ; el tono del lingote
	ret			;6a7c
cuenta_de_tres:
	ld a,(0e878h)		;6a7d   ; la cuenta de tres cuadros
	inc a			;6a80
	cp 003h		;6a81
	jp c,cuenta_de_tres_pon		;6a83
	xor a			;6a86
cuenta_de_tres_pon:
	ld (0e878h),a		;6a87   ; la cuenta de tres cuadros, a cero
	ret			;6a8a

; ----------------------------------------------------------------------
; DATOS teclas_menu: Seis fichas: lo que da la fila con esa tecla apretada, la
;   fila y la rutina. A, L, H, ESC, S y C
;   0x6a8b..0x6aa3  (24 bytes)
DATA_teclas_menu:
	defb 0bfh,002h,0a3h,06ah	; 6a8b
	defb 0fdh,004h,0eah,06ah	; 6a8f
	defb 0dfh,003h,003h,06bh	; 6a93
	defb 0fbh,007h,01ch,06bh	; 6a97
	defb 0feh,005h,035h,06bh	; 6a9b
	defb 0feh,003h,0a9h,06ah	; 6a9f

; ======================================================================
; CODIGO 0x6aa3..0x6e99  (1014 bytes)
; ======================================================================


tecla_a:		; Rendirse: una vida menos
	call menu_cierra		;6aa3
	jp muere		;6aa6   ; entra en la muerte por el medio, con B = 0: mira E720 mas el numero de guardias. Con cinco cae en E725, el lingote del ultimo guardia movido; si lleva uno no muere ahi, y 4371 se pone a buscar guardias en su propio codigo hasta que da con dos bytes que le valen
tecla_c:		; Otro color de ladrillo
	ld hl,0e9eeh		;6aa9   ; bit 7, en partida; bit 6, cambiando el color
	set 6,(hl)		;6aac   ; para que 7065 sepa de donde viene
	ld b,032h		;6aae
	call pitido		;6ab0   ; un pitido
	ld a,(0e947h)		;6ab3   ; el color de los ladrillos
	inc a			;6ab6
	cp 00fh		;6ab7   ; del 2 al 14
	jp c,tecla_c_pon		;6ab9
	ld a,002h		;6abc
tecla_c_pon:
	ld (0e947h),a		;6abe   ; el color de los ladrillos
	add a,a			;6ac1   ; a la mitad alta
	add a,a			;6ac2
	add a,a			;6ac3
	add a,a			;6ac4
	ld (0e948h),a		;6ac5   ; el mismo color, en la mitad alta
	call sin_interrupcion		;6ac8   ; que la interrupcion no toque el VDP mientras tanto
	call dibuja_nivel		;6acb   ; vuelve a pintar el nivel. Como el mapa ya no tiene corredor, se va por 7065 a 6919 y no regresa: dos bytes de pila perdidos cada vez
	ld a,(0e8a4h)		;6ace   ; los avisos entre el juego y la interrupcion
	or 001h		;6ad1
	ld (0e8a4h),a		;6ad3   ; los avisos entre el juego y la interrupcion
	call con_interrupcion		;6ad6   ; ya puede entrar la interrupcion
tecla_c_suelta:
	ld a,003h		;6ad9
	call 00141h		;6adb   ; BIOS SNSMAT - Returns the value of the specified line from the keyboard matrix
	cp 0ffh		;6ade
	jr nz,tecla_c_suelta		;6ae0
	ld hl,0e9eeh		;6ae2   ; bit 7, en partida; bit 6, cambiando el color
	res 6,(hl)		;6ae5
	jp menu_otra_vez		;6ae7
tecla_l:		; Mas despacio
	ld a,(0e861h)		;6aea   ; los cuadros que dura una vuelta, menos uno
	inc a			;6aed
	ld b,007h		;6aee
	cp b			;6af0
	jr c,tecla_l_pon		;6af1   ; tope, seis: una vuelta cada siete cuadros
	ld a,006h		;6af3
tecla_l_pon:
	ld (0e861h),a		;6af5   ; los cuadros que dura una vuelta, menos uno
	ld (0e9f8h),a		;6af8   ; y la recuerda para el nivel siguiente
	ld b,032h		;6afb
	call pitido		;6afd   ; un pitido
	jp menu_otra_vez		;6b00
tecla_h:		; Mas deprisa
	ld a,(0e861h)		;6b03   ; los cuadros que dura una vuelta, menos uno
	dec a			;6b06
	ld b,002h		;6b07
	cp b			;6b09
	jr nc,tecla_h_pon		;6b0a   ; tope, dos: una vuelta cada tres cuadros
	ld a,002h		;6b0c
tecla_h_pon:
	ld (0e861h),a		;6b0e   ; los cuadros que dura una vuelta, menos uno
	ld (0e9f8h),a		;6b11   ; y la recuerda para el nivel siguiente
	ld b,032h		;6b14
	call pitido		;6b16   ; un pitido
	jp menu_otra_vez		;6b19
tecla_esc:		; Sigue la partida
	ld b,032h		;6b1c
	call pitido		;6b1e
	ld a,(0e8e9h)		;6b21   ; el efecto que sonaba
	ld (0e8a3h),a		;6b24   ; los efectos de sonido pedidos
	call menu_cierra		;6b27   ; fuera el menu
	call suelta_teclas		;6b2a
	ld hl,0e9eeh		;6b2d   ; bit 7, en partida; bit 6, cambiando el color
	res 7,(hl)		;6b30
	jp sigue_juego		;6b32
tecla_s:		; Quita y pone el sonido
	ld b,032h		;6b35
	call pitido		;6b37   ; un pitido
	ld a,(0e86fh)		;6b3a   ; FF: sin sonido
	xor 0ffh		;6b3d
	ld (0e86fh),a		;6b3f   ; FF: sin sonido
tecla_s_suelta:
	ld a,005h		;6b42
	call 00141h		;6b44   ; BIOS SNSMAT - Returns the value of the specified line from the keyboard matrix
	cp 0ffh		;6b47
	jr nz,tecla_s_suelta		;6b49
	jp menu_otra_vez		;6b4b
pinta_puntos_ya:
	push af			;6b4e
	call pinta_puntos		;6b4f
	pop af			;6b52
	ret			;6b53
pinta_nivel_ya:
	push af			;6b54
	ld a,(0e86ah)		;6b55   ; la columna donde van las cifras del nivel
	ld d,a			;6b58
	ld a,(0e86bh)		;6b59   ; y su fila
	ld e,a			;6b5c
	ld hl,0e88fh		;6b5d   ; las cifras del nivel
	call pinta_tres		;6b60
	pop af			;6b63
	ret			;6b64
pinta_vidas_ya:
	push af			;6b65
	ld a,(0e86ch)		;6b66   ; la columna donde van las vidas
	ld d,a			;6b69
	ld a,(0e86dh)		;6b6a   ; y su fila
	ld e,a			;6b6d
	ld hl,0e895h		;6b6e   ; las cifras de las vidas
	call pinta_tres		;6b71
	pop af			;6b74
	ret			;6b75
pinta_puntos:		; Las siete cifras del marcador
	ld hl,0e883h		;6b76   ; las tres ultimas de la parte alta
	ld d,007h		;6b79   ; columna 7
	ld e,011h		;6b7b   ; fila 17
pinta_puntos_alta:
	ld a,(hl)			;6b7d   ; una cifra
	push hl			;6b7e
	call loseta		;6b7f   ; la pinta
	pop hl			;6b82
	inc hl			;6b83
	inc d			;6b84
	ld a,00ah		;6b85
	cp d			;6b87   ; hasta la columna 9
	jr nz,pinta_puntos_alta		;6b88
	inc hl			;6b8a   ; y las cuatro de la parte baja
	inc hl			;6b8b
pinta_puntos_baja:
	ld a,(hl)			;6b8c   ; una cifra
	push hl			;6b8d
	call loseta		;6b8e   ; la pinta
	pop hl			;6b91
	inc hl			;6b92
	inc d			;6b93
	ld a,00eh		;6b94
	cp d			;6b96   ; hasta la columna 13
	jr nz,pinta_puntos_baja		;6b97
	ret			;6b99
pinta_tres:		; Tres cifras de HL en la columna D y la fila E
	ld a,003h		;6b9a
	add a,d			;6b9c
	ld (0e86eh),a		;6b9d   ; la columna en la que se para
pinta_hasta:		; Losetas de HL hasta la columna de E86E
	ld a,(hl)			;6ba0   ; la cifra
	push hl			;6ba1
	call loseta		;6ba2   ; la pinta
	pop hl			;6ba5
	inc hl			;6ba6
	inc d			;6ba7
	ld a,(0e86eh)		;6ba8   ; la columna en la que se para
	cp d			;6bab
	jr nz,pinta_hasta		;6bac
	ret			;6bae
pinta_cursor_menu:		; Junto a COMMAND
	push af			;6baf
	ld d,003h		;6bb0   ; columna 3, fila 17
	ld e,011h		;6bb2
	ld a,(0e877h)		;6bb4   ; la cuenta del parpadeo, de 0 a 31
	cp 010h		;6bb7   ; dieciseis cuadros si y dieciseis no
	jr c,pinta_cursor_menu_no		;6bb9
	ld a,03fh		;6bbb   ; el signo de interrogacion
	call loseta		;6bbd
	jr pinta_cursor_menu_fin		;6bc0
pinta_cursor_menu_no:
	xor a			;6bc2
	call loseta		;6bc3
pinta_cursor_menu_fin:
	pop af			;6bc6
	ret			;6bc7
pinta_cursor_letra:		; Resto del editor
	push af			;6bc8
	ld a,(0e944h)		;6bc9   ; la columna del cursor
	ld d,a			;6bcc
	ld a,(0e945h)		;6bcd   ; la fila del cursor
	ld e,a			;6bd0
	ld a,(0e877h)		;6bd1   ; la cuenta del parpadeo, de 0 a 31
	cp 010h		;6bd4
	jr c,pinta_cursor_letra_no		;6bd6
	ld a,023h		;6bd8   ; el cuadro ajedrezado
	call loseta		;6bda
	jp pinta_cursor_letra_fin		;6bdd
pinta_cursor_letra_no:
	ld a,(0e9f1h)		;6be0   ; la letra del cursor
	call loseta		;6be3
pinta_cursor_letra_fin:
	pop af			;6be6
	ret			;6be7
pinta_menu:
	ld hl,070c8h		;6be8   ; las tres lineas
	call tres_lineas		;6beb
	jp pinta_menu_hecho		;6bee
pinta_menu_hecho:
	ld a,(0e8a2h)		;6bf1   ; que falta por pintar en el menu
	and 0f8h		;6bf4   ; una vez basta
	ld (0e8a2h),a		;6bf6   ; que falta por pintar en el menu
	jp menu_pinta_fin		;6bf9
tres_lineas:		; Tres lineas de 32 losetas desde HL, en las filas 16 a 18
	ld d,000h		;6bfc
	ld e,010h		;6bfe
tres_lineas_una:
	ld a,(hl)			;6c00   ; la loseta
	push hl			;6c01
	call loseta		;6c02   ; la pinta
	pop hl			;6c05
	inc hl			;6c06
	inc d			;6c07
	ld a,020h		;6c08
	cp d			;6c0a   ; las 32 columnas
	jr nz,tres_lineas_una		;6c0b
	ld d,000h		;6c0d
	inc e			;6c0f   ; la fila siguiente
	ld a,013h		;6c10   ; hasta la fila 18
	cp e			;6c12
	jr nz,tres_lineas_una		;6c13
	ret			;6c15
envolvente:		; La caida de cada nota
	push af			;6c16
	ld a,00bh		;6c17   ; los registros 11 y 12: 256
	ld e,000h		;6c19
	call 00093h		;6c1b   ; BIOS WRTPSG - Writes data to PSG-register
	ld a,00ch		;6c1e
	ld e,001h		;6c20
	call 00093h		;6c22   ; BIOS WRTPSG - Writes data to PSG-register
	ld a,00dh		;6c25   ; el registro 13: caida que se repite
	ld e,008h		;6c27
	call 00093h		;6c29   ; BIOS WRTPSG - Writes data to PSG-register
	pop af			;6c2c
	ret			;6c2d
suena_muerte:		; Baja el numero de tono de A0 a 64, de dos en dos: cada vez mas aguda
	ld a,008h		;6c2e   ; volumen 15
	ld e,00fh		;6c30
	call 00093h		;6c32   ; BIOS WRTPSG - Writes data to PSG-register
	ld a,(0e879h)		;6c35   ; el tono de la muerte
	ld e,a			;6c38
	ld l,002h		;6c39   ; dos menos
	ld h,064h		;6c3b   ; hasta 64
	call nota_y_baja		;6c3d
	ld (0e879h),a		;6c40   ; el tono de la muerte
	jp nz,sonido_fin		;6c43   ; sigue hasta que sean iguales
	ld a,0a0h		;6c46
	ld (0e879h),a		;6c48   ; el tono de la muerte
	jp sonido_acaba		;6c4b
suena_lingote:
	ld a,(0e878h)		;6c4e   ; la cuenta de tres cuadros
	and a			;6c51
	jp nz,sonido_fin		;6c52   ; uno de cada tres cuadros
	call envolvente		;6c55
	ld a,008h		;6c58   ; volumen por la envolvente
	ld e,010h		;6c5a
	call 00093h		;6c5c   ; BIOS WRTPSG - Writes data to PSG-register
	ld a,(0e87ah)		;6c5f   ; el tono del lingote
	ld e,a			;6c62
	ld l,001h		;6c63   ; uno menos
	ld h,02eh		;6c65   ; de 32 a 2E: cinco notas
	call nota_y_baja		;6c67
	ld (0e87ah),a		;6c6a   ; el tono del lingote
	jp nc,sonido_fin		;6c6d
	ld a,032h		;6c70   ; otra vez al principio
	ld (0e87ah),a		;6c72   ; el tono del lingote
	ld a,(0e8a3h)		;6c75   ; los efectos de sonido pedidos
	res 1,a		;6c78   ; hecho
	ld (0e8a3h),a		;6c7a   ; los efectos de sonido pedidos
	jp sonido_fin		;6c7d
suena_pico:
	ld a,(0e878h)		;6c80   ; la cuenta de tres cuadros
	and a			;6c83
	jp nz,sonido_fin		;6c84   ; uno de cada tres cuadros
	ld a,008h		;6c87
	ld e,010h		;6c89
	call 00093h		;6c8b   ; BIOS WRTPSG - Writes data to PSG-register
	call envolvente		;6c8e
	ld e,03ch		;6c91
	ld a,(0e861h)		;6c93   ; dura mas o menos segun la velocidad del juego
	add a,e			;6c96
	ld h,a			;6c97
	ld a,(0e861h)		;6c98   ; los cuadros que dura una vuelta, menos uno
	add a,h			;6c9b
	ld l,a			;6c9c
	xor a			;6c9d
	call 00093h		;6c9e   ; BIOS WRTPSG - Writes data to PSG-register | el tono 3C
	ld a,(0e8a3h)		;6ca1   ; los efectos de sonido pedidos
	rla			;6ca4
	jp c,suena_pico_acaba		;6ca5   ; tambien si ya suena otra cosa, por el bit 5
	ld a,(0e87bh)		;6ca8   ; el tono del pico
	inc a			;6cab
	ld (0e87bh),a		;6cac   ; el tono del pico
	cp h			;6caf
	jp c,sonido_fin		;6cb0
	ld e,064h		;6cb3   ; y luego 64
	xor a			;6cb5
	call 00093h		;6cb6   ; BIOS WRTPSG - Writes data to PSG-register
	ld a,(0e87bh)		;6cb9   ; el tono del pico
	cp l			;6cbc
	jp nz,sonido_fin		;6cbd
suena_pico_acaba:
	ld a,03ch		;6cc0
	ld (0e87bh),a		;6cc2   ; el tono del pico
	ld a,(0e8a3h)		;6cc5   ; los efectos de sonido pedidos
	res 2,a		;6cc8
	ld (0e8a3h),a		;6cca   ; los efectos de sonido pedidos
	jp sonido_fin		;6ccd
suena_nivel:		; De FF a 28, de cinco en cinco
	ld a,(0e878h)		;6cd0   ; la cuenta de tres cuadros
	and a			;6cd3
	jp nz,sonido_fin		;6cd4   ; uno de cada tres cuadros
	ld a,008h		;6cd7
	ld e,00fh		;6cd9
	call 00093h		;6cdb   ; BIOS WRTPSG - Writes data to PSG-register
	ld a,(0e87ch)		;6cde   ; el tono de nivel acabado
	ld e,a			;6ce1
	ld l,005h		;6ce2   ; cinco menos
	ld h,028h		;6ce4
	call nota_y_baja		;6ce6
	ld (0e87ch),a		;6ce9   ; el tono de nivel acabado
	jp nc,sonido_fin		;6cec
	call calla		;6cef
	ld a,0ffh		;6cf2
	ld (0e87ch),a		;6cf4   ; el tono de nivel acabado
	jp sonido_acaba		;6cf7
suena_caida:		; Va bajando de nota mientras cae
	ld a,(0e878h)		;6cfa   ; la cuenta de tres cuadros
	and a			;6cfd
	jp nz,sonido_fin		;6cfe   ; uno de cada tres cuadros
	ld a,008h		;6d01
	ld e,010h		;6d03
	call 00093h		;6d05   ; BIOS WRTPSG - Writes data to PSG-register
	ld a,00bh		;6d08   ; la envolvente, a 264
	ld e,008h		;6d0a
	call 00093h		;6d0c   ; BIOS WRTPSG - Writes data to PSG-register
	ld a,00dh		;6d0f
	ld e,00eh		;6d11   ; que sube y baja sin parar
	call 00093h		;6d13   ; BIOS WRTPSG - Writes data to PSG-register
	ld a,(0e87dh)		;6d16   ; el tono de la caida
	ld e,a			;6d19
	xor a			;6d1a
	call 00093h		;6d1b   ; BIOS WRTPSG - Writes data to PSG-register
	nop			;6d1e
	inc e			;6d1f   ; una nota mas grave
	ld a,e			;6d20
	ld (0e87dh),a		;6d21   ; el tono de la caida
	ld a,(0e8a3h)		;6d24   ; los efectos de sonido pedidos
	rla			;6d27
	jp nc,sonido_fin		;6d28   ; hasta que toque el suelo
	ld a,03ch		;6d2b
	ld (0e87dh),a		;6d2d   ; el tono de la caida
	ld a,(0e8a3h)		;6d30   ; los efectos de sonido pedidos
	res 4,a		;6d33
	ld (0e8a3h),a		;6d35   ; los efectos de sonido pedidos
	jp sonido_fin		;6d38
suena_guardia:
	ld a,(0e878h)		;6d3b   ; la cuenta de tres cuadros
	and a			;6d3e
	jp nz,sonido_fin		;6d3f   ; uno de cada tres cuadros
	call envolvente		;6d42
	ld a,008h		;6d45
	ld e,010h		;6d47
	call 00093h		;6d49   ; BIOS WRTPSG - Writes data to PSG-register
	ld a,(0e87eh)		;6d4c   ; el tono del guardia atrapado
	ld e,a			;6d4f
	ld l,001h		;6d50
	ld h,0fdh		;6d52   ; de FF a FD: tres notas graves
	call nota_y_baja		;6d54
	ld (0e87eh),a		;6d57   ; el tono del guardia atrapado
	jp nc,sonido_fin		;6d5a
	ld a,0ffh		;6d5d
	ld (0e87eh),a		;6d5f   ; el tono del guardia atrapado
	ld a,(0e8a3h)		;6d62   ; los efectos de sonido pedidos
	res 5,a		;6d65   ; hecho
	ld (0e8a3h),a		;6d67   ; los efectos de sonido pedidos
	jp sonido_fin		;6d6a
nota_y_baja:		; Pone el tono E, le resta L y lo compara con H
	xor a			;6d6d
	call 00093h		;6d6e   ; BIOS WRTPSG - Writes data to PSG-register
	ld a,e			;6d71
	sub l			;6d72
	ld e,a			;6d73
	cp h			;6d74
	ld a,e			;6d75
	ret			;6d76
calla:
	xor a			;6d77   ; ningun efecto pedido
	ld (0e8a3h),a		;6d78   ; los efectos de sonido pedidos, a cero
	ld a,008h		;6d7b
	ld e,000h		;6d7d   ; volumen cero
	call 00093h		;6d7f   ; BIOS WRTPSG - Writes data to PSG-register
	ret			;6d82

; ----------------------------------------------------------------------
; ===== UTILES =====
; ----------------------------------------------------------------------
busca_tecla:		; Tabla en HL de A fichas de cuatro bytes. Si C y B casan con una, salta a su rutina; si no, a DE
	push af			;6d83
	ld a,(hl)			;6d84
	cp c			;6d85   ; lo que da la fila
	inc hl			;6d86
	jr nz,busca_tecla_otra		;6d87
	ld a,(hl)			;6d89
	cp b			;6d8a   ; y que fila es
	jr nz,busca_tecla_otra		;6d8b
	pop af			;6d8d
	inc hl			;6d8e
	ld e,(hl)			;6d8f   ; la rutina
	inc hl			;6d90
	ld d,(hl)			;6d91
	ex de,hl			;6d92
	jp (hl)			;6d93
busca_tecla_otra:
	pop af			;6d94
	inc hl			;6d95
	inc hl			;6d96
	inc hl			;6d97
	dec a			;6d98
	jr nz,busca_tecla		;6d99
	ex de,hl			;6d9b
	jp (hl)			;6d9c   ; a donde diga quien llama
a_cifras:		; HL en decimal desde DE: el signo y cinco cifras
	bit 7,h		;6d9d   ; negativo?
	jp nz,a_cifras_negativo		;6d9f
	ld a,020h		;6da2   ; un hueco donde iria el menos
	ld (de),a			;6da4
a_cifras_ya:
	inc de			;6da5
	ld bc,02710h		;6da6   ; decenas de millar
	call cifra		;6da9
	ld bc,003e8h		;6dac   ; millares
	call cifra		;6daf
	ld bc,00064h		;6db2   ; centenas
	call cifra		;6db5
	ld bc,0000ah		;6db8   ; decenas
	call cifra		;6dbb
	ld a,l			;6dbe
	add a,030h		;6dbf   ; y unidades
	ld (de),a			;6dc1
	ret			;6dc2
a_cifras_negativo:		; Nunca pasa: ningun numero del juego es negativo
	ld a,02dh		;6dc3   ; el signo menos
	ld (de),a			;6dc5
	push de			;6dc6
	ld de,00000h		;6dc7   ; cero menos HL
	ex de,hl			;6dca
	xor a			;6dcb
	sbc hl,de		;6dcc
	pop de			;6dce
	jp a_cifras_ya		;6dcf
cifra:		; Cuantas veces cabe BC en HL
	xor a			;6dd2
cifra_resta:
	sbc hl,bc		;6dd3
	jp m,cifra_pon		;6dd5
	inc a			;6dd8
	jr cifra_resta		;6dd9
cifra_pon:
	add hl,bc			;6ddb   ; una de mas
	add a,030h		;6ddc   ; en las cifras de la pantalla
	ld (de),a			;6dde
	inc de			;6ddf
	ret			;6de0
pitido:		; B veces: es lo que tarda y lo que suena
	ld a,008h		;6de1
	ld e,00fh		;6de3
	call 00093h		;6de5   ; BIOS WRTPSG - Writes data to PSG-register
	xor a			;6de8
	ld e,03ch		;6de9   ; el tono 3C
	call 00093h		;6deb   ; BIOS WRTPSG - Writes data to PSG-register
	call envolvente		;6dee
	djnz pitido		;6df1
	ret			;6df3

; ----------------------------------------------------------------------
; ===== RESTOS DE UN EDITOR ===== Desde aqui hay rutinas que no llama nadie: montar un nivel sin jugarlo, poner en pantalla lo que se teclea, repetir teclas... La tabla de 0x6E99 tiene los numeros, los cursores, RETURN y las letras S, L, R, C, M y T. En esta ROM no hay editor
; ----------------------------------------------------------------------
olvida_agujeros:		; Nadie la llama desde el juego
	ld hl,0e600h		;6df4   ; la lista de agujeros
olvida_agujeros_uno:
	xor a			;6df7   ; a cero
	ld (hl),a			;6df8
	inc l			;6df9
	ld a,07fh		;6dfa
	cp l			;6dfc   ; hasta E67F
	jr nc,olvida_agujeros_uno		;6dfd
	ret			;6dff
otro_nivel:		; Nadie la llama
	call cierra_espiral		;6e00   ; cierra la pantalla en espiral
	ld a,000h		;6e03
	ld (0e9f4h),a		;6e05   ; se escribe y no se lee
	call cambia_nivel		;6e08
	call abre_espiral		;6e0b   ; y la abre con otro nivel
	ret			;6e0e
ensenia_mapa:		; Nadie la llama. Pinta el mapa tal cual, sin sacar de el a los moviles
	call sin_interrupcion		;6e0f   ; que la interrupcion no toque el VDP mientras tanto
	call sin_sprites		;6e12
	call olvida_agujeros		;6e15
	call carga_nivel		;6e18   ; del cartucho al mapa
	call limpia_si_no_hay_nivel		;6e1b
	call pinta_mapa		;6e1e   ; del mapa a la pantalla
	call con_interrupcion		;6e21   ; ya puede entrar la interrupcion
	ret			;6e24
cambia_nivel:		; Solo la llama 6E00
	call sin_interrupcion		;6e25   ; que la interrupcion no toque el VDP mientras tanto
	call sin_sprites		;6e28
	call olvida_agujeros		;6e2b
	call carga_nivel		;6e2e   ; del cartucho al mapa
	call dibuja_nivel		;6e31   ; a la pantalla, con sus moviles
	ld a,(0e8a4h)		;6e34   ; los avisos entre el juego y la interrupcion
	or 001h		;6e37
	ld (0e8a4h),a		;6e39   ; los avisos entre el juego y la interrupcion
	call con_interrupcion		;6e3c   ; ya puede entrar la interrupcion
	ret			;6e3f
borra_tres_lineas:		; Con el bit 3 de E9F2, que no pone nadie
	push af			;6e40
	ld a,000h		;6e41
	ld b,020h		;6e43
	ld d,000h		;6e45
	ld e,010h		;6e47   ; fila 16
	call pinta_repetida		;6e49
	ld a,000h		;6e4c
	ld b,020h		;6e4e
	ld e,011h		;6e50   ; fila 17
	ld d,000h		;6e52
	call pinta_repetida		;6e54
	ld a,000h		;6e57
	ld b,020h		;6e59
	ld e,012h		;6e5b   ; fila 18
	ld d,000h		;6e5d
	call pinta_repetida		;6e5f
	pop af			;6e62
	ret			;6e63
borra_once:		; Con el bit 5 de E9F2, que no pone nadie
	push af			;6e64
	ld d,00dh		;6e65   ; columna 13, fila 18
	ld e,012h		;6e67
	ld b,00bh		;6e69
	ld a,000h		;6e6b
	call pinta_repetida		;6e6d
	pop af			;6e70
	ret			;6e71
pinta_lista:		; B losetas de HL. No la llama nadie
	ld a,(hl)			;6e72   ; la loseta
	push hl			;6e73
	push bc			;6e74
	call loseta		;6e75   ; la pinta
	pop bc			;6e78
	pop hl			;6e79
	inc hl			;6e7a
	inc d			;6e7b   ; la columna siguiente
	djnz pinta_lista		;6e7c
	ret			;6e7e
pinta_repetida:		; B veces la loseta A
	push hl			;6e7f   ; guarda la cuenta y la lista
	push bc			;6e80
	call loseta		;6e81   ; la pinta
	pop bc			;6e84
	pop hl			;6e85
	inc hl			;6e86
	inc d			;6e87   ; la columna siguiente
	djnz pinta_repetida		;6e88
	ret			;6e8a
teclas_editor:		; No la llama nadie
	call fila_siguiente		;6e8b
	ld hl,06e99h		;6e8e   ; la tabla de abajo
	ld de,teclas_editor		;6e91
	ld a,015h		;6e94   ; veintiuna teclas
	jp busca_tecla		;6e96

; ----------------------------------------------------------------------
; DATOS tabla_editor: Veintiuna fichas como las del menu: 0 a 9, derecha,
;   izquierda, arriba, abajo, RETURN, S, L, R, C, M y T
;   0x6e99..0x6eed  (84 bytes)
DATA_tabla_editor:
	defb 0feh,000h,0edh,06eh	; 6e99
	defb 0fdh,000h,0f2h,06eh	; 6e9d
	defb 0fbh,000h,0f7h,06eh	; 6ea1
	defb 0f7h,000h,0fch,06eh	; 6ea5
	defb 0efh,000h,001h,06fh	; 6ea9
	defb 0dfh,000h,006h,06fh	; 6ead
	defb 0bfh,000h,00bh,06fh	; 6eb1
	defb 07fh,000h,010h,06fh	; 6eb5
	defb 0feh,001h,015h,06fh	; 6eb9
	defb 0fdh,001h,01ah,06fh	; 6ebd
	defb 07fh,008h,01fh,06fh	; 6ec1
	defb 0bfh,008h,02eh,06fh	; 6ec5
	defb 0dfh,008h,029h,06fh	; 6ec9
	defb 0efh,008h,024h,06fh	; 6ecd
	defb 07fh,007h,033h,06fh	; 6ed1
	defb 07fh,004h,042h,06fh	; 6ed5
	defb 0feh,005h,038h,06fh	; 6ed9
	defb 0fdh,004h,03dh,06fh	; 6edd
	defb 0feh,003h,047h,06fh	; 6ee1
	defb 0fbh,004h,04ch,06fh	; 6ee5
	defb 0fdh,005h,051h,06fh	; 6ee9

; ======================================================================
; CODIGO 0x6eed..0x7027  (314 bytes)
; ======================================================================


editor_0:		; Cada una pone en A el codigo de su tecla
	ld a,030h		;6eed   ; la cifra 0
	jp editor_fin		;6eef
editor_1:
	ld a,031h		;6ef2   ; la cifra 1
	jp editor_fin		;6ef4
editor_2:
	ld a,032h		;6ef7   ; la cifra 2
	jp editor_fin		;6ef9
editor_3:
	ld a,033h		;6efc   ; la cifra 3
	jp editor_fin		;6efe
editor_4:
	ld a,034h		;6f01   ; la cifra 4
	jp editor_fin		;6f03
editor_5:
	ld a,035h		;6f06   ; la cifra 5
	jp editor_fin		;6f08
editor_6:
	ld a,036h		;6f0b   ; la cifra 6
	jp editor_fin		;6f0d
editor_7:
	ld a,037h		;6f10   ; la cifra 7
	jp editor_fin		;6f12
editor_8:
	ld a,038h		;6f15   ; la cifra 8
	jp editor_fin		;6f17
editor_9:
	ld a,039h		;6f1a   ; la cifra 9
	jp editor_fin		;6f1c
editor_derecha:
	ld a,01ch		;6f1f   ; cursor a la derecha
	jp editor_fin		;6f21
editor_izquierda:
	ld a,01dh		;6f24   ; cursor a la izquierda
	jp editor_fin		;6f26
editor_arriba:
	ld a,01eh		;6f29   ; cursor arriba
	jp editor_fin		;6f2b
editor_abajo:
	ld a,01fh		;6f2e   ; cursor abajo
	jp editor_fin		;6f30
editor_return:
	ld a,00dh		;6f33   ; RETURN
	jp editor_fin		;6f35
editor_s:
	ld a,053h		;6f38   ; la S
	jp editor_fin		;6f3a
editor_l:
	ld a,04ch		;6f3d   ; la L
	jp editor_fin		;6f3f
editor_r:
	ld a,052h		;6f42   ; la R
	jp editor_fin		;6f44
editor_c:
	ld a,043h		;6f47   ; la C
	jp editor_fin		;6f49
editor_m:
	ld a,04dh		;6f4c   ; la M
	jp editor_fin		;6f4e
editor_t:
	ld a,054h		;6f51   ; la T
	jp editor_fin		;6f53
editor_fin:
	ret			;6f56
editor_pinta_letra:		; No la llama nadie
	ld a,(0e944h)		;6f57   ; donde esta el cursor
	ld d,a			;6f5a
	ld a,(0e945h)		;6f5b   ; la fila del cursor
	ld e,a			;6f5e
	ld a,(0e9f1h)		;6f5f   ; la letra del cursor
	call loseta		;6f62
	ret			;6f65
editor_nivel:		; No la llama nadie: las cifras del nivel, otra vez
	push de			;6f66
	ld hl,(0e866h)		;6f67   ; el nivel
	ld de,0e88ch		;6f6a   ; las cifras del nivel
	call a_cifras		;6f6d
	pop de			;6f70
	ret			;6f71
editor_repite:		; No la llama nadie: la repeticion de una tecla mantenida
	ld a,(0e9f3h)		;6f72   ; las veces que se ha repetido la tecla
	cp 000h		;6f75
	jp nz,editor_repite_deprisa		;6f77
	ld b,03ch		;6f7a   ; sesenta cuadros antes de la primera
editor_repite_espera:
	halt			;6f7c   ; un cuadro
	push bc			;6f7d
	call editor_tecla		;6f7e   ; sigue apretada?
	pop bc			;6f81   ; ya no
	cp 0ffh		;6f82
	ret z			;6f84
	djnz editor_repite_espera		;6f85
	jp editor_repite_mira		;6f87
editor_repite_deprisa:
	ld b,064h		;6f8a
	call pitido		;6f8c
editor_repite_mira:
	call editor_tecla		;6f8f
	cp 0ffh		;6f92
	jp nz,editor_repite_otra		;6f94   ; suelta: a empezar de nuevo
	xor a			;6f97
	ld (0e9f3h),a		;6f98   ; las veces que se ha repetido la tecla, a cero
	ret			;6f9b
editor_repite_otra:
	ld a,(0e9f3h)		;6f9c   ; las veces que se ha repetido la tecla
	inc a			;6f9f
	ld (0e9f3h),a		;6fa0   ; las veces que se ha repetido la tecla
	ret			;6fa3
editor_tecla:		; Solo la llaman las del editor
	ld b,009h		;6fa4
editor_tecla_fila:
	ld a,b			;6fa6
	call 00141h		;6fa7   ; BIOS SNSMAT - Returns the value of the specified line from the keyboard matrix
	cp 0ffh		;6faa
	ret nz			;6fac
	djnz editor_tecla_fila		;6fad
	ret			;6faf

; ----------------------------------------------------------------------
; ===== NIVELES SIN ACABAR ===== El juego comprueba que haya corredor y algun guardia. En los 61 niveles de la ROM los hay, asi que por aqui solo se pasa al cambiar de color
; ----------------------------------------------------------------------
cuenta_casillas:		; E = cuantas casillas del mapa valen D
	ld e,000h		;6fb0
	ld hl,0e400h		;6fb2   ; el mapa
	ld bc,0e601h		;6fb5   ; hasta el final del mapa
cuenta_casillas_una:
	ld a,(hl)			;6fb8
	cp d			;6fb9
	jp nz,cuenta_casillas_otra		;6fba
	inc e			;6fbd
cuenta_casillas_otra:
	inc hl			;6fbe   ; la casilla siguiente
	push hl			;6fbf
	and a			;6fc0
	sbc hl,bc		;6fc1   ; ha pasado del mapa?
	pop hl			;6fc3
	jp c,cuenta_casillas_una		;6fc4
	ret			;6fc7
limpia_si_no_hay_nivel:		; Si la primera casilla no es aire, borra el mapa entero
	ld a,(0e400h)		;6fc8   ; la esquina de arriba a la izquierda, que en todos los niveles es aire
	cp 000h		;6fcb
	ret z			;6fcd
	xor a			;6fce
	ld (0e9f1h),a		;6fcf   ; la letra del cursor, a cero
	ld hl,0e400h		;6fd2   ; el mapa
	ld de,0e401h		;6fd5   ; el mapa, desde la segunda casilla
	ld (hl),000h		;6fd8
	ld bc,001ffh		;6fda
	ldir		;6fdd   ; las 512 casillas
	ret			;6fdf
pinta_mapa:		; Las 512 casillas tal como estan, con los agujeros abiertos en negro
	ld b,010h		;6fe0   ; 16 filas
	ld e,000h		;6fe2
pinta_mapa_fila:
	ld d,000h		;6fe4
pinta_mapa_casilla:
	call casilla		;6fe6   ; la direccion de la casilla
	ld a,(hl)			;6fe9   ; lo que hay
	push bc			;6fea
	call loseta		;6feb   ; lo pinta
	pop bc			;6fee
	inc d			;6fef
	ld a,020h		;6ff0   ; 32 columnas
	cp d			;6ff2
	jp nz,pinta_mapa_casilla		;6ff3
	inc e			;6ff6
	djnz pinta_mapa_fila		;6ff7
	ret			;6ff9
siempre_42:		; Contesta 42, y 55EA pregunta si es 42: una comprobacion que se quedo sin nada que comprobar
	ld a,042h		;6ffa   ; ld a / ret, y ya esta
	ret			;6ffc
editor_a_jugar:		; No la llama nadie
	call sin_sprites		;6ffd
	jp L_415D		;7000   ; al principio de un nivel
editor_espera_tecla:		; No la llama nadie. Quita el gancho, espera una tecla y lo vuelve a poner
	ld hl,0fd9ah		;7003
	ld a,0c9h		;7006   ; un "ret" en H.KEYI
	ld (hl),a			;7008
	call con_interrupcion		;7009   ; ya puede entrar la interrupcion
	halt			;700c
	call editor_alguna_tecla		;700d
	ld hl,0fd9ah		;7010
	ld a,0c3h		;7013   ; y otra vez el "jp"
	ld (hl),a			;7015
	ret			;7016
editor_alguna_tecla:		; Mira siempre la fila 0 y suma uno a la pila en cada vuelta: si la llamara alguien no sabria volver
	ld b,009h		;7017
	xor a			;7019
editor_alguna_tecla_fila:
	push af			;701a
	call 00141h		;701b   ; BIOS SNSMAT - Returns the value of the specified line from the keyboard matrix
	cp 0ffh		;701e
	pop af			;7020
	ret nz			;7021
	inc sp			;7022   ; descoloca la pila; A, que es la fila, no cambia
	djnz editor_alguna_tecla_fila		;7023
	jr editor_alguna_tecla		;7025

; ----------------------------------------------------------------------
; DATOS ret_suelto: Un ret al que no se llega: delante hay un salto sin
;   condicion
;   0x7027..0x7028  (1 bytes)
DATA_ret_suelto:
	defb 0c9h	; 7027

; ======================================================================
; CODIGO 0x7028..0x70c8  (160 bytes)
; ======================================================================


editor_sin_uso:		; No la llama nadie. E9F4 se escribe y no se lee
	ld a,000h		;7028
	ld (0e9f4h),a		;702a   ; se escribe y no se lee
	ret			;702d

; ----------------------------------------------------------------------
; ===== LOS NIVELES, DEL CARTUCHO AL MAPA =====
; ----------------------------------------------------------------------
desempaqueta:		; 256 bytes, dos casillas en cada uno: primero la mitad baja
	call donde_nivel		;702e   ; donde empieza
	ld de,0e400h		;7031   ; el mapa
	ld b,000h		;7034   ; 256 bytes
desempaqueta_byte:
	ld a,(hl)			;7036
	ld c,a			;7037
	and 00fh		;7038   ; la mitad baja
	ld (de),a			;703a
	inc de			;703b
	ld a,c			;703c
	rlca			;703d   ; y la alta
	rlca			;703e
	rlca			;703f
	rlca			;7040
	and 00fh		;7041
	ld (de),a			;7043
	inc hl			;7044
	inc de			;7045
	djnz desempaqueta_byte		;7046
	ret			;7048
donde_nivel:		; HL = 8200 + nivel * 256
	ld a,(0e866h)		;7049   ; el nivel
	cp 03eh		;704c   ; por encima del 61 no hay nada
	ret nc			;704e
	ld hl,08200h		;704f   ; el nivel 1 esta en 8300
	ld d,a			;7052
	ld e,000h		;7053
	add hl,de			;7055
	ret			;7056
pierde_tiempo:		; E veces 2.000 vueltas. No la llama nadie
	push bc			;7057
	ld bc,007d0h		;7058   ; dos mil
pierde_tiempo_vuelta:
	dec bc			;705b
	ld a,b			;705c   ; hasta cero
	or c			;705d
	jr nz,pierde_tiempo_vuelta		;705e
	dec e			;7060   ; y E veces
	jr nz,pierde_tiempo		;7061
	pop bc			;7063
	ret			;7064
nivel_sin_acabar:
	ld hl,0e9eeh		;7065   ; bit 7, en partida; bit 6, cambiando el color
	bit 6,(hl)		;7068
	jp nz,nivel_sin_acabar_pinta		;706a   ; viene de cambiar el color?
	pop de			;706d   ; no: tira la vuelta
	ld a,001h		;706e   ; y se queda en el nivel 1
	ld (0e866h),a		;7070   ; el nivel
nivel_sin_acabar_pinta:
	call sin_sprites		;7073
	call pinta_mapa		;7076   ; el mapa, tal como esta
	ld hl,03801h		;7079   ; la segunda casilla de la pantalla
	call 0004ah		;707c   ; BIOS RDVRM - Reads the content of VRAM
	ld c,000h		;707f
	cp c			;7081
	call z,abre_espiral		;7082   ; si la pantalla esta tapada, la destapa
	ld hl,069b9h		;7085   ; con la interrupcion del menu
	ld (0fd9bh),hl		;7088
	call con_interrupcion		;708b   ; ya puede entrar la interrupcion
	halt			;708e
	jp menu		;708f   ; y al menu, por el principio

; ----------------------------------------------------------------------
; ===== LA RANURA ===== La BIOS solo pone a la vista la pagina 1 del cartucho (4000-7FFF). Aqui se pone tambien la 2
; ----------------------------------------------------------------------
pagina_2:
	ld e,001h		;7092   ; la pagina 1: en ella esta el programa
	call ranura_de_pagina		;7094
	ld hl,08000h		;7097   ; la pagina 2, desde 8000
	jp 00024h		;709a   ; BIOS ENASLT - Switches to specified slot and page definitively | ENASLT. Los volcados de Prosoft llevan aqui un "ret"
ranura_de_pagina:		; A la ranura en la que esta la pagina E, con la secundaria si la hay
	inc e			;709d
	push de			;709e
	call 00138h		;709f   ; BIOS RSLREG - Reads the primary slot register
	pop de			;70a2
	rlca			;70a3
	rlca			;70a4
	ld b,e			;70a5
ranura_de_pagina_mas:
	rrca			;70a6
	rrca			;70a7
	djnz ranura_de_pagina_mas		;70a8
	and 003h		;70aa   ; dos bits por pagina
	ld c,a			;70ac
	ld b,000h		;70ad
	ld hl,0fcc1h		;70af   ; EXPTBL: ranuras ampliadas
	add hl,bc			;70b2
	or (hl)			;70b3
	ret p			;70b4   ; sin ampliar
	ld c,a			;70b5
	inc hl			;70b6   ; SLTTBL esta cuatro bytes mas alla
	inc hl			;70b7
	inc hl			;70b8
	inc hl			;70b9
	ld a,(hl)			;70ba
	rlca			;70bb
	rlca			;70bc
ranura_secundaria:
	dec e			;70bd
	jr z,ranura_pon		;70be
	rrca			;70c0
	rrca			;70c1
	jr ranura_secundaria		;70c2
ranura_pon:
	and 00ch		;70c4   ; en los bits 2 y 3
	or c			;70c6
	ret			;70c7

; ----------------------------------------------------------------------
; DATOS texto_menu: Las tres lineas del menu de ESC, de 32 losetas. 2F es el
;   hueco
;   0x70c8..0x7128  (96 bytes)
DATA_texto_menu:
	defb 02fh,02fh,043h,04fh,04dh,04dh,041h,04eh,044h,05ch,041h,03ah,041h,042h,04fh,052h,054h,02fh,04ch,03ah,053h,04ch,04fh,057h,02fh,048h,03ah,046h,041h,053h,054h,02fh	; 70c8  //COMMAND\A:ABORT/L:SLOW/H:FAST/
	defb 02fh,02fh,03eh,03fh,02fh,02fh,02fh,02fh,02fh,05ch,043h,03ah,043h,04fh,04ch,04fh,052h,02fh,043h,048h,041h,04eh,047h,045h,02fh,02fh,02fh,02fh,02fh,02fh,02fh,02fh	; 70e8  //>?/////\C:COLOR/CHANGE////////
	defb 02fh,02fh,04dh,045h,04eh,02fh,02fh,02fh,02fh,05ch,053h,03ah,053h,04fh,055h,04eh,044h,02fh,02fh,02fh,02fh,02fh,02fh,02fh,02fh,02fh,02fh,02fh,02fh,02fh,02fh,02fh	; 7108  //MEN////\S:SOUND///////////////

; ----------------------------------------------------------------------
; DATOS texto_sin_uso: "LODE RUNNER.", "HI-SCORE" y "NISHIMOTO": un marcador
;   de records que aqui no existe. No lo lee nadie
;   0x7128..0x715f  (55 bytes)
DATA_texto_sin_uso:
	defb 02fh,02fh,04ch,04fh,044h,045h,02fh,052h,055h,04eh,04eh,045h,052h,0d9h,02fh,02fh,02fh,02fh,02fh,02fh,02fh,02fh,02fh,02fh,02fh	; 7128  //LODE/RUNNER.///////////
	defb 02fh,02fh	; 7141
	defb 0d9h,0e9h,0eah,02fh,02fh,048h,049h,02dh,053h,043h,04fh,052h	; 7143  ...//HI-SCOR
	defb 045h,02fh,02fh,0e9h,0eah,02fh,04eh,049h,053h,048h,049h,04dh,04fh,054h,04fh,02fh	; 714f  E//../NISHIMOTO/

; ----------------------------------------------------------------------
; DATOS rotulo_game_over: Las seis vistas de la placa, de dos filas de diez
;   losetas
;   0x715f..0x71d7  (120 bytes)
DATA_rotulo_game_over:
	defb 089h,060h,061h,062h,063h,064h,065h,066h,067h,088h	; 715f  .`abcdefg.
	defb 08bh,090h,090h,090h,090h,090h,090h,090h,090h,08ah	; 7169  ..........
	defb 08dh,070h,071h,072h,073h,074h,075h,076h,077h,08ch	; 7173  .pqrstuvw.
	defb 000h,091h,091h,091h,091h,091h,091h,091h,091h,000h	; 717d  ..........
	defb 08fh,080h,081h,082h,083h,084h,085h,086h,087h,08eh	; 7187  ..........
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 7191  ..........
	defb 000h,092h,092h,092h,092h,092h,092h,092h,092h,000h	; 719b  ..........
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 71a5  ..........
	defb 08dh,078h,079h,07ah,07bh,07ch,07dh,07eh,07fh,08ch	; 71af  .xyz{|}~..
	defb 000h,091h,091h,091h,091h,091h,091h,091h,091h,000h	; 71b9  ..........
	defb 089h,068h,069h,06ah,06bh,06ch,06dh,06eh,06fh,088h	; 71c3  .hijklmno.
	defb 08bh,090h,090h,090h,090h,090h,090h,090h,090h,08ah	; 71cd  ..........

; ----------------------------------------------------------------------
; DATOS losetas_puntos_1: Los puntos de las losetas, diez bytes cada una:
;   aire, ladrillo trampa, ladrillo, piedra, cuerda, escalera, escalera
;   escondida, lingote, guardia, corredor, las dos del agujero que se cierra y
;   las dos ultimas
;   0x71d7..0x7263  (140 bytes)
DATA_losetas_puntos_1:
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 71d7  ..........
	defb 0fbh,0fbh,0fbh,0fbh,000h,0dfh,0dfh,0dfh,0dfh,000h	; 71e1  ..........
	defb 0fbh,0fbh,0fbh,0fbh,000h,0dfh,0dfh,0dfh,0dfh,000h	; 71eb  ..........
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,000h	; 71f5  ..........
	defb 000h,0ffh,000h,000h,000h,000h,000h,000h,000h,000h	; 71ff  ..........
	defb 041h,041h,07fh,041h,041h,041h,041h,07fh,041h,041h	; 7209  AA.AAAA.AA
	defb 040h,040h,07fh,041h,001h,001h,041h,07fh,040h,040h	; 7213  @@.A..A.@@
	defb 000h,000h,000h,000h,03ch,03ch,03ch,03ch,03ch,000h	; 721d  ....<<<<<.
	defb 000h,030h,030h,01ch,032h,048h,008h,016h,010h,010h	; 7227  .00.2H....
	defb 000h,00ch,00ch,038h,04ch,012h,010h,068h,008h,008h	; 7231  ...8L..h..
	defb 000h,000h,000h,000h,000h,081h,081h,0c3h,0e7h,000h	; 723b  ..........
	defb 081h,081h,081h,0c3h,000h,0c3h,0c3h,0dfh,0dfh,000h	; 7245  ..........
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,000h,000h,000h,000h,000h	; 724f  ..........
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 7259  ..........

; ----------------------------------------------------------------------
; DATOS sprites_puntos: Los veinte dibujos de los moviles, que son a la vez
;   las losetas 0E a 21: dos de aparecer, tres corriendo a cada lado, tres
;   colgado a cada lado, tres en la escalera, cayendo y cavando a cada lado
;   0x7263..0x732b  (200 bytes)
DATA_sprites_puntos:
	defb 000h,000h,000h,000h,000h,030h,078h,0fch,000h,000h	; 7263  .....0x...
	defb 000h,000h,000h,038h,07ch,0feh,0feh,0feh,000h,000h	; 726d  ...8|.....
	defb 000h,00ch,00ch,038h,04ch,012h,010h,068h,008h,008h	; 7277  ...8L..h..
	defb 000h,00ch,00ch,008h,01ch,02ah,00ch,01ch,028h,010h	; 7281  .....*..(.
	defb 000h,00ch,00ch,03ah,04ch,008h,00ch,012h,022h,040h	; 728b  ...:L..."@
	defb 000h,030h,030h,01ch,032h,048h,008h,016h,010h,010h	; 7295  .00.2H....
	defb 000h,030h,030h,010h,038h,054h,030h,038h,014h,008h	; 729f  .00.8T08..
	defb 000h,030h,030h,05ch,032h,010h,030h,048h,044h,002h	; 72a9  .00\2.0HD.
	defb 042h,05ah,05ah,052h,03ch,018h,018h,028h,048h,050h	; 72b3  BZZR<..(HP
	defb 002h,01ah,01ah,014h,038h,058h,018h,014h,012h,010h	; 72bd  ....8X....
	defb 040h,058h,05ah,032h,01ch,018h,018h,014h,014h,024h	; 72c7  @XZ2.....$
	defb 042h,05ah,05ah,04ah,03ch,018h,018h,014h,012h,00ah	; 72d1  BZZJ<.....
	defb 040h,058h,058h,028h,01ch,01ah,018h,028h,048h,008h	; 72db  @XX(...(H.
	defb 002h,01ah,05ah,04ch,038h,018h,018h,028h,028h,024h	; 72e5  ..ZL8..(($
	defb 000h,018h,058h,078h,01ah,01eh,038h,064h,004h,006h	; 72ef  ..Xx..8d..
	defb 000h,018h,018h,05ah,07eh,018h,018h,024h,024h,066h	; 72f9  ...Z~..$$f
	defb 000h,018h,01ah,01eh,058h,078h,01ch,026h,020h,060h	; 7303  ....Xx.& `
	defb 042h,05ah,05ah,052h,03ch,018h,018h,018h,024h,044h	; 730d  BZZR<...$D
	defb 000h,030h,030h,010h,038h,054h,0b0h,038h,014h,010h	; 7317  .00.8T.8..
	defb 000h,00ch,00ch,008h,01ch,02ah,00dh,01ch,028h,008h	; 7321  .....*..(.

; ----------------------------------------------------------------------
; DATOS losetas_puntos_2: Las losetas 22 a FF: el cursor, el agujero que se
;   abre, las cifras desde la 30, las letras desde la 41, el rotulo de GAME
;   OVER desde la 60 y el titulo desde la A0
;   0x732b..0x7bd7  (2220 bytes)
DATA_losetas_puntos_2:
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 732b  ..........
	defb 0aah,055h,0aah,055h,0aah,055h,0aah,055h,0aah,055h	; 7335  .U.U.U.U.U
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 733f  ..........
	defb 000h,000h,028h,000h,095h,020h,005h,0a2h,000h,000h	; 7349  ..(.. ....
	defb 0c3h,0ffh,0fbh,0fbh,000h,0dfh,0dfh,0dfh,0dfh,000h	; 7353  ..........
	defb 000h,000h,000h,000h,000h,028h,082h,049h,092h,000h	; 735d  .....(.I..
	defb 0a9h,044h,091h,0c3h,0ffh,0dfh,0dfh,0dfh,0dfh,000h	; 7367  .D........
	defb 000h,000h,000h,000h,000h,000h,000h,014h,0a1h,000h	; 7371  ..........
	defb 089h,004h,0a1h,044h,081h,0c3h,0ffh,0dfh,0dfh,000h	; 737b  ...D......
	defb 000h,000h,041h,024h,000h,055h,080h,0c3h,0ffh,000h	; 7385  ..A$.U....
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 738f  ..........
	defb 000h,000h,000h,07ch,000h,000h,000h,000h,000h,000h	; 7399  ...|......
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 73a3  ..........
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 73ad  ..........
	defb 07ch,0c6h,0c6h,0c6h,0ceh,0ceh,0ceh,07ch,000h,000h	; 73b7  |......|..
	defb 038h,018h,018h,018h,038h,038h,038h,038h,000h,000h	; 73c1  8...8888..
	defb 0fch,006h,006h,07ch,0e0h,0e0h,0e0h,0feh,000h,000h	; 73cb  ...|......
	defb 0fch,006h,006h,07eh,00eh,00eh,00eh,0fch,000h,000h	; 73d5  ...~......
	defb 00eh,01eh,036h,066h,0c6h,0ffh,00eh,00eh,000h,000h	; 73df  ..6f......
	defb 0fch,0c0h,0c0h,0fch,00eh,00eh,00eh,0fch,000h,000h	; 73e9  ..........
	defb 07ch,0c0h,0c0h,0fch,0e6h,0e6h,0e6h,07ch,000h,000h	; 73f3  |......|..
	defb 0feh,006h,00ch,018h,038h,038h,038h,038h,000h,000h	; 73fd  ....8888..
	defb 07ch,0c6h,0c6h,07ch,0e6h,0e6h,0e6h,07ch,000h,000h	; 7407  |..|...|..
	defb 07ch,0c6h,0c6h,0c6h,07eh,00eh,0ceh,07ch,000h,000h	; 7411  |...~..|..
	defb 000h,038h,038h,000h,000h,038h,038h,000h,000h,000h	; 741b  .88..88...
	defb 000h,038h,038h,000h,000h,038h,038h,070h,000h,000h	; 7425  .88..88p..
	defb 00eh,01ch,038h,070h,070h,038h,01ch,00eh,000h,000h	; 742f  ..8pp8....
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,0ffh	; 7439  ..........
	defb 070h,038h,01ch,00eh,00eh,01ch,038h,070h,000h,000h	; 7443  p8....8p..
	defb 07ch,0ceh,0ceh,01ch,038h,038h,000h,038h,000h,000h	; 744d  |...88.8..
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 7457  ..........
	defb 03ch,066h,066h,07eh,0e6h,0e6h,0e6h,0e6h,000h,000h	; 7461  <ff~......
	defb 0fch,0c6h,0c6h,0fch,0e6h,0e6h,0e6h,0fch,000h,000h	; 746b  ..........
	defb 07ch,0c6h,0c6h,0c0h,0e0h,0e6h,0e6h,07ch,000h,000h	; 7475  |......|..
	defb 0fch,0c6h,0c6h,0c6h,0e6h,0e6h,0e6h,0fch,000h,000h	; 747f  ..........
	defb 0feh,0c0h,0c0h,0fch,0e0h,0e0h,0e0h,0feh,000h,000h	; 7489  ..........
	defb 0feh,0c0h,0c0h,0fch,0e0h,0e0h,0e0h,0e0h,000h,000h	; 7493  ..........
	defb 0fch,0c6h,0c0h,0ceh,0e6h,0e6h,0e6h,07ch,000h,000h	; 749d  .......|..
	defb 0c6h,0c6h,0c6h,0feh,0e6h,0e6h,0e6h,0e6h,000h,000h	; 74a7  ..........
	defb 030h,030h,030h,030h,038h,038h,038h,038h,000h,000h	; 74b1  00008888..
	defb 006h,006h,006h,006h,00eh,0ceh,0ceh,07ch,000h,000h	; 74bb  .......|..
	defb 0c6h,0cch,0d8h,0f0h,0f0h,0f8h,0ech,0e6h,000h,000h	; 74c5  ..........
	defb 0c0h,0c0h,0c0h,0c0h,0e0h,0e0h,0e0h,0feh,000h,000h	; 74cf  ..........
	defb 0c6h,0eeh,0f6h,0d6h,0c6h,0ceh,0ceh,0ceh,000h,000h	; 74d9  ..........
	defb 0c6h,0e6h,0f6h,0deh,0ceh,0e6h,0e6h,0e6h,000h,000h	; 74e3  ..........
	defb 07ch,0ceh,0ceh,0ceh,0c6h,0c6h,0c6h,07ch,000h,000h	; 74ed  |......|..
	defb 0fch,0c6h,0c6h,0c6h,0fch,0e0h,0e0h,0e0h,000h,000h	; 74f7  ..........
	defb 07ch,0c6h,0c6h,0c6h,0c6h,0deh,0cch,076h,000h,000h	; 7501  |......v..
	defb 0fch,0c6h,0c6h,0c6h,0fch,0ech,0e6h,0e6h,000h,000h	; 750b  ..........
	defb 07ch,0c6h,0c0h,07ch,00eh,00eh,0ceh,07ch,000h,000h	; 7515  |..|...|..
	defb 0feh,030h,030h,030h,038h,038h,038h,038h,000h,000h	; 751f  .0008888..
	defb 0c6h,0c6h,0c6h,0c6h,0e6h,0e6h,0e6h,07ch,000h,000h	; 7529  .......|..
	defb 0e6h,0e6h,0e6h,0e6h,06ch,06ch,06ch,038h,000h,000h	; 7533  ....lll8..
	defb 0d6h,0d6h,0d6h,0d6h,0d6h,0f6h,0f6h,07eh,000h,000h	; 753d  .......~..
	defb 0ceh,0ceh,068h,030h,018h,02ch,0e6h,0e6h,000h,000h	; 7547  ..h0.,....
	defb 0c6h,0c6h,0c6h,06ch,038h,038h,038h,038h,000h,000h	; 7551  ...l8888..
	defb 0feh,0c6h,00ch,018h,030h,060h,0c6h,0feh,000h,000h	; 755b  ....0`....
	defb 008h,010h,020h,020h,020h,020h,010h,008h,000h,000h	; 7565  ..    ....
	defb 018h,018h,018h,018h,018h,018h,018h,018h,018h,000h	; 756f  ..........
	defb 010h,008h,004h,004h,004h,004h,008h,010h,000h,000h	; 7579  ..........
	defb 038h,020h,020h,020h,020h,020h,020h,038h,000h,000h	; 7583  8      8..
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 758d  ..........
	defb 0ffh,000h,000h,01ch,022h,040h,04eh,042h,022h,01ch	; 7597  ...."@NB".
	defb 0ffh,000h,000h,018h,024h,042h,07eh,042h,042h,042h	; 75a1  ....$B~BBB
	defb 0ffh,000h,000h,042h,066h,05ah,05ah,042h,042h,042h	; 75ab  ...BfZZBBB
	defb 0ffh,000h,000h,07eh,040h,040h,078h,040h,040h,07eh	; 75b5  ...~@@x@@~
	defb 0ffh,000h,000h,006h,009h,010h,010h,010h,009h,006h	; 75bf  ..........
	defb 0ffh,000h,000h,010h,010h,090h,090h,090h,009h,006h	; 75c9  ..........
	defb 0ffh,000h,000h,09fh,090h,090h,09eh,090h,010h,01fh	; 75d3  ..........
	defb 0ffh,000h,000h,0bch,022h,022h,03ch,028h,024h,0a2h	; 75dd  ....""<($.
	defb 0ffh,000h,000h,01ch,022h,042h,04eh,040h,022h,01ch	; 75e7  ...."BN@".
	defb 0ffh,000h,000h,042h,042h,042h,07eh,042h,024h,018h	; 75f1  ...BBB~B$.
	defb 0ffh,000h,000h,042h,042h,042h,05ah,05ah,066h,042h	; 75fb  ...BBBZZfB
	defb 0ffh,000h,000h,07eh,040h,040h,078h,040h,040h,07eh	; 7605  ...~@@x@@~
	defb 0ffh,000h,000h,006h,009h,010h,010h,010h,009h,006h	; 760f  ..........
	defb 0ffh,000h,000h,006h,009h,090h,090h,090h,010h,010h	; 7619  ..........
	defb 0ffh,000h,000h,01fh,010h,090h,09eh,090h,090h,09fh	; 7623  ..........
	defb 0ffh,000h,000h,0a2h,024h,028h,03ch,022h,022h,0bch	; 762d  ....$(<"".
	defb 000h,000h,0ffh,000h,03eh,040h,04eh,042h,03eh,000h	; 7637  ....>@NB>.
	defb 000h,000h,0ffh,000h,03ch,042h,07eh,042h,042h,000h	; 7641  ....<B~BB.
	defb 000h,000h,0ffh,000h,066h,05ah,05ah,042h,042h,000h	; 764b  ....fZZBB.
	defb 000h,000h,0ffh,000h,07ch,040h,078h,040h,07ch,000h	; 7655  ....|@x@|.
	defb 000h,000h,0ffh,000h,00fh,010h,010h,010h,00fh,000h	; 765f  ..........
	defb 000h,000h,0ffh,000h,010h,090h,090h,090h,00fh,000h	; 7669  ..........
	defb 000h,000h,0ffh,000h,09fh,090h,09eh,090h,01fh,000h	; 7673  ..........
	defb 000h,000h,0ffh,000h,0bch,022h,03ch,028h,0a4h,000h	; 767d  ....."<(..
	defb 000h,000h,0ffh,000h,03eh,042h,04eh,040h,03eh,000h	; 7687  ....>BN@>.
	defb 000h,000h,0ffh,000h,042h,042h,07eh,042h,03ch,000h	; 7691  ....BB~B<.
	defb 000h,000h,0ffh,000h,042h,042h,05ah,05ah,066h,000h	; 769b  ....BBZZf.
	defb 000h,000h,0ffh,000h,07ch,040h,078h,040h,07ch,000h	; 76a5  ....|@x@|.
	defb 000h,000h,0ffh,000h,00fh,010h,010h,010h,00fh,000h	; 76af  ..........
	defb 000h,000h,0ffh,000h,00fh,090h,090h,090h,010h,000h	; 76b9  ..........
	defb 000h,000h,0ffh,000h,01fh,090h,09eh,090h,09fh,000h	; 76c3  ..........
	defb 000h,000h,0ffh,000h,0a4h,028h,03ch,022h,0bch,000h	; 76cd  .....(<"..
	defb 000h,000h,000h,000h,0ffh,000h,04eh,000h,0ffh,000h	; 76d7  ......N...
	defb 000h,000h,000h,000h,0ffh,000h,07eh,000h,0ffh,000h	; 76e1  ......~...
	defb 000h,000h,000h,000h,0ffh,000h,05ah,000h,0ffh,000h	; 76eb  ......Z...
	defb 000h,000h,000h,000h,0ffh,000h,078h,000h,0ffh,000h	; 76f5  ......x...
	defb 000h,000h,000h,000h,0ffh,000h,01fh,000h,0ffh,000h	; 76ff  ..........
	defb 000h,000h,000h,000h,0ffh,000h,09fh,000h,0ffh,000h	; 7709  ..........
	defb 000h,000h,000h,000h,0ffh,000h,09fh,000h,0ffh,000h	; 7713  ..........
	defb 000h,000h,000h,000h,0ffh,000h,03eh,000h,0ffh,000h	; 771d  ......>...
	defb 080h,080h,080h,080h,080h,080h,080h,080h,080h,080h	; 7727  ..........
	defb 001h,001h,001h,001h,001h,001h,001h,001h,001h,001h	; 7731  ..........
	defb 080h,080h,080h,080h,000h,000h,000h,000h,000h,000h	; 773b  ..........
	defb 001h,001h,001h,001h,000h,000h,000h,000h,000h,000h	; 7745  ..........
	defb 000h,000h,080h,080h,080h,080h,080h,080h,080h,080h	; 774f  ..........
	defb 000h,000h,001h,001h,001h,001h,001h,001h,001h,001h	; 7759  ..........
	defb 000h,000h,000h,000h,080h,080h,080h,080h,080h,000h	; 7763  ..........
	defb 000h,000h,000h,000h,001h,001h,001h,001h,001h,000h	; 776d  ..........
	defb 000h,000h,000h,0ffh,000h,000h,000h,000h,000h,000h	; 7777  ..........
	defb 0ffh,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 7781  ..........
	defb 000h,000h,000h,000h,000h,000h,0ffh,000h,000h,000h	; 778b  ..........
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 7795  ..........
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 779f  ..........
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 77a9  ..........
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 77b3  ..........
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 77bd  ..........
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 77c7  ..........
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 77d1  ..........
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 77db  ..........
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 77e5  ..........
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 77ef  ..........
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 77f9  ..........
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 7803  ..........
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 780d  ..........
	defb 01fh,03fh,03fh,03fh,07fh,07fh,07fh,07fh,07fh,03fh	; 7817  .???.....?
	defb 0e0h,0c0h,0c0h,0c0h,0ffh,0ffh,0ffh,0ffh,0ffh,0feh	; 7821  ..........
	defb 00fh,01fh,01fh,01fh,09fh,09fh,09fh,01fh,00fh,003h	; 782b  ..........
	defb 0e3h,0e3h,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; 7835  ..........
	defb 0feh,0fch,0fch,0fch,0f9h,0f9h,0f1h,0f1h,0e0h,080h	; 783f  ..........
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,03fh	; 7849  .........?
	defb 08fh,01fh,01fh,01fh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; 7853  ..........
	defb 0f3h,0e7h,0e7h,0c7h,0cfh,0cfh,08fh,08fh,087h,0c1h	; 785d  ..........
	defb 0ffh,0ffh,0fch,0fch,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; 7867  ..........
	defb 0ffh,0fch,000h,001h,0ffh,0ffh,0feh,0feh,0fch,0f0h	; 7871  ..........
	defb 003h,007h,087h,087h,00fh,00fh,00fh,01fh,01fh,01fh	; 787b  ..........
	defb 0fbh,0f9h,0f9h,0f9h,0f1h,0f1h,0f1h,0e0h,0e0h,0f0h	; 7885  ..........
	defb 0f8h,0f8h,0fch,0ffh,0ffh,0ffh,0ffh,0ffh,0feh,0fch	; 788f  ..........
	defb 00fh,01fh,05fh,0dfh,0bfh,0bfh,03fh,03fh,01fh,007h	; 7899  .._...??..
	defb 0f1h,0e3h,0e3h,0e7h,0ffh,0ffh,0ffh,0ffh,0f7h,0c7h	; 78a3  ..........
	defb 0feh,0fch,0fch,0fch,0f9h,0f9h,0f9h,0f3h,0f3h,0fbh	; 78ad  ..........
	defb 07fh,0ffh,0ffh,0ffh,0feh,0feh,0feh,0fch,0fch,0feh	; 78b7  ..........
	defb 08fh,01fh,01fh,01fh,03fh,03fh,03fh,07fh,07fh,07fh	; 78c1  ....???...
	defb 0f3h,0e7h,0e7h,0e7h,0cfh,0cfh,0cfh,09fh,09fh,0dfh	; 78cb  ..........
	defb 0fch,0f8h,0f8h,0f8h,0f1h,0f1h,0f1h,0e3h,0e3h,0f3h	; 78d5  ..........
	defb 07fh,0ffh,0ffh,0ffh,0feh,0feh,0feh,0fch,0fch,0feh	; 78df  ..........
	defb 09fh,03fh,03fh,03fh,07fh,07fh,07fh,07fh,03fh,00fh	; 78e9  .???....?.
	defb 0ffh,0ffh,0c0h,0c0h,0ffh,0ffh,0ffh,0ffh,0ffh,0feh	; 78f3  ..........
	defb 0f0h,0c1h,009h,019h,0f3h,0f3h,0e3h,0e7h,0c7h,007h	; 78fd  ..........
	defb 0ffh,0feh,0feh,0feh,0fch,0fch,0fch,0f8h,0fch,0feh	; 7907  ..........
	defb 000h,000h,000h,000h,000h,00fh,002h,002h,002h,002h	; 7911  ..........
	defb 000h,000h,000h,000h,000h,0a2h,036h,02ah,022h,022h	; 791b  ......6*""
	defb 003h,003h,007h,007h,007h,00fh,00fh,00fh,01fh,01fh	; 7925  ..........
	defb 0fch,0fch,0f8h,0f8h,0f8h,0f0h,0f0h,0f0h,0e0h,0e0h	; 792f  ..........
	defb 000h,000h,001h,003h,003h,007h,007h,007h,00fh,00fh	; 7939  ..........
	defb 03fh,0ffh,0ffh,0ffh,0ffh,0fch,0f8h,0f8h,0f0h,0f0h	; 7943  ?.........
	defb 0feh,0ffh,0ffh,0ffh,0ffh,07fh,0ffh,0ffh,0feh,0feh	; 794d  ..........
	defb 001h,007h,00fh,01fh,01fh,03fh,03fh,03fh,07fh,07fh	; 7957  .....???..
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0e7h,0c7h,0c7h,08fh,08fh	; 7961  ..........
	defb 0feh,0feh,0feh,0fch,0fch,0f9h,0f9h,0f9h,0f3h,0f3h	; 796b  ..........
	defb 00fh,03fh,07fh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; 7975  .?........
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,08fh,01fh,01fh,0ffh,0ffh	; 797f  ..........
	defb 0c0h,0e0h,0f0h,0f0h,0f0h,0f1h,0e1h,0e1h,0c3h,0c3h	; 7989  ..........
	defb 07fh,07fh,0ffh,0ffh,0ffh,0ffh,0ffh,0feh,0fch,0fdh	; 7993  ..........
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0f8h,0f8h,0f8h	; 799d  ..........
	defb 0f3h,0f1h,0e1h,0e3h,0c3h,087h,007h,007h,00fh,00fh	; 79a7  ..........
	defb 0feh,0feh,0feh,0fch,0fch,0fch,0f8h,0f8h,0f1h,0f1h	; 79b1  ..........
	defb 07fh,03fh,03fh,07fh,07fh,07fh,0ffh,0ffh,0feh,0feh	; 79bb  .??.......
	defb 0dfh,0cfh,0cfh,09fh,09fh,09fh,03fh,03fh,07fh,07fh	; 79c5  ......??..
	defb 0f1h,0f7h,0ffh,0ffh,0ffh,0ffh,0e7h,0c7h,0c7h,08fh	; 79cf  ..........
	defb 0e0h,0f0h,0f8h,0f8h,0fch,0fch,0f9h,0f9h,0f3h,0f3h	; 79d9  ..........
	defb 0ffh,07fh,07fh,0ffh,0ffh,0ffh,0ffh,0feh,0feh,0fch	; 79e3  ..........
	defb 08fh,0bfh,0ffh,0ffh,0ffh,0ffh,03fh,03fh,07fh,07fh	; 79ed  ......??..
	defb 000h,081h,0c3h,0c7h,0e7h,0e7h,0cfh,0cfh,09fh,09fh	; 79f7  ..........
	defb 07fh,0ffh,0ffh,0ffh,0ffh,0f8h,0f1h,0f1h,0ffh,0ffh	; 7a01  ..........
	defb 0fch,0feh,0ffh,0ffh,0ffh,0ffh,0feh,0feh,0fch,0f8h	; 7a0b  ..........
	defb 03fh,01fh,01fh,03fh,03fh,03fh,07fh,07fh,0ffh,0ffh	; 7a15  ?..???....
	defb 0c7h,0efh,0ffh,0ffh,0ffh,0ffh,0ffh,0e0h,080h,000h	; 7a1f  ..........
	defb 0f0h,0f0h,0f0h,0e0h,0e0h,0c0h,080h,000h,000h,000h	; 7a29  ..........
	defb 001h,000h,000h,000h,000h,000h,001h,001h,001h,003h	; 7a33  ..........
	defb 0ffh,07fh,07fh,0ffh,0ffh,0ffh,0feh,0feh,0feh,0fch	; 7a3d  ..........
	defb 080h,080h,080h,000h,000h,000h,000h,000h,000h,000h	; 7a47  ..........
	defb 0ffh,03fh,03fh,03fh,07fh,07fh,07fh,0ffh,0ffh,0ffh	; 7a51  .???......
	defb 0c0h,0c0h,0c0h,080h,080h,080h,000h,000h,000h,000h	; 7a5b  ..........
	defb 03fh,00fh,00fh,01fh,01fh,01fh,03fh,03fh,03fh,07fh	; 7a65  ?.....???.
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0c7h,0c7h,0c7h,08fh	; 7a6f  ..........
	defb 0f0h,0f8h,0fch,0fch,0fch,0fch,0f8h,0f8h,0f8h,0f0h	; 7a79  ..........
	defb 000h,000h,000h,000h,001h,003h,007h,007h,00eh,00eh	; 7a83  ..........
	defb 003h,01fh,078h,0e0h,0c0h,080h,000h,000h,000h,000h	; 7a8d  ..x.......
	defb 0e0h,01dh,007h,001h,000h,000h,000h,000h,000h,000h	; 7a97  ..........
	defb 027h,0e3h,0c6h,0c6h,08ch,00dh,01ah,01ch,030h,031h	; 7aa1  '.......01
	defb 000h,000h,000h,000h,000h,0e1h,063h,0ceh,0cch,098h	; 7aab  ......c...
	defb 000h,000h,000h,000h,000h,0e1h,033h,037h,03bh,066h	; 7ab5  ......37;f
	defb 000h,000h,000h,000h,000h,0bbh,0deh,018h,018h,031h	; 7abf  .........1
	defb 000h,000h,000h,003h,007h,0cfh,0f6h,0cch,0cch,098h	; 7ac9  ..........
	defb 000h,000h,000h,000h,000h,0c7h,07bh,066h,066h,0cch	; 7ad3  ......{ff.
	defb 0c0h,0c0h,000h,000h,000h,08eh,033h,063h,066h,0cch	; 7add  ......3cf.
	defb 000h,000h,000h,000h,000h,03bh,0dch,031h,031h,063h	; 7ae7  .....;.11c
	defb 000h,000h,000h,000h,000h,0c3h,0cch,098h,098h,00ch	; 7af1  ..........
	defb 003h,001h,003h,003h,006h,0c6h,06fh,0cch,058h,018h	; 7afb  ......o.X.
	defb 080h,080h,000h,000h,000h,0f7h,033h,066h,066h,0cch	; 7b05  ......3ff.
	defb 0c0h,0c0h,000h,018h,038h,07eh,0b3h,063h,063h,0c6h	; 7b0f  ....8~.cc.
	defb 01ch,01ch,01ch,01ch,01ch,00ch,00ch,006h,006h,003h	; 7b19  ..........
	defb 001h,003h,006h,00eh,00eh,004h,000h,000h,000h,000h	; 7b23  ..........
	defb 0c0h,020h,020h,010h,011h,011h,013h,020h,020h,0c0h	; 7b2d  .  ....  .
	defb 061h,063h,0c3h,0c3h,086h,08ch,0c7h,000h,000h,000h	; 7b37  ac........
	defb 098h,030h,030h,061h,061h,067h,01bh,000h,000h,000h	; 7b41  .00aag....
	defb 066h,0cch,0cch,098h,098h,031h,0b1h,000h,000h,000h	; 7b4b  f....1....
	defb 031h,063h,063h,0c6h,0c6h,08eh,08ch,001h,001h,003h	; 7b55  1cc.......
	defb 098h,031h,031h,063h,063h,0f6h,0dch,080h,080h,000h	; 7b5f  .11cc.....
	defb 0cch,099h,099h,033h,033h,06bh,031h,000h,000h,000h	; 7b69  ...33k1...
	defb 0cch,098h,098h,031h,031h,063h,0c3h,000h,000h,000h	; 7b73  ...11c....
	defb 063h,0c6h,0c6h,08ch,08ch,01ah,00ch,000h,000h,000h	; 7b7d  c.........
	defb 00ch,026h,066h,086h,086h,08ch,071h,000h,000h,000h	; 7b87  .&f...q...
	defb 030h,031h,061h,063h,0c3h,0c6h,0e3h,000h,000h,000h	; 7b91  01ac......
	defb 0cch,099h,099h,033h,033h,067h,036h,00ch,00ch,018h	; 7b9b  ...33g6...
	defb 0c6h,08ch,08ch,018h,018h,0b0h,0e0h,000h,000h,000h	; 7ba5  ..........
	defb 001h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 7baf  ..........
	defb 081h,07eh,000h,000h,000h,000h,000h,000h,000h,000h	; 7bb9  .~........
	defb 003h,00fh,000h,000h,000h,000h,000h,000h,000h,000h	; 7bc3  ..........
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 7bcd  ..........

; ----------------------------------------------------------------------
; DATOS losetas_color: Los colores de las losetas 0 a 9F, diez bytes cada una.
;   De la A0 en adelante no hacen falta: van en blanco
;   0x7bd7..0x8217  (1600 bytes)
DATA_losetas_color:
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 7bd7  ..........
	defb 050h,050h,050h,050h,0f0h,050h,050h,050h,050h,050h	; 7be1  PPPP.PPPPP
	defb 050h,050h,050h,050h,0f0h,050h,050h,050h,050h,050h	; 7beb  PPPP.PPPPP
	defb 050h,050h,050h,050h,050h,050h,050h,050h,050h,050h	; 7bf5  PPPPPPPPPP
	defb 0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h	; 7bff  ..........
	defb 0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h	; 7c09  ..........
	defb 0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h	; 7c13  ..........
	defb 0f0h,0f0h,0f0h,0f0h,0f0h,060h,0f0h,060h,0f0h,0f0h	; 7c1d  .....`.`..
	defb 060h,060h,060h,060h,060h,060h,060h,060h,060h,060h	; 7c27  ``````````
	defb 0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h	; 7c31  ..........
	defb 050h,050h,050h,050h,050h,050h,050h,050h,050h,050h	; 7c3b  PPPPPPPPPP
	defb 050h,050h,050h,050h,050h,050h,050h,050h,050h,050h	; 7c45  PPPPPPPPPP
	defb 060h,060h,060h,060h,060h,060h,060h,060h,060h,060h	; 7c4f  ``````````
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 7c59  ..........
	defb 060h,060h,060h,060h,060h,060h,060h,060h,060h,060h	; 7c63  ``````````
	defb 060h,060h,060h,060h,060h,060h,060h,060h,060h,060h	; 7c6d  ``````````
	defb 060h,060h,060h,060h,060h,060h,060h,060h,060h,060h	; 7c77  ``````````
	defb 060h,060h,060h,060h,060h,060h,060h,060h,060h,060h	; 7c81  ``````````
	defb 060h,060h,060h,060h,060h,060h,060h,060h,060h,060h	; 7c8b  ``````````
	defb 060h,060h,060h,060h,060h,060h,060h,060h,060h,060h	; 7c95  ``````````
	defb 060h,060h,060h,060h,060h,060h,060h,060h,060h,060h	; 7c9f  ``````````
	defb 060h,060h,060h,060h,060h,060h,060h,060h,060h,060h	; 7ca9  ``````````
	defb 060h,060h,060h,060h,060h,060h,060h,060h,060h,060h	; 7cb3  ``````````
	defb 060h,060h,060h,060h,060h,060h,060h,060h,060h,060h	; 7cbd  ``````````
	defb 060h,060h,060h,060h,060h,060h,060h,060h,060h,060h	; 7cc7  ``````````
	defb 060h,060h,060h,060h,060h,060h,060h,060h,060h,060h	; 7cd1  ``````````
	defb 060h,060h,060h,060h,060h,060h,060h,060h,060h,060h	; 7cdb  ``````````
	defb 060h,060h,060h,060h,060h,060h,060h,060h,060h,060h	; 7ce5  ``````````
	defb 060h,060h,060h,060h,060h,060h,060h,060h,060h,060h	; 7cef  ``````````
	defb 060h,060h,060h,060h,060h,060h,060h,060h,060h,060h	; 7cf9  ``````````
	defb 060h,060h,060h,060h,060h,060h,060h,060h,060h,060h	; 7d03  ``````````
	defb 060h,060h,060h,060h,060h,060h,060h,060h,060h,060h	; 7d0d  ``````````
	defb 0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h	; 7d17  ..........
	defb 0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h	; 7d21  ..........
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 7d2b  ..........
	defb 0b0h,0b0h,0b0h,0b0h,0b0h,0b0h,0b0h,0b0h,0b0h,0b0h	; 7d35  ..........
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 7d3f  ..........
	defb 0a0h,0a0h,0a0h,0a0h,0a0h,0a0h,0a0h,0a0h,0a0h,0a0h	; 7d49  ..........
	defb 060h,060h,050h,050h,050h,050h,050h,050h,050h,050h	; 7d53  ``PPPPPPPP
	defb 0a0h,0a0h,0a0h,0a0h,0a0h,0a0h,0a0h,0a0h,0a0h,0a0h	; 7d5d  ..........
	defb 0a0h,0a0h,0a0h,060h,060h,050h,050h,050h,050h,050h	; 7d67  ...``PPPPP
	defb 0a0h,0a0h,0a0h,0a0h,0a0h,0a0h,0a0h,0a0h,0a0h,0a0h	; 7d71  ..........
	defb 0a0h,0a0h,0a0h,0a0h,0a0h,060h,060h,050h,050h,050h	; 7d7b  .....``PPP
	defb 0a0h,0a0h,0a0h,0a0h,0a0h,0a0h,0a0h,060h,060h,050h	; 7d85  .......``P
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 7d8f  ..........
	defb 000h,000h,000h,0f0h,0f0h,0f0h,0f0h,0f0h,000h,000h	; 7d99  ..........
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 7da3  ..........
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 7dad  ..........
	defb 060h,060h,060h,060h,060h,060h,060h,060h,060h,060h	; 7db7  ``````````
	defb 060h,060h,060h,060h,060h,060h,060h,060h,060h,060h	; 7dc1  ``````````
	defb 060h,060h,060h,060h,060h,060h,060h,060h,060h,060h	; 7dcb  ``````````
	defb 060h,060h,060h,060h,060h,060h,060h,060h,060h,060h	; 7dd5  ``````````
	defb 060h,060h,060h,060h,060h,060h,060h,060h,060h,060h	; 7ddf  ``````````
	defb 060h,060h,060h,060h,060h,060h,060h,060h,060h,060h	; 7de9  ``````````
	defb 060h,060h,060h,060h,060h,060h,060h,060h,060h,060h	; 7df3  ``````````
	defb 060h,060h,060h,060h,060h,060h,060h,060h,060h,060h	; 7dfd  ``````````
	defb 060h,060h,060h,060h,060h,060h,060h,060h,060h,060h	; 7e07  ``````````
	defb 060h,060h,060h,060h,060h,060h,060h,060h,060h,060h	; 7e11  ``````````
	defb 0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h	; 7e1b  ..........
	defb 0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h	; 7e25  ..........
	defb 0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h	; 7e2f  ..........
	defb 0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h	; 7e39  ..........
	defb 0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h	; 7e43  ..........
	defb 0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h	; 7e4d  ..........
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 7e57  ..........
	defb 050h,050h,050h,050h,050h,050h,050h,050h,050h,050h	; 7e61  PPPPPPPPPP
	defb 050h,050h,050h,050h,050h,050h,050h,050h,050h,050h	; 7e6b  PPPPPPPPPP
	defb 050h,050h,050h,050h,050h,050h,050h,050h,050h,050h	; 7e75  PPPPPPPPPP
	defb 050h,050h,050h,050h,050h,050h,050h,050h,050h,050h	; 7e7f  PPPPPPPPPP
	defb 050h,050h,050h,050h,050h,050h,050h,050h,050h,050h	; 7e89  PPPPPPPPPP
	defb 050h,050h,050h,050h,050h,050h,050h,050h,050h,050h	; 7e93  PPPPPPPPPP
	defb 050h,050h,050h,050h,050h,050h,050h,050h,050h,050h	; 7e9d  PPPPPPPPPP
	defb 050h,050h,050h,050h,050h,050h,050h,050h,050h,050h	; 7ea7  PPPPPPPPPP
	defb 050h,050h,050h,050h,050h,050h,050h,050h,050h,050h	; 7eb1  PPPPPPPPPP
	defb 050h,050h,050h,050h,050h,050h,050h,050h,050h,050h	; 7ebb  PPPPPPPPPP
	defb 050h,050h,050h,050h,050h,050h,050h,050h,050h,050h	; 7ec5  PPPPPPPPPP
	defb 050h,050h,050h,050h,050h,050h,050h,050h,050h,050h	; 7ecf  PPPPPPPPPP
	defb 050h,050h,050h,050h,050h,050h,050h,050h,050h,050h	; 7ed9  PPPPPPPPPP
	defb 050h,050h,050h,050h,050h,050h,050h,050h,050h,050h	; 7ee3  PPPPPPPPPP
	defb 050h,050h,050h,050h,050h,050h,050h,050h,050h,050h	; 7eed  PPPPPPPPPP
	defb 050h,050h,050h,050h,050h,050h,050h,050h,050h,050h	; 7ef7  PPPPPPPPPP
	defb 050h,050h,050h,050h,050h,050h,050h,050h,050h,050h	; 7f01  PPPPPPPPPP
	defb 050h,050h,050h,050h,050h,050h,050h,050h,050h,050h	; 7f0b  PPPPPPPPPP
	defb 050h,050h,050h,050h,050h,050h,050h,050h,050h,050h	; 7f15  PPPPPPPPPP
	defb 050h,050h,050h,050h,050h,050h,050h,050h,050h,050h	; 7f1f  PPPPPPPPPP
	defb 050h,050h,050h,050h,050h,050h,050h,050h,050h,050h	; 7f29  PPPPPPPPPP
	defb 050h,050h,050h,050h,050h,050h,050h,050h,050h,050h	; 7f33  PPPPPPPPPP
	defb 050h,050h,050h,050h,050h,050h,050h,050h,050h,050h	; 7f3d  PPPPPPPPPP
	defb 050h,050h,050h,050h,050h,050h,050h,050h,050h,050h	; 7f47  PPPPPPPPPP
	defb 050h,050h,050h,050h,050h,050h,050h,050h,050h,050h	; 7f51  PPPPPPPPPP
	defb 050h,050h,050h,050h,050h,050h,050h,050h,050h,050h	; 7f5b  PPPPPPPPPP
	defb 0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h	; 7f65  ..........
	defb 0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h	; 7f6f  ..........
	defb 0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h	; 7f79  ..........
	defb 0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h	; 7f83  ..........
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 7f8d  ..........
	defb 060h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h	; 7f97  `.........
	defb 060h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h	; 7fa1  `.........
	defb 060h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h	; 7fab  `.........
	defb 060h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h	; 7fb5  `.........
	defb 060h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h	; 7fbf  `.........
	defb 060h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h	; 7fc9  `.........
	defb 060h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h	; 7fd3  `.........
	defb 060h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h	; 7fdd  `.........
	defb 060h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h	; 7fe7  `.........
	defb 060h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h	; 7ff1  `.........
	defb 060h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h	; 7ffb  `.........
	defb 060h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h	; 8005  `.........
	defb 060h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h	; 800f  `.........
	defb 060h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h	; 8019  `.........
	defb 060h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h	; 8023  `.........
	defb 060h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h	; 802d  `.........
	defb 060h,060h,060h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h	; 8037  ```.......
	defb 060h,060h,060h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h	; 8041  ```.......
	defb 060h,060h,060h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h	; 804b  ```.......
	defb 060h,060h,060h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h	; 8055  ```.......
	defb 060h,060h,060h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h	; 805f  ```.......
	defb 060h,060h,060h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h	; 8069  ```.......
	defb 060h,060h,060h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h	; 8073  ```.......
	defb 060h,060h,060h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h	; 807d  ```.......
	defb 060h,060h,060h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h	; 8087  ```.......
	defb 060h,060h,060h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h	; 8091  ```.......
	defb 060h,060h,060h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h	; 809b  ```.......
	defb 060h,060h,060h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h	; 80a5  ```.......
	defb 060h,060h,060h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h	; 80af  ```.......
	defb 060h,060h,060h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h	; 80b9  ```.......
	defb 060h,060h,060h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h	; 80c3  ```.......
	defb 060h,060h,060h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h	; 80cd  ```.......
	defb 060h,060h,060h,060h,060h,0f0h,0f0h,0f0h,060h,060h	; 80d7  `````...``
	defb 060h,060h,060h,060h,060h,0f0h,0f0h,0f0h,060h,060h	; 80e1  `````...``
	defb 060h,060h,060h,060h,060h,0f0h,0f0h,0f0h,060h,060h	; 80eb  `````...``
	defb 060h,060h,060h,060h,060h,0f0h,0f0h,0f0h,060h,060h	; 80f5  `````...``
	defb 060h,060h,060h,060h,060h,0f0h,0f0h,0f0h,060h,060h	; 80ff  `````...``
	defb 060h,060h,060h,060h,060h,0f0h,0f0h,0f0h,060h,060h	; 8109  `````...``
	defb 060h,060h,060h,060h,060h,0f0h,0f0h,0f0h,060h,060h	; 8113  `````...``
	defb 060h,060h,060h,060h,060h,0f0h,0f0h,0f0h,060h,060h	; 811d  `````...``
	defb 060h,060h,060h,060h,060h,060h,060h,060h,060h,060h	; 8127  ``````````
	defb 060h,060h,060h,060h,060h,060h,060h,060h,060h,060h	; 8131  ``````````
	defb 060h,060h,060h,060h,060h,060h,060h,060h,060h,060h	; 813b  ``````````
	defb 060h,060h,060h,060h,060h,060h,060h,060h,060h,060h	; 8145  ``````````
	defb 060h,060h,060h,060h,060h,060h,060h,060h,060h,060h	; 814f  ``````````
	defb 060h,060h,060h,060h,060h,060h,060h,060h,060h,060h	; 8159  ``````````
	defb 060h,060h,060h,060h,060h,060h,060h,060h,060h,060h	; 8163  ``````````
	defb 060h,060h,060h,060h,060h,060h,060h,060h,060h,060h	; 816d  ``````````
	defb 060h,060h,060h,060h,060h,060h,060h,060h,060h,060h	; 8177  ``````````
	defb 060h,060h,060h,060h,060h,060h,060h,060h,060h,060h	; 8181  ``````````
	defb 060h,060h,060h,060h,060h,060h,060h,060h,060h,060h	; 818b  ``````````
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 8195  ..........
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 819f  ..........
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 81a9  ..........
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 81b3  ..........
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 81bd  ..........
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 81c7  ..........
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 81d1  ..........
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 81db  ..........
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 81e5  ..........
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 81ef  ..........
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 81f9  ..........
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 8203  ..........
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 820d  ..........

; ----------------------------------------------------------------------
; DATOS resto_ajeno: 233 bytes, casi todos codigo Z80 de OTRO programa,
;   cortado por los dos lados: acaba a media instruccion donde empieza el
;   nivel 1. Desde 8219 son cinco trozos de rutinas de objetos con IX: +0 bit
;   7 ya preparado, +1 la Y, +3 el dibujo, +4 el color (8F, que parpadea con
;   xor), +6 como se mueve, +17 la velocidad. Es el mismo reparto de campos, y
;   a trozos el mismo codigo, que los enemigos de Zanac. Llama a 4557, 456B,
;   492B, 4BD5 y 7134, que aqui caen en medio de otras rutinas. No lo lee
;   nadie
;   0x8217..0x8300  (233 bytes)
DATA_resto_ajeno:
	defb 000h,004h,08fh,0ddh,036h,003h,010h,0ddh,0cbh,000h,0feh,0c9h,0ddh,07eh,004h,0eeh	; 8217  ....6........~..
	defb 00ch,0ddh,077h,004h,0cdh,02bh,049h,0c3h,06bh,045h,0ddh,0cbh,000h,07eh,020h,01ch	; 8227  ..w..+I.kE...~ .
	defb 0ddh,036h,006h,001h,0ddh,036h,00ah,0ffh,0cdh,034h,071h,0ddh,036h,001h,0d0h,0ddh	; 8237  .6...6...4q.6...
	defb 036h,003h,03ch,0ddh,036h,004h,08fh,0ddh,0cbh,000h,0feh,0c9h,0ddh,0cbh,005h,07eh	; 8247  6.<.6..........~
	defb 020h,013h,0ddh,07eh,001h,0feh,0b0h,030h,00ch,0ddh,0cbh,005h,0feh,0ddh,036h,00ah	; 8257   ..~...0......6.
	defb 0fch,0ddh,036h,003h,040h,0ddh,07eh,004h,0eeh,00ah,0ddh,077h,004h,0cdh,02bh,049h	; 8267  ..6.@.~....w..+I
	defb 0c3h,06bh,045h,0ddh,0cbh,000h,07eh,020h,01bh,0cdh,034h,071h,0ddh,036h,017h,005h	; 8277  .kE...~ ..4q.6..
	defb 0cdh,0d5h,04bh,0ddh,036h,006h,007h,0ddh,036h,003h,008h,0ddh,036h,004h,08fh,0ddh	; 8287  ..K.6...6...6...
	defb 0cbh,000h,0feh,0c9h,0ddh,07eh,004h,0eeh,003h,0ddh,077h,004h,0cdh,02bh,049h,0c3h	; 8297  .....~....w..+I.
	defb 06bh,045h,0ddh,0cbh,000h,07eh,020h,01bh,0cdh,034h,071h,0ddh,036h,017h,002h,0cdh	; 82a7  kE...~ ..4q.6...
	defb 0d5h,04bh,0ddh,036h,006h,007h,0ddh,036h,003h,00ch,0ddh,036h,004h,08fh,0ddh,0cbh	; 82b7  .K.6...6...6....
	defb 000h,0feh,0c9h,0ddh,07eh,004h,0eeh,008h,0ddh,077h,004h,0cdh,02bh,049h,0c3h,057h	; 82c7  ....~....w..+I.W
	defb 045h,0ddh,0cbh,000h,07eh,020h,020h,0ddh,036h,003h,044h,0ddh,036h,004h,08fh,0cdh	; 82d7  E...~  .6.D.6...
	defb 034h,071h,0ddh,036h,013h,0ffh,0ddh,036h,015h,020h,0ddh,036h,017h,002h,0ddh,036h	; 82e7  4q.6...6. .6...6
	defb 006h,009h,0ddh,0cbh,000h,0feh,0c9h,0ddh,07eh	; 82f7  ........~

; ----------------------------------------------------------------------
; DATOS nivel_01: El nivel 1: los lingotes dibujan HELLO, y en las escaleras
;   escondidas se lee GOOD
;   0x8300..0x8400  (256 bytes)

; ----------------------------------------------------------------------
; ===== LOS 61 NIVELES ===== 256 bytes cada uno: 16 filas de 32 casillas, dos por byte, primero la mitad baja. Las dos columnas de cada lado van siempre vacias
; ----------------------------------------------------------------------
DATA_nivel_01:
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 8300  ................
	defb 000h,045h,044h,044h,044h,044h,044h,044h,044h,044h,044h,044h,044h,044h,054h,000h	; 8310  .EDDDDDDDDDDDDT.
	defb 000h,005h,007h,070h,070h,077h,007h,007h,000h,070h,000h,000h,070h,007h,050h,000h	; 8320  ...ppw...p..p.P.
	defb 000h,005h,007h,070h,070h,000h,000h,007h,000h,070h,000h,000h,007h,070h,050h,000h	; 8330  ...pp....p...pP.
	defb 000h,005h,077h,077h,070h,077h,000h,007h,000h,070h,000h,000h,007h,070h,050h,000h	; 8340  ..wwpw...p...pP.
	defb 000h,005h,007h,070h,070h,000h,000h,007h,000h,070h,000h,000h,007h,070h,050h,000h	; 8350  ...pp....p...pP.
	defb 000h,005h,007h,070h,070h,077h,007h,077h,077h,070h,077h,007h,070h,007h,050h,000h	; 8360  ...ppw.wwpw.p.P.
	defb 000h,005h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,008h,058h,000h	; 8370  ..............X.
	defb 000h,045h,054h,055h,044h,054h,055h,044h,054h,055h,044h,055h,055h,044h,054h,000h	; 8380  .ETUDTUDTUDUUDT.
	defb 000h,095h,006h,000h,006h,006h,000h,006h,006h,000h,006h,006h,000h,006h,050h,000h	; 8390  ..............P.
	defb 000h,025h,025h,000h,000h,006h,000h,006h,006h,000h,006h,006h,000h,025h,052h,000h	; 83a0  .%%..........%R.
	defb 000h,025h,006h,052h,005h,006h,000h,006h,006h,000h,006h,026h,022h,006h,052h,000h	; 83b0  .%.R.......&".R.
	defb 000h,025h,006h,000h,026h,025h,000h,006h,006h,000h,025h,005h,000h,006h,052h,000h	; 83c0  .%..&%....%...R.
	defb 000h,025h,060h,066h,006h,060h,055h,072h,057h,055h,000h,066h,066h,000h,052h,000h	; 83d0  .%`f.`UrWU.ff.R.
	defb 000h,025h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,052h,000h	; 83e0  .%............R.
	defb 000h,022h,022h,022h,022h,022h,022h,022h,022h,022h,022h,022h,022h,022h,022h,000h	; 83f0  ."""""""""""""".

; ----------------------------------------------------------------------
; DATOS nivel_02: Nivel 2
;   0x8400..0x8500  (256 bytes)
DATA_nivel_02:
	defb 000h,087h,000h,000h,033h,000h,000h,076h,006h,000h,000h,000h,000h,090h,070h,000h	; 8400  ....3..v......p.
	defb 000h,045h,044h,044h,043h,043h,044h,054h,044h,044h,033h,044h,044h,044h,054h,000h	; 8410  .EDDCCDTDD3DDDT.
	defb 000h,045h,044h,074h,043h,034h,044h,054h,044h,044h,043h,043h,044h,044h,054h,000h	; 8420  .EDtC4DTDDCCDDT.
	defb 000h,045h,044h,033h,043h,044h,044h,054h,044h,074h,043h,034h,044h,044h,054h,000h	; 8430  .ED3CDDTDtC4DDT.
	defb 000h,045h,044h,033h,043h,044h,044h,054h,044h,033h,043h,044h,044h,044h,054h,000h	; 8440  .ED3CDDTD3CDDDT.
	defb 000h,045h,044h,044h,044h,044h,044h,054h,044h,033h,043h,044h,044h,044h,054h,000h	; 8450  .EDDDDDTD3CDDDT.
	defb 000h,085h,000h,070h,077h,000h,000h,080h,000h,000h,000h,000h,000h,000h,058h,000h	; 8460  ...pw.........X.
	defb 000h,005h,000h,000h,000h,000h,000h,070h,000h,000h,000h,000h,070h,007h,050h,000h	; 8470  .......p....p.P.
	defb 000h,045h,044h,044h,044h,044h,044h,054h,044h,044h,044h,044h,034h,043h,054h,000h	; 8480  .EDDDDDTDDDD4CT.
	defb 000h,045h,044h,044h,044h,034h,043h,054h,044h,044h,044h,044h,034h,034h,054h,000h	; 8490  .EDDD4CTDDDD44T.
	defb 000h,045h,044h,044h,044h,034h,034h,054h,044h,044h,044h,044h,037h,044h,053h,000h	; 84a0  .EDDD44TDDDD7DS.
	defb 000h,045h,044h,044h,044h,037h,044h,053h,044h,044h,044h,034h,033h,044h,054h,000h	; 84b0  .EDDD7DSDDD43DT.
	defb 000h,045h,044h,044h,034h,033h,044h,054h,044h,044h,044h,034h,033h,044h,054h,000h	; 84c0  .EDD43DTDDD43DT.
	defb 000h,005h,000h,000h,030h,033h,000h,000h,000h,000h,077h,007h,000h,000h,050h,000h	; 84d0  ....03....w...P.
	defb 000h,005h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,050h,000h	; 84e0  ..............P.
	defb 000h,075h,077h,077h,077h,077h,077h,077h,077h,077h,077h,077h,077h,077h,057h,000h	; 84f0  .uwwwwwwwwwwwwW.

; ----------------------------------------------------------------------
; DATOS nivel_03: Nivel 3
;   0x8500..0x8600  (256 bytes)
DATA_nivel_03:
	defb 000h,055h,055h,075h,055h,058h,055h,055h,055h,095h,055h,005h,000h,000h,060h,000h	; 8500  .UUuUXUUU.U...`.
	defb 000h,055h,055h,055h,055h,055h,055h,055h,055h,055h,055h,035h,000h,000h,060h,000h	; 8510  .UUUUUUUUUU5..`.
	defb 000h,055h,055h,055h,055h,055h,055h,055h,055h,055h,055h,035h,000h,000h,060h,000h	; 8520  .UUUUUUUUUU5..`.
	defb 000h,057h,055h,055h,058h,055h,075h,055h,055h,055h,055h,035h,022h,022h,022h,000h	; 8530  .WUUXUuUUUU5""".
	defb 000h,055h,055h,033h,033h,033h,033h,033h,033h,033h,033h,033h,033h,033h,033h,000h	; 8540  .UU333333333333.
	defb 000h,055h,055h,055h,055h,055h,055h,055h,055h,055h,055h,055h,055h,055h,055h,000h	; 8550  .UUUUUUUUUUUUUU.
	defb 000h,055h,055h,075h,055h,055h,055h,055h,058h,075h,055h,055h,055h,055h,055h,000h	; 8560  .UUuUUUUXuUUUUU.
	defb 000h,033h,033h,033h,033h,033h,033h,033h,033h,033h,033h,033h,033h,055h,055h,000h	; 8570  .333333333333UU.
	defb 000h,055h,055h,055h,055h,057h,055h,055h,055h,055h,075h,055h,035h,055h,075h,000h	; 8580  .UUUUWUUUUuU5Uu.
	defb 000h,055h,055h,055h,055h,055h,055h,055h,055h,055h,055h,055h,035h,055h,055h,000h	; 8590  .UUUUUUUUUUU5UU.
	defb 000h,055h,055h,055h,055h,055h,055h,055h,055h,055h,055h,055h,035h,055h,055h,000h	; 85a0  .UUUUUUUUUUU5UU.
	defb 000h,055h,055h,057h,055h,055h,055h,055h,057h,055h,055h,055h,037h,057h,055h,000h	; 85b0  .UUWUUUUWUUU7WU.
	defb 000h,055h,055h,033h,033h,033h,033h,033h,033h,033h,055h,055h,035h,055h,055h,000h	; 85c0  .UU3333333UU5UU.
	defb 000h,055h,055h,055h,055h,055h,055h,055h,055h,035h,055h,055h,055h,055h,055h,000h	; 85d0  .UUUUUUUU5UUUUU.
	defb 000h,055h,055h,055h,055h,055h,085h,075h,075h,035h,055h,055h,055h,055h,055h,000h	; 85e0  .UUUUU.uu5UUUUU.
	defb 000h,033h,033h,033h,033h,033h,033h,033h,023h,033h,075h,055h,055h,055h,075h,000h	; 85f0  .3333333#3uUUUu.

; ----------------------------------------------------------------------
; DATOS nivel_04: Nivel 4
;   0x8600..0x8700  (256 bytes)
DATA_nivel_04:
	defb 000h,000h,000h,000h,000h,000h,000h,050h,000h,000h,000h,000h,000h,000h,000h,000h	; 8600  .......P........
	defb 000h,044h,044h,044h,044h,044h,044h,064h,044h,044h,044h,044h,044h,044h,044h,000h	; 8610  .DDDDDDdDDDDDDD.
	defb 000h,000h,000h,000h,000h,000h,000h,067h,007h,000h,000h,000h,000h,000h,050h,000h	; 8620  .......g......P.
	defb 000h,000h,000h,000h,007h,000h,050h,052h,002h,000h,080h,007h,000h,000h,050h,000h	; 8630  ......PR......P.
	defb 000h,035h,033h,033h,033h,033h,033h,053h,033h,033h,033h,033h,033h,033h,033h,000h	; 8640  .533333S3333333.
	defb 000h,005h,000h,000h,000h,000h,000h,060h,000h,000h,000h,000h,000h,000h,000h,000h	; 8650  .......`........
	defb 000h,005h,000h,000h,000h,000h,000h,067h,007h,000h,000h,000h,000h,000h,000h,000h	; 8660  .......g........
	defb 000h,005h,008h,000h,007h,000h,020h,052h,022h,005h,000h,007h,000h,080h,000h,000h	; 8670  ...... R".......
	defb 000h,033h,033h,033h,033h,033h,033h,053h,033h,033h,033h,033h,033h,033h,053h,000h	; 8680  .333333S333333S.
	defb 000h,000h,000h,000h,000h,000h,000h,060h,000h,000h,000h,000h,000h,000h,050h,000h	; 8690  .......`......P.
	defb 000h,000h,000h,000h,000h,000h,000h,067h,007h,000h,000h,000h,000h,000h,050h,000h	; 86a0  .......g......P.
	defb 000h,000h,000h,000h,007h,050h,022h,052h,022h,002h,000h,007h,000h,080h,050h,000h	; 86b0  .....P"R".....P.
	defb 000h,035h,033h,033h,033h,033h,033h,053h,033h,033h,033h,033h,033h,033h,033h,000h	; 86c0  .533333S3333333.
	defb 000h,005h,000h,000h,000h,000h,000h,060h,000h,000h,000h,000h,000h,000h,000h,000h	; 86d0  .......`........
	defb 000h,005h,000h,000h,000h,000h,000h,067h,007h,000h,000h,000h,000h,000h,000h,000h	; 86e0  .......g........
	defb 000h,005h,000h,000h,097h,020h,022h,052h,022h,022h,005h,007h,000h,080h,000h,000h	; 86f0  ..... "R""......

; ----------------------------------------------------------------------
; DATOS nivel_05: Nivel 5
;   0x8700..0x8800  (256 bytes)
DATA_nivel_05:
	defb 000h,022h,022h,022h,022h,022h,022h,022h,022h,022h,022h,022h,022h,022h,002h,000h	; 8700  ."""""""""""""..
	defb 000h,022h,022h,022h,022h,022h,022h,022h,022h,022h,022h,022h,022h,022h,062h,000h	; 8710  ."""""""""""""b.
	defb 000h,009h,000h,000h,000h,000h,000h,000h,007h,002h,000h,000h,000h,000h,060h,000h	; 8720  ..............`.
	defb 000h,035h,032h,032h,032h,032h,032h,002h,002h,022h,022h,022h,022h,022h,052h,000h	; 8730  .522222.."""""R.
	defb 000h,035h,032h,032h,032h,032h,032h,032h,002h,002h,022h,022h,022h,002h,052h,000h	; 8740  .5222222..""".R.
	defb 000h,005h,000h,000h,000h,000h,000h,070h,000h,002h,022h,022h,022h,002h,052h,000h	; 8750  .......p..""".R.
	defb 000h,025h,023h,023h,023h,023h,023h,020h,000h,002h,042h,022h,042h,002h,052h,000h	; 8760  .%##### ..B"B.R.
	defb 000h,025h,023h,023h,023h,023h,023h,023h,000h,002h,042h,022h,042h,002h,052h,000h	; 8770  .%######..B"B.R.
	defb 000h,005h,000h,000h,000h,000h,000h,007h,000h,002h,042h,002h,042h,002h,052h,000h	; 8780  ..........B.B.R.
	defb 000h,035h,032h,032h,032h,032h,002h,002h,000h,002h,042h,002h,042h,002h,052h,000h	; 8790  .52222....B.B.R.
	defb 000h,035h,032h,032h,032h,032h,032h,002h,000h,002h,042h,002h,042h,002h,052h,000h	; 87a0  .522222...B.B.R.
	defb 000h,005h,000h,000h,000h,000h,070h,000h,000h,002h,042h,002h,042h,002h,052h,000h	; 87b0  ......p...B.B.R.
	defb 000h,025h,023h,023h,023h,023h,020h,000h,000h,072h,072h,072h,072h,072h,052h,000h	; 87c0  .%#### ..rrrrrR.
	defb 000h,025h,023h,023h,023h,023h,023h,000h,000h,012h,022h,022h,022h,022h,052h,000h	; 87d0  .%#####...""""R.
	defb 000h,005h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,080h,088h,058h,000h	; 87e0  ..............X.
	defb 000h,025h,022h,022h,022h,022h,022h,000h,000h,022h,022h,022h,022h,022h,022h,000h	; 87f0  .%""""".."""""".

; ----------------------------------------------------------------------
; DATOS nivel_06: Nivel 6
;   0x8800..0x8900  (256 bytes)
DATA_nivel_06:
	defb 000h,055h,055h,055h,055h,055h,055h,055h,055h,055h,055h,055h,055h,055h,055h,000h	; 8800  .UUUUUUUUUUUUUU.
	defb 000h,005h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,050h,000h	; 8810  ..............P.
	defb 000h,005h,000h,000h,000h,000h,000h,070h,007h,000h,000h,000h,000h,000h,050h,000h	; 8820  .......p......P.
	defb 000h,005h,000h,000h,000h,000h,000h,017h,071h,000h,000h,000h,000h,000h,050h,000h	; 8830  ........q.....P.
	defb 000h,005h,000h,000h,000h,000h,000h,012h,021h,000h,000h,000h,000h,000h,050h,000h	; 8840  ........!.....P.
	defb 000h,005h,000h,000h,000h,070h,070h,012h,021h,007h,007h,000h,000h,000h,050h,000h	; 8850  .....pp.!.....P.
	defb 000h,005h,000h,000h,000h,020h,027h,070h,020h,072h,002h,000h,000h,000h,050h,000h	; 8860  ..... 'p r....P.
	defb 000h,005h,000h,000h,007h,027h,022h,020h,007h,022h,072h,070h,000h,000h,050h,000h	; 8870  .....'" ."rp..P.
	defb 000h,005h,000h,000h,072h,022h,002h,027h,072h,020h,022h,027h,000h,000h,050h,000h	; 8880  ....r".'r "'..P.
	defb 000h,005h,000h,000h,022h,022h,000h,022h,022h,000h,022h,022h,000h,000h,050h,000h	; 8890  ....""."".""..P.
	defb 000h,005h,070h,070h,022h,070h,070h,002h,022h,007h,007h,022h,007h,007h,050h,000h	; 88a0  ..pp"pp.".."..P.
	defb 000h,005h,020h,027h,002h,020h,027h,002h,020h,072h,002h,020h,072h,002h,050h,000h	; 88b0  .. '. '. r. r.P.
	defb 000h,005h,020h,001h,007h,027h,022h,000h,000h,022h,072h,070h,010h,002h,050h,000h	; 88c0  .. ..'".."rp..P.
	defb 000h,005h,020h,002h,072h,022h,002h,000h,000h,020h,022h,027h,020h,002h,050h,000h	; 88d0  .. .r"... "' .P.
	defb 000h,005h,020h,002h,022h,002h,070h,077h,077h,007h,020h,022h,020h,002h,050h,000h	; 88e0  .. .".pww. " .P.
	defb 000h,005h,000h,009h,000h,000h,025h,022h,022h,052h,000h,000h,088h,088h,050h,000h	; 88f0  ......%""R....P.

; ----------------------------------------------------------------------
; DATOS nivel_07: Nivel 7
;   0x8900..0x8a00  (256 bytes)
DATA_nivel_07:
	defb 000h,075h,025h,052h,057h,033h,075h,025h,052h,057h,033h,075h,025h,052h,057h,000h	; 8900  .u%RW3u%RW3u%RW.
	defb 000h,035h,053h,050h,022h,005h,035h,053h,050h,022h,085h,035h,053h,050h,052h,000h	; 8910  .5SP".5SP".5SPR.
	defb 000h,055h,058h,033h,005h,025h,052h,058h,033h,005h,025h,052h,050h,033h,055h,000h	; 8920  .UX3.%RX3.%RP3U.
	defb 000h,055h,022h,005h,035h,053h,050h,022h,005h,035h,053h,050h,022h,005h,055h,000h	; 8930  .U".5SP".5SP".U.
	defb 000h,035h,005h,025h,052h,050h,033h,005h,025h,052h,050h,033h,005h,025h,052h,000h	; 8940  .5.%RP3.%RP3.%R.
	defb 000h,005h,035h,053h,050h,022h,005h,035h,053h,050h,022h,005h,035h,053h,050h,000h	; 8950  ..5SP".5SP".5SP.
	defb 000h,025h,052h,050h,033h,005h,025h,052h,050h,033h,005h,025h,052h,058h,053h,000h	; 8960  .%RP3.%RP3.%RXS.
	defb 000h,055h,050h,022h,005h,035h,053h,050h,022h,005h,035h,053h,050h,022h,055h,000h	; 8970  .UP".5SP".5SP"U.
	defb 000h,055h,033h,005h,025h,052h,050h,033h,005h,025h,052h,050h,033h,005h,055h,000h	; 8980  .U3.%RP3.%RP3.U.
	defb 000h,025h,005h,035h,053h,050h,022h,005h,035h,053h,050h,022h,005h,035h,053h,000h	; 8990  .%.5SP".5SP".5S.
	defb 000h,005h,025h,052h,050h,033h,005h,025h,052h,050h,033h,005h,025h,052h,050h,000h	; 89a0  ..%RP3.%RP3.%RP.
	defb 000h,035h,053h,050h,022h,005h,035h,053h,050h,022h,005h,035h,053h,050h,052h,000h	; 89b0  .5SP".5SP".5SPR.
	defb 000h,055h,050h,033h,005h,025h,052h,058h,033h,005h,025h,052h,050h,033h,055h,000h	; 89c0  .UP3.%RX3.%RP3U.
	defb 000h,055h,022h,005h,035h,053h,050h,022h,005h,035h,053h,050h,022h,005h,055h,000h	; 89d0  .U".5SP".5SP".U.
	defb 000h,035h,005h,025h,052h,050h,033h,005h,025h,052h,050h,033h,005h,025h,052h,000h	; 89e0  .5.%RP3.%RP3.%R.
	defb 000h,095h,035h,053h,057h,022h,075h,035h,053h,057h,022h,005h,035h,053h,057h,000h	; 89f0  ..5SW"u5SW".5SW.

; ----------------------------------------------------------------------
; DATOS nivel_08: Nivel 8
;   0x8a00..0x8b00  (256 bytes)
DATA_nivel_08:
	defb 000h,022h,022h,022h,022h,022h,022h,006h,002h,026h,022h,022h,022h,022h,062h,000h	; 8a00  .""""""..&""""b.
	defb 000h,022h,008h,055h,005h,055h,080h,006h,000h,086h,055h,000h,055h,080h,062h,000h	; 8a10  .".U.U....U.U.b.
	defb 000h,070h,022h,000h,027h,070h,052h,005h,000h,025h,007h,022h,007h,022h,067h,000h	; 8a20  .p".'pR..%."."g.
	defb 000h,027h,002h,070h,002h,027h,055h,000h,000h,025h,072h,020h,072h,020h,062h,000h	; 8a30  .'.p.'U..%r r b.
	defb 000h,022h,000h,027h,070h,052h,005h,000h,009h,005h,022h,007h,022h,007h,022h,000h	; 8a40  .".'pR....".".".
	defb 000h,000h,070h,002h,027h,055h,070h,022h,022h,075h,020h,072h,020h,072h,020h,000h	; 8a50  ..p.'Up""u r r .
	defb 000h,070h,020h,070h,052h,005h,027h,002h,020h,052h,007h,022h,007h,022h,007h,000h	; 8a60  .p pR.'. R."."..
	defb 000h,025h,002h,027h,055h,070h,022h,070h,007h,022h,075h,020h,072h,020h,002h,000h	; 8a70  .%.'Up"p."u r ..
	defb 000h,025h,070h,052h,005h,027h,072h,025h,052h,027h,052h,007h,022h,007h,022h,000h	; 8a80  .%pR.'r%R'R.".".
	defb 000h,005h,027h,055h,070h,022h,057h,002h,020h,075h,022h,075h,020h,072h,000h,000h	; 8a90  ..'Up"W. u"u r..
	defb 000h,075h,052h,005h,027h,072h,025h,070h,007h,052h,027h,052h,007h,022h,087h,000h	; 8aa0  .uR.'r%p.R'R."..
	defb 000h,025h,055h,070h,022h,057h,002h,027h,072h,020h,075h,022h,075h,020h,052h,000h	; 8ab0  .%Up"W.'r u"u R.
	defb 000h,055h,005h,027h,072h,025h,070h,022h,022h,007h,052h,027h,052h,007h,052h,000h	; 8ac0  .U.'r%p"".R'R.R.
	defb 000h,055h,070h,022h,057h,002h,027h,072h,027h,072h,020h,075h,022h,075h,050h,000h	; 8ad0  .Up"W.'r'r u"uP.
	defb 000h,075h,020h,002h,025h,070h,000h,020h,002h,000h,007h,052h,027h,052h,057h,000h	; 8ae0  .u .%p. ...R'RW.
	defb 000h,022h,005h,027h,005h,022h,022h,022h,022h,022h,022h,050h,002h,057h,022h,000h	; 8af0  .".'.""""""P.W".

; ----------------------------------------------------------------------
; DATOS nivel_09: Nivel 9
;   0x8b00..0x8c00  (256 bytes)
DATA_nivel_09:
	defb 000h,045h,044h,000h,022h,022h,000h,070h,055h,000h,022h,022h,022h,022h,000h,000h	; 8b00  .ED."".pU.""""..
	defb 000h,005h,070h,022h,027h,022h,000h,057h,000h,027h,002h,000h,000h,000h,002h,000h	; 8b10  ..p"'".W.'......
	defb 000h,005h,027h,022h,072h,022h,070h,005h,070h,022h,057h,022h,022h,022h,002h,000h	; 8b20  ..'"r"p.p"W"""..
	defb 000h,075h,022h,022h,022h,027h,050h,007h,024h,072h,005h,000h,000h,022h,000h,000h	; 8b30  .u"""'P.$r..."..
	defb 000h,025h,022h,022h,022h,022h,070h,005h,024h,050h,000h,000h,000h,020h,002h,000h	; 8b40  .%""""p.$P... ..
	defb 000h,005h,044h,077h,072h,027h,050h,007h,024h,005h,000h,000h,000h,070h,002h,000h	; 8b50  ..Dwr'P.$....p..
	defb 000h,005h,000h,022h,027h,072h,070h,005h,024h,025h,000h,000h,000h,050h,002h,000h	; 8b60  ..."'rp.$%...P..
	defb 000h,059h,000h,027h,072h,022h,050h,007h,024h,025h,057h,072h,025h,057h,002h,000h	; 8b70  .Y.'r"P.$%Wr%W..
	defb 000h,020h,005h,022h,027h,072h,070h,005h,024h,035h,033h,033h,033h,033h,002h,000h	; 8b80  . ."'rp.$53333..
	defb 000h,028h,005h,027h,072h,022h,050h,007h,024h,005h,000h,000h,000h,000h,002h,000h	; 8b90  .(.'r"P.$.......
	defb 000h,020h,005h,022h,027h,072h,070h,005h,024h,022h,022h,052h,022h,022h,002h,000h	; 8ba0  . ."'rp.$""R""..
	defb 000h,020h,005h,027h,072h,022h,020h,005h,024h,072h,000h,052h,002h,070h,002h,000h	; 8bb0  . .'r" .$r.R.p..
	defb 000h,070h,005h,022h,027h,072h,002h,005h,004h,020h,080h,052h,002h,020h,002h,000h	; 8bc0  .p."'r... .R. ..
	defb 000h,020h,005h,020h,022h,022h,000h,005h,020h,002h,022h,052h,022h,022h,000h,000h	; 8bd0  . . "".. ."R""..
	defb 000h,000h,045h,044h,020h,022h,022h,000h,000h,052h,055h,055h,022h,002h,000h,000h	; 8be0  ..ED ""..RUU"...
	defb 000h,000h,006h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 8bf0  ................

; ----------------------------------------------------------------------
; DATOS nivel_10: Nivel 10
;   0x8c00..0x8d00  (256 bytes)
DATA_nivel_10:
	defb 000h,006h,040h,044h,044h,044h,044h,044h,044h,044h,044h,044h,044h,044h,054h,000h	; 8c00  ..@DDDDDDDDDDDT.
	defb 000h,020h,006h,010h,080h,020h,000h,020h,080h,020h,000h,020h,000h,020h,050h,000h	; 8c10  . ... . . . . P.
	defb 000h,000h,017h,006h,027h,007h,017h,007h,027h,007h,017h,007h,027h,007h,050h,000h	; 8c20  ....'...'...'.P.
	defb 000h,000h,012h,062h,022h,002h,012h,002h,022h,001h,011h,002h,022h,002h,050h,000h	; 8c30  ...b"..."...".P.
	defb 000h,000h,020h,060h,020h,000h,020h,000h,020h,000h,020h,000h,020h,000h,050h,000h	; 8c40  .. ` . . . . .P.
	defb 000h,027h,007h,017h,006h,016h,006h,027h,007h,017h,007h,017h,007h,027h,057h,000h	; 8c50  .'.....'.....'W.
	defb 000h,021h,002h,022h,062h,022h,061h,021h,002h,012h,001h,022h,002h,022h,052h,000h	; 8c60  .!."b"a!..."."R.
	defb 000h,020h,000h,020h,080h,020h,060h,020h,080h,010h,000h,020h,000h,020h,050h,000h	; 8c70  . . . ` ... . P.
	defb 000h,000h,017h,007h,027h,007h,017h,006h,017h,007h,027h,007h,027h,007h,050h,000h	; 8c80  ....'.....'.'.P.
	defb 000h,001h,022h,002h,022h,002h,022h,062h,022h,002h,021h,002h,021h,001h,050h,000h	; 8c90  .."."."b".!.!.P.
	defb 000h,000h,020h,000h,020h,000h,020h,060h,020h,000h,020h,000h,020h,000h,050h,000h	; 8ca0  .. . . ` . . .P.
	defb 000h,027h,007h,027h,007h,017h,007h,027h,006h,027h,007h,027h,007h,027h,057h,000h	; 8cb0  .'.'...'.'.'.'W.
	defb 000h,021h,002h,022h,002h,022h,002h,022h,062h,022h,001h,022h,002h,022h,051h,000h	; 8cc0  .!."."."b"."."Q.
	defb 000h,020h,070h,020h,070h,020h,070h,020h,060h,020h,070h,020h,070h,020h,050h,000h	; 8cd0  . p p p ` p p P.
	defb 000h,009h,025h,005h,015h,005h,025h,005h,026h,000h,025h,005h,025h,005h,058h,000h	; 8ce0  ..%...%.&.%.%.X.
	defb 000h,022h,005h,005h,005h,005h,005h,005h,005h,005h,005h,005h,005h,025h,052h,000h	; 8cf0  ."...........%R.

; ----------------------------------------------------------------------
; DATOS nivel_11: Nivel 11
;   0x8d00..0x8e00  (256 bytes)
DATA_nivel_11:
	defb 000h,003h,033h,033h,033h,033h,033h,033h,033h,033h,033h,033h,033h,033h,063h,000h	; 8d00  ..333333333333c.
	defb 000h,063h,059h,050h,057h,050h,057h,050h,057h,050h,057h,050h,057h,050h,063h,000h	; 8d10  .cYPWPWPWPWPWPc.
	defb 000h,033h,053h,033h,033h,033h,053h,033h,033h,033h,053h,033h,033h,053h,063h,000h	; 8d20  .3S333S333S33Sc.
	defb 000h,053h,053h,057h,050h,057h,053h,057h,050h,057h,053h,057h,053h,053h,063h,000h	; 8d30  .SSWPWSWPWSWSSc.
	defb 000h,053h,033h,033h,033h,053h,053h,033h,033h,033h,033h,053h,053h,053h,063h,000h	; 8d40  .S333SS3333SSSc.
	defb 000h,053h,057h,050h,057h,053h,053h,053h,057h,050h,057h,053h,053h,053h,063h,000h	; 8d50  .SWPWSSSWPWSSSc.
	defb 000h,033h,053h,033h,033h,053h,053h,053h,033h,033h,053h,053h,053h,053h,063h,000h	; 8d60  .3S33SSS33SSSSc.
	defb 000h,053h,053h,053h,050h,057h,053h,053h,053h,057h,053h,053h,050h,057h,063h,000h	; 8d70  .SSSPWSSSWSSPWc.
	defb 000h,053h,053h,053h,033h,033h,053h,053h,053h,053h,053h,033h,033h,053h,063h,000h	; 8d80  .SSS33SSSSS33Sc.
	defb 000h,053h,057h,050h,057h,053h,057h,053h,057h,053h,053h,050h,057h,053h,063h,000h	; 8d90  .SWPWSWSWSSPWSc.
	defb 000h,053h,033h,033h,053h,053h,053h,033h,053h,053h,033h,033h,053h,053h,063h,000h	; 8da0  .S33SSS3SS33SSc.
	defb 000h,053h,053h,057h,050h,053h,053h,057h,053h,053h,050h,057h,053h,053h,063h,000h	; 8db0  .SSWPSSWSSPWSSc.
	defb 000h,053h,053h,033h,033h,033h,033h,033h,053h,053h,033h,053h,053h,033h,063h,000h	; 8dc0  .SS33333SS3SS3c.
	defb 000h,053h,053h,050h,057h,050h,057h,050h,057h,053h,053h,053h,053h,058h,063h,000h	; 8dd0  .SSPWPWPWSSSSXc.
	defb 000h,053h,033h,033h,033h,033h,033h,033h,033h,053h,053h,053h,033h,053h,063h,000h	; 8de0  .S3333333SSS3Sc.
	defb 000h,053h,058h,050h,050h,053h,050h,057h,050h,057h,053h,057h,050h,053h,000h,000h	; 8df0  .SXPPSPWPWSWPS..

; ----------------------------------------------------------------------
; DATOS nivel_12: Nivel 12
;   0x8e00..0x8f00  (256 bytes)
DATA_nivel_12:
	defb 000h,000h,090h,000h,080h,000h,080h,000h,080h,000h,080h,000h,080h,000h,060h,000h	; 8e00  ..............`.
	defb 000h,022h,052h,012h,052h,022h,052h,012h,052h,022h,052h,012h,052h,022h,052h,000h	; 8e10  ."R.R"R.R"R.R"R.
	defb 000h,022h,052h,012h,052h,022h,052h,012h,052h,022h,052h,012h,052h,022h,052h,000h	; 8e20  ."R.R"R.R"R.R"R.
	defb 000h,022h,052h,012h,052h,022h,052h,012h,052h,022h,052h,012h,052h,022h,052h,000h	; 8e30  ."R.R"R.R"R.R"R.
	defb 000h,055h,055h,055h,055h,055h,055h,055h,055h,055h,055h,055h,055h,055h,055h,000h	; 8e40  .UUUUUUUUUUUUUU.
	defb 000h,022h,052h,012h,002h,012h,052h,022h,002h,012h,052h,012h,002h,022h,052h,000h	; 8e50  ."R...R"..R.."R.
	defb 000h,022h,052h,012h,002h,012h,052h,022h,002h,012h,052h,012h,002h,022h,052h,000h	; 8e60  ."R...R"..R.."R.
	defb 000h,022h,052h,012h,072h,012h,052h,022h,072h,012h,052h,012h,072h,022h,052h,000h	; 8e70  ."R.r.R"r.R.r"R.
	defb 000h,055h,055h,055h,055h,055h,055h,055h,055h,055h,055h,055h,055h,055h,055h,000h	; 8e80  .UUUUUUUUUUUUUU.
	defb 000h,012h,002h,022h,052h,012h,002h,022h,052h,012h,002h,022h,052h,012h,052h,000h	; 8e90  ..."R.."R.."R.R.
	defb 000h,012h,002h,022h,052h,012h,002h,022h,052h,012h,002h,022h,052h,012h,052h,000h	; 8ea0  ..."R.."R.."R.R.
	defb 000h,012h,072h,022h,052h,012h,072h,022h,052h,012h,072h,022h,052h,012h,052h,000h	; 8eb0  ..r"R.r"R.r"R.R.
	defb 000h,075h,055h,075h,055h,075h,055h,075h,055h,075h,055h,075h,055h,075h,055h,000h	; 8ec0  .uUuUuUuUuUuUuU.
	defb 000h,022h,052h,022h,052h,022h,052h,022h,052h,022h,052h,022h,052h,022h,052h,000h	; 8ed0  ."R"R"R"R"R"R"R.
	defb 000h,022h,052h,022h,052h,022h,052h,022h,052h,022h,052h,022h,052h,022h,052h,000h	; 8ee0  ."R"R"R"R"R"R"R.
	defb 000h,022h,052h,022h,052h,022h,052h,022h,052h,022h,052h,022h,052h,022h,052h,000h	; 8ef0  ."R"R"R"R"R"R"R.

; ----------------------------------------------------------------------
; DATOS nivel_13: Nivel 13
;   0x8f00..0x9000  (256 bytes)
DATA_nivel_13:
	defb 000h,055h,055h,000h,055h,055h,055h,055h,055h,055h,055h,055h,055h,055h,055h,000h	; 8f00  .UU.UUUUUUUUUUU.
	defb 000h,005h,070h,022h,000h,033h,070h,030h,075h,008h,033h,007h,030h,005h,057h,000h	; 8f10  ..p".3p0u.3.0.W.
	defb 000h,005h,027h,002h,000h,000h,033h,078h,030h,075h,000h,033h,007h,030h,055h,000h	; 8f20  ..'...3x0u.3.0U.
	defb 000h,075h,022h,000h,000h,000h,007h,033h,070h,030h,075h,000h,033h,007h,050h,000h	; 8f30  .u"....3p0u.3.P.
	defb 000h,025h,002h,000h,000h,050h,022h,000h,033h,070h,030h,075h,000h,033h,057h,000h	; 8f40  .%...P".3p0u.3W.
	defb 000h,035h,070h,000h,000h,015h,002h,000h,000h,033h,070h,030h,075h,000h,053h,000h	; 8f50  .5p......3p0u.S.
	defb 000h,005h,033h,070h,050h,012h,000h,000h,000h,000h,033h,070h,030h,075h,050h,000h	; 8f60  ..3pP.....3p0uP.
	defb 000h,075h,000h,023h,020h,002h,000h,000h,000h,000h,070h,033h,070h,030h,053h,000h	; 8f70  .u.# .....p3p0S.
	defb 000h,035h,075h,000h,033h,070h,000h,000h,000h,050h,022h,000h,033h,070h,050h,000h	; 8f80  .5u.3p...P".3pP.
	defb 000h,075h,030h,075h,000h,033h,070h,000h,000h,015h,002h,000h,000h,033h,059h,000h	; 8f90  .u0u.3p......3Y.
	defb 000h,035h,007h,030h,075h,008h,033h,070h,050h,012h,000h,000h,000h,070h,052h,000h	; 8fa0  .5.0u.3pP....pR.
	defb 000h,005h,033h,087h,030h,075h,000h,023h,020h,002h,000h,000h,070h,032h,053h,000h	; 8fb0  ..3.0u.# ...p2S.
	defb 000h,075h,000h,033h,070h,030h,075h,000h,033h,070h,000h,000h,027h,003h,050h,000h	; 8fc0  .u.3p0u.3p..'.P.
	defb 000h,035h,075h,000h,033h,007h,030h,075h,000h,033h,070h,070h,032h,000h,050h,000h	; 8fd0  .5u.3.0u.3pp2.P.
	defb 000h,085h,030h,005h,000h,033h,000h,030h,005h,000h,022h,020h,002h,000h,050h,000h	; 8fe0  ..0..3.0.." ..P.
	defb 000h,055h,055h,055h,055h,055h,055h,055h,055h,055h,055h,022h,022h,022h,052h,000h	; 8ff0  .UUUUUUUUUU"""R.

; ----------------------------------------------------------------------
; DATOS nivel_14: Nivel 14
;   0x9000..0x9100  (256 bytes)
DATA_nivel_14:
	defb 000h,022h,022h,022h,022h,022h,022h,022h,022h,022h,022h,022h,022h,022h,002h,000h	; 9000  ."""""""""""""..
	defb 000h,009h,004h,020h,005h,000h,022h,005h,000h,022h,005h,000h,022h,020h,052h,000h	; 9010  ... .."..".." R.
	defb 000h,022h,024h,022h,025h,022h,024h,025h,022h,024h,025h,022h,024h,020h,052h,000h	; 9020  ."$"%"$%"$%"$ R.
	defb 000h,022h,024h,021h,025h,022h,024h,025h,022h,024h,025h,027h,024h,020h,052h,000h	; 9030  ."$!%"$%"$%'$ R.
	defb 000h,022h,024h,021h,025h,042h,020h,025h,022h,024h,025h,041h,020h,020h,052h,000h	; 9040  ."$!%B %"$%A  R.
	defb 000h,022h,024h,021h,005h,004h,022h,005h,000h,024h,005h,000h,022h,022h,052h,000h	; 9050  ."$!.."..$..""R.
	defb 000h,022h,024h,021h,005h,022h,022h,025h,021h,024h,025h,022h,002h,002h,052h,000h	; 9060  ."$!.""%!$%"..R.
	defb 000h,022h,024h,021h,025h,020h,022h,025h,022h,024h,025h,022h,002h,002h,052h,000h	; 9070  ."$!% "%"$%"..R.
	defb 000h,022h,024h,021h,025h,072h,022h,025h,022h,024h,025h,022h,072h,000h,052h,000h	; 9080  ."$!%r"%"$%"r.R.
	defb 000h,022h,024h,007h,025h,011h,000h,025h,027h,004h,025h,070h,022h,002h,052h,000h	; 9090  ."$.%..%'.%p".R.
	defb 000h,022h,012h,022h,022h,022h,022h,012h,022h,021h,022h,021h,022h,022h,052h,000h	; 90a0  .".""""."!"!""R.
	defb 000h,060h,066h,040h,044h,044h,044h,044h,044h,044h,044h,044h,044h,008h,058h,000h	; 90b0  .`f@DDDDDDDDD.X.
	defb 000h,006h,000h,000h,066h,000h,006h,066h,060h,060h,006h,006h,060h,080h,050h,000h	; 90c0  ....f..f``..`.P.
	defb 000h,060h,006h,060h,000h,006h,066h,000h,060h,006h,000h,060h,006h,000h,050h,000h	; 90d0  .`.`..f.`..`..P.
	defb 000h,000h,060h,060h,000h,006h,006h,000h,060h,000h,000h,060h,000h,000h,050h,000h	; 90e0  ..``....`..`..P.
	defb 000h,066h,006h,000h,066h,000h,006h,000h,060h,000h,000h,006h,000h,060h,050h,000h	; 90f0  .f..f...`....`P.

; ----------------------------------------------------------------------
; DATOS nivel_15: Nivel 15
;   0x9100..0x9200  (256 bytes)
DATA_nivel_15:
	defb 000h,000h,000h,000h,000h,044h,030h,000h,004h,030h,033h,000h,040h,000h,033h,000h	; 9100  .....D0..03.@.3.
	defb 000h,052h,073h,032h,053h,000h,072h,032h,050h,002h,000h,027h,003h,045h,007h,000h	; 9110  .Rs2S.r2P..'.E..
	defb 000h,052h,020h,072h,030h,005h,030h,003h,050h,072h,000h,032h,050h,000h,002h,000h	; 9120  .R r0.0.Pr.2P...
	defb 000h,032h,033h,023h,000h,053h,000h,080h,035h,002h,023h,002h,005h,020h,003h,000h	; 9130  .23#.S..5.#.. ..
	defb 000h,000h,000h,020h,033h,053h,032h,033h,032h,023h,033h,050h,000h,032h,003h,000h	; 9140  ... 3S232#3P.2..
	defb 000h,001h,035h,000h,000h,050h,002h,044h,000h,040h,044h,054h,020h,072h,003h,000h	; 9150  ..5..P.D.@DT r..
	defb 000h,031h,005h,033h,032h,023h,003h,007h,023h,000h,030h,031h,000h,032h,003h,000h	; 9160  .1.32#..#.01.2..
	defb 000h,030h,053h,000h,004h,000h,033h,032h,033h,002h,033h,037h,003h,030h,003h,000h	; 9170  .0S...323.37.0..
	defb 000h,000h,033h,005h,030h,072h,003h,000h,070h,032h,033h,031h,033h,000h,003h,000h	; 9180  ..3.0r..p2313...
	defb 000h,044h,030h,053h,000h,023h,000h,000h,033h,003h,044h,054h,030h,073h,000h,000h	; 9190  .D0S.#..3.DT0s..
	defb 000h,007h,005h,033h,005h,000h,000h,000h,000h,050h,000h,000h,005h,033h,000h,000h	; 91a0  ...3.....P...3..
	defb 000h,020h,005h,000h,053h,000h,025h,053h,044h,044h,000h,000h,053h,030h,003h,000h	; 91b0  . ..S.%SDD..S0..
	defb 000h,020h,035h,022h,030h,025h,023h,050h,080h,000h,020h,038h,000h,005h,000h,000h	; 91c0  . 5"0%#P.. 8....
	defb 000h,023h,070h,022h,003h,035h,027h,032h,023h,006h,032h,002h,050h,061h,000h,000h	; 91d0  .#p".5'2#.2.Pa..
	defb 000h,033h,023h,022h,050h,032h,023h,002h,027h,026h,037h,000h,035h,037h,076h,000h	; 91e0  .3#"P2#.'&7.57v.
	defb 000h,073h,000h,052h,053h,000h,029h,033h,030h,036h,002h,050h,000h,001h,036h,000h	; 91f0  .s.RS.)306.P..6.

; ----------------------------------------------------------------------
; DATOS nivel_16: Nivel 16
;   0x9200..0x9300  (256 bytes)
DATA_nivel_16:
	defb 000h,006h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 9200  ................
	defb 000h,076h,000h,000h,008h,000h,000h,000h,044h,044h,044h,044h,044h,044h,077h,000h	; 9210  .v......DDDDDDw.
	defb 000h,035h,044h,044h,044h,044h,044h,044h,070h,077h,077h,077h,007h,077h,053h,000h	; 9220  .5DDDDDDpwww.wS.
	defb 000h,035h,021h,022h,022h,022h,021h,022h,021h,022h,021h,022h,012h,022h,053h,000h	; 9230  .5!"""!"!"!"."S.
	defb 000h,035h,070h,000h,008h,070h,000h,007h,000h,000h,007h,000h,000h,007h,053h,000h	; 9240  .5p..p........S.
	defb 000h,035h,030h,033h,033h,033h,033h,033h,020h,022h,021h,022h,012h,022h,053h,000h	; 9250  .5033333 "!"."S.
	defb 000h,035h,070h,077h,078h,077h,077h,030h,030h,070h,077h,077h,077h,007h,053h,000h	; 9260  .5pwxww00pwww.S.
	defb 000h,035h,020h,022h,022h,022h,022h,030h,030h,020h,022h,022h,022h,002h,053h,000h	; 9270  .5 """"00 """.S.
	defb 000h,035h,070h,000h,008h,070h,000h,007h,030h,000h,007h,000h,000h,007h,053h,000h	; 9280  .5p..p..0.....S.
	defb 000h,025h,025h,022h,022h,022h,022h,022h,021h,022h,022h,022h,022h,052h,052h,000h	; 9290  .%%"""""!""""RR.
	defb 000h,025h,075h,000h,008h,070h,000h,007h,070h,000h,007h,070h,000h,050h,052h,000h	; 92a0  .%u..p..p..p.PR.
	defb 000h,025h,022h,022h,022h,022h,022h,022h,030h,033h,033h,033h,033h,023h,052h,000h	; 92b0  .%""""""03333#R.
	defb 000h,005h,070h,000h,009h,070h,000h,037h,070h,000h,007h,070h,000h,007h,050h,000h	; 92c0  ..p..p.7p..p..P.
	defb 000h,025h,022h,022h,022h,022h,022h,022h,020h,022h,022h,022h,022h,002h,052h,000h	; 92d0  .%"""""" """".R.
	defb 000h,005h,070h,000h,007h,070h,000h,037h,070h,000h,007h,070h,000h,007h,050h,000h	; 92e0  ..p..p.7p..p..P.
	defb 000h,025h,022h,022h,022h,022h,022h,022h,020h,022h,022h,022h,022h,022h,052h,000h	; 92f0  .%"""""" """""R.

; ----------------------------------------------------------------------
; DATOS nivel_17: Nivel 17
;   0x9300..0x9400  (256 bytes)
DATA_nivel_17:
	defb 000h,022h,022h,022h,022h,022h,022h,022h,022h,022h,022h,022h,022h,022h,062h,000h	; 9300  ."""""""""""""b.
	defb 000h,022h,022h,044h,044h,044h,044h,042h,044h,044h,044h,044h,000h,000h,062h,000h	; 9310  .""DDDDBDDDD..b.
	defb 000h,022h,002h,000h,000h,009h,000h,002h,000h,080h,000h,000h,025h,000h,062h,000h	; 9320  ."..........%.b.
	defb 000h,022h,002h,000h,022h,022h,000h,022h,022h,022h,022h,002h,025h,000h,062h,000h	; 9330  ."..""."""".%.b.
	defb 000h,022h,000h,020h,022h,022h,000h,022h,072h,022h,027h,002h,025h,000h,062h,000h	; 9340  .". ""."r"'.%.b.
	defb 000h,022h,000h,000h,070h,022h,000h,072h,022h,022h,072h,002h,025h,000h,062h,000h	; 9350  ."..p".r""r.%.b.
	defb 000h,002h,000h,080h,000h,000h,000h,022h,072h,022h,022h,007h,025h,000h,062h,000h	; 9360  ......."r"".%.b.
	defb 000h,002h,000h,022h,022h,000h,000h,072h,022h,022h,027h,002h,025h,000h,062h,000h	; 9370  ...""..r""'.%.b.
	defb 000h,012h,022h,022h,022h,033h,000h,022h,072h,072h,022h,002h,025h,000h,062h,000h	; 9380  .."""3."rr".%.b.
	defb 000h,012h,072h,077h,077h,052h,005h,072h,022h,022h,072h,002h,025h,000h,062h,000h	; 9390  ..rwwR.r""r.%.b.
	defb 000h,012h,022h,022h,022h,055h,020h,022h,072h,022h,022h,007h,025h,000h,062h,000h	; 93a0  .."""U "r"".%.b.
	defb 000h,012h,022h,022h,000h,000h,022h,072h,022h,022h,027h,002h,015h,000h,062h,000h	; 93b0  .."".."r""'...b.
	defb 000h,012h,022h,022h,025h,020h,022h,022h,022h,022h,022h,002h,025h,022h,062h,000h	; 93c0  ..""% """"".%"b.
	defb 000h,002h,000h,000h,005h,002h,022h,002h,000h,000h,000h,000h,025h,000h,062h,000h	; 93d0  ......".....%.b.
	defb 000h,002h,000h,050h,020h,022h,020h,000h,000h,000h,000h,000h,025h,070h,062h,000h	; 93e0  ...P " .....%pb.
	defb 000h,022h,022h,022h,022h,022h,002h,022h,022h,022h,022h,022h,022h,012h,066h,000h	; 93f0  ."""""."""""".f.

; ----------------------------------------------------------------------
; DATOS nivel_18: Nivel 18
;   0x9400..0x9500  (256 bytes)
DATA_nivel_18:
	defb 000h,033h,030h,033h,033h,033h,033h,063h,033h,033h,033h,033h,033h,003h,033h,000h	; 9400  .303333c33333.3.
	defb 000h,052h,077h,077h,077h,077h,077h,067h,079h,077h,077h,087h,077h,077h,025h,000h	; 9410  .Rwwwwwgyww.ww%.
	defb 000h,053h,033h,033h,033h,033h,033h,053h,033h,033h,033h,033h,033h,033h,035h,000h	; 9420  .S33333S3333335.
	defb 000h,052h,083h,077h,077h,077h,057h,050h,050h,077h,077h,077h,077h,030h,025h,000h	; 9430  .R.wwwWPPwwww0%.
	defb 000h,053h,072h,033h,033h,032h,053h,057h,057h,033h,032h,033h,033h,027h,035h,000h	; 9440  .Sr332SWW3233'5.
	defb 000h,052h,073h,052h,077h,087h,053h,055h,055h,003h,087h,077h,020h,037h,025h,000h	; 9450  .RsRw.SUU..w 7%.
	defb 000h,053h,072h,053h,033h,013h,033h,055h,035h,013h,033h,033h,035h,027h,035h,000h	; 9460  .SrS3.3U5.335'5.
	defb 000h,052h,073h,052h,003h,077h,077h,055h,075h,077h,070h,035h,025h,037h,025h,000h	; 9470  .RsR.wwUuwp5%7%.
	defb 000h,053h,072h,053h,072h,033h,033h,055h,035h,033h,037h,025h,035h,027h,035h,000h	; 9480  .SrSr33U537%5'5.
	defb 000h,052h,073h,052h,073h,007h,077h,055h,075h,087h,077h,035h,025h,037h,025h,000h	; 9490  .RsRs.wUu.w5%7%.
	defb 000h,053h,072h,053h,033h,013h,033h,055h,035h,013h,033h,033h,035h,027h,035h,000h	; 94a0  .SrS3.3U5.335'5.
	defb 000h,052h,073h,052h,077h,077h,052h,055h,055h,072h,077h,077h,025h,037h,025h,000h	; 94b0  .RsRwwRUUrww%7%.
	defb 000h,053h,072h,033h,033h,033h,053h,073h,053h,033h,033h,033h,033h,027h,035h,000h	; 94c0  .Sr333SsS3333'5.
	defb 000h,052h,073h,077h,077h,077h,057h,072h,052h,077h,077h,077h,077h,037h,025h,000h	; 94d0  .RswwwWrRwwww7%.
	defb 000h,053h,033h,033h,033h,033h,033h,073h,033h,033h,033h,033h,033h,033h,035h,000h	; 94e0  .S33333s3333335.
	defb 000h,052h,077h,077h,077h,077h,077h,077h,077h,077h,077h,077h,077h,077h,025h,000h	; 94f0  .Rwwwwwwwwwwww%.

; ----------------------------------------------------------------------
; DATOS nivel_19: Nivel 19
;   0x9500..0x9600  (256 bytes)
DATA_nivel_19:
	defb 000h,028h,022h,022h,022h,022h,022h,022h,022h,022h,022h,022h,022h,022h,002h,000h	; 9500  .(""""""""""""..
	defb 000h,092h,020h,000h,002h,000h,000h,002h,020h,000h,040h,004h,044h,040h,054h,000h	; 9510  .. ..... .@.D@T.
	defb 000h,072h,020h,000h,070h,025h,000h,070h,020h,000h,002h,027h,000h,072h,050h,000h	; 9520  .r .p%.p ..'.rP.
	defb 000h,022h,022h,025h,022h,022h,022h,022h,022h,022h,022h,020h,052h,022h,052h,000h	; 9530  .""%""""""" R"R.
	defb 000h,002h,020h,075h,002h,020h,070h,002h,020h,070h,000h,020h,057h,002h,050h,000h	; 9540  .. u. p. p. W.P.
	defb 000h,002h,020h,005h,000h,020h,000h,002h,000h,050h,042h,044h,054h,002h,050h,000h	; 9550  .. .. ...PBDT.P.
	defb 000h,022h,022h,052h,022h,022h,022h,022h,022h,022h,022h,022h,022h,022h,052h,000h	; 9560  .""R""""""""""R.
	defb 000h,002h,020h,050h,002h,020h,000h,002h,027h,000h,070h,020h,057h,002h,050h,000h	; 9570  .. P. ..'.p W.P.
	defb 000h,002h,007h,050h,072h,000h,000h,000h,020h,000h,052h,000h,055h,072h,050h,000h	; 9580  ...Pr... .R.UrP.
	defb 000h,002h,022h,022h,022h,022h,022h,022h,022h,022h,022h,022h,022h,022h,052h,000h	; 9590  ..""""""""""""R.
	defb 000h,002h,020h,000h,002h,020h,057h,002h,000h,000h,000h,025h,000h,002h,050h,000h	; 95a0  .. .. W....%..P.
	defb 000h,002h,000h,007h,002h,020h,000h,002h,000h,057h,002h,020h,000h,002h,050h,000h	; 95b0  ..... ...W. ..P.
	defb 000h,002h,022h,025h,022h,022h,022h,052h,022h,022h,022h,022h,022h,022h,052h,000h	; 95c0  .."%"""R""""""R.
	defb 000h,002h,027h,005h,002h,020h,000h,050h,027h,000h,072h,000h,000h,002h,050h,000h	; 95d0  ..'.. .P'.r...P.
	defb 000h,002h,020h,005h,070h,000h,000h,052h,000h,000h,000h,026h,000h,000h,057h,000h	; 95e0  .. .p..R...&..W.
	defb 000h,022h,022h,022h,022h,022h,022h,022h,022h,022h,022h,022h,022h,022h,022h,000h	; 95f0  ."""""""""""""".

; ----------------------------------------------------------------------
; DATOS nivel_20: Nivel 20
;   0x9600..0x9700  (256 bytes)
DATA_nivel_20:
	defb 000h,045h,044h,044h,044h,044h,044h,044h,044h,004h,028h,022h,002h,044h,044h,000h	; 9600  .EDDDDDDD.(".DD.
	defb 000h,045h,044h,044h,080h,040h,044h,044h,044h,020h,022h,022h,022h,040h,044h,000h	; 9610  .EDD.@DDD """@D.
	defb 000h,045h,044h,000h,022h,002h,040h,044h,004h,022h,022h,022h,022h,040h,044h,000h	; 9620  .ED.".@D.""""@D.
	defb 000h,045h,004h,022h,022h,022h,002h,040h,020h,022h,022h,022h,000h,044h,044h,000h	; 9630  .E.""".@ """.DD.
	defb 000h,045h,020h,000h,022h,022h,022h,002h,022h,022h,022h,000h,040h,044h,044h,000h	; 9640  .E .""".""".@DD.
	defb 000h,045h,020h,070h,020h,022h,022h,022h,022h,022h,002h,022h,022h,002h,044h,000h	; 9650  .E p """""."".D.
	defb 000h,045h,004h,022h,002h,022h,022h,022h,022h,022h,020h,022h,022h,022h,002h,000h	; 9660  .E.".""""" """..
	defb 000h,045h,044h,044h,044h,020h,022h,022h,022h,022h,002h,022h,022h,022h,022h,000h	; 9670  .EDDD """"."""".
	defb 000h,005h,000h,000h,000h,022h,022h,022h,022h,022h,022h,020h,022h,022h,022h,000h	; 9680  ....."""""" """.
	defb 000h,005h,000h,000h,020h,022h,027h,022h,027h,022h,022h,002h,022h,022h,022h,000h	; 9690  .... "'"'"".""".
	defb 000h,005h,000h,000h,020h,022h,022h,022h,022h,022h,022h,002h,022h,022h,022h,000h	; 96a0  .... """""".""".
	defb 000h,005h,000h,044h,044h,024h,022h,022h,022h,042h,044h,044h,022h,022h,022h,000h	; 96b0  ...DD$"""BDD""".
	defb 000h,005h,000h,040h,044h,024h,002h,000h,022h,042h,044h,044h,024h,022h,022h,000h	; 96c0  ...@D$.."BDD$"".
	defb 000h,045h,004h,022h,062h,022h,022h,025h,022h,022h,020h,022h,002h,022h,022h,000h	; 96d0  .E."b""%"" "."".
	defb 000h,005h,020h,027h,062h,000h,022h,022h,022h,000h,022h,022h,022h,020h,022h,000h	; 96e0  .. 'b.""".""" ".
	defb 000h,095h,015h,025h,022h,006h,000h,000h,000h,020h,052h,052h,022h,020h,022h,000h	; 96f0  ...%".... RR" ".

; ----------------------------------------------------------------------
; DATOS nivel_21: Nivel 21
;   0x9700..0x9800  (256 bytes)
DATA_nivel_21:
	defb 000h,022h,022h,052h,055h,055h,055h,055h,055h,055h,055h,055h,022h,022h,022h,000h	; 9700  .""RUUUUUUUU""".
	defb 000h,022h,022h,055h,000h,000h,000h,000h,000h,000h,000h,050h,025h,022h,022h,000h	; 9710  .""U.......P%"".
	defb 000h,022h,052h,005h,000h,000h,009h,000h,000h,080h,000h,000h,055h,022h,022h,000h	; 9720  ."R.........U"".
	defb 000h,022h,055h,000h,025h,022h,022h,052h,022h,022h,022h,005h,050h,025h,022h,000h	; 9730  ."U.%""R""".P%".
	defb 000h,022h,005h,000h,025h,000h,007h,052h,002h,007h,020h,005h,000h,025h,022h,000h	; 9740  ."..%..R.. ..%".
	defb 000h,022h,045h,044h,035h,007h,000h,052h,002h,000h,037h,045h,044h,025h,022h,000h	; 9750  ."ED5..R..7ED%".
	defb 000h,022h,075h,077h,025h,002h,022h,052h,022h,002h,022h,075h,077h,025h,022h,000h	; 9760  ."uw%."R"."uw%".
	defb 000h,022h,075h,077h,005h,002h,031h,033h,033h,002h,002h,075h,077h,025h,022h,000h	; 9770  ."uw..133..uw%".
	defb 000h,022h,005h,000h,005h,022h,002h,000h,000h,022h,002h,005h,000h,025h,022h,000h	; 9780  ."..."..."...%".
	defb 000h,022h,045h,044h,005h,000h,000h,077h,007h,000h,000h,045h,044h,025h,022h,000h	; 9790  ."ED...w...ED%".
	defb 000h,022h,005h,000h,005h,022h,022h,022h,022h,022h,002h,005h,000h,025h,022h,000h	; 97a0  ."..."""""...%".
	defb 000h,022h,085h,000h,000h,000h,057h,055h,055h,007h,000h,000h,058h,022h,022h,000h	; 97b0  ."....WUU...X"".
	defb 000h,022h,052h,000h,000h,011h,012h,011h,011h,012h,001h,000h,025h,022h,022h,000h	; 97c0  ."R.........%"".
	defb 000h,022h,022h,085h,000h,000h,000h,000h,000h,000h,000h,058h,022h,022h,022h,000h	; 97d0  .""........X""".
	defb 000h,022h,022h,052h,000h,000h,000h,000h,000h,000h,000h,025h,022h,022h,022h,000h	; 97e0  .""R.......%""".
	defb 000h,022h,022h,022h,075h,077h,077h,077h,077h,077h,057h,022h,022h,022h,022h,000h	; 97f0  ."""uwwwwwW"""".

; ----------------------------------------------------------------------
; DATOS nivel_22: Nivel 22
;   0x9800..0x9900  (256 bytes)
DATA_nivel_22:
	defb 000h,000h,090h,000h,000h,000h,000h,000h,080h,000h,000h,000h,000h,000h,000h,000h	; 9800  ................
	defb 000h,022h,026h,022h,022h,021h,022h,022h,022h,022h,026h,022h,022h,022h,022h,000h	; 9810  ."&""!""""&"""".
	defb 000h,000h,006h,000h,002h,000h,000h,000h,000h,020h,006h,000h,000h,000h,000h,000h	; 9820  ......... ......
	defb 000h,026h,022h,022h,022h,022h,012h,022h,022h,022h,022h,022h,021h,022h,026h,000h	; 9830  .&""""."""""!"&.
	defb 000h,006h,000h,000h,000h,000h,002h,000h,000h,000h,000h,000h,020h,000h,006h,000h	; 9840  ............ ...
	defb 000h,022h,022h,026h,022h,022h,022h,022h,022h,022h,022h,021h,022h,000h,006h,000h	; 9850  .""&"""""""!"...
	defb 000h,000h,000h,046h,044h,044h,044h,044h,044h,004h,000h,000h,000h,000h,006h,000h	; 9860  ...FDDDDD.......
	defb 000h,000h,000h,004h,005h,000h,000h,000h,000h,020h,022h,000h,020h,022h,052h,000h	; 9870  ......... ". "R.
	defb 000h,022h,022h,044h,025h,022h,022h,022h,022h,022h,000h,000h,000h,044h,054h,000h	; 9880  .""D%"""""...DT.
	defb 000h,022h,022h,004h,005h,000h,000h,000h,000h,000h,000h,000h,040h,000h,050h,000h	; 9890  ."".........@.P.
	defb 000h,022h,028h,004h,022h,022h,025h,022h,022h,022h,002h,000h,040h,000h,050h,000h	; 98a0  ."(.""%"""..@.P.
	defb 000h,022h,022h,004h,000h,000h,005h,000h,000h,000h,000h,070h,040h,000h,025h,000h	; 98b0  .""........p@.%.
	defb 000h,022h,028h,004h,022h,025h,022h,022h,002h,025h,052h,020h,040h,050h,022h,000h	; 98c0  ."(."%"".%R @P".
	defb 000h,022h,022h,004h,000h,005h,000h,000h,000h,005h,050h,000h,000h,025h,022h,000h	; 98d0  ."".......P..%".
	defb 000h,072h,027h,000h,000h,005h,000h,000h,000h,005h,050h,000h,000h,025h,022h,000h	; 98e0  .r'.......P..%".
	defb 000h,022h,022h,022h,022h,022h,022h,022h,022h,022h,022h,022h,022h,022h,022h,000h	; 98f0  ."""""""""""""".

; ----------------------------------------------------------------------
; DATOS nivel_23: Nivel 23
;   0x9900..0x9a00  (256 bytes)
DATA_nivel_23:
	defb 000h,055h,025h,005h,000h,000h,000h,000h,000h,050h,092h,080h,082h,055h,055h,000h	; 9900  .U%......P...UU.
	defb 000h,021h,021h,005h,007h,007h,007h,007h,000h,050h,022h,072h,022h,021h,052h,000h	; 9910  .!!......P"r"!R.
	defb 000h,025h,021h,005h,055h,055h,055h,055h,000h,057h,055h,072h,078h,087h,052h,000h	; 9920  .%!.UUUU.WUrx.R.
	defb 000h,025h,055h,005h,025h,021h,011h,051h,000h,070h,050h,022h,022h,072h,022h,000h	; 9930  .%U.%!.Q.pP""r".
	defb 000h,025h,052h,005h,025h,066h,077h,051h,055h,055h,050h,055h,055h,072h,087h,000h	; 9940  .%R.%fwQUUPUUr..
	defb 000h,021h,052h,007h,025h,067h,026h,021h,011h,052h,070h,070h,050h,012h,022h,000h	; 9950  .!R.%g&!.RppP.".
	defb 000h,055h,055h,005h,025h,066h,027h,061h,077h,052h,055h,055h,050h,055h,055h,000h	; 9960  .UU.%f'awRUUPUU.
	defb 000h,025h,022h,005h,025h,022h,021h,061h,026h,012h,012h,052h,000h,077h,067h,000h	; 9970  .%".%"!a&..R.wg.
	defb 000h,005h,020h,005h,055h,055h,025h,077h,027h,072h,066h,052h,070h,055h,055h,000h	; 9980  .. .UU%w'rfRpUU.
	defb 000h,055h,025h,075h,000h,000h,025h,021h,022h,062h,076h,052h,000h,057h,011h,000h	; 9990  .U%u..%!"bvR.W..
	defb 000h,015h,025h,005h,000h,000h,055h,055h,025h,077h,077h,052h,000h,057h,051h,000h	; 99a0  ..%...UU%wwR.WQ.
	defb 000h,015h,025h,022h,022h,075h,000h,000h,025h,022h,012h,052h,050h,055h,051h,000h	; 99b0  ..%""u..%".RPUQ.
	defb 000h,015h,055h,055h,025h,005h,000h,000h,055h,055h,055h,055h,050h,012h,051h,000h	; 99c0  ..UU%...UUUUP.Q.
	defb 000h,015h,022h,021h,025h,021h,022h,075h,000h,007h,000h,007h,057h,052h,055h,000h	; 99d0  .."!%!"u....WRU.
	defb 000h,055h,055h,027h,055h,055h,022h,052h,055h,005h,000h,055h,055h,052h,012h,000h	; 99e0  .UU'UU"RU..UUR..
	defb 000h,011h,011h,025h,022h,057h,055h,012h,011h,005h,000h,015h,011h,052h,052h,000h	; 99f0  ...%"WU......RR.

; ----------------------------------------------------------------------
; DATOS nivel_24: Nivel 24
;   0x9a00..0x9b00  (256 bytes)
DATA_nivel_24:
	defb 000h,022h,022h,022h,022h,022h,022h,022h,026h,022h,022h,022h,022h,022h,022h,000h	; 9a00  ."""""""&"""""".
	defb 000h,002h,000h,080h,070h,080h,000h,069h,066h,000h,008h,007h,008h,000h,020h,000h	; 9a10  ....p..if..... .
	defb 000h,062h,022h,022h,022h,022h,022h,002h,000h,022h,022h,022h,022h,022h,026h,000h	; 9a20  .b""""".."""""&.
	defb 000h,050h,044h,044h,044h,044h,044h,044h,044h,044h,044h,044h,044h,044h,005h,000h	; 9a30  .PDDDDDDDDDDDD..
	defb 000h,050h,000h,000h,000h,000h,000h,060h,000h,000h,000h,000h,000h,000h,005h,000h	; 9a40  .P.....`........
	defb 000h,050h,000h,000h,000h,000h,000h,060h,000h,000h,000h,000h,000h,000h,005h,000h	; 9a50  .P.....`........
	defb 000h,050h,000h,000h,000h,000h,000h,060h,000h,000h,000h,000h,000h,000h,005h,000h	; 9a60  .P.....`........
	defb 000h,050h,000h,000h,000h,000h,000h,060h,000h,000h,000h,000h,000h,000h,005h,000h	; 9a70  .P.....`........
	defb 000h,050h,000h,000h,000h,000h,000h,060h,000h,000h,000h,000h,000h,000h,005h,000h	; 9a80  .P.....`........
	defb 000h,050h,000h,000h,000h,000h,000h,060h,000h,000h,000h,000h,000h,000h,005h,000h	; 9a90  .P.....`........
	defb 000h,050h,000h,000h,000h,000h,000h,060h,000h,000h,000h,000h,000h,000h,005h,000h	; 9aa0  .P.....`........
	defb 000h,050h,000h,000h,000h,000h,000h,060h,007h,000h,000h,000h,000h,000h,005h,000h	; 9ab0  .P.....`........
	defb 000h,050h,000h,000h,070h,000h,000h,000h,003h,000h,000h,070h,000h,000h,005h,000h	; 9ac0  .P..p......p....
	defb 000h,050h,000h,000h,030h,000h,000h,000h,003h,000h,000h,030h,000h,000h,005h,000h	; 9ad0  .P..0......0....
	defb 000h,005h,000h,000h,030h,000h,000h,000h,003h,000h,000h,030h,000h,008h,050h,000h	; 9ae0  ....0......0..P.
	defb 000h,025h,022h,022h,000h,020h,022h,002h,003h,022h,022h,000h,020h,022h,052h,000h	; 9af0  .%"". ".."". "R.

; ----------------------------------------------------------------------
; DATOS nivel_25: Nivel 25
;   0x9b00..0x9c00  (256 bytes)
DATA_nivel_25:
	defb 000h,060h,046h,044h,046h,044h,046h,044h,046h,044h,046h,044h,046h,044h,066h,000h	; 9b00  .`FDFDFDFDFDFDf.
	defb 000h,050h,022h,021h,022h,021h,022h,021h,022h,021h,022h,021h,022h,021h,052h,000h	; 9b10  .P"!"!"!"!"!"!R.
	defb 000h,050h,042h,044h,002h,000h,042h,004h,002h,044h,002h,000h,042h,044h,052h,000h	; 9b20  .PBD..B..D..BDR.
	defb 000h,050h,012h,012h,012h,012h,012h,012h,012h,022h,022h,012h,012h,012h,052h,000h	; 9b30  .P.......""...R.
	defb 000h,050h,002h,000h,020h,044h,024h,000h,020h,000h,010h,044h,024h,000h,052h,000h	; 9b40  .P.. D$. ..D$.R.
	defb 000h,050h,022h,021h,021h,021h,021h,021h,021h,021h,022h,021h,021h,021h,052h,000h	; 9b50  .P"!!!!!!!"!!!R.
	defb 000h,050h,002h,000h,002h,000h,042h,044h,042h,044h,002h,000h,002h,000h,052h,000h	; 9b60  .P....BDBD....R.
	defb 000h,050h,012h,012h,012h,022h,012h,012h,012h,012h,012h,012h,012h,012h,052h,000h	; 9b70  .P..."........R.
	defb 000h,050h,002h,010h,000h,025h,044h,024h,044h,024h,000h,020h,000h,000h,052h,000h	; 9b80  .P...%D$D$. ..R.
	defb 000h,050h,022h,011h,021h,021h,021h,021h,021h,021h,022h,022h,021h,021h,052h,000h	; 9b90  .P".!!!!!!""!!R.
	defb 000h,050h,002h,000h,042h,044h,002h,000h,001h,000h,052h,044h,002h,000h,052h,000h	; 9ba0  .P..BD....RD..R.
	defb 000h,050h,012h,012h,012h,012h,012h,012h,021h,022h,022h,012h,012h,012h,052h,000h	; 9bb0  .P......!""...R.
	defb 000h,050h,042h,044h,020h,000h,020h,000h,020h,005h,020h,000h,020h,044h,052h,000h	; 9bc0  .PBD . . . . DR.
	defb 000h,050h,022h,021h,021h,021h,021h,011h,011h,021h,021h,021h,021h,021h,052h,000h	; 9bd0  .P"!!!!..!!!!!R.
	defb 000h,050h,089h,008h,000h,000h,000h,000h,007h,000h,000h,000h,000h,088h,058h,000h	; 9be0  .P............X.
	defb 000h,020h,022h,022h,022h,022h,022h,062h,060h,022h,022h,022h,022h,022h,022h,000h	; 9bf0  . """""b`"""""".

; ----------------------------------------------------------------------
; DATOS nivel_26: Nivel 26
;   0x9c00..0x9d00  (256 bytes)
DATA_nivel_26:
	defb 000h,060h,000h,000h,000h,000h,000h,000h,009h,000h,000h,000h,000h,000h,006h,000h	; 9c00  .`..............
	defb 000h,050h,050h,022h,022h,022h,022h,022h,033h,033h,033h,033h,033h,003h,005h,000h	; 9c10  .PP"""""33333...
	defb 000h,050h,050h,002h,000h,000h,000h,000h,000h,000h,000h,000h,000h,005h,005h,000h	; 9c20  .PP.............
	defb 000h,050h,050h,073h,052h,002h,000h,000h,000h,007h,008h,070h,025h,005h,005h,000h	; 9c30  .PPsR......p%...
	defb 000h,050h,050h,033h,033h,033h,033h,033h,033h,033h,033h,033h,022h,005h,005h,000h	; 9c40  .PP333333333"...
	defb 000h,050h,000h,025h,000h,000h,000h,000h,000h,000h,000h,044h,054h,000h,005h,000h	; 9c50  .P.%.......DT...
	defb 000h,050h,000h,025h,007h,008h,008h,008h,000h,027h,025h,070h,052h,000h,005h,000h	; 9c60  .P.%.....'%pR...
	defb 000h,050h,000h,025h,022h,022h,022h,033h,033h,033h,033h,033h,052h,000h,005h,000h	; 9c70  .P.%"""33333R...
	defb 000h,050h,044h,054h,044h,004h,000h,000h,000h,000h,000h,020h,000h,000h,005h,000h	; 9c80  .PDTD...... ....
	defb 000h,050h,000h,050h,072h,020h,025h,000h,000h,077h,000h,030h,005h,000h,005h,000h	; 9c90  .P.Pr %..w.0....
	defb 000h,050h,000h,050h,022h,022h,022h,033h,033h,033h,033h,033h,005h,000h,005h,000h	; 9ca0  .P.P"""33333....
	defb 000h,050h,000h,000h,035h,000h,000h,000h,000h,000h,000h,000h,000h,000h,005h,000h	; 9cb0  .P..5...........
	defb 000h,050h,000h,000h,035h,087h,020h,025h,000h,077h,000h,052h,000h,000h,005h,000h	; 9cc0  .P..5. %.w.R....
	defb 000h,050h,000h,000h,035h,032h,033h,033h,033h,033h,033h,052h,000h,000h,005h,000h	; 9cd0  .P..5233333R....
	defb 000h,050h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,005h,000h	; 9ce0  .P..............
	defb 000h,050h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,005h,000h	; 9cf0  .P..............

; ----------------------------------------------------------------------
; DATOS nivel_27: Nivel 27
;   0x9d00..0x9e00  (256 bytes)
DATA_nivel_27:
	defb 000h,044h,044h,044h,044h,044h,044h,054h,047h,044h,044h,044h,044h,044h,044h,000h	; 9d00  .DDDDDDTGDDDDDD.
	defb 000h,070h,070h,078h,000h,000h,000h,070h,005h,000h,000h,000h,097h,007h,007h,000h	; 9d10  .ppx...p........
	defb 000h,022h,022h,022h,022h,000h,000h,050h,007h,000h,000h,022h,022h,022h,022h,000h	; 9d20  .""""..P..."""".
	defb 000h,022h,000h,000h,020h,002h,000h,070h,005h,000h,020h,002h,000h,000h,022h,000h	; 9d30  .".. ..p.. ...".
	defb 000h,062h,002h,000h,020h,020h,000h,050h,007h,000h,002h,002h,000h,020h,026h,000h	; 9d40  .b..  .P..... &.
	defb 000h,062h,026h,000h,020h,000h,002h,070h,005h,020h,000h,002h,000h,062h,026h,000h	; 9d50  .b&. ..p. ...b&.
	defb 000h,062h,066h,082h,020h,000h,020h,050h,007h,002h,000h,002h,028h,066h,026h,000h	; 9d60  .bf. . P....(f&.
	defb 000h,062h,066h,016h,021h,022h,021h,072h,025h,012h,022h,012h,061h,066h,026h,000h	; 9d70  .bf.!"!r%.".af&.
	defb 000h,062h,066h,016h,020h,000h,000h,052h,027h,000h,000h,002h,061h,066h,026h,000h	; 9d80  .bf. ..R'...af&.
	defb 000h,022h,022h,012h,022h,007h,000h,072h,025h,000h,070h,022h,021h,022h,022h,000h	; 9d90  .""."..r%.p"!"".
	defb 000h,020h,055h,015h,055h,072h,000h,052h,027h,000h,027h,055h,051h,055h,002h,000h	; 9da0  . U.Ur.R'.'UQU..
	defb 000h,000h,052h,015h,055h,025h,007h,072h,025h,070h,052h,055h,051h,025h,000h,000h	; 9db0  ..R.U%.r%pRUQ%..
	defb 000h,005h,020h,015h,055h,055h,071h,052h,027h,017h,055h,055h,051h,002h,050h,000h	; 9dc0  .. .UUqR'.UUQ.P.
	defb 000h,055h,000h,012h,055h,055h,015h,072h,025h,051h,055h,055h,021h,000h,055h,000h	; 9dd0  .U..UU.r%QUU!.U.
	defb 000h,000h,005h,010h,021h,022h,012h,052h,027h,021h,022h,012h,001h,050h,000h,000h	; 9de0  ....!".R'!"..P..
	defb 000h,022h,055h,000h,000h,000h,000h,070h,005h,000h,000h,000h,000h,055h,022h,000h	; 9df0  ."U....p.....U".

; ----------------------------------------------------------------------
; DATOS nivel_28: Nivel 28
;   0x9e00..0x9f00  (256 bytes)
DATA_nivel_28:
	defb 000h,060h,000h,004h,000h,000h,000h,000h,000h,080h,000h,000h,000h,000h,000h,000h	; 9e00  .`..............
	defb 000h,063h,050h,000h,052h,000h,000h,000h,000h,000h,043h,044h,044h,044h,014h,000h	; 9e10  .cP.R.....CDDD..
	defb 000h,050h,053h,032h,033h,023h,032h,025h,022h,053h,050h,000h,000h,000h,050h,000h	; 9e20  .PS23#2%"SP...P.
	defb 000h,035h,033h,005h,004h,003h,007h,053h,022h,053h,000h,003h,000h,003h,050h,000h	; 9e30  .53....S"S....P.
	defb 000h,035h,007h,050h,007h,037h,085h,054h,025h,053h,044h,007h,000h,047h,053h,000h	; 9e40  .5.P.7.T%SD..GS.
	defb 000h,035h,053h,050h,050h,033h,005h,030h,053h,053h,000h,003h,047h,003h,050h,000h	; 9e50  .5SPP3.0SS..G.P.
	defb 000h,075h,053h,050h,030h,007h,005h,070h,053h,053h,044h,007h,003h,047h,053h,000h	; 9e60  .uSP0..pSSD..GS.
	defb 000h,035h,057h,054h,033h,005h,005h,057h,053h,053h,000h,043h,007h,003h,050h,000h	; 9e70  .5WT3..WSS.C..P.
	defb 000h,075h,053h,030h,007h,005h,005h,051h,050h,053h,044h,007h,003h,047h,053h,000h	; 9e80  .uS0...QPSD..GS.
	defb 000h,035h,057h,033h,005h,005h,005h,073h,053h,053h,000h,003h,047h,003h,050h,000h	; 9e90  .5W3...sSS..G.P.
	defb 000h,035h,033h,007h,005h,005h,005h,017h,057h,053h,044h,007h,003h,047h,053h,000h	; 9ea0  .53.....WSD..GS.
	defb 000h,075h,033h,005h,005h,005h,005h,035h,033h,050h,000h,043h,007h,003h,050h,000h	; 9eb0  .u3....53P.C..P.
	defb 000h,033h,007h,005h,005h,005h,005h,035h,000h,052h,044h,007h,003h,047h,053h,000h	; 9ec0  .3.....5.RD..GS.
	defb 000h,003h,005h,005h,005h,005h,005h,005h,052h,053h,000h,003h,000h,003h,050h,000h	; 9ed0  ........RS....P.
	defb 000h,037h,035h,035h,035h,035h,005h,033h,003h,059h,063h,000h,000h,088h,050h,000h	; 9ee0  .75555.3.Yc...P.
	defb 000h,005h,005h,005h,005h,005h,005h,000h,020h,035h,033h,022h,022h,033h,032h,000h	; 9ef0  ........ 53""32.

; ----------------------------------------------------------------------
; DATOS nivel_29: Nivel 29
;   0x9f00..0xa000  (256 bytes)
DATA_nivel_29:
	defb 000h,000h,066h,066h,066h,066h,066h,066h,066h,066h,066h,066h,066h,066h,006h,000h	; 9f00  ..ffffffffffff..
	defb 000h,000h,006h,080h,000h,000h,000h,044h,044h,004h,000h,000h,009h,000h,006h,000h	; 9f10  .......DD.......
	defb 000h,000h,026h,022h,022h,022h,022h,000h,005h,020h,022h,022h,022h,022h,006h,000h	; 9f20  ..&"""".. """"..
	defb 000h,000h,066h,045h,045h,045h,005h,052h,055h,002h,045h,045h,045h,065h,006h,000h	; 9f30  ..fEEE.RU.EEEe..
	defb 000h,000h,042h,045h,045h,045h,045h,052h,050h,042h,045h,045h,045h,045h,002h,000h	; 9f40  ..BEEEERPBEEEE..
	defb 000h,000h,042h,075h,005h,075h,045h,052h,055h,042h,075h,005h,075h,045h,002h,000h	; 9f50  ..Bu.uERUBu.uE..
	defb 000h,000h,020h,022h,022h,022h,022h,050h,055h,020h,022h,022h,022h,022h,000h,000h	; 9f60  .. """"PU """"..
	defb 000h,000h,000h,000h,000h,000h,000h,050h,050h,000h,000h,000h,000h,000h,000h,000h	; 9f70  .......PP.......
	defb 000h,000h,000h,000h,000h,000h,000h,050h,055h,000h,000h,020h,022h,000h,000h,000h	; 9f80  .......PU.. "...
	defb 000h,000h,000h,000h,000h,000h,000h,050h,055h,000h,000h,042h,054h,070h,000h,000h	; 9f90  .......PU..BTp..
	defb 000h,025h,040h,044h,044h,007h,000h,050h,050h,000h,020h,070h,050h,022h,002h,000h	; 9fa0  .%@DD..PP. pP"..
	defb 000h,035h,007h,044h,004h,002h,000h,050h,055h,044h,030h,020h,050h,044h,000h,000h	; 9fb0  .5.D...PUD0 PD..
	defb 000h,025h,023h,047h,020h,025h,023h,023h,025h,000h,002h,000h,050h,000h,000h,000h	; 9fc0  .%#G %##%...P...
	defb 000h,005h,020h,023h,023h,005h,000h,008h,005h,032h,032h,032h,032h,002h,037h,000h	; 9fd0  .. ##....2222.7.
	defb 000h,053h,000h,000h,000h,023h,020h,023h,025h,005h,000h,007h,000h,007h,032h,000h	; 9fe0  .S...# #%.....2.
	defb 000h,032h,032h,075h,052h,000h,000h,000h,007h,025h,023h,023h,023h,023h,023h,000h	; 9ff0  .22uR....%#####.

; ----------------------------------------------------------------------
; DATOS nivel_30: Nivel 30
;   0xa000..0xa100  (256 bytes)
DATA_nivel_30:
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,006h,000h	; a000  ................
	defb 000h,000h,000h,050h,044h,044h,044h,044h,044h,044h,044h,044h,044h,065h,000h,000h	; a010  ...PDDDDDDDDDe..
	defb 000h,000h,000h,050h,004h,004h,004h,004h,004h,004h,004h,024h,022h,005h,000h,000h	; a020  ...P.......$"...
	defb 000h,000h,000h,050h,020h,020h,020h,020h,020h,020h,000h,020h,020h,050h,000h,000h	; a030  ...P      .  P..
	defb 000h,000h,050h,022h,022h,022h,022h,022h,022h,022h,002h,020h,022h,000h,005h,000h	; a040  ..P""""""". "...
	defb 000h,000h,050h,002h,022h,022h,020h,020h,022h,020h,010h,022h,022h,050h,000h,000h	; a050  ..P.""  " .""P..
	defb 000h,000h,050h,022h,022h,022h,022h,022h,022h,022h,012h,022h,022h,005h,000h,000h	; a060  ..P""""""".""...
	defb 000h,000h,058h,022h,002h,022h,022h,002h,022h,022h,012h,022h,022h,050h,000h,000h	; a070  ..X".""."".""P..
	defb 000h,025h,022h,022h,022h,022h,002h,022h,022h,070h,010h,022h,022h,000h,005h,000h	; a080  .%"""".""p.""...
	defb 000h,025h,042h,022h,022h,022h,022h,022h,022h,021h,012h,022h,022h,000h,050h,000h	; a090  .%B""""""!."".P.
	defb 000h,025h,022h,002h,070h,022h,002h,022h,022h,021h,012h,022h,022h,000h,005h,000h	; a0a0  .%".p".""!.""...
	defb 000h,025h,000h,050h,022h,022h,002h,022h,042h,021h,014h,042h,022h,050h,000h,000h	; a0b0  .%.P""."B!.B"P..
	defb 000h,015h,022h,052h,021h,022h,072h,020h,012h,022h,011h,022h,022h,005h,000h,000h	; a0c0  .."R!"r .".""...
	defb 000h,015h,042h,022h,042h,024h,022h,042h,014h,022h,041h,024h,022h,050h,000h,000h	; a0d0  ..B"B$"B."A$"P..
	defb 000h,015h,022h,022h,044h,044h,022h,044h,044h,022h,044h,044h,022h,000h,005h,000h	; a0e0  ..""DD"DD"DD"...
	defb 000h,005h,000h,055h,000h,008h,055h,000h,007h,055h,070h,000h,055h,090h,050h,000h	; a0f0  ...U..U..Up.U.P.

; ----------------------------------------------------------------------
; DATOS nivel_31: Nivel 31
;   0xa100..0xa200  (256 bytes)
DATA_nivel_31:
	defb 000h,080h,000h,000h,000h,000h,040h,004h,000h,000h,000h,000h,090h,000h,000h,000h	; a100  ......@.........
	defb 000h,000h,050h,022h,022h,022h,002h,000h,022h,022h,022h,005h,000h,000h,000h,000h	; a110  ..P"""..""".....
	defb 000h,000h,050h,022h,022h,022h,002h,000h,022h,022h,022h,045h,045h,060h,006h,000h	; a120  ..P""".."""EE`..
	defb 000h,000h,050h,000h,000h,022h,002h,000h,022h,002h,000h,008h,005h,006h,060h,000h	; a130  ..P.."..".....`.
	defb 000h,045h,054h,000h,000h,022h,002h,000h,022h,002h,000h,000h,005h,006h,060h,000h	; a140  .ET.."..".....`.
	defb 000h,005h,050h,000h,020h,022h,000h,000h,020h,022h,000h,000h,005h,060h,006h,000h	; a150  ..P. ".. "...`..
	defb 000h,005h,080h,000h,022h,002h,000h,000h,000h,022h,002h,000h,005h,000h,000h,000h	; a160  ...."...."......
	defb 000h,005h,000h,020h,022h,070h,007h,000h,077h,020h,022h,000h,005h,006h,006h,000h	; a170  ... "p..w ".....
	defb 000h,005h,000h,020h,022h,020h,002h,000h,022h,020h,022h,000h,005h,066h,000h,000h	; a180  ... " .." "..f..
	defb 000h,005h,000h,020h,022h,000h,000h,000h,000h,020h,022h,000h,005h,006h,066h,000h	; a190  ... ".... "...f.
	defb 000h,005h,000h,020h,022h,000h,022h,022h,002h,020h,022h,000h,005h,000h,000h,000h	; a1a0  ... "."". ".....
	defb 000h,005h,000h,020h,022h,000h,022h,022h,002h,020h,022h,000h,025h,023h,052h,000h	; a1b0  ... "."". ".%#R.
	defb 000h,005h,000h,000h,022h,000h,020h,022h,000h,020h,022h,000h,002h,007h,052h,000h	; a1c0  ....". ". "...R.
	defb 000h,022h,022h,052h,022h,002h,070h,072h,000h,022h,042h,044h,002h,002h,052h,000h	; a1d0  .""R".pr."BD..R.
	defb 000h,002h,007h,052h,020h,022h,022h,022h,022h,022h,044h,044h,022h,020h,052h,000h	; a1e0  ...R """""DD" R.
	defb 000h,002h,002h,052h,000h,020h,002h,000h,022h,000h,000h,000h,000h,000h,050h,000h	; a1f0  ...R. ..".....P.

; ----------------------------------------------------------------------
; DATOS nivel_32: Nivel 32
;   0xa200..0xa300  (256 bytes)
DATA_nivel_32:
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a200  ................
	defb 000h,045h,044h,004h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a210  .ED.............
	defb 000h,005h,089h,050h,022h,052h,000h,044h,044h,044h,044h,044h,050h,022h,052h,000h	; a220  ...P"R.DDDDDP"R.
	defb 000h,005h,000h,052h,022h,022h,052h,000h,044h,044h,004h,050h,022h,022h,052h,000h	; a230  ...R""R.DD.P""R.
	defb 000h,005h,020h,052h,052h,022h,052h,022h,000h,000h,020h,052h,022h,052h,052h,000h	; a240  .. RR"R".. R"RR.
	defb 000h,005h,020h,052h,052h,022h,052h,022h,020h,022h,020h,052h,022h,052h,052h,000h	; a250  .. RR"R" " R"RR.
	defb 000h,005h,000h,052h,022h,052h,022h,022h,000h,005h,020h,022h,052h,022h,052h,000h	; a260  ...R"R"".. "R"R.
	defb 000h,005h,000h,050h,022h,052h,022h,022h,020h,025h,020h,022h,052h,022h,052h,000h	; a270  ...P"R"" % "R"R.
	defb 000h,005h,000h,052h,052h,022h,052h,022h,020h,025h,020h,052h,022h,052h,052h,000h	; a280  ...RR"R" % R"RR.
	defb 000h,005h,020h,052h,052h,022h,052h,022h,020h,025h,020h,052h,022h,052h,052h,000h	; a290  .. RR"R" % R"RR.
	defb 000h,005h,020h,052h,022h,052h,022h,022h,020h,025h,020h,022h,052h,022h,052h,000h	; a2a0  .. R"R"" % "R"R.
	defb 000h,005h,000h,052h,022h,052h,022h,022h,020h,025h,020h,022h,052h,022h,052h,000h	; a2b0  ...R"R"" % "R"R.
	defb 000h,005h,000h,050h,050h,022h,052h,022h,020h,025h,020h,052h,022h,052h,052h,000h	; a2c0  ...PP"R" % R"RR.
	defb 000h,052h,000h,025h,052h,022h,052h,000h,020h,025h,000h,050h,022h,052h,052h,000h	; a2d0  .R.%R"R. %.P"RR.
	defb 000h,022h,055h,022h,022h,002h,007h,000h,022h,025h,002h,000h,007h,022h,052h,000h	; a2e0  ."U""..."%..."R.
	defb 000h,022h,022h,022h,022h,022h,022h,022h,022h,022h,022h,022h,022h,002h,050h,000h	; a2f0  ."""""""""""".P.

; ----------------------------------------------------------------------
; DATOS nivel_33: Nivel 33
;   0xa300..0xa400  (256 bytes)
DATA_nivel_33:
	defb 000h,000h,000h,040h,044h,004h,000h,000h,000h,060h,086h,000h,000h,000h,000h,000h	; a300  ...@D....`......
	defb 000h,000h,000h,005h,000h,020h,022h,022h,022h,006h,060h,022h,022h,022h,000h,000h	; a310  ..... """.`"""..
	defb 000h,000h,025h,022h,022h,020h,000h,000h,020h,006h,060h,002h,000h,020h,000h,000h	; a320  ..%"" .. .`.. ..
	defb 000h,000h,025h,000h,020h,022h,022h,000h,020h,069h,006h,002h,025h,022h,022h,000h	; a330  ..%. "". i..%"".
	defb 000h,025h,025h,022h,020h,000h,020h,005h,020h,022h,025h,002h,025h,020h,020h,000h	; a340  .%%" . . "%.%  .
	defb 000h,025h,000h,020h,020h,000h,020h,005h,000h,002h,005h,000h,025h,022h,020h,000h	; a350  .%.  . .....%" .
	defb 000h,025h,000h,027h,020h,020h,025h,022h,022h,022h,005h,000h,025h,000h,020h,000h	; a360  .%.'  %"""..%. .
	defb 000h,025h,020h,022h,022h,020h,005h,000h,000h,020h,022h,025h,020h,022h,022h,000h	; a370  .% "" ... "% "".
	defb 000h,025h,020h,020h,020h,020h,022h,000h,052h,022h,000h,025h,022h,052h,000h,000h	; a380  .%    ".R".%"R..
	defb 000h,025h,022h,022h,020h,022h,050h,022h,022h,002h,000h,025h,000h,052h,000h,000h	; a390  .%"" "P""..%.R..
	defb 000h,005h,020h,000h,000h,020h,057h,020h,020h,022h,022h,022h,005h,052h,007h,000h	; a3a0  .. .. W  """.R..
	defb 000h,005h,020h,000h,022h,022h,022h,020h,020h,080h,020h,070h,025h,022h,002h,000h	; a3b0  .. ."""  . p%"..
	defb 000h,052h,022h,052h,002h,028h,020h,020h,020h,000h,020h,000h,025h,080h,002h,000h	; a3c0  .R"R.(   . .%...
	defb 000h,052h,000h,052h,002h,027h,022h,022h,020h,000h,020h,022h,022h,000h,002h,000h	; a3d0  .R.R.'"" . ""...
	defb 000h,052h,000h,052h,022h,022h,022h,000h,020h,022h,022h,000h,020h,021h,002h,000h	; a3e0  .R.R""". "". !..
	defb 000h,022h,022h,052h,000h,000h,000h,000h,000h,000h,002h,000h,000h,001h,000h,000h	; a3f0  .""R............

; ----------------------------------------------------------------------
; DATOS nivel_34: Nivel 34
;   0xa400..0xa500  (256 bytes)
DATA_nivel_34:
	defb 000h,000h,020h,022h,025h,022h,000h,000h,000h,000h,022h,052h,022h,002h,000h,000h	; a400  .. "%"...."R"...
	defb 000h,020h,022h,000h,005h,000h,000h,022h,022h,000h,000h,050h,000h,022h,002h,000h	; a410  . "....""..P."..
	defb 000h,020h,000h,000h,025h,022h,022h,002h,020h,022h,022h,052h,000h,000h,002h,000h	; a420  . ..%"". ""R....
	defb 000h,020h,062h,022h,022h,000h,000h,000h,000h,000h,000h,022h,022h,026h,002h,000h	; a430  . b""......""&..
	defb 000h,000h,062h,000h,000h,050h,022h,002h,020h,022h,005h,000h,000h,026h,000h,000h	; a440  ..b..P". "...&..
	defb 000h,001h,062h,022h,022h,052h,000h,000h,000h,000h,025h,022h,022h,026h,010h,000h	; a450  ..b""R....%""&..
	defb 000h,031h,063h,033h,033h,033h,033h,005h,050h,033h,033h,033h,033h,036h,013h,000h	; a460  .1c3333.P33336..
	defb 000h,001h,060h,000h,070h,020h,000h,005h,050h,000h,002h,007h,000h,006h,010h,000h	; a470  ..`.p ..P.......
	defb 000h,031h,063h,033h,033h,033h,035h,040h,004h,053h,033h,033h,033h,036h,013h,000h	; a480  .1c3335@.S3336..
	defb 000h,000h,060h,000h,000h,000h,005h,002h,020h,050h,000h,000h,000h,006h,000h,000h	; a490  ..`..... P......
	defb 000h,028h,060h,020h,005h,009h,025h,002h,020h,052h,080h,050h,002h,006h,082h,000h	; a4a0  .(` ..%. R.P....
	defb 000h,020h,022h,022h,025h,022h,052h,002h,020h,025h,022h,052h,022h,022h,002h,000h	; a4b0  . ""%"R. %"R""..
	defb 000h,008h,000h,020h,025h,072h,050h,072h,027h,005h,027h,052h,002h,000h,080h,000h	; a4c0  ... %rPr'.'R....
	defb 000h,022h,000h,022h,005h,042h,054h,072h,027h,045h,024h,050h,022h,000h,022h,000h	; a4d0  .".".BTr'E$P".".
	defb 000h,022h,002h,000h,005h,020h,022h,022h,022h,022h,002h,050h,000h,020h,022h,000h	; a4e0  ."... """".P. ".
	defb 000h,022h,022h,022h,022h,005h,000h,000h,000h,000h,050h,022h,022h,022h,022h,000h	; a4f0  ."""".....P"""".

; ----------------------------------------------------------------------
; DATOS nivel_35: Nivel 35
;   0xa500..0xa600  (256 bytes)
DATA_nivel_35:
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,009h,000h,000h,000h,060h,000h	; a500  ..............`.
	defb 000h,020h,052h,052h,022h,022h,022h,052h,022h,022h,022h,022h,052h,022h,062h,000h	; a510  . RR"""R""""R"b.
	defb 000h,000h,050h,020h,025h,000h,000h,050h,020h,025h,000h,000h,050h,020h,060h,000h	; a520  ..P %..P %..P `.
	defb 000h,020h,052h,022h,025h,002h,052h,022h,022h,025h,062h,022h,022h,022h,062h,000h	; a530  . R"%.R""%b"""b.
	defb 000h,000h,005h,006h,005h,000h,000h,005h,000h,005h,050h,000h,000h,050h,060h,000h	; a540  ..........P..P`.
	defb 000h,000h,052h,000h,025h,000h,022h,005h,020h,025h,020h,005h,020h,050h,004h,000h	; a550  ..R.%.". % . P..
	defb 000h,020h,050h,000h,005h,040h,020h,005h,020h,022h,000h,052h,022h,052h,000h,000h	; a560  . P..@ . ".R"R..
	defb 000h,020h,025h,020h,025h,072h,052h,052h,000h,000h,020h,050h,000h,020h,005h,000h	; a570  . % %rRR.. P. ..
	defb 000h,000h,025h,000h,052h,042h,025h,050h,024h,025h,000h,050h,020h,025h,005h,000h	; a580  ..%.RB%P$%.P %..
	defb 000h,000h,005h,000h,050h,022h,022h,028h,002h,005h,022h,022h,000h,025h,005h,000h	; a590  ....P""(.."".%..
	defb 000h,020h,005h,004h,052h,042h,000h,002h,020h,005h,000h,000h,004h,025h,005h,000h	; a5a0  . ..RB.. ....%..
	defb 000h,020h,005h,020h,050h,022h,022h,050h,002h,005h,025h,027h,002h,025h,005h,000h	; a5b0  . . P""P..%'.%..
	defb 000h,000h,005h,050h,052h,044h,024h,002h,052h,000h,055h,042h,044h,025h,005h,000h	; a5c0  ...PRD$.R.UBD%..
	defb 000h,020h,052h,050h,000h,005h,000h,020h,025h,020h,050h,022h,022h,052h,005h,000h	; a5d0  . RP... % P""R..
	defb 000h,000h,020h,022h,045h,050h,044h,044h,045h,044h,022h,044h,044h,054h,000h,000h	; a5e0  .. "EPDDED"DDT..
	defb 000h,000h,000h,000h,000h,000h,000h,008h,000h,000h,000h,000h,000h,000h,000h,000h	; a5f0  ................

; ----------------------------------------------------------------------
; DATOS nivel_36: Nivel 36
;   0xa600..0xa700  (256 bytes)
DATA_nivel_36:
	defb 000h,022h,022h,022h,022h,022h,022h,002h,000h,000h,000h,000h,000h,000h,000h,000h	; a600  ."""""".........
	defb 000h,092h,020h,000h,002h,007h,000h,002h,005h,000h,044h,044h,044h,044h,044h,000h	; a610  .. .......DDDDD.
	defb 000h,002h,020h,007h,000h,025h,070h,042h,005h,000h,005h,000h,000h,000h,000h,000h	; a620  .. ..%pB........
	defb 000h,022h,022h,052h,022h,022h,022h,082h,005h,060h,005h,022h,022h,022h,002h,000h	; a630  .""R"""..`."""..
	defb 000h,002h,020h,057h,002h,020h,007h,002h,005h,006h,005h,027h,022h,027h,002h,000h	; a640  .. W. .....'"'..
	defb 000h,072h,020h,050h,072h,000h,000h,042h,065h,000h,005h,072h,022h,022h,007h,000h	; a650  .r Pr..Be..r""..
	defb 000h,022h,020h,052h,022h,022h,022h,002h,000h,000h,005h,027h,022h,027h,002h,000h	; a660  ." R"""....'"'..
	defb 000h,002h,027h,050h,002h,027h,005h,002h,000h,000h,005h,072h,022h,022h,007h,000h	; a670  ..'P.'.....r""..
	defb 000h,002h,000h,057h,002h,020h,007h,002h,000h,000h,005h,027h,022h,027h,002h,000h	; a680  ...W. .....'"'..
	defb 000h,022h,022h,052h,022h,022h,022h,002h,000h,000h,005h,072h,022h,022h,007h,000h	; a690  .""R"""....r""..
	defb 000h,042h,024h,050h,042h,024h,000h,002h,000h,000h,005h,000h,000h,000h,000h,000h	; a6a0  .B$PB$..........
	defb 000h,042h,024h,050h,042h,024h,080h,002h,000h,000h,025h,022h,022h,022h,022h,000h	; a6b0  .B$PB$....%"""".
	defb 000h,022h,022h,022h,022h,022h,022h,002h,000h,000h,025h,000h,025h,000h,027h,000h	; a6c0  .""""""...%.%.'.
	defb 000h,052h,020h,000h,000h,020h,000h,000h,000h,000h,025h,022h,022h,022h,022h,000h	; a6d0  .R .. ....%"""".
	defb 000h,052h,008h,000h,002h,007h,050h,002h,000h,000h,025h,000h,020h,005h,027h,000h	; a6e0  .R....P...%. .'.
	defb 000h,022h,022h,022h,022h,022h,022h,022h,022h,022h,022h,022h,022h,022h,022h,000h	; a6f0  ."""""""""""""".

; ----------------------------------------------------------------------
; DATOS nivel_37: Nivel 37
;   0xa700..0xa800  (256 bytes)
DATA_nivel_37:
	defb 000h,000h,000h,000h,080h,006h,000h,000h,086h,000h,000h,000h,000h,000h,000h,000h	; a700  ................
	defb 000h,033h,030h,003h,030h,006h,090h,000h,036h,003h,030h,000h,033h,033h,003h,000h	; a710  .30.0...6.0.33..
	defb 000h,003h,003h,003h,030h,060h,050h,060h,030h,030h,030h,000h,033h,003h,000h,000h	; a720  ....0`P`000.3...
	defb 000h,003h,000h,003h,030h,000h,056h,006h,030h,000h,033h,000h,033h,033h,003h,000h	; a730  ....0.V.0.3.33..
	defb 000h,022h,022h,012h,022h,032h,052h,022h,022h,022h,022h,022h,080h,022h,000h,000h	; a740  .""."2R"""""."..
	defb 000h,045h,000h,000h,000h,000h,050h,040h,000h,004h,047h,077h,052h,022h,052h,000h	; a750  .E....P@..GwR"R.
	defb 000h,005h,070h,022h,022h,072h,052h,072h,025h,050h,002h,025h,052h,000h,052h,000h	; a760  ..p""rRr%P.%R.R.
	defb 000h,005h,077h,022h,022h,072h,052h,032h,033h,011h,052h,012h,072h,022h,052h,000h	; a770  ..w""rR23.R.r"R.
	defb 000h,075h,077h,022h,022h,072h,052h,070h,000h,000h,033h,070h,000h,070h,050h,000h	; a780  .uw""rRp..3p.pP.
	defb 000h,025h,027h,022h,022h,072h,052h,031h,023h,021h,022h,022h,032h,023h,052h,000h	; a790  .%'""rR1#!""2#R.
	defb 000h,005h,030h,013h,017h,033h,053h,003h,017h,021h,070h,032h,070h,033h,053h,000h	; a7a0  ..0..3S..!p2p3S.
	defb 000h,022h,035h,073h,077h,033h,053h,052h,022h,032h,022h,022h,022h,022h,052h,000h	; a7b0  ."5sw3SR"2""""R.
	defb 000h,002h,035h,077h,077h,037h,053h,073h,000h,000h,000h,070h,000h,070h,052h,000h	; a7c0  ..5ww7Ss...p.pR.
	defb 000h,052h,022h,022h,022h,022h,052h,033h,033h,033h,020h,022h,022h,033h,052h,000h	; a7d0  .R""""R333 ""3R.
	defb 000h,052h,070h,070h,070h,070h,050h,020h,022h,022h,025h,007h,000h,000h,057h,000h	; a7e0  .RppppP ""%...W.
	defb 000h,022h,022h,022h,022h,022h,022h,003h,022h,022h,085h,052h,062h,022h,022h,000h	; a7f0  .""""""."".Rb"".

; ----------------------------------------------------------------------
; DATOS nivel_38: Nivel 38
;   0xa800..0xa900  (256 bytes)
DATA_nivel_38:
	defb 000h,000h,000h,000h,000h,060h,000h,000h,000h,000h,006h,000h,000h,000h,000h,000h	; a800  .....`..........
	defb 000h,000h,000h,000h,000h,060h,000h,000h,000h,000h,006h,000h,000h,000h,000h,000h	; a810  .....`..........
	defb 000h,000h,000h,002h,000h,060h,000h,000h,000h,000h,006h,000h,020h,000h,000h,000h	; a820  .....`...... ...
	defb 000h,000h,000h,032h,013h,052h,012h,033h,033h,021h,025h,031h,023h,000h,000h,000h	; a830  ...2.R.33!%1#...
	defb 000h,000h,000h,072h,017h,052h,012h,000h,000h,021h,025h,071h,027h,000h,000h,000h	; a840  ...r.R...!%q'...
	defb 000h,000h,000h,022h,002h,053h,002h,022h,022h,020h,035h,020h,022h,000h,000h,000h	; a850  ...".S."" 5 "...
	defb 000h,000h,000h,000h,030h,053h,033h,000h,000h,033h,035h,003h,000h,000h,000h,000h	; a860  ....0S3..35.....
	defb 000h,000h,020h,033h,031h,055h,003h,000h,000h,030h,055h,013h,033h,002h,000h,000h	; a870  .. 31U...0U.3...
	defb 000h,000h,020h,077h,031h,025h,032h,031h,013h,023h,052h,013h,077h,002h,000h,000h	; a880  .. w1%21.#R.w...
	defb 000h,000h,020h,022h,030h,025h,077h,031h,013h,077h,052h,003h,022h,002h,000h,000h	; a890  .. "0%w1.wR."...
	defb 000h,000h,000h,000h,033h,025h,022h,030h,003h,022h,052h,033h,000h,000h,000h,000h	; a8a0  ....3%"0."R3....
	defb 000h,000h,032h,013h,053h,005h,000h,033h,033h,000h,050h,035h,031h,023h,000h,000h	; a8b0  ..2.S..33.P51#..
	defb 000h,000h,072h,017h,053h,000h,000h,000h,000h,000h,000h,035h,071h,027h,000h,000h	; a8c0  ..r.S......5q'..
	defb 000h,000h,022h,002h,053h,000h,000h,000h,000h,000h,000h,035h,020h,022h,000h,000h	; a8d0  ..".S......5 "..
	defb 000h,000h,088h,030h,055h,000h,009h,000h,000h,000h,088h,055h,003h,008h,000h,000h	; a8e0  ...0U......U....
	defb 000h,022h,022h,005h,025h,022h,022h,022h,022h,022h,022h,052h,050h,022h,022h,000h	; a8f0  ."".%""""""RP"".

; ----------------------------------------------------------------------
; DATOS nivel_39: Nivel 39
;   0xa900..0xaa00  (256 bytes)
DATA_nivel_39:
	defb 000h,022h,006h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,026h,022h,000h	; a900  ."...........&".
	defb 000h,022h,022h,062h,008h,000h,000h,009h,000h,000h,000h,068h,022h,022h,022h,000h	; a910  .""b.......h""".
	defb 000h,022h,022h,022h,022h,062h,025h,022h,022h,065h,022h,022h,022h,022h,022h,000h	; a920  .""""b%""e""""".
	defb 000h,000h,000h,070h,000h,000h,015h,000h,010h,005h,000h,000h,007h,000h,000h,000h	; a930  ...p............
	defb 000h,000h,050h,022h,000h,000h,025h,072h,022h,005h,000h,020h,052h,000h,000h,000h	; a940  ..P"..%r".. R...
	defb 000h,025h,022h,002h,050h,002h,025h,022h,022h,005h,052h,000h,022h,022h,052h,000h	; a950  .%".P.%"".R.""R.
	defb 000h,005h,000h,000h,025h,062h,022h,022h,022h,062h,022h,005h,000h,000h,050h,000h	; a960  ....%b"""b"...P.
	defb 000h,005h,080h,050h,001h,062h,002h,010h,007h,062h,001h,052h,000h,008h,050h,000h	; a970  ...P.b...b.R..P.
	defb 000h,025h,022h,022h,072h,062h,072h,022h,002h,062h,072h,022h,022h,022h,052h,000h	; a980  .%""rbr".br"""R.
	defb 000h,005h,000h,000h,012h,062h,022h,022h,012h,062h,012h,002h,000h,000h,050h,000h	; a990  .....b"".b....P.
	defb 000h,021h,005h,000h,000h,060h,000h,000h,000h,060h,000h,000h,000h,025h,022h,000h	; a9a0  .!...`...`...%".
	defb 000h,021h,022h,052h,002h,026h,022h,022h,022h,022h,006h,052h,022h,012h,021h,000h	; a9b0  .!"R.&"""".R".!.
	defb 000h,071h,000h,050h,022h,056h,002h,027h,007h,052h,026h,052h,000h,002h,027h,000h	; a9c0  .q.P"V.'.R&R..'.
	defb 000h,022h,007h,050h,020h,052h,002h,021h,001h,052h,022h,050h,020h,000h,022h,000h	; a9d0  .".P R.!.R"P .".
	defb 000h,022h,002h,050h,000h,050h,022h,022h,022h,052h,000h,050h,002h,000h,000h,000h	; a9e0  .".P.P"""R.P....
	defb 000h,022h,022h,052h,022h,052h,000h,000h,000h,050h,022h,052h,022h,022h,022h,000h	; a9f0  .""R"R...P"R""".

; ----------------------------------------------------------------------
; DATOS nivel_40: Nivel 40
;   0xaa00..0xab00  (256 bytes)
DATA_nivel_40:
	defb 000h,009h,000h,000h,040h,004h,000h,040h,004h,044h,044h,020h,070h,078h,070h,000h	; aa00  ....@..@.DD pxp.
	defb 000h,028h,005h,050h,003h,070h,030h,025h,027h,027h,000h,020h,025h,021h,050h,000h	; aa10  .(.P.p0%''. %!P.
	defb 000h,023h,022h,022h,053h,002h,022h,025h,020h,020h,022h,052h,025h,002h,050h,000h	; aa20  .#""S."%  "R%.P.
	defb 000h,023h,022h,022h,053h,020h,020h,025h,044h,020h,027h,052h,020h,042h,050h,000h	; aa30  .#""S  %D 'R BP.
	defb 000h,000h,000h,000h,000h,005h,000h,025h,022h,022h,022h,052h,000h,007h,050h,000h	; aa40  .......%"""R..P.
	defb 000h,025h,022h,022h,012h,005h,000h,045h,024h,020h,027h,002h,020h,002h,022h,000h	; aa50  .%""...E$ '. .".
	defb 000h,025h,000h,052h,020h,025h,070h,002h,025h,007h,022h,032h,003h,020h,022h,000h	; aa60  .%.R %p.%."2. ".
	defb 000h,025h,007h,002h,027h,025h,002h,002h,025h,022h,057h,000h,000h,000h,070h,000h	; aa70  .%..'%..%"W...p.
	defb 000h,005h,022h,022h,002h,005h,020h,000h,025h,027h,052h,004h,007h,052h,022h,000h	; aa80  .."".. .%'R..R".
	defb 000h,025h,050h,002h,020h,005h,020h,028h,025h,022h,057h,020h,002h,057h,072h,000h	; aa90  .%P. . (%"W .Wr.
	defb 000h,025h,007h,002h,017h,005h,000h,022h,025h,027h,000h,025h,057h,002h,002h,000h	; aaa0  .%....."%'.%W...
	defb 000h,005h,022h,022h,002h,005h,000h,020h,025h,000h,028h,025h,055h,022h,022h,000h	; aab0  ..""... %.(%U"".
	defb 000h,025h,000h,002h,020h,005h,000h,040h,005h,007h,052h,005h,022h,000h,070h,000h	; aac0  .%.. ..@..R.".p.
	defb 000h,020h,007h,002h,027h,005h,000h,005h,007h,002h,052h,000h,000h,050h,022h,000h	; aad0  . ..'.....R..P".
	defb 000h,027h,022h,022h,022h,005h,000h,005h,002h,032h,055h,050h,022h,050h,072h,000h	; aae0  .'"""....2UP"Pr.
	defb 000h,000h,000h,000h,000h,025h,000h,002h,032h,000h,005h,050h,022h,057h,002h,000h	; aaf0  .....%..2..P"W..

; ----------------------------------------------------------------------
; DATOS nivel_41: Nivel 41
;   0xab00..0xac00  (256 bytes)
DATA_nivel_41:
	defb 000h,000h,000h,020h,002h,000h,000h,000h,000h,000h,005h,022h,022h,022h,052h,000h	; ab00  ... ......."""R.
	defb 000h,025h,022h,042h,072h,022h,022h,022h,022h,022h,054h,044h,024h,000h,050h,000h	; ab10  .%"Br"""""TD$.P.
	defb 000h,025h,000h,002h,040h,000h,000h,000h,000h,000h,025h,022h,027h,000h,050h,000h	; ab20  .%..@.....%"'.P.
	defb 000h,005h,027h,022h,082h,022h,022h,022h,022h,022h,028h,022h,020h,000h,025h,000h	; ab30  ..'"."""""(" .%.
	defb 000h,025h,000h,020h,002h,000h,000h,020h,040h,020h,020h,022h,066h,066h,025h,000h	; ab40  .%. ... @  "ff%.
	defb 000h,005h,022h,025h,022h,000h,022h,025h,025h,025h,020h,022h,022h,022h,022h,000h	; ab50  .."%"."%%% """".
	defb 000h,025h,022h,025h,022h,022h,022h,045h,025h,025h,000h,000h,022h,082h,040h,000h	; ab60  .%"%"""E%%..".@.
	defb 000h,000h,022h,025h,020h,052h,033h,033h,033h,035h,033h,003h,022h,022h,052h,000h	; ab70  .."% R33353.""R.
	defb 000h,025h,000h,025h,002h,022h,002h,020h,045h,025h,000h,002h,000h,000h,052h,000h	; ab80  .%.%.". E%....R.
	defb 000h,025h,022h,025h,022h,022h,052h,022h,005h,007h,052h,002h,022h,052h,052h,000h	; ab90  .%"%""R"..R."RR.
	defb 000h,025h,000h,022h,050h,000h,052h,020h,025h,080h,052h,024h,052h,022h,052h,000h	; aba0  .%."P.R %.R$R"R.
	defb 000h,025h,025h,022h,022h,028h,052h,002h,035h,020h,025h,022h,022h,022h,050h,000h	; abb0  .%%""(R.5 %"""P.
	defb 000h,025h,022h,022h,022h,002h,052h,002h,025h,022h,022h,005h,059h,055h,025h,000h	; abc0  .%""".R.%"".YU%.
	defb 000h,025h,000h,002h,020h,020h,052h,020h,022h,002h,022h,025h,022h,000h,005h,000h	; abd0  .%..  R "."%"...
	defb 000h,025h,052h,022h,005h,002h,020h,005h,000h,000h,022h,052h,072h,002h,052h,000h	; abe0  .%R".. ..."Rr.R.
	defb 000h,005h,052h,020h,022h,022h,022h,025h,022h,022h,022h,052h,020h,020h,050h,000h	; abf0  ..R """%"""R  P.

; ----------------------------------------------------------------------
; DATOS nivel_42: Nivel 42
;   0xac00..0xad00  (256 bytes)
DATA_nivel_42:
	defb 000h,000h,000h,040h,000h,000h,000h,000h,040h,004h,000h,000h,000h,000h,090h,000h	; ac00  ...@....@.......
	defb 000h,035h,033h,003h,033h,033h,033h,033h,053h,030h,033h,033h,033h,033h,053h,000h	; ac10  .53.3333S03333S.
	defb 000h,035h,000h,000h,000h,000h,000h,000h,053h,002h,000h,000h,000h,000h,050h,000h	; ac20  .5......S.....P.
	defb 000h,035h,000h,000h,033h,033h,033h,033h,033h,053h,033h,033h,033h,033h,050h,000h	; ac30  .5..33333S3333P.
	defb 000h,035h,030h,025h,000h,000h,000h,000h,000h,053h,000h,004h,004h,030h,050h,000h	; ac40  .50%.....S...0P.
	defb 000h,035h,030h,035h,035h,033h,033h,033h,003h,050h,030h,080h,030h,035h,050h,000h	; ac50  .5055333.P0.05P.
	defb 000h,035h,030h,035h,005h,040h,040h,000h,003h,000h,033h,033h,033h,035h,033h,000h	; ac60  .505.@@...33353.
	defb 000h,035h,000h,000h,005h,003h,008h,053h,003h,000h,040h,040h,000h,005h,000h,000h	; ac70  .5.....S..@@....
	defb 000h,035h,000h,005h,030h,033h,033h,053h,003h,050h,003h,008h,003h,035h,003h,000h	; ac80  .5..033S.P...5..
	defb 000h,035h,000h,005h,000h,004h,004h,050h,003h,050h,033h,033h,033h,033h,003h,000h	; ac90  .5.....P.P3333..
	defb 000h,035h,000h,035h,035h,080h,030h,050h,033h,033h,000h,004h,004h,000h,002h,000h	; aca0  .5.55.0P33......
	defb 000h,035h,000h,035h,035h,033h,033h,033h,000h,000h,030h,080h,030h,025h,000h,000h	; acb0  .5.55333..0.0%..
	defb 000h,035h,030h,005h,045h,044h,044h,044h,034h,053h,033h,033h,033h,025h,022h,000h	; acc0  .50.EDDD4S333%".
	defb 000h,035h,000h,000h,000h,000h,000h,000h,000h,050h,003h,040h,020h,005h,000h,000h	; acd0  .5.......P.@ ...
	defb 000h,035h,033h,033h,033h,033h,033h,033h,033h,033h,053h,072h,002h,052h,002h,000h	; ace0  .533333333Sr.R..
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,050h,002h,022h,050h,022h,000h	; acf0  ..........P."P".

; ----------------------------------------------------------------------
; DATOS nivel_43: Nivel 43
;   0xad00..0xae00  (256 bytes)
DATA_nivel_43:
	defb 000h,000h,004h,004h,044h,044h,044h,054h,044h,044h,044h,004h,040h,022h,000h,000h	; ad00  ....DDDTDDD.@"..
	defb 000h,025h,028h,020h,000h,000h,000h,050h,022h,022h,022h,022h,002h,000h,052h,000h	; ad10  .%( ...P""""..R.
	defb 000h,025h,020h,022h,022h,022h,022h,050h,022h,002h,000h,000h,002h,052h,050h,000h	; ad20  .% """"P"....RP.
	defb 000h,025h,000h,000h,009h,000h,020h,020h,002h,000h,000h,022h,002h,072h,052h,000h	; ad30  .%....  ...".rR.
	defb 000h,005h,022h,002h,022h,000h,054h,020h,002h,033h,033h,030h,033h,033h,022h,000h	; ad40  ..".".T .33033".
	defb 000h,025h,020h,000h,022h,074h,020h,020h,002h,003h,020h,020h,045h,004h,020h,000h	; ad50  .% ."t  ..  E. .
	defb 000h,025h,024h,042h,000h,000h,020h,020h,002h,027h,025h,020h,045h,022h,022h,000h	; ad60  .%$B..  .'% E"".
	defb 000h,025h,028h,028h,052h,052h,020h,020h,040h,022h,025h,020h,045h,020h,072h,000h	; ad70  .%((RR  @"% E r.
	defb 000h,025h,020h,020h,050h,052h,050h,004h,002h,002h,005h,020h,045h,022h,022h,000h	; ad80  .%  PRP.... E"".
	defb 000h,005h,002h,020h,005h,002h,020h,020h,002h,052h,002h,042h,025h,025h,000h,000h	; ad90  ... ..  .R.B%%..
	defb 000h,025h,020h,000h,002h,050h,024h,020h,002h,052h,000h,050h,022h,052h,004h,000h	; ada0  .% ..P$ .R.P"R..
	defb 000h,025h,048h,002h,042h,052h,022h,020h,044h,050h,002h,052h,002h,000h,050h,000h	; adb0  .%H.BR" DP.R..P.
	defb 000h,025h,020h,000h,020h,000h,020h,000h,020h,020h,052h,052h,022h,022h,050h,000h	; adc0  .% . . .  RR""P.
	defb 000h,005h,002h,000h,000h,002h,020h,022h,000h,005h,002h,052h,022h,022h,050h,000h	; add0  ...... "...R""P.
	defb 000h,005h,040h,002h,052h,020h,040h,020h,005h,005h,002h,052h,022h,022h,050h,000h	; ade0  ..@.R @ ...R""P.
	defb 000h,022h,005h,020h,052h,020h,022h,020h,022h,022h,022h,052h,000h,020h,022h,000h	; adf0  .". R " """R. ".

; ----------------------------------------------------------------------
; DATOS nivel_44: Nivel 44
;   0xae00..0xaf00  (256 bytes)
DATA_nivel_44:
	defb 000h,022h,002h,044h,000h,040h,004h,022h,022h,022h,022h,052h,052h,052h,055h,000h	; ae00  .".D.@.""""RRRU.
	defb 000h,022h,052h,022h,042h,077h,057h,022h,022h,022h,022h,052h,055h,052h,022h,000h	; ae10  ."R"BwW""""RUR".
	defb 000h,022h,052h,022h,042h,022h,052h,004h,044h,004h,054h,052h,052h,052h,055h,000h	; ae20  ."R"B"R.D.TRRRU.
	defb 000h,022h,052h,002h,000h,000h,052h,004h,044h,004h,054h,020h,022h,022h,022h,000h	; ae30  ."R...R.D.T """.
	defb 000h,022h,052h,002h,022h,002h,052h,004h,044h,004h,054h,002h,000h,044h,024h,000h	; ae40  ."R.".R.D.T..D$.
	defb 000h,022h,052h,002h,022h,002h,002h,004h,044h,004h,054h,022h,050h,022h,020h,000h	; ae50  ."R."...D.T"P" .
	defb 000h,022h,050h,002h,022h,002h,052h,004h,022h,002h,054h,024h,052h,072h,020h,000h	; ae60  ."P.".R.".T$Rr .
	defb 000h,008h,052h,002h,072h,002h,052h,002h,020h,000h,052h,022h,050h,022h,020h,000h	; ae70  ..R.r.R. .R"P" .
	defb 000h,022h,050h,002h,000h,000h,052h,022h,000h,020h,052h,002h,025h,002h,022h,000h	; ae80  ."P...R". R.%.".
	defb 000h,022h,052h,022h,002h,000h,052h,002h,020h,000h,052h,052h,022h,000h,022h,000h	; ae90  ."R"..R. .RR".".
	defb 000h,027h,050h,022h,022h,000h,052h,000h,022h,002h,050h,052h,028h,020h,022h,000h	; aea0  .'P"".R.".PR( ".
	defb 000h,044h,052h,022h,002h,002h,052h,000h,000h,000h,050h,022h,022h,000h,022h,000h	; aeb0  .DR"..R...P"".".
	defb 000h,022h,050h,022h,000h,002h,022h,025h,022h,022h,025h,022h,000h,002h,020h,000h	; aec0  ."P".."%""%".. .
	defb 000h,009h,052h,072h,020h,000h,022h,005h,000h,000h,005h,002h,020h,025h,000h,000h	; aed0  ..Rr ."..... %..
	defb 000h,002h,050h,020h,020h,022h,000h,025h,022h,022h,025h,000h,002h,005h,002h,000h	; aee0  ..P  ".%""%.....
	defb 000h,022h,022h,022h,022h,022h,022h,025h,022h,022h,005h,022h,052h,000h,002h,000h	; aef0  .""""""%""."R...

; ----------------------------------------------------------------------
; DATOS nivel_45: Nivel 45
;   0xaf00..0xb000  (256 bytes)
DATA_nivel_45:
	defb 000h,045h,044h,044h,045h,044h,044h,044h,044h,044h,044h,054h,044h,044h,054h,000h	; af00  .EDDEDDDDDDTDDT.
	defb 000h,045h,044h,044h,005h,022h,002h,050h,000h,020h,022h,050h,044h,044h,054h,000h	; af10  .EDD.".P. "PDDT.
	defb 000h,000h,000h,000h,000h,002h,022h,050h,000h,020h,020h,002h,000h,000h,000h,000h	; af20  ......"P.  .....
	defb 000h,000h,020h,002h,000h,022h,020h,050h,000h,020h,002h,002h,022h,002h,000h,000h	; af30  .. .." P. .."...
	defb 000h,000h,022h,022h,000h,020h,070h,050h,000h,020h,000h,020h,022h,022h,000h,000h	; af40  .."". pP. . ""..
	defb 000h,020h,022h,022h,002h,020h,000h,050h,000h,020h,000h,022h,022h,022h,002h,000h	; af50  . "". .P. ."""..
	defb 000h,020h,022h,022h,022h,070h,002h,050h,000h,002h,027h,022h,022h,022h,050h,000h	; af60  . """p.P..'"""P.
	defb 000h,005h,022h,022h,022h,002h,002h,050h,000h,002h,022h,022h,022h,002h,005h,000h	; af70  .."""..P.."""...
	defb 000h,050h,020h,022h,022h,020h,002h,050h,000h,022h,020h,022h,022h,050h,000h,000h	; af80  .P "" .P." ""P..
	defb 000h,002h,005h,022h,002h,022h,000h,050h,000h,020h,002h,022h,002h,005h,002h,000h	; af90  ...".".P. ."....
	defb 000h,009h,040h,000h,040h,000h,000h,005h,005h,000h,000h,000h,040h,000h,008h,000h	; afa0  ..@.@.......@...
	defb 000h,002h,005h,022h,002h,022h,000h,050h,000h,020h,002h,022h,002h,005h,002h,000h	; afb0  ...".".P. ."....
	defb 000h,050h,020h,022h,022h,020h,002h,050h,000h,022h,020h,022h,025h,050h,000h,000h	; afc0  .P "" .P." "%P..
	defb 000h,005h,052h,022h,022h,002h,002h,050h,000h,002h,022h,022h,050h,002h,005h,000h	; afd0  ..R""..P..""P...
	defb 000h,020h,025h,022h,022h,070h,002h,050h,000h,002h,027h,022h,002h,025h,050h,000h	; afe0  . %""p.P..'".%P.
	defb 000h,057h,022h,022h,002h,020h,000h,050h,000h,022h,050h,022h,022h,050h,052h,000h	; aff0  .W"". .P."P""PR.

; ----------------------------------------------------------------------
; DATOS nivel_46: Nivel 46
;   0xb000..0xb100  (256 bytes)
DATA_nivel_46:
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,080h,080h,040h,044h,044h,050h,000h	; b000  ...........@DDP.
	defb 000h,044h,044h,040h,040h,000h,000h,000h,000h,002h,002h,002h,000h,000h,005h,000h	; b010  .DD@@...........
	defb 000h,045h,044h,002h,022h,000h,000h,000h,000h,020h,022h,022h,000h,059h,020h,000h	; b020  .ED.".... "".Y .
	defb 000h,045h,024h,024h,020h,002h,000h,000h,000h,000h,020h,022h,002h,005h,022h,000h	; b030  .E$$ ..... "..".
	defb 000h,045h,042h,002h,022h,022h,000h,000h,000h,000h,022h,082h,002h,050h,020h,000h	; b040  .EB.""...."..P .
	defb 000h,025h,024h,024h,020h,022h,002h,000h,000h,000h,020h,022h,022h,000h,005h,000h	; b050  .%$$ ".... ""...
	defb 000h,045h,042h,002h,022h,022h,022h,002h,000h,000h,022h,022h,000h,000h,050h,000h	; b060  .EB."""...""..P.
	defb 000h,025h,024h,024h,020h,022h,022h,022h,002h,022h,020h,022h,000h,000h,005h,000h	; b070  .%$$ """." "....
	defb 000h,005h,042h,002h,022h,022h,022h,022h,022h,022h,002h,022h,000h,050h,020h,000h	; b080  ..B."""""".".P .
	defb 000h,005h,024h,024h,020h,022h,022h,022h,022h,022h,022h,000h,000h,005h,022h,000h	; b090  ..$$ """"""...".
	defb 000h,005h,042h,002h,022h,022h,022h,022h,022h,022h,022h,000h,050h,020h,020h,000h	; b0a0  ..B.""""""".P  .
	defb 000h,005h,024h,000h,000h,022h,022h,022h,022h,022h,022h,000h,005h,002h,002h,000h	; b0b0  ..$.."""""".....
	defb 000h,005h,002h,000h,000h,020h,022h,022h,022h,022h,002h,050h,020h,020h,020h,000h	; b0c0  ..... """".P   .
	defb 000h,005h,000h,000h,007h,000h,022h,054h,050h,020h,040h,024h,005h,002h,002h,000h	; b0d0  ......"TP @$....
	defb 000h,005h,000h,070h,077h,000h,000h,050h,052h,002h,000h,000h,052h,000h,020h,000h	; b0e0  ...pw..PR...R. .
	defb 000h,005h,000h,077h,077h,007h,000h,050h,052h,000h,000h,000h,000h,050h,002h,000h	; b0f0  ...ww..PR....P..

; ----------------------------------------------------------------------
; DATOS nivel_47: Nivel 47
;   0xb100..0xb200  (256 bytes)
DATA_nivel_47:
	defb 000h,040h,044h,044h,044h,044h,094h,040h,040h,040h,044h,044h,044h,044h,084h,000h	; b100  .@DDDD.@@@DDDD..
	defb 000h,025h,022h,022h,022h,022h,054h,072h,027h,022h,022h,022h,022h,022h,052h,000h	; b110  .%""""Tr'"""""R.
	defb 000h,025h,044h,044h,044h,044h,052h,022h,022h,025h,044h,044h,042h,044h,054h,000h	; b120  .%DDDDR""%DDBDT.
	defb 000h,025h,044h,044h,044h,024h,075h,042h,024h,057h,042h,044h,042h,044h,054h,000h	; b130  .%DDD$uB$WBDBDT.
	defb 000h,025h,022h,022h,022h,024h,025h,044h,044h,052h,042h,044h,042h,044h,054h,000h	; b140  .%"""$%DDRBDBDT.
	defb 000h,045h,044h,044h,044h,022h,025h,044h,044h,052h,022h,044h,042h,044h,054h,000h	; b150  .EDDD"%DDR"DBDT.
	defb 000h,025h,047h,027h,054h,052h,027h,022h,022h,072h,025h,044h,042h,044h,057h,000h	; b160  .%G'TR'""r%DBDW.
	defb 000h,025h,072h,022h,057h,054h,042h,044h,044h,024h,045h,047h,054h,024h,022h,000h	; b170  .%r"WTBDD$EGT$".
	defb 000h,022h,022h,022h,072h,054h,042h,044h,044h,024h,045h,022h,044h,024h,020h,000h	; b180  ."""rTBDD$E"D$ .
	defb 000h,022h,044h,054h,022h,055h,002h,000h,000h,020h,055h,022h,002h,002h,020h,000h	; b190  ."DT"U... U".. .
	defb 000h,002h,007h,007h,022h,005h,000h,000h,000h,000h,052h,002h,024h,004h,027h,000h	; b1a0  ....".....R.$.'.
	defb 000h,002h,004h,054h,002h,005h,000h,007h,007h,007h,052h,020h,004h,040h,020h,000h	; b1b0  ...T......R .@ .
	defb 000h,002h,000h,052h,052h,005h,000h,022h,022h,022h,050h,025h,020h,040h,002h,000h	; b1c0  ...RR.."""P% @..
	defb 000h,020h,022h,022h,050h,024h,002h,022h,022h,022h,022h,025h,022h,044h,052h,000h	; b1d0  . ""P$.""""%"DR.
	defb 000h,000h,000h,000h,050h,020h,052h,000h,000h,070h,022h,025h,000h,022h,022h,000h	; b1e0  ....P R..p"%."".
	defb 000h,007h,000h,052h,050h,022h,052h,000h,000h,020h,022h,005h,025h,000h,070h,000h	; b1f0  ...RP"R.. ".%.p.

; ----------------------------------------------------------------------
; DATOS nivel_48: Nivel 48
;   0xb200..0xb300  (256 bytes)
DATA_nivel_48:
	defb 000h,009h,000h,004h,000h,044h,044h,044h,044h,044h,044h,040h,044h,044h,004h,000h	; b200  .....DDDDDD@DD..
	defb 000h,044h,025h,054h,022h,044h,044h,040h,044h,044h,044h,044h,044h,022h,052h,000h	; b210  .D%T"DD@DDDDD"R.
	defb 000h,054h,042h,025h,000h,000h,000h,000h,000h,000h,000h,022h,042h,044h,054h,000h	; b220  .TB%......."BDT.
	defb 000h,025h,050h,002h,000h,022h,000h,000h,020h,002h,000h,070h,020h,000h,050h,000h	; b230  .%P..".. ..p .P.
	defb 000h,002h,025h,000h,020h,022h,002h,000h,022h,022h,000h,022h,022h,000h,050h,000h	; b240  ..%. "..""."".P.
	defb 000h,050h,002h,000h,022h,022h,022h,020h,022h,022h,002h,020h,020h,000h,052h,000h	; b250  .P..""" "".  .R.
	defb 000h,005h,002h,020h,022h,022h,022h,022h,022h,022h,022h,020h,000h,020h,052h,000h	; b260  ... """"""" . R.
	defb 000h,052h,002h,002h,022h,022h,022h,022h,022h,022h,002h,022h,000h,022h,055h,000h	; b270  .R..""""""."."U.
	defb 000h,052h,002h,072h,022h,022h,022h,022h,022h,022h,002h,002h,020h,052h,052h,000h	; b280  .R.r"""""".. RR.
	defb 000h,050h,002h,000h,022h,022h,022h,022h,022h,022h,000h,000h,002h,005h,050h,000h	; b290  .P..""""""....P.
	defb 000h,005h,002h,020h,022h,002h,022h,022h,020h,022h,000h,020h,050h,000h,050h,000h	; b2a0  ... "."" ". P.P.
	defb 000h,052h,020h,000h,020h,002h,020h,002h,020h,022h,000h,002h,005h,050h,002h,000h	; b2b0  .R . . . "...P..
	defb 000h,002h,005h,002h,002h,002h,000h,000h,020h,020h,050h,020h,000h,000h,052h,000h	; b2c0  ........  P ..R.
	defb 000h,050h,052h,020h,000h,020h,000h,000h,002h,000h,002h,005h,022h,052h,002h,000h	; b2d0  .PR . ......"R..
	defb 000h,005h,022h,020h,000h,000h,002h,000h,002h,000h,020h,050h,000h,050h,022h,000h	; b2e0  .." ...... P.P".
	defb 000h,052h,028h,000h,002h,000h,005h,000h,020h,005h,000h,052h,022h,022h,022h,000h	; b2f0  .R(..... ..R""".

; ----------------------------------------------------------------------
; DATOS nivel_49: Nivel 49
;   0xb300..0xb400  (256 bytes)
DATA_nivel_49:
	defb 000h,000h,000h,000h,000h,000h,000h,009h,000h,000h,000h,000h,000h,000h,000h,000h	; b300  ................
	defb 000h,000h,000h,000h,040h,004h,022h,002h,044h,000h,000h,000h,000h,000h,052h,000h	; b310  ....@.".D.....R.
	defb 000h,035h,020h,022h,002h,020h,020h,022h,000h,022h,022h,022h,030h,025h,052h,000h	; b320  .5 ".  "."""0%R.
	defb 000h,035h,033h,033h,002h,020h,022h,022h,000h,032h,033h,033h,033h,025h,052h,000h	; b330  .533. "".2333%R.
	defb 000h,035h,055h,055h,025h,020h,027h,002h,020h,055h,055h,055h,035h,025h,052h,000h	; b340  .5UU% '. UUU5%R.
	defb 000h,035h,007h,000h,040h,000h,050h,005h,000h,004h,000h,000h,037h,025h,052h,000h	; b350  .5..@.P.....7%R.
	defb 000h,035h,005h,055h,025h,028h,052h,025h,082h,052h,055h,005h,035h,025h,052h,000h	; b360  .5.U%(R%.RU.5%R.
	defb 000h,035h,005h,055h,025h,002h,042h,024h,020h,052h,055h,005h,035h,025h,052h,000h	; b370  .5.U%.B$ RU.5%R.
	defb 000h,035h,000h,000h,025h,020h,000h,000h,002h,052h,000h,000h,030h,025h,052h,000h	; b380  .5..% ...R..0%R.
	defb 000h,035h,055h,055h,002h,020h,000h,000h,002h,020h,055h,055h,035h,025h,052h,000h	; b390  .5UU. ... UU5%R.
	defb 000h,035h,055h,025h,000h,020h,020h,002h,002h,000h,052h,055h,035h,025h,052h,000h	; b3a0  .5U%.  ...RU5%R.
	defb 000h,035h,055h,002h,000h,020h,022h,022h,002h,000h,020h,055h,035h,025h,052h,000h	; b3b0  .5U.. "".. U5%R.
	defb 000h,035h,055h,025h,000h,020h,020h,002h,002h,000h,000h,052h,035h,025h,052h,000h	; b3c0  .5U%.  ....R5%R.
	defb 000h,035h,033h,055h,002h,020h,070h,007h,002h,000h,000h,020h,035h,025h,052h,000h	; b3d0  .53U. p.... 5%R.
	defb 000h,005h,030h,053h,000h,000h,070h,007h,000h,000h,000h,000h,035h,025h,050h,000h	; b3e0  ..0S..p.....5%P.
	defb 000h,052h,000h,000h,000h,020h,005h,050h,002h,000h,000h,000h,000h,025h,022h,000h	; b3f0  .R... .P.....%".

; ----------------------------------------------------------------------
; DATOS nivel_50: Nivel 50
;   0xb400..0xb500  (256 bytes)
DATA_nivel_50:
	defb 000h,045h,044h,044h,044h,044h,055h,055h,055h,055h,055h,055h,002h,090h,020h,000h	; b400  .EDDDDUUUUUU.. .
	defb 000h,005h,000h,000h,007h,007h,007h,000h,000h,020h,002h,005h,002h,052h,002h,000h	; b410  ......... ...R..
	defb 000h,055h,022h,002h,000h,000h,020h,022h,002h,000h,022h,005h,052h,002h,072h,000h	; b420  .U"... "..".R.r.
	defb 000h,005h,025h,022h,000h,000h,022h,022h,022h,000h,022h,005h,002h,052h,072h,000h	; b430  ..%".."""."..Rr.
	defb 000h,005h,050h,022h,002h,020h,020h,022h,002h,002h,022h,005h,052h,002h,052h,000h	; b440  ..P".  "..".R.R.
	defb 000h,045h,000h,025h,002h,022h,002h,022h,020h,022h,000h,070h,000h,052h,002h,000h	; b450  .E.%."." ".p.R..
	defb 000h,005h,004h,050h,022h,022h,022h,077h,022h,022h,020h,027h,050h,002h,052h,000h	; b460  ...P"""w"" 'P.R.
	defb 000h,045h,020h,052h,005h,008h,000h,077h,000h,080h,022h,022h,002h,052h,002h,000h	; b470  .E R...w.."".R..
	defb 000h,005h,004h,050h,022h,022h,022h,077h,022h,022h,020h,027h,050h,002h,052h,000h	; b480  ...P"""w"" 'P.R.
	defb 000h,045h,000h,025h,002h,022h,002h,022h,020h,022h,000h,070h,000h,052h,002h,000h	; b490  .E.%."." ".p.R..
	defb 000h,005h,050h,022h,002h,020h,020h,022h,002h,002h,022h,005h,052h,002h,052h,000h	; b4a0  ..P".  "..".R.R.
	defb 000h,005h,025h,022h,000h,000h,022h,022h,022h,000h,022h,005h,002h,052h,072h,000h	; b4b0  ..%".."""."..Rr.
	defb 000h,055h,022h,002h,000h,000h,020h,022h,002h,000h,022h,005h,052h,002h,052h,000h	; b4c0  .U"... "..".R.R.
	defb 000h,005h,000h,000h,007h,007h,007h,000h,000h,020h,002h,005h,002h,052h,072h,000h	; b4d0  ......... ...Rr.
	defb 000h,045h,044h,044h,044h,044h,055h,055h,055h,055h,055h,055h,002h,000h,022h,000h	; b4e0  .EDDDDUUUUUU..".
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; b4f0  ................

; ----------------------------------------------------------------------
; DATOS nivel_51: Nivel 51
;   0xb500..0xb600  (256 bytes)
DATA_nivel_51:
	defb 000h,000h,000h,020h,020h,000h,000h,000h,002h,052h,000h,000h,000h,000h,000h,000h	; b500  ...  ....R......
	defb 000h,000h,009h,000h,022h,042h,044h,024h,022h,055h,000h,000h,044h,040h,000h,000h	; b510  ...."BD$"U..D@..
	defb 000h,025h,022h,025h,002h,077h,007h,077h,007h,055h,000h,022h,000h,005h,002h,000h	; b520  .%"%.w.w.U."....
	defb 000h,025h,027h,025h,000h,045h,044h,044h,005h,022h,000h,020h,002h,025h,000h,000h	; b530  .%'%.EDD.". .%..
	defb 000h,005h,020h,025h,000h,045h,054h,044h,054h,020h,000h,000h,022h,045h,000h,000h	; b540  .. %.ETDT .."E..
	defb 000h,025h,022h,025h,000h,045h,054h,044h,054h,020h,000h,000h,020h,000h,005h,000h	; b550  .%"%.ETDT .. ...
	defb 000h,025h,027h,025h,000h,045h,054h,044h,054h,000h,002h,000h,000h,052h,004h,000h	; b560  .%'%.ETDT....R..
	defb 000h,025h,000h,000h,022h,022h,022h,002h,050h,000h,022h,022h,022h,022h,052h,000h	; b570  .%..""".P.""""R.
	defb 000h,025h,002h,000h,020h,022h,022h,002h,050h,000h,020h,022h,022h,022h,050h,000h	; b580  .%.. "".P. """P.
	defb 000h,025h,022h,000h,020h,022h,022h,022h,050h,000h,020h,022h,022h,022h,005h,000h	; b590  .%". """P. """..
	defb 000h,025h,022h,002h,022h,022h,022h,022h,050h,000h,022h,022h,022h,027h,005h,000h	; b5a0  .%".""""P."""'..
	defb 000h,025h,000h,000h,022h,020h,022h,022h,052h,000h,082h,002h,002h,020h,052h,000h	; b5b0  .%.." ""R.... R.
	defb 000h,005h,020h,025h,000h,002h,002h,000h,052h,000h,002h,002h,002h,000h,050h,000h	; b5c0  .. %....R.....P.
	defb 000h,025h,020h,020h,025h,050h,058h,002h,052h,000h,002h,000h,050h,002h,052h,000h	; b5d0  .%  %PX.R...P.R.
	defb 000h,025h,020h,025h,020h,005h,002h,052h,052h,000h,002h,052h,000h,052h,052h,000h	; b5e0  .% % ..RR..R.RR.
	defb 000h,025h,020h,020h,025h,050h,050h,002h,052h,000h,002h,002h,025h,052h,052h,000h	; b5f0  .%  %PP.R...%RR.

; ----------------------------------------------------------------------
; DATOS nivel_52: Nivel 52
;   0xb600..0xb700  (256 bytes)
DATA_nivel_52:
	defb 000h,022h,000h,000h,000h,000h,000h,040h,044h,044h,044h,044h,004h,000h,000h,000h	; b600  .".....@DDDD....
	defb 000h,002h,045h,000h,040h,040h,040h,000h,040h,040h,000h,000h,000h,005h,000h,000h	; b610  ..E.@@@.@@......
	defb 000h,050h,000h,022h,002h,002h,002h,002h,002h,002h,022h,022h,045h,002h,000h,000h	; b620  .P."......""E...
	defb 000h,005h,020h,022h,022h,020h,020h,020h,020h,020h,022h,022h,052h,000h,000h,000h	; b630  .. ""     ""R...
	defb 000h,005h,022h,002h,002h,002h,002h,002h,002h,002h,022h,022h,022h,005h,000h,000h	; b640  .."......."""...
	defb 000h,005h,022h,022h,022h,020h,020h,020h,020h,020h,022h,022h,022h,052h,004h,000h	; b650  .."""     """R..
	defb 000h,005h,002h,022h,002h,002h,002h,002h,002h,002h,022h,022h,022h,022h,005h,000h	; b660  ..."......""""..
	defb 000h,005h,002h,022h,002h,020h,020h,020h,020h,020h,000h,009h,000h,020h,050h,000h	; b670  ...".     ... P.
	defb 000h,005h,022h,042h,004h,022h,020h,022h,022h,022h,020h,082h,022h,022h,050h,000h	; b680  .."B." """ .""P.
	defb 000h,025h,002h,000h,020h,000h,000h,000h,000h,002h,050h,020h,022h,020h,050h,000h	; b690  .%.. .....P " P.
	defb 000h,005h,002h,007h,020h,025h,020h,025h,022h,050h,070h,020h,022h,020h,050h,000h	; b6a0  .... % %"Pp " P.
	defb 000h,005h,002h,002h,020h,025h,022h,052h,022h,020h,020h,000h,020h,020h,050h,000h	; b6b0  .... %"R"  .  P.
	defb 000h,005h,002h,020h,005h,000h,020h,022h,025h,027h,020h,022h,020h,020h,050h,000h	; b6c0  ... .. "%' "  P.
	defb 000h,005h,082h,028h,022h,022h,025h,022h,050h,020h,020h,020h,022h,020h,050h,000h	; b6d0  ...(""%"P   " P.
	defb 000h,050h,020h,002h,002h,040h,040h,000h,020h,022h,000h,000h,000h,000h,050h,000h	; b6e0  .P ..@@. "....P.
	defb 000h,000h,005h,000h,000h,002h,000h,052h,000h,020h,022h,022h,022h,020h,050h,000h	; b6f0  .......R. """ P.

; ----------------------------------------------------------------------
; DATOS nivel_53: Nivel 53
;   0xb700..0xb800  (256 bytes)
DATA_nivel_53:
	defb 000h,020h,044h,044h,044h,004h,000h,022h,022h,002h,044h,044h,044h,042h,044h,000h	; b700  . DDD.."".DDDBD.
	defb 000h,020h,005h,000h,000h,020h,022h,000h,000h,020h,000h,000h,050h,002h,050h,000h	; b710  . ... ".. ..P.P.
	defb 000h,020h,022h,022h,052h,002h,070h,000h,022h,022h,025h,022h,022h,002h,050h,000h	; b720  . ""R.p.""%"".P.
	defb 000h,005h,009h,000h,052h,022h,002h,000h,007h,020h,025h,000h,000h,050h,050h,000h	; b730  ....R"... %..PP.
	defb 000h,025h,022h,002h,052h,002h,000h,000h,000h,020h,025h,020h,022h,052h,050h,000h	; b740  .%".R.... % "RP.
	defb 000h,025h,000h,002h,052h,002h,020h,000h,002h,020h,025h,020h,000h,052h,050h,000h	; b750  .%..R. .. % .RP.
	defb 000h,025h,000h,002h,052h,002h,022h,022h,022h,020h,025h,020h,000h,052h,050h,000h	; b760  .%..R.""" % .RP.
	defb 000h,025h,000h,002h,055h,022h,022h,000h,022h,022h,055h,020h,000h,052h,050h,000h	; b770  .%..U"".""U .RP.
	defb 000h,025h,000h,052h,025h,022h,000h,022h,000h,022h,022h,025h,000h,052h,050h,000h	; b780  .%.R%".".""%.RP.
	defb 000h,005h,008h,055h,022h,022h,002h,022h,020h,022h,022h,055h,000h,050h,050h,000h	; b790  ...U""." ""U.PP.
	defb 000h,020h,052h,022h,022h,022h,002h,022h,020h,022h,022h,022h,025h,002h,050h,000h	; b7a0  . R"""." """%.P.
	defb 000h,020h,055h,022h,022h,022h,020h,022h,002h,022h,022h,022h,055h,002h,050h,000h	; b7b0  . U""" "."""U.P.
	defb 000h,020h,005h,002h,004h,022h,002h,022h,020h,022h,040h,000h,052h,002h,050h,000h	; b7c0  . ..."." "@.R.P.
	defb 000h,020h,005h,002h,050h,020h,020h,022h,002h,002h,005h,020h,052h,002h,050h,000h	; b7d0  . ..P  "... R.P.
	defb 000h,020h,005h,052h,000h,000h,000h,000h,000h,000h,000h,025h,050h,002h,050h,000h	; b7e0  . .R.......%P.P.
	defb 000h,022h,005h,020h,022h,002h,000h,000h,000h,025h,022h,002h,050h,022h,050h,000h	; b7f0  .". "....%".P"P.

; ----------------------------------------------------------------------
; DATOS nivel_54: Nivel 54
;   0xb800..0xb900  (256 bytes)
DATA_nivel_54:
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; b800  ................
	defb 000h,022h,022h,022h,002h,055h,055h,055h,055h,055h,035h,033h,033h,033h,033h,000h	; b810  .""".UUUUU53333.
	defb 000h,022h,022h,000h,050h,055h,055h,055h,055h,055h,000h,000h,000h,000h,000h,000h	; b820  ."".PUUUUU......
	defb 000h,022h,002h,020h,022h,032h,032h,032h,032h,032h,032h,005h,000h,000h,050h,000h	; b830  .". "222222...P.
	defb 000h,022h,000h,023h,022h,022h,023h,025h,023h,023h,023h,023h,005h,000h,055h,000h	; b840  .".#""#%####..U.
	defb 000h,002h,030h,023h,002h,032h,052h,035h,032h,032h,032h,032h,052h,050h,055h,000h	; b850  ..0#.2R52222RPU.
	defb 000h,000h,033h,023h,022h,022h,055h,025h,023h,023h,023h,023h,023h,055h,055h,000h	; b860  ..3#""U%#####UU.
	defb 000h,030h,033h,033h,023h,052h,055h,005h,000h,080h,080h,080h,054h,055h,055h,000h	; b870  .033#RU.....TUU.
	defb 000h,070h,077h,077h,007h,055h,055h,025h,022h,022h,022h,022h,020h,050h,055h,000h	; b880  .pww.UU%"""" PU.
	defb 000h,030h,033h,033h,002h,052h,055h,005h,022h,057h,005h,090h,040h,025h,055h,000h	; b890  .033.RU."W..@%U.
	defb 000h,000h,000h,030h,033h,033h,055h,025h,022h,002h,055h,020h,002h,002h,052h,000h	; b8a0  ...033U%".U ..R.
	defb 000h,025h,000h,000h,000h,000h,050h,000h,000h,000h,022h,022h,022h,020h,020h,000h	; b8b0  .%....P..."""  .
	defb 000h,005h,022h,022h,022h,022h,022h,042h,044h,044h,044h,044h,024h,002h,000h,000h	; b8c0  .."""""BDDDD$...
	defb 000h,050h,044h,044h,044h,044h,044h,022h,022h,022h,022h,022h,022h,020h,000h,000h	; b8d0  .PDDDDD"""""" ..
	defb 000h,002h,000h,000h,040h,044h,045h,044h,044h,044h,044h,044h,044h,007h,052h,000h	; b8e0  ....@DEDDDDDD.R.
	defb 000h,022h,022h,022h,002h,000h,040h,044h,044h,044h,044h,044h,044h,050h,002h,000h	; b8f0  ."""..@DDDDDDP..

; ----------------------------------------------------------------------
; DATOS nivel_55: Nivel 55
;   0xb900..0xba00  (256 bytes)
DATA_nivel_55:
	defb 000h,000h,000h,022h,000h,004h,004h,000h,040h,044h,000h,000h,000h,000h,000h,000h	; b900  ..."....@D......
	defb 000h,035h,024h,077h,025h,050h,052h,022h,002h,000h,000h,000h,000h,000h,000h,000h	; b910  .5$w%PR"........
	defb 000h,035h,002h,002h,002h,022h,052h,022h,020h,000h,022h,002h,000h,000h,000h,000h	; b920  .5..."R" .".....
	defb 000h,035h,022h,002h,023h,002h,052h,002h,022h,022h,072h,022h,002h,020h,000h,000h	; b930  .5".#.R.""r". ..
	defb 000h,035h,022h,022h,033h,023h,052h,022h,020h,022h,022h,022h,022h,022h,002h,000h	; b940  .5""3#R" """""..
	defb 000h,035h,045h,000h,000h,000h,052h,028h,002h,020h,022h,075h,075h,075h,000h,000h	; b950  .5E...R(. "uuu..
	defb 000h,035h,005h,040h,022h,040h,020h,025h,000h,020h,022h,050h,050h,050h,000h,000h	; b960  .5.@"@ %. "PPP..
	defb 000h,035h,005h,005h,052h,002h,092h,025h,000h,002h,020h,022h,022h,022h,052h,000h	; b970  .5..R..%.. """R.
	defb 000h,035h,005h,005h,002h,052h,053h,022h,020h,000h,000h,040h,044h,044h,050h,000h	; b980  .5...RS" ..@DDP.
	defb 000h,035h,005h,045h,052h,002h,053h,002h,002h,000h,000h,005h,000h,000h,025h,000h	; b990  .5.ER.S.......%.
	defb 000h,035h,005h,005h,072h,052h,053h,002h,020h,000h,000h,050h,000h,050h,022h,000h	; b9a0  .5..rRS. ..P.P".
	defb 000h,035h,033h,045h,002h,035h,053h,022h,022h,002h,000h,000h,005h,020h,022h,000h	; b9b0  .53E.5S"".... ".
	defb 000h,005h,030h,005h,033h,003h,050h,000h,022h,020h,000h,000h,050h,020h,022h,000h	; b9c0  ..0.3.P." ..P ".
	defb 000h,050h,000h,053h,000h,000h,053h,022h,000h,002h,002h,000h,025h,005h,022h,000h	; b9d0  .P.S..S"....%.".
	defb 000h,000h,005h,030h,035h,033h,050h,020h,022h,022h,020h,050h,022h,052h,020h,000h	; b9e0  ...053P "" P"R .
	defb 000h,050h,000h,000h,000h,000h,053h,022h,002h,000h,000h,000h,000h,000h,025h,000h	; b9f0  .P....S"......%.

; ----------------------------------------------------------------------
; DATOS nivel_56: Nivel 56
;   0xba00..0xbb00  (256 bytes)
DATA_nivel_56:
	defb 000h,022h,022h,082h,022h,022h,022h,022h,022h,022h,022h,082h,022h,022h,052h,000h	; ba00  ."".""""""".""R.
	defb 000h,092h,042h,004h,040h,040h,005h,000h,000h,045h,040h,000h,044h,002h,052h,000h	; ba10  ..B.@@...E@.D.R.
	defb 000h,052h,052h,002h,002h,000h,005h,052h,002h,005h,000h,002h,052h,052h,052h,000h	; ba20  .RR....R....RRR.
	defb 000h,052h,054h,022h,020h,005h,000h,050h,000h,000h,025h,020h,052h,054h,052h,000h	; ba30  .RT" ..P..% RTR.
	defb 000h,052h,022h,022h,020h,022h,022h,005h,025h,022h,022h,020h,022h,052h,052h,000h	; ba40  .R"" "".%"" "RR.
	defb 000h,052h,022h,020h,020h,000h,025h,052h,022h,005h,020h,020h,020h,052h,052h,000h	; ba50  .R"  .%R".   RR.
	defb 000h,052h,002h,050h,020h,022h,000h,052h,002h,020h,022h,050h,000h,052h,052h,000h	; ba60  .R.P ".R. "P.RR.
	defb 000h,050h,000h,027h,000h,000h,022h,050h,020h,002h,000h,020h,007h,050h,050h,000h	; ba70  .P.'.."P .. .PP.
	defb 000h,005h,002h,022h,000h,000h,020h,052h,022h,000h,000h,020h,002h,002h,005h,000h	; ba80  ...".. R".. ....
	defb 000h,025h,002h,022h,020h,022h,020h,052h,022h,020h,022h,020h,002h,022h,005h,000h	; ba90  .%." " R" " ."..
	defb 000h,025h,002h,020h,020h,002h,022h,052h,022h,002h,022h,020h,000h,022h,005h,000h	; baa0  .%.  ."R"." ."..
	defb 000h,052h,020h,050h,020h,020h,022h,050h,020h,022h,020h,050h,020h,020h,005h,000h	; bab0  .R P  "P " P  ..
	defb 000h,052h,022h,020h,000h,022h,002h,005h,005h,022h,002h,020h,020h,052h,022h,000h	; bac0  .R" ."...".  R".
	defb 000h,050h,002h,020h,020h,027h,050h,020h,050h,020h,027h,020h,000h,052h,020h,000h	; bad0  .P.  'P P ' .R .
	defb 000h,052h,020h,022h,000h,000h,005h,022h,002h,005h,000h,000h,022h,050h,022h,000h	; bae0  .R "..."...."P".
	defb 000h,022h,022h,022h,022h,020h,025h,022h,022h,025h,020h,022h,022h,022h,022h,000h	; baf0  ."""" %""% """".

; ----------------------------------------------------------------------
; DATOS nivel_57: Nivel 57
;   0xbb00..0xbc00  (256 bytes)
DATA_nivel_57:
	defb 000h,022h,022h,002h,044h,044h,000h,000h,044h,044h,044h,044h,044h,000h,000h,000h	; bb00  ."".DD..DDDDD...
	defb 000h,022h,040h,050h,000h,000h,022h,002h,000h,000h,040h,000h,000h,022h,052h,000h	; bb10  ."@P.."...@.."R.
	defb 000h,022h,005h,000h,022h,002h,027h,007h,000h,000h,005h,004h,000h,027h,057h,000h	; bb20  ."..".'......'W.
	defb 000h,000h,005h,005h,002h,000h,004h,002h,000h,000h,045h,040h,040h,000h,052h,000h	; bb30  ..........E@@.R.
	defb 000h,005h,000h,005h,000h,000h,020h,052h,000h,050h,002h,000h,004h,000h,052h,000h	; bb40  ...... R.P....R.
	defb 000h,052h,000h,050h,022h,002h,002h,052h,000h,050h,022h,000h,000h,020h,052h,000h	; bb50  .R.P"..R.P".. R.
	defb 000h,022h,022h,022h,022h,022h,002h,052h,000h,025h,022h,002h,002h,022h,052h,000h	; bb60  .""""".R.%".."R.
	defb 000h,022h,022h,052h,022h,040h,000h,052h,000h,025h,022h,020h,020h,022h,052h,000h	; bb70  .""R"@.R.%"  "R.
	defb 000h,002h,040h,050h,040h,000h,005h,052h,050h,022h,002h,002h,022h,022h,052h,000h	; bb80  ..@P@..RP"..""R.
	defb 000h,050h,083h,059h,080h,003h,005h,052h,050h,022h,020h,020h,022h,022h,050h,000h	; bb90  .P.Y...RP"  ""P.
	defb 000h,005h,023h,002h,022h,000h,005h,022h,025h,002h,002h,022h,022h,022h,050h,000h	; bba0  ..#.".."%.."""P.
	defb 000h,058h,073h,000h,020h,033h,025h,022h,025h,020h,020h,022h,022h,022h,050h,000h	; bbb0  .Xs. 3%"%  """P.
	defb 000h,022h,022h,044h,024h,022h,025h,022h,072h,002h,022h,022h,022h,002h,050h,000h	; bbc0  .""D$"%"r.""".P.
	defb 000h,022h,002h,022h,022h,000h,022h,022h,020h,027h,022h,022h,000h,050h,022h,000h	; bbd0  .".""."" '"".P".
	defb 000h,002h,000h,000h,000h,040h,004h,000h,000h,022h,002h,000h,025h,022h,022h,000h	; bbe0  .....@..."..%"".
	defb 000h,022h,022h,022h,022h,000h,020h,005h,000h,000h,050h,022h,022h,022h,022h,000h	; bbf0  ."""". ...P"""".

; ----------------------------------------------------------------------
; DATOS nivel_58: Nivel 58
;   0xbc00..0xbd00  (256 bytes)
DATA_nivel_58:
	defb 000h,045h,044h,000h,000h,000h,000h,044h,004h,000h,000h,000h,000h,000h,000h,000h	; bc00  .ED....D........
	defb 000h,005h,000h,022h,040h,050h,052h,000h,052h,022h,022h,022h,022h,052h,020h,000h	; bc10  ..."@PR.R""""R .
	defb 000h,025h,020h,022h,002h,000h,000h,022h,050h,002h,000h,000h,000h,022h,005h,000h	; bc20  .% "..."P...."..
	defb 000h,045h,044h,002h,022h,002h,022h,002h,052h,052h,022h,022h,022h,020h,052h,000h	; bc30  .ED.".".RR""" R.
	defb 000h,025h,020h,000h,022h,022h,022h,020h,052h,052h,000h,040h,024h,000h,052h,000h	; bc40  .% .""" RR.@$.R.
	defb 000h,045h,070h,004h,000h,022h,002h,022h,002h,020h,022h,000h,025h,000h,050h,000h	; bc50  .Ep..".". ".%.P.
	defb 000h,025h,020h,000h,000h,022h,020h,022h,050h,002h,020h,025h,022h,042h,050h,000h	; bc60  .% .." "P. %"BP.
	defb 000h,005h,070h,000h,020h,002h,022h,022h,050h,022h,020h,005h,000h,002h,022h,000h	; bc70  ..p. .""P" ...".
	defb 000h,025h,020h,020h,022h,020h,002h,002h,005h,020h,025h,022h,052h,020h,022h,000h	; bc80  .%  " ... %"R ".
	defb 000h,005h,000h,022h,002h,022h,000h,050h,002h,002h,045h,000h,052h,020h,000h,000h	; bc90  ...".".P..E.R ..
	defb 000h,025h,020h,027h,020h,002h,000h,025h,002h,028h,000h,072h,050h,000h,052h,000h	; bca0  .% ' ..%.(.rP.R.
	defb 000h,005h,022h,002h,022h,042h,054h,022h,000h,082h,020h,007h,000h,025h,052h,000h	; bcb0  .."."BT".. ..%R.
	defb 000h,005h,022h,022h,027h,020h,022h,002h,000h,020h,020h,007h,020h,022h,050h,000h	; bcc0  ..""' "..  . "P.
	defb 000h,005h,022h,022h,002h,000h,000h,090h,000h,002h,020h,002h,022h,000h,050h,000h	; bcd0  ..""...... .".P.
	defb 000h,025h,020h,022h,020h,027h,027h,050h,020h,020h,000h,022h,002h,002h,050h,000h	; bce0  .% " ''P  ."..P.
	defb 000h,005h,000h,000h,000h,000h,000h,005h,002h,000h,002h,000h,000h,000h,025h,000h	; bcf0  ..............%.

; ----------------------------------------------------------------------
; DATOS nivel_59: Nivel 59
;   0xbd00..0xbe00  (256 bytes)
DATA_nivel_59:
	defb 000h,000h,090h,000h,060h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; bd00  ....`...........
	defb 000h,000h,082h,062h,006h,040h,044h,044h,044h,000h,000h,000h,000h,000h,000h,000h	; bd10  ...b.@DDD.......
	defb 000h,020h,020h,066h,000h,050h,055h,055h,055h,005h,000h,000h,000h,000h,000h,000h	; bd20  .  f.PUUU.......
	defb 000h,002h,020h,006h,000h,025h,022h,022h,022h,055h,055h,000h,000h,000h,000h,000h	; bd30  .. ..%"""UU.....
	defb 000h,062h,062h,006h,050h,022h,044h,044h,045h,025h,055h,005h,000h,000h,000h,000h	; bd40  .bb.P"DDE%U.....
	defb 000h,062h,002h,000h,025h,042h,055h,055h,005h,050h,025h,045h,044h,044h,050h,000h	; bd50  .b..%BUU.P%EDDP.
	defb 000h,062h,002h,000h,025h,054h,000h,000h,000h,005h,000h,002h,000h,000h,002h,000h	; bd60  .b..%T..........
	defb 000h,062h,002h,050h,042h,005h,000h,055h,000h,050h,000h,004h,022h,022h,022h,000h	; bd70  .b.PB..U.P..""".
	defb 000h,062h,062h,025h,052h,060h,056h,000h,055h,000h,025h,000h,007h,000h,050h,000h	; bd80  .bb%R`V.U.%...P.
	defb 000h,062h,022h,022h,054h,020h,050h,004h,020h,000h,055h,002h,070h,000h,005h,000h	; bd90  .b""T P. .U.p...
	defb 000h,062h,066h,042h,005h,020h,022h,050h,000h,022h,050h,020h,000h,057h,022h,000h	; bda0  .bfB. "P."P .W".
	defb 000h,000h,004h,052h,044h,002h,040h,020h,056h,000h,002h,045h,002h,000h,000h,000h	; bdb0  ...RD.@ V..E....
	defb 000h,022h,050h,044h,025h,000h,005h,022h,052h,022h,025h,005h,025h,000h,000h,000h	; bdc0  ."PD%.."R"%.%...
	defb 000h,050h,022h,050h,020h,005h,020h,005h,050h,006h,050h,002h,045h,042h,000h,000h	; bdd0  .P"P . .P.P.EB..
	defb 000h,000h,055h,002h,002h,052h,022h,020h,002h,050h,000h,025h,000h,025h,040h,000h	; bde0  ..U..R" .P.%.%@.
	defb 000h,007h,000h,022h,052h,052h,000h,022h,022h,052h,000h,050h,052h,000h,002h,000h	; bdf0  ..."RR.""R.PR...

; ----------------------------------------------------------------------
; DATOS nivel_60: Nivel 60
;   0xbe00..0xbf00  (256 bytes)
DATA_nivel_60:
	defb 000h,009h,000h,000h,070h,000h,000h,000h,000h,000h,070h,000h,000h,000h,000h,000h	; be00  ....p.....p.....
	defb 000h,025h,022h,022h,024h,044h,044h,044h,044h,044h,024h,024h,022h,022h,035h,000h	; be10  .%""$DDDDD$$""5.
	defb 000h,025h,022h,022h,022h,022h,022h,022h,022h,022h,025h,022h,022h,022h,035h,000h	; be20  .%""""""""%"""5.
	defb 000h,025h,022h,022h,004h,055h,055h,055h,055h,055h,055h,045h,022h,022h,035h,000h	; be30  .%"".UUUUUUE""5.
	defb 000h,025h,022h,022h,028h,025h,022h,042h,022h,022h,025h,072h,024h,022h,035h,000h	; be40  .%""(%"B""%r$"5.
	defb 000h,025h,022h,072h,022h,025h,042h,044h,044h,022h,025h,032h,047h,022h,035h,000h	; be50  .%"r"%BDD"%2G"5.
	defb 000h,025h,022h,027h,075h,025h,042h,022h,042h,022h,025h,022h,073h,024h,035h,000h	; be60  .%"'u%B"B"%"s$5.
	defb 000h,025h,072h,022h,025h,024h,042h,002h,042h,022h,025h,022h,032h,027h,035h,000h	; be70  .%r"%$B.B"%"2'5.
	defb 000h,025h,027h,022h,075h,025h,042h,042h,042h,022h,055h,055h,065h,027h,035h,000h	; be80  .%'"u%BBB"UUe'5.
	defb 000h,045h,022h,022h,022h,045h,047h,074h,044h,047h,025h,022h,022h,024h,035h,000h	; be90  .E"""EGtDG%""$5.
	defb 000h,025h,024h,022h,022h,025h,042h,004h,044h,022h,025h,022h,042h,022h,035h,000h	; bea0  .%$""%B.D"%"B"5.
	defb 000h,005h,000h,000h,000h,025h,002h,000h,000h,022h,004h,000h,000h,000h,035h,000h	; beb0  .....%..."....5.
	defb 000h,005h,000h,000h,000h,025h,022h,072h,022h,022h,005h,000h,000h,000h,035h,000h	; bec0  .....%"r""....5.
	defb 000h,005h,000h,045h,004h,005h,022h,070h,020h,002h,005h,044h,005h,000h,035h,000h	; bed0  ...E.."p ..D..5.
	defb 000h,055h,050h,044h,040h,005h,000h,072h,002h,000h,045h,040h,004h,055h,035h,000h	; bee0  .UPD@..r..E@.U5.
	defb 000h,000h,000h,045h,044h,044h,044h,044h,044h,044h,044h,044h,005h,000h,030h,000h	; bef0  ...EDDDDDDDD..0.

; ----------------------------------------------------------------------
; DATOS nivel_61: El nivel de la demostracion; en la partida no sale
;   0xbf00..0xc000  (256 bytes)
DATA_nivel_61:
	defb 000h,009h,082h,088h,028h,000h,000h,007h,000h,070h,000h,000h,000h,000h,000h,000h	; bf00  ....(....p......
	defb 000h,022h,042h,044h,024h,025h,022h,022h,022h,022h,062h,022h,022h,002h,000h,000h	; bf10  ."BD$%""""b""...
	defb 000h,000h,002h,000h,020h,025h,000h,000h,004h,000h,060h,000h,004h,040h,000h,000h	; bf20  .... %....`..@..
	defb 000h,000h,007h,000h,020h,025h,025h,022h,026h,022h,072h,022h,020h,002h,022h,000h	; bf30  .... %%"&"r" .".
	defb 000h,022h,002h,000h,020h,025h,025h,027h,026h,022h,022h,027h,002h,022h,020h,000h	; bf40  .".. %%'&""'." .
	defb 000h,055h,000h,000h,020h,025h,025h,020h,006h,000h,020h,072h,022h,020h,002h,000h	; bf50  .U.. %% .. r" ..
	defb 000h,055h,000h,000h,050h,025h,025h,022h,006h,000h,000h,022h,027h,002h,022h,000h	; bf60  .U..P%%"..."'.".
	defb 000h,055h,000h,000h,000h,000h,025h,000h,006h,000h,000h,020h,072h,022h,020h,000h	; bf70  .U....%.... r" .
	defb 000h,022h,002h,000h,020h,022h,025h,000h,006h,000h,000h,000h,022h,027h,002h,000h	; bf80  .".. "%....."'..
	defb 000h,033h,033h,033h,033h,033h,022h,026h,022h,022h,022h,005h,020h,072h,022h,000h	; bf90  .33333"&""". r".
	defb 000h,000h,000h,000h,000h,000h,000h,026h,057h,002h,000h,005h,000h,022h,020h,000h	; bfa0  .......&W...." .
	defb 000h,007h,000h,000h,000h,000h,052h,026h,000h,002h,000h,005h,000h,000h,000h,000h	; bfb0  ......R&........
	defb 000h,022h,022h,022h,022h,052h,022h,022h,033h,022h,022h,022h,022h,025h,052h,000h	; bfc0  .""""R""3""""%R.
	defb 000h,000h,000h,000h,000h,050h,000h,000h,000h,000h,000h,002h,000h,020h,050h,000h	; bfd0  .....P....... P.
	defb 000h,007h,000h,000h,000h,050h,000h,000h,015h,005h,070h,022h,022h,072h,050h,000h	; bfe0  .....P....p""rP.
	defb 000h,022h,022h,022h,022h,022h,022h,022h,022h,022h,022h,022h,022h,012h,025h,000h	; bff0  ."""""""""""".%.
