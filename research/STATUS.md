# STATUS — 2026-10-27

## Dwa pełne korzenie i kolejny ruch posiadacza — 2026-10-27, praca trwa

[Dowody integracji](LOOP-COMMENTARY-2026-10-27.md): ten sam proces oryginału i
stan portu kończą **dwa pełne korzenie `006B98C0` po 1584 RNG**. Próba żądająca
55 wywołań dochodzi w trzecim do **`006F0CCF` po 2157 RNG**: pełna arena 1 MiB
i uporządkowane losowania bez różnic. Nowy odcinek obejmuje odrzucony przechwyt,
pozycjonowanie oczekującego odbiorcy, odbiór w fazie 1, rzeczywisty komentarz
`21CC`, ponowny dyspozytor i wybór ruchu posiadacza. Granica `0071353C` ma także
zgodne aktualne wyniki i ramkę ABI (2154 RNG); sama granica `006F0CCF` nie ma
obserwatora lokalnych wartości ABI.
Z żądanych 55 wywołań podjęto trzy, ukończono dwa. V2/V3 pozostają jawnymi
syntetycznymi wywołaniami ze stabilnych surowych zrzutów zatrzymanej gry,
nie nowymi pomiarami live. Piąte archiwum: **284 pliki / 36 etykiet**.
Czyste odtworzenie pięciu archiwów: **791 surowych / 393 replay identyczne**.
Guards: przechwyt 108/108, routing 67/67, ruch i dwa pełne korzenie po 7/7.
Świeża regresja po zmianach: **115/115 PASS** (109 wcześniejszych i 6 nowych).
Następna granica: prefiks ruchu posiadacza w `006F09F0`, od `006F0CCF`.
**Punkty 3–4, 55 ukończonych jednostek i G2/G3 pozostają otwarte.**


## Kontynuacja komentarza — 2026-10-27, praca trwa

[Nowe wyniki i poprawki](LOOP-COMMENTARY-2026-10-27.md): dotychczasowe wejście live
przechodzi prywatnie do `006FFAB7` po 479 RNG, guards 101/101. Nowy jawnie
syntetyczny korzeń ze stabilnego zrzutu zatrzymanej gry przechodzi przez kolejkę
komentarzy do `006FFABC` (765 RNG), następnie przez skutki piłki do `006FFD85`
(767 RNG): pełna arena i ABI bez różnic. Naprawiono trzy rzeczywiste rozbieżności
powiązań/celu/strony punktacji i podłączono ogon sąsiada. Regresja 218/218 PASS
po poprawce starego oczekiwania testu celu potwierdzonej instrukcjami oryginału.
Trwa integracja `006CCB60 → 006F5C30`. **Punkty 3–4, kompletny tick,
55 ukończonych jednostek i G2/G3 pozostają otwarte.**


## Aktualizacja wspólnej pętli — 2026-10-27

[Nowa kontynuacja i dowody](LOOP-SELECTOR-2026-10-27.md): wspólna pętla przechodzi
przez rzeczywiste odrzucenie kandydata w selektorze `006C87E0` dla komendy `0x6C`,
recovery i ryzyko `006CFE10`, ich oryginalny powrót oraz zapisy, korekty i koszt
akcji do **006FCE73**. To samo zamrożone wejście live: **477 uporządkowanych
wywołań RNG, zero różnic** w prywatnym oryginale i porcie; cała arena 1 MiB,
88 lokalnych/ABI/obserwowanych wartości. Prefiks zmierzony live: 394 RNG bez różnic.
Jawnie syntetyczne PC24/64 również przechodzą do tej granicy po 477 wejść RNG.
**218/218 regresji PASS**, guards **93/93** przy ryzyku i **92/92** na końcu odcinka.
Checkpoint ryzyka ma jawnego callera `006FB512`; wcześniejsze wywołania tego
samego helpera przechodzą dalej, a usunięcie kwalifikacji jest wykrywane.
Nowe archiwum: 89 surowych plików / 11 scenariuszy. Łączne czyste odtworzenie
czterech archiwów: **508/508 surowych i 255/255 plików replay zgodnych**.
Następny krok to dalsze gałęzie `006FAD40` od `006FCE73`, końcowe skutki akcji
i powrót do dispatchera, potem dokończenie kolejki i korzenia.
Punkt 2 utrwalony. **Punkty 3–4, pełny tick, 55 ukończonych jednostek i G2/G3
nadal otwarte.** [Regresja](experiments/regression-loop-selector-2026-10-27.json).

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


Audytowany commit: `f42aa52`. Aktualna ocena i dowody:
[AUDIT-2026-10-26.md](AUDIT-2026-10-26.md).

