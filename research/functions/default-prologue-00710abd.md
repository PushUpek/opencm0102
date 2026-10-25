# Prolog defaultu `00710ABD..00711046`

Data: 2026-10-26. Źródło: dekompilacja `007109F0` (default) + disassembly.

## Reguła

```text
if mode == 4:
    cell = 4
    lane = side == 0 ? 11 : 0
else:
    (cell, lane) = 006C2BE0(match, player)
    cell = (u8)00715F50(player, cell)          # z RNG(0x15) w środku
if (side == 0 and lane < player.y) or (side == 1 and player.y < lane):
    distance_bits = 006F09B0(player.x, player.y, cell, lane)
count = 006CB700(match, player.y, side, 0)
```

Następna instrukcja oryginału to `cm_goal_predicate` (`00711046`) — jawna
granica portu.

## Port

[default_prologue.odin](../src/sim/match/default_prologue.odin),
[check_default_prologue](../tools/check_default_prologue/main.odin) — **5/5**,
`make default-prologue`.

## Granice

- `tactic_cell_resolve` / `role_adjust` / `count_ahead` muszą dostać arenę
  z meczem pod offsetem 0 (model jak w pozostałych portach);
- RNG (`00715F50`) wstrzykiwany;
- `cm_goal_predicate`, `cm_minimum_distance`, `cm_spatial_preparation`,
  `cm_keeper_lookup`, `cm_score_context` **nie są jeszcze wołane** — to
  kolejny krok integracji (mają własne, sprawdzone porty w `src/sim/geometry`).

## Następny krok

Zbudować wejścia `Goal_Input`, `[20]Distance_Candidate`, `Keeper_Lookup_Input`
i `Score_Context_Input` z areny i spiąć je w prologu; granica przesunie się
z `00711046` na blok score (`0071133F`).
