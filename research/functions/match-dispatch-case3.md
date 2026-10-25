# Dispatcher 007109F0 — stan 3, gałąź bez wyboru (T11)

Data: 2026-10-25. Źródło: mapa [dispatcher-007109f0-map.md](dispatcher-007109f0-map.md),
case 3 `00710AE5`, oraz dekompilacja.

## Przeniesione

- wejście tylko dla `match+8EB2 == 3`;
- stan jest konsumowany (`= 0`);
- gdy `cm_choice_caller(..., '4')` **nie** znajdzie wyboru:
  - `rng(3)` (site `0x710B38`),
  - `cell = 5 - draw`,
  - `lane = 0` dla side 1, inaczej `11`,
  - `status = 0x34`,
  - granica `006FA250`.

## Nieprzeniesione

- gałąź `choice_found` (argumenty wyboru i dalsza część `006FA250`) —
  jawny `Unported`, nie zero;
- `006FA250`, commit i kolejka.

Test: `tools/check_dispatch_case3` — **23/23** (zły stan, choice unported,
20 seedów RNG, side 1). To test kolejności i wyniku `cell/lane`, nie oracle.

## Znaczenie

To pierwszy rzeczywisty slice dispatcherа z mapy, nie cały `007109F0`.
