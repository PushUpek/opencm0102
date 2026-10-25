# Pętla graczy `006CD770` z RNG (T12)

Data: 2026-10-25. Źródło: dekompilacja `006CD770` (`param_6 != 0`).

## Kolejność

Dla 40 slotów:

- `slot < 0` lub `player+0x105 != 0` → pomiń bez losowania;
- `rng(3) != 0` → pomiń;
- `rng(3) == 0` → `rng(2)` i `moved[i] = true`, `value[i] = draw`.

Maks. 80 losowań. `random.Draw_Trace` ma limit 8 rekordów, więc port
raportuje tylko `draws` (bez tracenia poprawności).

Test: `tools/check_ball_player_loop_rng` — **20/20 seedów**, porównanie z
niezależnym `r.bounded` i tym samym wejściem (flagi 105 co 5. slot).

## Granice

- Brak oracle; test kolejności, nie zgodności z oryginałem.
- `007160D0` nie jest wołane; port tylko wybiera wywołania.
