# Critical path etapu 5 — jedna strona

## Wspólne wejście i dalsza kolejka — 2026-10-26

[Integracja i dowody](LOOP-LIVE-2026-10-26.md): pełne powiązania i `006BC030`
sprawdzone live (**419 RNG, 0 różnic**). To samo utrwalone wejście kontynuuje
w prywatnym x86 przez reakcje, pozycjonowanie, sąsiada 4/12 i kolejnych
zawodników: **433 RNG, 0 różnic**, granica `006CFEBB`.
Nowe pomiary drugiej połowy: **396/379 RNG**, 21 aktywnych zawodników;
naprawiony indeks statystyk timera 990. Wszystkie 13 profili x86 po 36
przebiegów bez różnic. Podłączone pierwsze recovery do `006CFFBE` sprawdzone
na **jawnie syntetycznym złożeniu** dwóch pomiarów: 433 RNG, sześć lokalnych
wyników x86, zero różnic i 6/6 wykrytych mutacji lokalnych wartości.
Punkt 2 ma utrwalone wejścia i replay. Punkty 3–4 nadal częściowe: brak
kompletnego ticka i 55 ukończonych jednostek; G2/G3 otwarte. Następne:
pojedyncze wejście live aktywujące recovery oraz `00714D40`/reszta kierunku.
Pełna przebudowa regresji: **163/163 PASS**: [raport](experiments/regression-loop-integrated-2026-10-26.json).


Data: 2026-10-26. Podstawa: [aktualny audyt](AUDIT-2026-10-26.md),
[TODO wykonawcze](TODO-EXECUTION.md), [STAGE-5-TODO](STAGE-5-TODO.md#L1559).

To lista **15 rzeczy**, które naprawdę blokują M10. Wszystko inne jest
w [backlogu](BACKLOG-STAGE5.md). Każda pozycja ma zadanie T# i bramkę.

| # | Co | Zadanie | Brama | Źródło / stan |
|---|---|---|---|---|
| C0 | `decision-follow case=63` — naprawiony, utrzymać regresję | T1, T12 | G0/G3 | [poprawka](REGRESSION-FIXES-2026-10-26.md); bieżący checker 422/422 na zachowanym korpusie; historyczne binarium zachowane |
| C1 | Scenariusz referencyjny + ślad `match-trace-v1` + comparator pierwszej różnicy | T5 | G1 | **zrobione**: [format](structures/match-trace-v1.md), comparator 6/6 mutacji; brak pełnego śladu meczu |
| C2 | Stan meczu z migawki bez GUI (M2), jawny raport pól | T6 | G1 | **zrobione w wariancie migawki decyzyjnej**: [match-slice](functions/match-slice.md); brak areny przed Kick Off |
| C3 | 11 jednostek zegara i pierwszy pionowy przebieg ze stubami | T7 | G1 | **zrobione jako jawna granica**: 1 krok decyzji + `006CFE10`; 11 jednostek wymaga C5 |
| C4 | Live 1 minuta i pierwsze porównanie | T8 | G1 | **deferred**: live 363–373 jest; [porównanie](experiments/g1-compare-2026-10-25.json) ma różne scenariusze; brak wspólnego stanu i kompletnego eksportu regionów |
| C5 | Pętla `006B98C0`: zegar, kolejki, gałąź okresu | T9 | G2 | [rzeczywisty prefiks](functions/match-loop-prefix.md): zegar/energia/statystyki/kondycja, 36 native przypadków bez różnic; granice `006F4C62` i `006B9BEC`; `units55` zatrzymuje pierwszą granicę |
| C6 | Przejścia okresów `006BD930`: przerwa, wznowienie, koniec | T10 | G2 | kontrola 25/25, `006CE460` i `006CE9C0` istnieją; skutki nie są w pełni wykonywane w pętli; brak przebiegu 990 i live po wznowieniu |
| C7 | Dispatcher `007109F0` + selekcja `007103E0` bez „controlled suffix” | T11 | G2 | router i fragmenty selekcji/defaultu istnieją; brak połączenia w głównej ścieżce oraz pełnego wykonania osiągniętych gałęzi |
| C8 | Wynik akcji `006CD770` — pierwsza klasa (podanie) | T12 | G3 | porty `006CD770` i `006CD490` z granicami istnieją; brak oracle rzeczywistych wejść i integracji end-to-end |
| C9 | Posiadanie, kolejka następnej akcji, ciągłe 5 minut | T13 | G3 | `set_carrier` i `emit_action` istnieją osobno; brak następnego kroku w ciągłej pętli, ≥20 akcji i porównania |
| C10 | Podania, przyjęcia, pojedynki, odbiory (M5) | T12/T13 | G3 | [M5](STAGE-5-TODO.md#L1619); tylko helper strzału |
| C11 | Strzały, bramkarz, bramki, wznowienia po nich | T14 | G4 | [M5](STAGE-5-TODO.md#L1623) |
| C12 | Auty, rożne, wolne, karne, spalone; faule, kartki, kontuzje | T14 | G4 | [M6](STAGE-5-TODO.md#L1629) |
| C13 | Zmiany, pozycje, zmęczenie, oceny w pętli (M7) | T15 | G4 | [M7](STAGE-5-TODO.md#L1639) |
| C14 | Koniec meczu, statystyki, przekazanie do etapu 6 (M8) | T16 | G4 | [M8](STAGE-5-TODO.md#L1649) |
| C15 | Dwa pełne mecze, dwa ślady, wyjaśnione rozbieżności (M10) | T17 | G5 | [M10](STAGE-5-TODO.md#L1668) |

## Czego ta lista nie zawiera

- pełnego modelu pul 419840 i błędów CRT,
- lokalizacji 3013, gramatyki, GUI,
- aktywnej reakcji 81 live,
- rzadkich aliasów wskaźników,
- kolejnych tysięcy przypadków już zielonych helperów,
- etapu 6/7 (dzień, sezon, zapis, raylib).

Te rzeczy są w [backlogu](BACKLOG-STAGE5.md). Jeśli któraś zablokuje C1–C15,
promujemy ją **jednym wpisem** z uzasadnieniem i linkiem do konkretnej
pozycji `STAGE-5-TODO.md`.

## Kolejność

```
C0 → C1 → C2 → C3 → C4        (G0/G1)
                 ↓
C5 → C6 → C7                   (G2)
                 ↓
C8 → C9 → C10                  (G3)
                 ↓
C11/C12 → C13 → C14            (G4)
                 ↓
C15                            (G5)
```

C0 jest równoległe i nie blokuje C1; wraca przy C8.

Regresje uzupełnione: core 138/138, w tym 115 checkerów Makefile i naprawiony
case 63. [Port/live](PORT-LIVE-2026-10-26.md): cztery wywołania fragmentu
decyzji na wspólnych wejściach, 135 RNG, 0 różnic; nie zamyka C4.
Nie podnosić pokrycia za samą obecność fragmentu funkcji; poprzedni inwentarz
50 callees pochodził z obciętej odpowiedzi Ghidry.
