# Stan13 i zdarzenie po interwencji — 2026-11-04

Kontynuacja [pełnego powrotu ze starcia](LOOP-CARRIER-RETURN-2026-11-04.md).
**31 pełnych /32 podjęte /55 żądanych** wywołań roota bez resetu.
Pełna arena1 MiB i **24755 uporządkowanych wywołań RNG bez różnic** na006F17C2
w32. obiegu. Poprzednia granica006F0EA9 miała24740 RNG.
**Punkty3–4 i G2/G3 pozostają otwarte.**

## Poprzedni stan13

Źródło2000785E ma poprzedni stan13; wybrany przeciwnik to2000504C.
Po rzeczywistym wywołaniu ryzyka oryginał nie przechodzi wprost do006F124F
jak dla stanów15..18. Sprawdza rolę źródła i, gdy nie wynosi1, wykonuje
**RNG20 na006F0EC5**. Osiągnięty wynik jest niezerowy, więc wraca do wspólnej
ścieżki. Zerowy wynik nadal pozostaje jawną granicą006F0ED5.

Na006F124F arena, rekordy zawodników i24741 RNG są zgodne. Oryginalny marker
wykonania nowego testu ogranicza dalsze punkty do tej gałęzi. Wcześniejsza
para zawodników z30. obiegu nadal przechodzi bez przedwczesnego zatrzymania.

## Pełna interwencja komendą45

Po komentarzu pojedynku i porównaniu wyników wykonywany jest istniejący
**action_direction_complete** z rzeczywistą kolejnością argumentów:

| Pole | Wartość |
|---|---|
| Pierwszy zawodnik |2000504C|
| Drugi zawodnik |2000785E|
| Komenda |45|
| Argument4 |−1|
| Wejściowa flaga30 |0|
| WynikAL |1|
| Wyjście1 / flaga30 / wyjście0 |0 /0 /7|

Na006F131F pełna arena i24749 RNG są zgodne. PonieważAL=1, zainicjalizowane
wyjście0 również jest porównywane. To odmienna gałąź od wcześniejszej próby
z komendą19 iAL=0; adapter nie przypisuje jej skutków nieudanej interwencji.

## Zastosowanie wyniku

Na006F13E1 zachowane jest RNG30. Osiągnięty wynik prowadzi do006F143B, a nie
do alternatywnego rozpoczęcia fazy006BB9A0. Port oblicza argumenty rzeczywistego
006CFCD0/006EA4E0 i korzysta z istniejącego **action_direction_apply**.

Moduł otrzymuje aktualne rekordy obu zawodników, flagę1, rodzaj7, signed
ocenę0, special0, extra0, fazę meczu, zegar, liczniki drużyn i stan generatora.
Wykonuje m.in. rzeczywiste testy RNG15 i RNG6. Osiągnięta ścieżka zachowuje
flagę1 i zwraca float1.5; moduł zapisuje również właściwe skutki w rekordach
i licznikach. Na006F1462 pełna arena i24752 RNG są zgodne.
Nie podaje się wyniku helpera, kary ani odpowiedzi generatora jako wejścia.

Rozszerzono dowód instrukcji prywatnego obrazu o006CFCD0..006CFD06 oraz
006EA4E0..006EA759. Zapewnia to przeniesienie rzeczywistych odwołań do
stałych oraz rejestrowanie wszystkich osiągniętych wywołań RNG tego modułu.
Chroniony plik EXE pozostaje niezmieniony.

## Komentarz i wybór dalszego zdarzenia

Tabela komendy45 prowadzi do **1FEA**. Port przekazuje faktyczne sloty i strony
obu zawodników do istniejącego modułu komentarza. Na006F161E arena i24754
RNG są zgodne. Kod został wykonany, wraz z wpisem kolejki i losowaniami.

