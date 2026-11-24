# Etap 6 — Aktualizacja dnia i systemy sezonu (plan i mapa 005CCCD0)

Start: 2026-11-24 (po zamknięciu Etapu 5 / G0–G5 / M1–M10).
Podstawa: [PLAN.md](PLAN.md) §6, `game/cm0102.exe` SHA-256 `0c78e7da...9bff86`.

## 1. Zmapowana kolejność aktualizacji dnia w `cm0102.exe`

Główna funkcja aktualizacji dnia to **`0x005CCCD0`** (`0x005CCCD0..0x005CDDE0`,
4 368 B, wywoływana z `0x005CC6BA`); jej uproszczony wariant to **`0x005CC850`**
(`0x005CC850..0x005CCCD0`, 1 152 B, wywoływany z `0x00829FD9`).

Fazy wywołań wewnątrz `0x005CCCD0`:
1. **`005CD13C..005CD241` — rozgrywki i harmonogram dnia:** `0068D020`, `0068D1B0`,
   `00683EE0`, `0068D0D0`, `0068D040`.
2. **`005CD2D9..005CD353` — kolejka i uruchomienie meczów dnia:** `006B3C10`,
   `006B42A0`, `006B4360`, `0086DDA0`, `006B4190`.
3. **`005CD3BF..005CD959` — kluby, tabela ligowa i relacje:** `0053AB90`,
   `008C5880`, `004C7AC0`, `00795360`, `0054A3F0` (dzień tygodnia),
   `004A4850` (standings lookup — już w `src/sim/records/domestic_standings_lookup.odin`),
   `004CF5A0`, `0054CDB0` (różnica dat).
4. **`005CD9AA..005CD9E2` — zdrowie, kontuzje i kondycja:**
   - `00922EE0`
   - **`0062B7B0`** — dzienna pętla kontuzji i regeneracji (dla każdego
     zawodnika wywołuje `0062C680` → `0062E700` już sportowane w
     `src/sim/records/recovery_*.odin`; w dni robocze poza sobotą/niedzielą
     `0054A3F0 != 5 && != 6` losuje kontuzje treningowe),
   - `00556240`, `009035A0`, `00413540`.
5. **`005CD9E9..005CDB54` — finanse, transfery, kontrakty, newsy i AI klubów:**
   `005CE060`, `005CE2D0`, `005CE0B0`, `005FA850`, `005D5AE0`, `005D5F20`,
   `0076B100`, `00839E60`, `0083A780`, `0059B9C0`, `007A59E0`, `007A65D0`,
   `008B1730`, `005D6250`, `0079BF40`, `0084BE20`, `0068F9C0`, `0085B820`,
   `004190D0`, `00569ED0`, `005A5820`, `005D6D10`, `005D6AA0`, `005AFCE0`.
6. **`005CDB8D..005CDC49` — kalendarz, daty i zdarzenia okresowe:**
   `0054C8E0` (`sub_days`), `004A7F20`, `0058A890`, `00448E30`, `005CDE40`,
   `0054C5B0` (`add_days`).
7. **`005CDD8F..005CDDCF` — zapis historii/statystyk i przygotowanie następnej doby:**
   `00754A30`, `00757C70`, `0054BA20`, `00802F80`, `0068D520`.

## 2. Kolejność zadań Etapu 6 (S6-1 → S6-6)

- [x] **S6-1: Kompletna arytmetyka daty (`src/legacy/date/calendar.odin`)**
  - Port `0054A3F0` (`day_of_week`), `0054C5B0` (`add_days`), `0054C8E0` (`sub_days`),
    `compare`, `from_ymd`/`to_ymd`.
  - Weryfikacja: `tools/check_date_calendar` (`cases=2557 date_calendar=true mismatches=0`,
    zgodne z datami obu meczów G2/G4).
- [x] **S6-2: Pakiet czytnika bazy `game/Data/` (`src/legacy/db/loader.odin`)**
  - Pełny loader 22 sekcji `index.dat`, zweryfikowane offsety `Club` (581 B),
    `Club_Comp` (107 B), `Staff` (157 B), `Player` (70 B), `Non_Player` (68 B),
    `Name` (60 B).
  - Weryfikacja: `tools/check_db_load` (`tables=22 clubs=13214 staff=169342
    epl_clubs=20 mu_players=48 mu_non_players=21 mismatches=0`).
- [x] **S6-3: Dzienna aktualizacja zdrowia i kondycji (`0062B7B0` → `0062C680`)**
  - Złożenie gotowych komponentów `src/sim/records/recovery_*.odin` w pętlę
    dzienną `src/sim/day/recovery.odin` (`0062B7B0` → `recovery_active_partition`).
  - Weryfikacja: `stage6_day_recovery` (`days=14 players=40 weekend_skips=4
    weekday_trials=100 expired_day=5 mismatches=0`).
- [x] **S6-4: Tabela ligowa i zapis wyniku meczu (`src/sim/season/league_table.odin`)**
  - Terminarz Bergera (38 kolejek / 380 meczów), sortowanie Premier Division,
    dopisywanie wyników i pełne niezmienniki tabeli.
  - Weryfikacja: `stage6_league_table` (`teams=20 rounds=38 fixtures=380
    invariants=true mismatches=0`).
- [x] **S6-5 & S6-6: Kompletna doba i 1 pełny sezon Premier Division (bramka Etapu 6)**
  - `src/sim/season/world.odin` + `tools/run_season_sim`: ładowanie 20 kadr z
    `game/Data/`, dobór wyjściowych jedenastek AI, pętla dnia `step_day` w
    kolejności `005CCCD0`, 380 meczów (242 dni, 919 goli = 2.42/mecz,
    `repeat_identical=true`, `mismatches=0`; walidacja sezonu jawnie oznaczona
    jako statystyczna wg `PLAN.md` §6).
  - Raport końcowy: [stage6-day-season-result.json](experiments/stage6-day-season-result.json),
    [G6-STAGE6-DAY-SEASON-2026-11-24.md](G6-STAGE6-DAY-SEASON-2026-11-24.md).
