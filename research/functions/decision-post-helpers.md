# Prefiks kierunku i dalsza obsługa roli — 2026-10-24

## Status serii

Punkty1,3–10 wykonane. Punkt2 jest **częściowy**: portujemy rzeczywiste
wczesne wyjścia `006CFC60 → 006E9820`, a aktywna ścieżka zatrzymuje się
przed `006E996E`. Pełne domknięcie tej funkcji nadal wymaga dalszego portu.
Nie zaliczamy pełnego callera, dispatchera ani zgodności meczu live.

## Co wynika z oryginału

`006CFC60` przekazuje siedem argumentów do `006E9820`, zmieniając ECX na
`match+F5B2`. Szósty argument wskazuje bajt ramki callera `+24`, który
funkcja zeruje **przed** sprawdzeniem pierwszego wskaźnika kontekstu.
Jeżeli ten wskaźnik jest null, rzeczywisty wynik AL wynosi0 i nie ma RNG.
Pozostałe dwa wskazane wyjścia pozostają nietknięte.

Przy aktywnym kontekście oryginał wywołuje `006BAB90`. Ta funkcja może
wyzerować/resetować obszar `match+475A..4769`; nie jest wyłącznie odczytem.
Następnie występują opcjonalne losowania z granicami signed `referee+28+15`,
`50-referee+24` i3. Ich wyniki powodują rzeczywiste wczesne powroty lub
przejście do `006E996E`. Zawijany word kontekstu `+8` zmienia się o-250,
+175 i opcjonalnie+25. Lokalna signed minuta to `clock/11`, a nie czas
przechwycony z późniejszego helpera.

Port `geometry.action_direction_prefix` odtwarza ten prefiks, reset stanu,
zmiany wordu, stan PRNG i uporządkowany dziennik RNG. Nie przyjmuje
zaobserwowanego wyniku helpera. Wewnętrzna granica nie udaje powrotu AL.

`geometry.action_post_helpers` po rzeczywistym wczesnym powrocie kontynuuje
caller. Obsługuje przygotowanie komentarza2168, ponowne wejście do routingu,
zapis target+198 i inkrementację byte+4. Odczyt `006C38C0` korzysta z
obliczonego zawodnika i aktywnej taktyki. Invalid signed slot zwraca0;
dla slotów0..10 czytamy low16 słowa roli. Po dwóch odpowiednich testach
maski korekta word target+35 wynosi59 albo70.

Dalsza ścieżka dochodzi do rzeczywistego wspólnego ogona albo granic
`0070F85B` / `0070F8B8`, przed nieprzeniesionymi switchami kodów akcji.
W ogonie trzeba dodatkowo dodać obliczony `selection.output2` do byte
target+2B. Tę zależność ujawniło pierwsze porównanie ciągłe; adapter bierze
ją z wcześniejszego portu selekcji, nie z nagranego stanu końcowego.

## Domena i stan wyjściowy

- PC24/53/64, nearest-even, wcześniejsze ograniczenia PRNG i numeryki.
- Dwa snapshoty446B, tożsamości wskaźników, side0/1; ten sam token wymaga
  identycznych snapshotów. Alias źródła i celu propaguje wszystkie zapisy.
- Rola pochodzi z dwóch tablic11 słów. Referee i faza prefiksu są jawnymi
  danymi wejściowymi; wynik `direction` zawiera zaktualizowany obszar fazy,
  word kontekstu i PRNG. Nie jest to pełna reprezentacja kontekstu meczu.
- Prefiks zeruje pierwszy bajt szóstego wyjścia. Izolowany oracle używa
  osobnych wskaźników wyjść; ich aliasy nie są objęte tym kontraktem.
- Dla wewnętrznej granicy `006E996E` nie ma przygotowanych argumentów
  kolejnego wywołania. Pola argc/args są wyzerowane.
- Parametry bajtowe komentarzy mają maskę255. Oryginał pozostawia w ich
  górnych bajtach wartości rejestrów; oracle normalizuje wyłącznie te bajty.

## Niezależna walidacja

