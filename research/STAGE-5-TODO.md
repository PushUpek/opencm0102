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

Następna seria jest rozpoczęta: `006CE310` ma oryginalny oracle i port Odin
(262 144 przypadki, 1 572 864 porównań, 0 różnic, powtórzenie i sześć mutacji).
To dodatkowa zależność M4. Analiza
`006BCBD0` ma już oracle/port w domenie udanej alokacji na prywatnej
stercie Win32 (jawny tryb CRT 0): 1 536 przypadków helpera, zgodne skalary
i pełne kopie rekordów. Arytmetyka x87: 3 146 112 kombinacji, 0 różnic.
Cały krok `007110BB` do wyjść przed `007111F9` / `00711339` ma już oracle
i port: 3 072 zgodne przypadki, identyczne powtórzenie, 1 245 rzeczywistych
wywołań RNG (474 rekurencyjne), 13 wykrywanych mutacji. Ślad v3 obejmuje
pełną ramkę, listy i stan losowań: 144 zgodne rekordy, zachowana obsługa
v1/v2 i regresja wcześniejszych fragmentów. Tryb 4 wychodzi wcześniej bez
zapisu +29; pozostałe ścieżki obejmują zapis obliczonego słowa.
To częściowy postęp M1/M4, nadal bez pełnej akcji czy zamknięcia kamienia.
**Przechwyt i replay nowej granicy w meczu pozostają otwarte.**
Gotowy tracer przeszedł kontrolowany test na oryginalnym kodzie: 64 pary,
34 losowania (14 rekurencyjnych), 66 dopisanych kopii, 0 różnic względem
oracle i replay Odin. To przygotowanie narzędzia M1, bez nowego pokrycia live.
Poprzedni proces meczu zakończył się; ponownie uruchomiona izolowana kopia
wymaga przygotowania fazy meczu (obecnie narzędzie UI nie wiąże okna Wine).
[Przechwyt i ograniczenia](structures/decision-step-acquisition.md).
[Bieżąca analiza](functions/decision-continuation.md),
[format v3](structures/decision-step-trace-v3.md),
[raport kroku](experiments/decision-step-result.json).

Dalsza zależność M4 `006CC070` (korytarz komórek, rzeczywisty tryb 2
`006CD3D0`) ma pełny oracle i port: 839 808 przypadków, 0 różnic,
identyczne powtórzenie, pięć wykrywanych mutacji. To kolejny mały helper;
`006C6A30` z 24 bezpośrednimi zależnościami i dziewięcioma miejscami RNG
pozostaje do domknięcia. Nie zamyka to M4 ani otwartego pomiaru live.
[Analiza](functions/corridor-choice.md), [raport](experiments/corridor-result.json).

Dodatkowo domknięto pięć predykatów pozycji (459 008 porównań, 0 różnic)
i lookup 64-bitowych flag `007163C0 -> 005B5270` (16 384 przypadki,
32 768 porównań dword, 0 różnic). Odtwarzane są obie części EDX:EAX,
nie tylko wynik pokazany przez dekompilator. Porty relacji zostają użyte
ponownie; pełny graf i oracle `006C6A30` nadal otwarte.
[Stan zależności](functions/choice-dependencies.md).

Domknięto również `006CBC00 -> 006CD330 mode 2` (839 808 zgodnych
przypadków) oraz pełną `006F9F90` w jawnej domenie wejść: 98 304 przypadki,
0 różnic, 22 710 rzeczywistych losowań i 283 wejścia zależne od PC.
Port zachowuje próg x87, signed licznik i warunkowo niezmieniany wynik bajtowy.
Wybrane słowo tabeli kąta jest przechwytywanym wejściem; nie odtworzono jej
inicjalizacji ani całego wyboru kandydata. [Analiza](functions/angle-gate.md).
To kolejne zależności M4, bez zamknięcia M4 ani pomiaru live.

Łańcuch `006CB780 -> 006FA1E0 / 006F4650` ma już oryginalny oracle i port:
98 304 konfiguracje, 294 912 wyników i 196 608 porównań rzeczywistego progu/tagu,
0 różnic; powtórzenie identyczne, siedem mutacji wykrytych. Zachowano AL=0/1/2,
ścisłe/nieścisłe nierówności i pełne słowo taktyczne. Regresja całej bramki kąta
przeszła po wydzieleniu współdzielonego porównania.
[Analiza](functions/goal-predicate.md). Pełny wybór i live nadal otwarte.

Kolejne gotowe zależności M4: `006CBAD0`/`006BD5B0` (55 296 konfiguracji,
110 592 porównania, 0 różnic) i `006E1CD0` (20 480 przypadków, 0 różnic).
Zachowano dokładną kolumnę/kierunek, zero zamiast dodatniości licznika,
pełne słowo taktyczne oraz tożsamość null w lookupie. Powtórzenia identyczne,
mutacje wykrywane. [Predykaty](functions/forward-guards.md),
[lookup](functions/record-lookup.md). Duże zależności, pełny caller i live
pozostają otwarte.

