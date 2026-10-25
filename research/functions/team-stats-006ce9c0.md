# `006CE9C0` — procenty statystyk drużynowych

Data: 2026-10-25. Źródło: dekompilacja + disassembly (455 B).

## Wejście

`006CE460` woła `006CE9C0(this, class)` gdzie `class` zależy od `+0x8ED4`:
495 → 0, 990 → 1, inny → 2. Funkcja iteruje po `{class, 3, 4}` (bez
deduplikacji), więc realnie indeksy 0–4.

## Wzór

Dla indeksu `i` i trzech par sum `(a, b)`:

```text
total = a + b
if total <= 0: pct = 50
else:          pct = trunc((a / total) * 100.0)   # FILD, FIDIV, FMUL [0x968960]=100.0f, __ftol
byte[percentage_base + i] = pct
byte[complement_base + i] = 100 - pct
```

Pary:

| numerator | denominator | procent | dopełnienie |
|---|---|---|---|
| `+0x8F52` | `+0x8F16` | `+0xF5DD` | `+0xF609` |
| `+0x8F2A` | `+0x8F3E` | `+0xF5D8` | `+0xF60E` |
| `+0x8F66` | `+0x8F02` | `+0xF613` | `+0xF5D3` |

Wiersz zbiorczy: `total` = suma sześciu pól (`8F2A, 8F02, 8F52, 8F66, 8F3E, 8F16`),
a licznik to `8F2A + 8F02 + 8F52`; wynik trafia do `+0xF5CE`/`+0xF604`.

## Port

[team_stats.odin](../src/sim/match/team_stats.odin) —
`team_stat_percentages(arena, class)`, [check_team_stats](../tools/check_team_stats/main.odin)
**7/7**, `make team-stats`.

## Granice i precyzja

- `class > 4` odrzucane (oryginał czytałby poza tablicą; realni wołający
  przekazują 0–2);
- arytmetyka w binary64 zamiast x87 extended; dla sum z areny (małe
  liczby całkowite) truncation zgadza się na wszystkich przypadkach
  checkera; to nie jest oracle;
- funkcja nie jest jeszcze wołana — wchodzi w skład `006CE460`, który
  pozostaje granicą `Period_Effects`.
