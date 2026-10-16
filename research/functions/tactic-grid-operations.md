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
Port `clipboard.odin` obejmuje cztery operacje na siatce; warstwę callbacku UI opisano poniżej.

Uruchomienie porównań: `python3 tools/penalty_oracle/run_tactic_mirror.py`
oraz `python3 tools/penalty_oracle/run_tactic_clipboard.py`.

[Raport schowka](../experiments/tactic-clipboard-result.json): 140 sekwencji,
8080 operacji, 456 720 wywołań klasyfikatora, zero różnic. Porównano pełne
obsługiwane siatki, maski, markery i podsumowanie po każdej operacji.
Operacje obejmują kopiowanie między stanami i w obrębie tego samego
stanu, wszystkie komórki bazowych PCT oraz sekwencje na mutowanej
geometrii. Nie jest to test gatingu ani backupu callbacku UI wklejania.

## Callback UI wklejania: 0x008A9CB0

Port: `src/legacy/tactics/editor_clipboard.odin`, `paste_editor`.
Analizę dekompilacji sprawdzono z instrukcjami funkcji:

- U+0xE40 != 0, tryb U+0x2727 == 1 albo typ schowka U+0xC4DD == 0:
  wynik 0, bez zmian stanu i bez nadpisania wcześniejszego Undo.
- W przeciwnym razie kopiuje dokładnie 0x3C1F bajtów z U+0xE44 do
  U+0x4A63 i ustawia dostępność Undo U+0xC4DE na 1.
- Typ schowka 2 wkleja cały stan z U+0xC2CD; każdy inny niezerowy
  bajt wkleja komórkę z U+0xC2A1 do współrzędnych U+0x2729.
- Tryb 2 wybiera stan 1; każdy inny dopuszczony bajt wybiera stan 0.
  Obejmuje to także bajty spoza normalnego zakresu trybów 1..3.
- Po wklejeniu ustawia changed U+0x4A5F na 1 i zwraca 1.
  Poprzednia wartość changed jest częścią kopii Undo (backup+0x3C1B).

Model przechowuje oddzielne bufory komórki i stanu oraz surowy bajt
rodzaju schowka. Nie dodaje walidacji enumu, której brak w oryginale.
Współrzędne komórek i punktów muszą być poprawne; odtwarzanie zachowania
przy odczytach poza buforem nie jest zakresem portu.

Uruchomienie: `python3 tools/penalty_oracle/run_tactic_paste.py`.
[Raport](../experiments/tactic-paste-result.json): 140 sekwencji,
46 000 operacji wklejania/Undo, zero różnic. Dla każdej operacji porównano
2246 bajtów: modelowane pola bieżącej taktyki i backupu wraz z podsumowaniami,
wynik oraz flagi Undo/changed/backup_changed. 40 oryginalnych PCT obejmuje
kombinacje trybów 0/1/2/3/255, blokady 0/1/255 i rodzaju schowka
0/1/2/3/255, obie siatki źródłowe, narożniki i dwukrotne Undo.
100 mutowanych taktyk obejmuje mieszane sekwencje udanych i odrzuconych
wklejeń oraz Undo bez resetowania backupu pomiędzy krokami.

Dodatkowo oracle sprawdza cały bufor UI przy odrzuconym wklejeniu,
pełną kopię 0x3C1F bajtów przy udanym wklejeniu i niezmienność schowka.
Wykonuje oryginalny callback, funkcje siatek i oryginalny fragment Undo;
kopiowanie do schowka używa wcześniej zweryfikowanych funkcji siatek,
bez zewnętrznego dispatchera akcji kopiowania. Nie jest to walidacja
interakcji w pełnym GUI ani śladu meczu; model Odin nadal jest częściowy.

## Akcje kopiowania i trwały schowek

