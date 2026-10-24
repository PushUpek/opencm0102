# R1–R50 i S1–S50: rodzic3013 z ciągłym stanem kolejek

Port: `src/sim/records/parent_event_delivered.odin`.
[Wynik R](../experiments/parent-event-delivered-base-result.json),
[wynik S](../experiments/parent-event-delivered-edges-result.json).

## Co zostało połączone

Jeden przebieg oryginału obejmuje419840 →419AD0 →786780/7863F0 →785D40,
z rzeczywistą klasyfikacją3013, kopiowaniem do ringa i polityką5FD210.
Nie ma capture zastępującego ciała tych funkcji. Obserwatory callsites
wywołują oryginały i zapisują ich wejścia/wyniki. Pełny stan końcowy z/bez
obserwatorów jest identyczny.

Rodzic nadal używa adaptera944CF1 do guarded WindowsHeap oraz przechwyconej
rejestracji atexit. Diagnostyka null-target jest adapterem czterech funkcji
formatujących. Istnieje16 partycji po100 slotów; nowe partycje i powiększenie
bufora są pułapkami. Faktyczne human+9A01=0 i DD6BEC=0 powodują, że real5FD210
zwraca0 i formatter784100 nie jest wykonany. To ograniczona rzeczywista
dostawa do prywatnego ringa, nie dowód formatowania czy działania live.

## Ciągłość pomiędzy wywołaniami

419AD0 może wywołać dwa dystrybutory targeted. Oba dostają ten sam223-bajtowy
rekord. Drugi czyta ID nadane przez pierwszy, wspólny counter, aktualne
next/unread oraz nowy previous record. Nic z tego nie jest resetowane.

Port przechowuje pełny ring1600 rekordów i odświeża previous/destination
przed każdym wywołaniem. Dedup zachowuje pozycję, choć wiadomość lub counter
mogą być już zmienione. Każda partycja może mieć do dwóch zapisów w jednym
zdarzeniu. Próba z null target wykonuje diagnostykę, zachowując wiadomość
z poprzedniego wywołania i nie zapisując kolejki.

Ważna granica: counterFFFFFFFF →nowy ID0. Zero nadal oznacza brak ID.
Jeśli następne wywołanie dostanie ten rekord, może nadać ID1 i dopisać go
ponownie do tej samej partycji. Zwykłe nakładanie odbiorców przy niezerowym
ID kończy się deduplikacją. W S jawnie rozdzielono te przypadki.

## Domena i dwie serie

R zachowuje50 topologii/układów relacji rodzica z O, wczesne guardy,
source ID0, club ID0, manager15/16, count32 (poza early guards), partycje8/32.
Każda domena ma64 logiczne fixture ×PC24/53/64.

S również ma50 domen:25 profili odbiorców ×niski/wysoki auxiliary+D.
Wszystkie źródła/aux/kluby są obecne, flagi początkowo28 i count32.
Auxiliary+D zaczyna od7250 albo32767, więc po przeliczeniu pozostaje
odpowiednio poniżej lub powyżej progu7500. Przy counterFFFFFFFF wybrane
przypadki mają dwa różne niezerowe target i nakładające się primary/secondary
kluby. To osiąga podwójny zapis zamiast wyłącznie dedup.

Auxiliary i nazwy są osobne, jak w O. source61==source nie jest tu
poprawną domeną: zapis słów niszczyłby dereferencjonowane name pointers.
Po drugim wejściu rodzica ustawiona flaga blokuje dalszą pracę, również
listę/datę i delivery. Nie jest to sekwencja różnych zdarzeń z kolejnych dni.

## Wyniki

| Własność | R1–R50 | S1–S50 |
| --- | ---: | ---: |
| Porównania / różnice | 9600 /0 | 9600 /0 |
| Aktualizacje rodzica | 6000 | 9600 |
| RNG | 280845 | 450660 |
| Wybrane rekordy odbiorców | 8130 | 22083 |
| Rzeczywiste zapisy ringa | 5865 | 15699 |
| Dedup | 2265 | 6384 |
| Fixture z dwoma wywołaniami | 1794 | 2475 |
| Fixture z nakładającymi się odbiorcami | 138 | 585 |
| Zapisy wykonane w drugim wywołaniu | 540 | 1335 |
| Partycje zapisane dwukrotnie | 0 | 507 |
| Fixture z zawinięciem countera | 366 | 1014 |
| Zawinięcia next | 114 | 198 |
| Wykryte mutacje | 1601 | 1601 |

Łącznie100 domen,19200 porównań/0 różnic,21564 rzeczywiste zapisy i8649 dedup.
Refill wystąpił we wszystkich8 miejscach RNG w obu seriach.

Porównano wszystkie wcześniejsze wyniki rodzica: exact f80/ftol, słowa/flaga,
relacje/ślad RNG, daty/listę/alokacje i przygotowaną wiadomość. Dodatkowo
pełną223-bajtową wiadomość po dystrybucji, odbiorców/wyniki/diagnostykę obu
wywołań, liczbę zapisów, wspólny counter i16 partition triples.

