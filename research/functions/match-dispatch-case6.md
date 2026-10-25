# Dispatcher 007109F0 — stan 6, gałąź fallback (T11)

Data: 2026-10-25. Źródło: mapa [dispatcher-007109f0-map.md](dispatcher-007109f0-map.md),
case 6 `00710E14`.

## Przeniesione

- wejście tylko dla `match+8EB2 == 6`, stan konsumowany;
- **fallback** (nie near-goal, brak wyboru):
  - `cell = 4`;
  - `lane = 0x8EAF - 2` (side 0) albo `0x8EB0 + 2`;
  - `status = 0x37`, granica `006FA250`.

## Unported

- gałąź near-goal (`1 < P[0x102] < 7` i `D < 3.1`): `rng(trunc(P+0xA1+20))`,
  `00700BD0`, `rng(100)` i skok do `00713CBE`;
- gałąź `choice_found` (`Q < 2000`).

Test: `tools/check_dispatch_case6` — **6/6** (zły stan, near-goal unported,
choice unported, side 0/1, lane graniczny). Brak RNG w fallbacku.

## Granice

- Brak oracle; `006FA250`, commit i kolejka poza portem.
