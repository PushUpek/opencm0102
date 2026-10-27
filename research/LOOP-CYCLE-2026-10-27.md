# Kolejne iteracje wspólnej pętli — 2026-10-27

Punkty 3–4 pozostają otwarte. Praca trwa na rzeczywistym wejściu `006B98C0`,
ze wspólną areną i PRNG; każdy osiągnięty helper jest wykonywany albo zgłaszany
jako granica. Brak potwierdzonego pełnego ticka i 55 ukończonych jednostek.

## Potwierdzone kontynuacje

Poniższe wyniki dotyczą jawnie syntetycznego wejścia
`loop-recovery-composite-20261026`, zdefiniowanego w poprzednim raporcie.
To prywatne wykonanie oryginalnego x86, nie nowe pomiary live.

| Iteracja | RNG | Stop przed | Wynik |
|---|---:|---|---|
| action-selection | 434 | 006F0B11 | 0 różnic |
| movement | 435 | 006F3A67 | 0 różnic |
| movement-complete | 451 | 00714D40 | 0 różnic |
| selected-prefix | 453 | 007153CF | 0 różnic |
| selected-complete | 557 | 007109F0 | 0 różnic |
| dispatch-prefix | 558 | 007110BB | 0 różnic, 20 lokalnych wartości |
| pressure-step | 559 | 007111F9 | 0 różnic, lokalne wartości kontekstu/presji |

Raporty mają nazwy `research/experiments/loop-recovery-composite-20261026-<iteracja>-result.json`.
Porównanie obejmuje cały kanoniczny bufor 1 MiB, końcowy PRNG, uporządkowane
argumenty/stany/PC RNG i identyczne powtórzenie oryginału. PC24/64 tego samego syntetycznego wejścia przechodzą także cały odcinek
do presji (559 RNG). Pozostałe gałęzie wymagają dalszych wejść i wariantów.

## Połączone fragmenty

- Wybór zdarzenia po pierwszym recovery bez powtórzenia prefiksu RNG.
- Ruch bez piłki: kierunek, drugi krok, komórki zajętości, ekstremalny zawodnik,
  skan reakcji, koszt ruchu z oryginalnymi zapisami f32 i końcowy obrót.
- Osiągnięte gałęzie `00714D40`: gra bez piłki, powiązania, wybór celu i stany.
- Zagnieżdżona reakcja wraca do przerwanego skanu; nie gubi kolejnych zawodników.
- Wejście default dispatchera, raw kontekst wyniku i rzeczywisty port presji.

Przy prywatnym zatrzymaniu przywracana jest wejściowa lista SEH przed opuszczeniem
oryginalnych ramek. Dzięki temu zatrzymanie nie uruchamia MSVC-owych destruktorów
wyjątkowych pod MinGW. Nie zastępuje to żadnego wyniku helpera w symulacji.
Oryginalna presja używa własnego HeapCreate/HeapAlloc, zgodnie z istniejącym
samodzielnym oracle presji; alokacje nie są przechwyconymi odpowiedziami.

## Nowe pojedyncze wejście live

`loop-choice-live-20261027`: sparing FC Bayern–Man Utd, izolowany proces
CrossOver `cm-analysis`, korzeń `006B98C0`, budget 1, zegar **6 → 7**.
Przy zatrzymanym wejściu pobrano **188 regionów stanu i 288 regionów tylko do odczytu**,
pełny kontekst wyboru dla 40 slotów, tablice zarządcze i relacje. Wszystkie dane
odczytano powtórnie. Porównanie rzeczywistego prefiksu live: **394 RNG, zero różnic**;
6/6 mutacji wykrytych, trzy instrukcje przywrócone. Gra pozostaje na pauzie.

Poniżej prywatne wykonanie oryginalnego x86 **tego samego wejścia**, ze sprawdzeniem,
że 394 losowania live są dokładnym początkiem każdej kontynuacji:

