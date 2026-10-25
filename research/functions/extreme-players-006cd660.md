# `006CD660` — skrajni zawodnicy obu stron

Data: 2026-10-26. Źródło: dekompilacja (267 B, bez callees).

```text
side 0 (0x4796):
    min-y -> match+0xF58E ; max-y -> match+0xF596
side 1 (0x6A6E):
    max-y -> match+0xF592 ; min-y -> match+0xF59A
```

Kwalifikacja: `slot >= 0` oraz (`slot > 10` lub `role_word(side, slot) != 1`),
gdzie `role_word` to `u16` z tabeli `match+0x8EBC/+0x8EC0`. Pola dostają
**wskaźniki** (`FIXTURE_BASE`). Gdy brak kandydata, oryginał nic nie zapisuje —
port zwraca `-1` i nie zmienia pola.

Port: [extreme_players.odin](../src/sim/match/extreme_players.odin),
[check_extreme_players](../tools/check_extreme_players/main.odin) — **6/6**,
`make extreme-players`.

Pokrycie callees pętli: **13/51 (25%)**.