Akcja 16 wykonuje fragment 0x008A1385..0x008A13B7; akcja 17
0x008A1401..0x008A142C. Obie blokuje wyłącznie Overview (tryb 1),
a nie flaga blokady edycji. Kopiowanie w zablokowanym edytorze działa.
Tryb 2 kopiuje siatkę 1, pozostałe dopuszczone bajty siatkę 0.
Kopiowanie aktualizuje tylko odpowiedni bufor schowka i jego typ (1/2),
bez zmiany taktyki, changed i backupu Undo. W Overview poprzednia
zawartość i typ schowka pozostają nietknięte.

Port: `copy_editor` w `src/legacy/tactics/editor_clipboard.odin`.
Uruchomienie: `python3 tools/penalty_oracle/run_tactic_copy_actions.py`.
[Raport](../experiments/tactic-copy-actions-result.json): 140 sekwencji,
120 800 operacji, zero różnic. Porównano po każdym kroku 2819 bajtów:
obie taktyki i flagi jak wyżej oraz oba bufory schowka i jego typ.
Schowek nie jest ponownie przygotowywany przed wklejaniem ani Undo;
pozostaje stanem sekwencji. Korpus obejmuje wszystkie komórki,
blokady i nietypowe tryby oraz 100 mutowanych geometrii.

Oracle wykonuje oryginalne ciała akcji kopiowania na zmapowanym obrazie,
zastępując ich dalszą kontynuację instrukcją RET; względne wywołania
oryginalnych funkcji siatek pozostają zachowane. Nie wykonuje całej
funkcji dispatchera 0x0089F710 ani rozpoznawania wejścia myszy/klawiatury.
Dodatkowo sprawdza brak zmian całego UI dla kopiowania w Overview,
niezmienność taktyki i Undo podczas kopiowania, pełny backup wklejania
oraz niezmienność schowka podczas wklejania i Undo. Nie potwierdza GUI.

## Obserwacja pełnego GUI — 2026-10-16

Utworzono testową rozgrywkę Arsenalu. W pełnym edytorze potwierdzono
przełączanie With Ball/Without Ball, przesunięcie punktu napastnika,
gwiazdkę changed i jej usunięcie wraz z powrotem punktu po Undo.
Copy/Paste,Reflect i ograniczenia Overview pozostają do dokończenia.
Dowód jest wizualny; nie zebrano nowego snapshotu bajtów UI.
[Raport](../experiments/tactic-gui-result.json).

## Dokończenie przypadków GUI — 2026-10-16

Potwierdzono Copy komórki Without Ball i Paste do With Ball oraz Undo.
Reflect po asymetrycznej edycji źródła przenosi odbity punkt do przeciwnej
komórki; Undo odtwarza geometrię celu i wybór wcześniejszej komórki piłki.
Wyboru komórki dokonuje prawy przycisk myszy. Overview nie reaguje na
kontrolowaną próbę przeciągnięcia punktu, a akcje schowka i Reflect są
niedostępne w menu. Cancel z potwierdzeniem odrzucił testowe zmiany.
W tej serii Copy All pozostawało sprawdzone oraclem; nową próbę GUI opisano poniżej.
Są to wizualne dowody reprezentatywnych sekwencji, bez nowej migawki binarnej.

## Copy All w pełnym GUI — 2026-10-16

W pauzie meczu Arsenal–Liverpool (minuta 5) wykonano With Ball → Edit/Copy All
→ Without Ball → Edit/Paste → Edit/Undo → Cancel. Przed wklejeniem geometria
docelowa różniła się od źródła; po wklejeniu odpowiadała źródłu, po Undo
wróciła do wcześniejszego układu. Undo było dostępne po Paste. Cancel wrócił
do meczu w pauzie i nie zmienił żadnego z 50 389 bajtów prefiksu kontekstu.
[Raport](../experiments/tactic-copyall-gui-result.json).

To dowód sekwencji menu i wyświetlanej komórki, bez nowej binarnej równości
wszystkich 132 punktów edytora. Próby wyboru drugiej komórki nie zmieniły
widocznego zaznaczenia i nie stanowią dodatkowego pokrycia. Pełne siatki
pozostają objęte wcześniejszym testem oracle.
