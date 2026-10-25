# Kąt `cm_choice_caller_006cb6c0` (T12/T13)

Data: 2026-10-25. Źródło: dekompilacja `006CB6C0`.

## Reguła

`choice_angle(table, match_angle, x1,y1,x3,y3)`:

- ta sama komórka → `match+0x8ED8`;
- inaczej `DAT_00B67C30[(dy + dx*0x18)]` jako `i16`;
- poza zakresem tabeli → `ok=false` (oryginał nie ma jawnego clampu).

Tabela 407 `i16` jest wejściem. Test: `tools/check_choice_angle` — **4/4**
(ta sama komórka, dx=1, dy=1, poza zakresem).

To **kąt**, nie dystans; `pass_validity` porównuje różnicę kątów z
`field_10C + 10`.
