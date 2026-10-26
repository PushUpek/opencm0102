# `00716630` — decyzja końcowego komentarza

Data: 2026-10-26. Źródło: dekompilacja.

```text
jeśli candidate == 0: return 0
u16[match+0x198] = state
jeśli param_1 < 2 lub rng(5) == 0:
    jeśli param_1 >= -1: queue(kod = state, actor[0x2E], side, candidate[0x2E], side)
inaczej:
    jeśli i8[match+0x1A3] < rng(3)+2: queue(jak wyżej)
    inaczej: queue(0x210C, -1, side, -1, -1); param_1 = -0x32
```

Port: [final_commentary.odin](../src/sim/match/final_commentary.odin),
[check_final_commentary](../tools/check_final_commentary/main.odin) — **5/5**,
`make final-commentary`.

Granica: `006D6F70` (kolejka komentarza) jest raportowana, nie wykonana.
