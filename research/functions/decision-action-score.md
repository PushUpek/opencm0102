# Ciągły dispatcher 007110BB..007116A7

`geometry.decision_action_step` kontynuuje presję/kontekst, pełny wybór,
bramkę taktyczną i blok ocen `00711442..007116A7` z niezależnym całym
`00700BD0`. Domena danych liczbowych jest opisana w [kontrakcie helpera](shot-score-port.md).

432 przypadki przy PC24/53/64, 369 normalnych / 63 mode 4. 93 rzeczywiste
wywołania strzału, 3699 zdarzeń RNG, 90 dopisanych rekordów, zero różnic.
294 losowania bramki i 27 korekt taktycznych. Wszystkie cztery miejsca RNG
nowego bloku wykonane, w tym dodatkowa bramka mode 4. Powtórzenie identyczne,
20 celowych mutacji wykrytych, również komunikat, zapis `+39` i RNG strzału.

Porównujemy pełną ramkę 768 bajtów, wszystkie 40 rekordów zawodników,
cache bramkarzy, BL, EBP, zapis meczu, payloady listy i pełny uporządkowany
RNG całego połączonego odcinka. Osobno sprawdzamy identyczność bazowego
i obserwowanego wykonania oryginału: pełna arena 1 MiB, ramka, rejestry,
listy, RNG oraz CW/TOP x87. EAX na końcu jest martwy przed następnym blokiem.

Istotny szczegół stosu: argument pierwszego RNG `007115C2` pozostaje na stosie
podczas wyliczenia drugiej granicy. Dlatego `[ESP+1C]` czyta wejściowe `frame+18`,
a `[ESP+2C]` zapisuje wejściowe `frame+28`. `frame+2C` pozostaje zachowane.
Dodatnia ocena później nadpisuje `frame+28` wartością `corridor*700`.

```
python3 tools/penalty_oracle/run_decision_choice.py --action-score
```

Raport: `research/experiments/decision-action-score-result.json`.
Korpus celowo zapewnia bramkarzy i skończone odległości, obejmuje signed
atrybuty, zera, progi `1/1.5`, mode 4, normalną/krótką ocenę, dodatnie i ujemne
wyniki strzału. Mniejsza liczba RNG niż w poprzednich korpusach wynika ze
zmienionych wejść, nie z pominięcia helperów.

To izolowany oracle na skonstruowanych wejściach, nie live całego odcinka.
Sześć rzeczywistych pełnych wywołań wyboru `006C6A30` ma oddzielny dowód.
Następna granica zaczyna się w `007116A7`; cały dispatcher i etap 5 pozostają otwarte.

Późniejszy [pomiar ciągłego odcinka live](decision-full-live-20261020.md) obejmuje 38 przebiegów i dwa strzały, bez różnic; nie potwierdza wszystkich gałęzi ani całego meczu.
