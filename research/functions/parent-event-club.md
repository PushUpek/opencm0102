# J1–J50: relacje i skład klubu w `00419840`

Port biblioteczny: `src/sim/records/parent_event_club.odin`.
[Wynik maszynowy](../experiments/parent-event-club-result.json),
[audyt instrukcji](parent-event-club-static.json).

## Zakres i granica

Oracle wykonuje oryginalny fragment `0041994E..004199FB` przez adapter
rejestrów/stosu. W prywatnej kopii obrazu przy `004199FB` bajt `8B` zastępuje
RET, przed początkiem dat/listy. Plik gry nie jest modyfikowany. Fragment
potrzebuje source w ESI; adapter udostępnia także scratch stosu dla końcowego
odtworzenia EBP. Sprawdzono bilans stosu i stan x87/SEH; nie jest to dowód
pełnego ABI ani pełnego wykonania wejścia `00419840`.

Helpery `00547AF0`, `00600A50`, predykaty partycji i RNG/CRT są rzeczywiste.
Obserwatory zapisują argumenty i wynik, a następnie wywołują oryginał.
Każdy fixture wykonuje się również bez obserwatorów; porównane są pełne
bloki relacji oraz końcowy stan RNG. Rekordy osób i klubu pozostają
niezmienione; w blokach relacji dopuszczone są tylko sześć slotów1C..33.

Nie wykonano w tym oracle poprzedniego prefiksu liczbowego I, dat,
alokacji/listy ani `00419AD0`. Połączenie I+J pozostaje osobnym zadaniem.

## Zachowanie

Dla niepustego klubu oryginał wykonuje kolejno:

1. Wpis negatywny source → club+CF.
2. Politykę `600A50(club,1,1,0,0)`. To inne argumenty niż wcześniejsze
   expiry `(club,0,1,0,0)`; dotychczasowy port expiry nie został tu użyty.
3. Przy wyniku0 wpis odwrotny club+CF → source.
4. Wszystkie50 pozycji rosteru od club+D7. Null i source są pomijane.
   Losowanie bound signed8(+59) przy `4199AE`; wynik0 pomija dalszą pracę.
   Inaczej losowanie bound signed8(+5B) przy `4199BF`; wynik0 wpisuje
   negatywną relację zawodnika do source.
5. Końcowy wpis club+BF → source, także przy pustym składzie.

`547AF0` pomija null/self/brak bloku/istniejącą negatywną relację.
Dopasowanie pozytywne czyści pierwszy slot i kończy wywołanie.
Dalej używa pierwszego pustego negatywnego slotu; przy pełnych trzech
losuje bound3 przy `547B9A` i zastępuje wybraną relację. Kolejność tych
operacji jest zachowana. Wspólny blok relacji jest odczytywany ponownie
przy każdym wywołaniu; nie pracujemy na niezależnych migawkach osób.

## Domena

Identyfikatory to tokeny0=null,1=source,2=manager,3..8=inni.
Manager ma token0/1/2; BF i roster mogą mieć dowolny token0..8.
Relation-map0 oznacza brak bloku; pozostałe wartości1..8 wskazują blok,
więc równe wartości modelują aliasy. Source ID0, manager ID15/16, club ID0,
global count32 i partycje8/32. Dla tych konkretnych argumentów polityki
wynik1 wymaga managera token2 o ID16; pozostałe warianty dają0.
Parent traversal i inne partycje nie są dowiedzione.

Wszystkie granice RNG są małymi signed integerami, bez ścieżki dużego bound
z arytmetyką zmiennoprzecinkową. Model używa istniejącego `rng.bounded`.
Granica0 zwraca0 bez przesunięcia indeksu, ale pozostaje wywołaniem w śladzie.

## Wyniki

- 50 domen ×256 fixture =12800 przypadków,0 różnic.
- 548391 losowań:333630 przy4199AE,206790 przy4199BF,7971 przy547B9A.
- 111078 wywołań relacji,11520 decyzji polityki,21969 zmienionych bloków
  zliczanych osobno w każdym fixture.
- 47107 wywołań RNG z granicą0;2560 refillów, wszystkie trzy miejsca pokryte.
- Granice −128,−64,−2,−1,0,1,2,3,5,12,64,127; wszystkie replacement choices0..2.
- Maksymalnie105 wywołań RNG i53 relacji w jednym fixture.
- Dwa identyczne korpusy;1364 pojedyncze mutacje wykryte. Mutacje obejmują
  każde pole każdego slotu śladu RNG/wywołań (również niewykorzystane sloty),
  wszystkie sloty relacji i stan wyjściowy, plus próbki z każdej domeny.

