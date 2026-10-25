# Bramki celu podania `00700420` (T12)

Data: 2026-10-25. Źródło: dekompilacja `00700420`.

## Przeniesione

`pass_target_gate`:

- `busy > 1` lub `role_query & 0xFFFF != 1` → odrzucone;
- side 1 i `y < target_y` → status **1**;
- side 0 i `target_y < y` → status **1**;
- side 1: `x` poza 2..6 lub `y < 10`, albo `y > 11` → status **3**;
- side 0: `x` poza 2..6 lub `y < 0` albo `y > 1` → status **3**;
- inaczej `proceed = true` (do `00713D90`).

Statusy odpowiadają `param_5` w oryginale; `0` oznacza dalszą pracę.

Test: `tools/check_pass_target` — **8/8** (busy, rola, side 0/1, x/y, proceed).

## Granice

- Brak RNG, tabeli dystansu, `00713D90` i `00713CBE`.
- To bramka wejściowa, nie pełny wybór celu podania.
