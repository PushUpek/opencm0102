# Dispatcher 007109F0 — stan 4, gałąź bez wyboru (T11)

Data: 2026-10-25. Źródło: mapa [dispatcher-007109f0-map.md](dispatcher-007109f0-map.md),
case 4 `00710C59`, oraz dekompilacja.

## Przeniesione

- wejście tylko dla `match+8EB2 == 4`, stan konsumowany;
- gałąź bez wyboru (`cm_choice_caller(...,'Z') == 0`):
  - `rng(7)` (site `0x710CB4`) → `cell = 7 - draw`;
  - `rng(3)` (site `0x710CCD`/`0x710CDD`) → `lane = draw + 6` dla side 0,
    `5 - draw` dla side != 0;
  - `status = 0x5A`, granica `006FA250`.

Gałąź `choice_found` i warunek `Q < 2000` są jawnym `Unported`.

Test: `tools/check_dispatch_case4` — **23/23** (zły stan, choice unported,
20 seedów, side 1).

## Granice

- Brak oracle; test kolejności RNG i `cell/lane`.
- `006FA250`, commit i kolejka poza portem.