1. `action-direction-prefix-result.json`:24576 przypadków,11442 RNG,
   11709 prawdziwych wczesnych powrotów,12867 granic `006E996E`,495 resetów
   fazy;42 wykryte mutacje. Wykonany oryginalny wrapper, guard i trzy miejsca
   RNG. Sprawdzone CW/TOP, stos i rejestry nieulotne, obiekty graczy/referee,
   cały snapshot meczu poza zadeklarowanymi zapisami oraz pełne słowa wyjść.
2. `action-post-helpers-result.json`:24576 kontrolowanych wejść do
   `0070EDA6`,20217 RNG,3930 prawdziwych powrotów callera;95 mutacji.
   1296 wyników RNG5=0,1788 przypadków aliasu,357 korekt59 i11991 korekt70.
   7209 wywołań z aktywnym kontekstem kierunku:7197 ograniczonych stopów
   przed `006E996E` oraz12 rzeczywistych wcześniejszych powrotów.
   Pozostałe14400-7209 wywołań kierunku mają pusty kontekst.
   Są świadkowie argumentu0, trybu niezerowego, komentarza2168 i RNG2=0.
3. `decision-execution-post-helpers-result.json`:422 przypadki ciągłe od
   `007110BB`,43446 RNG,zero różnic i300 wykrytych mutacji. Oryginał wykonał
   57 wywołań kierunku i60 odczytów roli. Wszystkie57 kontekstów kierunku
   w **tej ciągłej próbce** są null. 57 ścieżek dociera do `0070F85B`.
   36 rzeczywistych RET4 wykonuje także oryginalny zapis source+198=16
   w dispatcherze; poprzednia granica dawała33 takie powroty.

We wszystkich nowych oracle porównano baseline z obserwatorem oraz dwa
uruchomienia. Obserwator wywołuje oryginalne funkcje i nie dostarcza im
syntetycznych wyników. Przy ograniczonym stopie wewnątrz kierunku prywatny
harness odrzuca swoje ramki i zapisuje stan zawieszonego callera; nie
wykonuje kodu po CALL. Tego wyjścia nie liczymy jako RET helpera/callera.

Regresje:poprzedni post-route422/0,risk-loop24576/0,loop-events12288/0,
low-event24576/0; pakiety geometry,numeric,random,records przechodzą Odin check.

## Następne domknięcia

1. `006E996E..006EA41D`: power z wykładnikiem1.5, poprawki współczynnika,
   switch20 gałęzi i efekty dyscyplinarne. Zależności obejmują `005C6710`,
   `00716450` i `007164B0`; istniejący port `006BB950 → 00716450` nie dowodzi
   automatycznie zgodności w tym nowym kontekście.
2. Switche callera od `0070F85B` i `0070F8B8` oraz alternatywna ścieżka
   argumentu0 od `0071019A`. Przygotowanie tej granicy jest sprawdzone;
   jej dalsze wykonanie jeszcze nie.
3. `006D6F70`: audyt potwierdza filtr `006D60B0` (pomijany dla match8EB3=2),
   filtr pogodowy `006D5D80`, definicje18B od `00B68788`, zapis stanu meczu
   przy `006D70B9`, RNG przy `006D71B9` i rekurencyjny powrót przez
   `006D5D00`. Ten ostatni zmienia indeksy kolejki+6/+8. Minimalna dalsza
   analiza musi objąć oba filtry, definicje wiadomości2168/211D/2133, PRNG
   i własność kolejki przed wznowieniem callera.
4. Cleanup `00713CC5..` i epilog dispatchera wymagają prawdziwego prologu,
   SEH oraz listy z poprawną własnością. Obecna prywatna ramka testowa tego
   nie dowodzi. Live i pełny mecz nadal pozostają osobnymi bramkami.

## Odtwarzanie

```sh
python3 tools/penalty_oracle/audit_decision_post_helpers.py
python3 tools/penalty_oracle/run_action_direction_prefix.py
python3 tools/penalty_oracle/run_action_post_helpers.py
python3 tools/penalty_oracle/run_decision_execution_post_helpers.py
```

`--replay-existing` ostatniego runnera wymaga zgodnego hasha EXE oracle,
korpusu i źródeł natywnych. Korpusy są ignorowane w build/; drugi przebieg
i mutowane kopie są usuwane po poprawnym zakończeniu.
