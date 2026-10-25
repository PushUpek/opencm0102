# Dispatcher 007109F0 — stan 7, gałąź bez wyboru (T11)

Data: 2026-10-25. Źródło: mapa [dispatcher-007109f0-map.md](dispatcher-007109f0-map.md),
case 7 `00710D64`, oraz dekompilacja.

## Przeniesione

- wejście tylko dla `match+8EB2 == 7`, stan konsumowany;
- gałąź bez wyboru (`cm_choice_caller(...,'7') == 0` lub `Q < 2000`):
  - `cell = 4`;
  - `lane = match+0x8EAF - 2` (side 0) albo `match+0x8EB0 + 2` (side != 0);
  - `status = 0x37`, granica `006FA250`;
  - **bez RNG**.

Gałąź `choice_found` jest jawnym `Unported`.

Test: `tools/check_dispatch_case7` — **6/6** (zły stan, choice unported,
side 0/1, wartości graniczne lane).

## Granice

- Brak oracle; to tylko decyzja `cell/lane/status`.
- `006FA250`, commit i kolejka poza portem.
