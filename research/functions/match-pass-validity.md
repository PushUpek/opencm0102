# Walidacja podania `00713D90` (T12)

Data: 2026-10-25. Źródło: dekompilacja `00713D90`, wywoływane z `00700420`.

## Reguła

`pass_validity`:

- ta sama komórka (`target == player cell`) → ważne;
- `|choice_distance - player_distance| < field_10C + 10`
  i `path_distance >= table_distance` → ważne;
- inaczej nieważne.

`choice_distance`/`player_distance` to wyniki
`cm_choice_caller_006cb6c0`; `path_distance` to `006CC4E0`; `table_distance`
to `DAT_00A15E44[(dy+dx*9)*4]`. Port dostaje je jako wejście.

Test: `tools/check_pass_validity` — **5/5** (same cell, too far, próg,
path too short, ważne).

## Granice

- Brak oracle; to bramka na już policzonych dystansach.
- `cm_choice_caller_006cb6c0`, `006CC4E0`, tabela i `00713CBE` poza portem.
