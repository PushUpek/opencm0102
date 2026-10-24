# O1–O50:419840 z rzeczywistym419AD0

Port: `src/sim/records/parent_event_complete.odin` składa istniejący
`parent_event_registered` i `parent_event_followup`.
[Wynik maszynowy](../experiments/parent-event-complete-result.json),
[szczegóły419AD0 i N1–N50](parent-event-followup.md).

## Przesunięta granica

Oryginalne419840 wykonuje prefiks/liczby, klub/relacje, daty, listę,
a następnie rzeczywiste419AD0 i wraca przez oryginalny epilog.
Wejście419AD0 jest niezmodyfikowane. Obserwator przy callsite419AB4 zapisuje
argumenty i wywołuje oryginalny helper. Poprzednie capture419AD0 usunięto.
Nowe granice capture to786780 i7863F0; ich ciała pozostają niewykonane.

Przygotowanie wiadomości i próby odbiorców są częścią wyniku. Kolejka nie
jest przez te captures zapisywana; to nie jest jeszcze pełna dostawa zdarzenia.
Allocator944CF1 nadal jest guarded WindowsHeap adapterem; oryginalny CRT
allocator i atexit registration pozostają granicami jak w M.

## Wspólny stan i ważne ograniczenie aliasu

419AD0 dostaje wynikowy auxiliary+D po trzech przeliczeniach prefiksu.
Próg7500 jest rozstrzygany po tych zapisach, a nie na podstawie początkowej
wartości. Wszystkie efekty listy/dat/relacji i RNG oraz argumenty przekazania
pozostają porównywane jak w M. Payload wiadomości czyta bieżącą globalną
datę, a nie termin zapisany do listy.

Domena wymaga osobnego auxiliary. Poprzedni source61==source zapisuje słowa
pod+B/+9/+D, nakładając się na wskaźniki nazw pod+8/+C.419AD0 dereferencjonuje
te wskaźniki. Nie naprawiamy ich sztucznie między etapami: alias jest tutaj
wyłączony, a wcześniejsze dowody I–M pozostają ograniczone do swoich granic.
Bufory nazw i dwa rekordy odbiorców są prawidłowymi osobnymi rekordami.

Klub źródła zachowuje ID0; jawny alternatywny club ma ID701. Odbiorcy mają
tokeny0/1/2 i stałe ID901/902. Nazwy, wskaźniki odbiorców i global flag są
zmieniane pomiędzy fixture. Polityka klubowa zachowuje ograniczenia M:
source ID0/count32, manager15/16, partycje8/32.

## Wyniki

- 50 domen ×64 logiczne fixture ×PC24/53/64 =9600 porównań,0 różnic.
- 6000 aktualizacji i wejść do419AD0,5400 przygotowanych wiadomości.
- 6654 próby downstream:915 ogólnych i5739 targeted, w tym984 z null target.
- 280845 losowań,54306 helperów relacji,4200 realnych appendów,
  1800 odmów alokacji węzła. Refill we wszystkich8 miejscach RNG.
- Dwie strony progu7500 i wszystkie route1/2/4 są obecne. Drugi przebieg
  po ustawieniu flagi nie tworzy kolejnej wiadomości ani próby wysyłki.
- Dokładne222 bajty wiadomości, odbiorcy/sites/kolejność oraz wszystkie
  wcześniejsze wyniki są porównane. Wyniki końcowej części są identyczne
  dla tych samych fixture w PC24/53/64; f80/ftol prefiksu nadal jest porównane.
- Z/bez obserwatorów identyczny pełny stan osób/aux/flagi/relacji/RNG,
  dat/listy/payloadów/alokacji i wiadomości/prób. ABI/CW/TOP/SEH i guardy
  nazw, odbiorców, starych/nowych alokacji zachowane.
- Dwa identyczne korpusy;2373 pojedyncze mutacje odrzucono, w tym każdy
  bajt nowej wiadomości i pól prób, plus próbki każdej domeny/precyzji.

Świeże13 regresji: M9600/0,L12800/0,K9600/0,J12800/0,I38400/0,
H/G po12800/0,F/active81/gate/batch po10240/0,veto20480/0,
expiry routing2624/0. `odin check src/sim/records -no-entry-point` przeszedł.

## Pięćdziesiąt domen

