# P1–P50 i Q1–Q50: dystrybucja3013 do16 kolejek

Port: `src/sim/records/parent_event_distribution.odin`.
[Wynik P](../experiments/parent-event-distribution-route-result.json),
[wynik Q](../experiments/parent-event-distribution-queue-result.json),
[audyt instrukcji](parent-event-distribution-static.json).

## Zakres obu serii

Oryginalne786780 i7863F0 wykonują cały przebieg wyboru odbiorców,
ze wszystkimi16 rekordami pod końcem globalnej tabeli staff. Count32 daje
ID16..31; stride110 i kolejność są sprawdzone. Input zawsze ma prawidłowy
223-bajtowy rekord type3013. Target to null lub jeden z dwóch rekordów.

P przechwytuje callsites786831/786500 do785D40: zapisuje odbiorców i oddaje
kontrolowany sukces albo porażkę przy wskazanym ordinal1..16. Jest to dowód
wyboru/short-circuit, bez natywnych efektów785D40 ani kolejek.

Q używa w tych samych miejscach obserwatora wywołującego rzeczywiste785D40.
Klasyfikacja784EB0/785670, kopiowanie786010 i polityka5FD210 są rzeczywiste.
Dla3013 oryginał porównuje0xBC5 przy7852F6 i idzie do zwrotu classification0.
Istnieje16 partycji po100 slotów, bez alokowania nowych partycji/buforów.

To samodzielny dystrybutor z gotowym3013. Nie połączono go jeszcze z
419840/419AD0 ani reakcją81; wcześniejsza seria O nadal kończy się capture
przed dystrybutorem. Nie należy sumować tych osobnych dowodów w live proof.

## Wybór odbiorców i zwroty

Broadcast786780 ustawia message[222]=4 i wybiera wyłącznie active+5F==1.
Targeted7863F0 ustawia message[222]=2 i wymaga active==1 oraz zgodności
wskaźnika club+53 z target, w primary club+39 albo secondary club+24.
Dopasowanie obu pól wybiera osobę tylko raz. Flagi2 i255 nie oznaczają active.
Null club i niepusty club z null club+53 są osobnymi konfiguracjami.

Porządek to sloty0..15. Pierwszy wynik0 z785D40 kończy dystrybucję.
Broadcast zwraca1 po pełnym przejściu (także bez odbiorców),0 po porażce.
Targeted zwraca0 również po pełnym przejściu; nie oznacza to braku zapisów.

Targeted z null target uruchamia diagnostykę przed ustawieniem routing byte.
944CFF/90D130/944C9F/5E8290 są tutaj adapterami liczącymi wywołania i
zwracającymi0. Sprawdzono4 wywołania, zwrot0 i nienaruszoną wiadomość;
nie sprawdzono rzeczywistego formatowania tekstów diagnostycznych.

## Rzeczywiste zapisy w Q

Każdy wybrany rekord wskazuje własną partycję100 slotów we wspólnym buforze.
Wiadomość jest współdzielona między odbiorcami.785D40 ustawia classification0,
czyści marker218..221 i przy ID==0 zwiększa wspólny counter i wpisuje ID.
Jeżeli counterFFFFFFFF zawinie do0, kolejny odbiorca może ponownie zwiększyć
counter: ID0 nadal jest traktowane jako nieprzydzielone. Port zachowuje to.

Porównanie ID z poprzednim slotem usuwa duplikat przed kopiowaniem.
Przy zapisie marker destination0 zmniejsza unread, potem unread rośnie o1;
next zawija w granicach konkretnej partycji. Cursor innych partycji pozostaje
bez zmian. Message[222] jest kopiowane do slotu, więc routing4/2 jest zachowane.

Po kopii wykonywane jest rzeczywiste5FD210. Wszystkie human+9A01 są0,
DD6BEC=0, więc formatowanie nie zostaje uruchomione. Obserwator tej polityki
wywołuje oryginał i potwierdza zwrot0.784100 jest pułapką na wyjście poza
zweryfikowaną domenę, nie zamiennikiem działającego formattera.

