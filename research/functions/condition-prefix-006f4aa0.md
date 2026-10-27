# `006F4AA0` — prefiks kondycji zawodnika

Data: 2026-10-26. Źródło: dekompilacja + disassembly.

```text
busy (+0x2B): <0 -> 0; >=1 -> -1
energia (+0x1A2) = energia*binary32(0.85), podłoga (25 - i8[staff+0x5D])*2.0, sufit 100.0
jeśli u8[0x10]+u8[0x0C] < 2 i u8[6] < 7 i u8[3] < 4 i u8[0x11] < 6
   i s16[0x35] > rng(0x5DC)+0x203A:
       s16[0x35] = trunc((s16[0x35]-0x203A)*0.96 + 8250.0)   # 0.96 @0x96D5C0, 8250 @0x96D760
b = u8[1]; jeśli b > 0x32:
    floor = (b + 0x113 + u8[3]*0x14)*0x14
    jeśli u8[2] != 0 i b/u8[2] > 0.75 i s16 < ratio*1000+5850: s16 += 5
b2 = u8[0x10]; jeśli != 0: floor = b2*0x1A9 + 6000
jeśli u8[0x0C] != 0 i u8[0x0C]+b2 > 1: floor = suma*0x177 + 0x1964
```

Port: [condition_prefix.odin](../src/sim/match/condition_prefix.odin) —
`condition_prefix`; [check_condition_prefix](../tools/check_condition_prefix/main.odin)
**6/6**, `make condition-prefix`.

Granica: blok zależny od `role_query` zaczyna się pod `0x006F4C62` — dalsza
część `006F4AA0` nie jest sportowana.


Aktualizacja integracji pętli: próg `+0x5D` jest czytany z rekordu pod
`player+0x69` (staff), nie pod `+0x6D`. Korekta `(condition-8250)*0.96+8250`
korzysta z dokładnej arytmetyki PC24/53/64 przed `__ftol`; binary64 dawało
rozbieżność o 1 dla PC64. Prefiks ma wariant ze współdzielonym stanem PRNG.
[Oracle integracji](../experiments/loop-prefix-2026-10-26.json): 36 pełnych
buforów 1 MiB, oba zespoły, trzy precyzje, 0 różnic w opisanej domenie.
Gałąź `u8[1] > 50` nie występuje w tym korpusie; nie rozszerza on odbioru
na wszystkie wejścia ani na dalszą część `006F4AA0`.
