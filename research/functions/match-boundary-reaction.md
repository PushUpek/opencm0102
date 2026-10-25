# Reakcja granicy `006FA250` → stan 7 (T11)

Data: 2026-10-25. Źródło: dekompilacja `006FA250`.

## Reguła

Po sukcesie `006FAD40` i `param_1 != '6'`:

- `lane = 11` dla side 0, inaczej 0;
- `dist = path_distance(player, 4, lane)` (`006CC4E0`);
- `r = rng(int(dist))` (`0090CFC0`);
- `r != 0` → `state=7`, `match_side = (side == 0)`, ball = player cell.

Test: `tools/check_boundary_reaction` — **4/4** na prawdziwej tabeli.
Kontrakt: [match-table-distance.md](match-table-distance.md), [path_distance](../src/sim/match/path_distance.odin).

## Granice

- Brak oracle; `rng` jest wstrzykiwany.
- Pominięte: commentary 0x1F78, `006BB9A0` i dalsze gałęzie. Liczniki `+F5CA`/`player+0x13`/`this+1` są w `boundary_counters`.
