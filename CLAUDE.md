# CLAUDE.md — Pietro Bros

Clon de **Mario Bros** para ZX Spectrum 48K/128K/Pentagon, escrito en C (z88dk/SDCC)
sobre el engine gráfico **NIRVANA+** (multicolor bicolor, sprites por ISR).

Leer este archivo antes de tocar código: el juego depende de un timing de ISR
muy estricto y de un modelo de memoria ajustado al límite.

---

## Build

### Requisitos

- **z88dk** en `C:\prisma\bin\z88dk`
- **MSYS2** en `C:\prisma\bin\msys64\usr\bin` (necesario para `make`, `cp`, `cat`, `rm`, etc.)
- `ZCCCFG` debe apuntar a `C:\prisma\bin\z88dk\lib\config`

> No hay `make` en Git Bash pelado; usar los `.bat` o asegurar que MSYS esté en el `PATH`.

### Flujos de compilación

| Flujo | Comando | Output | Uso |
|-------|---------|--------|-----|
| Make incremental (vía MSYS) | `build_tap.bat nolaunch` | `out/pietro_release_YYYYMMDDhhmmss.tap` | desarrollo diario |
| Script legacy monolítico | `zcompile.bat` | `bin/pietro_release.tap` | referencia antigua |
| Versión comprimida ZX7 | `make zx7` | `bin/pietro_release_zx7.tap` | alternativa más compacta |

`build_tap.bat`:
1. Configura `PATH` y `ZCCCFG`.
2. Ejecuta `make` (compilación incremental).
3. Renombra `bin/pietro_release.tap` con timestamp a `out/`.
4. Lanza el emulador (salvo que se pase `nolaunch`).

### Adaptaciones recientes del build

El repo original traía herramientas de macOS (`src_tap/bas2tap` era un binario
`Mach-O`) y referencias a comandos de z88dk antiguos. Para compilar en Windows
con la toolchain actual se hicieron estos cambios:

- `src_tap/bas2tap` → `src_tap/bas2tap.exe` (binario Windows).
- `appmake` → `z88dk-appmake` en `Makefile`.
- `zx7` → `z88dk-zx7` en `Makefile`.
- Creado `build_tap.bat` con timestamp automático, igual que en Super Pietro.

Si aparecen errores de `undefined symbol _foo` al linkear, borrar los `.o`
viejos (`make clean`) y recompilar.

### Presupuesto de memoria (CRÍTICO)

```
CODE org 23552 ...... pietro_bros_CODE.bin (código + datos)
NIRVANA+ en 56323 ... límite duro: CODE no puede pasar de 56322
Banco 6 (128K) ...... AY música/FX en 49152
```

Tras compilar revisar `grep code_compiler_size pietro_bros.map` y el tamaño de
`pietro_bros_CODE.bin`. Si el juego se corrompe al cargar o linkea mal,
probablemente se haya pasado el límite.

---

## Arquitectura

| Archivo | Responsabilidad |
|---------|-----------------|
| `pietro.c` | `main()`, inicialización de video/sound/input, bucle menu→juego |
| `globals.c` / `globals.h` | Todos los globales, tablas por clase, constantes de tiles |
| `pietro_game.c` / `.h` | Game loop, fases, menú, HUD, Hall of Fame, lógica de mapa |
| `pietro_player.c` / `.h` | Input del jugador, física, salto, colisiones, muerte |
| `pietro_enemies.c` / `.h` | Turnos de enemigos, IA por tipo, evolución, freeze |
| `pietro_sprite.c` / `.h` | Movimiento genérico, repintado de fondo, animaciones, balas |
| `pietro_zx.c` / `.h` | Wrappers de impresión y reloj (`zx_clock`, `zx_print_*`) |
| `pietro_sound.c` / `.h` | Efectos de sonido beeper/AY |
| `pietro_ay*.asm` | Reproductor AY, música MIDI, efectos en bank 6 |
| `pietro_game.asm`, `pietro_zx.asm`, `pietro_sound.asm`, `btiles.asm`, `font.asm` | Rutinas críticas en ensamblador |
| `pietro_loader.asm` | Loader en código máquina |

### Modelo gráfico (NIRVANA+)

- Pantalla de juego basada en **celdas de 16×16 px**.
- El ISR de NIRVANA+ dibuja los sprites de la tabla cada frame sincronizado
  con el barrido.
