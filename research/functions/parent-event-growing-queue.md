# T1–T50 i U1–U50: tworzenie partycji3013 i wzrost bufora

Port: `src/sim/records/parent_event_growing_queue.odin`.
[Wynik T](../experiments/parent-event-growing-queue-single-result.json),
[wynik U](../experiments/parent-event-growing-queue-multi-result.json).

## Zakres i granice

T wykonuje bezpośrednio rzeczywiste785D40 dla jednego z16 rekordów staff.
U wykonuje rzeczywiste786780/7863F0 i dalej785D40 dla wybranych odbiorców.
Klasyfikacja3013, inicjalizacja100-slotowej partycji, kopiowanie wiadomości,
dedup, aktualizacja metadanych i polityka5FD210 są oryginalnymi instrukcjami.

945667 jest jawnym adapterem realloc. Alokuje nowy guarded bufor, ustawia
nowe bajtyA5, kopiuje stare bajty i zwalnia poprzednią pamięć. Przy niepustym
buforze jego adres zmienia się przy każdej alokacji: nowy blok powstaje,
zanim stary zostanie zwolniony. Nie jest to dowód działania oryginalnego
alokatora CRT ani ścieżki odmowy alokacji; adapter zawsze odnosi sukces.

Zerowe rzeczywiste human+9A01 oraz DD6BEC=0 powodują, że oryginalne5FD210
pomija formatter784100. Nie zastępujemy tego gate fałszywym wynikiem.
Null-target diagnostyka ma adaptery jak w P/Q. Nie wykonano realnego
formatowania tekstów, nowych typów zdarzeń ani pomiaru live.

To samodzielny etap kolejkowy z gotowym3013. Nie połączono jeszcze wzrostu
partycji z419840/419AD0; dowód R/S dotyczy nadal istniejących kolejek.

## Nowa partycja i zachowanie wcześniejszych danych

Początkowa pojemność wynosi0/100/200/800/1600 slotów. Niektóre partycje
mają start/next=FFFFFFFF i unread0. Taki wybrany staff dostaje nowy blok100
slotów dopisany na końcu bufora, niezależnie od nieużywanych starych bloków.

Rozmiar każdego realloc to nowa liczba slotów ×223. Port zachowuje
allocation journal i kolejność wyboru odbiorców. Nowe sloty mają początkowo
bajtyA5, ID214..217=0 i marker218..221=1. Metadata start i next wskazują
początek nowego bloku, a unread zostaje początkowo0.

Przy counterFFFFFFFF i message ID0 nowo nadane ID też jest0. Poprzedni slot
świeżej partycji ma ID0, więc dedup może zablokować kopię, mimo że partycja
została już utworzona. Kolejny wybrany odbiorca może nadać wiadomości nowe ID.
To osobny efekt od odmowy alokacji: alokacja zakończyła się sukcesem.

Wcześniej istniejące partycje zachowują previous/destination i unread.
Przeniesienie bufora nie zmienia ich adresowania przez indeksy. Niepowiązane
stare bloki (orphan capacity) również muszą pozostać niezmienione.

## Wyniki

| Własność | T1–T50 | U1–U50 |
| --- | ---: | ---: |
| Przypadki / różnice | 12800 /0 | 12800 /0 |
| Wybrani odbiorcy | 12800 | 22649 |
| Zapisy wiadomości | 10113 | 19299 |
| Dedup | 2687 | 3350 |
| Utworzone partycje/alokacje | 10576 | 17487 |
| Przeniesienia niepustego bufora | 8016 | 16011 |
| Nowe partycje z kopią pominiętą przez dedup | 1280 | 608 |
| Fixture z wieloma alokacjami | 0 | 1884 |
| Maksimum alokacji w jednym fixture | 1 | 16 |
| Wykryte mutacje | 1673 | 1673 |

Łącznie100 domen,25600 porównań bez różnic,29412 zapisów i28063 nowych
partycji.24027 wzrostów dotyczyło już niepustego bufora.

Porównano dokładne223 bajty wynikowej wiadomości i destination każdego
menedżera, staff order, zwrot, counter, diagnostykę/policy calls, wszystkie16
partition triples, allocation count/rozmiary i FNV całego100-slotowego bloku.
Hash bloku nie jest sam w sobie porównaniem każdego bajtu. Natywny harness
dodatkowo sprawdza bajtowo wszystkie99 niewypełnionych slotów każdego nowego
bloku oraz cały stary bufor poza dozwolonymi destinations. Pierwszy slot
nowej partycji jest porównany dokładnie jako destination.

Przebiegi z/bez obserwatora polityki mają identyczny pełny ring, metadane,
message, counter i rozmiary alokacji. Guardy przed/za każdą alokacją, rekordy
staff/klubów/odbiorców oraz ABI/ESP/nieulotne rejestry/CW/TOP/SEH zachowane.
Każda seria ma identyczne powtórzenie korpusu. Mutacje obejmują wszystkie
czterobajtowe odcinki wyjścia, każdy bajt after message i wybrane klasy
wyników we wszystkich50 domenach; łącznie3346 odrzuconych mutacji.

Świeże19 regresji: R/S po9600/0,P/Q po12800/0,O9600/0,N12800/0,
M9600/0,L12800/0,K9600/0,J12800/0,I38400/0,H/G po12800/0,
F/active81/gate/batch po10240/0,veto20480/0,expiry routing2624/0.
Records check przeszedł.

## T1–T50:50 domen bezpośredniego tworzenia

Pięć starych pojemności ×dziesięć profili brakujących partycji, każda po256
fixture. Wybrany staff=i%16; direct785D40 nie filtruje go po active byte.
Zmieniane są ID/counter, previous ID, unread/position i marker destination.

