# Pętla zawodników 006CD770 (T12)

Data: 2026-10-25. Źródło: dekompilacja `006CD770` (`param_6 != 0`).

## Zakres

Dla 40 slotów rosteru:

- `slot < 0` → pomiń;
- `player+0x105 != 0` → pomiń;
- `rng(3) != 0` → pomiń;
- inaczej `moved[i] = true`, `value[i] = rng(2)` (wejście), czyli
  `007160D0(player, value)`.

Port: `src/sim/match/ball_player_loop.odin`. Losowania `draw3`/`draw2` są
wejściem; `007160D0` nie jest wołane.

Test: `tools/check_ball_player_loop` — **4/4** (wszystkie draw3 != 0, jeden
ruch, slot -1, flaga 105).

## Granice

- Brak oracle; to wybór kandydatów, nie efekt `007160D0`.
- Pętla w oryginale iteruje dwie strony po 20 zawodników; indeksy 0..39
  odpowiadają temu samemu rosterowi.
