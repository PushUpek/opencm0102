# Ustawienie piłki z RNG (T12)

Data: 2026-10-25. Źródło: dekompilacja `006CD770`.

## Kolejność

`ball_place_rng`:

1. jeśli `param3 != 0`: `rng(param3+1)` → `+8EAA = value+1`;
   dla `param3 == 0` bez losowania, `+8EAA = 0`;
2. `rng(4)` → `+8EA9` (stan);
3. reszta w `ball_place_deterministic` (x/y, kąt, liczniki).

Site'y: `0x6CD7A0` (extra), `0x6CD7C4` (state). Test:
`tools/check_ball_place_rng` — **20/20 seedów**, porównanie z niezależnym
`r.bounded` w tej samej kolejności.

## Granice

- Brak oracle; test kolejności, nie zgodności z oryginałem.
- `param3==0` nie zużywa losowania; to zachowanie jest pokryte testem.
- Jitter, `006F0970`, pętla graczy i `006CD490` pozostają poza.
