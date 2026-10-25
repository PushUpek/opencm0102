# `006F46B0` — przeniesienie zawodnika w siatce zajętości

Data: 2026-10-26. Źródło: dekompilacja (620 B).

Siatka: `match+0x215E`, komórka `0x5A` bajtów, indeks `(y + x*12)`.
Na stronę: licznik pod `+side+0x58`, jedenaście wskaźników pod
`+side*0xB*4 + i*4`.

```text
if (new == current): return
if player[0x28] < 0:                       # poza siatką
    count = cell[side+0x58]
    player[0x28] = count; cell[side+0x58] = count+1
    cell[side*11 + count] = player
else:                                      # już w siatce
    count = old[side+0x58]; if count == 0: fatal
    old[side*11 + slot] = old[side*11 + count-1]
    old[side+0x58] = count-1
    moved = old[side*11 + slot]; if moved: moved[0x28] = slot
    count = new[side+0x58]; if count == 11: fatal
    player[0x28] = count; new[side+0x58] = count+1
    new[side*11 + count] = player
player[0x102/0x103] = new
if player == match[0xF582]: match[0x8EA7/8] = new
```

Port: [grid_move.odin](../src/sim/match/grid_move.odin) — `grid_move`.
[check_grid_move](../tools/check_grid_move/main.odin) — **6/6**,
`make grid-move`.

Granice: ścieżki `count > 11` i `count == 0` w oryginale kończą proces
(`00945934`); port zwraca `fatal=true`, nie kończy procesu.
Wskaźniki w siatce są `FIXTURE_BASE`.
