# Zwolnienie nosiciela 006F0970 (T12, zależność)

Data: 2026-10-25. Źródło: dekompilacja `006F0970`.

## Efekt

Dla `player+0x19E = match`:

- `match+0x4786..4789 = 0` (dword);
- `match+0x8EAE = 0xFF`;
- `match+0xF582..F585 = 0` (dword);
- `match+0x1A7 = 0`;
- `player+0x29..2A = 0` (word);
- `player+0x19C..19D = 0` (word).

Port: `src/sim/match/carrier.odin` (`carrier_release`). Waliduje offset
zawodnika, wskaźnik match i granice areny; zły wskaźnik → `false`, bez zapisu.

Test: `tools/check_carrier_release` — **4/4** (poprawny zapis, wskaźnik poza
bazą, ujemny offset, wskaźnik przy końcu areny).

## Granice

- Brak oracle; test syntetyczny.
- `carrier_release` jest wywoływane na początku `006CD770` i przez ball-out
  (`006CD490`); połączenie z kolejnym krokiem to T12.
