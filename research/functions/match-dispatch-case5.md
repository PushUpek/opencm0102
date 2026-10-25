# Dispatcher 007109F0 — stan 5 (T11)

Data: 2026-10-25. Źródło: mapa [dispatcher-007109f0-map.md](dispatcher-007109f0-map.md),
case 5 `00710D16`.

## Przeniesione

- wejście tylko dla `match+8EB2 == 5`, stan konsumowany;
- `rng(100)` (site `0x710D38`);
- `draw == 0` → kod **5**, inaczej kod **1**;
- granica `00713CBE` (commit) i `00700BD0` są jawnymi `Unported`.

To najkrótszy przypadek dispatcherа (28 instrukcji); nie ma `FUN_006FA250`
ani zapisu `+0x198`.

Test: `tools/check_dispatch_case5` — **201/201** (zły stan, 200 seedów,
3 przypadki kodu 5, zgodność z `r.bounded`). To test kolejności i kodu,
nie oracle.

## Granice

- `00700BD0` (frame+0x37) i commit `00713CBE` nie są wykonane.
- Brak oracle; `draw_100` jest jawne.
