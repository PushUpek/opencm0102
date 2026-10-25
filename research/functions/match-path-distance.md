# Dystans `006CC4E0` (T12/T13)

Data: 2026-10-25. Źródło: dekompilacja `006CC4E0`.

## Reguła

`path_distance(table, x, y, x3, y3)`:

- `dx = |x-x3|`, `dy = |y-y3|`;
- jeśli `dx < 9` i `dy < 12` → `table[dy*9+dx]`;
- inaczej **1000.0**.

Tabela `DAT_00A15E44` jest wejściem (108 floatów); port nie hardkoduje
wartości.

Test: `tools/check_path_distance` — **5/5** (0, maks. indeks 107, dx=9,
dy=12, ujemne).

## Granice

- Brak oracle; to czysty lookup.
- `00713D90` używa tej funkcji razem z `cm_choice_caller_006cb6c0` i tabelą.
