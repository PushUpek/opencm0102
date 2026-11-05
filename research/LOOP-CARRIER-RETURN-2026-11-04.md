# Pełny powrót ze starcia i31 obiegów — 2026-11-04

Kontynuacja [wywołania starcia](LOOP-CARRIER-PAIR-2026-11-04.md).
**31 pełnych /32 podjęte /55 żądanych** wywołań roota bez resetu.
Pełna arena1 MiB i **24740 uporządkowanych wywołań RNG bez różnic**
na006F0EA9 w32. obiegu. Osobna próba30 obiegów kończy się w całości,
bez nierozwiązanej granicy, z23074 RNG. Poprzednia zweryfikowana
kontynuacja obejmowała29 pełnych obiegów. **Punkty3–4 i G2/G3 otwarte.**

## Skutki próby przeciwnika

Na osiągniętym powrocie006F131F helper zwracaAL=0 i flagę30=0.
Flaga8EBB sama nie wyznacza alternatywnej ścieżki: oryginał sprawdza
również położenie przeciwnika w polu bramkowym. Aktualna geometria
pomija tę alternatywę i prowadzi przez006F12B4 do006F1E59.

Port zapisuje przeciwnikowi komendę19 do WORD198, zwiększa byte4 i odejmuje
od WORD35 karę70 albo59, zgodnie z bitami ról źródła i przeciwnika.
Na006F1EA6 stan jest zgodny po22875 RNG. Dalszy kod zachowuje test źródła1D,
warunkowy test wyniku posiadacza i ścisłe porównanie wyników.
Nieobsługiwane alternatywy pozostają jawnymi granicami.

## Przejęcie i komentarz

Wynik przeciwnika110 jest nie mniejszy niż wynik źródła44. Oryginał sprawdza
klasę komendy, flagę30 i signed WORD31 przeciwnika. Osiągnięta komenda19
nie jest specjalna, więc wykonuje **RNG z zakresem0 na006F1F2E**. To wywołanie
pozostaje w pełnej sekwencji i ma osobną próbę przekłamania. Geometria
nie prowadzi do dodatkowego losowania pola bramkowego.

Tabela komendy19 prowadzi do komentarza **1F62**. Port oblicza bieżące sloty
i strony obu zawodników, wykonuje istniejący moduł komentarza, a następnie
**set_carrier** dla20007324. Źródło otrzymuje karę oceny zależną od położenia;
aktualna gałąź odejmuje20. Nowy posiadacz otrzymuje signed WORD19C:
110−44−200=−134, z oryginalnym ograniczeniem do[−200,200].
Na006F235A arena i22878 RNG są zgodne.

## Piłka i czas zajęcia

Komenda19 ustawia próg400; bieżący WORD19C jest niższy. Faza nie wynosi4
ani255, więc oryginał wywołuje006CD770 na006F23C8. Port korzysta z istniejącego
**action_result** z rzeczywistym położeniem źródła, spread1, przeciwną stroną
oraz flagami0/1/0. Zachowuje także istniejącą kontynuację śledzenia piłki,
gdy moduł jej wymaga. Na006F23CD arena i22885 RNG są zgodne.

Gdy8EB2=0, trzy losowania wyznaczają busy przeciwnika: dwa razy10,
następnie3 pomniejszone o wyniki ścisłych porównań signed atrybutów10D/10C.
Na osiągniętej ścieżce końcowy zakres wynosi2. Flaga wykonanego busy
pozostaje do dalszej końcówki. Na006F2685 stan i22888 RNG są zgodne.

## Końcówka i powrót do pętli

Port zwiększa licznik5 przeciwnika i nalicza premię120/200 zależnie od busy,
mnożoną przez2 dla odpowiedniej klasy roli. Wartość zależy też od faktycznego
położenia źródła: w środkowej części boiska oryginał stosuje0.85 z obcięciem
FTOL. Zachowano tę kolejność i precyzję, zamiast kopiować prostszą końcówkę
innego callera. Warunkowa premia blisko bramki korzysta z istniejącego
**coarse_relation**, a potencjalne kolejne zależności pozostają granicami.

Do busy źródła dodawane jest zainicjalizowane wyjście1 selektora, czyli byte
ramki37. Gdy busy było losowane, zachowane jest RNG7 i warunkowy komentarz
1F41. Na osiągniętej ścieżce pełny helper wraca do00713BB5 z22889 RNG,
bez różnic w pamięci. To punkt przed zapisaniem przez callera stanu18.

