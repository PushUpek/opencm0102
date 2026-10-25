# `006D4A20` — poziom trudności

Data: 2026-10-26. Źródło: dekompilacja (322 B).

Bramka: `match+0xF5B6 != 0`, pierwszy `i32` rekordu `!= -1`, `match+0x4792 != 0`
z niezerowym `+0x14`, oraz globalne porównanie `005C6710` (wstrzykiwane jako
`global_allows`).

```text
l4 = i8(match[0xF601]) + i8(match[0xF5CB])
l3 = i8(match[0xF602]) + i8(match[0xF5CC])
level = i8(i16(match[0xF5BA]) / 1000)
l4: 0 -> +1 ; 1 -> -1 ; >=3 -> -2
l3: <3 -> +1 ; <6 -> 0 ; >=6 -> -1
if level < 4 and rng(500) != 0: level = 4
else if level < 9: clamp 1..10
else if rng(0x19) == 0: clamp 1..10
else: level = 8
0079CE10(global, other_first)
```

Port: [difficulty.odin](../src/sim/match/difficulty.odin) — `difficulty_level`,
granica `0x0079CE10` w wyniku.
[check_difficulty](../tools/check_difficulty/main.odin) — **9/9**,
`make difficulty`.

Pokrycie callees pętli: **17/51 (33%)**.
