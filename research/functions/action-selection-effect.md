# Wielu kandydatów i skutek po wyborze celu

Stan: 2026-10-24. Kontynuacja [poprzedniej serii](action-target-tail.md).
Oryginalny EXE: SHA256
`0c78e7da6d0bcb4603fa179449bbe6d1b6b5e1c627a22c445d14d489bd9bff86`.

## Zakres kodu

`src/sim/numeric/action_selection_effect.odin` odtwarza normalne obliczenia
`006F56C0..006F57D9`. Argument komendy jest signed16. Dla komendy `-1`
wybór współczynnika zależy od ścisłych progów pola `+4D`: 9500, 8750 i 7750.
Oryginał mnoży podaną ilość przez 12/10/8/6 i oryginalną stałą binary32
`0x3DBA2E8C`. Pozostałe komendy używają pola `+D5`, mnożnika 8.5, różnicy
od 200 oraz jednej z trzech stałych binary64. Klasy tabeli:

- 19, 33: `0x3FD86FB586FB586F`;
- 21, 36, 46: `0x3FE1745D1745D174`;
- pozostałe komendy: `0x3FC4F2094F2094F2`.

Każda operacja zachowuje precyzję PC24/53/64, a zapis do `+4D` zaokrągla
do binary32. Ujemny wynik jest zerowany. Ścieżka `-1` porównuje ponownie
wczytany zapis; pozostałe porównują jeszcze wartość x87 po FST. Odtworzone
jest też zachowanie `-0 - +0 = -0`. Funkcja nie wywołuje RNG i nie zapisuje
innych pól. Domena portu: skończone liczby/zera obsługiwane przez `sb_f32`
(bezwzględnie 2^-32..32768 albo zero); NaN, nieskończoności, subnormale
i zachowanie wyjątków zmiennoprzecinkowych pozostają poza kontraktem.

Wywołanie w `006C9889..006C98AB` jest warunkowe: tylko przy wybranym celu.
Przekazuje **zwycięzcę**, ilość `-1.0f` i bajt komendy rozszerzony ze znakiem.
Nie jest to aktualizacja zawodnika źródłowego. Oracle sprawdza zarówno
bezpośredni helper, jak i rzeczywiste wywołanie przez selektor.

`decision_execution_effect.odin` przedłuża poprzedni adapter pierwszego
kandydata o ten skutek. Zwraca osobno końcowy obraz zawodników, ponieważ
zagnieżdżony wcześniejszy wynik opisuje stan sprzed skutku.

`action_target_select_cell.odin` składa **pełne ciało dla kontekstu 16**:
kontrolę slotu/statusu → factor → admission → RNG(4) → wspólną korektę
`006CB780` i skan własnej strony → flagi → bazową punktację → klasyfikację
→ `0070D690` → kwalifikację → ścisłą redukcję zwycięzcy. Wspólna korekta
jest obliczana przy pierwszym dopuszczonym kandydacie i używana dalej;
PRNG, flaga i zwycięzca przechodzą pomiędzy kandydatami. Dopiero po całej
pętli wykonywany jest skutek na zwycięzcy. Duplikaty zachowują kolejność.

Wejścia pozostające jawnymi danymi: wskazana komórka, jej uporządkowana
lista indeksów, role/taktyka, metadane staff, relacje, kąt i stan meczu,
bramkarz oraz tabela RNG. To dane pamięci i kontekstu, nie przechwycone
oceny. Dystans do bramki pochodzi z portowanej tabeli, a oceny i losowania
powstają samodzielnie. Ujemny indeks reprezentuje NULL i jest odrzucany;
ujemny slot lub signed status >=2 pomijają ciało.

`decision_execution_cell.odin` łączy to ciało z dotychczasowym dispatcherem
od `007110BB` i przygotowaniem akcji. Domena ciągłego porównania obejmuje
kontekst 16, obecne źródło, normalne ścieżki helperów i wybrane komórki.
Oryginał wykonuje inicjalizację i rzeczywistą pętlę selektora; adapter Odin
otrzymuje już wybraną komórkę z jej surowymi wejściami. Nie jest to jeszcze
uniwersalny port całego `006C87E0` dla wszystkich komend i NULL źródła.

## Dowody

| Porównanie | Przypadki | RNG | Różnice | Mutacje |
|---|---:|---:|---:|---:|
| Sam `006F56C0`, PC24/53/64 | 49 152 | 0 | 0 | 255 |
| Dispatcher + pierwszy kandydat + skutek | 52 | 4 809 | 0 | 107 |
| Dispatcher + pełna pętla kontekstu 16 + skutek | 416 | 41 599 | 0 | 82 |
| Self-test kolektora na oryginalnych instrukcjach | 32 | 0 | 0 | — |
| Rzeczywisty helper w St. Pauli–Man Utd | 32 | 0 | 0 | 12 |

