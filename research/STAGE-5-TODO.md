# TODO zamknięcia etapu 5 — pojedynczy mecz

Stan: 2026-10-16. Zakres i bramka wynikają z [punktu 5 planu](PLAN.md).
Ta lista dotyczy całego etapu; krótsze serie wykonawcze są w
[PROGRESS.md](PROGRESS.md). Zamknięcie serii nie zamyka etapu.

## Ile pozostało

Nie mamy jeszcze samodzielnego silnika rozgrywającego pełny mecz ani pełnego
meczu porównanego zdarzenie po zdarzeniu z oryginałem. Większość pracy nad
właściwą symulacją akcji pozostaje przed nami. Liczba porównań małych funkcji
nie mierzy procentu gotowości całego meczu.

Mamy mocno sprawdzone fragmenty przygotowania: PRNG, pełny caller odświeżania
atrybutów, rzeczywiste migawki i jeden pełny replay wywołania na jego wejściach,
operacje taktyczne, lookup geometrii i predykat `006C3010`. Mamy również pomiary
zegara i dwóch granic okresów. Są to zależności przyszłego silnika; nie stanowią
jeszcze zintegrowanej inicjalizacji, schedulera ani przebiegu meczu.

Doszły port i 40 rzeczywistych wywołań `006C3950` oraz ograniczony podkrok
przygotowania dwóch zapytań przestrzennych dispatchera: 909 792 przypadki,
zero różnic obu wyjść i 234 zgodne rekordy formatu śladu v1. To częściowy
postęp M1/M4, bez wykonania pełnej akcji czy zamknięcia któregoś kamienia.
Szczegóły: [podkrok przestrzenny](functions/spatial-preparation.md).

Rozszerzenie `00711046..007110BA` obejmuje teraz `006CE110`: wybór cache
i trwałe zmiany wskaźników oraz pól slot/alternate-slot. Domknięto zależności
tej granicy i zaimplementowano port Odin. Oryginalny korpus: 12 288 przypadków
w PC24/53/64, identyczne powtórzenie; port: 1 044 480 porównań, 0 różnic,
246 obserwacji zmiany pól zawodników. Ślad v2: 240 zgodnych rekordów,
mutacje i brakujące dane wykrywane, v1 nadal obsługiwany. To dalszy częściowy
postęp M1/M4. Pomiar rozszerzenia w zwykłej fazie meczu Arsenal–Bolton (22.08.2001)
jest zakończony: 100 pełnych par, 8 500 porównań i ślad v2 bez różnic,
identyczne powtórzenie Odin, niezależnie potwierdzone przywrócenie breakpointów.
Zegar 62..200, pierwsza połowa; oba cache były ważne i nie zmieniały się,
bez zmian slotów. Odbudowę/unieważnienie i skutki w slotach potwierdza korpus
syntetyczny, nie ta próbka live. [Raport live](experiments/role-cache-live-01-result.json). [Analiza i raporty](functions/role-cache-step.md),
[kontrakt v2](structures/spatial-step-trace-v2.md).

Ślad zapisuje stan przed/po i zmiany netto w kolejności offsetów; nie jest
dziennikiem pojedynczych instrukcji zapisu. Wybrana granica nie czyta zegara
i nie losuje. Nie potwierdza więc wykonania gałęzi RNG, pełnej akcji, zmiany
wyniku ani zgodności całego meczu. Zewnętrzne warunki i dalszy dispatcher,
w tym zależność `006F9F90` z `006CB780`, pozostają poza portem.

Pozostałe prace ujęto w **10 kamieni milowych** poniżej. Nie są równej wielkości;
część ma już gotowe zależności. Nie jest to szacunek dziesięciu sesji, liczby
funkcji ani czasu. Rozmiar głównego dispatchera i graf jego zależności nadal
wymagają rozpoznania, więc wiarygodny termin lub procent nie są obecnie znane.

## Kamienie milowe i warunki odbioru

### M1. Powtarzalny scenariusz i porównywarka śladu

- [ ] Utrwalić scenariusze referencyjne: hash EXE i danych, stan początkowy,
  taktyki, składy, pełny stan PRNG oraz polecenia użytkownika z kolejnością
  zastosowania. Zweryfikować powtarzalność kontrolowanego zakresu oryginału.
