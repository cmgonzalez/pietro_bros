/*
	This file is part of Pietro Bros.

	Pietro Bros is free software: you can redistribute it and/or modify
	it under the terms of the GNU General Public License as published by
	the Free Software Foundation, either version 3 of the License, or
	(at your option) any later version.

	Pietro Bros is distributed in the hope that it will be useful,
	but WITHOUT ANY WARRANTY; without even the implied warranty of
	MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the
	GNU General Public License for more details.

	You should have received a copy of the GNU General Public License
	along with Pietro Bros.  If not, see <http://www.gnu.org/licenses/>.
*/
#ifndef NIRVANAP_H
#define NIRVANAP_H

#include <intrinsic.h>
#include <z80.h>

/*
 * NIRVANA+ adapter header for Pietro Bros.
 *
 * The engine is built separately with Pasmo (lib/nirvana+/nirvana+.asm)
 * configured for 19 rows, then loaded as a binary blob at 56323.
 * This header routes all API calls to the small z88dk/sdcc_iy wrappers
 * in src/asm/nirvana_pasmo.asm instead of the z88dk native engine.
 */

#define NIRVANAP_TOTAL_ROWS 19
#define NIRVANA_MAX_ROWS    19

/* ----------------------------------------------------------------
 * Engine control
 * ---------------------------------------------------------------- */

extern void NIRVANAP_start(void);
extern void NIRVANAP_stop(void);

#define NIRVANAP_halt() intrinsic_halt()

/* ----------------------------------------------------------------
 * ISR hook used by the game to chain game_tick()
 * ---------------------------------------------------------------- */

extern unsigned char NIRVANAP_ISR_HOOK[3];

/* ----------------------------------------------------------------
 * Bicolor tile routines
 * ---------------------------------------------------------------- */

extern void NIRVANAP_drawT(unsigned char tile, unsigned char lin, unsigned char col);
extern void NIRVANAP_drawT_callee(unsigned char tile, unsigned char lin, unsigned char col) __z88dk_callee;
#define NIRVANAP_drawT(a,b,c) NIRVANAP_drawT_callee(a,b,c)

extern void NIRVANAP_drawT_raw(unsigned char tile, unsigned char lin, unsigned char col);
extern void NIRVANAP_drawT_raw_callee(unsigned char tile, unsigned char lin, unsigned char col) __z88dk_callee;
#define NIRVANAP_drawT_raw(a,b,c) NIRVANAP_drawT_raw_callee(a,b,c)

extern void NIRVANAP_fillT(unsigned char attr, unsigned char lin, unsigned char col);
extern void NIRVANAP_fillT_callee(unsigned char attr, unsigned char lin, unsigned char col) __z88dk_callee;
#define NIRVANAP_fillT(a,b,c) NIRVANAP_fillT_callee(a,b,c)

extern void NIRVANAP_fillT_raw(unsigned char attr, unsigned char lin, unsigned char col);
extern void NIRVANAP_fillT_raw_callee(unsigned char attr, unsigned char lin, unsigned char col) __z88dk_callee;
#define NIRVANAP_fillT_raw(a,b,c) NIRVANAP_fillT_raw_callee(a,b,c)

extern void NIRVANAP_printC(unsigned char ch, void *attrs, unsigned char lin, unsigned char col);
extern void NIRVANAP_printC_callee(unsigned char ch, void *attrs, unsigned char lin, unsigned char col) __z88dk_callee;
#define NIRVANAP_printC(a,b,c,d) NIRVANAP_printC_callee(a,b,c,d)

extern void NIRVANAP_paintC(void *attrs, unsigned char lin, unsigned char col);
extern void NIRVANAP_paintC_callee(void *attrs, unsigned char lin, unsigned char col) __z88dk_callee;
#define NIRVANAP_paintC(a,b,c) NIRVANAP_paintC_callee(a,b,c)

extern void NIRVANAP_readC(void *attrs, unsigned char lin, unsigned char col);
extern void NIRVANAP_readC_callee(void *attrs, unsigned char lin, unsigned char col) __z88dk_callee;
#define NIRVANAP_readC(a,b,c) NIRVANAP_readC_callee(a,b,c)

extern void NIRVANAP_fillC(unsigned char attr, unsigned char lin, unsigned char col);
extern void NIRVANAP_fillC_callee(unsigned char attr, unsigned char lin, unsigned char col) __z88dk_callee;
#define NIRVANAP_fillC(a,b,c) NIRVANAP_fillC_callee(a,b,c)

extern void NIRVANAP_spriteT(unsigned char sprite, unsigned char tile, unsigned char lin, unsigned char col);
extern void NIRVANAP_spriteT_callee(unsigned char sprite, unsigned char tile, unsigned char lin, unsigned char col) __z88dk_callee;
#define NIRVANAP_spriteT(a,b,c,d) NIRVANAP_spriteT_callee(a,b,c,d)

/* ----------------------------------------------------------------
 * Reconfigurable tables (self-modifying operands inside the engine)
 * ---------------------------------------------------------------- */

extern unsigned char NIRVANAP_TILE_IMAGES[];
extern unsigned char NIRVANAP_CHAR_TABLE[];

#define NIRVANAP_tiles(addr) z80_wpoke(NIRVANAP_TILE_IMAGES, (unsigned int)(addr))
#define NIRVANAP_chars(addr) z80_wpoke(NIRVANAP_CHAR_TABLE,  (unsigned int)(addr))

/* ----------------------------------------------------------------
 * Coordinate helpers
 * ---------------------------------------------------------------- */

#define ROW2LIN(row)            (((row)+1)<<3)
#define LIN2ROW_UP(lin)         (((lin)>>3)-1)
#define LIN2ROW_DOWN(lin)       (((lin)-1)>>3)

#endif
