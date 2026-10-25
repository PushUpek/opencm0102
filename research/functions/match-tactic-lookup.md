# Złożenie `tactic_side` + `tactic_cell` (T11)

Data: 2026-10-25. Źródło: `006C2BE0`.

## Zakres

`tactic_lookup(grid, input)`:

1. `tactic_side_flag` wybiera `cVar9` (0/1);
2. `tactic_cell` czyta `low/high` z `grid[(x + (cVar9+slot*2)*9 + y)*12]`.

Test: `tools/check_tactic_lookup` — **2/2** (środek, poza zakresem).
Kontrakt: [match-tactic-cell.md](match-tactic-cell.md), [match-tactic-side.md](match-tactic-side.md).

## Granice

- Brak oracle; `00717410` i późniejsze korekty nibbli poza portem.
- Wejście `cell_x/cell_y` jest jawnie podane; port nie zgaduje ball vs target.
