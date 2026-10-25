# Pierwsza gałąź 007103E0 — decyzja (T11, zależność)

Data: 2026-10-25. Źródło: dekompilacja `007103E0`.

## Przeniesiony fragment

Pierwsza gałąź po `player != match.carrier` i `role & 1 == 0`:

1. `f = player+4D`;
2. `draw41 = rng(0x41)`, `draw10 = rng(10)`;
3. jeśli `f*0.0078125 + draw10 <= draw41`:
   - dla każdego z `count` linków `player+1AE[i]`:
     - `006BCE20(match, link, player.x, player.y)` (port: `candidate_eligible`);
     - jeśli prawda i `field104*field107 <= rng(900)+50`, wywołaj `00714D40(link)`;
   - ustaw `player+198 = 0x67`;
   - zakończ gałąź.

`dispatch_first_branch` w `src/sim/match/dispatch_first.odin` przyjmuje **już
wylosowane** `draw_41`, `draw_10`, `draw_900[i]` i zwraca `entered`, `marked`
oraz `moved[i]`. Nie woła `cm_role_query` ani `00714D40` — to jawne wejścia
i skutki, nie atrapy.

Test: `tools/check_dispatch_first` — **8/8** (carrier, rola, próg RNG,
bramka iloczynu, busy, flaga 108/10A, tactical bit).

## Granice

- Brak oracle; testy syntetyczne.
- `cm_role_query`, `006BCE20` flag lookup i `00714D40` pozostają poza tym
  fragmentem; `candidate_eligible` jest osobnym portem.
- To pierwsza z wielu gałęzi `007103E0`; dispatcher `007109F0` nadal otwarty.
