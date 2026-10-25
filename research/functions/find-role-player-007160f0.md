# `007160F0` — zawodnik przeciwnej strony po rekordzie rejestru

Data: 2026-10-26. Źródło: dekompilacja (373 B).

```text
bits = u8[match + side*0x18E3 + 0x91E2 + slot + 0x5B4]     # 005B57C0
if bits & 4 == 0: return 0
idx  = i32[match + side*0x18E3 + 0x97A1 + slot*4]          # 005B58E0
target = idx < 0 ? 0 : registry_base + idx*0x6E
base = match + 0x4796 + (side == 0 ? 0x22D8 : 0)           # przeciwna strona
dla 20 zawodników:
    slot >= 0 i *(u32*)(player+0x69) == target:
        jeśli bits & 0x10:
            side_idx = (side == 0)
            gated = (u32[match + side_idx*0x18E3 + 0xAA5D] & 0x10000000) != 0
                    lub i8[match + side_idx + 0xAF] > 1
            jeśli gated i i8[param+0x106] != 0: return 0
            jeśli 006C38F0(candidate) != 006C38C0(candidate):
                jeśli (006C38F0 & 0x40) == 0 i i8[param+0x106] != 0: return 0
        return player
return 0
```

Port: [find_role_player.odin](../src/sim/match/find_role_player.odin),
[check_find_role_player](../tools/check_find_role_player/main.odin) —
**6/6**, `make find-role-player`.

Granice: `registry_base` wstrzykiwane (rejestr `DAT_00ae23bc` żyje poza areną);
`registry_base` nie jest zgadywane.

Pokrycie callees pętli: **20/50 (40%)**.
