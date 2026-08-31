; -----------------------------------------------------------------------------
; NIRVANA+ PASMO ADAPTER for Pietro Bros
; -----------------------------------------------------------------------------
; Adapta el motor Nirvana+ compilado con Pasmo para usarlo desde z88dk/sdcc_iy
; con la misma API que la libreria oficial de z88dk.
;
; El motor propiamente dicho se carga como bloque binario independiente
; (nirvana+.bin -> nirvanap.tap) en la direccion fija NIRVANAP_ORG.
; Este adaptador solo contiene los wrappers SDCC -> direcciones fijas del motor.
;
; Configuracion:
;   - TOTAL_ROWS = 19
;   - Wide draw/sprites: NO
;
; Direcciones de entrada del motor Pasmo:
;   NIRVANA_printC  = 56323 ($DC03)
;   NIRVANA_paintC  = 56418 ($DC62)
;   NIRVANA_drawT   = 64262 ($FB06)
;   NIRVANA_fillT   = 64928 ($FDA0)
;   NIRVANA_start   = 65011 ($FDE3)
;   NIRVANA_stop    = 65012 ($FDF4)
;   NIRVANA_fillC   = 65313 ($FF21)
;   NIRVANA_readC   = 65342 ($FF3E)
;
; Direcciones auto-modificables:
;   TILE_IMAGES = 48000
;   CHAR_TABLE  = 15360
;   ISR_HOOK    = 56698 + 328 * TOTAL_ROWS
; -----------------------------------------------------------------------------

; -----------------------------------------------------------------------------
; Constantes del motor para el loader
; -----------------------------------------------------------------------------
SECTION code_user

PUBLIC _NIRVANAP_ORG
PUBLIC _NIRVANAP_LEN

defc _NIRVANAP_ORG = 56323
defc _NIRVANAP_LEN = 9055

; -----------------------------------------------------------------------------
; Simbolos auto-modificables expuestos a C
; -----------------------------------------------------------------------------
; Estas son las direcciones de las INSTRUCCIONES auto-modificables dentro del
; motor Nirvana+, NO las constantes TILE_IMAGES/CHAR_TABLE.
; El codigo C usa z80_wpoke() para modificar los operandos inmediatos.
; - TILE_IMAGES: ld de, TILE_IMAGES esta en $FB1B (64283) dentro de drawT
; - CHAR_TABLE:  ld bc, CHAR_TABLE  esta en $DC14 (56340) dentro de printC
; -----------------------------------------------------------------------------
SECTION code_user

PUBLIC _NIRVANAP_TILE_IMAGES
PUBLIC _NIRVANAP_CHAR_TABLE
PUBLIC _NIRVANAP_ISR_HOOK

defc _NIRVANAP_TILE_IMAGES = 64283  ; $FB1B - direccion de ld de, TILE_IMAGES en drawT
defc _NIRVANAP_CHAR_TABLE  = 56340  ; $DC14 - direccion de ld bc, CHAR_TABLE en printC
defc _NIRVANAP_ISR_HOOK    = 56698 + 328 * 19  ; $F5D2 - ISR hook for 19 rows

; -----------------------------------------------------------------------------
; Wrappers z88dk sdcc_iy -> motor Pasmo
; -----------------------------------------------------------------------------
SECTION code_user

; --- start / stop -----------------------------------------------------------
PUBLIC _NIRVANAP_start
PUBLIC _NIRVANAP_stop

_NIRVANAP_start:
   ; Setup del motor (im2, i=$fe, delay_128k) via la rutina del blob,
   ; luego restaura el vector de render.
   call 64995         ; NIRVANA_start
   di
   ld hl,56454        ; $DC86 = main_engine
   ld (65022),hl      ; $FDFE = operando del 'jp main_engine' en $FDFD
   ei
   ret

_NIRVANAP_stop:
   ; Soft-stop: mantiene IM2/i=$fe y redirige el vector de render a reti.
   ld hl,_nirvanap_softisr
   ld (65022),hl      ; $FDFE
   ret

_nirvanap_softisr:
   ei
   reti

; --- drawT_raw (callee) -----------------------------------------------------
PUBLIC _NIRVANAP_drawT_raw_callee

_NIRVANAP_drawT_raw_callee:
   pop hl
   pop de          ; d = line, e = tile
   ld a,e          ; a = tile
   dec sp
   ex (sp),hl
   ld e,h          ; e = col
   jp 64262

; --- drawT (callee) ---------------------------------------------------------
PUBLIC _NIRVANAP_drawT_callee

_NIRVANAP_drawT_callee:
   pop hl
   pop de          ; d = line, e = tile
   ld a,e          ; a = tile
   dec sp
   ex (sp),hl
   ld e,h          ; e = col
   di
   call 64262
   ei
   ret

; --- drawT_raw (no callee) --------------------------------------------------
PUBLIC _NIRVANAP_drawT_raw

_NIRVANAP_drawT_raw:
   ld hl,2
   add hl,sp
   ld a,(hl)       ; tile
   inc hl
   ld d,(hl)       ; lin
   inc hl
   ld e,(hl)       ; col
   jp 64262

; --- drawT (no callee) ------------------------------------------------------
PUBLIC _NIRVANAP_drawT

_NIRVANAP_drawT:
   ld hl,2
   add hl,sp
   ld a,(hl)       ; tile
   inc hl
   ld d,(hl)       ; lin
   inc hl
   ld e,(hl)       ; col
   di
   call 64262
   ei
   ret

; --- fillT_raw (callee) -----------------------------------------------------
PUBLIC _NIRVANAP_fillT_raw_callee

