# Ciągła normalna pętla do pierwszego wybranego zdarzenia

Port: `src/sim/geometry/decision_execution_normal_select.odin`.
Poprzednia granica: [low-event](decision-low-event.md).
Port zachowuje wykonanie wcześniejszej niskiej gałęzi i rozszerza normalną
ścieżkę obecnego callera kontekstu16.

## Odtworzona kolejność

CALL0070EDA1 przekazuje piąty argument0. Po ryzyku obu graczy i sprawdzeniu
4000 normalna gałąź przechodzi przez006D0107 do006D01FC. Oryginał odczytuje
komendy jako signed słowa16-bitowe z rzeczywistych argumentów,układa dwie
pary player/command i iteruje indeksy0,1,pomijając nieobecnego partnera.

Port stosuje `action_loop_correction` do bieżących współczynników/severity,
po czym `action_loop_selection` z bieżącym PRNG. Designated jest tożsamością
match+F582,przeliczaną z jawnej roster identity wejścia;tryb to surowy bajt
match+8EA9. Źródłowa komenda to rzeczywiste16,a komenda zwycięzcy to signed
low16 z argumentu4;zachowane starsze bity EAX nie są komendą tej pętli.
Operandy pochodzą z pełnych rekordów zawodników po skutku006F56C0.

Pierwszy wybrany event trafia do `selected`,a `event_pending` oznacza stop
przed jego helperem. `selected_side`,korekty i selekcje odwiedzonych indeksów
są dostępne niezależnie od wcześniejszego etapu. Jeśli oba obecne indeksy
nie wybiorą zdarzenia,`full_return=true` odtwarza normalny powrót oryginału.
Wcześniejszy low-event zachowuje osobny `previous.full_return`;na tej ścieżce
normalna pętla nie jest odwiedzana.

Port nie wykonuje dodatniego helpera zdarzenia,nie tworzy registry i nie
kontynuuje po wybranym CALL. Dotyczy to również planowanej przez selektor
sekwencji2→5:eksportowany jest tylko pierwszy CALL,bez wykonania drugiego.
Brak zdarzenia w indeksie0 umożliwia przejście do indeksu1 bez resetu RNG.
Dziedziczone ograniczenia recovery i reached numeric inputs pozostają w mocy.

## Native oracle i granice

```
python3 tools/penalty_oracle/audit_decision_normal_select.py
python3 tools/penalty_oracle/run_decision_execution_normal_select.py
python3 tools/penalty_oracle/run_decision_execution_normal_select.py --replay-existing
```

Generator rozwija poprzedni oracle przez asercje pojedynczych transformacji.
Wszystkie19 outgoing event CALLs normalnej pętli stanowią granice stopu:
native zapisuje rzeczywiste argumenty i miejsce wywołania,usuwa wyłącznie
ramkę niewykonanego helpera i kontrolowanie odwija harness. Nie podaje helperowi
odpowiedzi i nie kontynuuje po nim. Ten stop jest obecny także w baseline.
Dodatkowe obserwatory korekt,konwersji progu i RNG są pasywne i wyłączane
w baseline. Dla braku zdarzenia oryginalny RET20 przy006D057D wykonuje się
normalnie. Rzeczywiste ujemne zdarzenie niskiej gałęzi pozostaje wykonywane.

Porównywane są cały skład i wcześniejsza ramka,argumenty i wynik poprzedniego
wyboru,recovery/datyscratch,pośrednie korekty i severity obu indeksów,
signed próg oraz każdy uporządkowany rekord PRNG. Native sprawdza zachowane
rejestry,stos+24,CW/TOP i nieoczekiwane zapisy areny. Kontynuacja rodzica
po0070EDA6 oraz normalny dispatcher po00711A87 nadal poza granicą.

## Wyniki i pokrycie

416 przypadków,42420 RNG,0 różnic;PC24:152,PC53:128,PC64:136.
120 wywołań ryzyka:75 wcześniejszych low-event i45 wejść normalnych.
Normalny indeks0 odwiedzony45 razy,indeks1:21 razy;39 pełnych powrotów
bez zdarzenia i6 bounded stopów przed wybranym zdarzeniem.
Wszystkie6 wyborów to indeks0,kod1,miejsce006D055F;nie są dowodem pokrycia
pozostałych kodów,wyboru drugiego indeksu ani trybu4 w ciągłym zestawie.
Normalny ślad zawiera66 losowań006D0394 i6 losowań006D04E8.
Miejsca006D03E0/006D0474 nie zostały osiągnięte w tej ciągłej próbce.

Pierwotny zestaw skończonych operandów dawał wyłącznie ujemne współczynniki
na osiągniętych normalnych wejściach. Jeden z8 wzorców otrzymał surowe
info2D=127;przebieg oryginału sam wybrał zdarzenia. Pozostałe wzorce zachowują
przypadki bez wyboru. Nie podmieniono wyników RNG,czynników ryzyka ani komend.
Próby z wyłączonymi obserwatorami,powtórzenie i perturbacje scratch są zgodne.
214 mutacji wykrytych,w tym pełny ślad,korekty,progi,pending event i powrót.

Szersze samodzielne regresje nadal zgodne:correction49152,selection49152,
loop-events12288,risk-loop24576 i low-event24576;4 pakiety Odin sprawdzone.
Te samodzielne wyniki obejmują skutki i registry,ale nie zastępują ich
połączenia z nowym dispatcherem.

Raporty:[wynik](../experiments/decision-execution-normal-select-result.json),
[pozyskanie](../experiments/decision-execution-normal-select-acquisition.json),
[audyt](decision-normal-select-static.json),
[seria](../experiments/decision-normal-select-series-result.json).
Pomiar live ryzyka pozostaje otwarty;bieżący oracle uruchamia izolowane
instrukcje EXE i nie steruje uruchomioną grą ani debuggerem.
