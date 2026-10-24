# Punktacja celu —006C955D..006C9613

Stan:2026-10-24. Port `src/sim/geometry/action_target_score.odin`
odwzorowuje bazowy czynnik7165B0, warunkowy bonus, kolejność i stan RNG,
wynikEDI oraz ewentualną zmianę komendy na-1. Uwzględnia brak źródła,
strefę70DF40, flagę, candidate+24, signed source+35, candidate+75 i+106.
Relacja5407E0 jest jawnym wejściem; pełny graf relacji nie jest portowany.

Oryginalny blok uruchamiany jest w izolowanym procesie z prawdziwymi
helperami. 24576 przypadków:po8192 dlaPC24/53/64,27921 losowań,
0 różnic i240 wykrytych mutacji. Baseline/observer,arena,CW i TOP zgodne.

Osobny `action_target_winner.odin` odwzorowuje wyłącznie006C983C..006C986B:
porównuje dolne16 bitów wyniku jako signed, zachowuje poprzedni wybór
przy remisie. 1024 sekwencje po32 dostarczone końcowe wyniki:32768/0,
84 mutacje. Nie wykonuje kwalifikacji ani iteracji prawdziwych kandydatów.

Ciągły dispatcher dochodzi teraz do006C9613:52/0,4770 RNG,75 mutacji,
52 perturbacje scratch. Sześć dopuszczonych wejść ma flag1, więc bonus
jest tu pomijany; bonus ma oddzielne pokrycie w oracle i live.

Kolektor live ma12 tymczasowych breakpointów. Self-test32/0,104 RNG;
rzeczywisty mecz32/0,67 RNG,3 wywołania relacji i1 zmiana komendy,
40 mutacji. Przywrócono12/12 instrukcji,odłączono debugger,error0.
Odtworzenie jest warunkowane zaobserwowanym wynikiem helpera relacji.

Samodzielnie zakończono sparing Bayern4–1United, a następnie przejście
kariery do28 lipca. Obserwator bez breakpointów zakończył się z żywym
procesem i bez zarejestrowanych wyjątków; wcześniejszej awarii nie
odtworzono. Jej przyczyna pozostaje nieustalona. Typ81 nadal nie wystąpił.

Odtworzenie:

```sh
python3 tools/penalty_oracle/run_action_target_score.py
python3 tools/penalty_oracle/run_action_target_winner.py
python3 tools/penalty_oracle/run_decision_execution_score.py
python3 tools/penalty_oracle/run_score_followup.py
python3 tools/runtime_probe/run_target_score_self_test.py
```

Raporty w `research/experiments/`: `action-target-score-result.json`,
`action-target-winner-result.json`, `decision-execution-score-result.json`,
`target-score-tracer-self-test.json`, `target-score-live-result.json`,
`score-followup-result.json`, `autonomous-score-series-result.json`.

Dodatkowo:surowe nazwyFF/FF w9 językach576/0,72 mutacje; sufiks klamer
po placeholderze pozostaje dosłowny zgodnie z oryginałem. Alias wiadomości
do pełnego slotu bez realokacji1024/0,126 mutacji. To nie zamyka pełnej
gramatyki,resolvera,GUI,pul ani dowolnych aliasów.

Nadal otwarte:klasyfikacja006C9613..006C978D,końcowy helper0070D690,
rzeczywista pętla i pełny selektor oraz dalszy caller006CFE10.
