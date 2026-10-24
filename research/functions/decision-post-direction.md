# Pełny helper kierunku i dalszy caller — 2026-10-25

## Wynik i granice

Punkty 1–8 bieżącej serii wykonane w opisanej domenie. Punkt 9 jest częściowy:
przeniesiono kolejkę sześciu bezpośrednich komunikatów, bez filtrów, powtórek
i rodzin rekurencyjnych. Punkt 10 jest częściowy: oryginalne sprzątanie i epilog
wykonano niezależnie na prywatnej ramce, ale nie w jednej ciągłej ścieżce od
wyboru akcji. Uzyskano osobny pomiar pierwszego ryzyka32/151 RNG bez różnic;
nie jest to pomiar nowego helpera kierunku. Pełny caller i etap 5 są otwarte.

## Helper 006CFC60 → 006E9820

`action_direction_complete` składa poprzedni prefiks z pozostałą częścią funkcji:
potęgą staff5C do 1,5, korektami współczynnika, dwudziestoma ramionami tablicy
komend oraz rzeczywistymi skutkami energii i dyscypliny. Obejmuje zapisy do obu
rekordów zawodnika, trzy wskazane bajty wyjścia, AL, balans, fazę oraz RNG.
Alias zawodników propaguje zapis do obu widoków. Wskaźniki wyjść są osobne.

Współczynnik uwzględnia sędziego, karę strony, licznik zespołu, kontekst klubu
oraz ograniczenie 0,1..10. Każdy oryginalny zapis do binary64 jest odtworzony;
oracle obserwuje rzeczywiste bity tego współczynnika i signed korektę BL.
Nie przyjmujemy tych wyników jako wejścia portu.

Potęgowanie używa stałoprzecinkowych log2/exp2 Q96, z jawnym zaokrąglaniem
odpowiadającym etapom x87. Nie korzysta z hostowego pow ani tablicy odpowiedzi.
Dla staff5C=25, PC64 i braku relacji z celem oryginalna sekwencja daje po
konwersji 2499 lub 624 zamiast matematycznych 2500/625. Izolowany test obejmuje
wszystkie nieujemne signed wartości 0..127, obie skale, relację celu,
trzy precyzje i oba profile flagi CRT.

Modyfikator energii najpierw zapisuje współczynnik do f32, a następnie mnoży
energię, zachowując produkt przed floor/cap. Odtworzenie anulowania przy
amount=-5 wymagało dekodera małych normalnych f32. Dyscyplina wykonuje prawdziwe
losowania `00716573`, inkrementację byte+FF i warunkowy zapis target do +1A6.
Nieużywany wynik pośredniego power energii nie jest materializowany; zakres
nie obejmuje wyjątków FPU ani handlerów wyjątków.

Domena: nearest-even PC24/53/64, staff5C 0..127, wymagany rekord źródła,
side0/1, referee27 0..20, gdy jest odczytywany. Pozostałe bajty sędziego
pozostają signed. Energia wejściowa to signed zero albo skończone
|2^-16..5000|; specjalne IEEE i subnormalne wejścia nie należą do kontraktu.

## Caller i ciągłe wykonanie

`action_post_direction` kontynuuje od `0070EDA6`, używając własnych wyników
helpera. Dekoduje obie oryginalne tablice `0070F85B`/`0070F8B8`, wybiera
komunikaty, odtwarza dodatkowe RNG i przygotowuje argumenty następnych wywołań.
Ścieżka argumentu 0 obejmuje odczyt roli i rzeczywiste ważone zapytanie
`006C3A00` do obliczonego składu. Kolejność RNG to prefiks callera, zagnieżdżony
helper, następnie dalszy caller; lokalny trace helpera ma 16 rekordów.

`decision_execution_post_direction` łączy go z poprzednim wyborem, ryzykiem,
pętlą i rejestracją zdarzeń. Dane staff, obie sylwetki i skład pochodzą z
wcześniejszych obliczeń. Nie używa przechwyconego wyniku helpera.

Granice nadal są jawne: komentarz `006D6F70`, `006F0630`, `006CFCD0`,
`006BB9A0`, `0070D430` i ich późniejsze ścieżki. Zatrzymanie przed CALL nie
podstawia odpowiedzi i nie pozwala kontynuować tak, jakby helper się wykonał.
Kontrolowany korpus nie zawiera wyjścia 9-argumentowego `0070EF39`; kod tej
ścieżki jest obecny, lecz nie ma dla niej niezależnego przykładu. Nieznane górne
bajty argumentów bajtowych są maskowane; nieodczytane, niezainicjalizowane
frame+28 nie jest traktowane jako znane wyjście po AL=0.

Ciągły korpus: 422 scenariusze, 81 wejść prefiksu akcji, 208 aktywnych
kontekstów wejściowych, 36 wywołań kierunku, z czego 3 aktywne. Wszystkie trzy
aktywne przechodzą przez power i ramię `006EA0A8`. Sędzia jest w tym korpusie
null; jego zależności pokrywa osobny pełny oracle. Szeroka próba izolowana
nie zastępuje tego wąskiego pokrycia ciągłego.

