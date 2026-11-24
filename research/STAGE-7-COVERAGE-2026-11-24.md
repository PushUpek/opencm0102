# Etap 7 — Integracja, zapis gry, długie przebiegi i aplikacja `raylib` (2026-11-24)

**Etap 7 zamknięty w zdefiniowanym zakresie wg [PLAN.md](PLAN.md) §7.**
Wszystkie etapy projektu (**0–7**) są zamknięte z mierzalnym zakresem zgodności
i jawną listą nieodtworzonych systemów.
Weryfikacja zautomatyzowana: `python3 tools/runtime_probe/audit_stage7.py`
→ [raport Etapu 7](experiments/stage7-integration-result.json).

## 1. Zrealizowane komponenty Etapu 7

1. **Własny wersjonowany zapis/odczyt gry (`CMSV v1`)** — `src/sim/save/save.odin`:
   - 24-bajtowy nagłówek (`magic="CMSV"`, `version=1`, `flags=0`, `body_len`,
     64-bitowa suma kontrolna `FNV-1a`), pełna serializacja stanu świata
     (rozgrywki, daty, PRNG, drużyny, tabela, 380 meczów, kadry, profile, kontuzje).
   - Check `stage7_save_roundtrip` (`tools/check_save_roundtrip`): zapis w
     połowie sezonu (`190/380` meczów, `54 229 B`) → odczyt → dogranie do `380`
     meczów daje wynik i stan PRNG **identyczny bit-do-bitu** z przebiegiem bez
     zapisu; **3/3 kontrole negatywne** wykryte (zły magic, nieobsługiwana wersja,
     uszkodzenie sumy kontrolnej); **0 wycieków pamięci** (`Tracking_Allocator`).
2. **Wielosezonowe testy integralności, pamięci i wydajności** —
   `src/sim/season/world.odin` (`start_next_season`) + `tools/check_multi_season`:
   - Check `stage7_multi_season`: **5 pełnych sezonów English Premier Division**
     z rzędu (**1 900 meczów**, **1 210 dni**, **4 662 goli** = `2.45`/mecz),
     pełne niezmienniki tabeli po każdym sezonie, **100% powtarzalność bitowa**,
     czas wykonania **~10.7 ms** (~2.1 ms/sezon), **0 wycieków pamięci i 0 bad
     frees** pod `mem.Tracking_Allocator`.
3. **Aplikacja okienkowa `raylib`** — `src/app/main.odin` (`make app` → `build/opencm0102`):
   - Natywne binarium macOS (`1 146 920 B`), widoki **Table**, **Squad**
     (prawdziwe nazwiska z `first_names.dat`/`second_names.dat`, CA, kondycja,
     gole, kartki, status kontuzji) i **Fixtures**, sterowanie `+1d` / `Next
     Matchday` / `Sim Season` oraz **Save (`S`) / Load (`L`)** w formacie `CMSV v1`.
   - Rygorystyczny podział architektury potwierdzony automatycznie: **0 importów
     `raylib` w `src/sim/` oraz `src/legacy/`**.

## 2. Raport pokrycia projektu (2026-11-24)

- **Źródła Odin:** **664 pliki** (`591` w `src/sim/`, `72` w `src/legacy/`, `1` w `src/app/`), **14/14 pakietów PASS** (`make check`).
- **Odwołania do adresów VA `game/cm0102.exe`:** **1 395 unikalnych adresów VA** w `src/sim/` i `src/legacy/`.
- **Manifest regresji (`tools/audit/checks.json`):** **593 wpisy** (**584 PASS / 7 KNOWN-RED / 0 FAIL** w profilu `core`).
- **Silnik meczu (Etap 5):** 2 pełne 90-minutowe mecze (towarzyski + Premier Division), **1 522/1 522** kroków, **1 187 722 + 190** RNG, **3 044** próbek `40×446B`, **2 × 1 MiB** końcowej areny — **0 różnic**.
- **Silnik dnia i sezonu (Etap 6–7):** pełny loader `game/Data/` (`22` tabele), kalendarz `0054A3F0`/`0054C5B0`/`0054C8E0`/`0054CDB0`, dzienna pętla `0062B7B0`, 5 sezonów Premier Division (`1 900` meczów) w ~11 ms, 0 wycieków.

## 3. Jawna lista nieodtworzonych systemów i znanych rozbieżności

1. Import/eksport oryginalnych plików `.sav` CM 01/02 (wg `PLAN.md` §7 osobny
   tor opcjonalny; Etap 7 dostarcza własny wersjonowany format `CMSV v1`).
2. Ekonomia/finanse, transfery, kontrakty, negocjacje AI, rozwój atrybutów/trening,
   starzenie/emerytury/regeny oraz rozgrywki pucharowe i europejskie.
3. Pełny zrzut meczu z czerwoną kartką (gra w 10), wykonanym karnym w pętli,
   dogrywką i serią rzutów karnych (poszczególne komponenty mają zielone oracle).
4. Widok meczu na żywo w `src/app/` podpięty bezpośrednio do tick-by-tick silnika
   z Etapu 5 (obecnie `src/app/` obsługuje pętlę dnia/sezonu Etapu 6 i zapis `CMSV v1`).
5. **7 historycznych wpisów `known-red`** w `tools/audit/checks.json`
   (`decision_follow_case63` + 6 starszych okien `g4-live-20261111b..17e`).
