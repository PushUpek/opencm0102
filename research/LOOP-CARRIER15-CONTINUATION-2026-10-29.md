# Ósmy pełny obieg i kolejny odbiór piłki — 2026-10-29

Osiągnięta ścieżka selektora komendy15 jest połączona z istniejącym wynikiem
ruchu, komentarzem i powrotem do pętli. Wynik: **8 pełnych /9 podjętych /55
żądanych** wywołań roota w jednym procesie oryginału i jednym stanie portu.
Cała arena1 MiB, uporządkowany RNG i zainicjalizowane obserwacje są zgodne
do **006F7AAD po6619 losowaniach**. Dziewiąty obieg jest częściowy.
**Punkty3–4 oraz G2/G3 pozostają otwarte.**

## Selektor komendy15

Poprzednia granica006C8964 dotyczyła źródła2000520A (slot6) na(7,6),
z zapisaną akcją17, ale rzeczywistą komendą helpera15. Caller17 zakończył się
wcześniej; ten selektor nie dziedziczy jego zakresu. Nowa domena FF324>=14
pozwala wykonać osiągnięty współczynnik15; >=15 — jego bramkę; >=16 —
iterację po odrzuceniach i powrót z NULL. Starsze checkpointy zachowano.

Oryginalna tabela kieruje15 i16 do tego samego bloku bramki006C8D62.
Wykorzystano istniejący moduł współczynnika i bramki, z surowymi flagami,
rolami, stanem zawodnika i atrybutami; nie podstawiano wyniku wyboru.
Baza wynosi3 dla źródła w roli bramkarza,5 dla kandydata z flagą100 w stanie,
pozostałe przypadki mają10. Próg uwzględnia atrybuty10A+10D i odległość,
z właściwym zapisem float. Kolejność RNG odpowiada oryginałowi.

Rzeczywista lista ma **dwa elementy: slot28 (2000785E) i slot30 (20007BDA)**.
Pierwszy współczynnik wynosi0.13049302995204926, odległość13.210899353027344.
Osiągnięta baza to5; bound RNG=38, próg **6.789100646972656**, wynik **15**:
odrzucenie. Drugi kandydat także zostaje odrzucony. Od początku pierwszego
kandydata do powrotu selektora wykonuje się sześć RNG — po dwa współczynnika
i jednym bramki na kandydata. Rzeczywisty wynik to NULL; ranking źródła11,
komenda15, flaga0 są niezależnie porównane.

Zaakceptowany kandydat pozostaje granicą **006C8DE5** przed losowaniem
wariantu i dalszą oceną. Nowy przebieg nie potwierdza tej alternatywy.
Nie pozostawiono nieużywanego adaptera tej gałęzi jako rzekomo zwalidowanej
kontynuacji. Istniejące bloki rankingu i redukcji mogą zostać podłączone,
gdy ta gałąź zostanie rzeczywiście osiągnięta i porównana.

Po NULL działa istniejąca ścieżka wyniku15, komentarza1F48, zakończenia
ruchu i powrotu do callera. Następnie siódmy i ósmy obieg roota kończą się
bez resetu. Pięć checkpointów to pięć osobnych ciągłych wykonań od wspólnego
wejścia, a nie suma krótkich resetowanych fragmentów udająca jeden przebieg.

## Bramka kolejnego odbioru

W dziewiątym obiegu odbiór prowadzi do006F79CF. Źródło to20005744 (slot9),
wybrany uczestnik20006FA8 (slot23), jego wynik124 i komenda21. Flaga trybu
match+8EBB oraz pozycja wybranego uczestnika prowadzą do bramki pola
bramkowego. Porównano także zapisany wynik pierwszego helpera kierunku0
oraz wyjścia selektora.

Domena FF324>=18 łączy osiągnięty warunek006CB650 i flagę dodatkowego
kontekstu. Przy braku tych warunków wykonuje się RNG z signed progiem
player+31. W tym przebiegu nie dochodzi do komentarza2168 ani dodatkowego
RNG(3). Alternatywa z tym komentarzem pozostaje granicą006F7A25.

Po jednym dodatkowym losowaniu port i oryginał dochodzą do **006F7AAD**,
przed drugim wywołaniem006CFC60 z006F7AC7. Należy teraz zmapować argumenty
oraz inicjalizację trzech wyjść tego wywołania. Kolejność uczestników jest
odwrócona względem pierwszego adaptera kierunku, a komenda pochodzi z innego
argumentu. Dopiero po tym można podłączyć istniejący moduł helpera i
kontynuować dziewiąty obieg. Nie zastąpiono drugiego wywołania wynikiem0.

## Dowody i regresja

| Punkt | Granica | RNG | Pełne/podjęte |
|---|---|---|---|
| Współczynnik pierwszego kandydata15 |006C8B3C|5142|6/7|
| Próg i wynik pierwszej bramki15 |006C8DD2|5143|6/7|
| Powrót po odrzuceniu obu kandydatów |006F0E5D|5146|6/7|
| Osiem pełnych obiegów, bramka odbioru |006F79CF|6618|8/9|
| Bramka odbioru i wejście do drugiego helpera |006F7AAD|6619|8/9|

Wszystkie punkty powtórzono na końcowych źródłach. Powtórzenie oryginału,
wykonanie bez obserwatorów, arena i uporządkowany RNG są identyczne.
[Raport integracji](experiments/carrier15-continuation-integration-20261029.json)
zawiera obserwacje i hashe. Świeży wspólny checker: **215/215 PASS**, także
na wszystkich wcześniej zarejestrowanych scenariuszach
([regresja](experiments/regression-carrier15-continuation-loop-batch-2026-10-29.json)).

Testy przekłamań: **41/41,45/45,41/41,45/45,46/46 PASS**. Obejmują surowe
atrybuty kandydata28, wyłączenie domeny15 i surową flagę8EBB. Nieaktywne
przypadki są liczone osobno:2/2/2/1/1. W późniejszych punktach zmiana
atrybutu95, wcześniej nadpisywana, ponownie wpływa na rzeczywiste wykonanie
wyniku15 i jest wykrywanym przekłamaniem, nie automatycznym wyłączeniem.

Archiwum pętli zawiera1121 surowych plików i142 etykiety, rejestr audytu358
kontroli. [Czyste odtworzenie siedmiu archiwów](experiments/loop-carrier15-continuation-clean-restore-20261029.json)
potwierdziło **1630 surowych plików i807 pochodnych replay bez różnic**,
z zachowaniem różniącego się lokalnego pliku.

## Ograniczenia

Nie dodano odczytów live ani nie zmieniono surowego wejścia
`loop-restart-live-20261028c-calendar-later-20261029-club-later-story-later`.
Held root i późniejsze odczyty kalendarza, klubów oraz ID są jawnym wariantem
kontrolowanym, a nie jednoczesnym capture. EXE, zapis gry i tablica RNG są
niezmienione. Osiem pełnych prywatnych wywołań nie stanowi odbioru G2/G3,
pełnego meczu ani wszystkich alternatyw selektora i odbioru.
