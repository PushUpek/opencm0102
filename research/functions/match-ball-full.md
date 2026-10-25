# Pełny modelowany ciąg 006CD770 (T12)

Data: 2026-10-25. Źródło: dekompilacja `006CD770` + `006CD490`.

## Kolejność

`ball_full_action`:

1. opcjonalne `carrier_release` (jeśli `carrier_present`);
2. `ball_jitter` → nowe `x/y`;
3. `apply_ball_place` → `x/y/side/state/angle` i liczniki;
4. `apply_ball_out` → stan po wyjściu, czyszczenie strony/nosiciela;
5. `ball_player_loop` → wybór 40 zawodników (bez `007160D0`).

Test: `tools/check_ball_full` — **3/3** (carrier release + in-play,
wymuszony `x=-1` → state 2/side 1, pętla graczy przekazana).

## Granice

- Brak oracle; to **modelowany** ciąg, nie pełny `006CD770`.
- RNG nie jest wołane: jitter/`rng(4)`/`rng(3)`/`rng(2)` są wejściami.
- `007160D0`, `0070C040`/`0070A910`, `006F0970` w środku pętli i
  `006CD490` są reprezentowane przez porty cząstkowe lub flagi.
