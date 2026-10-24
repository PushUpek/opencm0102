# Inicjalizacja selektora i ciągłe wejście do 006CFE10

Stan: 2026-10-24. Rozszerzenie [pętli kontekstu16](action-selection-effect.md).
Wyniki obowiązują dla oryginalnego EXE o SHA256
`0c78e7da6d0bcb4603fa179449bbe6d1b6b5e1c627a22c445d14d489bd9bff86`.

## Nowy zakres

`action_target_initialize.odin` odwzorowuje006C87E0..006C8924:
wyzerowanie flagi (sprawdzane w oracle), stronę wynikającą z obecnego źródła
albo argumentu zapasowego, wcześniejszy powrót przy fazie-1 i dopasowaniu
cache, dystans oraz adres komórki. Strona jest bool(raw_side==0), nie prostym
odwróceniem najmłodszego bitu. Dla dystansu oryginał zawęża do signed-byte
wartości bezwzględne różnic współrzędnych, a przy niepoprawnym indeksie używa
oryginalnej stałej1000.0f. Następują oryginalne operacje x87 i zapisyf32.
Offset komórki wynosi0x215E+(x*12+y)*90. Sam port zwraca obliczenia;
nie zapisuje wskazywanego przez natywny argument bufora flagi.

Osobny oracle wykonuje rzeczywisty prolog i inicjalizację, zatrzymuje się
**przed** odczytem liczności komórki i korzysta z oryginalnego epilogu.
Nie dereferencjonuje potencjalnie niepoprawnej komórki. 24576 przypadków,
PC24/53/64,1137 wcześniejszych powrotów,0 różnic,37 mutacji.
Sprawdzono źródło obecne/NULL, strony0/1/2/128/255, surowe signed współrzędne,
cały obraz areny, flagę, stos,CW i TOP oraz identyczne powtórzenie.
Nie jest to dowód prawidłowego wykonania diagnostycznej gałęzi poza boiskiem.

`action_target_select.odin` przyjmuje pełną siatkę108 komórek z surowymi
signed licznikami i listami indeksów. Sam wyznacza stronę i komórkę,
normalizuje niedodatni licznik do pustej listy i wykonuje dotychczasowe
pełne ciało kontekstu16 wraz ze skutkiem po wyborze. Licznik>11, osiągnięty
NULL, niepoprawny token/indeks albo współrzędne spoza normalnej domeny są
odrzucane. Pełne ciało nadal wymaga obecnego źródła i normalnych helperów.

`decision_execution_select.odin` wiąże tę inicjalizację z rzeczywistymi
zawodnikami i cache po wcześniejszych etapach dispatchera. Adapter replayu
przepisuje surową siatkę; **nie wybiera sam komórki ani kandydatów**.
Ciągły oryginał i port:416 przypadków,510 wykonań ciała,54 wybory celu,
41599 RNG,0 różnic,82 mutacje i416 perturbacji scratch. Macierz pętli
pozostaje ta sama: osiem wzorców komórek,liczności0/1/2/5/11,duplikaty,
odwrotna kolejność i pomijane sloty/statusy. Nie obejmuje nowych kontekstów
wyboru poza16 ani pełnego ciała przy NULL źródła.

## Rzeczywisty caller i początek006CFE10

Audyt0070ED8E..0070EDA6 obejmuje osiem instrukcji. Caller pobiera match
zsource+19E, ładuje signed bajt komendy do **AX**, a potem wykonujePUSH EAX.
Starsze16 bitów nie są czyszczone: po powrocie selektora pozostaje w nich
starsza połowa tokenu zwycięzcy. Pięć rzeczywistych słów argumentów to:

1. token źródła;
2. 16;
3. token zwycięzcy lub0;
4. `(winner & 0xFFFF0000) | u16(i16(i8(command)))`;
5. 0.

`decision_execution_severity.odin` wylicza te słowa i przekazuje końcowy PRNG
wyboru do istniejącego samodzielnego portu `action_severity_prefix`.
Nie przyjmuje przechwyconych ocen, losowań ani wartości locals.
Również brak wybranego celu prowadzi do rzeczywistego wywołania prefiksu.