## Kolejka komentarzy

`commentary_queue` odtwarza pełną operację kolejki dla kodów 2168,211D,2133,
216D,1F40,21DE: oznaczenie komunikatu w meczu, minutę, reset okresu,
wybór ważonego wariantu, pierścień 12 rekordów po 14 bajtów, historię do
700 wpisów, usuwanie starszych wpisów i flagi stron/odczytu.
Definicje i wagi są surowymi danymi wejściowymi, nie odpowiedziami oracla.

Domena wymaga match+8EB3=2, wyłączonego filtra pogodowego i queue+3=0.
Dla poprawnego komunikatu inne tryby, replay i rodziny rekurencyjne są
odrzucane. Nieprawidłowe argumenty mają rzeczywisty wczesny powrót bez zapisu.
To osobny port, jeszcze nie ciągłe domknięcie komentarzy w callerze.

Oracle wykonuje oryginalną funkcję od wejścia do rzeczywistego RET28.
Porównuje wszystkie 11628 bajtów kolejki, ślad RNG i stan PRNG. Cały rekord
meczu musi pozostać bez zmian poza jednym wskazanym dwordem komunikatu.
Pokrywa 6144 scenariusze, signed zegar, osiem profili okresu, różne indeksy,
historię przy granicy 700 i 0..8 wariantów. Dane definicji są syntetyczne;
nie zaliczamy tym normalnego meczu live.

## Cleanup i epilog

`decision_dispatcher_cleanup` wywołuje istniejący port rzeczywistego
destruktora `0068D040`, ustawia stan -1 i wynik AL=0. Test x86 wchodzi w
`00713CC5` z prywatną ramką o układzie oryginalnego dispatchera, rzeczywistą
ster­tą i łańcuchem SEH. Oryginał zwalnia payload, potem węzeł, wykonuje
`00713BDE`, przywraca SEH/rejestry i wraca przez rzeczywisty RET4.

W 1536 scenariuszach wykonano 12264 rzeczywiste zwolnienia. Sprawdzono stos,
rejestry zachowywane, stan -1, AL, CW/TOP, brak podwójnego zwolnienia i stan
nagłówka. Lista ma 0..8 węzłów, również count niezgodny z długością: destruktor
idzie po next. Count, tail i cursor pozostają niezmienione; head staje się null.
Natywne adresy nie są serializowane — identyfikatory są normalizowane przed
porównaniem powtórzeń.

To dowód zamknięcia tego bloku, nie połączenia pełnej wcześniejszej ramki
callera z jego sprzątaniem. Wyjątki/odwijanie i błędy alokatora są poza domeną.

## Wyniki i reprodukcja

| Próba | Przypadki | RNG | Wykryte mutacje |
|---|---:|---:|---:|
| Power | 3072 | 0 | 12 |
| Pełny helper kierunku | 98304 | 218094 | 536 |
| Kontrolowany dalszy caller | 24576 | 36673 | 469 |
| Ciągły caller z kierunkiem | 422 | 41613 | 806 |
| Kolejka sześciu komunikatów | 6144 | 4575 | 57 |
| Cleanup i epilog | 1536 | 0 | 25 |
| Łącznie | 134054 | 300955 | 1905 |

Wszystkie porównania bez różnic. Powtórzenia identyczne. Mutacja jest celową
zmianą oczekiwanego wyniku, nie dodatkowym scenariuszem zgodności.

```sh
python3 -B tools/penalty_oracle/run_action_direction_series.py
python3 -B tools/penalty_oracle/run_decision_execution_post_direction.py
python3 -B tools/penalty_oracle/run_queue_cleanup.py
```

Wymagane Odin, i686-w64-mingw32-gcc oraz istniejąca butelka cm-analysis.
Raporty `research/experiments/*-result.json` zawierają hashe oracla, korpusu,
źródeł, pokrycie i ograniczenia. Zbiorczy raport:
`decision-post-direction-series-result.json`.

Regresje: poprzedni ciągły post-helpers 422/43446 RNG, prefiks kierunku
24576/11442 RNG i poprzedni kontrolowany post-helpers 24576/20217 RNG bez różnic.
Cztery pakiety Odin przechodzą `odin check -no-entry-point`.

## Następne prace

1. Przenieść filtry `006D60B0`/`006D5D80`, replay i wymagane rekurencyjne
   komunikaty; połączyć kolejkę z rzeczywistymi wyjściami callera.
2. Uzyskać niezależny przykład `0070EF39`, a następnie przenieść kolejne
   helpery akcji zamiast przesuwać granicę z podstawioną odpowiedzią.
3. Połączyć stan listy i prawdziwą ramkę pełnego dispatchera z jego cleanupem.
4. Widoczność gry przywrócona po pokazaniu okna przez użytkownika.
   Osobny live pierwszego ryzyka32/151 RNG bez różnic,17/17 restore,
   brak debuggera po pomiarze i ponowna pauza30min. Dowody:
   `first-risk-live-session-result.json`. Live nowego kierunku pozostaje otwarte.