## Wyniki

- P:50 domen ×256 =12800 przypadków,0 różnic;17446 odbiorców,
  1339 kontrolowanych zatrzymań; każdy stop ordinal1..16 jest obecny.
- Q:50 domen ×256 =12800 przypadków,0 różnic;22649 odbiorców,
  **10578 rzeczywistych zapisów i12071 deduplikacji**.
- Q:113 zawinięć pozycji i875 fixture z zawinięciem countera. Każdy slot
  odbiorcy0..15 i każda początkowa pozycja0..99 są pokryte.
- Dokładnie223 bajty wiadomości, lista odbiorców, zwrot funkcji, globalny
  counter, wszystkie16 partition triples i16 destination records porównane.
- Guard pełnego bufora1600 slotów potwierdza brak zapisów poza dozwolonymi
  destinations. Rekordy staff/klubów/odbiorców pozostają niezmienione.
- Przebiegi bez/z obserwatorem polityki zachowują pełny ring/message/partitions/
  counter. ABI/ESP/nieulotne rejestry/CW/TOP/SEH zachowane.
- Dwa identyczne korpusy dla każdej serii. P1640+Q1640=3280 mutacji wykrytych.
  Mutacje obejmują wszystkie czterobajtowe odcinki wyjścia, każdy bajt after
  message oraz osiem klas wyniku w każdej domenie.

Świeże15 regresji: O9600/0,N12800/0,M9600/0,L12800/0,K9600/0,
J12800/0,I38400/0,H/G po12800/0,F/active81/gate/batch po10240/0,
veto20480/0,expiry routing2624/0. Records check przeszedł.

## P1–P50:50 domen wyboru

Dwa tryby ×25 konfiguracji aktywności, po256 fixture. Zmieniane są target,
primary/secondary club, kontrolowany ordinal, message ID i marker slotu.

| Punkt | Tryb | Profil |
| --- | --- | --- |
| P1 | targeted | `none_active` |
| P2 | targeted | `all_active` |
| P3 | targeted | `only_staff_0` |
| P4 | targeted | `only_staff_1` |
| P5 | targeted | `only_staff_2` |
| P6 | targeted | `only_staff_3` |
| P7 | targeted | `only_staff_4` |
| P8 | targeted | `only_staff_5` |
| P9 | targeted | `only_staff_6` |
| P10 | targeted | `only_staff_7` |
| P11 | targeted | `only_staff_8` |
| P12 | targeted | `only_staff_9` |
| P13 | targeted | `only_staff_10` |
| P14 | targeted | `only_staff_11` |
| P15 | targeted | `only_staff_12` |
| P16 | targeted | `only_staff_13` |
| P17 | targeted | `only_staff_14` |
| P18 | targeted | `only_staff_15` |
| P19 | targeted | `flag_2` |
| P20 | targeted | `flag_255` |
| P21 | targeted | `even_staff` |
| P22 | targeted | `odd_staff` |
| P23 | targeted | `mixed_exact_flags` |
| P24 | targeted | `all_with_mixed_clubs` |
| P25 | targeted | `sweeping_flags` |
| P26 | broadcast | `none_active` |
| P27 | broadcast | `all_active` |
| P28 | broadcast | `only_staff_0` |
| P29 | broadcast | `only_staff_1` |
| P30 | broadcast | `only_staff_2` |
| P31 | broadcast | `only_staff_3` |
| P32 | broadcast | `only_staff_4` |
| P33 | broadcast | `only_staff_5` |
| P34 | broadcast | `only_staff_6` |
| P35 | broadcast | `only_staff_7` |
| P36 | broadcast | `only_staff_8` |
| P37 | broadcast | `only_staff_9` |
| P38 | broadcast | `only_staff_10` |
| P39 | broadcast | `only_staff_11` |
| P40 | broadcast | `only_staff_12` |
| P41 | broadcast | `only_staff_13` |
| P42 | broadcast | `only_staff_14` |
| P43 | broadcast | `only_staff_15` |
| P44 | broadcast | `flag_2` |
| P45 | broadcast | `flag_255` |
| P46 | broadcast | `even_staff` |
| P47 | broadcast | `odd_staff` |
| P48 | broadcast | `mixed_exact_flags` |
| P49 | broadcast | `all_with_mixed_clubs` |
| P50 | broadcast | `sweeping_flags` |

