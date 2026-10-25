# `006D0F80` — najlepszy zawodnik po ocenie

Data: 2026-10-26. Źródło: dekompilacja + disassembly (280 B).

```text
columns = (u8[match+0x4792][0x4D] & 0xF) + 11
dla obu stron (baza 0x4796 / 0x6A6E, krok 0x1BE, columns wpisów):
    kandydat gdy slot >= 0 LUB i8[+0x20] != -1
    float = trunc(i16[+0x35] * 0.001)                 # 0.001 @0x0096A350
    score = u8[+6]*0x23 + i16[+0x35]
          + (u8[+0x10] + u8[+0x0C]*2)*0x7D + u8[+3]*0x32   # i16 (wrap)
    zamień gdy pierwszy LUB (score większy I poprzedni float <= (i16)float)
jeśli best: match[0x477A] = *(u32*)(*(u32*)(best+0x69))
```

Port: [best_player.odin](../src/sim/match/best_player.odin) —
`best_player_score`; [check_best_player](../tools/check_best_player/main.odin)
**8/8**, `make best-player`.

Granice: `match+0x4792` musi być wskaźnikiem areny; `best+0x69` poza areną
→ `stored_ok=false` (oryginał dereferencjonowałby wskaźnik). Arytmetyka
oceny jest 16-bitowa, zgodnie z `short` w oryginale.

Pokrycie callees pętli: **19/50 (38%)**.
