# V1–V50 i W1–W50: rodzic z tworzeniem i przenoszeniem kolejek

Port: `src/sim/records/parent_event_grown.odin`.
[Wynik V](../experiments/parent-event-grown-base-result.json),
[wynik W](../experiments/parent-event-grown-edges-result.json).

## Zakres kompozycji

Jeden natywny przebieg obejmuje419840 →419AD0 →786780/7863F0 →785D40,
włącznie z tworzeniem partycji100-slotowych i powiększaniem bufora.
Obserwatory wywołują oryginały; nie zastępują treści tych funkcji.
Porównywane są też wcześniejsze efekty rodzica: exact f80/ftol, słowa/flaga,
relacje i ślad RNG, daty/lista/parent allocations oraz przygotowany payload3013.

945667 jest udanym adapterem realloc. Alokuje nowy guarded blok, ustawia
nowe bajtyA5, kopiuje stare i zwalnia poprzedni. Każdy wzrost niepustego
bufora przenosi jego adres. Oryginalny CRT allocator i odmowa realloc nie
są dowiedzione. Parent944CF1, atexit i diagnostyka mają granice adapterów
jak wcześniej. Real5FD210 przy human+9A01=0/DD6BEC=0 pomija formatter784100.

## Dwa wywołania na wspólnym stanie

Druga dystrybucja otrzymuje ten sam zmieniony rekord223-bajtowy, wspólny
counter, aktualną liczbę slotów oraz zmienione start/next/unread wszystkich
menedżerów. Partycja utworzona przez pierwszą pozostaje dostępna; drugi
przebieg nie może przydzielić jej ponownie. Inni odbiorcy mogą dostać nowe
partycje dopiero w drugim wywołaniu.

Natywne call traces określają kolejność wybierania odbiorców. Dla początkowo
brakujących partycji sprawdzana jest dokładna kolejność tworzenia: najpierw
wybrani w pierwszym wywołaniu, potem nowi wybrani dopiero w drugim.
Start każdej nowej partycji ma wynosić old_total +100 ×jej ordinal.
Journal każdego realloc zawiera rosnący rozmiar nowej pojemności ×223.

Globalne ID0 po zawinięciuFFFFFFFF zachowuje wcześniejszą semantykę:
partycja może powstać, ale dedup świeżego previous ID0 blokuje kopię.
Kolejne wywołanie może nadać ID1 i zapisać wiadomość. Istniejące partycje
zachowują swój previous record i mogą wykonać do dwóch zapisów.

## Domena

V zachowuje50 konfiguracji rodzica z R, z guardami i osobnym auxiliary.
W zachowuje50 aktywnych konfiguracji z S:25 profili odbiorców ×low/high
auxiliary+D. Każda domena ma64 logiczne fixture ×PC24/53/64.

Początkowa pojemność0/100/200/800/1600 zależy od fixture. Co trzeci indeks
ma wymuszoną brakującą partycję, a indeksy poza pojemnością są brakujące
z definicji. Nieużyte stare bloki nie są odzyskiwane ani nadpisywane.
Canonical source ID0/club ID0/manager15 lub16/count32 i partycje8/32 pozostają
ograniczeniem. Nazwy i auxiliary są osobne. Każdy fixture to jedno zdarzenie
rodzica z możliwym idempotentnym powtórzeniem, nie seria zdarzeń z kolejnych dni.

## Wyniki

| Własność | V1–V50 | W1–W50 |
| --- | ---: | ---: |
| Przypadki / różnice | 9600 /0 | 9600 /0 |
| Zapisy wiadomości | 7266 | 19116 |
| Dedup | 864 | 2967 |
| Nowe partycje | 6045 | 15774 |
| Alokacje w pierwszej dystrybucji | 5715 | 15246 |
| Alokacje dopiero w drugiej | 330 | 528 |
| Nowe partycje użyte ponownie przez drugą | 348 | 1542 |
| Wzrosty niepustego bufora | 5562 | 14424 |

Łącznie100 domen,19200 porównań bez różnic,26382 zapisy i21819 nowych
partycji. Druga dystrybucja tworzy858 partycji i1890 razy korzysta z partycji
utworzonej przez pierwszą (licząc per menedżer/fixture).

Porównano dokładne dwa dopuszczone destinations dla każdego z16 menedżerów,
223 bajty wiadomości, odbiorców, zwroty, writes/diagnostics obu wywołań,
counter, total capacity, wszystkie partition triples i allocation journal.
Każdy100-slotowy blok jest dodatkowo porównany przez FNV. Hash nie jest
samodzielnym porównaniem wszystkich bajtów: native guard sprawdza cały
stary bufor poza dwoma destinations i wszystkie świeże sloty2..99 bajtowo.
Pierwsze dwa sloty nowych partycji są porównane dokładnie jako destinations.

