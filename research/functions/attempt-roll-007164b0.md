# `007164B0` — losowanie progu (attempt roll)

Data: 2026-10-26. Źródło: dekompilacja + disassembly (224 B).

```text
value  = trunc(pow(f32[+0x1A2], 2.0))        # 2.0 @0x00968950
target = (param_2 != 0 and param_2 == i32[+0x1A6]) ? 8 : 1
code   = param_1 - 1
case 0: bound = 110 - (i8)(u8)value
case 1: bound = trunc(400000.0  / value)     # 0x0096D860
case 2: bound = trunc(2000000.0 / value)     # 0x0096AFF8
case 3: bound = trunc(4000000.0 / value)     # 0x0096D858
case 4: bound = trunc(8000000.0 / value)     # 0x0096D850
default: return 0
return rng(bound) < target
```

Port: [attempt_roll.odin](../src/sim/match/attempt_roll.odin),
[check_attempt_roll](../tools/check_attempt_roll/main.odin) — **6/6**,
`make attempt-roll`.

Granice: `value == 0` przy dzieleniu → `ok=false` (x87 dzieliłby przez zero);
`math.pow` w binary64 zamiast x87 (udokumentowane).

Pokrycie callees pętli: **19/51 (37%)**.
