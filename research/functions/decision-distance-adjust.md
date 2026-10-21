# Kontrakt następnego portu: 00711761..007118EA

Stan 2026-10-21: port Odin, izolowany oracle i ciągły dispatcher do `007118EA` zgodne w opisanej domenie.
EXE SHA-256 `0c78e7da6d0bcb4603fa179449bbe6d1b6b5e1c627a22c445d14d489bd9bff86`.
**98 instrukcji / 393 bajty**, wszystkie zgodne z EXE. Pięć skoków ma cele
wewnątrz zakresu albo we wspólnym wyjściu `007118EA`. Dziesięć CALL:
sześć `00945640` (__ftol), jeden `00945FF0` (power), trzy `0090CFC0` (RNG).
[Audyt bajtów, celów i stałych](../experiments/decision-distance-adjust-audit.json).

## Strażniki i wejścia

ESI wskazuje źródło, EBP — zachowany rekord wcześniejszego zapytania
przestrzennego (nie wskaźnik meczu). Czytane są signed `match+8EA9`,
źródłowe bajty pozycji `+102/+103`, strona `+27`, f32 `+95/+99`,
pozycja rekordu EBP oraz ramka: f32 `+18`, bajt trybu `+68`, ocena `+14`.
Pierwszy warunek wymaga signed stanu `<4`, następny dodatniej uporządkowanej
odległości. FNSTSW/TEST 0x41 wyklucza również NaN i zero.

W domenie poprawnych współrzędnych boiska EBP musi być ważnym rekordem, jeśli
strażniki przepuszczą wykonanie; nie wolno zastąpić go samym wynikiem dystansu.
Dodatkowe dane: tabela f32 od `00A15E44` i bajt przeciwnika w komórce źródła
`match+215E+(x*12+y)*90+58+(side==0)`. Sprawdzane jest exact byte 1,
a nie ogólna niezerowa zajętość.

## Pierwsza korekta, tylko tryb 2

1. `n=__ftol(distance)`, zapis dword ramki `+28`.
2. Rzeczywiste CRT power `(n,3.0)`, potem **FSTP double** do ramki `+9C`.
3. Kopia źródłowego f32 `+95` do ramki `+28`.
4. RNG z miejsca `007117BF`, bound 4; dword `draw+1` w ramce `+20`.
5. x87 `((attribute95*attribute95)+1.0)*0.5`, osobna konwersja __ftol,
   następnie **MOVSX AX** (wynik zawęża się do signed i16) do ramki `+20`.
6. Ten signed wynik jest mnożony przez zachowane `draw+1` i zapisany wcześniej
   double power. __ftol, potem zawijane dodanie do ramki `+14`.

Osobny oracle sprawdził wszystkie całkowite podstawy 0..32 × PC24/53/64 × oba flagi CRT (198 przypadków): zapisany double jest dokładnie n³. Port oblicza tę wartość samodzielnie; nie używa tabeli odpowiedzi oryginału. Nie gwarantuje surowego f80 ani ogólnego pow poza tą domeną. Szersze wyrażenia i końcowe progi sprawdza korpus całego bloku.

## Druga korekta, także poza trybem 2

Różnice pozycji źródła i EBP są liczone jako signed i32, brana jest wartość
bezwzględna, a następnie **MOVSX AL/CL** zawęża je do signed i8.
Indeks tabeli to `abs(dy)*9+abs(dx)` w domenie poprawnych współrzędnych.
FCOMP z double zero i TEST AH,0x40 wymaga równości (unordered także ustawia
bit; nie należy rozszerzać domeny na NaN bez analizy). Potem wymagany jest
opisany wyżej exact count 1 w komórce przeciwnika.

Pierwszy RNG `00711896`: bound __ftol(source99*float32(10)).
Drugi RNG `007118AF`: bound __ftol(source95*float32(10)). Pierwszy argument
pozostaje na stosie podczas drugiego wywołania; wymagane są poprawne aliasy
ESP i zachowanie stosu x87. Różnica `second-first` trafia do ramki `+20`.
Dalej x87 `(distance*float32(50)+float32(150))*(second-first)`, __ftol,
ustawienie dword ramki `+4C` na 1 i zawijane dodanie do ramki `+14`.

## Wyjścia i plan walidacji

Nie ma bezpośrednich zapisów do źródła ani meczu w tym bloku. Zmieniane są
ramka `+14/+20/+28/+4C/+9C` zależnie od ścieżki, RNG i rejestry. EBX, EDI
oraz martwe/żywe części EAX/ECX/EDX wymagają audytu konsumentów przy integracji;
nie wolno odziedziczyć kontraktu BL poprzedniego bloku bez tego sprawdzenia.
Stos x87 ma wrócić do wejściowej głębokości, CW do pierwotnej wartości.

Najpierw domknąć numerykę power→double→wynik oraz signed i16. Potem oracle
całego bloku z prawdziwą tabelą, wskaźnikiem EBP i trzema RNG; dopiero po nim
port oraz ciągły oracle `007110BB..007118EA`. Wymagane: stan −128/3/4/127,
odległości 0 i obok granic całkowitych, tryby 0/2/inne, zgodne/różne pozycje,
liczby przeciwników 0/1/2, obie strony, ujemne/zerowe/dodatnie bounds,
zawijanie ocen i pełne ramki (w tym zapisany double). Live stanowi osobną bramkę.

