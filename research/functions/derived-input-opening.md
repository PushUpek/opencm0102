# Kolejne trzy grupy wejść int16: 18/63 gotowe

Oryginał `006EFA25..006EFC1B`, SHA-256 pliku gry zgodny z raportami.
Port: `src/sim/penalty/derived_opening.odin` i kompozycja
`src/legacy/match/refresh_to_derived_opening.odin`.
Poprzednie sześć wejść: [osobny opis](derived-input-head.md).

## Wzory i kolejność

`L(v)` oznacza konwersję do dolnego signed int16 po `v*10+0.5`,
`L2(v)` po `(v+v)*10+0.5`, a `S(v)` po `(v*v+1)*0.5`.
Każda kolejna operacja FPU ma wybrane zaokrąglenie PC24/53/64;
`__ftol` obcina ku zeru. Dopiero przekonwertowane signed int16 są
sign-extended do32 bitów i użyte w sumowaniu/dzieleniu ku zeru.
Brak saturacji. `L2` zachowuje kolejność FADD przed FMUL, bez zapisu
pośredniego float32.

| Grupa | Offset | Wejście |
| --- | --- | --- |
| 1 | +18C | L(fA9) |
| 1 | +190 | trunc0((S(f85)+S(f79))/2) |
| 1 | +18E | trunc0((L2(f99)+300)/5) |
| 2 | +126,+128,+12A | L(f8D), obliczane przez oryginał oddzielnie |
| 3 | +12C,+196 | trunc0((L(fC5)+200)/2), oddzielne konwersje |
| 3 | +12E | S(fC5) |
| 3 | +130 | trunc0((L2(fC5)+200)/3) |
| 3 | +132 | S(fE5) |
| 3 | +134 | L(fE5) |

Duplikaty wzorów nie dowodzą tej samej roli w grze. Dispatcher używa
indeksu `(offset-11A)/2`; model jawnie mapuje te12 nieciągłych offsetów
na istniejącą tabelę kategorii. Nie uzupełnia45 nieznanych wejść zerami.
Kontrakt odczytywanych floatów: zero lub `2^-32<=abs(v)<=2^24`.
Inne27 floatów nie są przez ten fragment odczytywane ani walidowane.

## Walidacja fragmentów

`python3 tools/penalty_oracle/run_derived_opening.py`

Trzy osobne punkty końcowe `006EFACF`, `006EFB29`, `006EFC1C`
sprawdzają kolejno3,6,12 nowych pól. Każdy restartuje ten sam korpus:
3 precyzje,16 profili rozkładu16 wzorców float,8 przesunięć,256 raw.
Łącznie294912 wykonań i2064384 porównania signed int16,zero różnic.
Wartości obejmują oba zera,±2^-32,okolice granic obcinania i zawijania,
wartości dodatnie/ujemne oraz ±(2^24-1). Rzeczywisty `00945640` wykonuje
konwersje w każdym oryginalnym fragmencie. Raport:
`research/experiments/derived-opening-result.json`.

## Połączenie z odświeżaniem i dispatcherem

`python3 tools/penalty_oracle/run_refresh_to_derived_opening.py`

Oryginalny caller006EECB0 wykonuje cały006EC010 i ustala pomocniczy BL.
Tak jak w poprzednim teście pomijamy środkowy fragment kary i pomocniczych
bajtów. Od006EF840 do006EFC1B oryginał wykonuje już ciągle tworzenie18 wejść.
Trampolina przy006EFC1C zapisuje ich kopie i dopiero potem wstrzykuje
jawną karę. Następnie rzeczywista tabela i pętla przelicza63 pola.
Sprawdzamy18, dla których odtworzono tworzenie wejść;45 pozostałych slotów
zawiera tylko pamięć fixture i nie jest dowodem zgodności ich konstrukcji.
Po pętli pomijamy006F44A0 i wracamy oryginalnym epilogiem callera.

98304 przypadki /27721728 porównań /zero różnic.
Sprawdzane są nadal wszystkie wcześniejsze punkty kontrolne i stan PRNG,
pierwsze sześć wejść i wyników, a następnie12 nowych wejść i wyników.
Parametr kary ma17 wartości, w tym krańce int16. PC24/53/64,nearest-even,
maskowane wyjątki. To kompozycja zweryfikowanych etapów z jawną karą,
nie dowód całej ciągłej funkcji006EECB0 ani ślad meczu.
Raport: `research/experiments/refresh-to-derived-opening-result.json`.

Wszystkie testy modyfikują wyłącznie prywatny obraz PE. Plik gry jest
sprawdzany hashem przed i po wykonaniu; hashe źródeł są zapisane w raportach.
Następny kod006EFC1C tworzy+136,+138,+13A i dalsze wejścia;45 pozostaje.
Ogólne aliasy/rodzice klubów, pełna kara, pomocnicze bajty,006F44A0,
GUI oraz rzeczywiste wejścia/x87/kolejność PRNG pozostają osobnymi bramkami.
