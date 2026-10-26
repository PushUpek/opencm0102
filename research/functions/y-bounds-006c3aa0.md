# `006C3AA0` — górna granica `y` (obie strony)

Data: 2026-10-26. Źródło: dekompilacja (1 666 B, 40 rozwiniiętych bloków).

```text
cVar2 = 6
dla side 1 (0x6A6E) i side 0 (0x4796), po 20 zawodników:
    slot < 0 -> pomiń
    role == 1 -> pomiń
    jeśli cVar2 < y: cVar2 = y
match[0x8EB0] = cVar2 - 1
```

Uwaga: start od **6**, więc przy braku zawodników wynik to 5; skan obejmuje
**obie** strony (0x8EB0 jest globalną granicą, nie tylko strony 1).

Port: [y_bounds.odin](../src/sim/match/y_bounds.odin) — `update_y_max`;
[check_y_bounds](../tools/check_y_bounds/main.odin) — **5/5**,
`make y-bounds`.

Pokrycie callees pętli: **24/50 (48%)**.
