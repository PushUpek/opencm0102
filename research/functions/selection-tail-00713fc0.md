# `00713FC0` — ogon decyzyjny (ścieżka `+0x1AA == 0`)

Data: 2026-10-26. Źródło: dekompilacja + disassembly.

```text
offset = 006C4130(match, player)          # goal_side_offset
jeśli offset >= 0:
    a = rng(offset*5); b = rng(3)
    jeśli b < a + i8[player+0x107]:
        state = 0x6B
        006F5B80(player, 0)               # krok pionowy -> 006F09F0
jeśli player stoi na (target_x, target_y):
    role == 1 i i8[+0x10A] != 0 -> state 0x76, 006F09F0(player.x, player.y)
    i8[+0x10A] == 0 i !006CD5F0(match, player):
        i8[+0x107] != 0 -> +0x35 += 7; state 0x6A; 006BCE80(..., 4)
        i8[+0x101] != 0 i (role & 6) == 0 i i8[+0x107] != 0
            -> +0x35 += 7; state 0x69; 006BCE80(..., 4)
    state 0x76; 006F09F0(player.x, player.y)
w przeciwnym razie:
    bound = trunc(f32[+0xE1] + 10.0)      # 10.0 @0x00968A78
    d = rng(bound)
    jeśli i8[+0x109] <= d -> state 0x68; 006F09F0(target_x, target_y)
    i8[+0x107] != 0 -> +0x35 += 7; state 0x6A; 006BCE80(..., 4)
    i8[+0x101] != 0 i (role & 6) == 0 i i8[+0x107] != 0
        -> +0x35 += 7; state 0x69; 006BCE80(..., 4)
    state 0x68; 006F09F0(target_x, target_y)
```

Port: [selection_tail.odin](../src/sim/match/selection_tail.odin) —
`selection_tail`; [check_selection_tail](../tools/check_selection_tail/main.odin)
**6/6**, `make selection-tail`.

Granice: `006F09F0` (kierunek) i `006BCE80` z `param_4 = 4` (ścieżka
nieportowana); `+0x35 += 7` przed wywołaniem sąsiada jest wykonane, samo
wywołanie nie.
