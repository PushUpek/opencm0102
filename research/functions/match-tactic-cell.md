# Komórka taktyki `006C2BE0` (T11)

Data: 2026-10-25 (indeks poprawiony po disassembly).

## Reguła

`tactic_cell(grid, ball_x, ball_y, slot, c_var9)`:

- `x = clamp(ball_x, 0..8)`, `y = clamp(ball_y, 0..11)`;
- **`index = (x + (cVar9 + slot*2)*9) * 0x0C + y`**;
- `low = grid[index] & 0xF`, `high = grid[index] >> 4`;
- poza zakresem → `ok=false`.

Poprzednia wersja miała `(x + k*9 + y) * 0x0C`; disassembly
`006C2D03..006C2D35` (`LEA EAX,[EAX+EAX*2]; LEA EAX,[EBX+EAX*4]; MOV AL,[EAX+EDI]`)
pokazuje mnożenie przez 12 **przed** dodaniem `y`. Checker sprawdzał więc
zły wzór — poprawione.

Test: `tools/check_tactic_cell` — **4/4** (środek, clamp, poza zakresem,
`tactic_bits`).

## `005B5270` — bity roli

`tactic_bits(arena, at, slot)` czyta 8 bajtów od `at + 0x188B + slot*8`
(dwa nachodzące dwordy). Bity używane przez `00716270`/`00716310`
(`0x20000`, `0x80000`, `0x40000000`, `0x80000000`) są w niskim dwordzie.

## Granice

- brak oracle; odczyt nibbli;
- `006C2BE0` nadal wymaga `cVar9`, `00717410`, `00716270`, `00716310`
  i gałęzi `+0x8EB1` — mapa w [dispatcher-007109f0-map.md](dispatcher-007109f0-map.md).