## Q1–Q50:50 domen rzeczywistych kolejek

Te same profile, z rzeczywistym785D40 zamiast kontrolowanych wyników.
Initial next=(i*13+j*7)%100, unread=k*3+j, previous ID ma trzy wzorce,
destination marker0/1; counter i wspólny message ID obejmują wrap/zero/duplikaty.

| Punkt | Tryb | Profil |
| --- | --- | --- |
| Q1 | targeted | `none_active` |
| Q2 | targeted | `all_active` |
| Q3 | targeted | `only_staff_0` |
| Q4 | targeted | `only_staff_1` |
| Q5 | targeted | `only_staff_2` |
| Q6 | targeted | `only_staff_3` |
| Q7 | targeted | `only_staff_4` |
| Q8 | targeted | `only_staff_5` |
| Q9 | targeted | `only_staff_6` |
| Q10 | targeted | `only_staff_7` |
| Q11 | targeted | `only_staff_8` |
| Q12 | targeted | `only_staff_9` |
| Q13 | targeted | `only_staff_10` |
| Q14 | targeted | `only_staff_11` |
| Q15 | targeted | `only_staff_12` |
| Q16 | targeted | `only_staff_13` |
| Q17 | targeted | `only_staff_14` |
| Q18 | targeted | `only_staff_15` |
| Q19 | targeted | `flag_2` |
| Q20 | targeted | `flag_255` |
| Q21 | targeted | `even_staff` |
| Q22 | targeted | `odd_staff` |
| Q23 | targeted | `mixed_exact_flags` |
| Q24 | targeted | `all_with_mixed_clubs` |
| Q25 | targeted | `sweeping_flags` |
| Q26 | broadcast | `none_active` |
| Q27 | broadcast | `all_active` |
| Q28 | broadcast | `only_staff_0` |
| Q29 | broadcast | `only_staff_1` |
| Q30 | broadcast | `only_staff_2` |
| Q31 | broadcast | `only_staff_3` |
| Q32 | broadcast | `only_staff_4` |
| Q33 | broadcast | `only_staff_5` |
| Q34 | broadcast | `only_staff_6` |
| Q35 | broadcast | `only_staff_7` |
| Q36 | broadcast | `only_staff_8` |
| Q37 | broadcast | `only_staff_9` |
| Q38 | broadcast | `only_staff_10` |
| Q39 | broadcast | `only_staff_11` |
| Q40 | broadcast | `only_staff_12` |
| Q41 | broadcast | `only_staff_13` |
| Q42 | broadcast | `only_staff_14` |
| Q43 | broadcast | `only_staff_15` |
| Q44 | broadcast | `flag_2` |
| Q45 | broadcast | `flag_255` |
| Q46 | broadcast | `even_staff` |
| Q47 | broadcast | `odd_staff` |
| Q48 | broadcast | `mixed_exact_flags` |
| Q49 | broadcast | `all_with_mixed_clubs` |
| Q50 | broadcast | `sweeping_flags` |

## Odtworzenie i dalsze kroki

`python3 tools/penalty_oracle/run_parent_event_distribution.py`, z repo.
Wymagane CrossOver/cm-analysis, MinGW i Odin. Raporty przypinają źródła,
oryginał i korpusy. Dwa korpusy po około56MB pozostają w build/;
tymczasowe repeat/mutated są usuwane po sukcesie.

P+Q to100 ograniczonych domen. Następne zadanie to kompozycja419840/419AD0
z tym dystrybutorem i ciągłym stanem kolejek, zwłaszcza dwie próby targeted
na tej samej wiadomości. Nadal otwarte: formatter784100, nowe partycje/
alokacje, pełna diagnostyka, inne domeny polityki i live/expiry/reakcja81.
