# Seria 1–5: akcja, dispatcher, live i tekst — 2026-10-24

## Akcja i integracja

Port `action_random` rozszerza dotychczasowy prefiks od0070ED1F do0070ED5F.
Pierwsza nowa granica RNG to sign8(match+8EA9)*50. Druga:
sign16(source+19C)-sign16(previous_EBP)+sign16(source+13A)-first_result.
Zachowane są pełny wynik EBP, zero-extended EDI, kolejność losowań i zagnieżdżenia.
Odrzucone wejście pozostaje na wcześniejszej ścieżce.

Oryginał w prywatnym mapowaniu EXE:12288/0, trzy precyzje x87,
8190 przyjętych i4098 odrzuconych,29001 zdarzeń RNG,333 zagnieżdżenia,
51 wykrytych mutacji. Powtórzenie identyczne.
Integracja z dispatcherem:52/0,15 wywołań akcji,4713 zdarzeń RNG,
52 perturbacje scratch,27 wykrytych mutacji. Stan bazowy i obserwowany identyczny.

Granica kończy się przed006C87E0. Dalsza akcja, zapis source+198 i cały mecz
pozostają otwarte. To porównanie oryginalnego kodu z Odin, nie pełny silnik.

## Pomiar live

W izolowanej cm-analysis przechwycono8 rzeczywistych wejść akcji doED5F:
8 przyjętych,24 losowania,14 zerowych granic. Replay8/0,232 mutacje wykryte.
W tej próbce nie było odrzuceń, helpera korekty strony, ujemnych granic ani
zagnieżdżenia RNG; ich pokrycie pochodzi z osobnego korpusu konstrukcyjnego.
Nie porównywano niezinicjalizowanych bajtów stosu i odziedziczonego highEBX.

Kontrolowany test kolektora na oryginalnym kodzie:8/0 i normalne zakończenie
procesu po odłączeniu. W rzeczywistym pomiarze przywrócono9 instrukcji,
odłączono debugger, error0. Breakpointy wpływają na czas wykonania.

## Aktywna reakcja81: nadal otwarta

Odczyt bieżącej kariery:15893 rekordy personelu,671 aktywnych rekordów,
pojemność puli2800, kandydatów typu81:0. Global AD9C6C jest niezerowy
(53935576), co także wykracza poza wcześniejszą ograniczoną domenę portu.
Użytkownik potwierdził, że ma tylko ten zapis. Nie tworzono sztucznego rekordu
ani nie modyfikowano kariery. Nie ma dowodu live aktywnej reakcji81.

## Tekst

Oryginalna6701F0 kontra port:216/0 angielskich reguł ASCII `upper`, `an/An`,
`s/S` i domyślnej ścieżki językowej, włącznie z pustym słowem i NULL.
Zasób language.ldb:9807 rekordów,10 języków. Cztery nagłówki z jednym
argumentem sprawdzono dla9 tłumaczeń (ID2..10):144/0 pełnych buforów.
Lookup66FBB0 i formatter66F4E0 wykonują oryginalny kod; plik i alokacje
obsługują adaptery hosta. Nie jest to dowód oryginalnego CRT dla tych adapterów.

Poprawiono brakującą relokację66F658→B6619C, używaną przez ścieżkę tłumaczeń.
Pełna gramatyka innych języków, wszystkie treści3013 i GUI pozostają otwarte.

Raporty: [akcja](../experiments/action-random-result.json),
[dispatcher](../experiments/decision-execution-random-result.json),
[live](../experiments/action-random-live-result.json),
[self-test](../experiments/action-random-tracer-self-test.json),
[tekst](../experiments/grammar-translated-result.json),
[warunek81](../experiments/reaction81-live-prerequisite.json).