| Kontynuacja | RNG | Stop przed | Wynik |
|---|---:|---|---|
| pressure-step | 405 | 007111F9 | 0 różnic |
| choice-step | 448 | 00711370 | 0 różnic |
| tactic-step | 448 | 00711442 | 0 różnic |
| action-score | 449 | 007116A7 | 0 różnic |
| score-margin | 449 | 00711761 | 0 różnic |
| distance-step | 449 | 007118EA | 0 różnic |
| late-step | 450 | 00711A87 | 0 różnic |
| normal-step | 450 | 00711B1A | 0 różnic |
| keeper-step | 450 | 00711D32 | 0 różnic |
| post-keeper | 450 | 00711F38 | 0 różnic |
| lane-step | 450 | 0071217D | 0 różnic |
| neighbor-entry | 450 | 00712292 | 0 różnic |
| neighbor-step | 450 | 007122CB | 0 różnic, trzy rzeczywiste wyniki f80 |
| neighbor-resolve | 450 | 00712559 | 0 różnic |
| random-score | 452 | 007126EE | 0 różnic, także rekurencja dużego bound |
| score-gate | 453 | 0071294B | 0 różnic |
| score-flags | 453 | 00712C91 | 0 różnic, osiągnięta ścieżka bez dodatkowych flag |
| direction-score | 454 | 00712D28 | 0 różnic, rzeczywisty wynik 00713E90 |
| final-margin | 454 | 00712DDA | 0 różnic |
| late-random | 457 | 007130A9 | 0 różnic |
| rank-step | 457 | 00713333 | 0 różnic, stan zero |
| pick-step | 461 | 0071345C | 0 różnic, także EBX/EDI |
| action-route | 461 | 007137B1 | 0 różnic |
| action-call | 461 | 007137DA | 0 różnic, pięć rzeczywistych argumentów |
| action-busy | 461 | 006FAD40 | 0 różnic, siedem argumentów i busy++ |
| accept-prefix | 462 | 006FADD2 | 0 różnic, dystans i lokalne wartości akcji |
| accept-score | 464 | 006FAF21 | 0 różnic, kara i próg kierunku |
| accept-rank | 466 | 006FB4D2 | 0 różnic, ocena akcji 0x3C |

Porównanie każdorazowo obejmuje cały kanoniczny bufor **1 MiB**, końcowy PRNG,
uporządkowane argumenty/stany/PC RNG, zainicjalizowane lokalne wartości dispatchera
oraz identyczne powtórzenie oryginału. Regiony tylko do odczytu muszą pozostać
bajtowo identyczne. Konteksty zawierają surowe dane i znormalizowane tożsamości,
bez przechwyconych odpowiedzi helperów.

## Sąsiad flags 2 i diagnostyka

Nowy `neighbor_move.odin` wykonuje gałąź flags 2/3: pominięcie własnej komórki,
rzeczywisty predykat kąta, raw occupancy, auxiliary RNG, zależność od strony/ręki,
preferencję poprzedniego celu i zapis najlepszego wyniku f32. Obecne wejście
osiąga **flags 2**, ocenia trzy komórki i zwraca brak wyboru. Sprawdzane są
kolejność komórek, każdy oryginalny wynik **f80** oraz poprzedni best f32.
Wywołanie x86 z obserwatorem i bez niego daje identyczną arenę, RNG oraz
zainicjalizowaną część ramki. Obserwator nie zastępuje wyników funkcji.

Jawnie syntetyczne warianty PC24 i PC64 tego wejścia także przechodzą do
`007122CB`: 450 RNG i trzy zgodne wyniki f80. Nie są dodatkowymi pomiarami live.
Flaga 3, aktywne losowania occupancy i pozostałe gałęzie nowego helpera nie mają
jeszcze potwierdzenia w tej serii. Korekta bramkarza na tym wejściu przechodzi
przez warunek pomijający dalszą część — nie jest to walidacja wszystkich jej gałęzi.
Późne ścieżki wymagające niepobranych bloków kalendarza są odrzucane, gdy zostaną
osiągnięte; brak danych nie jest zastępowany zerowym wynikiem helpera.

Naprawiony błąd diagnostyczny: `bounded_traced` rekonstruuje rekurencję na kopii
stanu; obserwator nie liczy już tej rekonstrukcji jako dodatkowego rzeczywistego
losowania. Same wartości i stan PRNG pozostają niezmienione.

## Wykonanie wybranej akcji — kolejna integracja

Ta sama arena i PRNG przechodzą przez rozliczenie sąsiada, ocenę i wybór akcji,
a następnie rzeczywiste wywołanie `006FA250` i początek `006FAD40`.
Podłączone są istniejące porty `00713E90`, `path_distance` i `cleanup_entry_busy`.
Nie są wstrzykiwane wyniki akceptacji ani wygrany selektora.

Caller przy `007137DA` przekazuje `(action, target, moved, tx, ty)`. Instrukcje
`007137C0` i `007137C7` odczytują istniejące lokale; nie zapisują ich. Kod akcji,
flaga i współrzędne są sprawdzane w ich używanym dolnym bajcie, wskaźnik celu
w całości po normalizacji. `006FA250` zwiększa `player+2B`, a do `006FAD40`
przekazuje `(x, y, action, &moved, target, tx, ty)`. Sprawdzana jest także
wartość dereferencjonowanej flagi. Ramka rodzica jest odtwarzana z rzeczywistej
ramki x86; po wejściu do helpera nie porównujemy EBX/EDI jako zachowanych ocen
dispatchera, bo helper zmienia te rejestry.

Nowe testy wykryły i pozwoliły poprawić:

- Odczyt wcześniejszej oceny po `PUSH` argumentu RNG: `[ESP+14]` w tym miejscu
  oznacza wejściowe `frame+10`, nie `frame+14`. Poprawiono dużą korektę oceny.
