# `006F0630` — przekazanie posiadania

Data: 2026-10-26. Źródło: dekompilacja (819 B, jedyny callee: `006C38C0`).

```text
jeśli match[0xF582] != 0: zwolnij starego posiadacza
    (jego match: 0x4786=0, 0x8EAE=0xFF, 0xF582=0, 0x1A7=0;
     on: +0x29=0, +0x19C=0)
match: 0x1A4=0, 0x1A7=0, 0x1CD=0, 0x4786=0
prev = match[0xF576]
jeśli prev != 0 i prev.side == player.side:
    prev[2] += 1
    bonus = role==1 ? 0x6C
          : (własna tercja ? 0x60 : (przeciwna tercja ? 0x96 : 0x78))
    prev[0x35] += bonus
    match[0x4782] += 0xF0
    match[0xF5AA] = player; match[0xF5A6] = prev
match[0xF576]=0, match[0xF57A]=0, match[0x477E]=0
jeśli role==1 i (x 2..6, y 10..11 dla strony 1 / 0..1 dla strony 0):
    jeśli match[side+0x1A5] == 0:
        player[0x19A] = side != 0 ? 0xB4 : 0
        match[0x8EA9] = 0xFF
jeśli własna tercja: match[0x8EB1] = 0
match[side+0x1A5]=1; match[opposite+0x1A5]=0
match[0x8EA7/8] = player[0x102/0x103]
match[0x8EAE] = side; match[0xF582] = player
match[0x8ED8] = player[0x19A]
match[0x8EAA] = 0
jeśli match[0x8EAB] != side: match[0x4782] = 0
match[0x8EAB] = side
jeśli side != -1: match[side+0x8D46] += 1; jeśli przeciw > 0: -= 10
player[0x29]=0; player[0x19C]=0
```

Port: [set_carrier.odin](../src/sim/match/set_carrier.odin) — `set_carrier`;
[check_set_carrier](../tools/check_set_carrier/main.odin) — **6/6**,
`make set-carrier`.

Znaczenie dla G3: to jest funkcja przekazania posiadania (C9); razem z
`006CD490` domyka część łańcucha posiadanie → akcja.

Pokrycie callees pętli: **21/50 (42%)**.