| Punkt | Stara pojemność | Profil braków |
| --- | --- | --- |
| T1 | 0 | `none_forced` |
| T2 | 0 | `all` |
| T3 | 0 | `even` |
| T4 | 0 | `odd` |
| T5 | 0 | `selected_only` |
| T6 | 0 | `all_except_selected` |
| T7 | 0 | `first_half` |
| T8 | 0 | `second_half` |
| T9 | 0 | `moving_four` |
| T10 | 0 | `cyclic_four` |
| T11 | 100 | `none_forced` |
| T12 | 100 | `all` |
| T13 | 100 | `even` |
| T14 | 100 | `odd` |
| T15 | 100 | `selected_only` |
| T16 | 100 | `all_except_selected` |
| T17 | 100 | `first_half` |
| T18 | 100 | `second_half` |
| T19 | 100 | `moving_four` |
| T20 | 100 | `cyclic_four` |
| T21 | 200 | `none_forced` |
| T22 | 200 | `all` |
| T23 | 200 | `even` |
| T24 | 200 | `odd` |
| T25 | 200 | `selected_only` |
| T26 | 200 | `all_except_selected` |
| T27 | 200 | `first_half` |
| T28 | 200 | `second_half` |
| T29 | 200 | `moving_four` |
| T30 | 200 | `cyclic_four` |
| T31 | 800 | `none_forced` |
| T32 | 800 | `all` |
| T33 | 800 | `even` |
| T34 | 800 | `odd` |
| T35 | 800 | `selected_only` |
| T36 | 800 | `all_except_selected` |
| T37 | 800 | `first_half` |
| T38 | 800 | `second_half` |
| T39 | 800 | `moving_four` |
| T40 | 800 | `cyclic_four` |
| T41 | 1600 | `none_forced` |
| T42 | 1600 | `all` |
| T43 | 1600 | `even` |
| T44 | 1600 | `odd` |
| T45 | 1600 | `selected_only` |
| T46 | 1600 | `all_except_selected` |
| T47 | 1600 | `first_half` |
| T48 | 1600 | `second_half` |
| T49 | 1600 | `moving_four` |
| T50 | 1600 | `cyclic_four` |

## U1–U50:50 domen dystrybucji i wielokrotnego wzrostu

Dwa tryby ×25 profili aktywności, każda po256 fixture. Stara pojemność
przechodzi przez wszystkie pięć wartości, a co trzeci indeks ma brakującą
partycję; indeksy poza starą pojemnością też są nieprzydzielone. Wybór
primary/secondary club i null target zachowuje reguły P/Q.

| Punkt | Dystrybucja | Profil odbiorców |
| --- | --- | --- |
| U1 | targeted | `none_active` |
| U2 | targeted | `all_active` |
| U3 | targeted | `only_staff_0` |
| U4 | targeted | `only_staff_1` |
| U5 | targeted | `only_staff_2` |
| U6 | targeted | `only_staff_3` |
| U7 | targeted | `only_staff_4` |
| U8 | targeted | `only_staff_5` |
| U9 | targeted | `only_staff_6` |
| U10 | targeted | `only_staff_7` |
| U11 | targeted | `only_staff_8` |
| U12 | targeted | `only_staff_9` |
| U13 | targeted | `only_staff_10` |
| U14 | targeted | `only_staff_11` |
| U15 | targeted | `only_staff_12` |
| U16 | targeted | `only_staff_13` |
| U17 | targeted | `only_staff_14` |
| U18 | targeted | `only_staff_15` |
| U19 | targeted | `flag_2` |
| U20 | targeted | `flag_255` |
| U21 | targeted | `even_staff` |
| U22 | targeted | `odd_staff` |
| U23 | targeted | `mixed_exact_flags` |
| U24 | targeted | `all_with_mixed_clubs` |
| U25 | targeted | `sweeping_flags` |
| U26 | broadcast | `none_active` |
| U27 | broadcast | `all_active` |
| U28 | broadcast | `only_staff_0` |
| U29 | broadcast | `only_staff_1` |
| U30 | broadcast | `only_staff_2` |
| U31 | broadcast | `only_staff_3` |
| U32 | broadcast | `only_staff_4` |
| U33 | broadcast | `only_staff_5` |
| U34 | broadcast | `only_staff_6` |
| U35 | broadcast | `only_staff_7` |
| U36 | broadcast | `only_staff_8` |
| U37 | broadcast | `only_staff_9` |
| U38 | broadcast | `only_staff_10` |
| U39 | broadcast | `only_staff_11` |
| U40 | broadcast | `only_staff_12` |
| U41 | broadcast | `only_staff_13` |
| U42 | broadcast | `only_staff_14` |
| U43 | broadcast | `only_staff_15` |
| U44 | broadcast | `flag_2` |
| U45 | broadcast | `flag_255` |
| U46 | broadcast | `even_staff` |
| U47 | broadcast | `odd_staff` |
| U48 | broadcast | `mixed_exact_flags` |
| U49 | broadcast | `all_with_mixed_clubs` |
| U50 | broadcast | `sweeping_flags` |

## Odtworzenie i dalsza praca

`python3 tools/penalty_oracle/run_parent_event_growing_queue.py`, z repo.
Wymagane CrossOver/cm-analysis, MinGW i Odin. Raporty mają hash oryginału,
źródeł i korpusów. Dwa korpusy po około58MB zostają w build/; repeat/mutated
są usuwane po sukcesie.

T+U to100 ograniczonych domen, nie100 głównych etapów stage5.
Następne: połączenie rosnących kolejek z rodzicem R/S i dwiema dystrybucjami
na wspólnej wiadomości, potem formatter784100 i jego zależności.
Oryginalny CRT realloc/failure, szersze polityki/aliasy, reakcja81,
expiry/history i live/full-match nadal wymagają osobnego dowodu.