- El juego debe repintar el fondo que deja un sprite al moverse
  (`spr_back_paint`, `spr_back_clr`).
- Tiles estáticos: `NIRVANAP_drawT_*` / `NIRVANAP_fillT_*`.
- NIRVANA+ está configurado para **19 filas** (`NIRVANAP_TOTAL_ROWS 19` en
  `nirvana+.h`). El README original indica que hay que reconstruir la librería
  zx de z88dk con esta configuración para que el tamaño encaje.

### Slots y contexto de sprite

- Tablas paralelas de 8 slots: `class[]`, `state[]`, `state_a[]`, `tile[]`,
  `lin[]`, `col[]`, `colint[]`, `spr_timer[]`, etc.
- `class == 0` = slot libre.
- `SPR_P1 = 7`, `SPR_P2 = 6`.
- Variables scratch compartidas: `s_lin0/s_col0` (posición vieja),
  `s_lin1/s_col1` (nueva), `s_tile0/1`, `tmp/tmp0/tmp1`, `index1`.
  Cualquier llamada intermedia puede pisarlos.

### Timing

- `game_tick()` se engancha al ISR de NIRVANA+ (`NIRVANAP_ISR_HOOK`).
- Incrementa `curr_time` a 50 Hz.
- `zx_clock()` lee `curr_time`; `game_check_time(start, lapse)` compara.

---

## Convenciones de código

- Usar `unsigned char` / `signed char` en lugar de `int` siempre que sea posible.
- Funciones de 1 parámetro marcadas como `__z88dk_fastcall` cuando procede.
- Uso extensivo de macros para bitflags (`BIT_SET/CLR/FLP/CHK` en `macros.h`).
- Las funciones de dibujo NIRVANA+ críticas suelen estar rodeadas de
  `intrinsic_di()` / `intrinsic_ei()` o usar `NIRVANAP_halt()` para
  sincronizarse con el ISR.

---

## Estado actual

### Build

- `build_tap.bat nolaunch` compila correctamente.
- Output de referencia: `out/pietro_release_20260709131326.tap` (~55.8 KB).
- `make zx7` no ha sido probado exhaustivamente tras los cambios de toolchain.

### Bug corregido: reinicio al mostrar el menú

**Causa raíz:** la librería NIRVANA+ de z88dk instalada está compilada para
**18 filas**, mientras que el juego requiere **19 filas**. El ISR hook y el
tamaño del motor nativo no coinciden, lo que provoca corrupción y reinicio al
arrancar el menú.

**Solución aplicada:** integrar el motor NIRVANA+ ensamblado con Pasmo,
igual que en Super Pietro, y evitar que el código C use la librería nativa de
z88dk:

- `lib/nirvana+/nirvana+.asm` — fuente del motor ensamblado con
  `TOTAL_ROWS EQU 19`.
- `bin/pasmo.exe` — ensamblador.
- `src/asm/nirvana_pasmo.asm` — adaptador z88dk/sdcc_iy con direcciones fijas
  para 19 filas (`NIRVANAP_start` en 64995, ISR hook en `$F5D2`, etc.).
- `nirvana+.h` — header local reemplazado para enrutar toda la API
  (`NIRVANAP_drawT`, `NIRVANAP_fillT`, etc.) a los wrappers del adaptador, en
  lugar de incluir `<arch/zx/nirvana+.h>`.
- `Makefile` — ensambla `nirvana+.bin` con Pasmo y lo carga directamente en
  `56323`; se eliminó la inyección del hueco nativo de z88dk.
- `pietro.c` — declaración explícita de `btiles[]` para `NIRVANAP_tiles()`.

El menú principal ya se muestra de forma estable en emulador (ZEsarUX) sin
reinicio.

---

## Notas de compatibilidad

- Originalmente el juego requería reconstruir la librería `zx` de z88dk
  cambiando `__NIRVANAP_TOTAL_ROWS` a 19 y, opcionalmente, deshabilitando
  wide tiles.
- La versión Pentagon requiere cambiar `__SPECTRUM` a 32 en la librería de
  z88dk y recompilar la librería `zx`.
- Con la toolchain actual (z88dk reciente) el juego compila sin esos pasos
  manuales, pero si aparecen corrupciones gráficas o reinicios, revisar que
  la librería NIRVANA+ enlazada coincida con `NIRVANAP_TOTAL_ROWS 19`.
