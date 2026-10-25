# Actor00717470 i połączenie późniejszych helperów

Port `commentary_actor.odin` obejmuje przełącznik00717470, dwa odejmowania
7/30 dni, odległość dat0054CDB0, wyszukiwanie rekordów757DA0/735780,
role006C38C0 i uporządkowane RNG. Zakres jest domeną zainicjalizowanych
obiektów dat oraz prawidłowych zewnętrznych rekordów. Wyszukiwanie CRT
używa dolnego środkowego elementu. Rejestr składa się z surowych23B
wierszy; staff, parent, daty i rekordy nie są gotową odpowiedzią helpera.

Oracle wywołuje oryginalny helper do jego rzeczywistego RET4. Sprawdza
stos, zachowanie rejestrów nieulotnych, CW/TOP x87, scratch dat i ślad
całego64KB obiektu.12288 przypadków w PC24/53/64 daje1791 dopuszczeń,
45 zapisów flagi,948 zapytań i4863 RNG, bez rozbieżności. Powtórzenie
jest identyczne, a8 mutacji obserwowanych wyników zostaje odrzuconych.
Bajty i relokacje: `commentary-actor-static.json`.

`commentary_run.odin` może otrzymać surowy kontekst40 graczy i rejestru.
Kod2153 oblicza219F, a po odrzuceniu21A0 i wykonuje rzeczywistą
rekurencję.1536 scenariuszy:1809 wejść,24 rollbacki,351 replay,
42495 RNG,0 granic actor i0 różnic. Bez kontekstu zachowano starszy jawny
stop przed717470; regresja starszego korpusu nadal ma96 takich granic.

Kontrolowany suffix `action_post_follow_helpers.odin` sam oblicza
poprzedzający kierunek, przechodzi przez carrier/apply/phase i porównuje
cały64KB obiekt.3072 scenariusze:363 carrier,390 apply,12 phase,
555 powrotów i6225 RNG. Powroty kontrolowanego harnessu nie zastępują
sprawdzenia rzeczywistego epilogu dispatchera. Phase wraca do wspólnego
ogona;6 przypadków prowadzi następnie do carrier,6 do komentarza.

`decision_execution_carrier.odin` składa obliczony komentarz z rzeczywistym
przejęciem piłki. Stan40 graczy, liczniki, znaczniki komentarzy, cache
bramkarzy i PRNG pochodzą z wcześniejszych obliczeń portu.422 scenariusze,
41826 RNG i36 dróg carrier są zgodne z niezależnym x86. Po0070FBD8
obliczany jest zawijany16-bitowy margines celu z clamp[-200,200] oraz rzeczywiste
argumenty następnego CALL. 18 ścieżek przechodzi przez0070FC7B do jawnej granicy006CD770.
Pozostałe18 wykonuje pełny006F4920, dodatkowy RNG20, test dodatkowego
komentarza, aktualizację ratingu i rzeczywisty powrót callera RET4/cleanup.
Rzadki dodatkowy komentarz ma jawną granicę0070FF2C i nie wystąpił
w tym korpusie; ścieżka006CD770 pozostaje otwarta.
Łącznie30 rzeczywistych ścieżek cleanup:18 nowych z pustą listą i12
wcześniejszych z niepustą listą;24 zdarzenia zwolnienia pozostają zgodne.
Opcjonalny kontekst kąta zawiera surową tabelę i rekordy info40 graczy,
nie odpowiedzi helpera. Bez niego granica przed006F4920 zostaje zachowana.

`action_carrier_angle.odin` obejmuje cały006F4920 do RET16, surowe kąty,
info+30/+3B i RNG. Odejmowanie współrzędnych zawija bajt, aktualizacja kąta
zawija słowo, a ostatnia korekta dodaje/odejmuje360 tylko raz.12288
przypadków,33855 RNG,0 różnic, identyczne powtórzenie i7 mutacji.

`commentary_sequence` wykonuje48 niezależnych sesji po32 kolejne komentarze
z zachowaniem obliczonego świata, kolejki i PRNG.1536 wywołań,
1578 wejść rekurencyjnych,3 rollbacki,359 replay,42668 RNG,0 różnic.
To sekwencja zamknięcia komentarzy; nie jest jeszcze pełnym silnikiem
selekcji i wykonywania decyzji meczowych.

Eksperymentalny adapter `decision_execution_follow.odin` nie jest jeszcze
sprawdzony na dispatcherze osiągającym apply/phase. Nie jest zaliczeniem
punktów5–6; połączony kontrolowany suffix ma oddzielny pozytywny korpus.

Odtworzenie: `python3 -B tools/penalty_oracle/run_actor_follow_series.py`.
Raporty `*-retry-result.json` zawierają manifest kodu, korpusów i tabeli.
Nie deklarujemy zgodności całego meczu ani zamknięcia stage-5.
