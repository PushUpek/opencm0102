# Critical path etapu 5 — jedna strona

## Stan na 2026-11-07

**G3 zamknięta dla komendy 11.** Odcinek `h` daje 20 zgodnych łańcuchów
z wynikiem, posiadaniem i następną akcją w ciągu 69 kolejnych obiegów.
Zgadza się 53 963 losowań i 139/139 próbek pierścienia. Pierwsza granica
wypada po ostatnim łańcuchu, przy decyzji trenera `006E1090`.
**G2 otwarta na T10.** Odcinek `j` potwierdza 55/55 zwykłych
obiegów, końcową arenę, 42 364 losowania w pętli, 110/110 próbek
pierścienia i sześć losowań wywołującego. `halftime-edge` potwierdza
przerwę oraz pierwszy obieg po wznowieniu. Pomiar `full-regulation`
obejmuje 809 obiegów, 0→1015 i status 2. Port odtwarza 176 pełnych
obiegów i 139 199 losowań do `006EECB0`. Pozostaje też publikacja
`006D26B0` (99 RNG w odcinku `k`).
[Pomiar i odtwarzanie](LOOP-LIVE-G2-G3-2026-11-05.md)


Przeliczenie `006EECB0` jest podłączone po zmianie atrybutu `+17`, gdy wejście zawiera kontekst z tego samego zatrzymania. Adapter bieżącej areny: **264 wywołania / 121 440 porównań bajtów / 0 różnic** z x86, również po zmianie stanu i RNG. Stary korpus nie zawiera tego kontekstu, więc jego wynik 176 obiegów pozostaje bez rozszerzenia. [Dowody i następny krok](LOOP-REFRESH-INTEGRATION-2026-11-07.md).

Dalszy pomiar z kontekstem przeliczenia przechodzi **55 obiegów / 44 000 RNG / 110 próbek pierścienia i stanu**, bez różnic. Pełny wybór celu: **331 776 przypadków / 1 028 808 losowań x86**, zero różnic na jawnie zadanych losowaniach. Pierwsza pozostała różnica nowego śladu: zakres `00711EFC` w obiegu 55 (5386 wobec 5322). [Dowody i kontynuacja](LOOP-G2-SELECTION-2026-11-07.md).