Świeżo przebudowane regresje: I38400/0, H/G po12800/0,
F/active81/gate/batch po10240/0, veto20480/0, expiry routing2624/0.
`odin check src/sim/records -no-entry-point` przeszedł.

## Pięćdziesiąt domen

Dziesięć topologii rosteru ×pięć początkowych układów relacji.
Każda domena ma256 fixture: różne manager/BF, granice signed8, mapowania,
indeks i bias RNG. Topologia one-player sprawdza wszystkie50 pozycji.

| Punkt | Skład | Relacje |
| --- | --- | --- |
| J1 | `no_club` | `empty` |
| J2 | `no_club` | `positive_source_slot` |
| J3 | `no_club` | `negative_source_slot` |
| J4 | `no_club` | `full_other_targets` |
| J5 | `no_club` | `mixed_identity_slots` |
| J6 | `empty_roster` | `empty` |
| J7 | `empty_roster` | `positive_source_slot` |
| J8 | `empty_roster` | `negative_source_slot` |
| J9 | `empty_roster` | `full_other_targets` |
| J10 | `empty_roster` | `mixed_identity_slots` |
| J11 | `self_only_roster` | `empty` |
| J12 | `self_only_roster` | `positive_source_slot` |
| J13 | `self_only_roster` | `negative_source_slot` |
| J14 | `self_only_roster` | `full_other_targets` |
| J15 | `self_only_roster` | `mixed_identity_slots` |
| J16 | `one_player_each_position` | `empty` |
| J17 | `one_player_each_position` | `positive_source_slot` |
| J18 | `one_player_each_position` | `negative_source_slot` |
| J19 | `one_player_each_position` | `full_other_targets` |
| J20 | `one_player_each_position` | `mixed_identity_slots` |
| J21 | `eight_identity_cycle` | `empty` |
| J22 | `eight_identity_cycle` | `positive_source_slot` |
| J23 | `eight_identity_cycle` | `negative_source_slot` |
| J24 | `eight_identity_cycle` | `full_other_targets` |
| J25 | `eight_identity_cycle` | `mixed_identity_slots` |
| J26 | `repeated_single_player` | `empty` |
| J27 | `repeated_single_player` | `positive_source_slot` |
| J28 | `repeated_single_player` | `negative_source_slot` |
| J29 | `repeated_single_player` | `full_other_targets` |
| J30 | `repeated_single_player` | `mixed_identity_slots` |
| J31 | `alternating_two_players` | `empty` |
| J32 | `alternating_two_players` | `positive_source_slot` |
| J33 | `alternating_two_players` | `negative_source_slot` |
| J34 | `alternating_two_players` | `full_other_targets` |
| J35 | `alternating_two_players` | `mixed_identity_slots` |
| J36 | `mixed_null_self_other` | `empty` |
| J37 | `mixed_null_self_other` | `positive_source_slot` |
| J38 | `mixed_null_self_other` | `negative_source_slot` |
| J39 | `mixed_null_self_other` | `full_other_targets` |
| J40 | `mixed_null_self_other` | `mixed_identity_slots` |
| J41 | `mixed_with_refill` | `empty` |
| J42 | `mixed_with_refill` | `positive_source_slot` |
| J43 | `mixed_with_refill` | `negative_source_slot` |
| J44 | `mixed_with_refill` | `full_other_targets` |
| J45 | `mixed_with_refill` | `mixed_identity_slots` |
| J46 | `shared_relation_blocks_with_refill` | `empty` |
| J47 | `shared_relation_blocks_with_refill` | `positive_source_slot` |
| J48 | `shared_relation_blocks_with_refill` | `negative_source_slot` |
| J49 | `shared_relation_blocks_with_refill` | `full_other_targets` |
| J50 | `shared_relation_blocks_with_refill` | `mixed_identity_slots` |

## Odtworzenie i dalsze kroki

`python3 tools/penalty_oracle/run_parent_event_club.py` z katalogu repozytorium.
Wymagane: CrossOver/cm-analysis, MinGW i Odin. Raport przypina hash oryginału,
źródeł i korpusu. Korpus zostaje w build/, repeat/mutated są usuwane.

Pozostają: kompozycja prefiksu I z fragmentem J, rozszerzenie polityki o inne
partycje/parent-club, daty i lista w dalszym00419840,00419AD0, spięcie rodzica
z reakcją81, outer dispatcher i expiry/history. Nie jest to dowód live ani
pełnego meczu. J oznacza50 ograniczonych domen, nie50 głównych zadań stage5.
