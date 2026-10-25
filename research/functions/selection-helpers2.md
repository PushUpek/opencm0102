# Pomocniki `00713FC0`

Data: 2026-10-26. Źródło: dekompilacja.

## `006C4130` — offset względem tercji

```text
jeśli player == match[0xF582]: 0
side == 1: i8[match+0x8EB0] - y
inaczej:   y - i8[match+0x8EAF]
```

## `006CD5F0` — relacja do skrajnego zawodnika własnej strony

```text
side != 0: p = match[0xF592]; p ? i8[p+0x103] <= y : y > -2
side == 0: p = match[0xF58E]; p ? y <= i8[p+0x103] : y < 13
```

## `006F5B80` — krok pionowy

```text
side != 1: y > 0 ? y-1 ; side == 1: y < 11 ? y+1
param != 0: 006F46B0(player, x, match[0x8EAF]-1 / match[0x8EB0]+1)
inaczej:    006F09F0(player, x, y, -1) — granica
```

Port: [selection_helpers2.odin](../src/sim/match/selection_helpers2.odin) —
`goal_side_offset`, `coarse_relation`, `step_vertical`.
[check_selection_helpers2](../tools/check_selection_helpers2/main.odin) —
**8/8**, `make selection-helpers2`.

Granica: `0x006F09F0` w `step_vertical` (wariant bez siatki).
