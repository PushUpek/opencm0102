# Presja grup `006C3AA0` — prefiks (T13, zależność)

Data: 2026-10-25. Źródło: dekompilacja `006C3AA0`.

## Reguła

`group_pressure_max` startuje od **6** i dla 20 slotów:

- marker `+0x6A87+i*0x1BE >= 0`;
- `cm_role_query(baza+i*0x1BE) & 0xFFFF != 1`;
- jeśli `value[i] > out`, `out = value[i]`.

Wartość można odczytać jako maksimum presji aktywnych slotów; oryginał
zwraca ją w `AL`. Port dostaje `present`/`role`/`value` jako wejście i nie
dotyka pamięci meczu.

Test: `tools/check_group_pressure` — **6/6** (brak, 3<6, 10, rola 1,
dwa sloty, wartość 6).

## Granice

- Brak oracle; to tylko prefiks `006C3AA0`.
- Reszta funkcji (geometria, `00717410`, update) pozostaje poza portem.
