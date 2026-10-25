# Critical path etapu 5 — jedna strona

Data: 2026-10-25. Podstawa: [audyt](AUDIT-2026-10-25.md),
[TODO wykonawcze](TODO-EXECUTION.md), [STAGE-5-TODO](STAGE-5-TODO.md#L1559).

To lista **15 rzeczy**, które naprawdę blokują M10. Wszystko inne jest
w [backlogu](BACKLOG-STAGE5.md). Każda pozycja ma zadanie T# i bramkę.

| # | Co | Zadanie | Brama | Źródło / stan |
|---|---|---|---|---|
| C0 | Czerwony `decision-follow case=63` — utrzymać jako regresję do czasu portu `006CD770` | T1, T12 | G0/G3 | [raport](experiments/decision-follow-case63-failure.json); `known-red`, nie regresja seed-0 |
| C1 | Scenariusz referencyjny + ślad `match-trace-v1` + comparator pierwszej różnicy | T5 | G1 | **zrobione**: [format](structures/match-trace-v1.md), comparator 6/6 mutacji; brak pełnego śladu meczu |
| C2 | Stan meczu z migawki bez GUI (M2), jawny raport pól | T6 | G1 | **zrobione w wariancie migawki decyzyjnej**: [match-slice](functions/match-slice.md); brak areny przed Kick Off |
| C3 | 11 jednostek zegara i pierwszy pionowy przebieg ze stubami | T7 | G1 | **zrobione jako jawna granica**: 1 krok decyzji + `006CFE10`; 11 jednostek wymaga C5 |
| C4 | Live 1 minuta i pierwsze porównanie | T8 | G1 | **deferred**: [raport](experiments/g1-live-blocked.json); brak aktywnego meczu i areny przed Kick Off |
| C5 | Pętla `006B98C0`: zegar, kolejki, gałąź okresu | T9 | G2 | **w toku**: port zegara `006B9E72..006B9EF3` + 6 testów; `006BD930` i kolejka otwarte |
| C6 | Przejścia okresów `006BD930`: przerwa, wznowienie, koniec | T10 | G2 | **w toku**: half-time/full-time 10/10; 1155/1320 i `006CE460` otwarte |
| C7 | Dispatcher `007109F0` + selekcja `007103E0` bez „controlled suffix” | T11 | G2 | 20 callees, 59 miejsc RNG; [M4](STAGE-5-TODO.md#L1602) |
| C8 | Wynik akcji `006CD770` — pierwsza klasa (podanie) | T12 | G3 | 19 call sites; port kończy się na `0070FC7B` **przed** skutkiem |
| C9 | Posiadanie, kolejka następnej akcji, ciągłe 5 minut | T13 | G3 | brak następnego kroku po akcji |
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
