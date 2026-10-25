# Tabele `DAT_00A15E44` i `DAT_00B67C30` (T12/T13)

Data: 2026-10-25. Źródło: Ghidra MCP `read_memory` na `cm0102.exe`.

## Pliki

- [distance-table-v1.bin](../tests/fixtures/distance-table-v1.bin) — 108 × f32le,
  adres `0x00A15E44`, SHA-256 `898bbb46…`;
- [choice-angle-table-v1.bin](../tests/fixtures/choice-angle-table-v1.bin) —
  407 × i16le, adres `0x00B67C30`, SHA-256 `0154c3b1…`.

Manifest: [match-tables-v1.json](../tests/fixtures/match-tables-v1.json).

## Wartości kontrolne

- `distance[0] = 0.0`;
- `distance[1] = 1.0`;
- `distance[107] = 13.6`;
- `angle[24] = 0`.

Test: `tools/check_match_tables` — **5/5** (rozmiary, wartości, `path_distance`,
`choice_angle`). To prawdziwe dane z EXE, nie syntetyczne.

## Granice

- Tabele są odczytane, ale nie wszystkie ich użycia są portowane.
- `00700420`/`00713D90` nadal wymagają `cm_choice_caller` i `00713CBE`.
