# Bramka cVar9 `006C2BE0` (T11)

Data: 2026-10-25. Źródło: dekompilacja `006C2BE0`.

## Reguła

`tactic_side_flag`:

- `match_side == (player_side == 0)` → **0**;
- ta sama strona → **1**;
- drugi/carrier po tej samej stronie → **1**;
- player_side 0: `1 < x < 7` i `9 < y < 12` → **1** gdy `+8EA9 != -1`, inaczej 0;
- player_side != 0: `1 < x < 7` i `0 <= y < 2` → **1** gdy `+8EA9 != -1`;
- inaczej **0**.

Test: `tools/check_tactic_side` — **7/7** (strony, strefy, `-1`).

## Granice

- Brak oracle; to bramka wyboru połówki siatki, nie cała `006C2BE0`.
- `00717410`, modyfikacje nibbli i `006BB9A0` poza portem.
