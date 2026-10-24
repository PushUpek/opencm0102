# Ciągły wybór i ryzyko obu graczy

Port: `src/sim/geometry/decision_execution_risk.odin`.
Oracle: `tools/penalty_oracle/run_decision_execution_risk.py`.
Raporty: `../experiments/decision-execution-risk-{acquisition,result}.json`,
`../experiments/decision-risk-series-result.json`, `decision-risk-static.json`.

## Granica i wejścia

Rzeczywisty dispatcher od007110BB, inicjalizacja i selektor kontekstu16,
skutek006F56C0 i CALL0070EDA1 prowadzą do006CFE10. Nowy odcinek
006CFEAC..006D00DB wykonuje oryginalne lookup0062ED70,
refresh0062C680,klasyfikację0062EC00 i hint0062ECE0 obu graczy.
Port otrzymuje surowe rekordy, daty, metadata i tabelę klas;
nie otrzymuje wyników helperów ani wyliczonych współczynników.
Info gracza+6D/2D i metadata+61/34 są odrębnymi wejściami.

Manager+0 wskazuje31-bajtowe rekordy; +4 tabelę48-bajtowych kontuzji;
+8 górny dopuszczalny indeks. Globalne wejścia: B63D28 manager,
AE2364 liczba rekordów, AE2C90 data bieżąca, AE2428 data scratch.
Indeksy i identyczność player/metadata sterują aliasami; drugi gracz
widzi zmiany wykonane dla pierwszego. Zachowana jest kolejność PRNG,
w tym rozgałęzienie drugiego ryzyka zależne od info pierwszego.

Obsługiwane są ciepłe rekordy oraz zimny refresh clubless bez ważnej
aktywnej kontuzji. Zimny klub i ważna aktywna kontuzja wymagają dalszego
portu. Fixture używa40 rekordów i9 kontuzji; osiem wariantów komórek,
0/1/2/5/11 kandydatów,odwrócenia,kopie i pomijane sloty.

## Dowody i odtworzenie

`python3 tools/penalty_oracle/run_decision_execution_risk.py --replay-existing`
sprawdza manifest i odtwarza istniejący korpus; bez flagi pobiera oryginał.
416 przypadków,42208 RNG,0 różnic,147 wykrytych mutacji. Pierwszy gracz:
120 wywołań,30 zmian rekordów;drugi:54 wywołania,21 zmian.
Zgodne pełne tabele,daty scratch,locals,argumenty,PRNG i stos+24.
Baseline,obserwowany przebieg i powtórzenie są identyczne.

Harness zatrzymuje ciało na006D00DB i używa epilogu006D0846 do
kontrolowanego odwinięcia. To nie dowodzi wykonania późniejszych zdarzeń,
normalnej kontynuacji callera ani zgodności pełnego meczu.

## Kolektor i otwarta próba live

`python3 tools/runtime_probe/run_first_risk_self_test.py` sprawdza kolektor
na izolowanym fixture oryginalnych instrukcji. Wynik32/0,32 refresh,
30 hint,179 RNG;przywrócone17/17 instrukcji,detach,normalny exit.
Kolektor zapisuje osobno pełną tabelę klas i wymagane rekordy kontuzji.
Checker odtwarza wynik z wejść przed wywołaniem;nie używa lookup/hint jako wejść.

Próba na uruchomionej grze nie jest zaliczona:0 przypadków,first-chance
0xC0000005 przy0090C510 i cleanup17/17,detach,error0.
Ponowne attach zwróciło5;obserwowany jest winedbg --auto208176.
Nie ustalono przyczyny wyjątku ani związku z kolektorem. Ekran został
przy16 min,St.Pauli0–1ManUtd i Resume Match;nie potwierdza responsywności.
Nie zmieniono EXE ani zapisów;hashe w raporcie serii.
Dalszy odbiór wymaga poprawnego live,replay i braku błędów cleanup.

## Uzupełnienie live — 2026-10-25

Poprzednia próba powyżej jest zapisem historycznym. Nowa poprawna próba:
32 rzeczywiste wywołania pierwszego ryzyka,151 RNG,0 różnic,33 mutacje.
PC53,31 razy second=null i1 raz second!=null; first zawsze niezerowy.
Nie wystąpił aktywny recovery ani zmiana wiersza. Nie zaliczamy tym
live drugiego ryzyka ani późniejszych zdarzeń.

Przywrócono17/17 instrukcji i odłączono debugger,error0. Po pomiarze
sprawdzono18 zakresów po8B względem oryginalnego PE,brak debuggera i działający
proces. Zrzuty pokazują wznowienie z pauzy16min oraz ponowną pauzę30min.
Raporty:first-risk-live-result.json i first-risk-live-session-result.json.
Wcześniejsza przyczyna wyjątku pozostaje nieustalona; nowa próba jej nie wyjaśnia.