Przebiegi bez/z obserwatorami mają identyczny pełny ring, metadane, counter,
rozmiary alokacji, message i wcześniejsze efekty rodzica. Guardy input/old/new
allocation, ABI/ESP/nieulotne rejestry/CW/TOP/SEH zachowane.
Refill występuje we wszystkich8 miejscach RNG. Stan końcowy kolejek jest
identyczny pomiędzy PC24/53/64 przy identycznych wejściach, przy zachowaniu
precyzyjnego porównania liczb wcześniejszego prefiksu.

Obie serie mają identyczne powtórzenie korpusu.1635 mutacji na serię
(łącznie3270) zostało odrzuconych: każdy bajt final message, próbki32 slotów,
pola receiver/queue state i growth journal/hashes, a dodatkowo siedem klas
wyniku w każdej domenie/precyzji. Nie jest to mutacja każdego bajtu korpusu.

Świeże21 regresji: T/U po12800/0,R/S po9600/0,P/Q po12800/0,
O9600/0,N12800/0,M9600/0,L12800/0,K9600/0,J12800/0,I38400/0,
H/G po12800/0,F/active81/gate/batch po10240/0,veto20480/0,
expiry routing2624/0. Records check przeszedł.

## V1–V50:50 domen bazowych

| Punkt | Topologia rodzica | Relacje | Profil odbiorców |
| --- | --- | --- | --- |
| V1 | `no_club` | `empty` | `none_active` |
| V2 | `no_club` | `positive_source_slot` | `all_active` |
| V3 | `no_club` | `negative_source_slot` | `only_staff_0` |
| V4 | `no_club` | `full_other_targets` | `only_staff_1` |
| V5 | `no_club` | `mixed_identity_slots` | `only_staff_2` |
| V6 | `empty_roster` | `empty` | `only_staff_3` |
| V7 | `empty_roster` | `positive_source_slot` | `only_staff_4` |
| V8 | `empty_roster` | `negative_source_slot` | `only_staff_5` |
| V9 | `empty_roster` | `full_other_targets` | `only_staff_6` |
| V10 | `empty_roster` | `mixed_identity_slots` | `only_staff_7` |
| V11 | `self_only_roster` | `empty` | `only_staff_8` |
| V12 | `self_only_roster` | `positive_source_slot` | `only_staff_9` |
| V13 | `self_only_roster` | `negative_source_slot` | `only_staff_10` |
| V14 | `self_only_roster` | `full_other_targets` | `only_staff_11` |
| V15 | `self_only_roster` | `mixed_identity_slots` | `only_staff_12` |
| V16 | `one_player_each_position` | `empty` | `only_staff_13` |
| V17 | `one_player_each_position` | `positive_source_slot` | `only_staff_14` |
| V18 | `one_player_each_position` | `negative_source_slot` | `only_staff_15` |
| V19 | `one_player_each_position` | `full_other_targets` | `flag_2` |
| V20 | `one_player_each_position` | `mixed_identity_slots` | `flag_255` |
| V21 | `eight_identity_cycle` | `empty` | `even_staff` |
| V22 | `eight_identity_cycle` | `positive_source_slot` | `odd_staff` |
| V23 | `eight_identity_cycle` | `negative_source_slot` | `mixed_exact_flags` |
| V24 | `eight_identity_cycle` | `full_other_targets` | `all_with_mixed_clubs` |
| V25 | `eight_identity_cycle` | `mixed_identity_slots` | `sweeping_flags` |
| V26 | `repeated_single_player` | `empty` | `none_active` |
| V27 | `repeated_single_player` | `positive_source_slot` | `all_active` |
| V28 | `repeated_single_player` | `negative_source_slot` | `only_staff_0` |
| V29 | `repeated_single_player` | `full_other_targets` | `only_staff_1` |
| V30 | `repeated_single_player` | `mixed_identity_slots` | `only_staff_2` |
| V31 | `alternating_two_players` | `empty` | `only_staff_3` |
| V32 | `alternating_two_players` | `positive_source_slot` | `only_staff_4` |
| V33 | `alternating_two_players` | `negative_source_slot` | `only_staff_5` |
| V34 | `alternating_two_players` | `full_other_targets` | `only_staff_6` |
| V35 | `alternating_two_players` | `mixed_identity_slots` | `only_staff_7` |
| V36 | `mixed_null_self_other` | `empty` | `only_staff_8` |
| V37 | `mixed_null_self_other` | `positive_source_slot` | `only_staff_9` |
| V38 | `mixed_null_self_other` | `negative_source_slot` | `only_staff_10` |
| V39 | `mixed_null_self_other` | `full_other_targets` | `only_staff_11` |
| V40 | `mixed_null_self_other` | `mixed_identity_slots` | `only_staff_12` |
| V41 | `mixed_with_refill` | `empty` | `only_staff_13` |
| V42 | `mixed_with_refill` | `positive_source_slot` | `only_staff_14` |
| V43 | `mixed_with_refill` | `negative_source_slot` | `only_staff_15` |
| V44 | `mixed_with_refill` | `full_other_targets` | `flag_2` |
| V45 | `mixed_with_refill` | `mixed_identity_slots` | `flag_255` |
| V46 | `shared_relation_blocks_with_refill` | `empty` | `even_staff` |
| V47 | `shared_relation_blocks_with_refill` | `positive_source_slot` | `odd_staff` |
| V48 | `shared_relation_blocks_with_refill` | `negative_source_slot` | `mixed_exact_flags` |
| V49 | `shared_relation_blocks_with_refill` | `full_other_targets` | `all_with_mixed_clubs` |
| V50 | `shared_relation_blocks_with_refill` | `mixed_identity_slots` | `sweeping_flags` |

