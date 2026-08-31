

CSRC = globals.c pietro.c pietro_enemies.c pietro_game.c pietro_player.c pietro_sprite.c pietro_zx.c
ASRC = btiles.asm font.asm src/asm/nirvana_pasmo.asm pietro_ay.asm pietro_ay_res_fx.asm pietro_ay_res_midi.asm pietro_game.asm pietro_sound.asm pietro_zx.asm

OBJS = $(CSRC:.c=.o)
INCL = $(ZCCCFG)/../../include/_DEVELOPMENT/sdcc

OUT = bin/pietro_release.tap
OUTC = bin/pietro_release_zx7.tap

CFLAGS = -SO3 --max-allocs-per-node200000 --opt-code-size
//CFLAGS = -SO3 --max-allocs-per-node10000 --opt-code-size

.PHONY: depend clean

default: $(OUT)

zx7: $(OUTC)
	grep code_compiler_size pietro_bros.map

loader.tap: src_tap/loader.bas
	src_tap/bas2tap.exe -sPietro -a10 src_tap/loader.bas loader.tap > /dev/null

pietro_scr.bin: src_tap/pietro_scr.bin
	cp src_tap/pietro_scr.bin pietro_scr.bin

pietro.font: src_font/pietro.font
	cp src_font/pietro.font pietro.font

$(OUT): $(OBJS) $(ASRC) mmap.inc loader.tap pietro_scr.bin pietro.font nirvana+.bin
	-rm -f $(OUT)
	zcc +zx -vn -m -startup=31 -clib=sdcc_iy $(OBJS) $(ASRC) pietro_loader.asm -o pietro_bros -pragma-include:zpragma.inc
	cp nirvana+.bin nirvanap_final.bin
	z88dk-appmake +zx -b pietro_bros_MCLOAD.bin -o mcload.tap --blockname mcload --org 16384 --noloader
	z88dk-appmake +zx -b pietro_bros_LOADER.bin -o mcloader.tap --org 23296 --noloader --noheader
	z88dk-appmake +zx -b pietro_scr.bin -o pietro_scr.tap --org 16384 --noloader --noheader
	z88dk-appmake +zx -b nirvanap_final.bin -o nirvanap.tap --org 56323 --noloader --noheader
	z88dk-appmake +zx -b pietro_bros_CODE.bin -o pietro.tap --org 23552 --noloader --noheader
	z88dk-appmake +zx -b pietro_bros_BANK_06.bin -o pietro_ay.tap --org 49152 --noloader --noheader
	cat loader.tap mcload.tap mcloader.tap pietro_scr.tap nirvanap.tap pietro.tap pietro_ay.tap > $(OUT)
	grep code_compiler_size pietro_bros.map
	-rm -f *.bin *.tap *.font *.zx7 pietro_bros zcc_proj.lst zcc_opt.def

$(OUTC): $(OBJS) $(ASRC) mmap.inc loader.tap pietro_scr.bin pietro.font nirvana+.bin
	-rm -f $(OUTC)
	zcc +zx -vn -zorg=23552 -startup=31 -clib=sdcc_iy $(OBJS) $(ASRC) pietro_loader.asm -o pietro_bros -pragma-include:zpragma.inc
	cp nirvana+.bin nirvanap_final.bin
	z88dk-zx7 -f pietro_scr.bin
	z88dk-zx7 -f nirvanap_final.bin
	z88dk-zx7 -f pietro_bros_CODE.bin
	z88dk-zx7 -f pietro_bros_BANK_06.bin
	echo PUBLIC LEN_SCREEN, LEN_NIRVANAP, LEN_PIETRO, LEN_BANK_06 > zx7_pietro_sizes.asm
	echo defc LEN_SCREEN = $(shell wc -c < pietro_scr.bin.zx7) >> zx7_pietro_sizes.asm
	echo defc LEN_NIRVANAP = $(shell wc -c < nirvanap_final.bin.zx7) >> zx7_pietro_sizes.asm
	echo defc LEN_PIETRO = $(shell wc -c < pietro_bros_CODE.bin.zx7) >> zx7_pietro_sizes.asm
	echo defc LEN_BANK_06 = $(shell wc -c < pietro_bros_BANK_06.bin.zx7) >> zx7_pietro_sizes.asm
	zcc +zx -vn -zorg=23552 -startup=31 -clib=sdcc_iy -Ca-DPCOMPRESS $(OBJS) $(ASRC) zx7_pietro_sizes.asm pietro_loader.asm -o pietro_bros -pragma-include:zpragma.inc
	z88dk-appmake +zx -b pietro_bros_MCLOAD.bin -o mcload.tap --blockname mcload --org 16384 --noloader
	z88dk-appmake +zx -b pietro_bros_LOADER.bin -o mcloader.tap --org 23296 --noloader --noheader
	z88dk-appmake +zx -b pietro_scr.bin.zx7 -o pietro_scr.tap --org 16384 --noloader --noheader
	z88dk-appmake +zx -b nirvanap_final.bin.zx7 -o nirvanap.tap --org 56323 --noloader --noheader
	z88dk-appmake +zx -b pietro_bros_CODE.bin.zx7 -o pietro.tap --org 23552 --noloader --noheader
	z88dk-appmake +zx -b pietro_bros_BANK_06.bin.zx7 -o pietro_ay.tap --org 49152 --noloader --noheader
	cat loader.tap mcload.tap mcloader.tap pietro_scr.tap nirvanap.tap pietro.tap pietro_ay.tap > $(OUTC)
	grep code_compiler_size pietro_bros.map

.c.o:
	zcc +zx -vn --list -c -clib=sdcc_iy $(CFLAGS) --fsigned-char $<

nirvana+.bin: lib/nirvana+/nirvana+.asm
	printf 'TOTAL_ROWS EQU 19\n\tINCLUDE "lib/nirvana+/nirvana+.asm"\n' > nirvana_pasmo_wrap.asm
	./bin/pasmo.exe --bin nirvana_pasmo_wrap.asm nirvana+.bin

clean:
	-rm -f *.o *.lis *.bin *.tap *.font *.map *.zx7 pietro_bros zcc_proj.lst zcc_opt.def nirvana_pasmo_wrap.asm nirvana+.bin nirvanap_final.bin

depend: $(CSRC)
	makedepend $(INCL) $^

# DO NOT DELETE THIS LINE -- make depend needs it
