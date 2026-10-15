# Odbicie i schowek siatek taktycznych

Badany EXE: SHA-256 `0c78e7da6d0bcb4603fa179449bbe6d1b6b5e1c627a22c445d14d489bd9bff86`.

## Odbicie: 0x005B47A0

Funkcja pobiera 11 punktów jednej komórki i zastępuje x przez 26-x.
Następnie dla kolejnych bitów ról 1,2,4,8,16,32,64 wybiera nieużyte
sloty zawierające dany bit pierwszej maski. Zamienia pełne punkty
najbardziej lewego i najbardziej prawego slotu; oba oznacza jako użyte.
Zbiór użytych slotów jest wspólny dla wszystkich ról. Ścisłe porównania
przy skanowaniu od slotu 0 oznaczają pierwszeństwo pierwszego indeksu
przy równych współrzędnych. Gdy minimum i maksimum wskazują ten sam
slot, przechodzi do następnej roli.

Po przygotowaniu wszystkich punktów zapisuje je do komórki (2-x,y)
tego samego stanu, w kolejności slotów 0..10, za każdym razem wywołując
oryginalny klasyfikator. Kolejność jest częścią zachowania: wcześniejsze
wywołania mogą zmienić maski/markery używane przez następne.

[Raport](../experiments/tactic-mirror-result.json): 140 sekwencji,
6960 odbić, 76 560 wywołań klasyfikatora, zero różnic. Porównano 1115
bajtów obsługiwanych pól po każdej operacji. Korpus obejmuje wszystkie
40 lokalnych PCT i 100 mutowanych geometrii, remisy współrzędnych,
nakładające się role i markery 0..255. To skończony korpus poprawnych
wejść, bez pełnego GUI i meczu.

## Kopiowanie i wklejanie

- 0x005B3F90 kopiuje komórkę: punkty 11 slotów, po 4 bajty.
- 0x005B3DE0 wkleja komórkę: 11 kolejnych wywołań klasyfikatora.
- 0x005B42A0 kopiuje cały stan siatki.
- 0x005B4120 wkleja cały stan: 132 kolejne wywołania klasyfikatora.

Bufor całego stanu ma **kolejność komórka → slot**: x 0..2, y 0..3,
slot 0..10. Różni się od przeplotu w pamięci taktyki, gdzie slot jest
zewnętrznym indeksem. Kopiowanie nie przenosi masek pozycji; wklejanie
odtwarza je przez kolejne klasyfikacje punktów. Bufor jest snapshotem,
więc kopiowanie w obrębie tego samego obiektu nie czyta zmienionych
punktów podczas wklejania.

W handlerze edytora akcje 16 i 17 kopiują komórkę / cały stan; bajt
U+0xC4DD otrzymuje odpowiednio 1 albo 2. Akcja 18 wywołuje 0x008A9CB0,
które blokuje wklejanie przy U+0xE40 != 0, Overview albo pustym schowku.
Przed wklejeniem tworzy kopię do Undo, a po nim ustawia changed.
Port `clipboard.odin` obejmuje cztery operacje na siatce, bez tej warstwy UI.

Uruchomienie porównań: `python3 tools/penalty_oracle/run_tactic_mirror.py`
oraz `python3 tools/penalty_oracle/run_tactic_clipboard.py`.

[Raport schowka](../experiments/tactic-clipboard-result.json): 140 sekwencji,
8080 operacji, 456 720 wywołań klasyfikatora, zero różnic. Porównano pełne
obsługiwane siatki, maski, markery i podsumowanie po każdej operacji.
Operacje obejmują kopiowanie między stanami i w obrębie tego samego
stanu, wszystkie komórki bazowych PCT oraz sekwencje na mutowanej
geometrii. Nie jest to test gatingu ani backupu callbacku UI wklejania.
