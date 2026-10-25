# Małe callees pętli `006B98C0`

Data: 2026-10-26. Źródło: dekompilacja.

| adres | funkcja | reguła |
|---|---|---|
| `00714D00` | `player_last_third` | `match[0x8EA8] > 5` dla strony 1, `match[0x8EA8] < 6` inaczej |
| `006BBA10` | `clear_commentary_slot` | dziewięć zapisów czyszczących slot komentarza |
| `006BD6B0` | `grid_pressure` | suma ważona 6×9 (bajty ze znakiem, krok `0x438`) + `rng(15)`; `draw+30 < sum` → `match[6+side]=1` |

`grid_pressure`: strona 0 zaczyna od `match+0x2379` i cofa się o `0x5A`
(waga 1..6), strona 1 od `match+0x23D2` i idzie w górę o `0x5A`.
Suma jest 16-bitowa (`i16`), porównanie ze znakiem.

Port: [loop_helpers.odin](../src/sim/match/loop_helpers.odin) —
`player_last_third`, `clear_commentary_slot`, `grid_pressure`.
[check_loop_helpers](../tools/check_loop_helpers/main.odin) — **8/8**,
`make loop-helpers`.

`clear_commentary_slot` jest teraz używane też przez `last_event_code`
(`check_last_event` nadal 9/9).

Pokrycie callees pętli: **12/51 (24%)**.
