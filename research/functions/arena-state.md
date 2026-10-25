# Arena → `Role_State` / komórki sąsiadów

Data: 2026-10-26. Infrastruktura pod dispatcher i `006BCE80`.

## `Role_State`

- gracze `0..19` → strona 0 (`0x4796 + i*0x1BE`), `20..39` → strona 1
  (`0x6A6E + (i-20)*0x1BE`);
- mapowanie pól: `+0x19` slot, `+0x1A` alternate, `+0x20` field, `+0x2B` busy,
  `+0x102/3` x/y; `has_match = 1` dla wszystkich uczestników meczu;
- taktyki: `u16` z tabel `match+0x8EBC/+0x8EC0` (11 slotów na stronę);
- `cached` nieużywane przez `006BCE80` — zostaje 0.

## Komórki

`0x215E + (y + x*12)*0x5A`; na stronę licznik `+side+0x58` i do 11 wskaźników
`+side*0xB*4 + k*4`. Indeksy `0..39` odtwarzane z pointerów
(`0x4796`/`0x6A6E`, krok `0x1BE`). Licznik poza `0..11`, nieparzysty pointer
lub pointer poza rosterem → `ok=false`.

Port: [state_from_arena.odin](../src/sim/match/state_from_arena.odin) —
`arena_state`, `arena_cells`;
[check_arena_state](../tools/check_arena_state/main.odin) — **5/5**,
`make arena-state`.

Zastosowanie: wejście dla `neighbor_choice_zero` (ścieżka flags-0
`006BCE80`) i przyszłych bloków dispatchera, które czytają `Role_State`.
