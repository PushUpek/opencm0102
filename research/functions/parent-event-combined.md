# K1–K50: wspólny prefiks liczbowy i klubowy `00419840`

Produkcja: `src/sim/records/parent_event_combined.odin` składa istniejące
`parent_event_prefix` i `parent_event_club`, przekazując ten sam stan RNG.
[Wynik maszynowy](../experiments/parent-event-combined-result.json).

## Co jest teraz połączone

Oracle zaczyna w oryginalnym wejściu `00419840`, wykonuje guardy,
ustawienie flagi, trzy przeliczenia signed16 i dalej wszystkie instrukcje
fragmentu klubowego. Przy `0041994E` nie ma już checkpointu ani adaptera.
Kod przechodzi do klubu z rzeczywistymi rejestrami i stanem po prefiksie.

Jedyny checkpoint znajduje się przy `004199FB`: pięć oryginalnych bajtów
`8b16538d44` w prywatnym obrazie zastępuje JMP do oryginalnego epilogu
`00419AB9`. Skok następuje przed push EBX i datami. Wywołanie używa
oryginalnego thiscall z context/source i argumentami `(source,null,4)`.
Sprawdzono ESP oraz zachowanie EBP/EBX/ESI/EDI, SEH, CW i TOP.
Jest to dowód ABI powrotu do tego checkpointu; dalsza funkcja jest otwarta.
Plik gry pozostaje niezmieniony.

Oryginalne RNG/CRT, ftol, helper negatywnych relacji547AF0 i polityka600A50
pozostają wykonane. Dla każdego fixture porównano przebieg z obserwatorami
z przebiegiem bez nich: pełne osoby, auxiliary, flagi, relacje i RNG są zgodne.
Guardy chronią pozostałe bajty rekordów/klubu/kontekstu oraz sąsiednie flagi.

## Kontrakt kompozycji

Wczesny powrót z prefiksu zatrzymuje także całą część klubową. Samo zwrócenie
zera losowań nie byłoby wystarczające: sprawdzane są również brak wywołań
relacji i polityki oraz niezmienione bloki. Po udanej aktualizacji część
klubowa otrzymuje stan po trzech losowaniach41. Nie resetuje się indeksu,
bias ani CRT między etapami.

Po ustawieniu flagi ponowne wejście nie zmienia słów ani flagi i nie wykonuje
losowań, polityki ani helperów relacji. Natomiast pierwsze wywołanie może
zmieniać współdzielone bloki relacji wielokrotnie podczas przejścia rosteru.

Domena zachowuje ograniczenia I/J: source ID0, count32 poza guardami count0/−1,
club ID0, manager null/source/manager ID15 lub16, partycje8/32.
Równe mapowania relacji modelują wspólne bloki. Auxiliary może być osobnym
rekordem albo source61==source; słowa+B/+9/+D nie zachodzą wtedy na pola
czytane przez klub. Dowolne częściowe nakładanie pamięci jest poza domeną.

## Wyniki i sprawdzone pola

- 50 domen ×64 logiczne fixture ×PC24/53/64 =9600 porównań,0 różnic.
- 6000 aktualizacji,274845 losowań,54306 wywołań relacji i5400 polityki.
- 1200 fixture z ponownym wywołaniem,1200 refillów. Refill wystąpił
  we wszystkich sześciu miejscach:4198B1/4198E6/41991B/4199AE/4199BF/547B9A.
- 26382 wywołania z bound0 zachowały indeks RNG. Wszystkie replacement
  choices0..2 z pełnych negatywnych slotów są obecne.
- Porównano dokładne f80 przed ftol i pełne EDX:EAX, trzy słowa i flagę,
  wszystkie sloty relacji, argumenty/kolejność wywołań i ślad RNG,
  końcowy index/bias/CRT oraz niewykorzystane sloty śladów.
- Dla identycznych wejść we wszystkich trzech precyzjach część klubowa,
  ślad RNG i stan końcowy RNG są identyczne. W1723 logicznych fixture
  końcowe słowa różnią się między precyzjami; w2000 różni się f80.
- Dwa przebiegi dały identyczny korpus;2129 pojedynczych mutacji odrzucono.
  Każde pole śladu/wywołań/relacji i bajty wyjść liczbowych sprawdzono
  mutacją, dodatkowo siedem klas wyników w każdej domenie i precyzji.

Audyt niezależnego dekodera/bajtów PE wykorzystuje statyczne inwentarze I/J,
sprawdza stałe binary64, relokacje i nowy checkpoint. Inwentaryzacja całej
funkcji nie jest dowodem wykonania jej dalszych instrukcji.

