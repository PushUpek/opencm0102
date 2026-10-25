# Dispatcher 007109F0 — stan 2, gałąź bez wyboru (T11)

Data: 2026-10-25. Źródło: dekompilacja case 2 `00710B86` i mapa
[dispatcher-007109f0-map.md](dispatcher-007109f0-map.md).

## Przeniesione

- wejście tylko dla `match+8EB2 == 2`, stan konsumowany;
- bez wyboru (`cm_choice_caller(...,'6') == 0`):
  - `lane = ball_y + 1` (side != 1) albo `ball_y - 1` (side == 1),
    przycięte do 0..11;
  - `rng(4)` (site `0x710C14` gdy `ball_x == 0`, inaczej `0x710C22`);
  - `cell = draw` gdy `ball_x == 0`, inaczej `8 - draw`;
  - `status = 0x36`, granica `006FA250`.

Gałąź `choice_found` jest jawnym `Unported`.

Test: `tools/check_dispatch_case2` — **25/25** (zły stan, choice unported,
20 seedów, `ball_x=0`, clamp lane).

## Granice

- Brak oracle; test `lane/cell` i kolejności RNG.
- `006FA250`, commit i kolejka poza portem.
