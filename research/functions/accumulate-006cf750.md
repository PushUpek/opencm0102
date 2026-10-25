# `006CF750` — akumulator statystyk okresu i stref

Data: 2026-10-26. Źródło: dekompilacja (1 289 B, bez callees).

```text
i = (i16[+0x8ED4] == 495) ? 0 : (i16[+0x8ED4] != 990 ? 1 : 2)
+0x214+2i += 1; +0x21A += 1
zone = i8[+0x8EA8]

param_2 == 0:                       # dodaj zdarzenie
    param_1 == -1: return
    zone < 4:  p1=0 -> +0x8F52+4i,+0x8F5E ; p1=1 -> +0x8F16+4i,+0x8F22
               +0x1F6+2i += 1; +0x1FC += 1
    zone < 8:  p1=0 -> +0x8F2A+4i,+0x8F36 ; p1=1 -> +0x8F3E+4i,+0x8F4A
               +0x200+2i += 1; +0x206 += 1
    inaczej:   p1=0 -> +0x8F02+4i,+0x8F0E ; p1=1 -> +0x8F66+4i,+0x8F72
               +0x20A+2i += 1; +0x210 += 1
param_2 != 0:                       # rozlicz poprzednią akumulację
    k = i8[+0x8E9B]
    +0x1FE -= i8[+0x0A+k]; +0x208 -= i8[+0x41+k]; +0x212 -= i8[+0x78+k]
    +0x8F12 -= i8[+0x8D51+k]; ... +0x8F76 -= i8[+0x8E64+k]   (6 liczników)
    wyzeruj +0x8D51/+0x8D88/+0x8DBF/+0x8DF6/+0x8E2D/+0x8E64 + k
    strefa < 4:  p1=0 -> +0x8F52+4i,+0x8F5E,+0x8F62, marker +0x8E2D+k=1
                 p1=1 -> +0x8F16+4i,+0x8F22,+0x8F26, marker +0x8D88+k=1
                 +0x1F6+2i,+0x1FC,+0x1FE; +0x0A+k=1; +0x41+k=0; +0x78+k=0
    strefa < 8:  analogicznie +0x8F2A/+0x8F3E, markery +0x8DBF/+0x8DF6
    inaczej:     analogicznie +0x8F02/+0x8F66, markery +0x8D51/+0x8E64
    k+1; jeśli > 6 -> 0
```

Port: [accumulate.odin](../src/sim/match/accumulate.odin) — `accumulate`;
[check_accumulate](../tools/check_accumulate/main.odin) — **8/8**,
`make accumulate`.

Pokrycie callees pętli: **22/50 (44%)**.