W dalszym kodzie flaga1 nie wybiera bezpośrednio kodów dla flag2..5.
Oryginał wykonuje RNG7 i porównuje signed **wyjście1** z wynikiem+2, aby
warunkowo wybrać dodatkowy kod210A. Podczas tego odczytu na stosie pozostaje
argument losowania: instrukcja ESP+44 oznacza dawne **caller40**, nie
caller44. Pierwsza wersja adaptera czytała wyjście0/rodzaj7; niezależne
porównanie zainicjalizowanych pól ramki ujawniło nieprawidłowy kod210A.
Po korekcie używane jest wyjście1=0 i dodatkowy kod pozostaje **−1**.
RNG7 nadal jest wykonane i porównywane.

Bieżąca geometria źródła prowadzi do ustawienia **match+8EB2=6** oraz
przygotowania podstawowego kodu **1F79**. Na006F17C2 niezależnie porównano:

| Pole | Wynik |
|---|---|
| Flaga po zastosowaniu interwencji |1|
| Float |1.5 /3FC00000|
| Przygotowany kod podstawowy |1F79|
| Dodatkowy kod |−1 /FFFFFFFF|
| Zdarzenie8EB2 |6|

Kod1F79 jest przygotowany do dalszej obsługi; **nie został jeszcze wyemitowany**.
Osiągnięte24755 RNG i wszystkie bajty areny zgadzają się z oryginałem.

## Weryfikacja

| Profil | Pełne/podjęte | RNG | Granica |
|---|---|---:|---|
| carrier-prior-gate |31/32|24741|006F124F|
| carrier-prior-direction |31/32|24749|006F131F|
| carrier-prior-apply |31/32|24752|006F1462|
| carrier-prior-message |31/32|24754|006F161E|
| carrier-prior-event |31/32|24755|006F17C2|

Pięć scenariuszy na końcowych źródłach ma identyczne powtórzenia oryginału
i neutralny obserwator. Świeżo zbudowany checker: **284/284 regresji pętli
PASS**. Próby przekłamań: **115/115/110/112/116 wykryte**; nieaktywne deskryptory
**2/2/2/2/2** wydzielone. Nowe próby obejmują domeny kolejnych adapterów,
rzeczywiste RNG20, test kartki RNG15 oraz zakres wykonanego komentarza1FEA.
Nie usunięto wywołań z zakresem0 z wcześniejszej sekwencji.

Archiwum komentarza zawiera **1673 surowych plików /211 etykiet**,
a rejestr **427 kontroli**. Odtworzenie siedmiu archiwów w czystym katalogu
potwierdza SHA **2182 surowych /1083 pochodnych** plików.
Ochrona przed nadpisaniem różniącej się lokalnej tablicy RNG przeszła kontrolę.

[Raport zbiorczy](experiments/carrier-prior-integration-20261104.json).
[Regresje](experiments/regression-carrier-prior-loop-batch-2026-11-04.json).
[Odtworzenie](experiments/loop-carrier-prior-clean-restore-20261104.json).
Raport zbiorczy sprawdza aktualne hashe źródeł, korpusów, dowodów instrukcji,
checkera, skryptu prób przekłamań, archiwum oraz chronionych plików.

Odtwarzanie: restore_loop_scenarios.py, a następnie replay_loop_graph.py ze
źródłem `loop-restart-live-20261028c-calendar-later-20261029-club-later-story-later`, flagą profilu z tabeli i `--calls 55`.
Profile wymagają wykonania sekwencyjnego. Dla etykiet wynikowych
check_loop_continuation_guards.py przyjmuje `--commentary --audit-unused-scope`.

## Następny osiągnięty krok

**006F17C2**: kod dodatkowy wynosi−1, więc oryginalna ścieżka pomija jego
obsługę i kieruje się do006F1AC7. Pozostaje podłączyć dalsze argumenty
zdarzenia, przygotowanie fazy oraz właściwy powrót do pętli po tej interwencji.
Alternatywne przypadki pozostają jawnymi granicami.

To prywatna kontynuacja jawnego composite, bez nowego pomiaru live oraz
bez zmiany EXE, zapisu, tablicy RNG i wejścia. **31 pełnych obiegów nie spełnia55
wymaganych dlaG2**. Obiegi roota nie stanowią serii co najmniej20 akcji tej
samej klasy wymaganej dlaG3. Punkty3–4 pozostają otwarte.
