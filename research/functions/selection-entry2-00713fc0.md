# `00713FC0` — prefiks wejścia (port blokowy)

Data: 2026-10-26. Źródło: dekompilacja + disassembly.

```text
bits = 005B57C0(...); bit4 = bits & 4
state = 0xFFFF
if i8[match+0x8EA9] == -1:
    if i8[match+0x8EAE] != -1:
        (x, y) = 006C2A40(match, player)
        state = 0x68; 006F46B0(player, x, y); return
    lab = true
elif i8[match+0x8EAE] == -1:
    lab = true
if lab:
    last_action == player:
        rng(0x14) + i8[player+0x107] != 0 -> 006F09F0, state 0x100
    last_action == 0 i 006CFDA0 != 0 i i8[match+0x1C5] == 0
        -> 006F09F0, state 0x100
gate = (side != 1 || y > 2) && (side != 0 || y < 9)
    || ((x < 2 || x > 6) && dystans_do_piłki <= 2.0)
gate ? 006BCE80 (cm_neighbor_choice) : 0x007143A7 (reszta funkcji)
```

Port: [selection_entry2.odin](../src/sim/match/selection_entry2.odin) —
`selection_entry_2`; [check_selection_entry2](../tools/check_selection_entry2/main.odin)
**6/6**, `make selection-entry2`.

Granice:
- `0x006F09F0` — wybór kierunku (jak w `00714D40`);
- `0x006BCE80` — `cm_neighbor_choice` (blok sąsiadów, wymaga pełnego
  `Role_State` i siatki komórek — poza tym portem);
- `0x007143A7` — dalsza część ciała `00713FC0`.

Żadna z tych ścieżek nie jest udawana; wynik zwraca adres granicy.
