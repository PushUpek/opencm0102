# Jitter pozycji piłki 006CD770 (T12)

Data: 2026-10-25. Źródło: dekompilacja `006CD770`.

## Zakres

`ball_jitter` przenosi część losową:

- `param5 == 0` i `x` poza 2..6 oraz `rng(4) != 0`:
  - `x` wymuszony na `-1` (x<2) albo `9` (x>6);
  - `y = old_y - draw1 + draw2`.
- inaczej pętla:
  - `x = old_x - drawA + drawB`;
  - `y = old_y - drawC + drawD`;
  - `param5 == 0` → jedno przejście;
  - inaczej powtarzaj, aż `y` w 0..11 (limit 4 iteracji w porcie).

Losowania są **wejściem** w kolejności; port nie tyka RNG.

Test: `tools/check_ball_jitter` — **5/5** (brak jittera, wymuszony x=-1/x=9,
jedno przejście, pętla y=12→11).

## Złożenie z ustawieniem

`ball_after_action_jitter` podstawia wynik jittera do `ball_after_action`:
- brak jittera → in-play, strona czyszczona przez ball-out;
- `x<2` → `x=-1`, czyli **poza 0..8**, stąd ball-out daje state 2/side 1
  (nie state 3, bo to gałąź `y<0`);
- pętla `y=12→11` → z powrotem in-play.

Test: `tools/check_ball_jitter_place` — **3/3**.

## Granice

- Brak oracle; testy syntetyczne.
- `param3` wpływa tylko na zakres losowań w oryginale; tutaj wartości są
  już przycięte.
- Pętla 40 zawodników, `007160D0`, `006F0970`, `0070C040`/`0070A910` i
  `006CD490` pozostają poza tym fragmentem.
