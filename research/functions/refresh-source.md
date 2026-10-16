# Generator wcześniejszego float: daty, helper i arytmetyka

## Replay rzeczywistych wejść — 2026-10-16

`tools/runtime_probe/replay_refresh_source.py` porównuje oryginalne
004CF5F0,0053CE90 i006EBD70 z API Odin na31 zawodnikach przechwyconego
meczu Waterford Utd–Arsenal. Przechwycono bieżącą datę, staff/player,
club oraz odpowiednie79-bajtowe wiersze bazy i80-bajtowe linki.
19 zawodników pomija lookup przez próg staff;12 ma dopasowanie bezpośrednie.

PC24/53/64:93 przypadki,279 porównań,zero różnic. Porównano obecność
i indeks linku w lokalnym fixture, signed korektę oraz signed wynik źródłowy.
Oryginalny helper wykonuje własny lookup i obliczenie dat; inicjalizacja
CRT helpera dat jest pominięta sprawdzoną wcześniej flagą.

To prywatny replay PE z przeniesionymi wskaźnikami i indeksami linków;
działająca gra pozostaje bez modyfikacji. Nie obejmuje ścieżki aliasu,
pełnego odświeżania ani pomiaru x87 i kolejności PRNG wewnątrz meczu.
[Raport](../experiments/live-refresh-source-result.json),
[kolekcja](../experiments/live-match-links-result.json),
[test kolektora](../experiments/link-collector-checks.json).

EXE SHA-256 `0c78e7da6d0bcb4603fa179449bbe6d1b6b5e1c627a22c445d14d489bd9bff86`.
Analiza i wykonanie: 2026-10-15. Trzy etapy zamknięte; wybór zawodnika
źródłowego i pełna funkcja 0x006EC010 nadal otwarte.

## 1. Surowa różnica dat 0x0054CDB0

Port `src/legacy/date/difference.odin`. Datę opisują signed int16 day
oraz unsigned uint16 year; nie zakładamy kalendarzowego znaczenia day.
Wynik zaczyna się od first.day-second.day. Dla first.year<second.year
odejmuje długości lat (year-1)&65535 od first.year do second.year-1.
W kierunku przeciwnym dodaje długości lat po zmniejszeniu first.year,
aż do second.year włącznie. Reguła roku przestępnego jest gregoriańska,
ale przesunięcia pętli są różne: nie zastępujemy ich biblioteką dat.
W szczególności zamiana dat miejscami nie musi negować wyniku.

`python3 tools/penalty_oracle/run_date_difference.py`:
[raport](../experiments/date-difference-result.json), **3 014 656 wyników
int32, zero różnic**. Cały pierwszy day int16 dla 46 par lat: granice
0/65535, lat przestępnych i stuleci, ten sam rok i sąsiednie lata.
Nie wyczerpano wszystkich par lat/dni. Oracle wykonuje pełną funkcję,
z ustawioną flagą inicjalizacji statycznej, by pominąć rejestrację CRT;
oryginalne pętle, kopiowanie daty i obliczenia pozostają wykonywane.
Port zwraca wynik, bez emulowania pomocniczych globali scratch.

## 2. Wartość źródłowa 0x006EBD70

Port numeryczny `src/sim/penalty/refresh_source.odin`. Wywołujący korzysta
z dolnego signed bajtu wyniku; port zachowuje jego zawijanie.

Wejścia to signed wynik helpera powiązania, player+0x0D, club+0x80,
znaleziony wpis (signed +0x44 i packed +0x4F), klasyfikacja ID klubu,
unsigned staff+0x22, różnica dat i signed player+0x2F.

- Składnik reputacji: (player0D-club80)*binary64(0x3F60624DD2F1A9FC)+1.5,
  zapis double, potem ograniczenie do [-4,4].
- Składnik wpisu: link44*binary64(0x3F8B4E81B4E81B4F)+0.5, zapis double.
  Górny półbajt packed4F wybiera dodatek: 0/5 → -10, 1 → +2.5,
  2 → +2, 4 → -3, 6 → -15, 7 → -20, 8 → -50; 3 i 9..15 bez dodatku.
  Jeśli nie ma wpisu, składnik jest zerowy.
