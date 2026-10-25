# Dystans tabeli `DAT_00A15E44` (T12)

Data: 2026-10-25. Źródło: `00700420` (`fVar1`).

## Reguła

`table_distance(table, x,y,x3,y3)`:

- `dx=|x-x3|`, `dy=|y-y3|`;
- `dx<9 && dy<12` → `table[dy*9+dx]`, `ok=true`;
- inaczej `ok=false` (bez wymyślonego `1000.0` — to robi `006CC4E0`).

Test: `tools/check_table_distance` — **4/4** na prawdziwej tabeli z
[distance-table-v1.bin](../tests/fixtures/distance-table-v1.bin);
`table[107]=13.6`.

## Granice

- Brak oracle; to czysty lookup.
- `00700420` używa tego dystansu razem z `00713D90`; reszta poza portem.
