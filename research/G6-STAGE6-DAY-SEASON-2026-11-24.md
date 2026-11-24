# Etap 6 — Aktualizacja dnia i pełny sezon Premier Division (2026-11-24)

**Etap 6 (kompletna doba + pełny sezon jednej ligi, bez GUI) zamknięty w
zdefiniowanym zakresie wg [PLAN.md](PLAN.md) §6.**
Weryfikacja zautomatyzowana: `python3 tools/runtime_probe/audit_stage6.py`
→ [raport Etapu 6](experiments/stage6-day-season-result.json).

## 1. Zmapowana kolejność aktualizacji dnia (`0x005CCCD0`)

Zdisasemblowano główną funkcję aktualizacji dnia `0x005CCCD0` (4 368 B, wołana z
`0x005CC6BA`) i jej wariant `0x005CC850` (1 152 B) oraz dzienną pętlę zdrowia
`0x0062B7B0` → `0x0062C680` → `0x0062E700`. Szczegółowa mapa: [STAGE-6-PLAN.md](STAGE-6-PLAN.md).

## 2. Nowe pakiety i checkery w profilu `core` (12/12 pakietów Odin PASS)

| Check `core` | Pakiet / narzędzie | Wynik | Klasyfikacja walidacji |
|---|---|---|---|
| `stage6_date_calendar` | `src/legacy/date/calendar.odin` (`0054A3F0`, `0054C5B0`, `0054C8E0`, `0054CDB0`) | `cases=2557 date_calendar=true mismatches=0` | Dokładna (zgodna z `cm0102.exe`) |
| `stage6_db_load` | `src/legacy/db/loader.odin` (`00528540` `index.dat`) | `tables=22 clubs=13214 staff=169342 epl_clubs=20 mu_players=48 mu_non_players=21 mismatches=0` | Dokładna (realny `game/Data/`) |
| `stage6_day_recovery` | `src/sim/day/recovery.odin` (`0062B7B0` → `recovery_active_partition`) | `days=14 players=40 weekend_skips=4 weekday_trials=100 expired_day=5 mismatches=0` | Dokładna (oparta na oracle `recovery_active_partition`) |
| `stage6_league_table` | `src/sim/season/league_table.odin` (Berger 38×10, sortowanie, niezmienniki) | `teams=20 rounds=38 fixtures=380 invariants=true mismatches=0` | Dokładna (niezmienniki matematyczne) |
| `stage6_premier_division_season` | `src/sim/season/world.odin` (`tools/run_season_sim`) | `teams=20 days=242 matches=380 goals=919 avg_goals=2.42 home_wins=178 draws=111 away_wins=91 match_injuries=63 training_injuries=1 yellows=966 repeat_identical=true mismatches=0` | Powtarzalność bitowa (dokładna) + rozkład sezonu (**statystyczna** wg `PLAN.md` §6) |

- **Brak zależności GUI/raylib:** zweryfikowane automatycznie (`0` odwołań do `raylib` w `src/sim/`).
- **Powtarzalność bitowa:** wszystkie 5 checkerów i pełny 380-meczowy sezon są w 100% identyczne przy powtórnym uruchomieniu (`repeat_identical=true`).

## 3. Jawna lista niepokrytych systemów Etapu 6 (granice zakresu)

Zgodnie z zasadami `PLAN.md` poniższe systemy świata gry pozostają **poza
zakresem** obecnego zamknięcia i stanowią bazę dla rozbudowy w Etapie 6B / 7:

1. **Pełny live zrzut 1 doby `0x005CCCD0` w CrossOver** (finanse, budżety,
   transfery, kontrakty, negocjacje AI, generowanie newsów).
2. **Rozwój atrybutów / trening, starzenie się, emerytury i regeny** między
   sezonami.
3. **Rozgrywki pucharowe, puchary europejskie oraz wieloligowe awanse/spadki.**
4. **Przepięcie każdego z 380 meczów sezonu przez pełny tick-by-tick silnik z
   Etapu 5** (obecny runner sezonu używa szybkiego resolvera PRNG opartego na
   realnych składach `game/Data/`, podczas gdy pełny silnik tick-by-tick z
   Etapu 5 pozostaje niezależnie zweryfikowany na 2 pełnych meczach).
