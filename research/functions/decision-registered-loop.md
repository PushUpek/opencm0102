# Ciągły dispatcher, wykonane zdarzenia i rejestr

Port:`src/sim/geometry/decision_execution_registered_loop.odin`.
Rozwija [granicę pierwszego wybranego zdarzenia](decision-normal-select.md)
o realne skutki helpera006D0980,rejestrację i pozostałą pętlę006D01FC.

## Interfejs i kolejność

Wrapper oblicza wcześniejszy dispatcher,zainicjalizowany selektor16,
skutek006F56C0,rzeczywiste argumenty CALL0070EDA1,prefiks i oba ryzyka.
Niska gałąź pozostaje wykonywanym ujemnym zdarzeniem bez registry.
Normalna gałąź przekazuje surowe ID/info2D,komendy signed16,zawodników po
skutku wyboru,wyliczone factor/kind/severity i bieżący PRNG do pełnego
`action_loop_events`. Wyniki helperów ani locals z pomiaru nie są wejściami.

Owner `^^records.Event_Registry` i allocator dostarczają rzeczywistą pamięć.
Każde kolejne zdarzenie i drugi indeks widzą zaktualizowane rekordy graczy,
partnera+31,licznik,flagę,registry i RNG. Ryzyko jest obliczone wcześniej;
normalna pętla zachowuje per-index locals zgodnie z oryginałem.
`loop_called` rozdziela normalną pętlę od wcześniejszej niskiej gałęzi;
`decision_execution_registered_loop_player` udostępnia końcowy widok składu
bez dublowania40 rekordów w wyniku. Stan poprzedniego wyboru pozostaje
oddzielnie dostępny przed skutkami normalnych zdarzeń.

Dziedziczone są ograniczenia recovery i reached numeric inputs.
Owner musi być dostępny dla normalnej pętli;wcześniejszy low-event go nie
używa. Allokacje muszą się udać;błąd późniejszej alokacji nie jest transakcją
ani dowodem cofnięcia już wykonanych zmian właściciela.

## Oryginał i własność

Oracle przekierowuje obserwowane normalne CALLs do wrappera wywołującego
prawdziwy006D0980. W baseline wszystkie te CALLs idą bezpośrednio do
oryginału. Nie ma stopu przed helperem ani dostarczonych odpowiedzi helperów.
Registry0062BE00,oryginalne listy,CRT new/malloc/free i rzeczywiste
HeapAlloc/HeapFree są wykonywane;obserwatory zapisują normalized ownership,
alokacje,zwolnienia i per-event snapshot.

Registry jest zasiane czterema rzeczywistymi węzłami z6-bajtowymi payloadami.
Pierwsze ID może już występować lub wymagać dopisania;ID partnera jest zasiane.
Prywatny heap registry jest przygotowany przed przebiegiem,lecz CRT i IAT
przełączają się na niego dopiero przy rzeczywistym CALL0070EDA1.
Wcześniejsze listy dispatchera nadal powstają i są zwalniane na jego heapie.
Po snapshocie registry wykonywany jest oryginalny teardown i sprawdzenie
każdej alokacji/zwolnienia;heap dispatchera jest przywracany przed kolejną
próbą. Teardown fixture nie jest dodatkowym zachowaniem gry.

Cała arena i registry,stan RNG oraz liczba HeapAlloc są identyczne między
baseline i przebiegami obserwowanymi. Sprawdzane są wcześniejsze ramki,
CW/TOP,stos+24 i znane rejestry. Oryginalne RET20 niskiej i normalnej pętli
pozostają wykonywane. Callera po0070EDA6 nadal kończy prywatny stop harnessu;
zapis source+198 i normalna kontynuacja dispatchera nie są tutaj wykonane.

## Porównanie i odtworzenie

```
python3 tools/penalty_oracle/audit_decision_registered_loop.py
python3 tools/penalty_oracle/run_decision_execution_registered_loop.py
python3 tools/penalty_oracle/run_decision_execution_registered_loop.py --replay-existing
```

422 przypadki,43326 uporządkowanych RNG,0 różnic,PC24/53/64.
Pierwsze416 rozwija poprzednią siatkę. Dodatkowe6 powtarza osiągane wejścia
wyboru z licznikiem7 i quiet NaN w+D5:helper odrzuca je bez dotykania pola
numerycznego i registry. W pozostałych celowanych normalnych przypadkach
licznik3 gwarantuje osiągnięcie skutków wybranego zdarzenia;sam wybór i RNG
pozostają rzeczywistym przebiegiem oryginału.

126 wejść006CFE10:75 wcześniejszych low-event i51 normalnych pętli.
W normalnej pętli12 CALLs helpera,kod1 przy006D055F:6 przyjętych i6 odrzuconych.
Trzy przyjęcia aktualizują istniejący kod1 z severity99 do100 i kończą z
field+4D źródła równym1;trzy dopisują nowy węzeł i payload.
6 rzeczywistych alokacji,3804 rzeczywiste zwolnienia w teardown całego korpusu,
21 wywołań iteratora rejestracji;bez wycieków i podwójnych zwolnień.
Drugi indeks jest odwiedzany33 razy,51 normalnych pętli wraca przez006D057D.

Odin wykonuje faktyczne alokacje,posiadane listy i cleanup. Porównuje końcowy
skład,flagi/licznik,pełną registry,ID/kody/severity,node links/cursor,kolejność
zdarzeń i RNG. Niezależny drugi replay obliczonych zdarzeń na drugim ownerze
sprawdza każdy native registry checkpoint;żadna uchwycona odpowiedź helpera
nie steruje tym replayem. Normalizowana tożsamość,rodzaj i kolejność alokacji
są zgodne;nie porównujemy identycznych rozmiarów hostowych struktur Odin
z pakowanymi14-bajtowymi strukturami Win32.

245 mutacji wykrytych,w tym checkpointy,końcowa registry,alokacje/zwolnienia,
wyjścia zdarzeń i odrzucone wejścia z ignorowanym NaN. Akwizycje powtórzone
są identyczne;replay odrzuca zmianę EXE,korpusu,native źródeł lub generatora.

Regresje:registry16384,registered-event12288,loop-events12288,
risk-loop24576,low-event24576;wszystkie0 różnic. Sprawdzone4 pakiety Odin.
Raporty:[wynik](../experiments/decision-execution-registered-loop-result.json),
[pozyskanie](../experiments/decision-execution-registered-loop-acquisition.json),
[audyt](decision-registered-loop-static.json),
[seria](../experiments/decision-registered-loop-series-result.json).

## Otwarty zakres

Ciągły zestaw normalnych zdarzeń pokrywa tylko kod1 i pierwszy indeks,
jeden CALL site,bez setterów,dwóch zdarzeń w jednej pętli i early returns.
Szersze samodzielne regresje nie zastępują ciągłego pokrycia tych warunków.
Nie dowiedziono nowej inicjalizacji pustego ownera/nowego headera w tym
korpusie,niepowodzeń alokacji,częściowych aliasów,zimnego recovery z klubem
lub aktywną kontuzją,pozostałych kontekstów ani pełnej kontynuacji callera.
Pomiar live pozostaje otwarty;wynik nie dowodzi pełnego meczu ani etapu5.
