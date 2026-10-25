# Ustawienie piłki 006CD770 — podzbiór deterministyczny (T12)

Data: 2026-10-25. Źródło: dekompilacja `006CD770`.

## Zakres

`ball_place_deterministic` obsługuje:

- `param_3 = 0` (brak losowego `+8EAA`);
- `param_5 = 1` (brak pętli jittera);
- `param_6 = 0` (brak pętli 40 zawodników / `007160D0`);
- `param_4` już rozwiązane (stała strona, nie `-1`);
- `rng(4)` na `match+8EA9` jest wejściem (`draw_state`).

Efekt:

- `x/y/side/state` zapisane w wyniku;
- kąt: stary przy `dx==dy==0`, inaczej `angle_table[(dy+dx*0x18)*2]`;
- licznik `+8D46+side` += 1; jeśli przeciwny licznik > 0, -= 10.

Test: `tools/check_ball_place` — **5/5** (ten sam punkt, `dx=1`, `dy=1`,
licznik side 0, licznik side 1).

## Zastosowanie w arenie

`apply_ball_place` zapisuje `+8EA7/+8EA8/+8EA9/+8EAA/+8EAB`, kąt
`+8ED8/+8ED9` i liczniki `+8D46/+8D47`. `ball_after_action` dokłada
`apply_ball_out` z `param_1 = side`; przy `state == 0` ball-out czyści
stronę i zwalnia nosiciela, więc wynik może różnić się od zapisu place.

Test: `tools/check_ball_after_action` — **3/3** (in-play czyści stronę,
wyjście górą daje state 3/side 1, aktywny stan nie jest czyszczony).

## Zapis areny

`apply_ball_place_result` zapisuje `x/y/state/extra/side`, kąt i liczniki;
`apply_ball_place` woła go z `extra=0`. Test `tools/check_apply_ball_place`
— **3/3** (pełny zapis z `extra=9`, zły wskaźnik, ujemny offset).

## Granice

- Brak oracle; to podzbiór, nie pełny `006CD770`.
- Jitter, `006F0970`, pętla zawodników, `0070C040`/`0070A910` i `006CD490`
  są jawnymi granicami. Kąt jest wejściem tabeli — oryginalna tabela
  `0x00B67C30` nie jest jeszcze przeniesiona.
