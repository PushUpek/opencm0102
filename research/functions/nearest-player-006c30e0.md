# `006C30E0` — najbliższy zawodnik strony

Data: 2026-10-26. Źródło: dekompilacja (2 011 B; 20 rozwiniiętych bloków).

```text
base = 0x4796 + side*0x22D8
best = 5000.0; best_player = 0
dla 20 zawodników (krok 0x1BE):
    slot < 0 -> pomiń
    role_query(match, player) == 1 -> pomiń
    param_4 == 0 i i8[player+0x2B] >= 2 -> pomiń
    d = cm_distance(player, target_x, target_y)
    d == 0.0 -> zwróć tego zawodnika
    d < best -> best = d; best_player = player
zwróć best_player (0 gdy brak)
```

Port: [nearest_player.odin](../src/sim/match/nearest_player.odin) —
`nearest_side_player`; [check_nearest_player](../tools/check_nearest_player/main.odin)
**6/6**, `make nearest-player`.

Uwaga: `cm_distance` = sportowane `table_distance` (`dy*9+dx`).

Pokrycie callees pętli: **23/50 (46%)**.