Domknięto również `00713E90` i jego lookup kąta: 196 608 przypadków,
0 różnic dla zwrotu, zapisu short i obserwowanego progu/delty;
17 552 wejścia rozróżniają precyzje x87. [Kontrakt](functions/action-direction.md).
To nadal zależność M4, bez zamknięcia pełnego wyboru lub live.

Większy helper `006BCE80` ma już pełny oracle i port dla literalnych flag 0
używanych przez `006C6A30`: 12 288 przypadków, 0 różnic, 8 256 rzeczywistych
losowań i 80 538 porównanych ocen f80. 81 wejść zmienia wybraną komórkę
w zależności od PC; port zachowuje te różnice, remisy i zapis best jako f32.
Powtórzenie identyczne, 14 mutacji wykrytych. [Analiza](functions/neighbor-choice.md).
To dalsza zależność M4; pełny caller i live pozostają otwarte.

Domknięto osiągalny fragment potęgowania `006C76A1..006C76BD`:
180 konfiguracji PC24/53/64, flagi CRT, głębokości stosu i sticky precision,
0 różnic dla końcowego wyniku 2700/800/100. Obejmuje oryginalne
`00945FF0`, mnożenie przez 100 i `__ftol`; nie jest ogólnym portem pow.
[Kontrakt](functions/choice-power.md), [raport](experiments/choice-power-result.json).
Rodzina `00897DC0` została domknięta w domenie opisanej poniżej; pełny wybór i live pozostają otwarte.

Rodzina `00897DC0` ma teraz oracle i port w jawnej domenie poprawnych
rekordów: 12 288 konfiguracji / 36 864 porównania, 0 różnic. Obejmuje
wyznaczenie indeksu, rzeczywiste przejścia do rekordów nadrzędnych i oba
helpery dostępności. [Kontrakt i ograniczenia](functions/external-lookup.md).
Pełny graf/stany callera `006C6A30`, jego oracle/port oraz live pozostają otwarte.

Statyczny audyt całego `006C6A30` potwierdza bajty 2 093 instrukcji,
spójny stos przez pełny CFG, 89 CALL do 24 funkcji oraz dokładne wyjścia.
Pozostały 24 callerowe konwersje `__ftol`, akwizycja całego stanu i zmiennej
długości śladu RNG, pełny oracle/port oraz live.
[Kontrakt i kolejna seria](functions/choice-caller-audit.md).

Działa pierwsza akwizycja **kompletnego** wywołania `006C6A30`: 162 przypadki,
0 różnic bazowy/obserwowany i identyczne powtórzenie, 21 wyborów kandydata.
Odin odtwarza 1 722 zdarzenia RNG i sprawdza 2 529 konwersji; nie odtwarza
jeszcze pełnej punktacji ani wyboru. W nowszej serii poniżej domknięto pokrycie miejsc RNG/`ftol`; dodatkowe
ścieżki, pełny port oraz live pozostają otwarte.
[Format, wynik i luki](structures/choice-caller-acquisition.md).

Rozszerzona akwizycja ma 492 przypadki i obejmuje wszystkie bezpośrednie
miejsca RNG oraz wszystkie 24 `__ftol`: 31 800 losowań, 42 609 konwersji,
0 różnic bazowy/obserwowany. Port końcowej redukcji zgadza się dla 3 969
propozycji, w tym 522 remisów i do sześciu zmian zwycięzcy w wywołaniu.
Punkty nadal pochodzą z oryginału; pełny port punktacji/callera i live są otwarte.
[Format CCH2 i zakres dowodu](structures/choice-caller-acquisition.md).

Pełny caller obejmuje już wygenerowane rekordy: 588 przypadków,
0 różnic bazowy/obserwowany; 12 672 rzeczywiste zapytania odtworzone przez
port Odin, w tym 3 654 w nowej serii. Potwierdzono przejścia do rodziców,
oba helpery dostępności i atrybut właściciela 399/400; 16 mutacji wykrytych.
[Format CCH3 i domena](structures/choice-caller-acquisition.md). Nadal otwarte:
pełna domena stanu, samodzielna punktacja w Odin, integracja i live.

Pierwszy blok punktacji `006C6A30` jest już obliczany samodzielnie w Odin:
najbliższy przeciwnik, taktyka, pozycja i dwie sekwencje x87. Wszystkie
6 270 punktów kontrolnych w 588 wywołaniach są zgodne. Szerszy oracle:
62 784 przypadki / 251 136 porównań, 0 różnic; 3 702 zestawy wejść
dają wynik całkowity zależny od precyzji. [Kontrakt](functions/choice-initial.md).
Dalsze korekty punktacji, pełny stan, integracja i live nadal pozostają otwarte.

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
