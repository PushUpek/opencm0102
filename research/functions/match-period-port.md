# Przejścia okresów — port `006BD930` (T10)

Data: 2026-10-25. Źródło: dekompilacja i disassembly `006BD930` (2 025 B).

## Przeniesione gałęzie

| Wejście | Warunek | Wynik |
|---|---|---|
| `+8EB2 == 5` | — | kod 0, bez zmian |
| `+8ED4` = 0/1 | — | kod 4, bez skutków |
| `+8ED4` = 495 | `clock <= +8EB7 + 495` | kod 0 |
| `+8ED4` = 495 | `clock > +8EB7 + 495` | **half-time**: kod 1, period 990, clock 495, state 8, strona `+8EB6`, `0x20F1`, `006CE460(990)`, 40× `006F5810(0)` |
| `+8ED4` = 990 | `clock <= +8EB7 + 990` | kod 0 |
| `+8ED4` = 990, `flags & 2` | remis (handicap `-1`) / wyrównany handicap | **dogrywka**: kod 2, period 1155, clock 990, `0x20F2`, `006CE460(990)` |
| `+8ED4` = 990, `flags & 2` | rozstrzygnięty | **full-time**: kod 4, period 0 |
| `+8ED4` = 990, bez `flags & 2` | — | **full-time**: kod 4, period 0; znacznik `+8EB3` = 4/1 gdy `flags & 1`/`0x20` i wyrównany handicap |
| `+8ED4` = 1155, `+1A8 != 0` | — | **full-time dogrywki**: kod 4, period 1, 40× `006F5810(1)`, `006CE460(1)` |
| `+8ED4` = 1155 | `clock > +8EB7 + 1155` | **koniec 1. połowy dogrywki**: kod 3, period 1320, clock 1155, `0x20F3` |
| `+8ED4` = 1320, `+1A8 != 0` lub `clock > +8EB7 + 1320` | — | **koniec dogrywki**: kod 4, period 1; znacznik `+8EB3` = 4/1 albo 2 wywołania `006BE120` |
| `+8ED4` = 1320 | jeszcze nie | kod 0 |
| inne okresy | — | `Unported` (`00944C9F`, gałąź błędu oryginału) |

Kod: [period.odin](../src/sim/match/period.odin).
Testy: [check_period](../tools/check_period/main.odin) — **25/25**;
integracja `match_step`: `check_match_period_step` — **4/4**.
Raport: `make period` → [g2-period-result.json](../experiments/g2-period-result.json).

## Skutki (nie wykonane, raportowane)

`Period_Effects` zwraca wszystko, co oryginał robi wokół przejścia:

- `commentary` — `0x20F1` (half-time), `0x20F2` (dogrywka), `0x20F3` (koniec 1. połowy dogrywki);
- `period_reset` + `period_reset_called` — argument `006CE460` (990, 0 lub 1);
- `player_resets` = 40 i `reset_arg` — pętle `006F5810` po obu drużynach;
- `ratings_updates` — liczba wywołań `006BE120` (2 albo 0 przy znaczniku);
- `marker` — `match+0x8EB3` (0, 1, 4);
- `possession_release` — czy oryginał wołałby `006F0970` (gdy `+0xF582 != 0`);
- `next_side_after` — `+8EB6` po przełączeniu.

Kopie wyników do `meta+0x43..0x48` wykonuje `copy_period_scores`
(wołane przez `match_step` dla okresu, który się kończy).

## Czego nie ma

- `006CE460`, `006BE120`, `006F5810` i `006F0970` nie są portowane — to
  jawne granice zwracane w `Period_Effects`; nikt nie udaje ich efektów;
- brak oracle: checker sprawdza gałęzie i wartości z dekompilacji, nie
  pełną zgodność z oryginałem.

## Następny krok

Wpiąć `Period_Effects` w `match_step`/`advance_clock` (release posiadania,
reset 40 zawodników, `006CE460`) albo przejść do dispatchera `007109F0`.
