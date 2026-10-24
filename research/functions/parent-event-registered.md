# M1–M50: rodzic419840 z datą i zapisem listy

Port: `src/sim/records/parent_event_registered.odin`, składający prefiks,
klub, czas trwania, datę i listę. [Wynik](../experiments/parent-event-registered-result.json),
[statyczny audyt listy](parent-event-list-static.json),
[helper daty L1–L50](parent-event-date.md).

## Nowa granica wykonania

Oracle zaczyna od oryginalnego00419840. Przy41994E i4199FB nie ma już
checkpointów. Oryginał wykonuje oba fragmenty I/J, kopie daty417C10,
dodawanie54C5B0, append68D0D0 i konstruktor węzła68CFC0, następnie
wywołuje419AD0 i wraca przez własny epilog.

**419AD0 jest przechwycone na wejściu**, z zachowaniem thiscall. Porównano
context, source, effective club, route i dodatkowy duration. Nie wykonano
ciała419AD0; samo przechwycenie tych argumentów nie dowodzi dalszej reakcji.

**Alokator944CF1 jest adapterem** do rzeczywistego Windows HeapAlloc,
z guardami przed/za każdym przydziałem. Oryginalny alokator CRT nie jest
wykonany. Oryginalne instrukcje listy i kopiowanie payloadu zapisują realną
prywatną pamięć; węzły i dane są zwalniane po próbie. Atexit94627A jest
również granicą: rejestrację callbacku sprawdzono bez rejestrowania go w hoście.

Każdy fixture wykonano bez i z obserwatorami. Porównano pełny stan osób,
auxiliary, flag, relacji, generatora, listy/payloadów, rozmiary/ilość alokacji,
globalną datę roboczą, flagę inicjalizacji i przekazanie do419AD0.
ABI/ESP/nieulotne rejestry/CW/TOP/SEH oraz guardy pamięci są zachowane.

## Czas, rekord listy i przekazanie

Dla mode4 losowanie31 przy419A20 daje czas2..32. Pozostałe mode używają
losowania150 przy419A34 i czasu21..170. Następuje dodanie do kopii bieżącej
daty, bez resetu generatora po części klubowej. Sprawdzono wszystkie wyniki
0..30 oraz0..149, i refill w obu nowych miejscach.

Payload ma12 bajtów: source ID32-bit + wynikowa data8-bajtowa. Lista
przy context[0] ma count16/head/tail/cursor; oryginał alokuje węzeł14 bajtów,
potem payload12 bajtów, kopiuje dane i łączy next/previous. Cursor pozostaje
niezmieniony. Domena ma początkowo0..3 węzły, a wynik do4.

Przy odmowie alokacji węzła nie przybywa rekordu, lecz rodzic kontynuuje do
419AD0. Odmowa alokacji payloadu nie jest modelowana: konstruktor oryginału
kopiuje do zwróconego wskaźnika i może wtedy crashować. To odrębna ścieżka.

Przekazanie: mode1 →route2/extra−1, mode4 →route4/extra=duration,
inne →route1/extra−1. Jawny club ma pierwszeństwo; przy null używany jest
source+39. Tryby0/1/2/4/127/128/255 pokrywają signed8 interpretację.

## Wyniki

- 50 domen ×64 fixture ×PC24/53/64 =9600 porównań,0 różnic.
- 6000 aktualizacji,280845 losowań,54306 relacji,5400 decyzji polityki.
- 4200 faktycznych appendów,1800 odmów alokacji węzła:600 przy pustej
  i1200 przy niepustej liście. Łącznie10200 prób alokacji.
- 6000 przechwyceń419AD0:route1=3600,route4=1800,route2=600.
- 1200 fixture z ponownym wejściem;600 po udanym dopisaniu czwartego węzła.
  Flaga zatrzymuje cały drugi przebieg, również daty/listę/419AD0.
- Refill we wszystkich ośmiu miejscach RNG. Stan listy, dat i dalszego
  przekazania jest identyczny dla tych samych danych w PC24/53/64;
  dokładne f80/ftol wcześniejszego prefiksu nadal jest porównywane osobno.
- Dwa identyczne korpusy;2123 mutacje odrzucono, obejmując sloty śladu,
  relacje, wyniki liczbowe, każdy bajt nowych payloadów/linków/listy/daty
  i klasę wyników w każdej domenie/precyzji.

Świeże regresje: K9600/0,J12800/0,I38400/0,H/G po12800/0,
F/active81/gate/batch po10240/0,veto20480/0,expiry routing2624/0.
`odin check src/sim/records -no-entry-point` przeszedł.

## Pięćdziesiąt domen

Dziesięć topologii rosteru ×pięć układów relacji z K. Każda domena ma
64 logiczne fixture po3 precyzje, z guardami, aliasem auxiliary, powtórzeniem,
trybami, explicit club, długością/cursorem listy i cold/warm inicjalizacją.
Rok i dzień są dodatkowo przypisane do danej domeny.