- Dla ID klubu powyżej progu źródłem stażu jest unsigned staff22*75;
  poza tym oryginalny helper różnicy dat.
- Jeśli staż>1000: factor=(staż-1000)*binary64(0x3F20624DD2F1A9FC)+1;
  poza tym factor=1.
- Wynik przed __ftol: player2F*factor - (link_adjustment²+5)*binary64(0.1)
  + składnik reputacji + składnik wpisu +0.5.

Zachowano osobne zaokrąglenia operacji x87 i zapisów double. Zapis double
zaokrągla do 53 bitów również przy x87 PC=64.

`python3 tools/penalty_oracle/run_refresh_source.py`:
[raport](../experiments/refresh-source-result.json), **86 016 scenariuszy,
172 032 porównania, zero różnic**. Porównano wynik źródłowy i helper
powiązania przy x87 24/53/64. Oryginalny helper wykonuje własne lookupy,
jump table i daty. Korpus obejmuje wszystkie 256 packed bytes,
16 profili i siedem konfiguracji wyszukiwania, bez ogólnych aliasów.
CRT inicjalizacji helpera dat jest pominięte przez flagę jak w etapie 1.

## 3. Lokalny float +0x18 i połączenie z +0x1C

Port `src/sim/penalty/refresh_earlier.odin` obejmuje trzy numeryczne
fragmenty: 0x006EC0C7..0x006EC0F6, 0x006EC244..0x006EC349,
0x006EC3B7..0x006EC3EF. Wybór źródła przez 0x00897590 pozostaje
oddzielny; test używa tego samego obiektu jako wybranego i bieżącego.

- initial=F32((source-15)*binary64(0x3FE364D9364D9365)).
- Wiek signed staff18: <18 mnoży przez F32 0.5; <21 przez 0.75;
  <24 przez F32(0x3F666666); 30<age<36 przez F32(0x3F866666).
- Jeśli różnica dat <(50-signed staff59)*10, kolejny mnożnik
  F32(0x3F666666).
- Jeśli signed staff5B<10, mnożnik to
  staff5B*F32(0x3C23D70A)+F32(0x3F666666), z kolejnością operacji x87.
- Korekta drużyny: ((signed M[0x1CE+side*2]-100)*
  binary64(0x3F80624DD2F1A9FC)+1)*wcześniejszy zapis float32.

Każdy etap zachowuje zapisy float32. Ujemne zero jest zachowywane przy
mnożeniu: znalezioną różnicę +0/-0 poprawiono przed końcowym raportem.
Pomocniczy model dyadyczny nie jest ogólnym emulatorem IEEE dla dowolnych
NaN/Inf/subnormalnych; obsługuje opisaną domenę tego portu.

`python3 tools/penalty_oracle/run_refresh_earlier.py`:
[raport](../experiments/refresh-earlier-result.json), **1 376 256 scenariuszy,
6 881 280 porównań, zero różnic**. Obejmuje wszystkie signed bajty wieku,
16 profili, siedem konfiguracji lookupu, 16 wariantów packed byte i trzy
precyzje x87. Porównano helper źródłowy, trzy etapy +0x18 oraz wynik
kontekstowego +0x1C obliczony bezpośrednio z wygenerowanego +0x18.
Nie jest to jeden nieprzerwany test całego początku 0x006EC010.

W oryginalnych fragmentach inicjalizowano scratch +0x24/+0x28 zerami,
aby operacje nieobserwowanych pól nie czytały przypadkowej pamięci.
Ich właściwe tworzenie pozostaje otwarte. Port kontekstowego float
rozszerzono do E=0 lub 2^-32<=|E|<=65536, by przyjmował wyniki generatora
bez wymuszania siatki 2^-16; jego wcześniejsza regresja 221 184 przypadków
również przeszła. Nie odtworzono jeszcze całej selekcji źródła i wszystkich
innych roboczych atrybutów; nie wykonano pomiaru pełnego meczu.

Wszystkie eksperymenty mapują oryginalny EXE do prywatnej pamięci,
relokują potrzebne odwołania i zachowują oryginalne helpery. game/ bez zmian.
