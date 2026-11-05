# Komenda54 i piąty pełny obieg — 2026-10-29

Port i prywatny oryginał wykonują **5 pełnych wywołań roota w jednym ciągu**.
Przy żądaniu55 zatrzymują się w szóstym, na **0071272C po4361 losowaniach**.
To wzrost z4 do5 pełnych obiegów, bez resetowania stanu ani RNG między nimi.
Punkty3–4 i G2/G3 nadal pozostają otwarte.

## Co połączono

Caller00710BD1→00710C4F przekazuje rzeczywisty wynik wyboru adresata do006FA250:
komenda54, moved0, adresat slot7, cel(6,7), wykonawca slot6. Port zapisuje status
54, wykonuje rzeczywiste zwiększenie busy i przechodzi przez istniejący adapter
006FAD40. Nie podstawia decyzji akceptacji, helpera ani wartości RNG.

Tabela rankingu dla54 używa signed WORD `player+186 - 2*distance_noise`.
Zapis lokalnej flagi1 pomija selektor przeciwnika oraz dodatkowe RNG(20)
w późniejszej bramce. Pozostałe moduły ryzyka, korekt, kosztu, klasyfikacji,
komentarza i lotu piłki pracują w tej samej arenie. Komentarz1F7B otrzymuje
wykonawcę, jego stronę, adresata, stronę adresata i signed parametr fazy;
wykonuje się istniejąca pełna kolejka komentarzy.

Komenda54 używa wariantu fazy z RNG(3), potem RNG(2) lub RNG(4). Osobny RNG(2)
ustawia parametr lotu bez dodawania1. Początkowo dodanie1 zmieniało licznik
lotu1C5 z prawidłowego3 na2 i prowadziło do późniejszej rozbieżności przy
kolejnym zawodniku. Porównanie dokładnie przy powrocie00710C54 wykryło tę
różnicę; po poprawce zgodna jest cała arena i3473 losowania.

Następnie oryginalny caller dispatchera i port wracają do głównej pętli.
Wykonanie komendy54 nie jest oddzielnym wywołaniem udającym część obiegu.
Dalsi zawodnicy i powrót roota należą do tego samego przebiegu; kolejna
nieprzeniesiona gałąź pojawia się dopiero w szóstym wywołaniu.

## Niezależne punkty porównania

| Odcinek | Granica | RNG | Pełne/podjęte |
|---|---|---|---|
| Przygotowanie akceptacji i jej argumenty |006FAF21|3454|4/5|
| Ranking54 i wynik po dwóch losowaniach |006FB4BC|3456|4/5|
| Efekty i klasyfikacja54 |006FD647|3464|4/5|
| Cała komenda wraca do dispatchera |00710C54|3473|4/5|
| Powrót roota i dalszy ciąg |0071272C|4361|5/6|

[Raport integracji](experiments/restart-command54-integration-20261029.json)
zapisuje korpusy, ich hashe, źródła i zakres pochodzenia. Każdy punkt porównuje
pełną arenę1 MiB, uporządkowany RNG oraz zainicjalizowane argumenty i wyniki
callera. Powtórzenie oryginału jest identyczne; przebieg bez obserwatorów
zachowuje identyczną arenę i RNG. W najdłuższym przypadku132 aktualizacje energii,
6 rozpoczętych kroków zegara i5 pełnych powrotów roota są zgodne.

## Poprawka zakresu obserwacji ABI

Nowa granica0071272C leży przed wywołaniem00713E90. Lokalny WORD dispatchera+AA
staje się jego wyjściem dopiero po LEA przy00712CBB i wykonaniu tego helpera.
Na wcześniejszej granicy stos zawierał poprzednie bajty, m.in.027F, a port miał0.
To nie jest wynik aktualnego callera. Ograniczono tę obserwację do punktów,
w których została już zainicjalizowana; nie wpisano027F jako wyniku portu.
[Dowód zakresu](experiments/restart-command54-local-lifetime-20261029.json)
opisuje konkretne adresy. Pozostałe zainicjalizowane pola, cała arena i cały
strumień RNG nadal są porównywane. Wcześniejsze rozbieżne próby nie są zaliczone
jako pokrycie; końcowy korpus pochodzi ze zgodnego powtórzonego wykonania.

## Walidacja i odtwarzanie

[Świeży wspólny checker](experiments/regression-command54-loop-batch-2026-10-29.json):
**197/197 PASS**; hash binarki i źródeł nie zmienia się podczas przebiegu.
Testy przekłamań: **38/38,40/40,26/26,27/27,83/83**; po jednym nieaktywnym
odziedziczonym zakresie odłożonym osobno w każdym punkcie. Próby obejmują
surowy atrybut odległościC5, surowy ranking186, wymagany kontekst komentarza,
brak domeny autu, oczekiwane argumenty, RNG, liczbę ciągłych wywołań i arenę.
Dla mutacji surowych danych obie areny zmieniane są razem. Brak domeny autu
zerowany jest w obu arenach, aby test nie przechodził tylko dzięki różnicy
bajtów deskryptora. Mutacje nie są dodatkowymi pomiarami live.

Archiwum pętli ma977 surowych plików i124 etykiety. Rejestr audytu ma340 wpisów;
wszystkich340 nie wykonywano w tym kroku.
[Czyste odtworzenie siedmiu archiwów](experiments/loop-command54-clean-restore-20261029.json):
**1486 surowych i735 pochodnych plików identycznych**, różniące się lokalne
dane chronione. EXE gry, kopia runtime, zapis i tablica RNG zachowują chronione
hashe. Stare wejście held20261028c pozostaje bez zmian.

## Granice wniosków i dalsza praca

Wejście to nadal jawnie sklasyfikowany wariant kontrolowany: stary rzeczywisty
held root oraz późniejsze odczyty kalendarza, klubów i runtime ID. Nie wykonano
nowego pomiaru live ani nie uzyskano jednoczesnego capture tych rekordów.

Pierwsza pozostała granica:0071272C, gałąź po zerowym wyniku bramki punktowej.
Należy przeprowadzić ją na rzeczywistych danych szóstego wywołania i usuwać
kolejne osiągnięte granice w tej samej pętli. Alternatywa komendy54 bez adresata,
pozostałe stany dispatchera i wybrany dodatkowy komentarz zachowują jawne
nieprzeniesione ścieżki. Nie zamknięto całego meczu ani wszystkich restartów.

G2 nadal wymaga55 pełnych jednostek, G3 co najmniej20 akcji tej samej klasy
bez resetowania stanu. Tego kroku nie należy przedstawiać jako odbioru punktów
3–4 ani G2/G3.
