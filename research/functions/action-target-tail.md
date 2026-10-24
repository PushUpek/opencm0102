# Klasyfikacja i końcowa punktacja celu

Stan:2026-10-24. OryginalnyEXE pozostaje niezmieniony.

`action_target_classify.odin` obejmuje006C9613..006C978D oraz odrzucenie
006C986B. Uwzględnia specjalną komendę37,zwężenie wyniku do signed16,
warunkowe losowania,komendę z bonusu i odrzucenie zależne od roli,
odległości i fazy. Metadane staff+5C i rola są jawnymi wejściami.
24576 przypadków,50118 RNG,1584 odrzucenia,0 różnic,103 mutacje.

`action_target_final.odin` obejmuje normalne powroty0070D690 dla17
komend,zmianę komendy i dwa niezależne bajty wyjściowe. Wartość tabeli
dystansu oraz rola są jawnymi wejściami. Domena:boisko0..8/0..11,
kąt meczu0..359,carrierNULL tylko przy21/37. Ścieżki diagnostyczne
pozostają poza kontraktem. 24576/0,67656 RNG,194 mutacje.

`action_target_tail.odin` łączy klasyfikację z końcowym helperem,
losowaniem signedAX,dodatkami kontekstu17/18,kwalifikacją przy niedodatniej
ocenie i ścisłą redukcją signed16. 24576/0,148791 RNG,15105 kwalifikacji,
11676 zmian,217 mutacji. Oryginał wykonuje pełny blok006C9613..006C986B;
nie podstawia gotowych ocen ani zwrotów helpera. Początkowy zwycięzca
jest wejściem;remisy zachowują wcześniejszy wybór. To jeden kandydat na próbę.

`action_target_iterator.odin` odwzorowuje samą kontrolę pętli komórki:
signed count,ujemny slot,status>=2,kolejność i diagnostykęNULL.
4096/0,11470 wizyt,4817 wejść do ciała,880 diagnostyk,28 mutacji.
Adapter obserwacji zastępuje ciało od006C8964 i wraca do oryginalnego
zwiększenia indeksu. Nie jest to pełny selektor wielu kandydatów.

`decision_execution_tail.odin` przedłuża ciągły dispatcher do wyniku
pierwszego kandydata w006C9889. 52/0,4809 RNG,6 rzeczywiście wybranych
celów,106 mutacji,52 perturbacje scratch,baseline/repeat i fizyczny stos
zgodne. Oryginał wraca z wybranym wskaźnikiem do0070ED8E. Skutek006F56C0
po wyborze,dalszy006CFE10 i pozostała akcja pozostają poza granicą.

Kolektor klasyfikacji:10 tymczasowych breakpointów,rekurencyjny RNG,
842-bajtowy rekord. Self-test32/0,62 RNG,5 odrzuceń,czyste zakończenie
procesu fixture. Live w nowym sparinguHSV–Man Utd:32/0,65 RNG,
1 odrzucenie,1 wywołanie roli i36 mutacji. Cleanup10/10,detach,error0.
To pomiar klasyfikacji,nie wszystkich kandydatów ani finalnego wyboru.

Dodatkowe rozszerzenia:francuskie przedrostkila/La z bajtem metadanych
0..5/default384/0,20 mutacji. Resolver encji nie jest jeszcze gotowy.
Alias223-bajtowej wiadomości przez jedną udaną realokację w miejscu:
256/0,56 mutacji. Oracle wywołuje oryginalnyCRT iHeapReAlloc;adres
musi pozostać identyczny. Początkowy blokOS ma zapas wobec logicznej
kolejki,więc przypadek nie dowodzi zgodności po przeniesieniu pamięci.
Błędy alokacji i odzyskanie bufora są dla tego aliasu odrzucane przed zapisem.

Odtworzenie:

```sh
python3 tools/penalty_oracle/run_action_target_classify.py
python3 tools/penalty_oracle/run_action_target_final.py
python3 tools/penalty_oracle/run_action_target_tail.py
python3 tools/penalty_oracle/run_action_target_iterator.py
python3 tools/penalty_oracle/run_decision_execution_tail.py
python3 tools/penalty_oracle/run_selector_followup.py
PYTHONPATH=tools/penalty_oracle python3 tools/runtime_probe/run_target_classify_self_test.py
```

Raporty w`research/experiments/`:action-target-classify-result.json,
action-target-final-result.json,action-target-tail-result.json,
action-target-iterator-result.json,decision-execution-tail-result.json,
target-classify-tracer-self-test.json,target-classify-live-result.json,
target-flags-hsv-live-result.json,selector-followup-result.json.

Nie zamknięto pełnego wyboru celu,całego caller006CFE10,gramatyki iGUI,
pełnych pul ani rzeczywistego zdarzenia81. Zgodność ograniczonych testów
nie stanowi dowodu równoważności całego meczu.
