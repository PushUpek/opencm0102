# Komplet63 wejść int16 i połączenie z dispatcherem

Tworzenie wszystkich pól `+11A..+196`, krok2, jest odtworzone.
Oryginał: `006EF840..006F0425`; dispatcher `006F0426..006F05B6`.
Bajt pomocniczy z `006EECBE..006EECE9` pozostaje dodatkowym wejściem buildera.
Plik gry ma SHA-256 zgodny z wcześniejszymi raportami.

Port końcówki: `src/sim/penalty/derived_tail.odin`.
`build_derived_inputs` łączy wcześniejsze6+12 z pozostałymi45 w pełną
`Derived_Attributes[63]`. Każdy slot jest jawnie wypełniony; mapa63 unikalnych
offsetów nie zawiera luk ani duplikatów między trzema grupami.
Kompozycja: `src/legacy/match/refresh_to_derived_all.odin`.

## Ostatnie45 wejść

| Oryginalny przedział | Nowe pola | Stan |
| --- | ---: | ---: |
| 006EFC1C..006EFEC7 | 8 | 26/63 |
| 006EFEC8..006F01F0 | 17 | 43/63 |
| 006F01F1..006F0425 | 20 | 63/63 |

Wszystkie wzory i miejsca zapisów znajdują się w
[mapie63 pól](../structures/derived-attribute-table.json).
Wyciąg45 zapisów i104 operandów stałych:
`research/experiments/derived-input-tail-static.json`.
Nazwy atrybutów w grze pozostają odrębnym zagadnieniem.

`L(v)` to signed int16 po `v*10+0.5`, `L2(v)` po `(v+v)*10+0.5`,
a `S(v)` po `(v*v+1)*0.5`. Każda operacja zachowuje wybrane zaokrąglenie
x87. Konwersja `00945640` obcina ku zeru do64 bitów; zapis/sign-extension
używa dolnych16 bitów. Dopiero te signed składniki są sumowane do średnich.

Pola+13C,+13E,+160,+162 mnożą sumę przekonwertowanych składników przez
oryginalną stałą binary64, następnie jeszcze raz wywołują konwersję.
Nie zastępujemy ich dzieleniem całkowitym. Bity stałych:

| Adres | Bity binary64 |
| --- | --- |
| 0096D728 | 3FCD6CDFA1D6CDFB |
| 0096D720 | 3FC3B13B13B13B14 |
| 0096D718 | 3FED1745D1745D17 |
| 00968E00 | 3FD999999999999A |

Dla+14E/+150/+152 i+140/+15C oryginał wykorzystuje zachowany na x87
zaokrąglony kwadrat, podwaja go, potem dodaje1 i mnoży przez0.5.
To inna sekwencja od zwykłego `S(v)` lub mnożenia gotowego int16 przez2.
Model zachowuje tę kolejność przez `dt_double_square`.

Pola+164,+16E,+178,+17A,+17C,+17E zaczynają od200, a+172/+174 od400.
To rzeczywiste instrukcje MOV oryginału, a nie wartości zastępcze portu.
Późniejszy dispatcher nadal przelicza te wartości według ich kategorii.
Końcowe+18A powstaje jako średnia signed wyników `S(f81)` i `S(fD9)`.

## Testy

| Test | Wykonania | Porównania | Różnice |
| --- | ---: | ---: | ---: |
| Trzy punkty końcowe45 wejść | 294912 | 7667712 | 0 |
| Pełne floaty →63 wejścia →63 wyniki dispatchera | 98304 | 40108032 | 0 |

Uruchomienia:

- `python3 tools/penalty_oracle/run_derived_tail.py`
- `python3 tools/penalty_oracle/run_refresh_to_derived_all.py`

Raporty w `research/experiments/`: `derived-tail-result.json` i
`refresh-to-derived-all-result.json`. Każdy zapisuje hashe źródeł i wyników
oraz sprawdza niezmieniony plik gry przed i po wykonaniu.
Testy wykonują rzeczywisty x86 oraz helper konwersji w prywatnym obrazie PE
w CrossOver, PC24/53/64, nearest-even, maskowane wyjątki.

Izolowane punkty końcowe to006EFEC8,006F01F1,006F0426. Każdy restartuje
korpus16 wzorców float,16 profili rozkładu,8 przesunięć i256 signed bajtów
seed. Wartości obejmują±0,±2^-32,okolice granic obcinania i zawijania,
wartości dodatnie i ujemne oraz ±(2^24-1).
Kontrakt dotyczy tylko20 floatów czytanych przez końcówkę; pozostałe14
nie są ograniczane jej walidacją. Wcześniejsze fragmenty mają własne kontrakty.

W integracji caller006EECB0 wywołuje cały006EC010 i wylicza seed.
Po pominiętym środkowym fragmencie od006EF840 do006F0425 wykonuje ciągle
wszystkie63 konstrukcje. Migawka przy006F041F wykonuje zastąpiony ostatni
MOV+18A i zachowuje63 wartości, potem wstrzykuje jawną karę i wchodzi
w niezmienioną pętlę dispatchera006F0426. Sprawdzamy63 wejścia i63 wyjścia,
a także wszystkie wcześniejsze punkty kontrolne, PRNG i17 wartości kary.

Pierwszą próbę integracji odrzucono: hook nadpisał CMP pod006F0428,
do którego wraca pętla. Przeniesienie migawki przed wejście pętli zachowuje
jej skok powrotny. Następnie cały test uruchomiono ponownie; raport dotyczy
wyłącznie poprawnego przebiegu. Żadne pliki gry nie były modyfikowane.

## Co pozostaje

Kara pozycyjna jest nadal jawnym parametrem kompozycji. Obliczenia
`006EECEA..006EF83F`, w tym pomocnicze bajty i pełne połączenie wyliczenia
kary, nie są przez nią potwierdzone. Po dispatcherze fixture pomija006F44A0.
To port i walidacja wskazanych etapów, nie całego ciągłego callera ani meczu.

Następne bramki: ogólne aliasy/rodzice i pozostały resolver klubów,
połączenie rzeczywistej kary i pominiętych etapów callera, GUI oraz
rzeczywiste wejścia/x87/kolejność PRNG. Licznik tworzenia int16:63/63,zero luk.
