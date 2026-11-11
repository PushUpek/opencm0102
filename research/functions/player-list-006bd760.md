# `006BD760` — lista aktywnych zawodników

Data: 2026-10-26. Źródło: dekompilacja (221 B).

```text
match[0x8EB8] = 0
for index in 0..19:
    r = rng(2)
    for side in (r*20, 20-r*20):       # losowa kolejność stron
        at = 0x4796 + side*0x1BE + index*0x1BE
        if i8(match[at+0x19]) >= 0:
            *(u32*)(match+0x8F7E + count*4) = match + at
            count++
match[0x8EB8] = count
DAT_00B67A64 = match
qsort(match+0x8F7E, count, 4, LAB_006BD840)
```

Port: [player_list.odin](../src/sim/match/player_list.odin) —
`build_player_list`; wpisy to wskaźniki `FIXTURE_BASE`, wynik zwraca offsety
w kolejności **przed sortowaniem**.
[check_player_list](../tools/check_player_list/main.odin) — **4/4**,
`make player-list`.

Granice: `00945333` (qsort) i zapis globalnego `DAT_00B67A64` — zwracane
jako `sort_boundary`/`global_write`, nie wykonane w `build_player_list`.
Sam sort wykonuje `sort_player_list` (`00945333` z komparatorem
`006BD840`); **zweryfikowany oracle'em 12 288/0** (równe wagi, carrier,
priorytet, trzy precyzje) — check `player_list_sort` w profilu core.
[Dowody](../experiments/player-list-sort-2026-11-11.json).

Pokrycie callees pętli: **14/51 (27%)**.