Oracle helpera sprawdza cały 446-bajtowy obraz zawodnika, fizyczny stos,
CW i TOP oraz identyczne powtórzenie. Korpus ma 7073 różne wartości komendy,
7395 przypadków komendy `-1` i 487 trójek z wynikiem zależnym od PC.
Statyczny audyt sprawdza 282 bajty instrukcji, stałe i tabelę klas bezpośrednio
w pliku PE; relokacje muszą wskazywać jawny operand adresowy instrukcji.

Oracle ciągły ma baseline bez obserwacji RNG, przebieg z obserwacją
oraz perturbację scratch dla każdego wejścia. Porównywane są wszystkie
40 rekordów zawodników, frame rodzica, wyjścia, pełna kolejność i stany
PRNG. W macierzy 416 przypadków: 120 wejść do akcji, 510 wykonań ciała,
409 dopuszczeń do RNG(4), 54 przebiegi z wybranym celem. Są zwycięzcy
późniejsi niż pierwszy kandydat. Osiem wzorców obejmuje liczności
0/1/2/5/11, odwróconą kolejność, duplikaty i pomijanie slotów/statusów.
Współrzędne komórek: (0,0), (2,3), (4,6), (6,9), (8,0), (1,3), (3,6), (5,9).
Liczniki gate/common w natywnych metadanych opisują ostatniego kandydata;
nie są sumą dopuszczeń całej pętli.

Niezoptymalizowane checkery ciągłe dostają na macOS stos 64 MiB przez linker:
`-extra-linker-flags:-Wl,-stack_size,0x4000000`. To wymóg dużych struktur
fixture i zagnieżdżonych wyników walidatora; nie jest pomiarem pamięci
przyszłego pełnego silnika.

## Pomiar rzeczywisty

Proces gry zweryfikowany przez ścieżkę izolowanego EXE i CWD, PID208/TID212.
Samodzielnie przygotowany sparing St. Pauli–Man Utd, 30 lipca 2001.
Kolektor używa trzech tymczasowych breakpointów: wejście helpera i dwa
wyjścia. Nie wywołuje funkcji zdalnie. Self-test kończy proces fixture
normalnie; zarówno self-test, jak i live przywróciły 3/3 instrukcje,
odłączyły debugger i zakończyły się z error=0.

Live: 32 zgodne wywołania, 32 zmienione pola `+4D`, komendy `-1` i 43,
PC53, bez zmiany PRNG i pozostałych bajtów rekordu. Mecz pozostał żywy
na pauzie przy 8 minucie, 0–0. Zrzut: `build/selection-next-paused.png`.
To live samego skutku, **nie** całej kolejności kandydatów ani selektora.

## Odtworzenie

```sh
python3 tools/penalty_oracle/run_action_selection_effect.py
python3 tools/penalty_oracle/run_decision_execution_effect.py
python3 tools/penalty_oracle/run_decision_execution_cell.py
python3 tools/runtime_probe/run_selection_effect_self_test.py
python3 tools/runtime_probe/audit_selection_effect_live.py
```

Ciągłe runnery przyjmują `--replay-existing`: sprawdzają hash EXE, binarnego
oracle, korpusu i źródeł natywnych przed odtworzeniem i mutacjami. Wine
jest potrzebny tylko do świeżej akwizycji i self-testu debuggera. Nie należy
uruchamiać dwóch instancji tego samego runnera równocześnie.

Raporty: `action-selection-effect-result.json`,
`decision-execution-effect-{acquisition,result}.json`,
`decision-execution-cell-{acquisition,result}.json`,
`selection-effect-tracer-self-test.json`, `selection-effect-live-result.json`
w `research/experiments/` oraz `action-selection-effect-static.json`
w `research/functions/`.

## Nadal otwarte

- Pozostałe konteksty selektora, NULL źródła i jego ścieżki diagnostyczne.
- Uniwersalna inicjalizacja i pozyskiwanie komórki zamiast wejścia adaptera.
- Rzeczywisty trace/replay całej pętli, wszystkich kandydatów i zwycięzcy.
- Dalszy `006CFE10`, pozostała akcja i zapis `source+198 = 0x10`;
  oracle zatrzymuje się w callerze na `0070ED8E`.
- Niezerowe gałęzie flag live, przyczyna wcześniejszej awarii i rzeczywisty
  event81; bieżąca seria nie zamyka tych zaległości.
- Pełny mecz Odin i końcowa bramka M10. Liczba zgodnych fragmentów nie
  zmienia automatycznie procentowej oceny całego etapu.
