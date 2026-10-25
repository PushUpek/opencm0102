# `neighbor_from_arena` — wejście `006BCE80` z areny

Data: 2026-10-26.

Wrapper składa `Neighbor_Input` z areny:

- `state` = `arena_state(arena)`, `cells` = `arena_cells(arena)`;
- `subject_index` z pointera zawodnika (`side*20 + (offset-base)/0x1BE`);
- `attribute_105/107` = `+0x105/+0x107`;
- `incoming_x/y` = bieżąca komórka zawodnika. Oryginalny caller przekazuje
  niezainicjowane lokale; wybór ma znaczenie tylko na wczesnym powrocie
  ścieżki flags-0 (`attribute_105 == attribute_107 == 0`), co jest jawnie
  udokumentowane.

Port: [neighbor_arena.odin](../src/sim/match/neighbor_arena.odin);
[check_neighbor_arena](../tools/check_neighbor_arena/main.odin) — **4/4**,
`make neighbor-arena`.

Zakres: ścieżka **flags-0** `006BCE80` (`neighbor_choice_zero`). Ścieżka
`param_4 = 0xC`, której używa `00713FC0`, nadal jest granicą.