Po zmianach z 22:38 (wrzut dla stanu 3, wolny przy `0x00710E14`,
`corner_takers`, `rank.terminal`) port zachowuje **63 obiegi / 44 554 RNG**
i tę samą różnicę; `make check` i prefiks 55 obiegów bez zmian.
Diagnostyka natywna obiegu 55 nie dała jeszcze oracle’a: harness faultuje
na korzeniach 5, 28, 29, 34, 54 i zgłasza niezgodność komentarza na 33.
[Weryfikacja](PROGRESS.md#weryfikacja-po-zmianach-2238-i-diagnostyka-obiegu-55-2026-11-07)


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


Aktualizacja: 2026-11-05. Podstawa: [pomiar live G2/G3](LOOP-LIVE-G2-G3-2026-11-05.md),
[ocena bram](GATE-ASSESSMENT-2026-10-26.md), [TODO wykonawcze](TODO-EXECUTION.md),
[STAGE-5-TODO](STAGE-5-TODO.md).

To lista **15 rzeczy**, które naprawdę blokują M10. Wszystko inne jest
w [backlogu](BACKLOG-STAGE5.md). Każda pozycja ma zadanie T# i bramkę.

| # | Co | Zadanie | Brama | Źródło / stan |
|---|---|---|---|---|
| C0 | `decision-follow case=63` — naprawiony, utrzymać regresję | T1, T12 | G0/G3 | [poprawka](REGRESSION-FIXES-2026-10-26.md); bieżący checker 422/422 na zachowanym korpusie; historyczne binarium zachowane |
| C1 | Scenariusz referencyjny + ślad `match-trace-v1` + comparator pierwszej różnicy | T5 | G1 | **zrobione**: [format](structures/match-trace-v1.md), comparator 6/6 mutacji; brak pełnego śladu meczu |
| C2 | Stan meczu z migawki bez GUI (M2), jawny raport pól | T6 | G1 | **zrobione w wariancie migawki decyzyjnej**: [match-slice](functions/match-slice.md); brak areny przed Kick Off |
| C3 | 11 jednostek zegara i pierwszy pionowy przebieg ze stubami | T7 | G1 | **zrobione jako jawna granica**: 1 krok decyzji + `006CFE10`; 11 jednostek wymaga C5 |
| C4 | Live 1 minuta i pierwsze porównanie | T8 | G1 | **zrobione dla odcinków live**: `gates-live-20261105c/g` startują z fizycznego odczytu tego samego odcinka; 40/55 obiegów i 31 801 RNG; formalne domknięcie T8 = decyzja D5 (TODO-EXECUTION) |
| C5 | Pętla `006B98C0`: zegar, kolejki, gałąź okresu | T9 | G2 | **potwierdzone w odcinku live `j`**: 55/55 obiegów, 42 364 losowania, pełna arena 1 MiB i 110/110 próbek pierścienia |
| C6 | Przejścia okresów `006BD930`: przerwa, wznowienie, koniec | T10 | G2 | przerwa i wznowienie zgodne w `halftime-edge`; pełny pomiar 990 gotowy (809 obiegów, status 2), port odtwarza 176 pełnych obiegów i 139 199 RNG do `006EECB0`; publikacja `006D26B0` pozostaje otwarta |
| C7 | Dispatcher `007109F0` + selekcja `007103E0` bez „controlled suffix” | T11 | G2 | **zrobione**: dispatcher i selekcja w głównej ścieżce, bez obejścia; 53 963 zgodne losowania w odcinku `h` |
| C8 | Wynik akcji `006CD770` — pierwsza klasa (podanie) | T12 | G3 | **zrobione dla komendy 11**: 29 wykonań live z wynikiem `AL` (1 w 26, 0 w 3), posiadanie puste po powrocie, następna akcja wskazana; brak porównania pełnej areny po akcji |
| C9 | Posiadanie, kolejka następnej akcji, ciągłe 5 minut | T13 | G3 | **20/20 pełnych łańcuchów live** i 69 kolejnych obiegów w odcinku `h` |
| C10 | Podania, przyjęcia, pojedynki, odbiory (M5) | T12/T13 | G3 | **częściowo**: przyjęcia, starcia, odbicia, przechwyty i powroty posiadacza portowane (komendy 11, 33, 55, 91, 54, drybling); brak pełnej klasy podań/pojedynków end-to-end |
| C11 | Strzały, bramkarz, bramki, wznowienia po nich | T14 | G4 | **częściowo**: ścieżka strzału `00700BD0`, korekta `00702050` i reakcja bramkarza `00700420` w śladzie live; bramki i wznowienia po nich nieporównane |
| C12 | Auty, rożne, wolne, karne, spalone; faule, kartki, kontuzje | T14 | G4 | **częściowo**: wznowienia, wrzut, wolny i wykonawca portowane jako komendy; karny, spalony, kartki i kontuzje brak |
| C13 | Zmiany, pozycje, zmęczenie, oceny w pętli (M7) | T15 | G4 | [M7](STAGE-5-TODO.md#L2337) |
| C14 | Koniec meczu, statystyki, przekazanie do etapu 6 (M8) | T16 | G4 | [M8](STAGE-5-TODO.md#L2347) |
| C15 | Dwa pełne mecze, dwa ślady, wyjaśnione rozbieżności (M10) | T17 | G5 | [M10](STAGE-5-TODO.md#L2368) |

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

Regresje na 2026-11-05: **455/455 core**, 314/314 korpusów pętli
i known-red 1/1; raporty [główny](experiments/regression-full-core-2026-11-05.json)
i [known-red](experiments/regression-20261105-202304.json).
Nie podnosić pokrycia za samą obecność fragmentu funkcji; inwentarz callees
z 2026-10-26 (25/50) wymaga przeliczenia na bieżącym grafie.