Nowy oracle dochodzi z007110BB przez przygotowanie akcji, zainicjalizowany
selektor, post-selection006F56C0 i **rzeczywisty CALL0070EDA1** do006CFE10.
Obserwuje pięć argumentów,ECX, sześć locals i pełną kolejność RNG.
Zatrzymanie jest w006CFEAC, przed pierwszym odczytem zawodnika/recovery.
Harness przeskakuje następnie do oryginalnego epilogu006D0846 i zatrzymuje
callera w0070EDA6. PrzyrostESP od wejścia callee do tego punktu wynosi24
(RET20 i adres powrotu). To kontrola ABI i odwinięcie fixture; **nie**
wykonanie całego ciała006CFE10 ani jego normalnego powrotu po zdarzeniach.

416/0,120 wejść do prefiksu,42157 RNG łącznie. Nowy fragment zużył558 RNG;
wszystkie dziesięć miejsc prefiksu wystąpiło, w tym obie warunkowe gałęzie
powtórnego losowania. Baseline/obserwacja/powtórzenie są zgodne,416 prób
scratch,128 mutacji wykrytych. Sprawdzane są też pełne obrazy40 zawodników,
frame rodzica i wszystkie wcześniejsze losowania. Pozostałe ścieżki
normalnego dispatchera nadal kończą się w poprzedniej granicy00711A87.

## Kolektor i live

Kolektor `trace_severity.c` ma13 tymczasowych breakpointów: wejście,
006CFEAC, wejście RNG i dziesięć miejsc powrotu RNG. Wejście RNG jest aktywne
tylko w obserwowanym prefiksie. Rekord484 bajty zawiera surowe argumenty,
match token,PC,PRNG przed/po,sześć locals i do10 uporządkowanych losowań.
Nie jest podmieniany wynik żadnej funkcji ani wywoływany kod zdalny.

Self-test:32/0,163 RNG,normalne zakończenie kontrolowanego procesu.
Live w tym samym sparingu St.Pauli–ManUtd:32/0,152 RNG,PC53,15 mutacji.
Oba pomiary:13/13 instrukcji przywróconych,detach=true,error=0.
W próbce live pierwszy argument był zawsze niezerowy, drugi zawodnik
był NULL w30/32 przypadków. Surowe drugie argumenty miały wartości
13/108/256/0xFFFFFFFF; **nie wystąpił tu caller kontekstu16** z ciągłego
oracle. To dowód zgodności niezależnego prefiksu live, nie całej nowej
kompozycji, wyboru celu ani dalszych skutków006CFE10.

Po pomiarze gra pozostała żywa na pauzie przy16 minucie,St.Pauli0–1ManUtd.
Gol na ekranie jest obserwacją oryginalnej gry,nie walidacją portu bramek.
EXE i zapis testowy pozostały niezmienione.

## Odtworzenie i granice

```sh
python3 tools/penalty_oracle/audit_selector_severity.py
python3 tools/penalty_oracle/run_action_target_initialize.py
python3 tools/penalty_oracle/run_decision_execution_select.py
python3 tools/penalty_oracle/run_decision_execution_severity.py
python3 tools/runtime_probe/run_severity_self_test.py
python3 tools/runtime_probe/audit_severity_live.py
```

Oba ciągłe runnery obsługują `--replay-existing` po sprawdzeniu hashy
korpusu,EXE,oracle i źródeł natywnych. Checkery bez optymalizacji używają
na macOS stosu64MiB,jak w poprzedniej serii. Nie uruchamiać dwóch instancji
tego samego runnera równocześnie.

Raporty:`action-target-initialize-result.json`,
`decision-execution-select-{acquisition,result}.json`,
`decision-execution-severity-{acquisition,result}.json`,
`severity-{tracer-self-test,live-result,series-result}.json` wexperiments;
`selector-severity-static.json` opisuje bajty pięciu audytowanych bloków.

Następne: pozyskać rzeczywiste recovery/manager/date wejścia po006CFEAC
oraz połączyć istniejące porty ryzyka z tą ciągłą ścieżką. Osobno pozostają
inne konteksty selektora, pełny selektor live, dalsze zdarzenia006CFE10,
source+198, pozostała akcja i pełny mecz Odin. Wcześniejsze zaległości
flag live,awarii i event81 nie są zamknięte przez tę serię.
