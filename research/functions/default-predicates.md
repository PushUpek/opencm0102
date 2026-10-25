# Predykaty domyślnej gałęzi dispatcherа

Data: 2026-10-26. Źródło: dekompilacja + disassembly.

| adres | funkcja | reguła |
|---|---|---|
| `006CB910` | `outside_center(x)` | `1` gdy `x <= 1` lub `x >= 7`, inaczej `0` |
| `006CB930` | `own_third(side, y)` | `1` gdy `(side==1 && y<3)` lub `(side==0 && y>8)` |
| `006C4180` | `lane_delta(match, side, y)` | `side==1 ? match[0x8EB0]-y : y-match[0x8EAF]` |
| `00713D90` | `relation_predicate(...)` | patrz niżej |

## `00713D90`

```text
if (x,y) == player[0x102/0x103]: return 1
goal = side == 0 ? 0 : 11
d1 = 006CB6C0(x, y, 4, goal)            # choice_angle, match angle +0x8ED8
d2 = 006CB6C0(x, y, player_x, player_y)
if abs(d1 - d2) >= player[0x10C] + 10: return 0
table_distance = 006F09B0(x, y, player_x, player_y)
path_distance  = 006CC4E0(x, y, 4, goal)
return path_distance >= table_distance
```

Port: [default_predicates.odin](../src/sim/match/default_predicates.odin),
[check_default_predicates](../tools/check_default_predicates/main.odin) —
**8/8**, `make default-predicates`.

## Granice

- `choice_angle` poza zakresem tabeli → `ok=false` (oryginał czyta wskaźnikiem);
- `table_distance` poza 9×12 → `ok=false`;
- predykaty nie są jeszcze wołane — wchodzą w ciało defaultu `00710ABD`.