Od `007118EA` zaczyna się następna gałąź zależna od trybu, oceny i zegara;
nie należy do tego kontraktu. Polecenie statycznej weryfikacji:

```
python3 tools/choice_audit/decision_distance_adjust.py
```

## Port i dowód dynamiczny — 2026-10-21

Kod: `src/sim/geometry/decision_distance_adjust.odin` oraz
`src/sim/numeric/decision_distance_cube.odin`. Funkcja złożona
`decision_distance_step` wykonuje wcześniejsze kroki na tych samych surowych
wejściach i kontynuuje z zachowanym EBP/cache oraz wspólnym generatorem.
BL jest obliczany według nowego bloku: signed Y, a po zerowym dystansie tabeli
bajt indeksu komórki. Nie jest kopiowany bez zmian z poprzedniego kroku.
Kontrakt wyjścia obejmuje BL, ramkę i PRNG; nie obiecuje wszystkich rejestrów
scratch EAX/ECX/EDX/EDI ani całego EBX przy pominiętej gałęzi.

Istotna korekta kontraktu numerycznego: __ftol zwraca signed **64 bity**,
a caller dodaje do oceny jedynie EAX. Wynik powyżej INT32_MAX zawija się
modulo 2³²; nie zastępujemy go INT32_MIN. Port ma osobną konwersję
`decision_trunc_low32` i odrzuca wartości poza obsługiwaną domeną i64.
Zawężenie wcześniejszego wyniku przez MOVSX AX pozostaje osobnym krokiem.

Izolowany oryginał: **12 288 przypadków / 6120 zdarzeń RNG**, zero różnic
pełnych ramek, BL, stanu i uporządkowanych losowań. 2451 wejść power,
1638 korekt zbieżnej pozycji; wszystkie trzy bezpośrednie miejsca RNG oraz
393 losowania rekurencyjne. 843 ujemne / 618 zerowych / 4659 dodatnich
bounds. Obserwator zachowuje ramkę, śledzone rejestry i RNG względem
bazowego oryginału. Cała arena 1 MiB pozostaje bez zmian; CW i TOP zachowane.
Dwa uruchomienia identyczne. Wykryto 4 mutacje korpusu power i 13 mutacji
całego bloku. [Raport](../experiments/decision-distance-adjust-result.json).

Ciągły oracle **`007110BB..007118EA`: 432 przypadki / 4656 RNG /
78 strzałów / 24 dopisane rekordy presji**, zero różnic i identyczne
powtórzenie. Nowe miejsca: 81 losowań `007117BF`, po 237 z `00711896` i
`007118AF`. Wszystkie 33 mutacje wykryte, w tym double power, nowe pola
ramki i site/bound/result nowego RNG.
[Raport integracji](../experiments/decision-distance-step-result.json).
Regresja poprzedniej granicy do `00711761`: 432 przypadki / 4155 RNG,
zero różnic, wszystkie 25 mutacji wykryte.

Jawna domena: poprawne współrzędne boiska, skończone dekodowane f32 o module
zero lub 2⁻³²..32768, masked nearest-even PC24/53/64. Dla aktywnego power
wymagane trunc(distance) 0..32; dla samego __ftol wynik w signed i64.
NaN, inne zaokrąglenia, ogólny CRT i cały przebieg meczu są poza dowodem.
Nowe rozszerzenie do `007118EA` ma 32 zgodne wywołania live, lecz bez aktywnych nowych korekt. [Dokładny zakres pomiaru](decision-distance-live-20261021.md).

```
python3 tools/penalty_oracle/run_decision_distance.py
python3 tools/penalty_oracle/run_decision_choice.py --distance-adjust
python3 tools/penalty_oracle/run_decision_choice.py --score-margin
```

Korpus integracji modyfikuje wejścia celowo dla nowych ścieżek, zachowując
osobne aktywne przypadki presji/list i oba miejsca wyboru. Mniejsza liczba
strzałów względem poprzedniej serii wynika z innego korpusu, nie pominięcia
helpera. To testy skonstruowanych wejść na rzeczywistym oryginalnym kodzie.


## Rejestrator do nowej granicy — 2026-10-21

`run_decision_full_capture.py --distance-adjust` i ten sam tryb replay
obsługują wyjście `007118EA`, wszystkie trzy nowe miejsca RNG, pełną ramkę
(w tym double `+9C`) oraz BL. Odczyt i przywrócenie obejmują 81 miejsc
instrukcji. Starsze tryby pozostają dostępne.

Kontrolowany test rejestratora: sześć wywołań, 102 RNG, 13 zdarzeń nowych
miejsc, trzy wywołania power i pięć korekt nakładania. Zero różnic w dwóch
powtórzeniach; wykryte mutacje double, oceny oraz site/bound/result nowych
losowań. To skonstruowane wejścia oryginalnego kodu, nie pomiar meczu.
[Raport testu rejestratora](../experiments/decision-distance-tracer-self-result.json).