| Punkt | Skład | Relacje | Rok | Dzień |
| --- | --- | --- | --- | --- |
| M1 | `no_club` | `empty` | 0 | 0 |
| M2 | `no_club` | `positive_source_slot` | 0 | 58 |
| M3 | `no_club` | `negative_source_slot` | 0 | 59 |
| M4 | `no_club` | `full_other_targets` | 0 | 364 |
| M5 | `no_club` | `mixed_identity_slots` | 0 | 365 |
| M6 | `empty_roster` | `empty` | 1 | 0 |
| M7 | `empty_roster` | `positive_source_slot` | 1 | 58 |
| M8 | `empty_roster` | `negative_source_slot` | 1 | 59 |
| M9 | `empty_roster` | `full_other_targets` | 1 | 364 |
| M10 | `empty_roster` | `mixed_identity_slots` | 1 | 365 |
| M11 | `self_only_roster` | `empty` | 4 | 0 |
| M12 | `self_only_roster` | `positive_source_slot` | 4 | 58 |
| M13 | `self_only_roster` | `negative_source_slot` | 4 | 59 |
| M14 | `self_only_roster` | `full_other_targets` | 4 | 364 |
| M15 | `self_only_roster` | `mixed_identity_slots` | 4 | 365 |
| M16 | `one_player_each_position` | `empty` | 100 | 0 |
| M17 | `one_player_each_position` | `positive_source_slot` | 100 | 58 |
| M18 | `one_player_each_position` | `negative_source_slot` | 100 | 59 |
| M19 | `one_player_each_position` | `full_other_targets` | 100 | 364 |
| M20 | `one_player_each_position` | `mixed_identity_slots` | 100 | 365 |
| M21 | `eight_identity_cycle` | `empty` | 400 | 0 |
| M22 | `eight_identity_cycle` | `positive_source_slot` | 400 | 58 |
| M23 | `eight_identity_cycle` | `negative_source_slot` | 400 | 59 |
| M24 | `eight_identity_cycle` | `full_other_targets` | 400 | 364 |
| M25 | `eight_identity_cycle` | `mixed_identity_slots` | 400 | 365 |
| M26 | `repeated_single_player` | `empty` | 1900 | 0 |
| M27 | `repeated_single_player` | `positive_source_slot` | 1900 | 58 |
| M28 | `repeated_single_player` | `negative_source_slot` | 1900 | 59 |
| M29 | `repeated_single_player` | `full_other_targets` | 1900 | 364 |
| M30 | `repeated_single_player` | `mixed_identity_slots` | 1900 | 365 |
| M31 | `alternating_two_players` | `empty` | 1999 | 0 |
| M32 | `alternating_two_players` | `positive_source_slot` | 1999 | 58 |
| M33 | `alternating_two_players` | `negative_source_slot` | 1999 | 59 |
| M34 | `alternating_two_players` | `full_other_targets` | 1999 | 364 |
| M35 | `alternating_two_players` | `mixed_identity_slots` | 1999 | 365 |
| M36 | `mixed_null_self_other` | `empty` | 2000 | 0 |
| M37 | `mixed_null_self_other` | `positive_source_slot` | 2000 | 58 |
| M38 | `mixed_null_self_other` | `negative_source_slot` | 2000 | 59 |
| M39 | `mixed_null_self_other` | `full_other_targets` | 2000 | 364 |
| M40 | `mixed_null_self_other` | `mixed_identity_slots` | 2000 | 365 |
| M41 | `mixed_with_refill` | `empty` | 2100 | 0 |
| M42 | `mixed_with_refill` | `positive_source_slot` | 2100 | 58 |
| M43 | `mixed_with_refill` | `negative_source_slot` | 2100 | 59 |
| M44 | `mixed_with_refill` | `full_other_targets` | 2100 | 364 |
| M45 | `mixed_with_refill` | `mixed_identity_slots` | 2100 | 365 |
| M46 | `shared_relation_blocks_with_refill` | `empty` | 65535 | 0 |
| M47 | `shared_relation_blocks_with_refill` | `positive_source_slot` | 65535 | 58 |
| M48 | `shared_relation_blocks_with_refill` | `negative_source_slot` | 65535 | 59 |
| M49 | `shared_relation_blocks_with_refill` | `full_other_targets` | 65535 | 364 |
| M50 | `shared_relation_blocks_with_refill` | `mixed_identity_slots` | 65535 | 365 |

## Odtworzenie i dalsza praca

`python3 tools/penalty_oracle/run_parent_event_registered.py` wykonuje L i M.
Raporty zawierają hash oryginału, źródeł i korpusów. Tymczasowe repeat/mutated
są usuwane po sukcesie. Potrzebne CrossOver/cm-analysis, MinGW i Odin.

L+M to100 ograniczonych domen, nie100 głównych zadań stage5. Domena klubowa
zachowuje source ID0/club ID0/count32/manager15 lub16 i partycje8/32.
Pozostają419AD0, inne partycje/parent-club, oryginalny allocator CRT,
ujemne daty54C8E0, szersze aliasy i awarie payload allocation. Reakcja81,
outer dispatcher, expiry/history i dowód live/full-match są nadal otwarte.
