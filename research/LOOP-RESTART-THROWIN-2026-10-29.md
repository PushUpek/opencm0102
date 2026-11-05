# Powrót autu i wybór adresata — 2026-10-29

Pętla przechodzi pełny osiągnięty aut006C4290, wraca do callera i wybiera
adresata przez rzeczywisty006C6A30 w stanie2. Zgodność do **00710BD1 po3451 RNG**.
Nadal **4 pełne /5 podjętych /55 żądanych** wywołań roota. Piąty obieg jest
częściowy; punkty3–4 i G2/G3 pozostają otwarte.

## Pochodzenie wejścia

Nowy wariant `loop-restart-live-20261028c-calendar-later-20261029-club-later-story-later`
rozszerza wcześniejszy jawny wariant kontrolowany o siedem surowych runtime ID
klubów z009D0230/34/38/3C/40/44 i009D0268. Nie dostarcza wyniku losowania ani
wyniku helpera. [Późniejszy stabilny odczyt](experiments/restart-story-live-20261029-raw.json)
zachowuje rekordy klubów i krajów jako kontrole identyczne z poprzednim
wariantem. PRNG procesu pozostał niezmieniony. Kolektor ponownie czyta wszystkie
ID i odrzuca zmianę danych; [kontrola odtwarzania kolektora](experiments/restart-story-collector-check-20261029.json)
potwierdza obie własności.

Metadane wejścia, capture, cleanup i manifest jasno opisują złożenie starego
held roota z późniejszymi odczytami. To nie jest jednoczesny capture ani nowy
wynik live. Oryginalne wejście20261028c pozostaje bez zmian; jego zmierzony
prefix live ma394 RNG. Dalsze odcinki wykonują się prywatnie w jednym procesie
oryginału oraz jednym stanie portu, bez resetu pomiędzy wywołaniami.

## Połączenie

Descriptor STY1 zawiera siedem surowych ID. Po zwrocie0069EB50 caller wykonuje
siedem rzeczywistych losowań(2), porównuje ID gospodarza i klasyfikuje kraj.
Dla tego wejścia nie wybiera dodatkowego komentarza. Ścieżka, która go wybierze,
zatrzymuje się przed rzeczywistym006D6F70 na006C68D1; nie zaliczono wykonania
tej alternatywy. Odczyt STY1 rozróżnia brak danych od prawidłowych zer.

`loop_restart_throwin` wykonuje licznik autów, signed clamp współrzędnych piłki,
rzeczywisty tryb2 selektora006CEB90 i połączenie istniejących modułów grid_move
oraz set_carrier. Selektor pomija bramkarza i nieaktywnych graczy; błędny slot
lub brak aux oznacza taką samą zmianę slotu naFF jak w oryginale. Każdy ranking
to signed WORD po x87 `__ftol(ability_E9 - 2*distance)` przy rzeczywistym PC53.
Tabela odległości zachowuje oryginalne float32, a remis utrzymuje wcześniejszego
kandydata. Inne tryby006CEB90 i nieobsługiwane dane nie dostają fikcyjnej decyzji.

Następnie dla wszystkich aktywnych graczy odczytywana jest właściwa mapa
ustawienia, wykonywany006F46B0 i rzeczywisty zapis007160E0(busy=0). Wybrany
gracz trafia do piłki;006F0630 przekazuje posiadanie, player+19C=200 i kąt
player+19A wynosi90/270. Cała arena tych zmian jest zgodna z oryginałem.

Po powrocie z autu i wznowienia główna pętla przechodzi zegar6→7 oraz22 kolejne
wywołania energii/kondycji. Osiągnięty dispatcher stanu2 konsumuje8EB2, buduje
świeży surowy kontekst wszystkich graczy i wywołuje istniejący pełny choice_caller
z selektorem54. Wynik: adresat slot7, komenda54, moved0, cel(6,7). Nie ma
podstawionej odpowiedzi ani podmiany strumienia RNG.

## Punkty porównania

| Odcinek | Granica | RNG | Pełne/podjęte |
|---|---|---|---|
| Wybór komentarza zakończony bez wywołania |006C4290|3012|4/5|
| Powrót selektora wykonawcy, slot6 |006C4316|3012|4/5|
| Pełny aut wrócił do callera |006C68F3|3012|4/5|
| Powrót do root-loop i wejście dispatchera |00710AAF|3418|4/5|
| Rzeczywisty wybór adresata stanu2 |00710BD1|3451|4/5|

[Raport integracji](experiments/restart-throwin-integration-20261029.json)
zapisuje hashe wejścia, źródeł i korpusów oraz obserwacje callera. Każdy punkt:
pełna arena1 MiB, uporządkowany RNG i zainicjalizowane wyjścia callera zgodne;
powtórzenie oryginału identyczne, przebieg bez obserwatorów identyczny.
Wyjścia wyboru adresata są porównywane tylko wtedy, gdy faktycznie wybrano
kandydata; przy NULL nie porównuje się niezainicjalizowanych bajtów wyjściowych.

## Walidacja

[Świeży wspólny checker](experiments/regression-throwin-loop-batch-2026-10-29.json):
**192/192 PASS**. Hash binarki nie zmienia się podczas przebiegu.
Testy przekłamań: **22/22,24/24,24/24,25/25,28/28**; w każdym po jednym
nieaktywnym odziedziczonym zakresie wyłączonym osobno. Obejmują brak STY1,
zmianę surowej klasy kraju wybierającą komentarz, zakres autu i zmianę surowej
umiejętności wykonawcy. Obie areny zmieniane są razem; wykrycie nie opiera się
na porównaniu pojedynczego oczekiwanego bajtu. Mutacje nie są dodatkowymi
przebiegami oryginału ani pomiarami live.

Archiwum pętli zawiera937 surowych plików i119 etykiet; audyt rejestruje335
kontroli. Wszystkich335 nie uruchomiono w tym kroku.
[Czyste odtworzenie siedmiu archiwów](experiments/loop-throwin-clean-restore-20261029.json)
potwierdza **1446 surowych i715 pochodnych plików identycznych** oraz zachowanie lokalnego
pliku o innej treści. Hashe EXE gry, runtime EXE, zapisu i RNG pozostają zgodne
z wartościami ochronnymi. Nie uruchamiano meczu ponownie ani nie zmieniano zapisu.

## Pozostała pierwsza granica

Kontynuować caller00710BD1→00710C4F: przenieść wynik wyboru do rzeczywistego
006FA250 i połączyć wykonanie komendy54 z istniejącym adapterem akceptacji.
Następnie usuwać pierwszą osiągniętą granicę w tej samej pętli. Nie wolno
składać oddzielnych wywołań w fikcyjny piąty pełny obieg.

W próbie eksploracyjnej bez tej granicy prywatny oryginał wykonał5 pełnych
wywołań i doszedł do0071272C w szóstym, ale port zatrzymał się wcześniej na
00710AAF. Ta niezgodna próba nie jest zaliczonym obiegiem ani pokryciem.
Następnie wyrównano punkty zatrzymania i uzyskano powyższe pięć zgodnych
porównań. Nadal obowiązują warunki G2(55 pełnych jednostek) i G3(co najmniej20
akcji tej samej klasy bez resetowania stanu).