- [ ] Zdefiniować format śladu i porównywarkę pierwszej rozbieżności: numer
  kroku, czas symulacji, zdarzenie, zmienione pola, wywołania PRNG i stan po kroku.
  Każdy odczyt/zapis potrzebny do replayu ma mieć źródło; brak danych jest błędem,
  a nie domyślnym zerem. Rozszerzać ślad wraz z mapowaniem kolejnych ścieżek.

Odbiór: dwa powtórzenia kontrolowanej sekwencji dają ten sam ślad; celowa zmiana
zdarzenia, pola lub stanu PRNG zostaje wskazana w pierwszym różniącym się kroku.
Dotychczasowe tracery obejmują wybrane funkcje, nie pełny przebieg spotkania.
Częściowy wynik: wersjonowane v1/v2 i porównywarka pierwszej różnicy działają
dla dwóch ograniczonych granic. Powtarzalność oracle i replayu Odin jest
sprawdzona; nie zastępuje to powtórzenia pełnej sekwencji meczu.

### M2. Kompletny stan wejściowy i inicjalizacja bez GUI

- [ ] Złożyć model meczu i adapter rzeczywistych wejść: zawodnicy obu stron,
  role i pozycje, atrybuty, taktyki, kontekst rozgrywek oraz wszystkie pozostałe
  zależności ujawnione przez używane ścieżki inicjalizacji.
- [ ] Połączyć gotowe odświeżanie z inicjalizacją; porównać stan przed pierwszą
  akcją i zużycie PRNG z oryginałem. Nie utożsamiać migawki meczu z portem jego
  tworzenia; jawnie wskazać, które dane są wejściem scenariusza.

Odbiór: program konsolowy z tych samych wejść tworzy zgodny stan startowy;
nie wymaga interakcji z oknem gry, żeby uruchomić własną symulację.

### M3. Zegar, kolejka zdarzeń i przejścia okresów

- [ ] Odtworzyć sterowanie pętlą `006B98C0`, kolejność aktualizacji, kolejki,
  doliczony czas i zależności od pauzy/poleceń. Oddzielić czas symulacji od czasu
  rzeczywistego. Domknąć istotne zapisy przez aliasy, nie tylko bezpośrednie.
- [ ] Zaimplementować i porównać przejścia okresów `006BD930`: wznowienie,
  przerwa, regulaminowy koniec oraz warunkowe przejścia do dogrywki/karnych.
  Zaobserwowane dotąd dwa przejścia nie pokrywają wszystkich tych gałęzi.

Odbiór: zgodna kolejność kroków i zmian stanu na zapisanych scenariuszach;
11 jednostek/min i zgodność samych progów nie wystarczają.

### M4. Wybór akcji, pozycje i posiadanie

- [ ] Uzupełnić graf `006B98C0 → 007103E0 → 007109F0`, stany dispatchera,
  selektory zawodników/celów, ruch i przejęcia posiadania. Zależności mapować
  według instrukcji i wywołań; znaczeń akcji nie wyprowadzać tylko z nazw.
- [ ] Portować małymi fragmentami z pełnymi wejściami, zmianami stanu i PRNG.
  `006F09B0`, `006C3010` i `006C3950` mają już porty i osobną walidację.
  Gotowe jest też przygotowanie przestrzenne oraz rozszerzenie przez `006CE110`
  ze skutkami cache/slot; ich raporty nie zamykają całego M4.
  Najbliższy krok: domknięcie kolejnej granicy dispatchera za `007110BB`
  (dalsza logika `006CE310` i jej
  rzeczywiste skutki); zakres ustalać z instrukcji i zależności.

Odbiór: spójna sekwencja wyboru i wykonania akcji, porównana z oryginałem;
nie tylko izolowane wyniki predykatów.

### M5. Otwarta gra i wynik akcji

- [ ] Odtworzyć podania, przyjęcia/prowadzenie, pojedynki i odbiory oraz ich
  wpływ na pozycje, posiadanie i kolejkę następnych zdarzeń.
- [ ] Odtworzyć strzały, interwencje bramkarza, bramki i wznowienia po nich.
  Porównać decyzje, wszystkie istotne skutki i kolejność losowań.

Odbiór: zapisane ciągi akcji dają te same zdarzenia i stan, w tym zmianę wyniku;
identyczny końcowy wynik przy innym przebiegu nie zamyka tego punktu.

### M6. Stałe fragmenty, przepisy i zdarzenia szczególne

- [ ] Odtworzyć auty, rożne, wolne, karne w meczu oraz pozostałe ujawnione
  rozstrzygnięcia przepisów, np. spalone; ustalić ich rzeczywistą kolejność.
