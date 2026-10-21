# Live ciągłego dispatchera do 00711761 — 2026-10-21

Mecz Anderlecht–FC Haka, 1.08.2001, Champions Cup Qual.2 Leg 2,
Stade Constant Vanden Stock-Stadion, Brussels. Izolowana kopia EXE o hash
`0c78e7da6d0bcb4603fa179449bbe6d1b6b5e1c627a22c445d14d489bd9bff86`,
proces Wine `cm-analysis`, PID 340. Gra pozostała wyciszona (Sound Off).
[Tożsamość GUI](../experiments/anderlecht-haka-20261021-gui.json).

**32 rzeczywiste przebiegi `007110BB..00711761`, 673 zdarzenia RNG,
11 dopisań listy presji, dwa strzały, jedna zmiana źródłowego słowa `+39`,
zero różnic.** Dwa niezależne wykonania Odin identyczne. Dziewięć klas mutacji
wykrytych na każdym przebiegu, w tym bajtu `+100`. Cache bramkarzy porównane,
bez zmian w próbce. Tracer zakończył się bez błędu; oddzielny odczyt bajtów
potwierdził przywrócenie wszystkich **78 instrukcji**. Mecz po pomiarze
wstrzymano w 16. minucie przy 0:0 (2:1 w dwumeczu).

## Co pokrywa nowe rozszerzenie

Osiemnaście wywołań źródła ze strony 0 i czternaście ze strony 1.
Bajt `match+1AB+side` wynosił odpowiednio 2 lub 4; **wartość 5 nie wystąpiła**.
Jedno wejście miało signed delta −34 i wykonało korektę ocen gałęzi non-5;
pozostałe obserwowane delty to 0/90/95/98/99. Nie nazywamy tych bajtów
wynikiem meczu — to surowe signed wejścia ramki.

Nowe miejsce RNG `00711714` nie zostało wywołane, a `source+100` zachowano.
To dowód zgodności wykonanych ścieżek, obejmujący nową korektę oceny i
zachowanie bajtu, **bez dowodu live gałęzi RNG/dekrementacji**. Ta część ma
osobny dowód kontrolowany: sześć przebiegów tracera, 60 zdarzeń RNG, trzy
losowania nowego miejsca i dwie zmiany `+100`, zero różnic. Nowe mutacje
site/bound/result wykryto we wszystkich trzech aktywnych przebiegach.
Szerszy izolowany oracle portu obejmuje 27 648 przypadków.
[Kontrakt portu](decision-score-margin.md).

## Metoda i artefakty

Dodano opcję `--score-margin` do istniejącego tracera, akwizycji i checkera.
Stara granica `007116A7` pozostaje obsługiwana. Kontrolowany self-test ma
oddzielną nazwę raportu i binarki, a checker sprawdza zgodność końca zakresu
z manifestem. JSON adapter wykonuje nowy złożony port na surowym `record+5B`,
obu bajtach meczu i wynikach poprzedniego kroku; nie dostaje odpowiedzi RNG.

Porównanie obejmuje pełną znormalizowaną ramkę, 40 surowych rekordów,
64 KiB zmian netto meczu, cache, listy presji, BL, zachowany EBP, CW/TOP x87
oraz uporządkowane RNG z miejscem, głębokością, kandydatem, granicą,
wynikiem i stanami przed/po. Bajty odczytywane są na nowo przy każdym
wstrzymanym wejściu; poprzedni plan adresów nie dostarcza poprzednich wartości.
Regresja starszego sześciowywołaniowego live do `007116A7` nadal zgodna.

- [Replay live](../experiments/decision-margin-live-20261021-result.json).
- [Manifest akwizycji](../experiments/decision-margin-live-20261021-capture-result.json).
- [Przywrócenie instrukcji](../experiments/decision-margin-live-20261021-cleanup.json).
- [Rzeczywiste pokrycie](../experiments/decision-margin-live-20261021-coverage.json).
- [Kontrolowany tracer](../experiments/decision-margin-tracer-self-result.json).

```
python3 tools/runtime_probe/run_decision_full_capture.py --self-test --score-margin
python3 tools/runtime_probe/run_decision_full_capture.py --score-margin --label UNIQUE-LABEL --calls 32
python3 tools/runtime_probe/check_decision_full_capture.py decision-margin-live-20261021 --score-margin
```

Nową akwizycję uzbraja się dopiero po potwierdzeniu izolowanej gry i ekranu
meczu. Raw trace, snapshoty, tabela i oba replaye są w `build/` z nazwą próbki;
raporty utrwalają ich hashe. Pomiar dotyczy 32 wywołań, nie całego spotkania,
pełnego dispatchera ani instrukcyjnego dziennika zapisów.

## Próba uzupełnienia aktywnej gałęzi

2026-10-21: `run_margin_active_attempt.py` odczytuje warunek byte 5 na
rzeczywistym wejściu i nie zmienia danych gry. Ograniczone oczekiwanie 120 s
podczas drugiej połowy Anderlecht–FC Haka zakończyło się bez kwalifikujących
wejść. Zero zebranych wywołań nie jest replayem ani pokryciem gałęzi.
Debugger zakończony bez błędu; niezależnie potwierdzono przywrócenie 78 bajtów
instrukcji. [Manifest](../experiments/decision-margin-active-20261021-capture-result.json),
[odtworzone instrukcje](../experiments/decision-margin-active-20261021-cleanup.json).
Punkt 18 pozostaje otwarty; wymagany jest rzeczywisty scenariusz z tą gałęzią.
