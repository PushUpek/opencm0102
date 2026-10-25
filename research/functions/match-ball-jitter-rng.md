# Jitter 006CD770 z prawdziwym RNG (T12)

Data: 2026-10-25. Źródło: dekompilacja `006CD770` + `0090CFC0`.

## Kolejność losowań

Gałąź wymuszona (`param5==0`, `x` poza 2..6):

1. `rng(4)`; jeśli 0 → przejdź do pętli;
2. `rng(param3+1)` — y1;
3. `rng(param3+1)` — y2;
4. `x` = -1/9, `y = old_y - y1 + y2`.

Pętla:

1. `rng(param3+1)` x2 → `x = old_x - x1 + x2`;
2. `rng(param3+1)` x2 → `y = old_y - y1 + y2`;
3. `param5==0` → stop; inaczej powtarzaj, aż `y` w 0..11.

Port: `src/sim/match/ball_jitter_rng.odin`, `r.bounded_traced` z site'ami
`0x6CD82A/83F/850/870/881/892/8A3`. Limit 8 iteracji.

Test: `tools/check_ball_jitter_rng` — **20/20 seedów**, porównanie z ręcznym
odtworzeniem kolejności `r.bounded`. To test kolejności, nie oracle.

## Granice

- Brak oracle; 20 seedów na tabeli `build/random-table.bin`.
- Limit 8 iteracji jest bezpiecznikiem portu; oryginał nie ma jawnego limitu.
- `param3` wpływa na zakres losowań; reszta `006CD770` pozostaje poza.
