# Późniejsza nieudana alokacja i propagacja przez419AD0

## Dwa nowe kontrakty

1. Rzeczywiste786780/7863F0→785D40→945667/944E46 w CRT mode0,
   z sukcesami i błędem wybranej alokacji od1 do16.
2. Rzeczywiste419AD0→dystrybutory→kolejka→CRT aż do powrotu rodzica;
   druga trasa po utracie bufora ma celNULL albo nie wybiera odbiorców.

To rozszerzenie poprzedniego [kontraktu CRT](crt-heap.md), nie zamknięcie
całego punktu10/stage5 i nie1000 nowych kamieni TODO.

Oracle: `queue_heap_late.c`, `parent_queue_failure.c`; modele:
`parent_event_growing_queue` i nowy `parent_event_followup_queue`.
Runner: `python3 tools/penalty_oracle/run_queue_heap_late.py`.
[Raport](../experiments/queue-heap-late-result.json) zawiera korpusy, mutacje,
regresje, audyty oryginalnych instrukcji i hashe użytych źródeł.

## Granica alokacji i własność pamięci

CRT945667 nie jest adapterem. Oracle relokuje12 operandów CRT z kontrolą
starych wartości i dostarcza Windows imports dla prywatnej sterty. Udane
wywołania rzeczywiście wykonują HeapAlloc/HeapReAlloc; jeden wybrany import
zwracaNULL. newmode jest0 i handler nie ponawia tej próby.

Import seeding ustawia nowo przydzielone bajtyA5; to jawne wejście fixture,
nie twierdzenie o domyślnej zawartości pamięci Windows. Poprzedni prefiks
sprawdzamy bajt po bajcie przed powrotem importu. Oryginalny785D40 ustawia
ID/markery nowych100 slotów. Dziennik odróżnia żądanie total*223 od
zaokrąglonego do16 rozmiaru rzeczywiście przekazanego do Windows.

Po błędzie785D40:

- start/next nowej partycji i zwiększony total pozostają zmienione;
- bufor kolejki jestNULL, globalB67A34 jest0;
- wcześniejsze partycje, zapisy i counter nie są cofane;
- ostatnia udana alokacja nadal należy do callera i zawiera wcześniejsze zapisy.

Oracle zachowuje osobny wskaźnik właściciela, sprawdza HeapValidate i własność.
Nie używa NULL zapisanego w kolejce do inspekcji pamięci. Porównujemy dokładne
223-bajtowe destination, wszystkie metadane i hashe całych bloków; dodatkowo
native sprawdza nienaruszone stare bajty poza destinations i świeże sloty1..99.
Sloty nieprzydzielonej, ale opisanej już w metadanych partycji nie są odczytywane.

## Macierz dystrybutorów

10880 przypadków =2 trasy ×17 pozycji błędu ×5 pojemności ×8 wzorców
istniejących partycji ×8 profili counter/ID/marker. Pozycja17 jest kontrolą
sukcesu; jeśli wybrana pozycja nie zostanie osiągnięta, także następuje sukces.

Pojemności:0,100,200,800,1600. Wzorce: brak/wszystkie/parzyste/nieparzyste/
pierwsza połowa/druga połowa/jeden/wszystkie poza jednym, ograniczone
rzeczywistą starą pojemnością. Profil obejmuje ID0 i niezerowe, wrap counter,
duplikaty poprzedniego ID, marker0/1 i signed bit patterns unread. Oba
routingi mają16 aktywnych, pasujących odbiorców.

Wynik:10880/0;90488 zapisów,86964 prób alokacji,8512 błędów.
7888 błędów nastąpiło po udanym powiększeniu, a61488 zapisów przetrwało
późniejszy błąd. Wszystkie16 pozycji błędu i16 kończących odbiorców występuje.
1360 kombinacji wejść to grupy testowe, nie1360 punktów planu.

## Rodzic nie kończy po nieudanej dystrybucji

4080 przypadków =17 pozycji błędu ×5 starych pojemności ×6 tras rodzica ×8
profili counter/danych wiadomości. Wszystkie partycje początkowo nieprzypisane;
stara pojemność pozostaje osieroconym buforemA5. Trasy:

- aux>7500: broadcast;
- aux<=7500, identyczny kraj klubu i zawodnika: jedna wysyłka celowana;
- kraj klubu1, zawodnikaNULL: druga diagnostyczna próba zNULL;
- kraj klubu1, zawodnika2: drugi cel nie ma odbiorców;
- kraj klubuNULL, zawodnika1: wysyłka wyłącznie z419C42;
- kraj klubu2, zawodnika1: druga trasa nie ma odbiorców.

Oryginalny419AD0 ignoruje wynik pierwszego dystrybutora i może wykonać
419C42 po błędzie. W tych domenach druga trasa nie dotyka bufora kolejki,
więc rzeczywisty rodzic kończy się normalnie. Nie zatrzymujemy go sztucznie
przed drugim wywołaniem ani nie zastępujemy wyniku dystrybutora.

Nowy port zachowuje to zachowanie. Sam queue API nadal odrzuca ponowne
wejście z buffer_lost; warstwa rodzica dopuszcza późniejszą trasę bez enqueue.
Jeżeli po utracie bufora trasa wybierze odbiorcę, port zwraca unsupported
(blocked_call/ok=false). To jawna granica modelu: nie przypisujemy oryginałowi
tej bramki ani nie zakładamy, że taka trasa zawsze kończy się crashem.

Wynik:4080/0,32160 zapisów,36480 prób alokacji i3840 błędów.
Rodzic wrócił we wszystkich4080 fixture;1920 drugich tras nastąpiło po
błędzie pierwszej (640 NULL,1280 bez pasujących odbiorców).

Przy integracji ujawnił się dodatkowy efekt:7863F0(target=NULL) zeruje
B67A34 pod786460 także przy wszystkich udanych alokacjach. Uzupełniono
clears_delivery_global w modelu kolejki i rodzica. Cztery funkcje diagnostyczne
nadal są liczonymi adapterami, a ich tekst pozostaje poza kontraktem.

## Walidacja

Łącznie14960 nowych fixture bez różnic;1849+1235=3084 celowych mutacji
wyników wykrytych. Powtórzenia obu korpusów identyczne.25 świeżo zbudowanych
regresji (wcześniejsze23 oraz CRT i błąd pierwszej alokacji) bez różnic;
`odin check src/sim/records -no-entry-point` poprawny. Diagnostyka tekstowa
jest nadal adapterem. Nie zliczamy mutacji ani fixture jako osobnych kamieni TODO.

## Ograniczenia

- Pełny419840 z jego listą/PRNG nie jest częścią nowego ciągłego oracle.
- Druga trasa wybierająca odbiorcę po utracie bufora wymaga osobnej analizy
  istniejącej i nowej partycji oraz własności pamięci. Statycznie nowa partycja
  dochodzi do realloc(NULL), a istniejąca do odczytu785F43 z bazą buforaNULL;
  skutków tych dwóch ścieżek nie utożsamiamy. Obecne wyniki ich nie zamykają.
- CRT2/3, formatter784100, tekst diagnostyki i realny brak pamięci OS są otwarte.
- Nie ma nowego dowodu równoważności obserwowanego i nieobserwowanego oracle;
  sprawdzamy powtórzenia, ABI/CW/TOP/SEH i wymienione bufory/własność.
- Nie jest to walidacja reakcji81/expiry/live ani pełnego meczu. StarszeV/W
  nadal mają udane adaptery, dopóki nie zostaną osobno zwalidowane z realCRT.
