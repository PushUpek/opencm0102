# Resolver i ciągły początek do +0x7D

EXE SHA-256: `0c78e7da6d0bcb4603fa179449bbe6d1b6b5e1c627a22c445d14d489bd9bff86`.
Zamknięte trzy kolejne etapy, z ograniczeniami poniżej.

## 1. Stałe wywołanie resolvera

`src/legacy/match/human_control.odin` obsługuje wywołanie
`0x00600A50(club,0,1,NULL,0)`, używane przed korektą +0x7D.
Nie należy utożsamiać go z wariantem `(club,1,1,NULL,0)` z selekcji źródła.
Pierwszy argument flagowy równy zero włącza odczyty stanu sesji.

Jeśli club+0xCF istnieje i jego signed staff_id >= staff_limit-16,
indeks sesji to staff_id-staff_limit+16. Rekordy sesji mają stride 42735.
Oryginalny helper 0x005FE040 odczytuje dword +0x9ACE. Niezerowa wartość
wyklucza managera. Jeśli jest zero, resolver sprawdza dword +0x9A01;
niezerowa wartość także wyklucza managera. Gdy oba pola są zero, ten
wariant wywołania zwraca 1. Wykonuje przy tym również klasyfikator 0x0053B900.

Dla wykluczonego/nieobecnego managera lub starszego staff_id oryginał
sprawdza, czy club_id >= clubs-extra_clubs. Zwykły klub daje zero.
Klub afiliowany uruchamia przechodzenie po rodzicach: ta ścieżka nadal
nie jest portowana i API zwraca ok=false. Dotyczy to tylko rzeczywistej
potrzeby przejścia; afiliowany klub z aktywnym managerem może dać 1
bez czytania rodzica. Nieprawidłowe indeksy sesji również dają ok=false,
zamiast oryginalnej ścieżki diagnostycznej.

`python3 tools/penalty_oracle/run_human_control.py`: **1184 porównania,
zero różnic**. Cztery zwykłe ID klubów, obecny/nieobecny manager,
osiem ID staff (-1,0,15,16,17,31,32,47), cztery wartości każdego pola
stanu (0,1,-1,INT_MIN). Dodatkowo pięć afiliowanych ID 95..99
z 32 aktywnymi managerami. staff_limit=32, session_count=32,
clubs=100, extra_clubs=5. Dwa sprawdzenia kontraktu API potwierdzają
odrzucenie nieobsługiwanego rodzica i indeksu sesji poza zakresem;
nie są liczone jako porównania z oryginałem.

Oracle wykonuje pełny resolver oraz oryginalne helpery, z prawdziwą
tabelą sesji. Podmienione są wyłącznie adresy globali w prywatnym obrazie.
Raport: `research/experiments/human-control-result.json`.
Dane statyczne Ghidry: `research/experiments/human-control-static.json`.

## 2. Cały odcinek tworzący +0x7D

`src/legacy/match/working_attribute.odin` łączy bazę, resolver,
wybór managera, odczyt maski oraz finał w modelu wartości jednej migawki.
Obsługuje prawidłowy mecz, strony 0/1 i kontrakt resolvera powyżej.

`python3 tools/penalty_oracle/run_working_attribute.py`: **196608 scenariuszy,
393216 porównań, zero różnic**. Oryginał wykonuje nieprzerwany zakres
`0x006ECA84..0x006ECBC9`, z oryginalnym resolverem, tabelą sesji,
helperem managera, konwersją i czytnikami maski. Po ostatnim oryginalnym
zapisie oracle przechwytuje też prawdziwe lokalne +0x30, czyli common>150.
Nie jest to już wyłącznie sprawdzenie flagi po stronie portu.

Korpus: 16 profili atrybutów/modyfikatorów, 16 ścieżek, wszystkie signed
byte zawodnika, precyzje x87 24/53/64. Ścieżki obejmują zwykłe i afiliowane
kluby, managera bez aktywnej sesji, oba pola stanu, wartości ujemne,
brak obiektu managera/staff, sloty -1/11/127 i próg wieku 36/37.
Obie strony mają odrębne rekordy klubów, managerów i tablice masek.
Raport: `research/experiments/working-attribute-result.json`.

## 3. Nieprzerwane wykonanie od wejścia funkcji

`src/legacy/match/refresh_through_7d.odin` łączy selekcję źródła,
wszystkie wcześniejsze lokale/common oraz całe tworzenie +0x7D.
Przekazuje obliczone common i modifier, bierze wiek bieżącego zawodnika,
używa tego samego klubu i limitów co selekcja oraz sprawdza zgodność maski
z migawką pozycji. Wybrany zawodnik źródłowy nadal jest osobnym obiektem.

`python3 tools/penalty_oracle/run_refresh_through_7d.py`: **98304 scenariusze,
983040 porównań, zero różnic**. Oryginał biegnie od rzeczywistego wejścia
`0x006EC010` do `0x006ECBC9`, bez pomijania logiki między etapami.
Dopiero po końcowym zapisie +0x7D prywatny tail zapisuje pięć lokalnych
floatów i flagę +0x30 do bufora diagnostycznego poza modelowanym obiektem,
po czym wykonuje epilog. Dodatkowe wywołanie selektora i helpera źródła
przed przebiegiem służy przechwyceniu ich wyników; oryginalne wewnętrzne
wywołania nadal są wykonywane.

Porównania: slot, wartość helpera źródłowego, pięć float32, common int16,
końcowy float32 +0x7D i flaga high. 32 profile, 4 układy trafień/braków/
duplikatów, wszystkie packed bytes, obie strony, x87 24/53/64.
Uwzględnia brak ludzkiego managera, aktywnego, wykluczonego przez sesję
oraz stare ID. Dla aktywnego i wykluczonego managera selekcja źródła
używa przemapowanego wiersza (100..115); nie zakłada zawsze wiersza 3.
To ćwiczy różnicę obu wariantów wywołania resolvera w jednym przebiegu.
Raport: `research/experiments/refresh-through-7d-result.json`.

## Granice

Plik gry nie jest zmieniany; każdy runner sprawdza jego SHA-256 przed i po.
Korpusy są skończone, wejścia mają prawidłowe wskaźniki i indeksy.
Nie oznacza to obsługi dowolnych argumentów resolvera, przejść po rodzicach,
ogólnych aliasów klubu ani całej funkcji 0x006EC010. Migawki są stabilne;
nie sprawdzono równoczesnych zmian odczytywanych masek ani żywego meczu.
Następny odcinek zaczyna się w 0x006ECBCA i tworzy bazę pola +0x8D.