Dla każdej partycji porównane są dwa początkowe destinations (także przy
zawinięciu99→0). Native guard porównuje cały ring i dopuszcza zmiany tylko
w tych32 rekordach. Pozostałe sloty, rekordy odbiorców, kluby i wejścia
rodzica nie zmieniają się poza jawnymi efektami. Zachowane ABI/ESP,
nieulotne rejestry, CW/TOP/SEH i guardy starych/nowych alokacji.

Każda seria ma identyczne powtórzenie korpusu.1601 mutacji na serię obejmuje
każdy bajt final message, pola śladu odbiorców/stanu, próbki pól każdego z32
slotów i siedem klas wyniku w każdej domenie/precyzji. Nie jest to mutacja
każdego bajtu dużego korpusu. Wszystkie wyniki są porównywane bez próbkowania.

Świeże17 regresji: P12800/0,Q12800/0,O9600/0,N12800/0,M9600/0,L12800/0,
K9600/0,J12800/0,I38400/0,H/G po12800/0,F/active81/gate/batch po10240/0,
veto20480/0,expiry routing2624/0. Records check przeszedł.

## R1–R50:50 domen rodzica i dostawy

| Punkt | Topologia rodzica | Relacje | Profil odbiorców |
| --- | --- | --- | --- |
| R1 | `no_club` | `empty` | `none_active` |
| R2 | `no_club` | `positive_source_slot` | `all_active` |
| R3 | `no_club` | `negative_source_slot` | `only_staff_0` |
| R4 | `no_club` | `full_other_targets` | `only_staff_1` |
| R5 | `no_club` | `mixed_identity_slots` | `only_staff_2` |
| R6 | `empty_roster` | `empty` | `only_staff_3` |
| R7 | `empty_roster` | `positive_source_slot` | `only_staff_4` |
| R8 | `empty_roster` | `negative_source_slot` | `only_staff_5` |
| R9 | `empty_roster` | `full_other_targets` | `only_staff_6` |
| R10 | `empty_roster` | `mixed_identity_slots` | `only_staff_7` |
| R11 | `self_only_roster` | `empty` | `only_staff_8` |
| R12 | `self_only_roster` | `positive_source_slot` | `only_staff_9` |
| R13 | `self_only_roster` | `negative_source_slot` | `only_staff_10` |
| R14 | `self_only_roster` | `full_other_targets` | `only_staff_11` |
| R15 | `self_only_roster` | `mixed_identity_slots` | `only_staff_12` |
| R16 | `one_player_each_position` | `empty` | `only_staff_13` |
| R17 | `one_player_each_position` | `positive_source_slot` | `only_staff_14` |
| R18 | `one_player_each_position` | `negative_source_slot` | `only_staff_15` |
| R19 | `one_player_each_position` | `full_other_targets` | `flag_2` |
| R20 | `one_player_each_position` | `mixed_identity_slots` | `flag_255` |
| R21 | `eight_identity_cycle` | `empty` | `even_staff` |
| R22 | `eight_identity_cycle` | `positive_source_slot` | `odd_staff` |
| R23 | `eight_identity_cycle` | `negative_source_slot` | `mixed_exact_flags` |
| R24 | `eight_identity_cycle` | `full_other_targets` | `all_with_mixed_clubs` |
| R25 | `eight_identity_cycle` | `mixed_identity_slots` | `sweeping_flags` |
| R26 | `repeated_single_player` | `empty` | `none_active` |
| R27 | `repeated_single_player` | `positive_source_slot` | `all_active` |
| R28 | `repeated_single_player` | `negative_source_slot` | `only_staff_0` |
| R29 | `repeated_single_player` | `full_other_targets` | `only_staff_1` |
| R30 | `repeated_single_player` | `mixed_identity_slots` | `only_staff_2` |
| R31 | `alternating_two_players` | `empty` | `only_staff_3` |
| R32 | `alternating_two_players` | `positive_source_slot` | `only_staff_4` |
| R33 | `alternating_two_players` | `negative_source_slot` | `only_staff_5` |
| R34 | `alternating_two_players` | `full_other_targets` | `only_staff_6` |
| R35 | `alternating_two_players` | `mixed_identity_slots` | `only_staff_7` |
| R36 | `mixed_null_self_other` | `empty` | `only_staff_8` |
| R37 | `mixed_null_self_other` | `positive_source_slot` | `only_staff_9` |
| R38 | `mixed_null_self_other` | `negative_source_slot` | `only_staff_10` |
| R39 | `mixed_null_self_other` | `full_other_targets` | `only_staff_11` |
| R40 | `mixed_null_self_other` | `mixed_identity_slots` | `only_staff_12` |
| R41 | `mixed_with_refill` | `empty` | `only_staff_13` |
| R42 | `mixed_with_refill` | `positive_source_slot` | `only_staff_14` |
| R43 | `mixed_with_refill` | `negative_source_slot` | `only_staff_15` |
| R44 | `mixed_with_refill` | `full_other_targets` | `flag_2` |
| R45 | `mixed_with_refill` | `mixed_identity_slots` | `flag_255` |
| R46 | `shared_relation_blocks_with_refill` | `empty` | `even_staff` |
| R47 | `shared_relation_blocks_with_refill` | `positive_source_slot` | `odd_staff` |
| R48 | `shared_relation_blocks_with_refill` | `negative_source_slot` | `mixed_exact_flags` |
| R49 | `shared_relation_blocks_with_refill` | `full_other_targets` | `all_with_mixed_clubs` |
| R50 | `shared_relation_blocks_with_refill` | `mixed_identity_slots` | `sweeping_flags` |

