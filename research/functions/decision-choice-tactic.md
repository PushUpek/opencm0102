# Ciągły dispatcher do 00711442

`geometry.decision_choice_tactic_step` składa poprzedni krok presji/kontekstu,
pełny wybór `006C6A30` i bramkę taktyczną `00711370..00711442`.
Bramka dostaje rzeczywistą ramkę i stan RNG poprzednika oraz jego BL;
działa również po ścieżce mode 4.

```
python3 tools/penalty_oracle/run_decision_choice.py --tactic-gate
```

432 przypadki, PC24/53/64: 369 normalnych i 63 mode 4, 3981 zdarzeń RNG,
w tym 288 losowań bramki; 21 korekt taktycznych, 90 kopii listy.
Zero różnic, powtórzenie identyczne, 14 celowych mutacji wykrytych.
Oracle wykonuje oryginalne helpery, porównuje pełną arenę bazowy/obserwowany,
ramkę, BL, cache EBP, zapis gracza i meczu, listę presji oraz uporządkowany RNG.
EAX po bramce jest martwy (następna instrukcja go nadpisuje); porównanie
z portem nie traktuje go jako poprzedniej wartości taktyki. Bazowy/obserwowany
nadal porównuje komplet przechwyconych rejestrów.

Wejścia celowo zmieniają flagę taktyki i podpisany atrybut `+106`, dlatego liczba
losowań wcześniejszego wyboru różni się od korpusu bez bramki. Bez przełącznika
pozostaje poprzedni oracle do `00711370`: 432 przypadki, 4044 RNG, zero różnic.

Raport: `research/experiments/decision-choice-tactic-result.json`.
To izolowany oracle z syntetycznymi wejściami. Pełne wywołania wyboru z meczu
mają osobny raport; nie przypisujemy integracji do `00711442` dowodu live.
Następny blok: `00711442..007116A7`, wraz z rzeczywistym `00700BD0`.
