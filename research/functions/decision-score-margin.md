# Następny spójny blok: 007116A7..00711761

Status: port Odin i izolowany oracle oraz ciągła integracja do `00711761` zakończone 2026-10-21.
Oryginalny EXE: `0c78e7da6d0bcb4603fa179449bbe6d1b6b5e1c627a22c445d14d489bd9bff86`.

55 instrukcji / 186 bajtów, wszystkie bajty zgodne z EXE. Sześć skoków
warunkowych/bezwarunkowych prowadzi wewnątrz zakresu albo do wspólnego
wyjścia `00711761`. Dwa calle: istniejący odczyt roli `006C38C0` i RNG
`0090CFC0` z miejsca `00711714`. Brak arytmetyki x87 w tym odcinku.

## Wejścia i zachowanie

- Źródło ESI: strona `+27`, wskaźnik meczu `+19E`, slot `+19`, rekord `+69`.
- Bajt meczu `match+1AB+side`, dokładne porównanie z 5.
- Dwa bajty ramki `+4A/+4B`, czytane jako signed i8; nie zwykłe unsigned wyniki.
- Ramka `+10/+30`: bieżące oceny całkowite.
- Rola źródła: tabela słów `match+8EBC+side*4`, dokładnie word 1,
  dopiero po sprawdzeniu niezerowego wskaźnika meczu. Nieważny slot oznacza rolę 0.
  Sam początek bloku dereferencjonuje mecz przed tym sprawdzeniem; port wymaga poprawnego niezerowego wskaźnika.
- Podpisany bajt `source.record+5B` przy gałęzi RNG i aktualny `source+100`.
- Bieżący stan generatora, tabela RNG i x87 PC dla samego helpera losowego.

Niech `delta = i8(frame[4B]) - i8(frame[4A])`.

1. Jeżeli `match[1AB+side] == 5`, oryginał dodaje `3000*delta` do `frame+10`
   i podwaja `frame+30`, z zawijaniem 32 bitów. Dokładna rola 1 kończy blok.
   W pozostałych przypadkach losuje z granicą
   `2*(3*delta + i8(source.record[5B]))`. Wynik mniejszy od 1 dekrementuje
   bajt `source+100`, modulo 256; nie ma dolnego ograniczenia.
2. Przy innym bajcie meczu, tylko `delta < -2` dodaje `3000*(delta+2)`
   do `frame+10` i podwaja `frame+30`. Ta gałąź nie losuje i nie zmienia `+100`.

Nie nadajemy jeszcze znaczenia domenowego bajtowi `match+1AB+side` ani
`source+100`: powyższe nazwy opisują operacje, a nie potwierdzoną semantykę gry.

## Domena implementacji i walidacji

Blok przeniesiono jako osobną kontynuację i dołączono do oracle
`007110BB..00711761`. Przypadki korpusu: obie strony, słowa roli 0/1/3,
sloty ujemne i poza 0..10, bajty 127/128/255, delta -3/-2/-1/0 i skrajne,
stan `+100` 0/1/128/255, ujemne/zerowe/dodatnie granice RNG, zawijanie ocen,
ciągłość generatora i kontrola nowych zapisów. Bez dostarczania wyniku RNG
ani odpowiedzi helpera jako wejścia.

Przy przechwyceniu live surowy `match+1AB+side` i rekord `+5B` są dostępne;
nie trzeba tworzyć nowej aproksymacji danych. Rozszerzony model przyjmuje jawnie pierwszy bajt, ponieważ wcześniejszy model nie eksportował go osobno.

Od `00711761` zaczyna się osobna gałąź: signed stan meczu `<4`, dystans `>0`,
tryb ramki `+68`, dalsze potęgowanie i korekty ocen. To kolejny zakres,
nie część powyższego zamkniętego bloku.

```
python3 tools/choice_audit/decision_score_margin.py
```

Eksport: `decision-score-margin-static.json`; raport:
`research/experiments/decision-score-margin-audit.json`.
Audyt statyczny nie dowodzi zgodności dynamicznej ani pełnego dispatchera.

## Dowód dynamiczny — 2026-10-21

Port: `src/sim/geometry/decision_score_margin.odin`. Osobna funkcja przyjmuje
surowe bajty i tabelę ról, a wariant złożony używa wyjść poprzedniego kroku
oraz surowego `record+5B`. Odpowiedź helpera, ocena i wynik RNG nie są wejściami.

Izolowany oryginał: **27 648 przypadków**, PC24/53/64, obie strony, signed
sloty −128/−1/0/10/11/127, role 0/1/3, bajty 127/128/255 i skrajne różnice
ocen. **10 368 zdarzeń RNG**, 5616 ujemnych / 288 zerowych / 4464 dodatnich
granic; 1559 zaobserwowanych przejść `+100` z 0 do 255. Pełne ramki,
źródłowy bajt, stan i kolejność RNG zgodne; dwa uruchomienia oryginału identyczne.
Oryginał bazowy i obserwowany mają zgodne ramki, śledzone rejestry, bajt i RNG.
Kontrola całej areny 1 MiB dopuszcza wyłącznie zapis `source+100`.
Jedenaście mutacji wykrytych. [Raport](../experiments/decision-score-margin-result.json).

Ciągły odcinek **`007110BB..00711761`: 432 przypadki / 4155 RNG / 93 strzały**,
w tym 108 losowań nowego miejsca `00711714`; zero różnic i identyczne
powtórzenie. Porównane pełna ramka, 40 rekordów zawodników, cache bramkarzy,
listy presji i pełny uporządkowany ślad RNG. Korpus obejmuje zmianę `+100`;
25 celowanych mutacji wykrytych. [Raport integracji](../experiments/decision-score-margin-step-result.json).

Polecenia odtwarzające:

```
python3 tools/penalty_oracle/run_decision_score_margin.py
python3 tools/penalty_oracle/run_decision_choice.py --score-margin
python3 tools/penalty_oracle/run_decision_choice.py --action-score
```

Dane są skonstruowanymi fixture’ami na oryginalnym kodzie. Nowa granica ma [32 zgodne przebiegi live](decision-margin-live-20261021.md),
obejmujące gałąź non-5; nowe RNG i dekrementacja nie wystąpiły w tej próbce. Nie jest to dowód
całego dispatchera ani pełnego meczu. Następne zadanie: rozpoznanie spójnego
bloku od `00711761`, zależności i wejść numerycznych przed kolejnym portem.
