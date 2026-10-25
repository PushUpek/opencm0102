# Zastosowanie pętli graczy 006CD770 (T12)

Data: 2026-10-25. Źródło: `006CD770` + `007160D0`.

## Efekt

`apply_player_loop(arena, loop)` dla każdego `moved[i]`:

- `player = PLAYERS + i*446`;
- `player+0x2B += value[i]` przez `player_busy_add` (signed byte, wrap);
- zły offset → `ok=false`, bez dalszych zapisów.

Test: `tools/check_apply_player_loop` — **3/3** (jeden, dwa skrajne sloty
1 i 39, brak ruchów).

## Granice

- Brak oracle; to zastosowanie wyboru z `ball_player_loop`/`_rng`.
- `007160D0` to tylko to dodawanie; reszta `006CD770` pozostaje poza.