**Następny krok T9 wykonany:** [rzeczywisty prefiks pętli](functions/match-loop-prefix.md)
łączy wejście, zegar, energię, statystyki i prefiks kondycji. Oracle x86:
36 przypadków, cały 1 MiB i PRNG, 0 różnic; granica `006F4C62`.
`units55` kończy po jednej próbie na pierwszej granicy (`006B9BEC` dla
migawki decyzji), bez fikcyjnych 55 jednostek. G2 nadal otwarta.
Pełna przebudowa regresji po tych zmianach: **139/139 PASS** —
[raport](experiments/regression-loop-prefix-2026-10-26.json).

**Po audycie:** [regresje naprawione](REGRESSION-FIXES-2026-10-26.md),
core **138/138**, dawny case 63 przechodzi na bieżących źródłach.
[Nowy port/live](PORT-LIVE-2026-10-26.md): 4 rzeczywiste wywołania,
135 RNG, 0 różnic; 78 mutacji wykrytych. Zakres: `007110BB..00711A87`,
nie ciągła minuta. T8 i G2/G3 pozostają otwarte.

Mamy porty funkcji i lokalne kompozycje, ale nadal brak ciągłej symulacji
pięciu minut i pierwszej klasy akcji porównanej end-to-end z oryginałem.
Nie podnosimy historycznego szacunku ~30% etapu 5 za liczbę commitów/helperów;
ten audyt nie wylicza nowego procentu.

| Brama | Stan | Warunek pozostały do odbioru |
|---|---|---|
| G0 | zamknięta; regresje uzupełnione | core 138/138; zachować historyczne repro i bieżącą zieloną regresję case 63 |
| G1 | operacyjnie zamknięta z T8 deferred | ten sam stan port/live; minuta porównana co jednostkę z RNG |
| G2 | otwarta | rzeczywista pętla, okresy i dispatcher; 55 jednostek bez nieportowanej gałęzi sterowania |
| G3 | otwarta | ≥20 akcji jednej klasy, wynik, posiadanie i następna akcja bez resetów |
| G4 | otwarta | przepisy, stan zawodników, przerwa/wznowienie i koniec 990 jednostek |
| G5 | otwarta | dwa pełne mecze porównane na poziomie zdarzeń, stanu i RNG |

## Co działa

- Core: 139/139 kontroli; dziewięć pakietów kompiluje się.
- Comparator: 6/6 mutacji; loader fixture z powtarzalnym digestem,
  40 zawodników/22 taktyki/216 komórek/2 kluby/96 wpisów.
- Caller wyboru i ciągłe fragmenty decyzji; pomocniki zegara/kolejek,
  kontrola okresów, reset/statystyki, części dispatchera i selekcji.
- Porty wyniku/następstwa akcji, posiadania, prób, energii, komentarza
  i wpisu kolejki; lokalne kompozycje `position_chain` i `emit_action`.
- Ghidra 8089 i dekompilacja działają; hash EXE zgodny z manifestem.

## Co blokuje kolejny gate

1. Starszy `match_step` pozostaje przekrojem decyzji do `006CFE10`.
   Nowy `match_loop_step` zaczyna od rzeczywistego wejścia `006B98C0`,
   ale nadal nie dochodzi do dispatchera.
2. `units55` używa nowego wejścia i zatrzymuje pierwszą granicę:
   1 próba, 0 jednostek na migawce; pełne 55 jednostek pozostaje do odbioru.
3. Fixture pochodzi z decyzji przy zegarze 990 i wyniku 2–1; zegar przekroju
   ustawiany jest na 0. Live i port nie mają wspólnego stanu startowego.
4. Skutki okresów i część selekcji/wykonania akcji nadal są granicami.
5. Pokrycie pętli wymaga korekty: pełny graf ma 51 bezpośrednich callees;
   stare 25/50 i listy JSON są niespójne. Nie używamy 50% jako wyniku audytu.

## Regresje i dowody

- [Core 139/139 po pełnej przebudowie](experiments/regression-loop-prefix-2026-10-26.json).
- [Case 63 po poprawce](experiments/case63-fixed-2026-10-26.json): trzy
  korpusy po 422 przypadki i dwa wykryte uszkodzenia kopii korpusu.
- Wszystkie 115 checkerów Makefile w core; `tactic-lookup` zielony.
- [Port/live](experiments/port-live-20261026-result.json): 4/4, 135 RNG,
  0 różnic, identyczny replay, przywrócone instrukcje.
- [Ghidra i pełny graf pętli](experiments/audit-ghidra-2026-10-26.json).
- [Historyczne porównanie port/live](experiments/g1-compare-2026-10-25.json):
  różne scenariusze, `partial_blocked_same_state`.

## Następne

Wykorzystać nowe wspólne wejścia port/live do integracji rzeczywistej kolejności
pętli z istniejącymi portami, a następnie portować pierwszą osiągniętą granicę.
Dopiero ciągły ślad 55 jednostek i porównanie zegara/kolejek/RNG odbierają G2.
Lista zależności: [CRITICAL-PATH.md](CRITICAL-PATH.md).