_NIRVANAP_fillT_raw_callee:
   pop hl
   pop de          ; d = line, e = attr
   ld a,e          ; a = attr
   dec sp
   ex (sp),hl
   ld e,h          ; e = col
   jp 64928

; --- fillT (callee) ---------------------------------------------------------
PUBLIC _NIRVANAP_fillT_callee

_NIRVANAP_fillT_callee:
   pop hl
   pop de          ; d = line, e = attr
   ld a,e          ; a = attr
   dec sp
   ex (sp),hl
   ld e,h          ; e = col
   di
   call 64928
   ei
   ret

; --- fillT_raw (no callee) --------------------------------------------------
PUBLIC _NIRVANAP_fillT_raw

_NIRVANAP_fillT_raw:
   ld hl,2
   add hl,sp
   ld a,(hl)       ; attr
   inc hl
   ld d,(hl)       ; lin
   inc hl
   ld e,(hl)       ; col
   jp 64928

; --- fillT (no callee) ------------------------------------------------------
PUBLIC _NIRVANAP_fillT

_NIRVANAP_fillT:
   ld hl,2
   add hl,sp
   ld a,(hl)       ; attr
   inc hl
   ld d,(hl)       ; lin
   inc hl
   ld e,(hl)       ; col
   di
   call 64928
   ei
   ret

; --- printC (callee) --------------------------------------------------------
PUBLIC _NIRVANAP_printC_callee

_NIRVANAP_printC_callee:
   pop hl
   dec sp
   pop af          ; a = ch
   pop bc          ; bc = attrs
   ex (sp),hl
   ld d,l          ; d = lin
   ld e,h          ; e = col
   jp 56323

; --- printC (no callee) -----------------------------------------------------
PUBLIC _NIRVANAP_printC

_NIRVANAP_printC:
   ld hl,2
   add hl,sp
   ld a,(hl)       ; ch
   inc hl
   ld c,(hl)       ; attrs low
   inc hl
   ld b,(hl)       ; attrs high
   inc hl
   ld d,(hl)       ; lin
   inc hl
   ld e,(hl)       ; col
   jp 56323

; --- paintC (callee) --------------------------------------------------------
PUBLIC _NIRVANAP_paintC_callee

_NIRVANAP_paintC_callee:
   pop hl
   pop bc          ; bc = attrs
   ex (sp),hl
   ld d,l          ; d = lin
   ld e,h          ; e = col
   jp 56418

; --- paintC (no callee) -----------------------------------------------------
PUBLIC _NIRVANAP_paintC

_NIRVANAP_paintC:
   ld hl,2
   add hl,sp
   ld c,(hl)       ; attrs low
   inc hl
   ld b,(hl)       ; attrs high
   inc hl
   ld d,(hl)       ; lin
   inc hl
   ld e,(hl)       ; col
   jp 56418

; --- fillC (callee) ---------------------------------------------------------
PUBLIC _NIRVANAP_fillC_callee

_NIRVANAP_fillC_callee:
   pop hl
   pop de          ; d = lin
   ld c,e          ; c = attr
   dec sp
   ex (sp),hl
   ld e,h          ; e = col
   jp 65313

; --- fillC (no callee) ------------------------------------------------------
PUBLIC _NIRVANAP_fillC

_NIRVANAP_fillC:
   ld hl,2
   add hl,sp
   ld c,(hl)       ; attr
   inc hl
   ld d,(hl)       ; lin
   inc hl
   ld e,(hl)       ; col
   jp 65313

; --- readC (callee) ---------------------------------------------------------
PUBLIC _NIRVANAP_readC_callee

_NIRVANAP_readC_callee:
   pop hl
   pop bc          ; bc = attrs
   ex (sp),hl
   ld d,l          ; d = lin
   ld e,h          ; e = col
   jp 65342

; --- readC (no callee) ------------------------------------------------------
PUBLIC _NIRVANAP_readC

_NIRVANAP_readC:
   ld hl,2
   add hl,sp
   ld c,(hl)       ; attrs low
   inc hl
   ld b,(hl)       ; attrs high
   inc hl
   ld d,(hl)       ; lin
   inc hl
   ld e,(hl)       ; col
   jp 65342

; --- spriteT (callee) -------------------------------------------------------
; El motor Pasmo original no tiene NIRVANA_spriteT. z88dk la implementa
; escribiendo directamente en la tabla de sprites en 56469+sprite*8.
; ----------------------------------------------------------------------------
PUBLIC _NIRVANAP_spriteT_callee

_NIRVANAP_spriteT_callee:
   pop af
   pop hl          ; l = sprite
   pop bc
   push af

   ld a,h          ; a = tile
   ld h,0
   ld d,c          ; d = lin
   ld e,b          ; e = col

   add hl,hl
   add hl,hl
   add hl,hl
   ld bc,56472
   add hl,bc
   ld (hl),a       ; tile
   dec l
   dec l
   ld (hl),d       ; lin
   dec hl
   ld (hl),e       ; col
   ret

; --- spriteT (no callee) ----------------------------------------------------
PUBLIC _NIRVANAP_spriteT

_NIRVANAP_spriteT:
   ld hl,2
   add hl,sp
   ld c,(hl)       ; sprite
   inc hl
   ld a,(hl)       ; tile
   inc hl
   ld d,(hl)       ; lin
   inc hl
   ld e,(hl)       ; col
   ld l,c
   ld h,0

   add hl,hl
   add hl,hl
   add hl,hl
   ld bc,56472
   add hl,bc
   ld (hl),a       ; tile
   dec l
   dec l
   ld (hl),d       ; lin
   dec hl
   ld (hl),e       ; col
   ret