## W1–W50:50 domen granicznych

| Punkt | Auxiliary+D | Profil odbiorców | Relacje |
| --- | --- | --- | --- |
| W1 | low | `none_active` | `empty` |
| W2 | low | `all_active` | `positive_source_slot` |
| W3 | low | `only_staff_0` | `negative_source_slot` |
| W4 | low | `only_staff_1` | `full_other_targets` |
| W5 | low | `only_staff_2` | `mixed_identity_slots` |
| W6 | low | `only_staff_3` | `empty` |
| W7 | low | `only_staff_4` | `positive_source_slot` |
| W8 | low | `only_staff_5` | `negative_source_slot` |
| W9 | low | `only_staff_6` | `full_other_targets` |
| W10 | low | `only_staff_7` | `mixed_identity_slots` |
| W11 | low | `only_staff_8` | `empty` |
| W12 | low | `only_staff_9` | `positive_source_slot` |
| W13 | low | `only_staff_10` | `negative_source_slot` |
| W14 | low | `only_staff_11` | `full_other_targets` |
| W15 | low | `only_staff_12` | `mixed_identity_slots` |
| W16 | low | `only_staff_13` | `empty` |
| W17 | low | `only_staff_14` | `positive_source_slot` |
| W18 | low | `only_staff_15` | `negative_source_slot` |
| W19 | low | `flag_2` | `full_other_targets` |
| W20 | low | `flag_255` | `mixed_identity_slots` |
| W21 | low | `even_staff` | `empty` |
| W22 | low | `odd_staff` | `positive_source_slot` |
| W23 | low | `mixed_exact_flags` | `negative_source_slot` |
| W24 | low | `all_with_mixed_clubs` | `full_other_targets` |
| W25 | low | `sweeping_flags` | `mixed_identity_slots` |
| W26 | high | `none_active` | `empty` |
| W27 | high | `all_active` | `positive_source_slot` |
| W28 | high | `only_staff_0` | `negative_source_slot` |
| W29 | high | `only_staff_1` | `full_other_targets` |
| W30 | high | `only_staff_2` | `mixed_identity_slots` |
| W31 | high | `only_staff_3` | `empty` |
| W32 | high | `only_staff_4` | `positive_source_slot` |
| W33 | high | `only_staff_5` | `negative_source_slot` |
| W34 | high | `only_staff_6` | `full_other_targets` |
| W35 | high | `only_staff_7` | `mixed_identity_slots` |
| W36 | high | `only_staff_8` | `empty` |
| W37 | high | `only_staff_9` | `positive_source_slot` |
| W38 | high | `only_staff_10` | `negative_source_slot` |
| W39 | high | `only_staff_11` | `full_other_targets` |
| W40 | high | `only_staff_12` | `mixed_identity_slots` |
| W41 | high | `only_staff_13` | `empty` |
| W42 | high | `only_staff_14` | `positive_source_slot` |
| W43 | high | `only_staff_15` | `negative_source_slot` |
| W44 | high | `flag_2` | `full_other_targets` |
| W45 | high | `flag_255` | `mixed_identity_slots` |
| W46 | high | `even_staff` | `empty` |
| W47 | high | `odd_staff` | `positive_source_slot` |
| W48 | high | `mixed_exact_flags` | `negative_source_slot` |
| W49 | high | `all_with_mixed_clubs` | `full_other_targets` |
| W50 | high | `sweeping_flags` | `mixed_identity_slots` |

## Odtworzenie i pozostałe granice

`python3 tools/penalty_oracle/run_parent_event_grown.py` z repozytorium.
Potrzebne CrossOver/cm-analysis, MinGW i Odin. Raporty przypinają hash
oryginału, źródeł i korpusów. Dwa korpusy po około125MB pozostają w build/;
repeat/mutated są usuwane po sukcesie.

V+W to100 ograniczonych domen. Połączono rodzica z dynamicznymi partycjami
w tej domenie. Otwarte pozostają formatter784100, oryginalny CRT realloc/
failure, pełna diagnostyka, szersza polityka i aliasy oraz kompozycja z
reakcją81/expiry/history/live/full-match. Punkt10/stage5 nie jest zamknięty.