Dalszy adapter zapisuje18, kończy dispatcher, wykonuje właściwy powrót
007103E0 i kontynuuje ten sam Match_State. Budżet30 kończy się bez granicy.
Próba55 dochodzi zgodnie do32. obiegu po **31 pełnych obiegach**.
Nie ma resetu RNG ani odtwarzania wyniku helpera z korpusu.

## Prywatne wykonanie oryginału

Nowa gałąź wymaga przeniesienia instrukcji i bezwzględnych odwołań do jej
tabel skoków w izolowanym obrazie. Rozszerzono zakres dowodu instrukcji
o006F1257..006F1EA2 i006F1F02..006F283A. Chroniony plik EXE pozostaje
niezmieniony; rozszerzenie dotyczy przygotowania prywatnego obrazu.

Punkty zatrzymania są ograniczone do faktycznie osiągniętego wywołania.
Próba wznowienia zatrzymuje się na006F0EA9 tylko przy niezerowym przeciwniku
po wcześniejszych pełnych obiegach; poprzednie przejścia bez przeciwnika
przechodzą dalej. Diagnostyka porównuje bieżące rekordy źródła i przeciwnika,
komendę, liczniki, ocenę,19C, posiadacza, położenie piłki i busy.
Neutralność obserwatora obejmuje wszystkie te inicjalizowane pola.

## Weryfikacja

| Profil | Budżet | Pełne/podjęte | RNG | Granica |
|---|---:|---:|---:|---|
| carrier-pair-effects |55|29/30|22875|006F1EA6|
| carrier-pair-turnover |55|29/30|22878|006F235A|
| carrier-pair-ball |55|29/30|22885|006F23CD|
| carrier-pair-busy |55|29/30|22888|006F2685|
| carrier-pair-complete |55|29/30|22889|00713BB5|
| carrier-pair-resume |30|30/30|23074|brak|
| carrier-pair-resume |55|31/32|24740|006F0EA9|

Siedem scenariuszy uruchomionych na końcowych źródłach ma identyczne
powtórzenia oryginału i neutralny obserwator. Świeżo zbudowany checker:
**279/279 regresji pętli PASS**. Próby przekłamań: **106/109/110/111/112/103/113 wykryte**;
nieaktywne deskryptory **2/2/2/2/2/2/2** wydzielone. Nowe próby sprawdzają
kolejne domeny adapterów, rzeczywisty zakres komentarza1F62 oraz oryginalne
losowanie z zakresem0 na006F1F2E. Wszystkie bajty areny i pełna uporządkowana
sekwencja RNG są nadal porównywane.

Archiwum komentarza ma **1633 surowych plików /206 etykiet**;
rejestr zawiera **422 kontroli**. Czyste odtworzenie siedmiu archiwów
potwierdza SHA **2142 surowych /1063 pochodnych** plików.
Ochrona różniącej się lokalnej tablicy RNG przeszła kontrolę.

[Raport zbiorczy](experiments/carrier-return-integration-20261104.json).
[Regresje](experiments/regression-carrier-return-loop-batch-2026-11-04.json).
[Odtworzenie](experiments/loop-carrier-return-clean-restore-20261104.json).
Raport zbiorczy sprawdza aktualne hashe źródeł, korpusów, dowodów instrukcji,
checkera, skryptu prób przekłamań, archiwum oraz chronionych plików.

Odtwarzanie: restore_loop_scenarios.py, następnie replay_loop_graph.py ze
źródłem `loop-restart-live-20261028c-calendar-later-20261029-club-later-story-later`, flagą profilu z tabeli i odpowiednim `--calls 30`
lub `--calls 55`. Profile wymagają uruchamiania sekwencyjnego. Dla etykiet
wynikowych check_loop_continuation_guards.py przyjmuje
`--commentary --audit-unused-scope`.

## Następna granica

**006F0EA9** w32. obiegu. Źródło2000785E ma poprzedni stan13, a wybrany
przeciwnik to2000504C. Po ryzyku nie można przejść wprost do wspólnej gałęzi
jak dla poprzednich stanów15..18: trzeba podłączyć test roli źródła i
warunkowe RNG20, a następnie właściwą dalszą gałąź.

To prywatna kontynuacja jawnego composite. Nie wykonano nowego pomiaru live
ani zmian EXE, zapisu, tablicy RNG i wejścia scenariusza. **31 pełnych obiegów
nie spełnia55 dlaG2**, a obiegi roota nie stanowią wymaganej dlaG3 serii
co najmniej20 akcji tej samej klasy. Punkty3–4 pozostają otwarte.
