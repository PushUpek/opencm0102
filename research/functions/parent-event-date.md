# L1–L50: dodawanie daty w54C5B0

Port: `src/sim/records/parent_event_date.odin`.
[Wynik maszynowy](../experiments/parent-event-date-result.json),
[audyt instrukcji](parent-event-date-static.json).

## Kontrakt i arytmetyka

Wykonano oryginalne54C5B0 i417C10. Domena obejmuje nieujemną signed16
wartość dolnego słowa delta. Ujemna gałąź prowadząca do54C8E0 pozostaje
wyłączona. Jest to wystarczająca gałąź dla dodatnich czasów rodzica419840.

Data ma8 bajtów: signed16 dzień, unsigned16 rok i32-bitową flagę leap.
Dodawanie zachowuje zawijanie16-bitowe. Dzień po overflow może być ujemny;
oryginał wtedy nie normalizuje go dalej. Rok przy increment również zawija.
Dla każdego roku sprawdzane jest Gregorian leap: podzielny przez4 i albo
nie przez100, albo przez400. Dzień0 jest początkiem roku, limit364/365.
Wynikowa flaga leap jest przeliczona, niezależnie od wejściowej flagi.

Globalna data roboczaAE2420 i flagaAE2469 są częścią stanu. Zimne wejście
ustawia datę(40,1972,1), ustawia bit0 i rejestruje callback54C760.
Rejestracja94627A jest przechwycona: sprawdzono adres callbacku i liczbę
wywołań, bez rejestracji w runtime hosta. Pozostała inicjalizacja jest oryginalna.

Pięć konfiguracji buforów: osobne, output==source, source==scratch,
output==scratch i wszystkie równe. Inicjalizacja globalnej daty następuje
przed odczytem source; alias source==scratch przy zimnym wejściu zmienia
faktyczną datę wejściową. Port zachowuje tę kolejność.

## Wyniki

- 50 domen ×256 fixture =12800 porównań,0 różnic.
- 6400 zimnych inicjalizacji,7088 wyników ze zmienionym rokiem,
  1400 z ujemnym dniem po16-bitowym przepełnieniu.
- Delta:0,1,2,30,31,32,170,365,366,1461,32767 i wartości z niezerowym
  górnym słowem (65536,65537,65706,98303), plus7.
- Porównano dokładne8 bajtów output/source/scratch, flagę i rejestrację.
  Zachowane ABI/ESP/rejestry, adres wyniku, CW/TOP/SEH oraz guardy buforów.
- Dwa identyczne przebiegi;432 pojedyncze mutacje wyników odrzucono.

## Pięćdziesiąt domen

Każdy rok ×każdy dzień to osobna domena, z256 wariantami delta, flagi i aliasu.

| Punkt | Rok | Dzień |
| --- | --- | --- |
| L1 | 0 | 0 |
| L2 | 0 | 58 |
| L3 | 0 | 59 |
| L4 | 0 | 364 |
| L5 | 0 | 365 |
| L6 | 1 | 0 |
| L7 | 1 | 58 |
| L8 | 1 | 59 |
| L9 | 1 | 364 |
| L10 | 1 | 365 |
| L11 | 4 | 0 |
| L12 | 4 | 58 |
| L13 | 4 | 59 |
| L14 | 4 | 364 |
| L15 | 4 | 365 |
| L16 | 100 | 0 |
| L17 | 100 | 58 |
| L18 | 100 | 59 |
| L19 | 100 | 364 |
| L20 | 100 | 365 |
| L21 | 400 | 0 |
| L22 | 400 | 58 |
| L23 | 400 | 59 |
| L24 | 400 | 364 |
| L25 | 400 | 365 |
| L26 | 1900 | 0 |
| L27 | 1900 | 58 |
| L28 | 1900 | 59 |
| L29 | 1900 | 364 |
| L30 | 1900 | 365 |
| L31 | 1999 | 0 |
| L32 | 1999 | 58 |
| L33 | 1999 | 59 |
| L34 | 1999 | 364 |
| L35 | 1999 | 365 |
| L36 | 2000 | 0 |
| L37 | 2000 | 58 |
| L38 | 2000 | 59 |
| L39 | 2000 | 364 |
| L40 | 2000 | 365 |
| L41 | 2100 | 0 |
| L42 | 2100 | 58 |
| L43 | 2100 | 59 |
| L44 | 2100 | 364 |
| L45 | 2100 | 365 |
| L46 | 65535 | 0 |
| L47 | 65535 | 58 |
| L48 | 65535 | 59 |
| L49 | 65535 | 364 |
| L50 | 65535 | 365 |

## Odtworzenie i ograniczenia

`python3 tools/penalty_oracle/run_parent_event_registered.py` uruchamia L i M.
Wymagane CrossOver/cm-analysis, MinGW i Odin. Raport przypina hash oryginału,
źródeł i korpusu. Nie jest to pełny helper dla ujemnych przesunięć ani test
hostowego atexit. [Kompozycja daty z rodzicem i listą](parent-event-registered.md).