Świeże regresje: J12800/0, I38400/0, H/G po12800/0,
F/active81/gate/batch po10240/0, veto20480/0, expiry routing2624/0.
`odin check src/sim/records -no-entry-point` przeszedł.

## Pięćdziesiąt domen

Topologie i układy relacji są złożone z prefiksem. Każda domena obejmuje
64 logiczne przypadki po3 precyzje. Profil i%16 wybiera null source,
null auxiliary, count==ID, count<ID, flagę1/FF, następnie aktywne warianty
flagiFE/28, aliasu auxiliary i powtórnego wywołania. Zmieniane są też
manager/BF, signed8 atrybuty, słowa16-bitowe i stan RNG. To50 ograniczonych
domen kompozycji, nie50 głównych kamieni milowych stage5.

| Punkt | Skład | Relacje |
| --- | --- | --- |
| K1 | `no_club` | `empty` |
| K2 | `no_club` | `positive_source_slot` |
| K3 | `no_club` | `negative_source_slot` |
| K4 | `no_club` | `full_other_targets` |
| K5 | `no_club` | `mixed_identity_slots` |
| K6 | `empty_roster` | `empty` |
| K7 | `empty_roster` | `positive_source_slot` |
| K8 | `empty_roster` | `negative_source_slot` |
| K9 | `empty_roster` | `full_other_targets` |
| K10 | `empty_roster` | `mixed_identity_slots` |
| K11 | `self_only_roster` | `empty` |
| K12 | `self_only_roster` | `positive_source_slot` |
| K13 | `self_only_roster` | `negative_source_slot` |
| K14 | `self_only_roster` | `full_other_targets` |
| K15 | `self_only_roster` | `mixed_identity_slots` |
| K16 | `one_player_each_position` | `empty` |
| K17 | `one_player_each_position` | `positive_source_slot` |
| K18 | `one_player_each_position` | `negative_source_slot` |
| K19 | `one_player_each_position` | `full_other_targets` |
| K20 | `one_player_each_position` | `mixed_identity_slots` |
| K21 | `eight_identity_cycle` | `empty` |
| K22 | `eight_identity_cycle` | `positive_source_slot` |
| K23 | `eight_identity_cycle` | `negative_source_slot` |
| K24 | `eight_identity_cycle` | `full_other_targets` |
| K25 | `eight_identity_cycle` | `mixed_identity_slots` |
| K26 | `repeated_single_player` | `empty` |
| K27 | `repeated_single_player` | `positive_source_slot` |
| K28 | `repeated_single_player` | `negative_source_slot` |
| K29 | `repeated_single_player` | `full_other_targets` |
| K30 | `repeated_single_player` | `mixed_identity_slots` |
| K31 | `alternating_two_players` | `empty` |
| K32 | `alternating_two_players` | `positive_source_slot` |
| K33 | `alternating_two_players` | `negative_source_slot` |
| K34 | `alternating_two_players` | `full_other_targets` |
| K35 | `alternating_two_players` | `mixed_identity_slots` |
| K36 | `mixed_null_self_other` | `empty` |
| K37 | `mixed_null_self_other` | `positive_source_slot` |
| K38 | `mixed_null_self_other` | `negative_source_slot` |
| K39 | `mixed_null_self_other` | `full_other_targets` |
| K40 | `mixed_null_self_other` | `mixed_identity_slots` |
| K41 | `mixed_with_refill` | `empty` |
| K42 | `mixed_with_refill` | `positive_source_slot` |
| K43 | `mixed_with_refill` | `negative_source_slot` |
| K44 | `mixed_with_refill` | `full_other_targets` |
| K45 | `mixed_with_refill` | `mixed_identity_slots` |
| K46 | `shared_relation_blocks_with_refill` | `empty` |
| K47 | `shared_relation_blocks_with_refill` | `positive_source_slot` |
| K48 | `shared_relation_blocks_with_refill` | `negative_source_slot` |
| K49 | `shared_relation_blocks_with_refill` | `full_other_targets` |
| K50 | `shared_relation_blocks_with_refill` | `mixed_identity_slots` |

## Odtworzenie i następne zadania

`python3 tools/penalty_oracle/run_parent_event_combined.py` z katalogu repo.
CrossOver/cm-analysis, MinGW i Odin są wymagane. Raport zawiera SHA256
oryginału, źródeł i korpusu. Korpus w build/ ma około45MB; repeat/mutated
są usuwane po sukcesie.

Połączony zakres kończy się przed datami/listą. Następne zadania to daty,
czas trwania zależny od mode, lista68D0D0 i419AD0; inne partycje polityki
oraz parent-club też pozostają otwarte. Pełny rodzic reakcji81, outer dispatcher,
expiry/history i live/full-match nadal wymagają odrębnego dowodu.
