# `00713FC0` — `local_221` i brama `+0x9766`

Data: 2026-10-26. Źródło: dekompilacja.

```text
role = 006C38C0(match, player)
effort =
    role & 0x200 == 0                       -> 0x10
    role & 0x200 != 0 i role & 8 != 0       -> 0x12
    role & 0x200 != 0 i role & 8 == 0
        i role & 4 != 0                     -> 0x14
    inaczej                                 -> 0

flags = u32[match + side*0x18E3 + 0x9766]
jeśli flags & 0x1000 == 0:
    bits = 005B5270(...)
    bits & 0x800000 != 0 -> ścieżka C7, inaczej E2
inaczej:
    i8[match + side + 6] != 0 -> C7, inaczej E2
```

`C7` to gałąź `LAB_007146c7` (`rng(effort)`), `E2` to blok korekt `y`
(`LAB_007146e2`). Oba bloki pozostają poza tym portem.

Port: [selection_effort.odin](../src/sim/match/selection_effort.odin) —
`selection_effort`; [check_selection_effort](../tools/check_selection_effort/main.odin)
**5/5**, `make selection-effort`.

Uwaga na offset bitu `0x800000`: `tactic_bits` czyta od
`side*0x18E3+0xAA6D+slot*8`, więc bit 23 to bajt `+2` (`0x80`).
