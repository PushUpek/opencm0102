# `00716630` — efekty udanej próby 2

Data: 2026-10-26. Źródło: dekompilacja.

```text
draw = rng(2)
jeśli draw == 0:
    jeśli u16[match+0x198] == 0x5F: komentarz 0x20E2, stan 0x60
    inaczej:                        komentarz 0x210B, stan 0x5F
inaczej:                            komentarz 0x20E2, stan 0x60
energia = (3.1 - i8[club+0x5D]*0.1) * f32[player+0x1A2]
podłoga (25 - i8[club+0x5D])*2.0, sufit 100.0
```

Port: [attempt2_effects.odin](../src/sim/match/attempt2_effects.odin),
[check_attempt2_effects](../tools/check_attempt2_effects/main.odin) — **5/5**,
`make attempt2-effects`.

Granica: `006BB950(match, side, 1.15)` (skalowanie całej strony) **nie jest
wykonywane**; wynik ma `side_adjust=true` i `boundary=0x006BB950`.
