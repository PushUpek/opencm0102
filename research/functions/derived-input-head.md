# Tworzenie pierwszych sześciu wejść int16

Oryginał: `cm0102.exe`, SHA-256
`0c78e7da6d0bcb4603fa179449bbe6d1b6b5e1c627a22c445d14d489bd9bff86`.
Zakres `006EF840..006EFA24` funkcji `006EECB0`, helper `006EECBE..006EECE9`.
Port: `src/sim/penalty/derived_head.odin`,
`src/sim/penalty/derived_goalkeeper_seed.odin` i kompozycja
`src/legacy/match/refresh_to_derived_head.odin`.

## Bajt zachowany w BL

Po odświeżaniu floatów oryginał czyta signed `player+0F`. Dla wartości >15
ustawia BL=20; dla pozostałych liczy `trunc0(0.75*v+5)` i zapisuje dolny bajt.
Stałe binary64 0.75 i5 są dokładne, a signed wejście jest bajtem, więc zapis
`trunc0((3*v+20)/4)` daje tę samą wartość przy każdej z trzech precyzji.
Nie zaokrąglamy ani nie obcinamy składnika przed dodaniem5.
To pomocnicza wartość, bez przypisywania jej nazwy atrybutu widocznego w GUI.

## Wzory

`fXX` oznacza końcowy float obiektu pod offsetem XX.
Niech `L(v)=int16(trunc0(round_p(round_p(v*10)+0.5)))`,
a `S(v)=int16(trunc0(round_p(round_p(round_p(v*v)+1)*0.5)))`.
Konwersja int16 zachowuje dolne16 bitów, bez saturacji. Każdy składnik
średniej jest już osobno przekonwertowany do signed int16 i sign-extended
przed sumowaniem. Dzielenie całkowite obcina w stronę zera.

| Offset | Wejście do dispatchera |
| --- | --- |
| +11A | trunc0((S(BL)+L(fA5)+L(fCD)+L(fAD)+L(f91)+L(f7D))/6) |
| +11C | Kopia wejścia +11A |
| +11E | L(fA9) |
| +120 | L(fA9) |
| +122 | trunc0((L(f81)+L(fA9))/2) |
| +124 | trunc0((S(f79)+S(f9D)+S(fE5)+S(f81)+100)/5) |

Na przykład średnia nie jest obliczana z nieobciętych floatów ani z wartości
nasyconych do zakresu int16. Wejścia +11E/+120 są równe, lecz dispatcher
stosuje do nich różne kategorie, odpowiednio1 i2.

## Trzy bramki walidacji

| Test | Przypadki | Porównania | Różnice |
| --- | ---: | ---: | ---: |
| Bajt BL, wszystkie signed player0F | 768 | 768 | 0 |
| Izolowane tworzenie sześciu wejść | 98 304 | 589 824 | 0 |
| Float refresh → BL → sześć wejść → dispatcher | 98 304 | 25 362 432 | 0 |

Każdy test wykonuje oryginalny kod i helper `00945640` w prywatnym obrazie PE
w CrossOver. Plik gry jest sprawdzany hashem przed i po teście i pozostaje
niezmieniony. PC24/53/64, nearest-even, maskowane wyjątki.
Izolowany korpus obejmuje wszystkie256 signed BL, 16 wzorców floatów
(w tym ±0, ±2^-32, okolice granic obcinania i zawijania oraz ±(2^24-1)).
Wykorzystuje 16 profili rozmieszczenia wartości i8 przesunięć.
Początkową próbę odrzucono: fixture nie przekazał stosowego wejścia FILD,
które oryginał przygotowuje przy006EF833. Po naprawie uruchomiono korpus
od nowa; raport dotyczy wyłącznie pełnego poprawnego przebiegu.

Test kompozycji zaczyna się w oryginalnym006EECB0, wykonuje rzeczywiste
wywołanie całego006EC010 i kod ustalający BL. Trampolina pomija środkowy
fragment kary i pól pomocniczych, przygotowuje oryginalne wejście FILD
w ESP+1C i przechodzi do006EF840. Po sześciu zapisach zapisuje ich migawkę,
wstrzykuje jawną karę int16 i wykonuje prawdziwą tabelę/pętlę006F0426
z licznikiem6. Następnie wraca oryginalnym epilogiem006F05BE..006F05C5,
pomijając006F44A0. Sprawdza wszystkie wcześniejsze pola/PRNG oraz BL,
sześć wejść, sześć wyników i karę. Kara ma17 wartości, w tym int16 min/max.
To kompozycja odrębnych fragmentów, nie ciągły port całej funkcji006EECB0.

Uruchomienia:

- `python3 tools/penalty_oracle/run_derived_seed.py`
- `python3 tools/penalty_oracle/run_derived_head.py`
- `python3 tools/penalty_oracle/run_refresh_to_derived_head.py`

Raporty w `research/experiments/`: `derived-seed-result.json`,
`derived-head-result.json`, `refresh-to-derived-head-result.json`.
Mapa63 pól jest rozszerzona o osobny status tworzenia wejścia.

## Pozostały zakres

Wejście numeryczne odczytywanych floatów: zero lub `2^-32 <= abs(v) <= 2^24`.
Pozostałe24 floaty nie jest odczytywane przez te wzory ani ograniczane tym
kontraktem. To istotne dla +E1, które po końcowych korektach może mieć większą
wartość. Ograniczenie jest kontraktem dokładnego akumulatora portu.
Bez NaN/infinity/subnormal i bez twierdzenia o domenie rzeczywistego meczu.

Gotowe6/63 wejść;57 pozostaje. Następny kod006EFA25 zapisuje najpierw +18C,
+190 i+18E, a dopiero potem wraca do+126 i dalszych offsetów. Dalsze wejścia,
środkowy fragment kary/pomocniczych bajtów i006F44A0 nie są pokryte nową
kompozycją. Ogólne aliasy/rodzice klubów i ślad rzeczywistego meczu pozostają
zgodnie z dotychczasowymi ograniczeniami.
