# `00713FC0` — ścieżka `+0x1AA` (payload)

Data: 2026-10-26. Źródło: dekompilacja.

```text
obj = u32[player+0x1AA]
jeśli obj == 0 -> ogon decyzyjny (00714D40-owe LAB_00714928)
jeśli i8[obj+0x19] == -5 lub -1 -> błąd i zakończenie procesu (fatal)
state = 0x105
tx = i8[obj+0x102]; ty = i8[obj+0x103]
jeśli i8[player+0x10A] == 0 -> powrót do ogona
outside = 006CB930(side == 0, ty)      # port: own_third(flag, ty)
jeśli outside lub bit4 lub rng(0x15) <= f32[obj+0xAD] -> 006F09F0(tx, ty)
inaczej:
    side 0 i ty > 0  -> ty -= 1
    side 1 i ty < 11 -> ty += 1
    tx < 3  -> tx += 1
    tx >= 6 -> tx -= 1
    -> 006F09F0(tx, ty)
```

Port: [selection_payload.odin](../src/sim/match/selection_payload.odin) —
`selection_payload`; [check_selection_payload](../tools/check_selection_payload/main.odin)
**8/8**, `make selection-payload`.

Granice: `006F09F0`; ścieżki błędne (`-5`/`-1`) zwracają `fatal`, nie kończą
procesu. `own_third` wołane jest z flagą `(side == 0)`, tak jak w oryginale.
