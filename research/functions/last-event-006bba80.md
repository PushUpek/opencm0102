# `006BBA80` — selektor ostatniego zdarzenia

Data: 2026-10-26. Źródło: dekompilacja (211 B).

```text
if match[0x475A] == 0: return 1
pending = *(u32*)(match+0x4761)
if pending == 0: return 1
if player[pending+0x27] == match[0x8EAE]: return 2
if match[0x475A] != 8:
    x = match[0x475B]; y = match[0x475C]
    if match[0x8EAE] == 0: in_box = 1<x<7 and 9<y<12
    else:                  in_box = 1<x<7 and -1<y<2
    if in_box: return 2
if rng(200) == 0: return 2
clear slot: 0x475F=0xFFFF, 0x4761=0, 0x4765=0, 0x4769=0,
            0x475A=0, 0x475B..0x475E=0xFF
return 1
```

Port: [last_event.odin](../src/sim/match/last_event.odin),
[check_last_event](../tools/check_last_event/main.odin) — **9/9**,
`make last-event`.

Granice: `pending` modelowany jako offset w arenie (spójnie z
`commentary_slot_write`); wskaźnik spoza areny → `ok=false`. RNG wstrzykiwany;
`rng(200)` jest jedynym losowaniem.