- Diagnostyka nowych stopów miała pusty nagłówek mimo zgodnej areny i RNG.
  Teraz zapisuje rzeczywistą liczbę przechwyconych lokalnych wartości;
  runner wymaga niepustej diagnostyki nowych kontynuacji. Wszystkie nowe
  odcinki powtórzono z aktywną diagnostyką.

Ostatnie porównanie ma **73 lokalne/ABI/obserwowane wartości**, 466 uporządkowanych
wejść RNG i całą arenę 1 MiB. Jawnie syntetyczne PC24/64 również przechodzą do
`006FB4D2`, po 466 RNG. Włączenie obserwatora wyników f80 nie zmienia stanu,
RNG ani porównywanych lokalnych wartości w żadnym z tych trzech przebiegów.

To walidacja osiągniętych gałęzi. Ranking dispatchera obejmuje tu stan zero;
inne stany zatrzymują się przed niezweryfikowaną potęgą CRT. Dodatkowe flagi
korekt, zerowa bramka RNG, silniejsza ścieżka późnej akcji i pozostałe grupy
kodów w `006FAD40` mają jawne granice. Ocena wewnątrz akcji dotyczy kodu `0x3C`;
nie stanowi uniwersalnego portu wszystkich grup akcji.

## Utrwalenie i regresje

- Dodatkowe archiwum wykonania akcji: `research/fixtures/loop-action-2026-10-27.zip`,
  **153 surowe pliki / 19 etykiet**, SHA-256 każdego pliku i całego ZIP.
- Czyste odtworzenie: **153/153 surowych i 76/76 plików replay identycznych**;
  odmowa nadpisania różniącego się lokalnego wejścia również sprawdzona:
  `experiments/loop-action-clean-restore-20261027.json`.
- Końcowa granica akcji: **77/77 mutacji wykrytych**, w tym każdy argument ABI,
  lokalna wartość akcji, wynik f80 oraz final i recursive RNG:
  `experiments/loop-choice-live-20261027-accept-rank-guards.json`.

- Pełna przebudowa po integracji wykonania akcji: **207/207 PASS**, zero
  brakujących checkerów/korpusów, build failures i znanych czerwonych:
  `experiments/regression-loop-action-2026-10-27.json`.

Łączne odtworzenie wszystkich trzech archiwów także sprawdzone: **420/420
surowych i 211/211 plików replay zgodnych**, z ochroną różniącego się wejścia:
`experiments/loop-all-clean-restore-20261027.json`.

Wcześniejsze zestawy kontrolne:

- Nowe archiwum: `research/fixtures/loop-cycle-2026-10-27.zip`, manifest SHA-256,
  **203 surowe pliki / 29 etykiet** (w tym syntetyczne wejścia źródłowe).
- `restore_loop_scenarios.py` weryfikuje wszystkie cztery archiwa i wszystkie pliki przed zapisem,
  zachowuje różniące się lokalne pliki i regeneruje kanoniczne corpora/RNG.
- Odtworzenie w pustym katalogu tymczasowym: **111/111 plików replay zgodnych**
  z workspace: `experiments/loop-cycle-clean-restore-20261027.json`.
- Testy uszkodzonych oczekiwań: **61/61 wykrytych mutacji**, w tym każdy wynik
  f80, poprzedni best, kolejność/komórka, lokalne wartości, final i recursive RNG:
  `experiments/loop-choice-live-20261027-neighbor-step-guards.json`.
- Zestaw po wyborze/korekcie bramkarza: **182/182 PASS**:
  `experiments/regression-loop-cycle-expanded-2026-10-27.json`.
- Końcowa przebudowa po dodaniu sąsiada: **188/188 PASS**, zero brakujących plików,
  build failures i znanych czerwonych: `experiments/regression-loop-cycle-final-2026-10-27.json`.

Oryginalny EXE, izolowany EXE oraz oryginalny `build/runtime-game/test.sav`
mają niezmienione hashe. Osobny tymczasowy zapis `test-loop-temp27.sav` utworzono
przy restarcie izolowanej gry; oryginalnego zapisu nie nadpisano.

## Pozostałe granice punktów 3–4

Nowsza iteracja przechodzi przez osiągnięte odrzucenie w selektorze `006C87E0`
dla komendy `0x6C`, ryzyko, jego rzeczywisty powrót i skutki akcji do
**006FCE73**, 477 RNG bez różnic, także syntetyczne PC24/64.
[Pełny opis, zakres i dowody](LOOP-SELECTOR-2026-10-27.md).
Dalej pozostają dalsze gałęzie akcji, powrót z `006FAD40` do dispatchera,
pozostałe aktywowane ścieżki, zdarzenia i komentarze, kolejka graczy i koniec korzenia.

Przesunięcie zegara i 22 wywołania energii są efektami prefiksu. Nie dowodzą
ukończenia ticka. **Punkty 3–4, 55 ukończonych jednostek oraz G2/G3 nadal otwarte.**
