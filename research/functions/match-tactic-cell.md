# Komórka taktyki `006C2BE0` (T11)

Data: 2026-10-25. Źródło: dekompilacja `006C2BE0`.

## Reguła

`tactic_cell(grid, ball_x, ball_y, slot, c_var9)`:

- `x = clamp(ball_x, 0..8)`, `y = clamp(ball_y, 0..11)`;
- `index = (x + (cVar9 + slot*2)*9 + y) * 0x0C`;
- `low = grid[index] & 0xF`, `high = grid[index] >> 4`;
- poza zakresem → `ok=false`.

Siatka, `slot` i `cVar9` są wejściem; port nie zgaduje, która strona/aktywność.

Test: `tools/check_tactic_cell` — **3/3** (środek, clamp, poza zakresem).

## Granice

- Brak oracle; to odczyt nibbli.
- `006C2BE0` nadal wymaga `cVar9` (strefa/strona), `00717410` i kolejnych gałęzi.
