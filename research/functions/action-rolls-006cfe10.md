# `006CFE10` — nagłówek `cm_action_entry` (losowania urazu)

Data: 2026-10-26. Źródło: dekompilacja.

```text
local_16[0] = -1; local_16[1] = 0xFF; risk[0] = risk[1] = 4.0
roll():
    limit = rng(0x66)
    value = i8(rng(limit))
    jeśli value > 0x32 oraz rng(3) != 0:
        limit = rng(0x4C)
        value = i8(rng(limit))
    return value
local_16[2] = roll(); local_16[3] = roll()
```

Zagnieżdżony `rng(limit)` jest osobnym losowaniem (bound = wynik
`rng(0x66)`); `rng(0)` zwraca 0 bez zużycia.

Port: [action_rolls.odin](../src/sim/match/action_rolls.odin) —
`action_rolls`; [check_action_rolls](../tools/check_action_rolls/main.odin)
**4/4**, `make action-rolls`.

Granica: gałąź kontuzji/rekonwalescencji po losowaniach
(`DAT_00b63D28`, `player+0x69`, `0062EC00/EE0/F70`) **nie** jest sportowana —
to ta sama granica, którą raportuje `match_step` (`006CFE10`).
