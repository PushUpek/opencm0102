# `00716630` — efekty udanych prób 3 i 4

Data: 2026-10-26. Źródło: dekompilacja.

```text
próba 4: komentarz 0x20E3, stan 0x31, współczynnik strony 2.25
próba 3:
    bound = 1000 - (i8[record+0x1A] + 0x77 != 8 ? 700 : 0)
    draw = rng(bound)
    draw < 10 -> 0x2108, 0x61, 2.5
    inaczej rng(10):
        0..3 -> 0x20E4, 0x32
        4..8 -> 0x20E1, 0x30
        9    -> 0x20E5, 0x2F
        współczynnik strony 2.0
oba: energia = (4.0 - i8[club+0x5D]*0.16) * energia
     podłoga (25 - attr)*2.0, sufit 100.0
```

Port: [attempt34_effects.odin](../src/sim/match/attempt34_effects.odin),
[check_attempt34_effects](../tools/check_attempt34_effects/main.odin) —
**5/5**, `make attempt34-effects`.

Granica: `006BB950` (skalowanie strony) raportowane jako
`boundary=0x006BB950`, niewykonywane. Bajt `record+0x1A` (rekord poza areną)
jest **wejściem** `attempt3_effects`.
