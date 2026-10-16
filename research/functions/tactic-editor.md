# Edytor taktyki: stany siatek i operacja edycji — 2026-10-15

EXE SHA-256 `0c78e7da6d0bcb4603fa179449bbe6d1b6b5e1c627a22c445d14d489bd9bff86`.
Port: `src/legacy/tactics/editor.odin`. [Raport](../experiments/tactic-editor-result.json).

## Etykiety i indeksy

Ustalono statycznie w funkcji renderującej 0x00899EA0:

| Tryb UI, pole U+0x2727 | Tekst zakładki | Stan siatki przekazany przez 0x008A9E90 |
| ---: | --- | ---: |
| 1 | Overview (0x00A8BE0C) | edycja punktu blokowana |
| 2 | With Ball (0x00A8BE00) | 1 |
| 3 | Without Ball (0x00A8BDF0) | 0 |

Odwołania do tekstów są przy 0x0089C66D i 0x0089C70B. Dla `With Ball`
renderer wybiera zaznaczoną zakładkę przy wartości pola równej 2, dla
`Without Ball` przy 3. Funkcja obsługująca zmianę punktu przy 0x008A9EF4
porównuje tryb z 2, a przy 0x008A9F01 zapisuje wynik tego porównania przez
`SETZ CL`. Następnie przekazuje go jako stan do klasyfikatora 0x005B3560.

Nie jest to wniosek wyłącznie z kształtu taktyk ani z nazwy nadanej przez
społeczność. Etykiety wynikają z danych i przepływu sterowania badanego EXE;
numery stanów oraz blokady dodatkowo porównano wykonaniem oryginalnej funkcji.
Nie potwierdzono jeszcze kliknięć i zmian w pełnym edytorze GUI.

## Funkcja 0x008A9E90

Obiekt edytora U zawiera bieżącą taktykę przy U+0xE44. Pole U+0xE40 blokuje
edycję, a U+0x2729 zawiera wybraną komórkę piłki (x/y int16).

Dla poprawnego slotu i odblokowanej edycji poza Overview funkcja:

1. Kopiuje 0x3C1F bajtów od U+0xE44 do U+0x4A63 jako obszar do cofania.
2. Ustawia U+0xC4DE na 1. Renderer używa tego pola do dostępności przycisku
   `Undo` (tekst pod 0x00A8BE60).
3. Przekazuje slot, stan `(mode==2)`, komórkę i nowy punkt do klasyfikatora.
4. Ustawia U+0x4A5F na 1 i zwraca 1. Nazwa portu `changed` opisuje ten zapis;
   pełne dalsze wykorzystanie pola wymaga jeszcze prześledzenia.

Dla blokady lub trybu Overview zwraca 0 i nie wykonuje tych zapisów.
`Partial_Editor` w Odin przechowuje tylko obsługiwane pola `Partial_Tactic`,
a nie cały obszar 0x3C1F bajtów. Test celowo porównuje tę wspólną część kopii.
Nie obejmuje błędnych slotów, punktów ani trybów spoza 1,2,3; oryginalna ścieżka
diagnostyczna wyświetlająca błąd nie jest wykonywana.

## Pierwsza/druga maska i rysowanie Overview

W renderowaniu Overview (0x00899EA0) getter 0x005B2AE0 pobiera obie maski:
argument 0 wybiera T+0x12D, niezero T+0x14E. Jeżeli maski się różnią, renderer
wyznacza dwa punkty układu przez 0x008AD780 i rysuje między nimi odcinek oraz
ramiona grotu (wywołania rysowania, `fpatan`, `fsin`, `fcos`). Pierwsza maska
jest także używana później do położenia znacznika zawodnika. Jest to statyczne
powiązanie pierwszej maski z punktem bazowym i drugiej z końcem widocznego
przesunięcia. Szczegółowa geometria obejmuje korekty końca i omijanie nakładania;
nie jest bezpośrednią mapą surowych współrzędnych siatek.

Funkcja 0x005B3460 rozstrzyga widoczność nakładających się pierwszych masek
z użyciem markerów. 0x005B4EE0 podobnie rozstrzyga nakładające się punkty
wybranego stanu/komórki. Obie reguły są przeniesione do `src/legacy/tactics/visibility.odin`; [raport](../experiments/tactic-visibility-result.json) obejmuje 2320 taktyk i 638 000 porównań, zero różnic. Uwzględniono wszystkie 256 wartości bajtu markera z jego oryginalną interpretacją jako signed char. Oryginał rozstrzyga na podstawie pierwszego innego dopasowania, a nie globalnego maksimum markerów. Flaga nakładania jest ustawiana tylko dla widocznego wyniku wymagającego wyróżnienia/przesunięcia. Port ogranicza komórki do rzeczywistego układu 3×4, choć oryginalna funkcja 0x005B4EE0 przyjmuje szersze granice.

Klasyfikator może wybrać jako pierwszą maskę minimum z któregokolwiek stanu.
Dlatego pierwsza maska/punkt bazowy nie są stale przypisane do Without Ball,
a druga/koniec strzałki nie są stale przypisane do With Ball. Związek nazw
stanów z zapisami w siatkach jest już ustalony; zachowanie całego edytora po
konkretnej zmianie nadal wymaga obserwacji GUI.

## Porównania z wykonaniem x86

```bash
python3 tools/penalty_oracle/run_tactic_editor.py
```

Zestaw: 2641 sekwencji, 6600 operacji, 2200 przyjętych i 4400 zablokowanych,
zero różnic. Obejmuje 40 lokalnych taktyk, każdy slot, oba edytowalne tryby,
Overview, blokadę i brak blokady; długa sekwencja przechodzi przez wszystkie
komórki i cztery narożniki oraz środkowy punkt.

Po każdej operacji porównano 2242 bajty: bieżące maski/markery/podsumowanie/
siatki, tę samą obsługiwaną część kopii do cofania, wynik funkcji oraz obie
flagi. Oryginalny wrapper i helpery wykonują rzeczywiste instrukcje z EXE
w prywatnej pamięci. Nie uruchamiają entrypointu ani okna gry.

To uzupełnia [port klasyfikatora](tactic-classifier.md) i
[pomiar pełnego procesu po starcie](../experiments/runtime-isolation.md).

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
W tej wcześniejszej serii Copy All pozostawało sprawdzone oraclem.
Późniejsza sekwencja GUI Copy All/Paste/Undo jest w
[raporcie](../experiments/tactic-copyall-gui-result.json) i
[uzupełnieniu](tactic-grid-operations.md#copy-all-w-pełnym-gui--2026-10-16).
Są to wizualne dowody reprezentatywnych sekwencji, bez nowej migawki binarnej.
