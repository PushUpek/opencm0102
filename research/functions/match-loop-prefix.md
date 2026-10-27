# Pierwsza integracja rzeczywistej pętli — 2026-10-26

**Aktualizacja:** wspólne wejście live obejmuje pełne powiązania (419 RNG).
Kontynuacja tego wejścia w prywatnym x86 dochodzi do `006CFEBB` (433 RNG);
pierwsze recovery do `006CFFBE` ma osobny, jawnie syntetyczny dowód; [bieżący raport](../LOOP-LIVE-2026-10-26.md).
Poniżej zachowano zakres pierwszego profilu oracle do `006F4C62`.

Port: `src/sim/match/loop_prefix.odin`, `match_loop_step`.
Źródło: `006B98C0` i wykonywane przez nią oryginalne helpery.
Ten moduł zaczyna od wejścia pętli, a nie od lokalnej ramki decyzji.

## Połączony przebieg

1. Czyszczenie nieaktywnych slotów i jedenastu wskaźników wejścia.
2. Kontrola wcześniejszych gałęzi: koniec meczu, oczekujące zdarzenie,
   seria okresu, kickoff, wybór zdarzenia i aktywna faza. Pierwsza
   niepołączona gałąź zatrzymuje przebieg przed jej wykonaniem.
3. Zegar na rzeczywistych polach `+8ED0/+8ED2/+8ED4`, bez zerowania czasu
   migawki. Przejścia okresów wymagające skutków pozostają granicą.
4. `006F55C0` dla aktywnych zawodników w kolejności obu zespołów;
   wspólny stan PRNG, z zapisami wyników `006F44A0` do `+104..+10D`.
5. Bezlosowaniowe wyjścia `006BBE40`, czyszczenie `F5AA/F5A6` i `006CF750`.
   Ruch luźnej piłki pozostaje osobną granicą.
6. Prefiks `006F4AA0` pierwszego aktywnego zawodnika; stop na `006F4C62`.

Arena jest stanem nadrzędnym. Zegar, wynik, posiadanie i rekordy robocze
są synchronizowane do widoku `Match_State`. Stan PRNG jest wspólny dla
energii i kondycji. Nie wprowadza się przechwyconych wyników helperów.
Granica jest zapamiętywana: kolejne wywołanie nie zmienia stanu ani RNG.

## Usterki ujawnione przez niezależny oracle

- Kondycja czyta `staff+0x5D` przez wskaźnik `player+0x69`; stary port
  używał `player+0x6D`. Bufory oracle celowo rozróżniają oba rekordy.
- Mnożnik kondycji to binary32 `0.85` (`0x3F59999A`). Poprzedni kod
  używał literału binary64.
- Korekta `condition` musi zachować PC24/53/64 przed `__ftol`. Dla PC64
  binary64 zaokrąglało pośredni wynik do liczby całkowitej, dając błąd o 1.
- Energia pomijała zapisy wyników auxiliary rolls. Stan PRNG był zgodny,
  ale bajty zawodnika już nie.

## Dowody i odtworzenie

`make loop-oracle` ładuje kopię EXE do prywatnej pamięci osobnego procesu
x86, weryfikuje hashe i operandy relokacji z instrukcji, wykonuje oryginalne
`006B98C0` oraz jego helpery i zatrzymuje się przy `006F4C62`.
Nie uruchamia entrypointu gry ani nie podłącza się do działającego meczu.

- **36 przypadków, 0 różnic** w całym buforze **1 MiB** i końcowym PRNG.
- Obie strony, PC24/53/64, szybka i wolna gałąź zegara; czyszczenie
  nieaktywnych slotów, różne wyniki pomocniczych losowań i progi staff.
- 24 prefiksy podnoszą zegar i wywołują energię; wszystkie osiągają jeden
  prefiks kondycji. Nie oznacza to 24 zakończonych jednostek symulacji.
- Powtórzenie oryginału jest identyczne bajtowo. Mutacje zegara i RNG
  wykrywane; 36 kontroli niezmienności po ponownym wywołaniu na granicy.
- Cztery dodatkowe strażniki: koniec, oczekujące zdarzenie, kickoff,
  nieczytelny wskaźnik. Brak domyślnego zastępowania brakującej pamięci zerem.

[Raport](../experiments/loop-prefix-2026-10-26.json),
[pierwszy niezgodny wynik przed poprawkami](../experiments/loop-prefix-before-fixes-2026-10-26.json).
Korpus i pełny dowód instrukcji: `build/loop-prefix-original.bin` oraz
`build/loop-prefix-instruction-proof.json`. `make loop-prefix` sprawdza
zachowany korpus; checker został dodany do core.
Pełna przebudowa regresji: **139/139 PASS** —
[raport](../experiments/regression-loop-prefix-2026-10-26.json).

## Runner i granica odbioru

`make units55` używa teraz rzeczywistego prefiksu i kończy na pierwszej
granicy. Dla istniejącej migawki decyzji: **1 próba, 0 zakończonych
jednostek, zegar pozostaje 990, granica `006B9BEC`** (wybór zdarzenia
przed zegarem). Nie ponawia już decyzji 55 razy po `006CFE10`.
[Raport próby](../experiments/loop-real-attempt-2026-10-26.json).
To migawka decyzji, nie stan przed Kick Off.

Gałęzie wcześniejszych zdarzeń/faz, przejścia okresów ze skutkami,
pozostała część kondycji, przygotowanie i sortowanie kolejki oraz dispatcher
nadal nie tworzą pełnej pętli. Oracle nie pokrywa pow energii, gałęzi
`u8[1]>50` kondycji, wrapu tablicy RNG, kolejności miejsc RNG ani reszty x87.
Nie wykonano nowego live dla tego prefiksu.

**G2 pozostaje otwarta.** Następne dla normalnej ścieżki: kontynuacja
`006F4C62`, a potem przygotowanie kolejki; dla użytej migawki najpierw
blok `006B9BEC`. Rozszerzenie musi zachować kolejność i porównanie całego
stanu, bez przeskakiwania tych granic do gotowego fragmentu dispatchera.
