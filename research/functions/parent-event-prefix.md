# I1–I50: guardy i prefiks liczbowy `00419840`

Produkcja: `src/sim/records/parent_event_prefix.odin` i
`src/sim/numeric/parent_event_decay.odin`. Wynik maszynowy:
[ parent-event-prefix-result.json ](../experiments/parent-event-prefix-result.json).

## Granica dowodu

Port obejmuje wejście `00419840` do checkpointu `0041994E`. Oracle wykonuje
oryginalne instrukcje oraz rzeczywiste RNG/CRT i `00945640` (ftol).
W prywatnej kopii obrazu pięć bajtów `8b463985c0` przy `0041994E` zastępuje
skok do oryginalnego epilogu `00419AB9`. Plik gry pozostaje niezmieniony.
Pełne wykonanie ani port całego `00419840` nie są ukończone.

Guardy zachowują kolejność: null source, null source+61, signed ID >= count,
ustawiony bit0 flagi. Port ogranicza obsługiwane ID do0..7; nie modeluje
arbitralnej pamięci przy ujemnych ID. Bit0 ustawiany jest przed losowaniami.
Powtórne wywołanie z ustawionym bitem zachowuje słowa i nie losuje ponownie.

## Arytmetyka i stan

Trzy losowania bound41 pochodzą z `004198B1`, `004198E6`, `0041991B`.
Kolejność signed16 zapisów to source61+B, +9, +D. Obliczenie ma trzy
punkty zaokrąglenia x87: draw * binary64(0.01), 1.0 − product, word * factor.
Stałe mają bity `3ff0000000000000` oraz `3f847ae147ae147b`.
Następnie oryginalny ftol obcina w stronę zera i przywraca CW, zapisując AX.

Sprawdzono nearest-even PC24/53/64 przy maskowanych wyjątkach. Porównanie
obejmuje dokładne 80-bitowe wartości przed ftol, pełne EDX:EAX, końcowe
słowa/flagę, kolejność RNG i stan generatora. Obserwowany i nieobserwowany
przebieg zachowują te same rekordy i RNG; sprawdzono ABI, ESP, nieulotne
rejestry, SEH, CW/TOP oraz guardy kontekstu, sąsiednich flag i rekordów.
Alias source61==source jest pokryty; dowolne częściowe nakładanie nie jest.

## Wyniki

- 50 domen ×256 logicznych fixture ×3 precyzje =38400 przypadków; 0 różnic.
- 33792 aktualizacje,101376 losowań,1536 przypadków z drugim wywołaniem.
- Każde z trzech miejsc losowań pokrywa wszystkie wyniki0..40 i refill.
- 2892 logiczne fixture dają różne końcowe słowa między precyzjami;
  11008 różni się dokładną wartością80-bitową. Zwykłe f64 nie zastępuje dowodu.
- Dwa niezależne przebiegi oracle dały identyczny korpus.
- 1198 pojedynczych mutacji zostało odrzuconych: każdy bajt wyjściowy
  oraz wybrane pola w każdej domenie i precyzji.
- Audyt dekodera porównał bajty206 instrukcji głównej funkcji,5 konstruktora
  i15 ftol,9 relokacji, stałe i checkpoint z oryginalnym PE.
  Statyczna inwentaryzacja całej funkcji nie oznacza wykonania jej ogona.

## Pięćdziesiąt domen

Każdy wiersz obejmuje768 przypadków, po256 dla PC24/53/64.

| Punkt | Domena |
| --- | --- |
| I1 | `null_source` |
| I2 | `null_auxiliary` |
| I3 | `id_equals_count` |
| I4 | `id_above_count` |
| I5 | `already_handled_bit` |
| I6 | `already_handled_all_bits` |
| I7 | `zero_initial_flag` |
| I8 | `other_even_flag_bits` |
| I9 | `three_signed_words_0` |
| I10 | `three_signed_words_1` |
| I11 | `three_signed_words_-1` |
| I12 | `three_signed_words_2` |
| I13 | `three_signed_words_-2` |
| I14 | `three_signed_words_3` |
| I15 | `three_signed_words_-3` |
| I16 | `three_signed_words_99` |
| I17 | `three_signed_words_-99` |
| I18 | `three_signed_words_100` |
| I19 | `three_signed_words_-100` |
| I20 | `three_signed_words_5750` |
| I21 | `three_signed_words_5751` |
| I22 | `three_signed_words_7249` |
| I23 | `three_signed_words_7250` |
| I24 | `three_signed_words_7251` |
| I25 | `three_signed_words_9000` |
| I26 | `three_signed_words_9850` |
| I27 | `three_signed_words_10000` |
| I28 | `three_signed_words_-5750` |
| I29 | `three_signed_words_-7250` |
| I30 | `three_signed_words_-10000` |
| I31 | `three_signed_words_-32768` |
| I32 | `three_signed_words_32767` |
| I33 | `three_signed_words_32766` |
| I34 | `three_signed_words_-32767` |
| I35 | `three_signed_words_16384` |
| I36 | `three_signed_words_-16384` |
| I37 | `three_signed_words_255` |
| I38 | `three_signed_words_-255` |
| I39 | `refill_at_first_draw` |
| I40 | `refill_at_second_draw` |
| I41 | `refill_at_third_draw` |
| I42 | `zero_bias` |
| I43 | `maximum_bias` |
| I44 | `wrapping_CRT_refill` |
| I45 | `auxiliary_aliases_source` |
| I46 | `repeat_is_idempotent` |
| I47 | `repeat_with_auxiliary_alias` |
| I48 | `preserve_high_flag_bit` |
| I49 | `all_source_flag_rows` |
| I50 | `mixed_signed_word_sweep` |

## Odtworzenie i dalsza praca

Uruchom `python3 tools/penalty_oracle/run_parent_event_prefix.py` z katalogu
repozytorium; wymaga CrossOver z butelką cm-analysis, MinGW i Odin.
Raport zawiera SHA256 źródeł i korpusu oraz przypięty hash oryginalnego EXE.
Korpus pozostaje w build/, tymczasowe pliki repeat/mutated są usuwane.

Następne zadania: relacje/polityka klubowa i roster w dalszym `00419840`,
data/duration/list allocation, `00419AD0`, następnie spięcie rodzica z reakcją81.
Final outer dispatcher, kompozycja expiry/history i dowód live/full-match
pozostają oddzielnymi otwartymi zadaniami. Ta seria to50 ograniczonych domen
prefiksu, nie50 głównych kamieni milowych całego stage5.