## S1–S50:50 domen granic ciągłej kolejki

| Punkt | Auxiliary+D | Profil odbiorców | Relacje |
| --- | --- | --- | --- |
| S1 | low | `none_active` | `empty` |
| S2 | low | `all_active` | `positive_source_slot` |
| S3 | low | `only_staff_0` | `negative_source_slot` |
| S4 | low | `only_staff_1` | `full_other_targets` |
| S5 | low | `only_staff_2` | `mixed_identity_slots` |
| S6 | low | `only_staff_3` | `empty` |
| S7 | low | `only_staff_4` | `positive_source_slot` |
| S8 | low | `only_staff_5` | `negative_source_slot` |
| S9 | low | `only_staff_6` | `full_other_targets` |
| S10 | low | `only_staff_7` | `mixed_identity_slots` |
| S11 | low | `only_staff_8` | `empty` |
| S12 | low | `only_staff_9` | `positive_source_slot` |
| S13 | low | `only_staff_10` | `negative_source_slot` |
| S14 | low | `only_staff_11` | `full_other_targets` |
| S15 | low | `only_staff_12` | `mixed_identity_slots` |
| S16 | low | `only_staff_13` | `empty` |
| S17 | low | `only_staff_14` | `positive_source_slot` |
| S18 | low | `only_staff_15` | `negative_source_slot` |
| S19 | low | `flag_2` | `full_other_targets` |
| S20 | low | `flag_255` | `mixed_identity_slots` |
| S21 | low | `even_staff` | `empty` |
| S22 | low | `odd_staff` | `positive_source_slot` |
| S23 | low | `mixed_exact_flags` | `negative_source_slot` |
| S24 | low | `all_with_mixed_clubs` | `full_other_targets` |
| S25 | low | `sweeping_flags` | `mixed_identity_slots` |
| S26 | high | `none_active` | `empty` |
| S27 | high | `all_active` | `positive_source_slot` |
| S28 | high | `only_staff_0` | `negative_source_slot` |
| S29 | high | `only_staff_1` | `full_other_targets` |
| S30 | high | `only_staff_2` | `mixed_identity_slots` |
| S31 | high | `only_staff_3` | `empty` |
| S32 | high | `only_staff_4` | `positive_source_slot` |
| S33 | high | `only_staff_5` | `negative_source_slot` |
| S34 | high | `only_staff_6` | `full_other_targets` |
| S35 | high | `only_staff_7` | `mixed_identity_slots` |
| S36 | high | `only_staff_8` | `empty` |
| S37 | high | `only_staff_9` | `positive_source_slot` |
| S38 | high | `only_staff_10` | `negative_source_slot` |
| S39 | high | `only_staff_11` | `full_other_targets` |
| S40 | high | `only_staff_12` | `mixed_identity_slots` |
| S41 | high | `only_staff_13` | `empty` |
| S42 | high | `only_staff_14` | `positive_source_slot` |
| S43 | high | `only_staff_15` | `negative_source_slot` |
| S44 | high | `flag_2` | `full_other_targets` |
| S45 | high | `flag_255` | `mixed_identity_slots` |
| S46 | high | `even_staff` | `empty` |
| S47 | high | `odd_staff` | `positive_source_slot` |
| S48 | high | `mixed_exact_flags` | `negative_source_slot` |
| S49 | high | `all_with_mixed_clubs` | `full_other_targets` |
| S50 | high | `sweeping_flags` | `mixed_identity_slots` |

## Odtworzenie i dalsze kroki

`python3 tools/penalty_oracle/run_parent_event_delivered.py` z repozytorium.
CrossOver/cm-analysis, MinGW i Odin są wymagane. Raporty mają hash oryginału,
źródeł i korpusów. Dwa korpusy po około124MB pozostają w build/; pliki
repeat/mutated są usuwane po sukcesie.

R+S to100 ograniczonych domen, nie100 głównych kamieni milowych stage5.
Domknięto połączenie rodzica z istniejącym ringiem w tej domenie.
Dalej otwarte: formatter784100 i jego zależności, nowe partycje/alokacje,
pełna diagnostyka/CRT allocator, szersza polityka/aliasy, spięcie z reakcją81
oraz wielodniowy expiry/history/live/full-match.