Dziesięć topologii rosteru ×pięć układów relacji z rodzica, każda po64
fixture ×3 precyzje. Wspólne przebiegi obejmują guardy, podpisane tryby,
daty, listy0..4, odmowy alokacji, powtórne wejście i układy odbiorców.

| Punkt | Skład | Relacje |
| --- | --- | --- |
| O1 | `no_club` | `empty` |
| O2 | `no_club` | `positive_source_slot` |
| O3 | `no_club` | `negative_source_slot` |
| O4 | `no_club` | `full_other_targets` |
| O5 | `no_club` | `mixed_identity_slots` |
| O6 | `empty_roster` | `empty` |
| O7 | `empty_roster` | `positive_source_slot` |
| O8 | `empty_roster` | `negative_source_slot` |
| O9 | `empty_roster` | `full_other_targets` |
| O10 | `empty_roster` | `mixed_identity_slots` |
| O11 | `self_only_roster` | `empty` |
| O12 | `self_only_roster` | `positive_source_slot` |
| O13 | `self_only_roster` | `negative_source_slot` |
| O14 | `self_only_roster` | `full_other_targets` |
| O15 | `self_only_roster` | `mixed_identity_slots` |
| O16 | `one_player_each_position` | `empty` |
| O17 | `one_player_each_position` | `positive_source_slot` |
| O18 | `one_player_each_position` | `negative_source_slot` |
| O19 | `one_player_each_position` | `full_other_targets` |
| O20 | `one_player_each_position` | `mixed_identity_slots` |
| O21 | `eight_identity_cycle` | `empty` |
| O22 | `eight_identity_cycle` | `positive_source_slot` |
| O23 | `eight_identity_cycle` | `negative_source_slot` |
| O24 | `eight_identity_cycle` | `full_other_targets` |
| O25 | `eight_identity_cycle` | `mixed_identity_slots` |
| O26 | `repeated_single_player` | `empty` |
| O27 | `repeated_single_player` | `positive_source_slot` |
| O28 | `repeated_single_player` | `negative_source_slot` |
| O29 | `repeated_single_player` | `full_other_targets` |
| O30 | `repeated_single_player` | `mixed_identity_slots` |
| O31 | `alternating_two_players` | `empty` |
| O32 | `alternating_two_players` | `positive_source_slot` |
| O33 | `alternating_two_players` | `negative_source_slot` |
| O34 | `alternating_two_players` | `full_other_targets` |
| O35 | `alternating_two_players` | `mixed_identity_slots` |
| O36 | `mixed_null_self_other` | `empty` |
| O37 | `mixed_null_self_other` | `positive_source_slot` |
| O38 | `mixed_null_self_other` | `negative_source_slot` |
| O39 | `mixed_null_self_other` | `full_other_targets` |
| O40 | `mixed_null_self_other` | `mixed_identity_slots` |
| O41 | `mixed_with_refill` | `empty` |
| O42 | `mixed_with_refill` | `positive_source_slot` |
| O43 | `mixed_with_refill` | `negative_source_slot` |
| O44 | `mixed_with_refill` | `full_other_targets` |
| O45 | `mixed_with_refill` | `mixed_identity_slots` |
| O46 | `shared_relation_blocks_with_refill` | `empty` |
| O47 | `shared_relation_blocks_with_refill` | `positive_source_slot` |
| O48 | `shared_relation_blocks_with_refill` | `negative_source_slot` |
| O49 | `shared_relation_blocks_with_refill` | `full_other_targets` |
| O50 | `shared_relation_blocks_with_refill` | `mixed_identity_slots` |

## Odtworzenie i dalsze kroki

`python3 tools/penalty_oracle/run_parent_event_complete.py` wykonuje N i O.
Raporty przypinają hash EXE, źródeł i korpusów; repeat/mutated są usuwane
po sukcesie. N+O to100 ograniczonych domen, nie100 głównych zadań stage5.

Następne zadania: ciała786780/7863F0 i ich zależności, następnie rzeczywiste
przekazanie do kolejki. Nadal otwarte są inne partycje/parent-club, CRT
allocator, payload allocation failure, ujemne daty i szersze poprawne aliasy.
Kompozycja z reakcją81/expiry/outer queue i live/full-match wymaga dalszego dowodu.
