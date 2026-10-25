# `006FA250` — efekt po granicy (T11)

Data: 2026-10-25. Źródło: dekompilacja 3425 B.

## Struktura

- `+0x2B += 1`;
- `006FAD40(this, +0x102, +0x103, param_1, ...)` — granica;
- jeśli sukces i `param_1 != '6'`:
  - znajdź zawodnika przy `+0x103`;
  - `cm_distance(player, 4, lane)` i `rng(int(distance))`;
  - niezerowy roll → commentary `0x1F78`, liczniki `+F5CA`, stan **7**,
    `match+8EAE = (side==0)`, `+F582=0`, return;
  - inaczej `006BB9A0(..., 8)`.
- na końcu: jeśli `param_2+0x2B==0`, `rng(0x50)` vs `+0x105*+0x107`
  → `007103E0(param_2)`.

## Port

- [boundary_reaction](../src/sim/match/boundary_reaction.odin): stan 7, **3/3**;
- [selection_trigger](../src/sim/match/selection_trigger.odin): wejście `007103E0`, **5/5**.

## Granice

- commentary/counters/`006BB9A0` poza portem;
- brak oracle; RNG wstrzykiwany.
- pełny `006FA250` nie jest domknięty.
