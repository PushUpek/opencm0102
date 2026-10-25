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

## Granice

- Brak oracle; to podzbiór, nie pełny `006CD770`.
- Jitter, `006F0970`, pętla zawodników, `0070C040`/`0070A910` i `006CD490`
  są jawnymi granicami. Kąt jest wejściem tabeli — oryginalna tabela
  `0x00B67C30` nie jest jeszcze przeniesiona.
