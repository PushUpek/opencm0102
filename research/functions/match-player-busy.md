# Busy zawodnika 007160D0 (T12/T15, zależność)

Data: 2026-10-25. Źródło: dekompilacja `007160D0`.

## Efekt

`player+0x2B = player+0x2B + param_1` — arytmetyka **signed byte**,
z zawijaniem (255+1 → 0). Port: `src/sim/match/player.odin`.

Test: `tools/check_player_busy` — **4/4** (3+2=5, 255+1=0, +0, ujemny
offset).

## Granice

- Brak oracle; jeden bajt, jedno dodawanie.
- To skutek wywołania `007160D0` z pętli `006CD770`; sam wybór wywołań jest
  w `ball_player_loop`/`ball_player_loop_rng`.
