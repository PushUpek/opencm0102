# Przejścia okresów — port statyczny (T10, częściowy)

Data: 2026-10-25. Źródło: dekompilacja `006BD930` (Ghidra 12.2).

## Przeniesione gałęzie

| Wejście | Warunek | Wynik |
|---|---|---|
| `+8EB2 == 5` | — | kod 0, bez zmian |
| `+8ED4` = 0/1 | — | kod 4 |
| `+8ED4 = 495` | `clock <= +8EB7 + 495` | kod 0 |
| `+8ED4 = 495` | `clock > +8EB7 + 495` | **half-time**: kod 1, period 990, clock 495, state 8, strona `+8EB6`, period_byte 0 |
| `+8ED4 = 990` | `clock <= +8EB7 + 990` | kod 0 |
| `+8ED4 = 990` | `clock > +8EB7 + 990` | **full-time**: kod 4, period 0, state 8, period_byte 0 |
| `+8ED4 = 1155` | `clock <= +8EB7 + 1155` | kod 0 |
| `+8ED4 = 1155` | `clock > +8EB7 + 1155` | **koniec 1. połowy dogrywki**: kod 3, period 1320, clock 1155, state 8, strona `+8EB6` |
| `+8ED4 = 1320` | — | `Unported` (`006BDFE5`) |
| inne | — | `Unported` (`006BDE5C`) |

Kod: `src/sim/match/period.odin`. Testy: `tools/check_period` — **10/10**; integracja z `match_step`:
`tools/check_match_period_step` — **4/4** (half-time, full-time, extra-time end, penalties boundary).
Raport: `make period` → `research/experiments/g2-period-result.json`.

## Czego nie ma

- `006CE460` (komentarz/akcje), kopiowania wyników do `meta+43..48`,
  resetów 40 zawodników i warunków dogrywki/karnych zależnych od flag
  `meta+0x38` i wyniku.
- Brak oracle: testy sprawdzają gałęzie i wartości odczytane z dekompilacji,
  nie pełną zgodność z oryginałem. To port statyczny, nie deklaracja T10.

## Następny krok

Domknąć gałęzie 1155/1320, `006CE460` i skutki na `meta`/zawodnikach; potem
połączyć z `clock.odin` i kolejką aktywnych.
