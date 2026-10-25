# `007103E0` — reakcja bez piłki / selekcja (G2)

Data: 2026-10-26. Źródło: dekompilacja (1 547 B).

## Bloki

```text
B1  gracz != posiadacz, role&1==0:
    (f32[+0x4D]*1/128 + rng(10)) <= rng(0x41)
    -> kandydaci -> [+0x198]=0x67 -> 00714D40 / return
B2  gracz != posiadacz, role&1==0, brama strony/komentarza
    (match_side == (side==0) lub side != match_side z warunkami
     last_action i commentary_gate_006cb960)
    && rng(0x14)==0 && [+0x10D]==0
    -> kandydaci -> +0x35 -= 15; +0x198=0x67; busy; f32[+0x4D] += rng(5)+5
B3  gracz != posiadacz, match[side+0x1AB]==5, role&1==0:
    d = tabela dystansu do (4, 11 dla side 0 / 0 dla side 1)
    d < rng(0x0C) && [+0x10D] < rng(10)
    -> jak B2
B4  [+0x2B]!=0 i gracz != posiadacz:
    -> kandydaci -> +0x198=0x67
B5  gracz != posiadacz:
    warunek strony/last_action/gate -> 00713FC0, inaczej 00714D40 (sam gracz)
B6  gracz == posiadacz:
    -> kandydaci -> 007109F0(player, 0)
```

Kandydaci: lista `u32` pod `player+0x1AE`, licznik `i8(player+0x101)`.
Dla każdego: `006BCE20` (sportowane) → `rng(900)` → `00714D40(kandydat)`,
gdy `product <= draw+50`, gdzie `product = i8(+0x107)*i8(+0x104)`.

## Port

[off_ball.odin](../src/sim/match/off_ball.odin) — `off_ball`.
[check_off_ball](../tools/check_off_ball/main.odin) — **7/7**, `make off-ball`.

Granice: `00714D40`, `00713FC0`, `007109F0` — zwracane w `boundary`.
Pętla `while(true)` po `007109F0` i ukryty operand `__ftol` w ostatnim bloku
są poza portem (jawna granica, nie zmyślona kontynuacja).

Pokrycie callees pętli: **16/51 (31%)**.
