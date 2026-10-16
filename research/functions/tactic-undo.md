# Cofanie edycji taktyki: ustalenia statyczne

EXE SHA-256: `0c78e7da6d0bcb4603fa179449bbe6d1b6b5e1c627a22c445d14d489bd9bff86`.

W renderowaniu `0x00899EA0` przycisk podpisany tekstem `Undo`
(`0x00A8BE60`) otrzymuje identyfikator akcji **15**. Gdy pole
`U+0xC4DE` jest zerowe, przycisk jest renderowany jako niedostępny.
Funkcja otwierająca edytor `0x00899A50` przekazuje do rejestracji ekranu
renderer i handler `0x0089F710`.

W handlerze porównanie akcji z 15 znajduje się pod `0x008A130C`.
Właściwy fragment cofania ma adresy `0x008A1312..0x008A133B`:

1. Odczyt `U+0xC4DE`; zero omija kopiowanie.
2. Dla wartości niezerowej kopia z `U+0x4A63` do `U+0xE44`.
3. `REP MOVSD` wykonuje 0xF07 iteracji, następnie MOVSW i MOVSB:
   0xF07*4+2+1 = **0x3C1F bajtów**.
4. Zapis zera do `U+0xC4DE`.
5. Przejście do wspólnej dalszej obsługi `0x008A291D`.

Kopia zapasowa nie jest zamieniana z bieżącą taktyką i nie jest czyszczona.
Jest to jeden dostępny krok cofania, bez redo w tej gałęzi. Sam fragment
nie przelicza klasyfikacji siatek: odtwarza zapisane bajty, w tym maski,
markery, punkty i podsumowanie formacji. Flaga `U+0x4A5F` (roboczo `changed`) należy do tego zakresu: jest
odtwarzana z `U+0x867E`, mimo braku osobnej instrukcji zapisu tej flagi.
Wspólna dalsza obsługa pozostaje poza tym ustaleniem.

Nie należy automatycznie dodawać do portu warunków blokady i trybu
Overview na podstawie callbacku edycji punktu: ta konkretna gałąź Undo
sprawdza jedynie dostępność kopii. Warunki osiągnięcia gałęzi oraz stan
przycisku w UI są odrębną warstwą.

Istniejący `Partial_Editor` przechowuje tylko obsługiwany podzbiór
taktyki. Pełnego zachowania Undo nie potwierdza dotychczasowy raport
6600 edycji: testuje tworzenie kopii, nie wykonanie akcji 15.

Dalszy eksperyment: rozszerzyć porównanie fragmentu cofania w prywatnej
pamięci na sekwencjach edycja/cofnięcie, dwóch edycjach przed cofnięciem,
powtórnym cofnięciu i niezerowych flagach. Porównać obsługiwane pola,
zachowanie kopii i flag z modelem Odin. Wynik izolowanego wykonania opisano poniżej; brak
potwierdzenia Undo przez kliknięcie w pełnej grze.

## Porównanie wykonania

[Raport](../experiments/tactic-undo-result.json): **24 576 przypadków, zero
różnic**, po 2234 bajty porównywanego stanu. Wykonano 42 oryginalne bajty
0x008A1312..0x008A133B w prywatnej pamięci pod CrossOver; dodano tylko
prolog ustawiający EBP i zachowujący rejestry oraz epilog powrotu. Bez
entrypointu gry i bez modyfikowania oryginalnego pliku.

Test obejmuje 1024 pary dowolnych stanów pól taktyki/kopii, sześć wartości
dostępności (w tym 0x80000000 i 0xFFFFFFFF), bieżącą flagę zmian 0/1
i zapisaną flagę zmian 0/1. Pierwszy przebieg wykazał błąd założenia:
flaga zmian jest odtwarzana jako ostatnie cztery bajty kopiowanego zakresu.
Port zachowuje ją teraz w `backup_changed`, także podczas tworzenia kopii
w callbacku edycji. Oryginalny fragment wykonano dwa razy na przypadek (49 152 wywołania).
Po drugim cofnięciu porównano cały bufor UI z kopią po pierwszym: bez zmian.
Model Odin także sprawdza zużycie dostępnego kroku cofania. Nie jest to test
pełnego handlera, UI ani całego kopiowanego obszaru.

Port: `src/legacy/tactics/undo.odin`. Powtórzenie:
`python3 tools/penalty_oracle/run_tactic_undo.py`.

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
Copy All pozostaje sprawdzone oraclem; nie wykonano nowej próby GUI tej akcji.
Są to wizualne dowody reprezentatywnych sekwencji, bez nowej migawki binarnej.
