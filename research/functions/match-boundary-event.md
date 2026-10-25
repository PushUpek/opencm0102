# `boundary_event` — gałęzie `006FA250` (T11)

Data: 2026-10-25.

## Reguła

`boundary_event(input)` zwraca:

- `None` — brak granicy;
- `State7` — sukces, `param1 != '6'`, znaleziony gracz, `roll != 0`;
- `Commentary8` — sukces, gracz znaleziony, `roll == 0`;
- `Selection` — `p*s-r != 0 && r <= p*s`.

Efekty (commentary `0x1F78`, `006BB9A0`, zapisy pól) wykonuje wołający.

Test: `tools/check_boundary_event` — **5/5**.

## Granice

- `006FAD40` (132 KB) nie jest portowane; `boundary_ok` jest wejściem.
- Brak oracle; to kolejność gałęzi, nie pełna funkcja.
