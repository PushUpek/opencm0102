# Dispatcher 007109F0 — router stanów (T11)

Data: 2026-10-25. Źródło: [mapa](dispatcher-007109f0-map.md) + porty case 2–7.

## Zakres

`dispatch_state` kieruje `match+8EB2` do jednego z sześciu portów:

| stan | port |
|---|---|
| 2 | `dispatch_case2` |
| 3 | `dispatch_case3` |
| 4 | `dispatch_case4` |
| 5 | `dispatch_case5` |
| 6 | `dispatch_case6` |
| 7 | `dispatch_case7` |
| 8 | `dispatch_case8` → `Unported(0x710ABD)` (fallthrough) |
| default (0,1,9..) | `dispatch_default` (pierwszy branch), reszta `Unported` |

To **router**, nie pełny dispatcher: każdy case nadal ma własne granice
(`006FA250`/`00713CBE`) i gałęzie `choice_found`/near-goal jako `Unported`.

Test: `tools/check_dispatch_state` — **9/9** (stany 2–8 + default z `param1=4` i `param1=3`).

## Granice

- Stan 8/default nie jest portem; tylko jawna granica.
- Brak oracle; router sprawdza wybór portu i `ok`, nie wyników.
