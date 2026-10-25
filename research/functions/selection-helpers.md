# Pomocniki wejścia `00714D40`

Data: 2026-10-26. Źródło: dekompilacja.

## `006CFDA0` — flaga po stronie

```text
role = cm_role_query(match, player)
if low16(role) == 1:
    side == 1 -> return match[0x8EAD]
    side == 0 -> return match[0x8EAC]
side == 1 -> return player == *(u32*)(match+0xF58A)
else      -> return player == *(u32*)(match+0xF586)
```

## `006C2A40` — komórka siatki dla zawodnika

Wybór offsetu: `match side 0 / player 0 → 0x9F` (siatka strony 0),
`match 0 / player 1 → 0x30`, `inny match side → 0x35`,
`match 1 / player 1 → 0xA4` (siatka strony 1), `match 1 / player 0 → 0x3B`.
Indeks: `grid[offset + slot*0xD8]`; dolny nibble = x, górny = y.
Wskaźniki siatek: `match+0xF56E` / `+0xF572`.

Port: [selection_helpers.odin](../src/sim/match/selection_helpers.odin),
[check_selection_helpers](../tools/check_selection_helpers/main.odin) —
**11/11**, `make selection-helpers`.

Granice: wskaźniki poza areną → `ok=false`; brak oracle.