- [ ] Odtworzyć faule, kartki, wykluczenia i kontuzje. Osobno pokryć logikę
  dogrywki i serii karnych, gdy scenariusz ją uruchamia.

Odbiór: przypadki oryginału dla każdej zaimplementowanej ścieżki, w tym skutki
dla składu i wznowienia. Widok kartki lub karnych w GUI nie jest walidacją portu.

### M7. Stan zawodników podczas meczu

- [ ] Połączyć zmiany zawodników i pozycji z właściwym momentem zastosowania,
  odświeżaniem atrybutów i ograniczeniami zmian/wykluczeń.
- [ ] Odtworzyć zmęczenie, kondycję, oceny oraz istotne modyfikatory w trakcie
  gry i ich wpływ na kolejne akcje; rzeczywiste zależności ustalić w analizie.

Odbiór: zgodne stany przed/po poleceniu i późniejszy przebieg, nie wyłącznie
zgodny caller odświeżania na osobnym zestawie danych.

### M8. Zakończenie meczu i stan przekazywany dalej

- [ ] Odtworzyć końcowe statystyki, wynik, oceny i aktualizacje zawodników oraz
  rekordów meczu, które wykonuje zakończenie spotkania.
- [ ] Wyznaczyć granicę między zakończeniem meczu a aktualizacją dnia z etapu 6;
  opisać kolejność i interfejs przekazania danych.

Odbiór: zgodny końcowy stan meczu i jego bezpośrednie skutki na scenariuszach;
pełny trening, transfery, finanse czy symulacja ligi nie są dopisywane do etapu 5.

### M9. Zintegrowany silnik bez GUI i rozdzielenie prezentacji

- [ ] Złożyć inicjalizację, kroki, polecenia i zakończenie w jeden program Odin
  uruchamiający pełny mecz konsolowo; usunąć zależność wyniku od GUI/raylib.
- [ ] Ustalić wpływ komentarza/dźwięku/prezentacji na PRNG oryginału. Zachować
  losowania wpływające na zgodność nawet przy braku prezentacji, zamiast
  zakładać, że można je pominąć lub przenieść do innego strumienia.

Odbiór: powtarzalny własny pełny mecz z tych samych wejść i PRNG, z wyjściem
w postaci śladu i stanu. Brak GUI nie może zmieniać wymaganej kolejności RNG.

### M10. Końcowa bramka zgodności etapu 5

- [ ] Porównać co najmniej dwa jawnie wybrane pełne mecze z oryginałem,
  na poziomie kolejności zdarzeń, istotnych zmian stanu i PRNG. W zestawie
  mają wystąpić bramki i zwykły koniec spotkania; dodatkowe zdarzenia szczególne
  pokryć scenariuszami celowanymi. To minimalny zestaw odbiorczy, nie dowód
  zgodności wszystkich możliwych meczów.
- [ ] Wyjaśnić i usunąć każdą pierwszą rozbieżność przed rozszerzeniem zakresu.
  Zapisać manifest scenariuszy, wyniki regresji oraz jawną listę niepokrytych
  warunków. Przegląd tej listy ma poprzedzać oznaczenie etapu jako zamkniętego.

Odbiór: silnik bez GUI oraz zgodne wybrane pełne ślady, zgodnie z bramką planu.
Testy statystyczne są dodatkiem; miliony zgodnych wyników pojedynczych funkcji
ani zgodny końcowy wynik meczu nie zastępują tej bramki.

## Najbliższy krok i zasady postępu

`006C3950`, złożony podkrok zapytań i pierwsza porównywarka są już gotowe
w opisanym zakresie. Teraz poszerzyć granicę o decyzję oraz skutki zdarzenia,
zaczynając od rozpoznania `006CE110`/`006CE310` i potrzebnych strażników
poprzedzających podkrok. Pozyskać pełne wejścia nowej granicy live i rozbudować
porównywarkę o rzeczywiste losowania oraz zapisy. Następnie rozszerzać odcinki
meczu, lokalizując pierwszą rozbieżność, aż do pełnego przebiegu.
Prace nad M1–M9 będą się częściowo przeplatać; numeracja określa rezultaty,
a nie obowiązek ukończenia wszystkich funkcji jednego obszaru przed kolejnym.
Każdy zamknięty punkt musi wskazywać kod, raport i niepokryty zakres.
