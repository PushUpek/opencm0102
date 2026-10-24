# Ciągły wybór, oba ryzyka i zdarzenie poniżej4000

Port: `src/sim/geometry/decision_execution_low_event.odin`.
Rozwija [ciągłe ryzyko](decision-risk.md) o normalny stop006D0107 oraz
pełny oryginalny powrót niskiej gałęzi006D0104. Nie zamyka całego006CFE10.

## Kolejność i zakres

Dispatcher007110BB → inicjalizacja i selektor kontekstu16 → skutek006F56C0 →
rzeczywisty CALL0070EDA1 → prefiks006CFE10 → recovery/ryzyka obu graczy →
006D00DB: ścisłe źródło.field4D<4000. Oba ryzyka wykonują się wcześniej,
niezależnie od tego,czy kolejne zdarzenie zostanie przyjęte.

Niska gałąź wywołuje rzeczywisty006D0980(code=-1,severity=0,source,other=null).
Helper wykonuje losowania dopuszczenia i warunki signed licznika+F639.
Odrzucenie helpera również prowadzi do pełnego powrotu rodzica.
Przy przyjęciu aktualizuje pola źródła+1C/+1D/+4D/+55/+59/+D5,
flagę meczu+8EB5 i licznik;nie rejestruje dodatniego kodu zdarzenia.
Dwa losowania z bound0 zachowują miejsca w śladzie i nie przesuwają PRNG.

Port dostaje surowy licznik i flagę,nie decyzję dopuszczenia ani wyniki RNG.
`event_called`, `event.entered`, `full_return` i `continuation` są rozdzielone.
Stan poprzedniego selektora pozostaje przed zdarzeniem. Funkcja
`decision_execution_low_event_player` udostępnia końcowy widok dowolnego
z40 zawodników,bez dublowania całego składu w wyniku każdego kroku.

Dziedziczone są ograniczenia raw graph/recovery poprzedniego portu.
Przy dopuszczonym zdarzeniu pola numeryczne mają kontrakt istniejącego
`action_event`:zero lub skończone wartości bezwzględne2^-16..32768.
+D5 nie jest walidowane,gdy helper odrzuca zdarzenie lub gałąź jest normalna.
Zimne recovery z klubem/ważną aktywną kontuzją pozostaje poza domeną.

## Oracle i odtworzenie

```
python3 tools/penalty_oracle/audit_decision_low_event.py
python3 tools/penalty_oracle/run_decision_execution_low_event.py
python3 tools/penalty_oracle/run_decision_execution_low_event.py --replay-existing
```

Oracle przygotowuje rozszerzenie wcześniejszego harnessu przez asercje
pojedynczych transformacji;wygenerowane pliki trafiają do ignorowanego build/.
Nowe hooks nie dostarczają odpowiedzi helperom. Baseline z wyłączonymi
obserwatorami,przebieg obserwowany,powtórzenie i perturbacje scratch są zgodne.
Kontrolowana jest cała pamięć areny z dozwolonym footprintem,cały skład,
recovery,obie daty,argumenty,locals,PRNG,stos+24,CW,TOP i SEH.
Niska gałąź wykonuje niezmieniony oryginalny RET20 przy006D0104.
Normalna gałąź zatrzymuje się przed006D0107 i jest odwijana przez harness;
normalna kontynuacja rodzica/dispatchera nie jest jeszcze dowiedziona.

416 przypadków,PC24/53/64,42360 RNG i0 rozbieżności. Osiem wzorców
komórek/recovery jest skojarzonych z ośmioma polami źródła,nie stanowi
pełnego iloczynu wszystkich warunków. Każde pole jest osiągnięte15 razy:
4579FFFF przechodzi w15 zdarzeń;457A0000 i457A0001 w15 normalnych stopów
każde. Dodatkowo:1,10000,-4000,+0,-0.

75 wywołań zdarzenia:27 przyjętych,
48 odrzuconych;27 odrzuceń zachowuje ignorowany NaN w+D5.
185 mutacji wykrytych,w tym końcowe pola źródła,licznik/flagi,argumenty,
stan na granicy ryzyka i cztery nowe miejsca RNG. Rzadkie dopuszczenia przez
losowy wynik0 nie są deklarowane jako nowe pokrycie ciągłego zestawu;
oddzielny oracle `action_low_event` obejmuje szerszy zestaw24576 przypadków.

Raporty: [wynik](../experiments/decision-execution-low-event-result.json),
[pozyskanie](../experiments/decision-execution-low-event-acquisition.json),
[audyt bajtowy](decision-low-event-static.json).

## Stan pomiaru live

Pomiar pierwszego ryzyka poprzedniej serii nadal otwarty.
[Diagnostyka](../experiments/risk-process-state-result.json) potwierdza
aktywny debugger i zgodność17 miejsc kolektora oraz8 bajtów przy0090C510
z oryginalnym PE. To wyklucza pozostawione breakpointy w sprawdzonych
miejscach,nie ustala przyczyny wyjątku ani sprawności gry.
Nie zakończono debuggera,nie restartowano procesu i nie zapisano kariery.
GhidraMCP:BACKEND_UNAVAILABLE na8080;audyt wykonano z lokalnego EXE.
Bieżąca seria jest walidacją izolowanego oryginału,nie live ani pełnego meczu.
