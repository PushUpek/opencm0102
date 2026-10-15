# Helper managera i finał +0x7D

EXE SHA-256: `0c78e7da6d0bcb4603fa179449bbe6d1b6b5e1c627a22c445d14d489bd9bff86`.
Port: `src/sim/penalty/working_finish.odin`.

## Helper 0x00544410

`working_staff_score` odtwarza pełny helper razem z końcową konwersją
`0x00945640`. Wszystkie działania poniżej mają wybraną precyzję x87
24/53/64 i nearest-even, poza końcową konwersją obcinającą do zera:

1. n = (signed word staff+4 + 2 * signed byte argument) * binary64(0.05) + 10.
2. square = n*n, potem square *= binary64(0.1).
3. n = (square+n) * binary64(1/3) + binary64(0.5).
4. Ograniczenie do [1,20], następnie oryginalna konwersja i dolny signed byte.

Mnożenie i dodawanie są odrębnymi operacjami. Nie zakładamy monotoniczności
w całej domenie int16. Kwadrat 64-bitowej mantysy może wymagać wszystkich
128 bitów unsigned. Lokalny `ws_square` zaokrągla taki iloczyn przed konwersją
do signed i128. Wstępna wersja z mnożeniem signed przepełniała się dla
p=64, field04=-32766 i argument=-128; została odrzucona. Raport końcowy
pochodzi z ponownego wykonania po poprawce. Ogólne `rf_mul` nie było zmieniane.

`python3 tools/penalty_oracle/run_working_staff_score.py`: **1 376 256
porównań, zero różnic**. Wszystkie wartości int16 i siedem signed byte
(-128,-1,0,1,10,20,127) w trzech precyzjach. Oracle wykonuje cały oryginalny
helper i jego oryginalną konwersję. Sprawdza zachowanie control word.
Raport: `research/experiments/working-staff-score-result.json`.

## Korekty i skala 0x006ECB0C..0x006ECBC9

`working_finish` przyjmuje wynik rozstrzygnięcia sterowania klubem jako bool.
Wywołanie resolvera i wybór klubu w `0x006ECADD..0x006ECB0B` nie należą do
tego zakresu i nie są oznaczone jako ukończone.

Gdy wynik resolvera jest zerowy, oryginał szuka obiektu w
`M+0x904D+side*0xD0`, potem wskaźnika staff pod jego +0x69. Brak któregokolwiek
wskaźnika lub niezerowy wynik resolvera wybiera domyślne dodanie binary64(0.225).
W pozostałych przypadkach wywołuje helper ze staff+4 i signed staff+0x21,
po czym dodaje do bazy `(score-13)*binary64(0.1)`. Najpierw mnożenie,
następnie dodawanie do float32 bazy; wynik zapisany jako float32.

Potem następują kolejno:

- Dolne ograniczenie float32 do zera.
- Jeśli pierwsza maska ma bit 0x20 oraz którykolwiek z bitów 0x0C,
  mnożenie przez binary64(0.95) i osobny zapis float32.
- Mnożenie przez binary64(0.5), dodanie 5 i zapis float32 do +0x7D.

Port otrzymuje rozstrzygnięte wejścia has_manager oraz first_mask. Brak meczu
lub nieprawidłowy signed slot daje maskę zero. API obsługuje finite base
z domeny rc_float_valid i trzy jawne tryby precyzji. Znak ujemnego zera jest
ujęty w korpusie. Nie wykonano walidacji na rzeczywistym meczu.

`python3 tools/penalty_oracle/run_working_finish.py`: **319 488 porównań
bitowych, zero różnic**. Oracle rozpoczyna oryginalny fragment pod 0x006ECB0C
z dostarczonym EAX (0,1,255,-1), wykonuje rzeczywiste odczyty obiektów,
cały helper 0x00544410, konwersję i oryginalne czytniki maski 0x006C38C0.
Nie zastępuje helperów atrapami. Kończy po ostatnim zapisie pod 0x006ECBC7.

Korpus łączy 16 profili bazy/pola managera, 10 ścieżek wskaźników/slotów,
wszystkie signed byte staff+0x21 oraz osobny przebieg wszystkich 65536 masek,
w każdym z trzech trybów x87. Obie strony mają różne tablice masek,
aby wychwycić błędny wybór strony. Sloty: 0,10,-1,11,127,-128,1,5,9,2.
Profil obejmuje brak meczu, brak obiektu managera, brak staff i niezerowe
wyniki resolvera. Wszystkie wskaźniki poza zamierzonymi NULL są poprawne.
Raport: `research/experiments/working-finish-result.json`.

Źródła oracle relokują tylko operandy stałych i wstawiają return w prywatnym
obrazie pamięci; plik game/cm0102.exe nie jest modyfikowany. Snapshot masek
jest stabilny: port korzysta z jednej maski, oryginał może odczytać ją dwa razy.
Nie sprawdzono współbieżnych mutacji ani wszystkich kombinacji wejść.
Nadal otwarte: resolver przed tym fragmentem, połączenie z początkiem funkcji,
pola od +0x8D i późniejsze kombinacje int16.
