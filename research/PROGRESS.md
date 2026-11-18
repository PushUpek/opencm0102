# Postęp analizy CM 01/02

## G2 domknięta dla pełnego zapisanego meczu (2026-11-18)

**Capability138:739/739 kroków własnego Köln–Manchester United0:3**, od
Kick Off przez HT366/status4 do FT738/status2,clock0→1027/period0.
575609 uporządkowanych RNG pętli i80 wywołującego,1478 pełnych próbek
40×446B i kolejki,końcowa arena1MiB oraz rejestr zdarzeń —0 różnic.
Powtórka identyczna,4 mutacje wykryte;560 PASS/7 KNOWN-RED/0 FAIL,
9 pakietów PASS. G2 odebrana dla tego zwykłego meczu z przechwyconym
kontekstem; G4/cały etap5 i inne warianty pozostają osobnym zakresem.
Starszych17a/787,136/152 i137/570 nie przepisujemy ani nie łączymy.
[Dowody, kryteria i granice odbioru](LOOP-G2-FULL-MATCH-2026-11-18.md).

## G2: nowy mecz —570 kroków z własną przerwą (2026-11-18)

**G2 pozostaje otwarta.** Capability137 przechodzi570 pełnych kroków
nowego Köln–Manchester United, clock0→783:446585 zgodnych losowań,
1140 zgodnych próbek kolejki i pełnych40×446B zawodników. Własny HT
w kroku366:status4/clock495/period990. Graf wejściowy identyczny z136;
nie podajemy decyzji ani wyników natywu. Stare136/152 i17a/787 zachowane.
Dalej, na RETURN570, pierwsza różnica dotyczy energii zawodnika18;
roboczo także27. Nie zaliczamy tego kroku ani własnego FT/publikacji.
Regresja:559 PASS/7 KNOWN-RED/0 FAIL;9 pakietów PASS. Osobny roboczy
prototyp ma739 kroków i zgodny końcowy mecz64KiB, lecz wciąż7 różniących
się bajtów syntetycznej diagnostyki; nie zaliczamy go do G2.
[Kontynuacje, dowody i następny krok](LOOP-G2-MATCH-FOLLOW-2026-11-18.md).

## G2: nowe pełne nagranie i kontuzja AI (2026-11-18)

**G2 pozostaje otwarta.** Starszy17a nadal ma787 zaakceptowanych kroków.
Nowy pomiar1.FC Köln–Manchester United0:3:739 natywnych powrotów,
1478 pełnych próbek,575609 RNG i80 losowań wywołującego. Ma surową
publikację na wejściu/wyjściu; brak luk RNG,6 przywróconych breakpointów,
EXE i zapisy bez zmian. Nie jest to własny FT portu.
Capability136 przechodzi152 kroki nowego meczu,clock0→187,120034 RNG
oraz304 pełne próbki40×446B i kolejki bez różnic. Dodano wymuszony strzał
po akcji3B oraz poważną kontuzję z własną przebudową składu AI.
Pierwsza późniejsza różnica dotyczy komunikatu w kroku152; publikacja
końcowa nadal wymaga integracji. Nowych danych nie przenosimy do17a.
Regresja:558 PASS /7 KNOWN-RED /0 FAIL;9 pakietów PASS.
[Dowody i granice wyniku](LOOP-G2-PUBLICATION-MATCH-2026-11-18.md).

## G2: oceny menedżera i drużyny — komponent (2026-11-18)

**G2 pozostaje otwarta; zatwierdzona pętla17a nadal ma787 pełnych kroków.**
Model006D3610/006D3DE0:196608 par wywołań oryginału, zero różnic,
PC24/53/64, identyczna powtórka,CW/TOP i5 wykrytych mutacji. Sprawdza
trzy pola menedżera i oba pola klubu; RNG pozostaje niezmienione.
Model zawodników jawnie odrzuca subnormalną historię: nowy raport przy
niezmienionym starym raporcie136,196608 przypadków/0 różnic,9 mutacji.
Komponenty wymagają adaptera i podłączenia do ostatniego kroku meczu.
Regresja:557 PASS /7 KNOWN-RED /0 FAIL;9 pakietów PASS.
[Zakres i pozostała praca](LOOP-G2-TEAM-PUBLICATION-2026-11-18.md).

## G2: własna publikacja ocen zawodników — komponent (2026-11-18)

**G2 pozostaje otwarta:787 pełnych kroków17a, bez końcowego powrotu.**
Nowy model006D26B0 i007172D0:196608 przypadków oryginału/0 różnic,
PC24/53/64, powtórka,CW/TOP i9 wykrytych mutacji. Sprawdzane są trzy
oceny,player17,pełny stan RNG oraz liczba i uporządkowany hash granic
losowań, włącznie z zerowymi. Jest to osobny komponent, jeszcze bez
podłączenia do pętli meczu; nie dodaje zakończonego kroku G2.
Zapis17a nie zawiera B67DC8 i listy z match+478E. Nowe pełne nagrania
przechwytują oba surowe wejścia i listę na zatrzymanym wejściu/wyjściu,
z ponownym odczytem. Nie uzupełniamy17a późniejszą sesją.
Regresja:556 PASS /7 KNOWN-RED /0 FAIL;9 pakietów PASS.
[Zakres i dalsza praca](LOOP-G2-PLAYER-PUBLICATION-2026-11-18.md).

## G2: 787 pełnych kroków, obie bramki i cztery zmiany (2026-11-18)

**G2 pozostaje otwarta.** Zapis17a przechodzi787 pełnych kroków, clock0→1013,
610760 losowań wewnątrz pętli i68 losowań wyświetlania komentarza.
1575 pełnych próbek40×446B i kolejki bez różnic kończy się na wejściu787.
Kompletne okno787:1574 próbki, exit0. Port sam odtwarza HT380/status4,
obie bramki (0:2) oraz zmiany495/540/601/751.
Wersja135 używa wyłącznie wejścia134 z tego samego zatrzymanego meczu.
Dodano ponowną reakcję bramkarza, późne oceny trenera, kolejne warianty
odbioru, faulu, wznowienia i komentarzy po bramce. Osobny oracle ma196608
przypadków małych rezerw binary32, trzy precyzje i zero różnic.
Pozostaje ostatni krok787: publikacja po FT i zgodność końcowej areny.
Jawna granica zatwierdzonego portu:006BD930; nie zaliczamy natywnego FT
jako własnego wyniku. [Dowody i następny krok](LOOP-G2-LATE-MATCH-2026-11-18.md).

## G2: zmiana formacji i521 pełnych obiegów (2026-11-18)

**G2 otwarta.** Ten sam zapis17a ma teraz521 pełnych obiegów,clock0→664.
402565 zgodnych RNG z częścią521;1043 pełne próbki wszystkich40 zawodników
i kolejki bez różnic kończą się na wejściu521. Osobne kompletne okno521:
402004 RNG,1042 próbki, własne HT380/status4/clock495/period990.
Port sam wybiera spośród45 surowych formacji tego samego wejścia,
przydziela zawodników i odświeża ich w kolejności oryginału. Poprawiono
NULL live-player dla macierzy8C1, komunikat zmiany stylu2138/213A oraz
podłączenie istniejącego komentarza po odbiorze głową.
Nowa granica00700ADF: ponowna reakcja bramkarza w kroku521.
Własne FT i zgodność końcowej areny pozostają niepotwierdzone.
[Dowody i zakres](LOOP-G2-FORMATION-CHOICE-2026-11-18.md).


## G2: własne HT i495 pełnych obiegów (2026-11-17)

**G2 otwarta.** Nowy zapis17a:495 pełnych obiegów i381042 zgodnych RNG
z częścią495,clock0→628;991 pełnych próbek zawodników/kolejki bez różnic
kończy się na wejściu495. Własne HT:root380,status4,clock495,period990.
Osobne okno408 ma313415 RNG i816 pełnych próbek; test kończy się poprawnie.
Naprawiono identyfikator krycia (dereferencja staff), signed16 granicy
konkursu bramkarza i brak follow po wybiciu; dodano obronę/odbicie,
komunikaty faulu i doliczonego czasu oraz znacznik<N> renderera.
Oracle progu/klasyfikatora bramkarza:393216 przypadków/0 różnic,
3 precyzje,powtórka,CW/TOP i3 mutacje PASS. Stary16a nadal210/421.
Nowa granica006E1AA0 poprzedza wybór formacji po pierwszej zmianie.
Surowy bank45 szablonów jest dostępny dla tego samego17a.
Własne FT i końcowa arena pozostają niepotwierdzone.
[Dowody i dalsza praca](LOOP-G2-KEEPER-2026-11-17.md).

## G2: bank i ocena formacji (2026-11-17)

**G2 otwarta.** Oceny8C1/8800:49152 przypadki oryginału/0 różnic;
równowaga32768 i cały szablon8192/0 różnic, obydwa PC53. Powtórki,
CW/TOP i mutacje PASS. Adapter121 ma31 szablonów refresh z tego samego
wejścia; zgodny prefiks16a pozostaje210 pełnych obiegów/165068 RNG
z częścią następnego, granica006E1AA0. Nowy pełny natyw:788 obiegów,1576 próbek,
0 luk RNG,6/6 instrukcji przywrócone;45 surowych formacji ze statystykami
zapisano przed Kick Off i po FT. Nowy123/124:83 pełne obiegi,64602 RNG
z częścią następnego,167 pełnych próbek bez różnic do wejścia83;
granica006FFE37 przed bramkarzem0070A910.
Poprawiono przechowanie współczynników energii jako binary32.
Wyboru formacji, własnego HT/FT
i końcowej areny jeszcze nie potwierdzono.
[Zakres i następny krok](LOOP-G2-FORMATION-2026-11-17.md).

## G2: zmiana i kapitan,częściowy krok210 (2026-11-17)

**G2 otwarta.** Ten sam zapis16a:210 pełnych obiegów,165068 zgodnych RNG
z częścią następnego. Nowa granica006E1AA0 po zmianie/komunikatach/wyborze
kapitana, przed doborem formacji006E0230.421 pełnych próbek bez różnic
kończy się na wejściu210; brak jeszcze zgodności stanu po całym kroku210.
Oryginał: siatka132 pełne areny/0, kapitan86016/0, zapis336000/0;
powtórzenia i3 mutacje każdego oracle PASS.4 nowe regresje i9 pakietów PASS.
Własne HT/FT oraz końcowa arena nadal otwarte.
[Dowody i następny krok](LOOP-G2-SUBSTITUTION-2026-11-17.md).



## G2: pierwszy gol i wznowienie,210 pełnych obiegów (2026-11-17)

**G2 otwarta.** Zapis16a:port210 pełnych obiegów/165050 RNG,clock0→292;
165058 RNG z początkiem następnego;421 pełnych próbek bez różnic.
Pierwszy gol/root167, wyświetlenie komentarzy i wznowienie przeszły.
Surowa historia2 rekordów podłączona w118; NULL standings w119.
Ocena trenera A0CB/A1CB:49152 przypadki oryginału/0 różnic,powtórzenie
oraz3 mutacje PASS. Regresja:361 PASS/7 KNOWN-RED/0 FAIL;9 pakietów PASS.
Następna granica006E141A:rzeczywista zmiana zawodnika i jej dalsze skutki.
Własne HT/FT i końcowa arena nadal niepotwierdzone; ligowy122 oraz B/D/F zachowane.
[Dowody i następny krok](LOOP-G2-FIRST-GOAL-2026-11-17.md).


## G2: nowy pełny pomiar i własny prefiks70 (2026-11-16)

**G2 otwarta.** Nowy natyw761 obiegów/1522 pełne próbki,HT/FT,0 luk RNG,
6/6 instrukcji przywrócone. Port:70 pełnych obiegów/54943 RNG,55548 z
początkiem następnego;141 pełnych próbek bez różnic. Granica006F8427
przed korzyścią006BB9A0. Model komentarzy drużyny006D4B70:19968
przypadków oryginału/0 różnic, powtórzenie i3 mutacje PASS.
Nowe dane zawierają nazwiska, graf ligi/historii i2 surowe rekordy story.
Własne HT/FT i końcowa arena nadal nieporównane; ligowy122 i B/D/F zachowane.
[Zakres dowodów i dalszy krok](LOOP-G2-TEAM-EARLY-2026-11-16.md).

## G2: prefiks gola do00708A46 (2026-11-16)

**G2 otwarta.** Ligowy17e:122 pełne obiegi/94578 RNG;95413 zgodnych
losowań z początkiem kolejnego.245 pełnych próbek zawodników bez różnic.
Osiągnięto zapis wyniku przed predykatami komentarzy drużyny006D4B70.
Zapis areny w częściowym obiegu nie ma jeszcze porównanego wyjścia.
Świeża regresja363 wpisów:356 PASS/7 KNOWN-RED/0 FAIL;9 pakietów PASS.
[Zakres zmian, walidacja i następny krok](LOOP-G2-GOAL-PUBLICATION-2026-11-16.md).

## G2: ligowy17e od Kick Off —122 pełne obiegi (2026-11-16)

**G2 otwarta.** Nowe nagranie G4 wykorzystane:0→122 pełne obiegi,
clock0→157,94578 RNG w zakończonym oknie;95399 z początkiem gola.
245 pełnych próbek zawodników, kolejki i fizyki bez różnic.
Granica00707582: dalsze komentarze, publikacja gola i wznowienie wymagają portu.
Domestic:3×8192 przypadki oryginału/0 różnic, powtórzenia i mutacje PASS.
Pełna regresja:531 PASS/7 KNOWN-RED/0 FAIL;9 pakietów PASS.
Wcześniejsze G2:okno60 z areną, B257, D172 i F partial154732 zachowane.
Naprawiono typowanie scalarów gracza i napisów formacji; stare ustalenia
count/5 oraz builder004A4850 zostały skorygowane na22/count i lookup.
[Zakres dowodów i dalsza granica](LOOP-G2-DOMESTIC-2026-11-16.md).
Poniższy audyt opisuje stan sprzed tego portu.

## Audyt G2 po pracach G4 (2026-11-16)

**G2/G4 otwarte.** Nowy pełny ligowy17e ma831 obiegów/1662 pełne próbki
(830 to ostatni indeks), ale port kończy w root0 na006DF9C8 po4 RNG.
17c:6 obiegów/4222 RNG, ta sama granica;17a:56/44723 RNG,006FAF59.
Świeżo zachowane G2: pełna arena okna60, B257, D172 i F196/partial154732.
10 wybranych checkerów:7 PASS/3 KNOWN-RED/0 FAIL;9 pakietów PASS.
Nowe nagrania nie mają shot-names/historii/kwalifikacji ligi; nie usuwają
braku tekstów F00707529. Można od razu użyć17c/e do portu domestic.
[Pełny audyt, zakres dowodów i dalsza kolejność](G2-G4-AUDIT-2026-11-16.md).

## G4: sort listy graczy oracle 12 288/0 (2026-11-11)

Oryginalne `00945333/00945487` z komparatorem `006BD840` w prywatnym
procesie (obraz pod bazą zadeklarowaną, przeliczone trzy absolutne
operandy) porównane z `player_list_qsort`/`player_list_compare`:
12 288 przypadków / 0 różnic — równe wagi, carrier, priorytet `0x91DE`,
2–40 pozycji, trzy precyzje x87; powtórka identyczna, mutacja wykryta.
Check `player_list_sort` w profilu core (523 checki).
**Hipoteza permutacji remisów odrzucona** — rozjazd `h`/`i` w obiegu 0
pochodzi ze stanu wejściowego sortowania, nie z sortu.
[Dowody](experiments/player-list-sort-2026-11-11.json).

## G2: graf ligi i nowy pełny pomiar F (2026-11-10)

Natywny F zakończony: 824 obiegi, 1648 pełnych próbek, FT1019, 6/6 instrukcji
przywrócone. Port: **196 pełnych obiegów, clock 0→207, 154732 zgodne RNG
z początkiem kolejnego i 393 pełne próbki zawodników bez różnic**. Kwalifikacja
ligi32768 przypadków PASS; osobny kontekst116. Nowe kontynuacje: odległość
strzału, pojedynczy faul, wznowienie kind6 i prefiks gola. 7 wybranych regresji
oraz 9 pakietów PASS. **G2 otwarta na00707529**: brak wejściowych tekstów
nazwiska do komentarza; `--shot-names` przygotowane, 4 kontrolowane sprawdzenia
PASS, jeszcze bez nowego nagrania/adaptera. HT/FT i końcowa arena portu niepotwierdzone.
[Dowody i następna granica](LOOP-G2-LEAGUE-2026-11-10.md).



## G2: ocena, przydział i odświeżenie drużyny (2026-11-10)

D przeszedł z116 do172 pełnych obiegów, clock0→238.135085 RNG z początkiem
kolejnego i345 pełnych próbek zawodników bez różnic. Całe006E2F20:49152
przypadki PASS; na danych D162 oceny i387 rzeczywistych wywołań przydziału
zgodne z oryginałem, łącznie z datą/cache. Kontekst115 jest osobny od114.
6/6 wybranych regresji i9/9 pakietów PASS. **G2/T10 otwarta na006E1318**:
brakuje pełnego wejściowego grafu ligi dla0048F150; nie użyto późniejszych
snapshotów ani natywnych odpowiedzi do uzupełnienia D.
[Szczegóły, dowody i dalszy pomiar](LOOP-G2-COACH115-2026-11-10.md).



## G2: pełny D z historią i poprawka RNG (2026-11-10)

Natywny mecz D:807 obiegów,1614 pełnych próbek,FT1014,6/6 instrukcji
przywrócone. Wejściowy graf historii kompletny dla31 zawodników.
Naprawiono brak match+8EBB w adapterze dryblingu i pominięte RNG(0).
Port D:116 pełnych obiegów,91353 RNG z początkiem kolejnego,233 próbek
zawodników i kolejki zgodnych. B nadal257/515. Świeże6/6 wybranych
regresji i9/9 pakietów PASS. **G2/T10 otwarta na006E1415**: pełne006E2F20,
przydział i zapisy zmian pozostają do połączenia.
[Szczegóły, dowody i następny krok](LOOP-G2-HISTORY-MODE-2026-11-10.md).


## G2: kolejne bloki oceny trenera (2026-11-09)

Umiejętności, wkład historii, taktyka i kondycja: po196608 porównań
z oryginałem,0 różnic; repeat, CW/TOP i11 mutacji wyników PASS.
Sprawdzono też rzeczywiste005B7D20. Świeże7/7 wybranych regresji,
9/9 pakietów i515 pełnych próbek zawodników PASS.
**G2/T10 otwarta,257 pełnych obiegów**: pełne006E2F20 i jego integracja
z przydziałem/zmianami pozostają nieukończone. Nie ma nowego meczu;
dostęp do GUI izolowanej gry zakończył się timeoutem.
[Zakres i pozostałe połączenie](LOOP-G2-COACH-SCORE-2026-11-09.md).


## G2: składniki oceny trenera i historia (2026-11-09)

Dopasowanie pozycji006E3076..006E3623:196608 porównań PASS.
Historia007C1E30/007C3920/007C2150:196608 porównań80-bitowych PASS;
dodatkowo1674 zapytania na osobnym rzeczywistym zrzucie31 zawodników PASS.
Nowe3/3 regresje i9/9 pakietów PASS; świeże515 próbek zawodników zgodnych.
Dodano opcjonalny collector historii.
W kickoffie B brakuje AE236C/B74350; późniejszy snapshot nie uzupełnia B.
**G2/T10 nadal otwarta,257 pełnych obiegów**: brak pełnego006E2F20
oraz dalszego portu zmian. Nowe helpery nie są jeszcze połączone z trenerem.
[Szczegóły i dowody](LOOP-G2-COACH-RATING-2026-11-09.md).


## G2: przygotowanie zmian trenera (2026-11-09)

257 pełnych obiegów od kickoffu,515 pełnych próbek zgodnych.
202121 RNG pełnego okna,202126 z częściowym kolejnym obiegiem.
Komparator i sort:196608+12288 przypadków oryginału PASS;przydział
8192 PASS na kontrolowanych macierzach testowych. **G2/T10 otwarta**:
przed006E2000 potrzebne są rzeczywiste oceny006E2F20 i dalszy port zmian.
Świeża regresja **504/504 PASS**, 9 pakietów `make check` PASS.
145/145 pól przygotowania zmian zgodnych z oryginałem w teście komponentu.
Archiwum: [prefix257](fixtures/loop-g2-coach-prefix257-2026-11-09.zip).
[Zakres, dowody i następny krok](LOOP-G2-COACH-2026-11-09.md).


## G2: port do 256 obiegów od kickoffu (2026-11-09)

256 pełnych obiegów, zegar0→308;201517 RNG pełnego okna,
202114 RNG z kolejnym częściowym obiegiem;513/513 próbek wszystkich
40 pełnych rekordów zawodników zgodnych. Naprawiono obsługę lekkiego
urazu, pole przeciwnika w ocenie akcji, kartkę przy przyjęciu, strzał
z rzutu wolnego i rozrzut piłki. Nowe2 okna PASS; **499/499 core i9/9 pakietów PASS**.
[Archiwum](fixtures/loop-g2-injury-free-prefix256-2026-11-09.zip). **G2/T10 otwarta**: port nadal przed przerwą i końcową publikacją.
[Szczegóły, raporty i następny krok](HANDOFF-2026-11-09.md#zamrożony-port-prefix256).


## G2: pełny zapis B, port do 118 obiegów (2026-11-09)

Zapis kickoff→HT→FT: 831 obiegów, 644 354 +104 RNG, 1662 pełne próbki
zawodników, 6/6 instrukcji przywrócone. Port: 118 pełnych obiegów,
0→149, 93 371 zgodnych RNG, 237/237 pełnych próbek zawodników oraz kolejki.
**G2/T10 otwarta**: następna gałąź 00706750 i dalszy mecz do publikacji.
Nowe źródła: **497/497 core PASS**, 9/9 pakietów PASS. 495 PASS to archiwum F.
[Archiwum pełnego zapisu i prefiksu118](fixtures/loop-g2-full-b-prefix118-2026-11-09.zip).
[Szczegóły i bieżąca walidacja](HANDOFF-2026-11-09.md#kontynuacja-118-pełnych-obiegów-b).


## G2: pełne okno 60 obiegów (2026-11-09)

Sparta–Man Utd, `g2-live-20261108f`: **60/60 pełnych zwykłych obiegów**,
zegar **278→353**, **46 132 RNG pętli + 2 RNG wywołującego**,
**końcowa arena 1 MiB zgodna**, 120/120 pełnych próbek 40×446 bajtów,
120/120 kolejek i próbek fizycznych, 90/90 zdarzeń akcji, 35/35 szerokości.
Mutacja wykryta; D nadal 35 obiegów / 71 pełnych próbek bez różnic.
**Zwykłe okno G2 potwierdzone. G2/T10 otwarta**: pełny mecz od kickoffu,
przejście okresów i końcowa publikacja w jednym odtworzeniu.
**495/495 core PASS**, **9/9 pakietów PASS**; pełna świeża kompilacja,
dwa poprawione adaptery ponownie zbudowane, końcowy przebieg bez pominięć.
[Dowody i dalszy zakres](LOOP-G2-COMPLETE60-2026-11-09.md).
Archiwum: [5043 pliki, CRC/SHA-256 sprawdzone](experiments/loop-g2-complete60-archive-2026-11-09.json).

## G2: krajowe wznowienie przy wyniku 0:3 (2026-11-08)

Nowy `g2-live-20261108d`, Everton–Man Utd: **60 natywnych obiegów**,
zegar **496→568**, **46 202 RNG**, **120 pełnych próbek 40×446 bajtów**.
Port: **35 pełnych obiegów**, zegar **496→538**, **27 030 RNG**;
dalej **27 039 RNG / 71 próbek**. Wszystkie 71 pełnych próbek zawodników
zgodne bajtowo; mutacja wykryta. Przeniesiono przypadek 1 dispatchera,
rank końcowej linii, komunikaty odbioru oraz osiągniętą krajową gałąź
wznowienia. Dwa nowe oracle: **81 920 + 491 520 przypadków**, bez różnic.
Granica **0084B8B0** wymaga niezapisanych ciągów nazw trenerów i ewentualnych
aliasów; nowy kolektor `--restart-names` zbiera te surowe zależności.
**G2 otwarta**: nadal brak porównania końcowej areny 60 obiegów i złożenia
ze skutkami okresów. **492/492 core PASS**, **9/9 pakietów PASS**.
[Dowody i zakres](LOOP-G2-DOMESTIC-TACTICS-2026-11-08.md).

## G2: zapis drugiej połowy i dane ligi (2026-11-08)

Zebrano `g2-live-20261108b`: **60 natywnych pełnych obiegów**, zegar
**499→567**, **46 314 RNG**, **120 pełnych próbek 40×446 bajtów** i oba
zatrzymane końce. Port: **10 pełnych obiegów**, zegar **499→517**,
**7612 RNG**, dalej **7617 RNG / 21 próbek**. Wszystkie 21 pełnych próbek
graczy zgodne; granica **006DF8A0**, przed zegarem kolejnego obiegu.
Dodano pionowy follow piłki oraz fizyczny odczyt tabeli statystyk ligi.
Kolejny pomiar zbiera także pola konfiguracji `league+3E` i `competition+69`.
**488/488 core PASS**, **9/9 pakietów PASS**, mutacja pełnego rekordu wykryta.
**G2 otwarta**: gałąź krajowa wznowienia i porównanie końcowej areny.
[Dowody i zakres](LOOP-G2-DOMESTIC-CAPTURE-2026-11-08.md).

## G2: poprawione oceny strzału i bramkarza (2026-11-08)

Nowy mecz Man Utd–Blackburn: **50 pełnych obiegów**, zegar **1→56**,
**39 026 RNG**, dalej **39 031 RNG / 101 próbek**. Wszystkie **40×446 bajtów
w każdej ze 101 próbek** zgodne z nagraniem; kolejka i pola fizyczne także.
Granica **006DF8A0**: krajowa gałąź przygotowania wznowienia.
W starym `gates-live-20261107-refresh` poprawka arytmetyki bramkarza usuwa
rozbieżność **00711EFC**: teraz **76 pełnych obiegów / 61 076 RNG prefiksu**,
153/153 próbek, granica **006FAF59**. Brak pełnych rekordów i końcowej areny
w tym starszym nagraniu; nie sumować obiegów różnych meczów.
Trzy natywne oracle: **196 608 + 197 088 + 196 608 przypadków** bez różnic.
**486/486 core PASS**, **9/9 pakietów PASS**.
**G2 otwarta**: dalsze kontynuacje, końcowa arena i skutki okresów.
[Zmiany, zakres i odtwarzanie](LOOP-G2-KEEPER-2026-11-08.md).

## G2: nowy zapis z pełnymi rekordami zawodników (2026-11-08)

Na polecenie użytkownika nagrano **Man Utd–Blackburn**: **165 pełnych obiegów**,
zegar **1→218**, **126 724 RNG + 22 losowania renderera**, **330 pełnych próbek
40×446 bajtów**. Kierunek, restart, kalendarz, world/story, rejestr i refresh
zostały zebrane z zatrzymanego wejścia; instrukcje przywrócone, debugger odłączony.
W nowym meczu port osiąga **16 pełnych obiegów / 13 099 RNG prefiksu**;
**33 pełne rekordy próbek** są zgodne bajtowo (wszystkie 40 rekordów w każdej).
Granica **00706CBA**, następny RNG **00706D5F**: kontynuacja wyniku strzału.
**479/479 core PASS**. **G2 otwarta**; starsze okno i nadal ma 26 pełnych obiegów.
[Raport i dane](LOOP-G2-FRESH-CAPTURE-2026-11-08.md).

## G2: 26 pełnych obiegów bez wyboru brakującego kontekstu (2026-11-08)

Okno i: **25→26 pełnych obiegów**, zegar **939→973**, **20 607 RNG** i
**52/52 próbek** kolejki oraz pól fizycznych. Dalszy fragment: **20 616 RNG**,
**53/53 próbek**, granica **006DF460** przed zegarem kolejnego obiegu.
Brakujący kontekst pozostaje nieznany; dwie możliwości siły 1/0 dają tu
identyczne pełne efekty i RNG. Oracle: 49 152 natywne przypadki w parach,
22 437 zgodnych efektów i 2139 wymagających danych; zero różnic klasyfikacji.
**477/477 core PASS**, **9/9 pakietów PASS**, pięć mutacji wykrytych.
**G2 otwarta**: przygotowanie wznowienia wymaga niezapisanych rekordów i seeda;
starsza rozbieżność `00711EFC` także pozostaje otwarta.
[Dowody i zakres](LOOP-G2-CONTEXT-CONFLUENCE-2026-11-08.md).

## G2: 25 pełnych obiegów zapisanego okna i (2026-11-08)

Okno i: **4→25 pełnych obiegów**, zegar **939→964**, **19 988 RNG** i
**50/50 próbek** kolejki oraz pól fizycznych. Dłuższy fragment: **20 588 RNG**,
**51/51 próbek**, naturalna granica **006E9B8A** w obiegu o indeksie 25.
Brak kalendarza rozstrzygamy tylko przy identycznych wynikach obu gałęzi,
bez tworzenia tabeli; 65 536 natywnych porównań i kontrole odrzuceń PASS.
Iloraz skuteczności odbioru: 196 608 natywnych przypadków PASS.
**473/473 core PASS**, **9/9 pakietów PASS**, cztery mutacje wykryte.
**G2 otwarta**: dalszy odbiór wymaga niezapisanego grafu sterowania klubem;
starsza rozbieżność `00711EFC` także pozostaje otwarta.
[Dowody i zakres](LOOP-G2-CALENDAR-LAZY-2026-11-08.md).

## G2: trzeci pełny obieg okna l i wyświetlanie komentarzy (2026-11-08)

Okno l ma **3 pełne obiegi**, zegar **242→245**, **2253 RNG / 6/6 próbek**
pierścienia i pól fizycznych. Dalszy fragment: **2255 RNG** oraz **3 osobne
losowania renderera**, **7/7 próbek**; granica **006DF460** przed czwartym zegarem.
Podłączono korektę `4786` i niecelny strzał (oracle 24 576/24 576), adapter
aktora (8448 wywołań z natywnego korpusu), teksty CFG i zachowane glify
(22/22 szerokości zgodnych). **G2 otwarta.** Wznowienie wymaga niezapisanych
rekordów trenerów/menedżerów i seeda; szczegóły w [raporcie](LOOP-G2-SHOT-OUTCOME-2026-11-08.md).
Końcowa regresja: **469/469 core PASS**, **9/9 pakietów PASS**.


## G2: przechwycenie i klasyfikacja strzału (kolejna runda 2026-11-08)

Okno l: prefiks **2233 → 2237 zgodnych RNG**, nadal **2 pełne obiegi**.
Zapisane 5/5 próbek kolejki i pól fizycznych jest zgodnych. Przekazano
odległość callbacku, odtworzono skalowanie x87 i klasyfikację wyniku strzału.
Oracle: **207 552** oraz **524 288** przypadków bez różnic; nie są to nowe
pełne obiegi meczu. Regresja partial2237 sprawdza też mutacje RNG, pola
fizycznego i granicy. **G2 otwarta**; następny kod to kontynuacja `00703ECA`,
korekta `4786` i wybór komentarza. [Dowody](LOOP-G2-SHOT-PREFIX-2026-11-08.md).
Końcowa regresja: **466/466 core PASS**, **9/9 pakietów PASS**.


## G2: zdarzenia po ryzyku i dwa pełne obiegi okna l (2026-11-08)

Okno `g4-live-20261108l`: **2 pełne obiegi / 1657 RNG / 4/4 próbek
pierścienia i pól fizycznych**, zegar 242→244. Dłuższy prefiks: **2233 RNG**,
granica `0070E0B8`; kolejny krok to argument odległości callbacku przechwycenia.
Podłączono rejestrację zdarzeń po ryzyku (4416 sprawdzonych wywołań adaptera)
i ścieżkę niskiej energii (24). Port rezerwy: **20 736/20 736** z oryginałem.
Natywny dowód potwierdza sześć argumentów strzału i flagę z `frame+78`.
Końcowa regresja: **463/463 core PASS**, **9/9 pakietów `make check` PASS**.

**G2 otwarta.** Nowe zrzuty nie zawierają właściciela rejestru zdarzeń;
nie zakładamy pustego stanu. [Zmiany, granice i dowody](LOOP-G2-EVENTS-RESERVE-2026-11-08.md).


## G2: użyte nowe zrzuty G4 (2026-11-08)

Okno `g4-live-20261108n`: **14 pełnych obiegów / 10 508 RNG / 28/28
próbek pierścienia i dodatkowych pól stanu**; dłuższy prefiks **11 038 RNG**
staje w obiegu 14 na `006D0980` (brak rejestru zdarzeń w tym zrzucie).
Usunięto przedwczesne wymaganie grafu kierunku tam, gdzie wynik nie zależy
od jego wartości. Oracle: 98 304 przypadki zgodne; oba warianty warunku
sprawdzone, 95 130 wyników niezależnych i 3 174 jawne granice. Core **459/459**.

**G2 nadal otwarta.** Stary `full-regulation` pozostaje na 176 obiegach;
ślad `20261107-refresh` nadal różni się po 55 zgodnych obiegach.
`0xFF100` jest deskryptorem syntetycznej areny: usunięto błędny odczyt
`native_match+0xFF100`; poprawny collector czyta globalny graf kierunku.
[Dowody i odtwarzanie](LOOP-G2-NEW-CAPTURES-2026-11-08.md).

## G4: wcześniejszy pomiar sesji 2026-11-08 — żywe okna, luki wejścia, oracle publikacji

**T14 domknięte** ([raport](experiments/restarts-rules-result.json)):
trzy klasy wznowień w przebiegu, faul/kartka, 353/353 próbki kolejki
i fizyki, 220/220 zdarzeń akcji, jawna lista niepokrytych przepisów.

**Żywy mecz** (Man Utd – Charlton): pięć okien (`e` 128–201,
`i` 939–977, `l` 242–292, `m` 539–605, `n` 932–983) — łącznie
**14 486 zgodnych losowań**; `n` przechodzi 7 pełnych obiegów.
W oknach 2026-11-08 wszystkie stają na `007103E0`; późniejsze okna
(2026-11-10) sięgają dalej: `a` przechodzi 23 obiegi do `006DF460`,
a `h`/`i` stają w obiegu 0 na różnicy kolejności graczy.

**Zamknięte luki wejścia:** osoba (`player+0x14`), limity klubu,
pogoda, kalendarz (bramka fikstury i późna bramka), blok kierunku
(collector czyta globalny graf kierunku; prepare używa deskryptora
syntetycznej areny `0xFF100`).
Po kalendarzu okno `n` przeszło z 7 do 10 obiegów.

**Publikacja `006D26B0`:** oracle 34 560/34 560 (0 faultów, 70 trójek);
port ma pierwszy blok i harness. Dzielnik mieszania (`[esp+0x38]`)
pochodzi z pamięci stosu — oracle nie waliduje tej gałęzi; potrzebny
odczyt z żywego wywołania.

**Otwarte:** ciągły przebieg 495/990 (wymaga meczu) i dokończenie
portu publikacji. [Handoff](HANDOFF-2026-11-08.md),
[ocena bramy](GATE-ASSESSMENT-2026-10-26.md) (sekcja 2026-11-08).

## G2: różnica 00711EFC nadal otwarta po diagnostyce (2026-11-07)

Pomiar z instrumentacją `rank`/`pick`/`post_keeper` pokazał, że 64 punkty
różnicy są już w polu `chosen` czytanym przez `rank` (port 3386, live
3322), a nie powstają w rankingu, energii ani w `bounded`. Dla tego
gracza `rank` jest zerowany przez `position_half`, więc zmiana kosztu
nie zmieniłaby granicy. Izolowany replay natywny na wyeksportowanym stanie portu
daje również 3386. Nie ustala to, gdzie powstała różnica względem live:
pełne wejście żywego wywołania nie zostało zapisane. [Pomiar i wniosek](LOOP-G2-00711EFC-2026-11-07.md)

## T14 — warunki DoD spełnione (2026-11-07)

Raport [restarts-rules-result](experiments/restarts-rules-result.json)
zbiera dowody z dopasowanego okna `gates-live-20261106-full-regulation`:

- **3 klasy wznowień w przebiegu:** wrzut (selektor 54, korzenie 14/28/124),
  rożny (52, korzeń 111), wolny (55, korzenie 6/12/45/68/78/108/110/122) —
  wszystkie jako zgodne zdarzenia akcji.
- **Faul:** komentarz `0x20DD` w korzeniach 110–112 (4 wystąpienia),
  emitowany wyłącznie przez `loop_receive_foul_warning`.
- **Stan po wznowieniu:** 353/353 próbek kolejki i stanu fizycznego,
  220/220 zdarzeń akcji.
- **Lista niepokrytych przepisów:** karny (tylko prefiks RNG), spalony
  (tylko `offside_flag`), książka kartek `006CDA20` (granica), kontuzje
  w meczu; wybicie od bramki (90) i kickoff portowane, ale poza oknem.

Kartki w tym przebiegu są dopiero po korzeniu 610 (`0x1FF9` ×12), więc
zachowanie kart w pętli wymaga dalszego przebiegu. T14 nie zamyka bramy:
T15/T16 nadal wymagają 495/990 jednostek.

## Karta: funkcja dyscyplinarna 006EAB60 (2026-11-07)

`006EAB60` jest sportowana w całości w `src/sim/match/loop_foul_discipline.odin`
(`foul_discipline`, ocena za kartkę `foul_card_rating_delta`). Oracle uruchamia
oryginalny kod x86 z obrazu przebazowanego na `0x20000000` (przepisane
operandy absolutne `006EAB60`, `0090CFC0`, `00946A04`) i porównuje
**100 800 przypadków / 0 różnic**: typ faulu 6, sędzia 0..20, licznik kart
0..2, zegar 0/494/495/990/1015, PC24/53/64. Powtórka jest identyczna,
mutacja jednego bitu wykryta. Check `foul_discipline` jest w profilu core.
[Raport](experiments/foul-discipline-2026-11-07.json)
[Kontrakt](functions/foul-discipline-006eab60.md)


Wpięcie: `loop_receive_foul_warning` woła `foul_discipline` i mapuje `out`
na kod komentarza (`2 → 0x1FF9`, `3 → 0x1FF7`, `4 → 0x1FF8`,
`9 → 0x210A`), potem wspólny ogon `bounded(8)`/`bounded(3)` i komentarz
końcowy. Kody 3/4 kończą jawną granicą `006CDA20` (książka kartek).
37 sprawdzeń odbioru PASS, pełny profil core **458/458 PASS**.

Kody 3/4 wymagają jeszcze portu `006CDA20` (książka kartek); do tego czasu
są jawną granicą. Wcześniejsze granice `006EACEF`/`006EAC3C`/`006EABFE`
zniknęły ze ścieżki. Przebieg live `full-regulation` zawiera kartki
(`0x1FF9` od obiegu 610), więc odbiór zachowania będzie możliwy po
dojściu pętli do tych obiegów.

## Weryfikacja po zmianach 22:38 i diagnostyka obiegu 55 (2026-11-07)

Po wpisie o 22:28 doszły tylko zmiany robocze z 22:38–22:41: gałąź wrzutu
dla stanu 3 (`loop_dispatch.odin`), wolny przy `0x00710E14`, pole
`corner_takers` i propagacja `rank.terminal`; przebudowa odczytu śladu
w `tools/check_loop_prefix/main.odin`. Po tych zmianach nie powstał nowy
raport.

Rejestr 22:34–22:50 to doraźna diagnostyka obiegu 55 w katalogu `build/`:
replay natywny wyboru, test wrażliwości oceny (rating ±100/±200 zmienia
wynik o 25/50 punktów) i skan fizyczny po korzeniach. Harness natywny
faultuje na korzeniach 5, 28, 29, 34, 54, a na 33 zgłasza niezgodność
komentarza (`2173/1f4a`, RNG `16355/16353`); to jeszcze nie jest oracle
dla tej ścieżki (`build/g2-native-full-physical-scan.log`).

Weryfikacja na bieżącym kodzie: `make check` przechodzi dla dziewięciu
pakietów, `loop_refresh_prefix55_20261107` PASS — 55 obiegów, 44 000 RNG,
110/110 pierścienia i stanu, bez końcowej areny. Pełny prefiks `refresh`
bez zmian: **63 obiegi / 44 554 RNG**, pierwsza różnica w obiegu 55 na
`00711EFC` (**5386 wobec 5322**); kolejka i stan fizyczny 127/127.
[Raport](experiments/gates-live-20261107-refresh-gate-check.json)
Hak pre-commit przy commicie `60c66ad` powtórzył cały profil core na
tym kodzie: **457/457 PASS**. Ta sama 64-punktowa różnica oceny pozostaje
jedyną blokadą śladu.

## G2/T10 — odtworzenie od kickoffu (2026-11-07)

Odcinek `gates-live-20261106-full-regulation` obejmuje cały mecz od
kickoffu: **809 obiegów** (807 zwykłych, przerwa i koniec), zegar
**0 → 1015**, okresy **495 / 990 / 0**, **635 439 losowań pętli**
i **110 losowań formatera** (wszystkie na `006DB2E8`). Przerwa wypada
w obiegu 414 (531 → 495, 495 → 990, status 4), a powrót w obiegu 808
ma zegar 1015, okres 0 i **status 2**. Ślad ma 1618/1618 próbek
pierścienia, 426 pomiarów szerokości (110 poniżej 300; RNG formatera w 52 oknach,
bez liczenia znaków — brak kontekstu fontu), 195/195 akcji
komendy 11, pełne migawki areny i rejestru oraz 6/6 przywróconych
bajtów. [Raport](experiments/gates-live-20261106-full-regulation-gate-check.json)
[Surowe dane](fixtures/loop-live-gates-2026-11-05.zip)

Narzędzia obsługują pełny przebieg: kolektor prowadzi serię przez
przerwę do końcowego statusu, weryfikator przyjmuje format serii
`0x33533247` (budżet w nagłówku, pierścień w każdej próbce), a replay
przygotowuje 809 obiegów. Port odtwarza **176 pełnych obiegów od kickoffu** oraz zgodny przedrostek
**139 199 uporządkowanych losowań pętli** i **353/353 próbek pierścienia**.
Zatrzymuje się w obiegu 176 (licząc od zera) na `006EECB0`,
przed pełnym przeliczeniem zawodnika po zmianie atrybutu `+17` (zegar 227 → 228).
Odtworzono także 23 losowania formatera i 220 zdarzeń akcji do tej granicy.
Podłączono zakończenie strzału po odbiciu, prawidłowy wariant komentarza
interwencji i zmianę atrybutu zawodnika; pełny przebieg nadal pozostaje do odbioru. [Diagnoza](LOOP-G2-CANDIDATE-2026-11-06.md)
Regresje po rozszerzeniu do 176 obiegów: **455/455 core PASS**, `make check` PASS;
`j` **55/55**, `halftime-edge` **2/2**, bez różnic. Replay powtórzony identycznie.
[Raport regresji](experiments/regression-g2-core-2026-11-07.json).
**G2/T10 pozostaje otwarta.** Odcinek `j` potwierdza okno pięciu minut,
a `halftime-edge` potwierdza przerwę i wznowienie. Pełny przebieg oraz
końcowa publikacja `006D26B0` nadal wymagają odbioru.



Przeliczenie `006EECB0` jest podłączone po zmianie atrybutu `+17`, gdy wejście zawiera kontekst z tego samego zatrzymania. Adapter bieżącej areny: **264 wywołania / 121 440 porównań bajtów / 0 różnic** z x86, również po zmianie stanu i RNG. Stary korpus nie zawiera tego kontekstu, więc jego wynik 176 obiegów pozostaje bez rozszerzenia. [Dowody i następny krok](LOOP-REFRESH-INTEGRATION-2026-11-07.md).

Dalszy pomiar z kontekstem przeliczenia przechodzi **55 obiegów / 44 000 RNG / 110 próbek pierścienia i stanu**, bez różnic. Pełny wybór celu: **331 776 przypadków / 1 028 808 losowań x86**, zero różnic na jawnie zadanych losowaniach. Pierwsza pozostała różnica nowego śladu: zakres `00711EFC` w obiegu 55 (5386 wobec 5322). [Dowody i kontynuacja](LOOP-G2-SELECTION-2026-11-07.md).


## G3 domknięta dla komendy 11 (2026-11-06)

[Dowody i odtwarzanie](LOOP-LIVE-G2-G3-2026-11-05.md#g3): odcinek `h` daje
**20/20 pełnych łańcuchów komendy 11 w jednym przebiegu** — 69 obiegów,
53 963 kolejnych losowań i 139/139 próbek pierścienia. Dwudziesty łańcuch
kończy się przejściem do komendy 9 w obiegu 68; pierwsza granica wypada
w obiegu 69, przed decyzją trenera `006E1090` (pierwsze natywne losowanie
`006E12A5`). Odcinek `i` potwierdza 39 wykonań komendy 11 i 12 łańcuchów.
**G3 zamknięta dla komendy 11; G2 pozostaje otwarta.**

G2 ma potwierdzone okno pięciu minut w odcinku `j`. Zgadza się
55/55 obiegów, pełna znormalizowana arena 1 MiB, 42 364 losowania
w pętli i 110/110 próbek pierścienia. [Raport `j`](experiments/gates-live-20261106j-gate-check.json)
Odcinek `k` daje 23 powroty do zegara 1015, port kończy okres 990 i dochodzi do
oceny `006D26B0`, a migawka końcowa zgadza się w okresie, wyniku, zawodniku
meczu, trzech współczynnikach resetu i 40/40 rezerwach.
Po poprawkach odcinka `j` powtórzono **314/314 korpusów pętli** i
`make check`. Wcześniejszy pomiar pozostałej części core dał
141/141 ([raport](experiments/regression-nonloop-core-2026-11-06.json)).
[Odbiór G3](experiments/gates-live-20261106h-gate-check.json).

## G2 po wznowieniu i na końcu regulaminowego czasu (2026-11-06)

**Okno pięciu minut jest potwierdzone.** Odin odtwarza `j` od zegara
496 do 561 w okresie 990, bez kontrolowanego sufiksu. Zgadza się
55/55 obiegów, końcowa arena 1 MiB po normalizacji, 42 364 losowania
w pętli, 110/110 próbek pierścienia i 66/66 zdarzeń akcji. Wywołujący
odtwarza sześć losowań formatera i 18 podstawień szerokości po dziewiątym
obiegu. Do pętli wpięto wybór zawodnika do piłki bez adresata po
wykopie w obiegu 41 i wybór celu zagrania w prawo w obiegu 45.
W odcinku `k` zgadzają się 23 zwykłe powroty i 18 184 losowania,
w tym cztery z ostatniego obiegu. Port kończy
okres 990 i dochodzi do końcowej oceny zawodników `006D26B0`.
Oryginał pomija aktualizację bilansu dla meczu z klubem prowadzonym
przez człowieka. W fizycznej migawce zgadzają się okres, wynik,
zawodnik meczu, trzy współczynniki resetu i rezerwy 40/40 zawodników.
Ostatni powrót pętli nadal otwarty.
Regenerację 40 zawodników w przerwie podłączono do pętli i zweryfikowano
osobno na oryginalnym x86 w 480 przypadkach. **G2 pozostaje otwarta.**
Odcinek `halftime-edge` potwierdza przerwę (519 → 495, okres
495 → 990, status 4) i pierwszy obieg po wznowieniu (495 → 496).
Zgadza się końcowa arena 1 MiB po normalizacji, rejestr zdarzeń,
927 uporządkowanych losowań i 4/4 próbki pierścienia. Tablicę
identyfikatorów klubów powiązanych i dane formatera odczytano dwukrotnie
z tego samego procesu po pomiarze. Pełny przebieg 990 jednostek jest
zmierzony w odcinku `full-regulation`; pozostaje przejście obiegu 0
w obiegu 5 (`006F873D`). [Raport przerwy](experiments/gates-live-20261106-halftime-edge-gate-check.json)
[Szczegóły i odtwarzanie](LOOP-LIVE-G2-G3-2026-11-05.md#g2-po-wznowieniu-i-na-końcu-regulaminowego-czasu-2026-11-06)

## Weryfikacja pełnego profilu core (2026-11-05)

Pełny przebieg standardowego runnera po ostatnich zmianach: **454/455 PASS**
i jeden jednorazowy segfault kompilatora (`exit -11`, bez diagnostyki) na
`loop_choice_live_20261027_choice_step`; natychmiastowa powtórka przeszła
(**448 RNG, 0 różnic**), czyli **455/455 zielonych**. **314/314 korpusów pętli**
i `make check` — dziewięć pakietów. EXE `0c78e7da…` i `test.sav` bez zmian.
[Raport główny](experiments/regression-full-core-2026-11-05.json),
[powtórka](experiments/regression-recheck-choice-step-2026-11-05.json).
Serie live `gates-live-*` są poza `checks.json` (osobne narzędzie), a guards
mutacji nadal dotyczą tylko korpusów kontrolowanych.
**G3 zamknięta dla komendy 11. G2 pozostaje otwarta.**

## Pomiar live G2 i G3 (2026-11-05)

[Przebieg i odtwarzanie](LOOP-LIVE-G2-G3-2026-11-05.md). Z 55 kolejnych
zwykłych powrotów zarejestrowanych w CrossOver Odin porównuje próbki
**40 pełnych obiegów** i **31 801 losowań w tej samej kolejności**.
Pierwsza różnica jest na wejściu do obiegu 41, po czterech losowaniach
wywołującego na `006DB2E8`.
Nowy odcinek ma **55 powrotów live i 110 próbek kolejki**.
Potwierdza wywołanie formatera na `006D7DAF` oraz różnicę RNG
po pierwszym zgodnym obiegu Odina. Odtworzenie pobrania komentarzy
dało identyczne pierścienie w trzech oknach; pozostaje formater.

W pierwszym odcinku potwierdzono **10 pełnych łańcuchów komendy 11**.
Częściowy ślad drugiej połowy zawiera 32 takie akcje. Odin zgadza się
w nim przez **8 obiegów**, **7 015 losowań** i **3 pełne łańcuchy**.
W dziewiątym obiegu port kończy pionowy skan toru strzału.
Zatrzymuje się na `00703A83` przed rozstrzygnięciem strzału.
Ślad zawiera wejściową listę zdarzeń. Brakuje migawki końcowej.

W drugiej połowie `h` port zgadza się przez **69 kolejnych obiegów**
(zegar 496 → 571), **53 963 uporządkowane losowania** i **139/139 próbek
pierścienia komentarzy**. **G3 odebrana dla komendy 11.** W tym samym
przebiegu zgadza się **20/20 łańcuchów** z wynikiem, posiadaniem,
pozycją piłki i następną akcją. Pierwsza granica po tym odcinku to
decyzja trenera o zmianie na `006E1090`. Pierwszy dalszy odczyt RNG
oryginału jest na `006E12A5`.
W pierwszej połowie `i` przeniesiono gałąź po faulu. Zgadza się
10 pełnych obiegów i 12 łańcuchów przed tą samą granicą.
Z tekstu i metryk czcionki Odin wylicza **39/39 szerokości**.
Zgadza się stan RNG po pięciu przerwach i 216/216 bajtów kolejki
w każdej z nich. Pozostaje wpięcie harmonogramu wyświetlania.
[Odcinek h](experiments/gates-live-20261106h-gate-check.json),
[odcinek i](experiments/gates-live-20261106i-gate-check.json).

**G2 pozostaje otwarta.** Liczba obiegów i próbki kolejki spełniają próg.
Port sterowania porównał 77 wywołań funkcji okresu z pomiarem przerwy.
Pozostały pełna arena w ciągłym pomiarze, wpięcie wywołującego
oraz skutki przerwy i wznowienia w pętli.
Przeszło **314/314 regresji pętli**.

## 55 pełnych obiegów we wspólnym scenariuszu (2026-11-05)

[Zapis weryfikacji](LOOP-55-2026-11-05.md). Pętla
`006B98C0 → 007103E0 → 007109F0` kończy **55 z 55 obiegów bez resetu**
i bez zatrzymania na granicy. Izolowany oryginał i Odin mają
identyczną arenę 1 MiB, końcowy zegar 72 i **43 648 losowań w tej samej
kolejności**. Przeszło **314/314 regresji pętli**.
Czyste odtworzenie potwierdziło 2 422
plików surowych i 1 203 pochodnych.

**Punkty 3–4 domknięte dla wspólnego scenariusza kontrolowanego.**
**G2 pozostaje otwarta do porównania z ciągłym śladem live i odbioru
skutków okresów. G3 pozostaje otwarta do weryfikacji co najmniej 20
akcji jednej klasy przez wynik, posiadanie i następną akcję.**

## Stan 6, komendy 55 i 91 oraz 41 pełnych obiegów (2026-11-05)

[Porównanie z oryginałem](LOOP-STATE6-2026-11-05.md) obejmuje wybór i
wykonanie komendy 55 po wznowieniu, akcję komendy 91 przy własnej
bramce i korektę dopuszczalnej bazy oceny przy odbiorze. Z budżetem 41
obie wersje kończą **41 pełnych obiegów** z identyczną areną 1 MiB i
**32 020 zgodnymi losowaniami**. Próba z budżetem 55 ma **41 pełnych
obiegów z 42 podjętych** i **32 494 zgodne losowania**. Granicą jest
`00712EAF`, początek obliczania premii z pola zawodnika `0x95`.

Przeszło **300/300 regresji pętli**. Test oceny
kandydata sprawdził dodatkowo 73 728 wcześniejszych przypadków.
Punkty 3–4 i bramki G2/G3 pozostają otwarte. Wynik pochodzi z
kontrolowanego replayu prywatnego.

## Wznowienie zdarzenia 6 w 33. obiegu (2026-11-05)

[Porównanie z oryginałem](LOOP-RESTART6-2026-11-05.md) obejmuje wybór gałęzi,
rozstawienie obu drużyn, wybór wykonawcy i powrót do kolejki zawodników.
Na wejściu do dispatchera `00710AAF` cała arena 1 MiB i **25 253 losowania**
są zgodne. Wykonano **32 pełne obiegi z 33 podjętych przy budżecie 55**.
W 33. obiegu zegar dochodzi do 48, a pierwszy zawodnik trafia do gałęzi
stanu 6 (`00710E14`). Następny krok obejmuje wybór z selektorem 55
na `00710F21` i wykonanie komendy 55 na `00710F81`.

**293/293 regresji pętli przeszło**. Czyste odtworzenie
potwierdziło 2254 plików surowych i
1119 pochodnych. Punkty 3–4 i bramki G2/G3
pozostają otwarte. Dowód dotyczy kontrolowanego replayu prywatnego.

## Zdarzenie po interwencji i32 pełne obiegi — 2026-11-04, wariant kontrolowany

[Zakres i dowody](LOOP-CARRIER-PHASE-2026-11-04.md): podłączono wybór wykonawcy
kind6, rzeczywisty komentarz1F79 oraz pełny powrót z obsługi interwencji.
**32 pełne /33 podjęte /55 żądanych**, arena1 MiB i **24780 RNG bez różnic**.
Osobny budżet32 kończy się bez granicy, z24760 RNG. Poprzedni wynik
obejmował31 pełnych obiegów. Pięć punktów ma identyczne powtórzenia
i neutralny obserwator. **289/289 regresji pętli PASS**, przekłamania114/116/125/116/117
wykryte; nieaktywne deskryptory2/2/2/2/2 osobno.
Archiwum1713 plików /216 etykiet, rejestr432 kontroli;
czyste odtworzenie2222 surowych /1103 pochodnych, ochrona lokalnych różnic PASS.
Następna granica: **006C6297** w33. obiegu — gałąź taktyczna wznowienia
zdarzenia6, przed zegarem, energią i kondycją. Komenda45 omija006BB8D0;
nie przypisano tej ścieżce niewykonanego rozpoczęcia fazy.
Bez nowych odczytów live ani zmian chronionych plików i wejścia.
**Punkty3–4 i G2/G3 otwarte.** Obiegi roota nie są liczbą akcji G3.

## Stan13 i zdarzenie po interwencji — 2026-11-04, wariant kontrolowany

[Zakres i dowody](LOOP-CARRIER-PRIOR-2026-11-04.md): podłączono test roli
posiadacza i RNG20, pełną interwencję dla komendy45, zastosowanie jej wyniku,
komentarz1FEA oraz wybór dalszego zdarzenia. Naprawiono odczyt właściwego
signed wyjścia1 przy wyborze dodatkowego komentarza.
**31 pełnych /32 podjęte /55 żądanych**, arena1 MiB i **24755 RNG bez różnic**.
Pięć punktów ma identyczne powtórzenia i neutralny obserwator.
**284/284 regresji pętli PASS**, przekłamania115/115/110/112/116 wykryte;
nieaktywne deskryptory2/2/2/2/2 osobno. Archiwum1673 plików /211 etykiet,
rejestr427 kontroli; czyste odtworzenie2182 surowych /1083 pochodnych,
ochrona lokalnych różnic PASS. Następna granica: **006F17C2** w32. obiegu,
przed dalszą obsługą zdarzenia i przygotowaniem fazy. Flaga1, float1.5,
przygotowany kod1F79, dodatkowy kod−1, event8EB2=6. Kod1F79 nie jest
jeszcze wyemitowany. Bez nowych odczytów live ani zmian chronionych plików
i wejścia. **Punkty3–4 i G2/G3 otwarte.** Liczba pełnych obiegów nadal31.

## Pełny powrót ze starcia i31 obiegów — 2026-11-04, wariant kontrolowany

[Zakres i dowody](LOOP-CARRIER-RETURN-2026-11-04.md): podłączono skutki próby
przeciwnika, komentarz1F62, przejęcie i rozstawienie piłki, busy, końcowe
premie oraz pełny powrót do callera. **31 pełnych /32 podjęte /55 żądanych**,
arena1 MiB i **24740 RNG bez różnic**. Osobny budżet30 kończy się w całości
bez granicy, z23074 RNG. Poprzedni wynik obejmował29 pełnych obiegów.
Siedem punktów ma identyczne powtórzenia i neutralny obserwator.
**279/279 regresji pętli PASS**, przekłamania106/109/110/111/112/103/113 wykryte;
nieaktywne deskryptory2/2/2/2/2/2/2 osobno. Archiwum1633 plików /206 etykiet,
rejestr422 kontroli; czyste odtworzenie2142 surowych /1063 pochodnych,
ochrona lokalnych różnic PASS. Następna granica: **006F0EA9** w32. obiegu,
dla posiadacza z poprzednim stanem13 i wybranym przeciwnikiem; test roli
oraz warunkowe RNG20 pozostają do połączenia.
Bez nowych odczytów live ani zmian wejścia, EXE, zapisu i tablicy RNG.
**Punkty3–4 i G2/G3 otwarte.** Obiegi roota nie są liczbą akcji G3.

## Starcie po wyborze przeciwnika — 2026-11-04, wariant kontrolowany

[Zakres i dowody](LOOP-CARRIER-PAIR-2026-11-04.md): podłączono rzeczywistą
ocenę ryzyka pary006CFE10, komentarz1F4D oraz pełne rozstrzygnięcie kierunku
006CFC60/006E9820 dla komendy19. WynikAL=0, inicjalizowane wyjście1=0,
flaga30=0. **29 pełnych /30 podjętych /55 żądanych**, arena1 MiB i
**22875 RNG bez różnic**; poprzednia granica kończyła się na22861 RNG.
Trzy punkty mają identyczne powtórzenia i neutralny obserwator.
**272/272 regresji pętli PASS**, przekłamania102/103/103 wykryte;
nieaktywne deskryptory2/2/2 osobno. Archiwum1577 plików /199 etykiet,
rejestr415 kontroli; czyste odtworzenie2086 surowych /1035 pochodnych,
ochrona lokalnych różnic PASS. Następna granica: **006F131F**, przed dalszym
powrotem do callera i zapisami skutków akcji przeciwnika.
Bez nowych odczytów live ani zmian wejścia, EXE, zapisu i tablicy RNG.
**Punkty3–4 i G2/G3 otwarte.** Liczba pełnych obiegów nadal wynosi29.

## Powrót posiadacza po komentarzu — 2026-11-04, wariant kontrolowany

[Zakres i dowody](LOOP-NOTICE-CARRIER-2026-11-04.md): podłączono kontynuację
po00713AD2, akcję17 bez przeciwnika i wybór przeciwnika w kolejnej akcji18.
Naprawiono brak wyzerowania match+1A7 po powrocie dispatchera oraz podłączono
istniejącą klasyfikację relacji zawodników z surowych rekordów.
**29 pełnych /30 podjętych /55 żądanych**, arena1 MiB i **22861 RNG bez różnic**.
Wybrany przeciwnik20007324, wynik110, komenda19; wynik posiadacza44/akcja18.
Trzy punkty mają identyczne powtórzenia i neutralny obserwator.
**269/269 regresji pętli PASS**, przekłamania94/92/101 wykryte;
nieaktywne deskryptory2/2/2 osobno. Archiwum1553 plików /196 etykiet,
rejestr412 kontroli; czyste odtworzenie2062 surowych /1023 pochodnych,
ochrona lokalnych różnic PASS. Następna granica: **006F0E5D**, przed wywołaniem
starcia/ryzyka006CFE10 na006F0E75 dla wybranego przeciwnika.
Bez nowych odczytów live ani zmian wejścia, EXE, zapisu i tablicy RNG.
**Punkty3–4 i G2/G3 otwarte.** Liczba obiegów roota nie jest liczbą akcji G3.

## Przyjęcie po pominięciu pierwszego kierunku — 2026-11-04, wariant kontrolowany

[Zakres i dowody](LOOP-RECEIVE-SKIP-2026-11-04.md): podłączono drugi call
006CFC60 po pierwszym niezerowym RNG5, pełny wynik i powrót do wspólnych
modułów przyjęcia. Naprawiono brak wspólnego końca odzyskania piłki po
zagnieżdżonym ruchu, w tym rzeczywisty RNG0. Podłączono komentarz1F44 i bonus25.
**28 pełnych /29 podjętych /55 żądanych**, arena1 MiB i **22181 RNG bez różnic**.
Cztery punkty mają identyczne powtórzenia i neutralny obserwator.
**266/266 regresji pętli PASS**, przekłamania87/85/92/88 wykryte;
nieaktywne deskryptory2/2/2/2 osobno. Archiwum1529 plików /193 etykiet,
rejestr409 kontroli; czyste odtworzenie2038 surowych /1011 pochodnych,
ochrona lokalnych różnic PASS. Następna granica: **00713AD2**, po komentarzu
i bonusie, przed dalszą decyzją ruchu posiadacza. Bez nowych odczytów live
ani zmian wejścia, EXE, zapisu i tablicy RNG. **Punkty3–4 i G2/G3 otwarte.**

## Wznowienie(2,3) i zagnieżdżony ruch — 2026-11-04, wariant kontrolowany

[Zakres i dowody](LOOP-RESTART7-MID-2026-11-04.md): odebrano poprzednie
połączenie ustawienia piłki (259/259 regresji), podłączono layout wznowienia7
z piłką(2,3), wybór wykonawcy i zagnieżdżone007103E0. Naprawiono powrót z
wewnętrznego position_chain, który zapisywał stan w zewnętrznym zawodniku.
**28 pełnych /29 podjętych /55 żądanych**, arena1 MiB i **21992 RNG bez różnic**.
Trzy nowe punkty mają identyczne powtórzenia i neutralny obserwator.
**262/262 regresji pętli PASS**, przekłamania82/81/83 wykryte;
nieaktywne deskryptory2/2/2 osobno. Archiwum1497 plików /189 etykiet,
rejestr405 kontroli; czyste odtworzenie2006 surowych /995 pochodnych,
ochrona lokalnych różnic PASS. Następna granica: **006F7A8F**, dalsza gałąź
przyjęcia po niezerowym pierwszym RNG5 i wyzerowaniu frame54.
Bez nowych pomiarów live i zmian wejścia, EXE, zapisu oraz tablicy RNG.
**Punkty3–4 i G2/G3 pozostają otwarte.**

## Dwadzieścia cztery pełne obiegi i kierunek komendy33 — 2026-10-30, wariant kontrolowany

[Zakres i dowody](LOOP-RARE-DIRECTION-2026-10-30.md): połączono osiągnięte
ramię006FCF2C z pozycji(2,5), rzeczywisty call kierunku0070EE2E, jego pełny
moduł, komentarz starcia1F62 i przejęcie piłki z cooldown=-95.
**24 pełne /25 podjętych /55 żądanych**, arena1 MiB i **18850 RNG bez różnic**.
Cztery punkty: powtórzenia identyczne i neutralny obserwator.
**255/255 regresji pętli PASS**, przekłamania74/73/80/75 wykryte;
nieaktywne deskryptory2/2/2/2 osobno. Archiwum1441 plików /182 etykiet,
rejestr398 kontroli; czyste odtworzenie1950 surowych /967 pochodnych,
ochrona lokalnych różnic PASS. Następna granica: **0070FC0A**, dalsze progi
wyniku starcia i osiągnięta droga do006CD770. Bez nowych pomiarów live ani
zmian wejścia, EXE, zapisu i tablicy RNG. **Punkty3–4 i G2/G3 otwarte.**

## Dwadzieścia trzy pełne obiegi po komendzie55 — 2026-10-30, wariant kontrolowany

[Zakres i dowody](LOOP-STATE7-ACTION-2026-10-30.md): połączono dispatch stanu7,
selektor55, rzeczywiste argumenty komendy, jej osobny ranking i flagę pominięcia
ponownego wyboru celu. Dalej komentarz1F7D, faza/czas piłki, skan w trybie4
oraz istniejące arrival/parent. **23 pełne /24 podjęte /55 żądanych**,
arena1 MiB i **18089 RNG bez różnic**. Pięć punktów kontrolnych ma identyczne
powtórzenia i neutralność obserwatora. **251/251 regresji pętli PASS**;
przekłamania68/70/78/81/75 wykryte, po dwa nieaktywne deskryptory osobno.
Archiwum1409 surowych plików /178 etykiet, rejestr394 kontroli;
czyste odtworzenie1918 surowych /951 pochodnych i ochrona lokalnych różnic PASS.
Następna granica: **006FCF2C**, komenda60 poza obsługiwanymi strefami
bramkowymi i odzyskania piłki, w częściowym24. obiegu. Bez nowych pomiarów
live i zmian wejścia, EXE, zapisu oraz tablicy RNG. **Punkty3–4 i G2/G3 otwarte.**

## Wykonawca wznowienia i powrót do dispatchera — 2026-10-30, wariant kontrolowany

[Zakres i dowody](LOOP-RESTART7-TAKER-2026-10-30.md): połączono osiągniętą gałąź
selektora kind7, wybór wykonawcy, ruch do piłki, ustawienie posiadacza, kierunku
i czasu200. **21 pełnych /22 podjęte /55 żądanych**, arena1 MiB i **16247 RNG
bez różnic**. Dwudziesty drugi call przechodzi już zegar, energię i kondycję,
lecz zatrzymuje się w dispatcherze stanu7. Dwa nowe warianty: identyczne
powtórzenia i neutralność obserwatora. **246/246 regresji pętli PASS**;
przekłamania62/63 wykryte, po dwa nieaktywne deskryptory osobno.
Archiwum1369 surowych plików /173 etykiety, rejestr389 kontroli;
czyste odtworzenie1878 surowych /931 pochodnych i ochrona lokalnych różnic PASS.
Następna granica: **00710AAF →00710D64**, wybór akcji
**006C6A30(selector55)** z callera00710DAA. Bez nowych pomiarów live i zmian
wejścia, EXE, zapisu oraz tablicy RNG. **Punkty3–4 i G2/G3 pozostają otwarte.**

## Dwadzieścia jeden pełnych obiegów i ustawienie wznowienia — 2026-10-30, wariant kontrolowany

[Zakres i dowody](LOOP-RESTART7-CONTINUATION-2026-10-30.md): domknięto zapisF582=0
oraz powrót po stanie7, uzupełniono relokację indexed FLD006CF257 z tablicy
00A15E44 i podłączono właściwy dispatch wznowienia po bramce score/commentary.
Przygotowanie006C4820 wykorzystuje surowe gridy, rzeczywistą kolejność ruchów,
przeliczanie linii i zerowanie busy. **21 pełnych /22 podjęte /55 żądanych**,
arena1 MiB i **15847 RNG bez różnic**. Dwudziesty drugi call zatrzymuje się przed
zegarem/energią/kondycją; trzy nowe punkty powtórzone na końcowych źródłach.
**244/244 regresji pętli PASS**, przekłamania56/57/62 wykryte; po dwa
nieaktywne deskryptory osobno. Archiwum1353 surowe pliki /171 etykiet,
rejestr387 kontroli; czyste odtworzenie1862 surowych /923 pochodnych,
ochrona lokalnych różnic PASS. Następna granica: **006C49DF →
006CEB90(side0, kind7, NULL)**, wybór wykonawcy wznowienia. Bez nowych pomiarów
live ani zmian wejścia, EXE, zapisu i tablicy RNG. **Punkty3–4 i G2/G3 otwarte.**

## Dwadzieścia pełnych obiegów i przejście do stanu7 — 2026-10-30, wariant kontrolowany

[Zakres i dowody](LOOP-PHASE255-CONTINUATION-2026-10-30.md): połączono przejęcieNULL
w fazie4 bez flagi czystego toru, decyzję2 przy fazie255, komendę62 bramkarza,
pełny lookup zwykłego callera006FA250 oraz komentarz1F78 i skutki stanu7.
**20 pełnych /21 podjętych /55 żądanych**, arena1 MiB i **15834 RNG bez
różnic** do006FA482, przed ostatnim zapisem zerującymF582. Siedem nowych
punktów powtórzonych na końcowych źródłach. **241/241 regresji pętli PASS**;
przekłamania54/103/51/59/56/61/56 wykryte. Nieaktywne deskryptory są wykazane osobno.
Archiwum1329 surowych plików /168 etykiet, rejestr384 kontroli;
czyste odtworzenie1838 surowych /911 pochodnych, ochrona lokalnych różnic PASS.
Kolejny krok: ostatni zapis/return stanu7 i uzupełnienie relokacji instrukcji
006CF257 odczytującej tablicę00A15E44. **Brak potwierdzenia zgodności po006FA482.**
Bez nowych odczytów live ani zmian wejścia, EXE, zapisu i tablicy RNG.
**Punkty3–4 i G2/G3 pozostają otwarte**;20 rootów nie dowodzi20 akcji tej samej klasy.

## Siedemnaście pełnych obiegów po włączeniu0070EC80 — 2026-10-30, wariant kontrolowany

[Zakres i dowody](LOOP-DRIBBLE-CONTINUATION-2026-10-30.md): połączono decyzję2,
prefiks i pełny selektor kind16, NULL/komentarz1F40, wspólne ryzyko dwóch
graczy, osiągnięty wynik starcia/216D oraz bonus rankingu00712EAF.
**17 pełnych /18 podjętych /55 żądanych**, arena1 MiB i **13659 RNG bez
różnic**. Dziewięć nowych punktów powtórzonych na końcowych źródłach.
**234/234 regresji pętli PASS**; wspólny moduł wyniku starcia:24576 przypadków,
469 przekłamań odrzuconych. Próby pętli49/52/58/55/58/59/96/97/53 wykryte;
nieaktywne zakresy i nieobserwowalny na tej ścieżce wpływ aux2D są jawnie
wydzielone. Archiwum1273 surowych plików /161 etykiet, rejestr377 kontroli;
czyste odtworzenie1782 surowych /883 pochodnych, ochrona lokalnych różnic PASS.
Następna granica: **006F979B, NULL/faza4/frame40=0**, odmienna od wcześniejszej
ścieżki216E. Alternatywny call kierunku0070EE2E pozostaje granicą przed
niezmierzonym outputem frame28. Bez nowych odczytów live i zmian wejścia,
EXE, zapisu ani tablicy RNG. **Punkty3–4 i G2/G3 pozostają otwarte.**

## Czternaście pełnych obiegów po komendzie91 — 2026-10-29, wariant kontrolowany

[Zakres i dowody](LOOP-BACKWARD-PHASE4-CONTINUATION-2026-10-29.md): połączono
osiągniętą gałąź strony1/fazy4 z callera00711F33, cztery RNG celu, komendę91,
ranking ze wspólnej tablicy91/92, komentarz1F6F i dalszy ruch piłki.
**14 pełnych /15 podjętych /55 żądanych**, arena1 MiB oraz **11488 RNG bez
różnic**. Dwa nowe punkty powtórzone na końcowych źródłach.
**225/225 regresji PASS**, przekłamania52/52 i103/103 wykryte; po jednym
nieaktywnym zakresie osobno. Archiwum1201 surowych plików /152 etykiety,
rejestr368 kontroli; czyste odtworzenie1710/847. Następna granica:
**00713769, decyzja2 dispatchera**. Bez nowych odczytów live i zmian
wejścia/EXE/zapisu/RNG. **Punkty3–4 i G2/G3 pozostają otwarte.**

## Dwanaście pełnych obiegów po kolejnym odbiorze — 2026-10-29, wariant kontrolowany

[Zakres i dowody](LOOP-RECEIVE-SECOND-CONTINUATION-2026-10-29.md): połączono
rzeczywisty ABI i wykonanie drugiego006CFC60 (9/23 w odwróconej kolejności),
wygrane przejęcie fazy4 z1F5D, cel strony0 i akceptację92 oraz swobodne
przejęcie z216E. **12 pełnych /13 podjętych /55 żądanych**, arena1 MiB
oraz **10043 RNG bez różnic**. Osiem nowych punktów powtórzonych na końcowych
źródłach. **223/223 regresji PASS**, przekłamania48/52/49/41/49/46/51/43
wykryte w całości; po jednym nieaktywnym zakresie osobno. Archiwum1185
surowych plików /150 etykiet, rejestr366 kontroli; czyste odtworzenie1694/839.
Nowe **006FA490**: caller00711F33, slot22, strona1, pozycja(5,9), kąt210,
faza4, argumenty(4,0). Wymaga innej gałęzi celu niż właśnie połączona
strona0/caller007137AC. Bez nowych odczytów live ani zmian wejścia/EXE/zapisu/RNG.
**Punkty3–4 i G2/G3 pozostają otwarte.**

## Ósmy pełny obieg i kolejny odbiór piłki — 2026-10-29, wariant kontrolowany

[Zakres i dowody](LOOP-CARRIER15-CONTINUATION-2026-10-29.md): połączono
współczynnik/bramkę selektora15, odrzucenie obu rzeczywistych kandydatów
(slot28 i30), NULL i istniejący wynik ruchu. Siódmy i ósmy obieg zakończone.
Dalsza bramka odbioru w polu bramkowym także połączona. **8 pełnych /9 podjętych
/55 żądanych**, arena1 MiB i **6619 RNG bez różnic**. Nowa granica **006F7AAD**:
drugie wywołanie006CFC60 w dziewiątym obiegu, odwrócona kolejność uczestników
9/23; argumenty i inicjalizacja wyjść wymagają osobnego adaptera.
**215/215 regresji PASS**, przekłamania41/45/41/45/46 wykryte w całości;
nieaktywne przypadki osobno2/2/2/1/1. Archiwum1121 surowych plików /142 etykiety,
rejestr358 kontroli; czyste odtworzenie1630/807. Bez nowego live ani zmiany
wejścia/EXE/zapisu/RNG.
Zaakceptowany kandydat15 nadal kończy się granicą006C8DE5.
**Punkty3–4 i G2/G3 pozostają otwarte.**

## Szósty pełny obieg po ruchu z piłką — 2026-10-29, wariant kontrolowany

[Zakres i dowody](LOOP-CARRIER17-CONTINUATION-2026-10-29.md): połączono
współczynnik i bramkę kandydata17, rzeczywisty powrót selektora z NULL,
komentarz20D2, powrót całego ruchu do roota oraz jego losowanie zależne od akcji.
**6 pełnych /7 podjętych /55 żądanych**, zgodność areny1 MiB i **5140 RNG**.
Naprawiono kierunek ograniczenia przyrostu19C oraz zbyt wczesną publikację
pozycji piłki przed reakcjami (kąt zawodnika22:303 zamiast348).
**210/210 regresji PASS**, testy przekłamań44/48/43/41/39/37 PASS; po dwa
nieaktywne przypadki osobno. Archiwum1081 surowych plików /137 etykiet,
rejestr353 kontroli; czyste odtworzenie1590/787. Bez nowego live ani zmiany
wejścia/EXE/zapisu/RNG.
Następna granica to **006C8964 w siódmym obiegu: inny caller, komenda15,
kandydat2000785E (slot28)**. Nie dziedziczy zakończonego zakresu17.
**Punkty3–4 i G2/G3 nadal otwarte.**

## Caller i ranking ruchu z piłką — 2026-10-29, wariant kontrolowany

[Zakres i dowody](LOOP-CARRIER17-2026-10-29.md): połączono caller od00713A8E,
rzeczywiste argumenty komendy17 oraz ranking z atrybutu13C (wynik126).
Zgodność całej areny i RNG do pierwszego dopuszczonego kandydata
**006C8964 po4376 RNG**. Nadal **5 pełnych /6 podjętych /55 żądanych**;
szósty obieg częściowy. **204/204 regresji PASS**, aktywne przekłamania35/39/36
wykryte w całości, po dwa nieaktywne przypadki oddzielnie. Archiwum1033
surowych plików /131 etykiet, czyste odtworzenie1542/763. Bez nowego live
ani zmiany wejścia. Następne: współczynnik i dopuszczenie kandydata od006C8964,
dalszy wybór celu i wynik ruchu, powrót do callera/roota. **Punkty3–4 oraz
G2/G3 pozostają otwarte.** Dodatkowe powtórzenie dwóch wcześniejszych
checkpointów w CrossOver nie wykonało się z powodu limitu automatycznego
przeglądu uprawnień; ich korpusy przeszły świeżą regresję.

## Zerowy wynik i cel ruchu z piłką — 2026-10-29, wariant kontrolowany

[Zakres i dowody](LOOP-SCORE-ZERO-2026-10-29.md): usunięto osiągniętą granicę
0071272C, połączono wynik `13³+1000`, właściwy powrót do dispatchera oraz
wyznaczenie celu i obrót zawodnika. Zgodność do **00713A8E po4372 RNG**;
rzeczywisty ograniczony cel(0,0), cała arena i uporządkowany RNG bez różnic.
Nadal **5 pełnych /6 podjętych /55 żądanych**: szósty obieg pozostaje częściowy.
**201/201 regresji PASS**, testy przekłamań87/87/87/89 PASS. Archiwum1009
surowych plików /128 etykiet; czyste odtworzenie1518/751. Nie ma nowego wejścia
live ani nowych późniejszych odczytów — wykorzystano ten sam jawny wariant
kontrolowany. Następne: caller od00713A8E i dalszy ruch z piłką (osiągana
komenda17, podczas gdy dotychczasowy scorer obejmuje15). **Punkty3–4 oraz
G2/G3 pozostają otwarte.**

## Piąty pełny obieg po autach — 2026-10-29, wariant kontrolowany

[Zakres i dowody](LOOP-COMMAND54-2026-10-29.md): komenda54 po wyborze adresata
jest połączona z akceptacją, rankingiem, komentarzem1F7B, lotem piłki i powrotem
do dispatchera. **5 pełnych /6 podjętych /55 żądanych** wywołań roota w jednej
ciągłej pętli, zgodność do **0071272C po4361 RNG**. Szósty obieg zatrzymuje się
na gałęzi zerowego wyniku bramki punktowej. Naprawiono nadmiarowe losowanie
w komendzie54 i czas lotu2→3; usunięto obserwację niezainicjalizowanego jeszcze
lokalnego WORD+AA na nowej granicy. Pełna arena, RNG i zainicjalizowane ABI
zgodne. **197/197 regresji PASS**, testy przekłamań38/40/26/27/83 PASS.
Archiwum977 surowych plików /124 etykiety; czyste odtworzenie1486/735.
To nadal jawny wariant starszego held roota z późniejszymi odczytami danych,
bez nowego pomiaru live. Następne: gałąź0071272C i kolejne faktycznie osiągnięte
granice. **Punkty3–4 i G2/G3 pozostają otwarte.**

## Aut wraca do pętli i wybiera adresata — 2026-10-29, wariant kontrolowany

[Zakres i dowody](LOOP-RESTART-THROWIN-2026-10-29.md): wybór komentarza,
pełny osiągnięty aut006C4290, powrót do głównej pętli i rzeczywisty wybór
adresata006C6A30 w stanie2 są połączone. Zgodność do **00710BD1 po 3451 RNG**:
wykonawca slot6, adresat slot7, cel(6,7), komenda54. Pełna arena1 MiB i RNG
zgodne; **192/192 regresji PASS**, testy przekłamań22/24/24/25/28 PASS.
Nadal **4 pełne / 5 podjętych / 55 żądanych**: piąty obieg jest częściowy,
choć aut już wraca do callera i zegar przechodzi6→7. To jawny wariant starszego
wejścia z późniejszymi odczytami kalendarza, klubów i ID; nie nowy pomiar live.
Archiwum937 surowych plików /119 etykiet, rejestr335 kontroli; czyste odtworzenie1446/715. Następne:
caller00710BD1→00710C4F i wykonanie komendy54 przez006FA250. Wybrany dodatkowy
komentarz nadal ma granicę006C68D1. **Punkty 3–4 i G2/G3 pozostają otwarte.**

## Helper klubu wraca do wznowienia — 2026-10-29, wariant kontrolowany

[Zakres i dowody](LOOP-RESTART-CLUB-2026-10-29.md): osiągnięty przebieg
`0069EB50` połączony z surowym kontekstem klubu, ligi i finansów. Rzeczywiste
`00544820`, `0053B900` i `005A0590` wykonują się w prywatnym oryginale;
port zwraca ten sam wynik0 w **006C66A3 po 3005 RNG**. Ocena6769 nie przechodzi
signed progu3000, więc saldo nie jest dereferencjonowane. **187/187 regresji
PASS**, testy przekłamań20/20. Nadal **4 pełne / 5 podjętych / 55 żądanych**;
nie przybył obieg ani pomiar live. To jawny wariant starszego roota z późniejszymi
odczytami kalendarza i klubów. Archiwum890/113; czyste odtworzenie siedmiu
archiwów1399/692. Kolejne: dalszy wybór komentarza od006C66A3, brakujące ID
klubów i wznowienie006C4290. **Punkty 3–4 oraz G2/G3 pozostają otwarte.**

## Bramki menedżera i wybór komentarza — 2026-10-29, wariant kontrolowany

[Zakres i dowody](LOOP-CALENDAR-COMPOSITE-2026-10-29.md): połączono rzeczywisty
`notify_manager_flag`, obie osiągnięte bramki menedżera oraz dalszą pętlę
strategii. Kontynuacja dochodzi do **006C668E po 3005 RNG**; arena i kolejność
losowań zgodne. To jawny wariant kontrolowany: wcześniejsze wejście
`loop-restart-live-20261028c` plus późniejszy stabilny odczyt wiersza kalendarza.
**Nie jest nowym pomiarem live. Nadal 4 pełne / 5 podjętych / 55 żądanych.**
Regresja **186/186 PASS**, testy przekłamań **15/15, 19/19 i 15/15**.
Archiwum pętli: 875 surowych plików / 111 etykiet; siedem archiwów odtwarza
1384 surowe i 685 pochodnych plików identycznie. Następna granica: kontekst
klubu/rozgrywek dla `0069EB50`, najpierw zależności `00544820`, potem dalsze
wznowienie i `006C4290`. **Punkty 3–4 oraz G2/G3 pozostają otwarte.**

## Obie oceny nastawienia i bramka menedżera — 2026-10-29, praca trwa

[Dowody i zakres](LOOP-RESTART-COACH-2026-10-29.md): drugie22 ratingi i sumy
**8190/5900 zgodne**, relacje005408C0→0053D980 połączone na surowym grafie.
Korekta menedżera zgodna (1.0→0.9333333333333333), obie oceny wracają
zAL=2/4 do wznowienia. Dalsza pętla dochodzi do **006C5985 po3000 RNG**.
Nadal **4 pełne /5 podjętych /55 żądanych**. Nowy oracle relacji4096/0,
wcześniejsze63360 ratingów PASS; **183/183 regresji pętli PASS**.
Archiwum844/107, czyste odtworzenie siedmiu archiwów1353/670.
Brakujący historyczny rekord: flaga005FD210,index15 z16. Późniejszy stabilny
odczyt flagi0 zachowano oddzielnie; nie udaje jednoczesnego odczytu starego
roota. Kolektor nowego wejścia obsługuje `--restart-calendar` (pełne wiersze).
Następne: kalendarz przy wejściu, notify_manager_flag i reszta wznowienia.
**Punkty3–4 i G2/G3 nadal otwarte.**

## Powrót pierwszej oceny i druga drużyna — 2026-10-29, praca trwa

[Połączenia i dowody](LOOP-RESTART-TACTICAL-2026-10-29.md): współczynnik
nastawienia **0.7509405371512177 zgodny bit po bicie**, rzeczywiste006CBBB0,
powrót pierwszej osiągniętej gałęzi006DF460 do006C56C6 zAL=2 i przejście
callera do drugiej drużyny. Rzeczywiste argumenty jej006E86D0 zgodne.
Nadal **4 pełne /5 podjętych /55 żądanych,2999 RNG** — brak nowego pełnego
obiegu i nowego pomiaru live. **176/176 regresji PASS**, guards19/19,13/13,
9/9,16/16; zakres drugiej drużyny jest niezależnie sprawdzony. Archiwum788/100,
czyste odtworzenie1296/642. Kolejna zależność: relacja trenera i obcych
zawodników005408C0→0053D980 na już przechwyconym grafie. Nie zamknięto innych
gałęzi006DF460 ani całego wznowienia. **Punkty3–4 i G2/G3 nadal otwarte.**

## Agregacja ratingu i kontekst wyniku — 2026-10-29, praca trwa

[Połączenie i dowody](LOOP-RESTART-AGGREGATE-2026-10-29.md): rating006E86D0
pracuje już w callerze006DF460 na rzeczywistym grafie z wejścia meczu.
**22 wyniki zawodników i sumy5431/7340 zgodne**, następnie istniejący
score context006CE310: pięć wyjść i AL zgodne. Nowa granica **006DF5C4
po2999 RNG**, arena1 MiB bez różnic. Nadal **4 pełne /5 podjętych /55 żądanych**;
nie zwiększono liczby pełnych obiegów ani nie wykonano nowego pomiaru live.
Naprawiono odtwarzanie globali ratingu w prywatnym obrazie EXE i dodano
jawny grafRAT1. **171/171 regresji PASS,62/62 przekłamań wykrytych**;
odtworzenie1256/622 zgodne, archiwum748/95. Następny odcinek: dalsza
arytmetyka006DF460 i powrót do wznowienia. Międzynarodowa relacja oraz
alternatywne ścieżki nadal mają jawne granice. **Punkty3–4 i G2/G3 otwarte.**

## Nowe wejście live i akcja11 — 2026-10-28, praca trwa

[Pomiar, zmiany i dowody](LOOP-LIVE-ACTION11-2026-10-28.md): rzeczywiste wejście
HSV–Man Utd i zmierzony prefiks394 RNG zgodne z portem. Prywatna ciągła próba
z tego wejścia: **4 pełne /5 podjętych /55 żądanych**, **2999 RNG do006E86D0**,
cała arena1 MiB i ABI bez różnic. Budżet4 wraca normalnie po2994 RNG.
Połączono akcję11, jej ranking/koszt/wiadomości/lot/skan, odbiór fazy1,
wiadomości podania31 w niezerowej fazie i aut po odbiciu piłki.
**169/169 regresji PASS;14/14 przekłamań wykrytych**, jeden nieaktywny znacznik
zakresu raportowany osobno. Archiwum732/93, czyste odtworzenie1240/614.
Seed i pełniejszy graf ratingu są już zmierzone; następne: typowane relokacje
oraz agregacja006E86D0→006DF59D. Historyczny syntetycznyV3 nadal11/12/55;
nie jest wynikiem nowego pomiaru. **Punkty3–4 i G2/G3 nadal otwarte.**

## Wejście oceny nastawienia — 2026-10-28, praca trwa

[Dowody i zakres](LOOP-RESTART-RATING-2026-10-28.md): port przeszedł przez
początek `006DF460` do **`006E86D0` po8439 RNG**. Ratingi klubów i pięć
argumentów helpera zawodnika zgodne z oryginałem; arena1 MiB bez różnic.
**11 pełnych /12 podjętych /55 żądanych**, bez zwiększenia pełnych obiegów.
159/159 regresji PASS,17/17 przekłamań wykrytych. Archiwum654 pliki/83 etykiety;
odtworzenie1161 surowych/575 pochodnych zgodne. Wykorzystano wyłącznie już
przechwycone bajty read-only i jawny layout zależności. Kolektor brakującego
grafu ratingu jest podłączony do przyszłego pomiaru wejścia/pauzy; przygotowanie
nowego meczu trwa. To nadal kontrolowany wariant syntetycznyV3.
**Punkty3–4 i G2/G3 nadal otwarte.**

Samodzielny helper `006E86D0`: **63 360 przypadków/0 różnic**, rzeczywiste
helpery relacji/trenera w oracle, neutralny obserwator, powtórzony korpus,
6/6 przekłamań wykrytych. Domena obejmuje równość klubu/kraju/narodowości i
brak partnera; dalszy lookup narodowości jawnie odrzucony. Integracja z pętlą
czeka na pełny surowy kontekst. [Dowody](LOOP-RESTART-RATING-2026-10-28.md#samodzielny-port-ratingu-zawodnika).
Świeża regresja159/159; odtworzenie sześciu archiwów1162/575 zgodne.

## Akcja92, odbiór fazy2/3 i wznowienie — 2026-10-28, praca trwa

[Nowe połączenia i dowody](LOOP-PHASE4-2026-10-28.md): **11 pełnych /12 podjętych
/55 żądanych** wywołań bez resetu. Oryginalny x86 i Odin są zgodne przez
**8439 RNG do `006DF460`**, z całą areną1 MiB i zainicjalizowanym ABI.
Osobny budżet11 kończy się normalnie po8428 RNG. Połączono pełną akcję92,
odbiór fazy2/3, aut boczny, upływ czasu, wybór zdarzenia przed zegarem,
nieudane próby zdarzenia oraz początek przygotowania wznowienia. Naprawiono
kontynuowanie dispatchera po terminalnym wyniku selektora. Następna zależność:
ocena nastawienia `006DF460 → 006E86D0`, graf drużyny/klubów/menedżera.
**158/158 regresji pętli PASS**; guards13/13,13/13,11/11,26/26,9/9.
Archiwum646 plików/82 etykiety; odtworzenie1153 surowych/571 pochodnych zgodne.
To kontrolowane rozszerzenie syntetyczne V3; brak nowego wejścia root/live.
**Punkty3–4 i G2/G3 nadal otwarte.**

## Pełny kierunek i selektor fazy 4 — 2026-10-28, praca trwa

[Nowe połączenia i dowody](LOOP-DIRECTION-2026-10-28.md): kontrolowane warianty
syntetyczne NULL/non-NULL przechodzą pełny helper kierunku do `006F7974`
(6031 RNG). Powrót do odbioru i dispatchera dochodzi do `006FA490` (6100),
nowy selektor fazy4 do `006FAB59` (6104), ocena komendy92 do **`006FAF21`
po 6108 RNG**. Arena 1 MiB i zainicjalizowane ABI bez różnic. Nadal
**7 pełnych / 8 podjętych / 55 żądanych**, bez resetowania stanu.
Warianty jawnie konstruują brakujące globale; nie są nowym pomiarem live V3.
Osobny dwukrotny odczyt kontekstu uruchomionej gry jest zgodny, ale pochodzi
z ekranu wiadomości, bez nowego wejścia meczu. Płyta zamontowana, zapis załadowany.
Świeży checker: **145/145 scenariuszy pętli PASS**. Guards: **23/23, 16/16,
8/8, 11/11**. Archiwum: **542 pliki / 69 etykiet**; czyste odtworzenie pięciu:
**1049 surowych / 519 pochodnych identycznych**. Następny blok: ranking akcji92.
**Punkty 3–4 i G2/G3 pozostają otwarte.**


## Akcja 9, powrót selektora i kolejny odbiór — 2026-10-28, praca trwa

[Nowe dowody](LOOP-SELECTION-2026-10-28.md): **7 pełnych / 8 podjętych /
55 żądanych** wywołań `006B98C0`, bez resetowania stanu. Oryginalny x86 i
port są zgodne do **`006E9B8A` po 6030 RNG**, z całą areną 1 MiB.
Połączono akceptację akcji 9, komentarze, lot piłki, właściwy powrót selektora,
wyszukiwanie zawodnika, pustą gałąź nieprzejętej piłki i odbiór małego kąta.
Naprawiono argument helpera pogody oraz kontynuowanie dispatchera po jego
rzeczywistym powrocie. Pięć pełnych korzeni osobno potwierdzono po 4072 RNG.
Świeża regresja: **140/140 scenariuszy pętli PASS**; helper kierunku:
**27 dawnych wejść live / 92 RNG / 0 różnic**. Guards nowych checkpointów:
**25/25, 18/18, 8/8, 12/12**. Piąte archiwum: **492 pliki / 62 etykiety**;
czyste odtworzenie pięciu archiwów: **999 surowych / 497 replay identyczne**.
Dalszy odcinek wymaga grafu kontekstu `005C6710` (`00AE2C74`, `00AE2378`,
fixture+14); nie ma go w V3. Stop przed odczytem, bez domyślania wartości.
To syntetyczne wywołania z zatrzymanego zrzutu, bez nowego pomiaru live.
**Punkty 3–4 oraz G2/G3 pozostają otwarte.**


## Selekcja akcji 9, filtr komentarza i siedem pełnych korzeni — 2026-10-28, praca trwa

[Dowody selekcji i pogody](LOOP-SELECTION-2026-10-28.md): próba 55 wywołań
`006B98C0` dochodzi do **`006E996E` po 6029 RNG**, z całą areną 1 MiB i
losowaniami bez różnic. **Siedem z ośmiu podjętych wywołań kończy się pełnym
powrotem**, ósme jest częściowe. Pierwszy raz ciągły przebieg kończy wszystkie
żądane wywołania: **5/5 po 4072 RNG i bez granicy**. Połączono ocenę, ranking,
klasyfikację, komunikat, skutki piłki i zamknięcie akcji 9; siedem argumentów
akcji zgodnych.
Znaleziono i naprawiono rzeczywistą rozbieżność: pogoda `006D7067` dostawała
ujemny kod filtra zamiast kodu rekordu wejściowego, przez co `2157` nie wracało
do `1F70`. Nowe granice: 3873 → `006FAF21`, 3875 → `006FB4D2`, 3895 → `006FD2A1`,
3897 → `006FD647`, 3902 → `006FFD85`, 3934 → `006CFD70`, 3936 → `006FAB89`,
6000 → `006F6DAC`, 6001 → `006F6E96`, 6029 → `006E996E`.
Nowe moduły: `loop_selection_target`, `loop_unclaimed`, `loop_receive_low`,
`loop_intercept_outcome`, `loop_carrier_outcome/score/selector`.
Regresje: 11 nowych checkerów **11/11 PASS**; łącznie **278/278 core** w dwóch
przebiegach (267 + 11), wszystkie **139 scenariuszy pętli**; `make check` 9/9.
Guards mutacji bez powtórzenia dla nowych korzeni (ostatnie 114/15/7/14).
`build/` zmniejszony z 32,5 GiB do 14,2 GiB, 1287 plików chronionych zgodnych.
To syntetyczne korzenie ze stabilnego zrzutu zatrzymanej gry; bez nowego pomiaru
live. Następna praca: ogon `006E996E` (moc, switch akcji, dyscyplina) i dalsze
korzenie do 55 jednostek. **Punkty 3–4, 55 ukończonych jednostek i G2/G3
pozostają otwarte.**

## Odbicie i odzyskanie piłki, granica selektora — 2026-10-28, praca trwa

[Dowody odbicia i powrotu](LOOP-DEFLECTION-2026-10-28.md): próba 55 wywołań
`006B98C0` dochodzi do **`006FAB59` po 3869 RNG**, z całą areną 1 MiB i
losowaniami bez różnic. Nadal **4 pełne / 5 podjętych / 55 żądanych** wywołań.
Połączono helper zdarzenia przechwytu, komentarz `213E`, rzeczywiste ustawienie
piłki, powrót zaakceptowanego przechwytu oraz późniejsze odzyskanie swobodnej
piłki z komentarzem `1F46` i `006F0630`. Poprawiono podwójną pętlę zawodników
w starszym `action_result` i zakres zgody obserwatora komentarzy oryginału.
Nowe granice: 3671 → `006F605B` / `006F6ACC`, 3682 → `006CDA13`,
3720 → `006F40D9`, 3866 → `006FA490`, 3869 → `006FAB59`.
Podłączono osiągniętą gałąź selektora, siedem argumentów akcji 9 zgodne.
Guards: placement **114/114**, deflection **15/15**, recovery **7/7**, selector **14/14**.
Piąte archiwum: **396 plików / 50 etykiet**; czyste odtworzenie pięciu:
**903 surowe / 449 replay identyczne**, ochrona zmienionych plików zachowana.
Regresje: **267 unikalnych sprawdzeń PASS zbiorczo**, w tym wszystkie
**128 scenariuszy pętli świeżym checkerem**; raport wskazuje zachowany log
ukończonych sprawdzeń sekwencyjnych i osobno odbudowaną końcówkę.
To syntetyczne korzenie ze stabilnego zrzutu zatrzymanej gry; bez nowego pomiaru
live. Następna praca: ocena/wykonanie komendy 9 i powrót do `006FA490`.
**Punkty 3–4, 55 ukończonych jednostek i G2/G3 pozostają otwarte.**

## Dwa pełne korzenie i kolejny ruch posiadacza — 2026-10-27, praca trwa

[Dowody integracji](LOOP-COMMENTARY-2026-10-27.md): ten sam proces oryginału i
stan portu kończą **dwa pełne korzenie `006B98C0` po 1584 RNG**. Próba żądająca
55 wywołań dochodzi w trzecim do **`006F0CCF` po 2157 RNG**: pełna arena 1 MiB
i uporządkowane losowania bez różnic. Nowy odcinek obejmuje odrzucony przechwyt,
pozycjonowanie oczekującego odbiorcy, odbiór w fazie 1, rzeczywisty komentarz
`21CC`, ponowny dyspozytor i wybór ruchu posiadacza. Granica `0071353C` ma także
zgodne aktualne wyniki i ramkę ABI (2154 RNG); sama granica `006F0CCF` nie ma
obserwatora lokalnych wartości ABI.
Z żądanych 55 wywołań podjęto trzy, ukończono dwa. V2/V3 pozostają jawnymi
syntetycznymi wywołaniami ze stabilnych surowych zrzutów zatrzymanej gry,
nie nowymi pomiarami live. Piąte archiwum: **284 pliki / 36 etykiet**.
Czyste odtworzenie pięciu archiwów: **791 surowych / 393 replay identyczne**.
Guards: przechwyt 108/108, routing 67/67, ruch i dwa pełne korzenie po 7/7.
Świeża regresja po zmianach: **115/115 PASS** (109 wcześniejszych i 6 nowych).
Następna granica: prefiks ruchu posiadacza w `006F09F0`, od `006F0CCF`.
**Punkty 3–4, 55 ukończonych jednostek i G2/G3 pozostają otwarte.**


## Kontynuacja komentarza — 2026-10-27, praca trwa

[Nowe wyniki i poprawki](LOOP-COMMENTARY-2026-10-27.md): dotychczasowe wejście live
przechodzi prywatnie do `006FFAB7` po 479 RNG, guards 101/101. Nowy jawnie
syntetyczny korzeń ze stabilnego zrzutu zatrzymanej gry przechodzi przez kolejkę
komentarzy do `006FFABC` (765 RNG), następnie przez skutki piłki do `006FFD85`
(767 RNG): pełna arena i ABI bez różnic. Naprawiono trzy rzeczywiste rozbieżności
powiązań/celu/strony punktacji i podłączono ogon sąsiada. Regresja 218/218 PASS
po poprawce starego oczekiwania testu celu potwierdzonej instrukcjami oryginału.
Trwa integracja `006CCB60 → 006F5C30`. **Punkty 3–4, kompletny tick,
55 ukończonych jednostek i G2/G3 pozostają otwarte.**


## Iteracje 3–4 — 2026-10-27, praca trwa

[Nowa kontynuacja i dowody](LOOP-SELECTOR-2026-10-27.md): wspólna pętla przechodzi
przez rzeczywiste odrzucenie kandydata w selektorze `006C87E0` dla komendy `0x6C`,
recovery i ryzyko `006CFE10`, ich oryginalny powrót oraz zapisy, korekty i koszt
akcji do **006FCE73**. To samo zamrożone wejście live: **477 uporządkowanych
wywołań RNG, zero różnic** w prywatnym oryginale i porcie; cała arena 1 MiB,
88 lokalnych/ABI/obserwowanych wartości. Prefiks zmierzony live: 394 RNG bez różnic.
Jawnie syntetyczne PC24/64 również przechodzą do tej granicy po 477 wejść RNG.
**218/218 regresji PASS**, guards **93/93** przy ryzyku i **92/92** na końcu odcinka.
Checkpoint ryzyka ma jawnego callera `006FB512`; wcześniejsze wywołania tego
samego helpera przechodzą dalej, a usunięcie kwalifikacji jest wykrywane.
Nowe archiwum: 89 surowych plików / 11 scenariuszy. Łączne czyste odtworzenie
czterech archiwów: **508/508 surowych i 255/255 plików replay zgodnych**.
Następny krok to dalsze gałęzie `006FAD40` od `006FCE73`, końcowe skutki akcji
i powrót do dispatchera, potem dokończenie kolejki i korzenia.
Punkt 2 utrwalony. **Punkty 3–4, pełny tick, 55 ukończonych jednostek i G2/G3
nadal otwarte.** [Regresja](experiments/regression-loop-selector-2026-10-27.json).

## Wspólne wejście i dalsza kolejka — 2026-10-26

[Integracja i dowody](LOOP-LIVE-2026-10-26.md): pełne powiązania i `006BC030`
sprawdzone live (**419 RNG, 0 różnic**). To samo utrwalone wejście kontynuuje
w prywatnym x86 przez reakcje, pozycjonowanie, sąsiada 4/12 i kolejnych
zawodników: **433 RNG, 0 różnic**, granica `006CFEBB`.
Nowe pomiary drugiej połowy: **396/379 RNG**, 21 aktywnych zawodników;
naprawiony indeks statystyk timera 990. Wszystkie 13 profili x86 po 36
przebiegów bez różnic. Podłączone pierwsze recovery do `006CFFBE` sprawdzone
na **jawnie syntetycznym złożeniu** dwóch pomiarów: 433 RNG, sześć lokalnych
wyników x86, zero różnic i 6/6 wykrytych mutacji lokalnych wartości.
Punkt 2 ma utrwalone wejścia i replay. Punkty 3–4 nadal częściowe: brak
kompletnego ticka i 55 ukończonych jednostek; G2/G3 otwarte. Następne:
pojedyncze wejście live aktywujące recovery oraz `00714D40`/reszta kierunku.
Pełna przebudowa regresji: **163/163 PASS**: [raport](experiments/regression-loop-integrated-2026-10-26.json).


Aktualizacja: 2026-10-26. Lista jest aktualizowana podczas pracy w tym czacie.

## T9 — rzeczywisty prefiks pętli — 2026-10-26

Połączono wejście `006B98C0`, czyszczenie, zegar, energię, statystyki
i prefiks kondycji we wspólnym stanie oraz PRNG. Stop na pierwszej
niepołączonej gałęzi, z blokadą dalszych wywołań. Oryginalny x86:
36 przypadków, cały bufor 1 MiB i PRNG, 0 różnic; identyczne powtórzenie
i 2/2 mutacji. Naprawiono wskaźnik staff w kondycji, stałą binary32,
zaokrąglenie PC64 oraz brakujące zapisy auxiliary rolls w energii.
Runner 55 jednostek nie kontynuuje już po granicy. Normalny oracle staje
na `006F4C62`; migawka decyzji na `006B9BEC` (1 próba, 0 jednostek).
[Kontrakt i granice](functions/match-loop-prefix.md). G2/G3 nadal otwarte.
Pełna przebudowa wszystkich checkerów: **139/139 PASS**,
[raport](experiments/regression-loop-prefix-2026-10-26.json).

## Poprawki regresji i nowy port/live — 2026-10-26

[Regresje](REGRESSION-FIXES-2026-10-26.md): `tactic-lookup` naprawiony
według instrukcji x86, runner rozszerzony do 138 core. Dawny case 63
przechodzi na bieżących źródłach: skonsumowane argumenty fazy zerowane,
obliczony świat follow przekazywany do carrier, porównywany końcowy świat.
Trzy korpusy po 422 przypadki bez różnic; mutacje końcowego świata i argc
wykryte. [Port/live](PORT-LIVE-2026-10-26.md): cztery rzeczywiste wywołania
`007110BB..00711A87` w FC Bayern–Man Utd, 135 RNG, 0 różnic, 78 mutacji,
87 miejsc instrukcji przywróconych, EXE/save niezmienione. Wejścia z jednostek
1/1/1/2, odtwarzane niezależnie; nie jest to minuta ani odbiór T8/G2/G3.
Gra pozostawiona na pauzie. Następny krok: integracja rzeczywistej pętli
i pierwsza osiągnięta granica z zachowaniem tych samych wejść i RNG.

## Audyt bram i regresji — 2026-10-26

[Audyt](AUDIT-2026-10-26.md) na commicie `f42aa52`: core **21/21**,
checkery Makefile **114/115** (czerwony `tactic-lookup`, stare oczekiwanie
indeksu), dziewięć pakietów kompiluje się, comparator **6/6** mutacji.
Zachowany checker case 63 nadal odtwarza znaną rozbieżność `outgoing argc`.
Ghidra 8089 działa; pełny graf `006B98C0` ma **51** callees, poprzednia
lista była obcięta do 50. `match_step` omija router dispatchera, a próba
55 jednostek ponawia krok po `006CFE10`; nie potwierdza ciągłości meczu.
G1 pozostaje operacyjnie zamknięta z T8 deferred; G2–G5 otwarte.
T10 przywrócono status częściowy zgodnie z otwartym DoD. Następne:
regresje nowych modułów, wspólny scenariusz port/live, integracja istniejących
portów i pierwsza osiągnięta granica. Bez podnoszenia procentu etapu.

## G2 — zegar pętli meczu (T9, w toku) — 2026-10-25

- Dekompilator Ghidry działa po restarcie GUI; uzyskano C dla `006B98C0`,
  `006BD930`, `007103E0`, `007109F0` i `006CD770`.
- `src/sim/match/clock.odin`: statyczny port `006B9E72..006B9EF3`:
  inkrement `+8ED2`, warunek `+1A8`, budget, `+F638*11 < +8ED0`,
  `+8EBB → 006CE460(0x3DE)`, inkrement `+8ED0`, `006BD930`.
- `tools/check_clock`: 6/6 przypadków; `make clock`.
  `sub=-1` → pierwszy tick `none`, 12 ticków → 11 jednostek.
- `tools/run_match_clock` na fixture: `sched=0`, więc pierwszy tick `period`,
  drugi `scheduled_end` (`006B9EB5`) — migawka nie jest normalnym zegarem.
- Brak oracle dla tego fragmentu; to port statyczny, nie deklaracja zgodności.
  Następne: `006BD930`, kolejka aktywnych, `007103E0`.

## G2 — przejścia okresów (T10, w toku) — 2026-10-25

- `src/sim/match/period.odin`: half-time `495 → 990/495/state 8` i
  full-time `990 → 0/state 8`; `+8EB7` przesuwa próg; period 0/1 → kod 4;
  `+8EB2=5` → 0; 1155/1320 → jawne `Unported(006BDFE5)`.
- `tools/check_period`: **10/10**; `make period` zapisuje
  [raport](experiments/g2-period-result.json).
- Kontrakt: [match-period-port.md](functions/match-period-port.md).
- Brak oracle; `006CE460`, kopie wyników do `meta+43..48`, resety 40
  zawodników i gałęzie dogrywki/karnych pozostają otwarte.

## G1 — ślad, stan i pierwszy krok decyzji — 2026-10-25

- T5: `match-trace-v1` (JSONL, nagłówek + wiersze, biała lista pól)
  i `tools/trace/compare_trace.py`; self-test wykrywa 6/6 mutacji
  (zegar, wynik, posiadanie, RNG, kolejność, `unported`). Ślad portu kończy
  się na pierwszej nieportowanej gałęzi.
- T6: nowy pakiet `src/sim/match` (`state.odin`, `scenario.odin`, `loop.odin`);
  fixture CMM1 z case 20 korpusu seed-0: 40 zawodników, 22 taktyki, 216
  komórek, 2 kluby, 96 wpisów, PRNG `(9562822,7950,17)`, precision 24,
  `missing=0`. Dwa wczytania dają ten sam digest `0x711c178d…`.
  To migawka decyzyjna z 90. minuty, **nie** stan przed Kick Off.
- T7: `tools/run_match_slice` wykonuje realny `decision_choice_step`
  (007110BB → 006C6A30): `exit_id=0`, 56 losowań, posiadanie bez zmian;
  po 1 jednostce jawna granica `006CFE10` i **zero wierszy po granicy**.
  11 jednostek jest zablokowane brakiem pętli `006B98C0`.
- T8: zablokowane. Gra jest po meczu (93 min, 2–1), brak aktywnego kickoffu;
  brak pełnej areny przed Kick Off; crash `0x0090C510` nierozwiązany.
  [Raport blokady](experiments/g1-live-blocked.json).

Ślad: `build/traces/slice-v1.jsonl`; raport:
[g1-slice-result.json](experiments/g1-slice-result.json); kontrakt:
[match-slice.md](functions/match-slice.md). Bramka G1 jest **zamknięta z T8 `deferred`**: live 1 minuta wraca przy
najbliższym meczu od kickoffu, a nie jest udawana. Następny krok: T9
(`006B98C0`), potem T10/T11.

## Ponowienie serii actor / helpery / live — 2026-10-25

Bieżąca seria 1–10 nie jest jeszcze zamknięta. Odróżniamy połączenie
kontrolowanego suffixu od przejścia przez pełny dispatcher.

- [x] 1. Analiza00717470: kod, daty, rejestr i rzeczywiste wejścia graczy.
- [x] 2. Port helpera:12288 przypadków,4863 RNG,0 różnic.
- [x] 3. Rekurencja2153:1536 przypadków,1809 wejść,42495 RNG,0 granic actor.
- [x] 4. Carrier006F0630 po rzeczywistym komentarzu w dispatcherze:
  422 przypadki,41826 RNG;18 nowych rzeczywistych powrotów po0070FBD8.
- [ ] 5. Apply006CFCD0/006EA4E0:390 wywołań w połączonym kontrolowanym
  suffixie; dojście przez selekcję pełnego dispatchera pozostaje otwarte.
- [ ] 6. Phase006BB9A0:12 wywołań w kontrolowanym suffixie; wspólny ogon
  jest połączony, ale brakuje przejścia przez selekcję pełnego dispatchera.
- [x] 7. Kontynuacja18 ścieżek przez pełny006F4920, dalszy kod callera,
  rzeczywisty RET4 i cleanup. Łącznie30 ścieżek cleanup:18 nowych z pustą
  listą,12 wcześniejszych z niepustą;24 zwolnienia. Pozostałe18 ścieżek
  carrier kończy się jawnie przed006CD770 na0070FC7B. Rzadki dodatkowy
  komentarz0070FF2C nie wystąpił w korpusie i pozostaje granicą.
  Osobny pełny port006F4920:12288 przypadków,33855 RNG,0 różnic.
- [ ] 8. Trwały stan:48 sekwencji po32 komentarze,42668 RNG,0 różnic;
  pełne sekwencje selekcji i wykonania decyzji meczowych pozostają otwarte.
- [ ] 9. Trzy ponowione próby live bez wyjątku:77 zaobserwowanych
  wywołań,24 zachowane próbki,80 RNG,0 różnic; każda próba wykrywa46
  mutacji i potwierdza57 zakresów PE, brak debuggera i żywy proces.
  Mecz FC Bayern–Man Utd doszedł do93min,2–1. Sprawdzono reakcję GUI
  po zakończeniu. Brak resetów fazy i zmian dyscypliny w próbkach;
  rozszerzenie tego rzadkiego pokrycia pozostaje otwarte.
- [x] 10. Regresje, raporty i następna granica: sześć powtarzalnych korpusów,
  31142 przypadki,171932 RNG,0 różnic,33 wykryte mutacje. W tym mutacje
  rzeczywistego RET4, cleanupu, świata i PRNG nowej gałęzi. Cztery pakiety
  Odin przechodzą check. Starsze regresje:12288 przypadków bez różnic
  (carrier, komentarze, kolejka i cleanup),12264 zwolnienia w cleanupie.

Kolektor przy zatrzymaniu najpierw uzyskuje zdarzenie debuggera; przywraca
instrukcje zatrzymanego celu i opróżnia kolejkę zdarzeń przed odłączeniem.
Test normalny:16 próbek/28 RNG; przerwanie w trakcie pracy:4 próbki/2 RNG.
Oba bez wyjątków i różnic, z56/56 restore, detach i normalnym exit fixture.
Udana próba świeżej gry nie ustala przyczyny wcześniejszej awarii: zmienił
się też kolektor. Hipoteza wpływu uśpienia pozostaje niepotwierdzona.

Raporty: [seria offline](experiments/actor-follow-retry-series.json),
[trzy próby live](experiments/direction-coverage-retry-session.json),
[test zatrzymania](experiments/direction-coverage-tracer-active-stop.json).
Szczegóły: [actor i połączenia](functions/commentary-actor-and-follow.md).

## Seria komentarz / cleanup / kierunek live — 2026-10-25

Seria 1–10 zamknięta w opisanych domenach i z jawnymi granicami.
472780 porównań z oryginalnym x86, 918852 RNG, 0 różnic, identyczne
powtórzenia i 285 wykrytych mutacji. Osobno live27/92 RNG i self-test32/32 RNG;
live wykrył46 mutacji. Cztery pakiety Odin oraz regresje kolejki i cleanupu
przeszły. Starsze sekcje poniżej opisują historyczne migawki.

- [x] 1. Filtr006D60B0:196608 przypadków,5835 zmian kodu,198 zmian poprzednika.
- [x] 2. Pogoda006D5D80:196608 przypadków,483 zmiany kodu,204804 RNG.
- [x] 3. Rekurencyjne rodziny006D6F70:1536 przypadków,1770 wejść,24 rollbacki,
   345 replay;96 jawnych granic kodu2153 przed717470.
- [x] 4. Replay006D1770:384 przypadki,514170 RNG, pełne134B snapshotu.
- [x] 5. Ciągły komentarz:422 przypadki,41754 RNG, kolejka i znaczniki.
- [x] 6. Niezależny korpus gałęzi0070EF39:24576 przypadków,147 rzeczywistych
   przygotowań wszystkich dziewięciu argumentów.
- [x] 7.006F0630:3072 porównania całego64KB;006CFCD0/006EA4E0 i006BB9A0:
   po24576 przypadków; w zastosowaniu kierunku17262 RNG.
- [x] 8. Ciągły cleanup:422 scenariusze,12 rzeczywistych powrotów RET4 z niepustą
   początkową listą,24 zwolnienia; kolejność, nagłówek, SEH, stos i rejestry.
- [x] 9. Kolektor pełnego kierunku: self-test32 próbki/32 RNG,0 różnic,
   normalny exit procesu,56/56 restore i detach.
- [x] 10. Live:27 wywołań,92 RNG,0 różnic,46 wykrytych mutacji;56 zakresów po8B
    zgodnych z PE, debugger=false. PC53,20 aktywnych przejść do suffixu.

Gra pozostała na pauzie49min, St.Pauli0–2ManUtd. EXE i zapis niezmienione.
[Raport zbiorczy serii](experiments/commentary-cleanup-live-series-result.json).
Szczegóły kontraktu: [komentarz i cleanup](functions/commentary-and-dispatcher-cleanup.md).
[Pomiar live](experiments/direction-complete-live-result.json),
[self-test](experiments/direction-complete-tracer-self-test.json).
Granice:717470 dla2153, późniejsze skutki callera, niewystępujący reset fazy
w live i pełny mecz pozostają otwarte. Zamknięcie tej serii nie zamyka stage-5.

## Pomiar live pierwszego ryzyka — 2026-10-25

Zamknięty wcześniejszy punkt9 serii recovery/ryzyka w domenie kolektora:
32 rzeczywiste wywołania,151 RNG,0 różnic i33 wykryte mutacje. PC53,
31 przypadków z drugim wskaźnikiem null,1 z niezerowym; brak aktywnego
recovery i zmian wierszy w tej próbce. Self-test oryginalnych instrukcji
również32/0,17/17 restore i normalny exit procesu testowego.

Po live:17/17 instrukcji przywróconych,detach=true,error0. Osiem bajtów
w każdym z18 kontrolowanych miejsc zgadza się z oryginalnym PE;
CheckRemoteDebuggerPresent=false,proces nadal działa. Samodzielne wznowienie
z pauzy16min i ponowna pauza30min potwierdzone świeżymi obrazami gry.
EXE i oba kontrolowane zapisy bez zmian.

[Replay](experiments/first-risk-live-result.json),
[stan procesu i dowody GUI](experiments/first-risk-live-session-result.json).
To nie jest pomiar pełnego helpera kierunku,drugiego ryzyka ani całego callera.
Aktualne9–10 pozostają częściowe:filtry komentarzy,ciągłe sprzątanie
oraz live nowego kierunku wymagają dalszej pracy.

## Seria 1–10 — pełny kierunek, switche, kolejka i epilog — 2026-10-25

Punkty 1–8 wykonane w opisanej domenie; 9–10 częściowe. Pełny caller,
ciągłe sprzątanie dispatchera i nowy pomiar live pozostają otwarte.

- [x] 1. Power staff5C^1,5: Q96 i etapy x87, 3072/0, PC24/53/64,
  dwa profile CRT, 12 wykrytych mutacji.
- [x] 2. Korekty współczynnika kierunku: sędzia, kara, licznik, klub,
  clamp i rzeczywiste zapisy binary64; porównane również bity oraz BL.
- [x] 3. Wszystkie 20 ramion switcha006E9820 i wynik AL/wyjścia.
- [x] 4. Energia i dyscyplina: floor/cap, byte+FF, link+1A6, aliasy i RNG.
- [x] 5. Pełny helper do rzeczywistego RET:98304/0,218094 RNG,
  536 mutacji, baseline/observer/repeat zgodne.
- [x] 6. Aktywny kierunek w ciągłym replay:422/0,41613 RNG,
  36 wywołań kierunku,3 aktywne z power,806 wykrytych mutacji.
- [x] 7. Tablice0070F85B/0070F8B8 i argumenty kolejnych granic:
  kontrolowany caller24576/0,36673 RNG,469 mutacji.
  Ścieżka9-argumentowa0070EF39 nie wystąpiła w niezależnym korpusie.
- [x] 8. Argument0: odczyt roli, pełne ważone zapytanie006C3A00
  i przygotowanie właściwego komunikatu na obliczonym składzie.
- [ ] 9. Komentarz006D6F70: gotowa kolejka sześciu komunikatów,
  historia i RNG;6144/0,4575 RNG,57 mutacji. Filtry, replay,
  rekurencja i połączenie z ciągłym callerem nadal otwarte.
- [ ] 10. Cleanup00713CC5 i rzeczywisty epilog RET4/SEH:
  osobny oracle1536/0,12264 zwolnienia,25 mutacji.
  Pozostaje ciągłe połączenie ramki dispatchera i nowy pomiar live.

Łącznie134054 przypadki,300955 RNG i1905 wykrytych mutacji; bez różnic.
Regresje poprzednich trzech warstw oraz cztery pakiety Odin przeszły.
Oryginalne EXE, kopia runtime i oba kontrolowane zapisy bez zmian.

[Kontrakt i ograniczenia](functions/decision-post-direction.md),
[raport serii](experiments/decision-post-direction-series-result.json).
Następne: dokończenie9–10, przykład0070EF39 oraz helpery za nowymi granicami.

## Seria 1–10 — prefiks kierunku, rola i kontynuacja — 2026-10-24

Punkty1,3–10 wykonane; punkt2 częściowy. Pełny port006E9820 nadal otwarty.

- [x] 1. Audyt006CFC60→006E9820:ABI, wyjścia, zmiany stanu i RNG;
  osobno pełny guard006BAB90 i odczyt roli006C38C0.
- [ ] 2. Pełny port helpera kierunku:gotowy prefiks do006E996E,
  wczesne powroty i reset fazy; power/switch/dyscyplina nadal do przeniesienia.
- [x] 3. Niezależny oracle prefiksu:24576/0,11442 RNG,42 mutacje;
  495 resetów fazy i trzy precyzje x87.
- [x] 4. Podłączenie57 rzeczywistych pustych kontekstów kierunku
  do ciągłego callera; brak podstawianych odpowiedzi helpera.
- [x] 5. Rola006C38C0 i dalszy routing:60 odczytów w próbie ciągłej,
  korekty target+35 oraz zależność selection.output2→target+2B.
- [x] 6. Kontrolowane flagi,tryb,argument0,aliasy i RNG5=0:
  24576/0,20217 RNG,1296 zer RNG5,1788 aliasów;
  7209 aktywnych wejść kierunku, z jawną granicą006E996E.
- [x] 7. Ciągły replay422/0,43446 RNG;57 przejść do0070F85B;
  36 rzeczywistych powrotów i zapisów source+198 zamiast wcześniejszych33.
- [x] 8. Mutacje:42 prefiksu,95 kontrolowanego callera,300 ciągłego replay;
  baseline/observer/repeat zgodne, kontrola stosu,CW/TOP i zapisów.
- [x] 9. Regresje poprzedniego callera i helperów bez różnic;
  audyt006D6F70 potwierdza filtry,zapis stanu,RNG i rekurencję kolejki.
- [x] 10. Kontrakt,manifesty,TODO i granice dalszej pracy;
  pełny stage-5,cleanup dispatchera i live pozostają otwarte.

[Kontrakt](functions/decision-post-helpers.md),
[raport serii](experiments/decision-post-helpers-series-result.json).
Następne:pozostała część punktu2 od006E996E,switche callera
0070F85B/0070F8B8,komentarze006D6F70 i cleanup00713CC5.

## Seria 1–10 — routing po zdarzeniu i częściowe domknięcie callera — 2026-10-24

Dziesięć punktów zamkniętych w opisanej domenie. Nierozpoznane helpery
kierunku,roli i komentarza pozostają granicami;pełny caller nadal otwarty.

- [x] 1. Audyt0070EDA6,ścieżki bez zwycięzcy,ogona i source+198:
  187 instrukcji,oryginalny RET4 i niezmienione bajty MOV word16.
- [x] 2. Signed porównanie winner.score/BP i warunkowy RNG5:
  3 losowania,3 przejścia do zmiany stanu wybranego zawodnika.
- [x] 3. Rzeczywiste argumenty granic006CFC60 i006C38C0:
  57 stopów kierunku,3 stopów roli;target+198 i byte+4 zaktualizowane.
- [x] 4. Ścieżka bez zwycięzcy:66 losowań signed source+31;
  15 aktualizacji+1A2 i stopów przed komentarzem211D.
- [x] 5. Osobny oracle+1A2:12288/0,256 staff bytes,16 pól,
  PC24/53/64;stała f32 0x3F866666,zachowany produkt,floor i cap100.
- [x] 6. Wspólny ogon:match+8EAB,liczniki+8D46/47 i zawijane
  source+19C;24 wyniki+200 i27 wyników-200.
- [x] 7. 33 rzeczywiste powroty callera RET4,delta stosu+8 i wykonany
  zapis source+198=16;stop przed cleanupem dispatchera00713CC5.
  W tej próbce początkowy word198 już wynosi16;zapis jest idempotentny.
- [x] 8. Ciągły replay422/0,43419 RNG;298 mutacji wykrytych.
  18 dodatkowych stopów przed komentarzem2133;baseline/observer/repeat zgodne.
- [x] 9. Regresje:registered-loop422/0,risk-loop24576/0,
  loop-events12288/0,low-event24576/0 i4 pakiety Odin bez ostrzeżeń.
- [x] 10. Manifesty,kontrakt,TODO;EXE i zapisy bez zmian.

[Kontrakt](functions/decision-post-route.md),
[raport serii](experiments/decision-post-route-series-result.json).
Następne:closure006CFC60→006E9820 i połączenie roli006C38C0;
maszyneria komentarza006D6F70 oraz cleanup/epilog dispatchera pozostają otwarte.
Pomiar live i szersze domeny recovery/kodów zdarzeń nadal niezaliczone.

## Seria 1–10 — wykonane normalne zdarzenia i rejestr — 2026-10-24

Dziesięć punktów zamkniętych w podanej domenie offline. Normalne zdarzenia
nie są już stopami harnessu;wykonywany jest helper,rejestracja i dalsza pętla.

- [x] 1. Adapter rzeczywistego ownera manager+28,surowych ID i info2D;
  rejestr jest posiadaną strukturą,a nie przechwyconą odpowiedzią helpera.
- [x] 2. Połączyć dispatcher→wybór→ryzyka→pełną pętlę zdarzeń;
  126 wywołań006CFE10,75 low-event i51 normalnych powrotów.
- [x] 3. Zastąpić stop19 normalnych CALL forwardingiem do oryginalnego
  006D0980;w próbce12 rzeczywistych CALL,kod1,miejsce006D055F.
- [x] 4. Rzeczywista prywatna własność,6 alokacji i3804 zwolnienia;
  oddzielić heap dispatchera od heapu registry bez fałszowania alokacji.
- [x] 5. Porównać aktualizacje całego składu,partnera+31,licznika/flagi,
  stany przed/po helperach i snapshot registry po każdym zdarzeniu.
- [x] 6. Dalszy drugi indeks:33 odwiedziny;wspólny PRNG bez resetu.
  Wszystkie51 normalnych ścieżek wraca oryginalnym RET20 przy006D057D.
- [x] 7. Trzy aktualizacje istniejącego wpisu:severity99→100 i clamp
  źródła+4D do1;trzy dopisania;6 odrzuceń z ignorowanym NaN w+D5.
- [x] 8. Ciągły oracle422/0,43326 RNG,PC24/53/64,
  baseline/observer/repeat zgodne;245 celowych mutacji wykrytych.
- [x] 9. Regresje:registry16384/0,registered-event12288/0,
  loop-events12288/0,risk-loop24576/0,low-event24576/0;
  4 pakiety Odin bez błędów i ostrzeżeń.
- [x] 10. Manifesty,kontrakt i TODO;EXE i testowe zapisy bez zmian.

[Kontrakt](functions/decision-registered-loop.md),
[raport serii](experiments/decision-registered-loop-series-result.json).
Następne:kontynuacja callera za0070EDA6,zapis source+198 i epilog;
rozszerzyć pokrycie innych kodów/early returns oraz zimnego recovery.
Pomiar live pozostaje otwarty;nie jest zastępowany wynikami offline.
Ta seria nie zamyka całego006CFE10 ani etapu5.

## Seria 1–10 — normalna pętla do pierwszego zdarzenia — 2026-10-24

Dziesięć punktów zamkniętych w zakresie selekcji. Wybrane normalne zdarzenie
jest granicą wykonania; jego skutki i rejestracja nie są jeszcze połączone.

- [x] 1. Ustalić rzeczywisty piąty argument CALL0070EDA1:zero.
  Normalna gałąź kieruje wykonanie przez006D0107 do006D01FC.
- [x] 2. Audyt wejścia i pętli:5+92+482 instrukcje;14 instrukcji callera.
  Odczyty signed komend16-bitowych,indeksów i wskaźnika designated.
- [x] 3. Połączyć korekty współczynników i severity obu indeksów z
  rzeczywistymi wynikami ryzyka,bez podawania uchwyconych locals jako wejść.
- [x] 4. Połączyć selekcję z bieżącym PRNG i zatrzymaniem na pierwszym
  wybranym CALL;brak wyboru prowadzi do oryginalnego RET20 przy006D057D.
- [x] 5. Adapter końcowych graczy po006F56C0,signed komend z argumentów,
  match+F582 i surowego trybu meczu+8EA9.
- [x] 6. Rozszerzyć native oracle o korekty,progi,argumenty wybranego
  zdarzenia i rzeczywisty powrót;baseline/observer/repeat zgodne.
- [x] 7. Surowe skończone operandy+79/+D9 i dodatnie info2D w jednym
  wzorcu:45 wejść,21 odwiedzin drugiego indeksu,6 wyborów i39 powrotów.
  Nowe wybory dotyczą tylko kodu1 i miejsca006D055F,wszystkie indeksu0.
- [x] 8. Ciągły replay416/0,42420 RNG,PC24/53/64;
  wszystkie214 celowych mutacji wykryte,łącznie z korektami i granicą CALL.
- [x] 9. Regresje:correction49152/0,selection49152/0,loop-events12288/0,
  risk-loop24576/0,low-event24576/0;4 pakiety Odin bez błędów i ostrzeżeń.
- [x] 10. Manifesty,kontrakt i aktualizacja TODO;EXE i zapisy bez zmian.

[Kontrakt](functions/decision-normal-select.md),
[raport serii](experiments/decision-normal-select-series-result.json).
Następne:wykonać wybrane normalne zdarzenie wraz z rejestracją i zmianami
stanu,następnie kontynuować pętlę. Pomiar live poprzedniej serii pozostaje
oddzielnie otwarty;ta seria nie zamyka całego006CFE10 ani etapu5.

## Seria 1–10 — ciągła gałąź zdarzenia poniżej4000 — 2026-10-24

Dziesięć punktów tej serii zakończonych w opisanym zakresie offline.
Pomiar live z poprzedniej serii nadal otwarty; nie został zaliczony zastępczo.

- [x] 1. Odczytać stan izolowanego procesu208:debugger_present=true,
  aktywny winedbg i17/17 miejsc kolektora zgodnych z oryginałem.
  Przyczyna wyjątku i responsywność gry nadal nieustalone; bez restartu gry.
- [x] 2. Audyt006D00DB..006D0107:19 instrukcji,ścisły próg4000,
  rzeczywiste argumenty zdarzenia i oryginalny RET20 przy006D0104.
- [x] 3. Adapter signed licznika meczu+F639 i flagi+8EB5.
- [x] 4. Port dispatcher→wybór→oba ryzyka→zdarzenie(code=-1,
  severity=0,other=null);normalne wejścia zatrzymane przed006D0107.
- [x] 5. Ciągły oracle rzeczywistego EXE:416/0,120 wywołań ryzyka,
  75 pełnych powrotów niskiej gałęzi i45 normalnych stopów.
- [x] 6. Osiem wariantów+4D,w tym sąsiednie f32 wokół4000,
  ujemne wartości i oba zera;27 odrzuceń z ignorowanym NaN w+D5.
- [x] 7. Porównać27 przyjętych i48 odrzuconych zdarzeń,cały skład,
  licznik,flagi,metadata,rekordy recovery,daty,argumenty i stos+24.
- [x] 8. Wspólny PRNG:42360 losowań,4 miejsca helpera zdarzenia;
  baseline/observer/repeat zgodne;185 celowych mutacji wykrytych.
- [x] 9. Regresje:low-event24576/0,first/pair risk po24576/0,
  tail24576/0,iterator4096/0,skutek49152/0;4 pakiety Odin sprawdzone.
- [x] 10. Manifesty,kontrakt,instrukcja diagnostyki i aktualizacja TODO.
  EXE oraz oba testowe zapisy mają niezmienione hashe.

[Kontrakt](functions/decision-low-event.md),
[raport serii](experiments/decision-low-event-series-result.json).
Następne:pełna normalna gałąź za006D0107;osobno odblokowanie i live ryzyka,
zimne recovery z klubem/aktywną kontuzją oraz pozostałe konteksty wyboru.
Ta seria nie zamyka006CFE10 ani całego etapu5.

## Seria 1–10 — recovery i ryzyko obu graczy — 2026-10-24

Stan po uzupełnieniu2026-10-25: **10/10 w opisanej domenie**.
Pomiar live dotyczy pierwszego ryzyka; pełny caller pozostaje otwarty.

- [x] 1. Audyt wejść managera, dat, rekordów31B i kontuzji48B;
  152 instrukcje ryzyka,60 lookup i72 hint/alignment w audycie bajtowym.
- [x] 2. Adapter surowych wejść recovery, info2D/info34 i klas kontuzji.
- [x] 3. Połączenie pierwszego ryzyka z rzeczywistym CALL0070EDA1.
- [x] 4. Ciepłe rekordy, aktywne kontuzje i warunkowe hint/RNG25.
- [x] 5. Zimny refresh clubless bez aktywnej kontuzji; normalizacja indeksu.
  Zimny rekord z klubem lub poprawną aktywną kontuzją poza domeną portu.
- [x] 6. Ryzyko drugiego gracza z uwzględnieniem zmian pierwszego:
  120 pierwszych i54 drugie wywołania;30/21 zmian rekordów.
- [x] 7. Ciągły wspólny PRNG dispatcher→wybór→ryzyko do006D00DB:
  416/0,42208 RNG,147 wykrytych mutacji,baseline/observer/repeat zgodne.
- [x] 8. Kolektor pierwszego ryzyka i self-test oryginalnych instrukcji:
  32/0,32 refresh,30 hint,179 RNG;17/17 restore,detach i normalny exit fixture.
- [x] 9. Uzupełnienie2026-10-25:32 przypadki live pierwszego ryzyka,
  151 RNG,0 różnic,33 mutacje;17/17 restore,detach,error0.
  Po pomiarze brak debuggera,18 zakresów bajtów zgodnych z PE,
  działająca gra ponownie na pauzie30min. Wcześniejsza nieudana
  próba i nieustalona przyczyna wyjątku zachowane w raporcie historycznym.
- [x] 10. Regresje first/pair risk po24576/0,tail24576/0,
  iterator4096/0,skutek49152/0;kontrola pakietów Odin i manifesty.

[Kontrakt](functions/decision-risk.md) i
[raport serii](experiments/decision-risk-series-result.json).
Uzupełnienie live opisane na początku dokumentu. Nadal otwarte:szersza domena
recovery i ciągły pomiar późniejszych gałęzi oraz helpera kierunku.

## Seria 1–10 — inicjalizacja wyboru i wejście do006CFE10 — 2026-10-24

Rozszerzenie poprzedniej normalnej domeny kontekstu16;pełna obsługa
zdarzeń006CFE10 i inne konteksty wyboru pozostają otwarte.

- [x] 1. Audyt inicjalizacji006C87E0..006C8924:97 instrukcji,
  source/NULL fallback,strona,cache i oryginalny dystans awaryjny1000.0f.
- [x] 2. Port i oracle inicjalizacji:24576/0,PC24/53/64,
  1137 wcześniejszych powrotów,37 mutacji;surowe signed współrzędne i strony.
- [x] 3. Zainicjalizowany selektor kontekstu16 z pełnej siatki108
  komórek;komórka i lista kandydatów są wybierane w porcie.
- [x] 4. Ciągły dispatcher→inicjalizacja→pętla→skutek:
  416/0,41599 RNG,510 wykonań ciała,54 zwycięzców,82 mutacje.
- [x] 5. Rzeczywiste argumenty CALL0070EDA1:8 instrukcji,
  signed bajt doAX i zachowane starsze16 bitówEAX,match zeźródła+19E.
- [x] 6. Połączyć wybór z początkiem006CFE10 do006CFEAC:
  416/0,120 wywołań,42157 RNG,128 mutacji,416 perturbacji scratch.
  Ciało za006CFEAC jest pomijane przy kontrolowanym odwinięciu harnessu.
- [x] 7. Sprawdzić wspólny PRNG i rzeczywiste warunkowe rerolle:
  558 nowych RNG,wszystkie10 miejsc prefiksu,argumenty/locals i stos+24 zgodne.
- [x] 8. Kolektor prefiksu:self-test32/0,163 RNG,normalne zakończenie
  fixture,przywrócone13/13 instrukcji,detach,error0.
- [x] 9. Live St.Pauli–ManUtd:32/0,152 RNG,PC53,15 mutacji,
  cleanup13/13,detach,error0;próbka nie obejmuje callera kontekstu16.
  Gra na pauzie przy16 minucie,0–1.
- [x] 10. Regresje tail24576/0,iterator4096/0,skutek49152/0,
  kontrola pakietów Odin,manifesty i aktualizacja TODO/kontraktu.

[Kontrakt i odtworzenie](functions/selector-severity.md).
Następne:wejścia recovery/manager/date i połączenie ryzyka za006CFEAC,
pozostałe konteksty oraz cały selektor live. To nie zamyka całego006CFE10
ani etapu5.

## Seria 1–10 — wielu kandydatów i skutek po wyborze — 2026-10-24

Ta dziesiątka rozwija otwarte 3b/4b/5b poprzedniej serii, w ograniczonej
normalnej domenie kontekstu16. Nie zamyka wszystkich rozszerzeń tych punktów.

- [x] 1. Rozpoznać006F56C0:282 bajty,stałe,tabela klas komendy,
  signed16,stos+8 i jedyny zapis do zwycięzcy+4D;bez RNG.
- [x] 2. Port numeryczny PC24/53/64,progi9500/8750/7750,
  komenda-1,trzy klasy pozostałych komend,zapisf32,clamp i ujemne zero.
- [x] 3. Natywny oracle helpera:49152/0,7073 wartości komendy,
  487 trójek zależnych odPC,255 mutacji;cały rekord,CW,TOP i stos zgodne.
- [x] 4. Połączyć skutek z dispatcherem pierwszego kandydata:
  52/0,4809 RNG,6 zwycięzców,107 mutacji,52 perturbacje scratch.
- [x] 5. Złożyć pełne ciało selektora kontekstu16:factor,admission,
  wariant,wspólna korekta,flagi,oceny,kwalifikacja i redukcja.
- [x] 6. Pętla wielu kandydatów ze wspólnym PRNG i skutkiem po całej
  redukcji;liczności0/1/2/5/11,odwrócona kolejność,duplikaty i pominięcia.
- [x] 7. Ciągły oracle dispatchera z pętlą i skutkiem:416/0,
  41599 RNG,510 wykonań ciała,54 przebiegi ze zwycięzcą,82 mutacje;
  8 współrzędnych komórek,416 perturbacji scratch,pełne obrazy40 graczy.
- [x] 8. Kolektor helpera:self-test32/0,29 zmian,normalne zakończenie
  fixture,przywrócone3/3 instrukcje,detach,error0.
- [x] 9. Samodzielny pomiar St.Pauli–ManUtd:live32/0,32 zmiany,
  komendy-1/43,PC53,bez RNG,12 mutacji,cleanup3/3,detach,error0.
  Gra na pauzie przy8 minucie,0–0;pełny selektor live pozostaje otwarty.
- [x] 10. Regresje tail24576/0 i iterator4096/0,kontrola pakietów
  Odin,manifesty i aktualizacja granic dowodu/TODO.

[Kontrakt,kod i odtworzenie](functions/action-selection-effect.md).
Następne:pozostałe konteksty i inicjalizacja006C87E0,pełny selektor live,
a następnie dalszy006CFE10. Dawne3b/4b/5b są częściowo domknięte:
pełna pętla i skutek są sprawdzone dla kontekstu16,pozostałe domeny nadal otwarte.

## Seria 1–10 — klasyfikacja, końcowa punktacja i wybór — 2026-10-24

To jest stan zleconej dziesiątki. Zaliczone podpunkty mają ograniczony,
jawny kontrakt; otwarte rozszerzenia poniżej nie są zaliczone jako wykonane.

- [x] 1. Klasyfikacja006C9613..006C978D i odrzucenie006C986B:
  24576/0,50118 RNG,1584 odrzucenia,103 mutacje,PC24/53/64.
- [x] 2a. Normalne ścieżki0070D690 dla17 komend:24576/0,
  67656 RNG,194 mutacje;komenda i oba bajty wyjściowe zgodne.
- [ ] 2b. Diagnostyczne/fatalne ścieżki helpera poza przyjętą domeną.
- [x] 3a. Sterowanie rzeczywistą pętlą:4096/0,11470 wizyt,
  4817 dopuszczeń do ciała,880 wejść w diagnostykęNULL,28 mutacji.
- [ ] 3b. Pełne ciało selektora dla wielu kandydatów w jednym przebiegu;
  test sterowania pętlą pomija punktację przez jawny adapter ciała.
- [x] 4a. Ciągła klasyfikacja→0070D690→losowania→kwalifikacja→zwycięzca:
  24576/0,148791 RNG,15105 kwalifikacji,11676 zmian,217 mutacji.
- [ ] 4b. Złożyć pełny selektor z inicjalizacją,wszystkimi kandydatami
  i skutkiem po wyborze006F56C0;obecny tail ma jednego kandydata.
- [x] 5a. Dispatcher do wyniku wyboru w006C9889:52/0,4809 RNG,
  6 wybranych celów,106 mutacji,52 perturbacje scratch.
- [ ] 5b. Skutek po wyborze006F56C0,dalsza akcja i pełny006CFE10.
- [x] 6a. Nowy kolektor klasyfikacji:self-test32/0,62 RNG,5 odrzuceń;
  liveHSV–Man Utd32/0,65 RNG,1 odrzucenie,36 mutacji.
  Przywrócono10/10 instrukcji,odłączono debugger,error0.
- [ ] 6b. Live całego selektora,kolejności kandydatów i końcowego zwycięzcy.
- [x] 7a. Kolejna próba flag live:5/0,cover0/flag0,cleanup7/7,error0.
  SparingHSV–Man Utd zakończony1–1;osobny obserwator wyjątków odłączony.
- [ ] 7b. Brakujące niezerowe gałęzie flag live i przyczyna wcześniejszej awarii.
- [x] 8a. Francuski przedrostekla/La z surowymi metadanymi0..5/default,
  także kodowaniem w starszych bajtach:384/0,20 mutacji.
- [ ] 8b. Pełna gramatyka,resolver rzeczywistych encji i konstrukcjaGUI.
- [x] 9a. Alias całego slotu przez jedną udaną realokację zachowującą
  adres:256/0,56 mutacji;oryginalnyCRT,retencja adresu sprawdzana.
  BlokOS jest większy od logicznej kolejki;nie jest to test przenoszącego wzrostu.
- [ ] 9b. Aliasy po przeniesieniu bufora,błędzie realokacji,dowolne
  nakładanie pamięci oraz pełne pule i dalszy rodzic.
- [ ] 10. Rzeczywisty event81:0 kandydatów w668 aktywnych rekordach
  po sparingu.Manager z nowego śladu212 trafień,cleanup4/4,error0;
  pełny event nadal nie wystąpił.

[Kontrakt i raporty](functions/action-target-tail.md).
Najbliższe:pełna pętla z ciałem dla wielu kandydatów,skutek006F56C0,
dalszy006CFE10 i kolektor całego wyboru. Ta seria nie zamyka etapu5.

## Seria 1–5 — punktacja celu i próba po meczu — 2026-10-24

- [x] 1a. Blok006C955D..006C9613:24576/0,PC24/53/64,
  27921 RNG,240 mutacji; baseline,arena,CW i TOP zgodne.
- [x] 1b. Redukcja zwycięzcy006C983C..006C986B:1024 sekwencje,
  32768 kroków/0,84 mutacje; remis zachowuje wcześniejszego gracza.
- [x] 1c. Dispatcher do006C9613:52/0,4770 RNG,75 mutacji,
  52 perturbacje scratch. Nie wybiera jeszcze rzeczywistego zwycięzcy.
- [ ] 1d. Klasyfikacja od006C9613,końcowa punktacja0070D690,
  rzeczywista pętla kandydatów i pełny selektor.
- [x] 2a. Kolektor punktacji:self-test32/0,104 RNG; live32/0,67 RNG,
  3 wywołania relacji i1 zmiana komendy;12/12 instrukcji przywróconych,
  debugger odłączony,error0. Relacja live jest obserwowanym wejściem.
- [x] 2b. Samodzielne zakończenie sparingu4–1 i przejście do28 lipca.
  Osobny obserwator wyjątków zakończył się z żywym procesem,error0;
  wcześniejsze zamknięcie nie powtórzyło się w tej próbie.
- [ ] 2c. Przyczyna poprzedniego zakończenia oraz brakujące gałęzie flag live.
- [x] 3a. Surowe nazwyFF/FF w9 językach:576/0,72 mutacje;
  odwzorowane dosłowne klamry po placeholderze,regresje zgodne.
- [ ] 3b. Pozostałe metadane,pełna gramatyka encji,resolver i GUI.
- [x] 4a. Alias wiadomości do całego slotu istniejącej kolejki:
  1024/0,126 mutacji; sprawdzany pełny obraz partycji i źródła.
- [ ] 4b. Aliasy przy zmianie rozmiaru,dowolne nakładanie pamięci,
  pełne pule Odin i dalsze ścieżki rodzica.
- [ ] 5. Aktywna81:brak kandydatów także po dalszym przewinięciu kariery;
  bieżący skan i cleanup śladu zapisane w raporcie autonomicznym.

[Kontrakt i odtworzenie](functions/action-target-score.md).
Najbliższe:klasyfikacja i końcowa punktacja od006C9613;pełny selektor
oraz rzeczywisty event81 nadal nie są zamknięte.

## Seria 1–6 — flagi celu i samodzielne sterowanie — 2026-10-24

- [x] 1a. Pełny blok006C949B..006C955D:49152/0,PC24/53/64,
  14925 RNG,104 mutacje;baseline,arena,CW i TOP zgodne.
- [ ] 1b. Dalsza punktacja od006C955D,pętla i zwycięzca.
- [x] 2a. Dispatcher→wspólna korekta→flagi:52/0,4764 RNG,
  66 mutacji,52 perturbacje scratch.6 wejść zcover2;nie pełny selektor.
- [ ] 2b. Rzeczywisty wybrany cel,dalsza akcja i pełne006CFE10.
- [x] 3a. Samodzielne wznowienie/pauza potwierdzone obrazem gry;
  po restarcie samodzielne wczytanie zapisu,dobór11 i kick-off sparingu.
- [x] 3b. Self-test flag32/0,35 RNG,7/7 przywróconych instrukcji,
  odłączenie,error0 i poprawne dalsze zakończenie fixture.
- [x] 3c. Nowy live w sparinguFC Bayern–Man Utd:32/0,10 RNG,
  49 mutacji,7/7 przywróconych instrukcji,odłączenie,error0.
  TylkoPC53,cover0 i wynikflag0;pełny selektor nadal otwarty.
- [ ] 3d. Pierwsza próba25/0 zakończona przy90min,error8,restored0:
  wyłącznie diagnostyka.Przyczyna nieustalona,nie oznaczona jako naprawiona.
- [x] 4a. FR/IT:neutralne100/100 i surowe nazwyFF/FF (-1/255):
  144/0,60 mutacji i zgodne poprzednie regresje.
- [ ] 4b. Pozostałe metadane,pełna gramatyka encji,resolver i GUI.
- [x] 5a. Osobny obraz każdej próby alokacji:3072/0,119 mutacji,
  dwie fale utraty/odzyskania i zgodne poprzednie warianty.
- [ ] 5b. Pełne pule Odin,dowolne aliasy,dalsze ścieżki rodzica.
- [ ] 6. Aktywna81:skany po restarcie0/516 i po przygotowaniu meczu0/618,
  15893staff,pool2800;manager z bieżącego śladu,cleanup4/4,error0.

[Kontrakt i ograniczenia](functions/action-target-flags.md).
Najbliższe:dalsza punktacja od006C955D,brakujące gałęzie flag live
i diagnostyka zakończenia poprzedniej gry.

## Seria 1–6 — pełne006CB780 i wspólna korekta — 2026-10-24

- [x] 1a. Pełne006CB780:6144/0,PC24/53/64,wyniki0/1/2,60 mutacji;
  arena,PRNG,CW i TOP bez zmian.
- [ ] 1b. Flagi006C949B..006C955D,dalsza punktacja,pętla i zwycięzca.
- [x] 2a. Dispatcher→006CB780→skan własnej strony do006C949B:
  52/0,4764 RNG,62 mutacje i52 perturbacje scratch.
- [ ] 2b. Rzeczywisty wybrany cel,dalsza akcja i pełne006CFE10.
- [x] 3a. Kolektor helpera:self-test32/0,wszystkie3 wyjścia i punkty helperów,
  7/7 instrukcji przywróconych,odłączenie,error0.
- [x] 3b. Rzeczywisty live32/0:6 callerów,w tym4 wywołania006C8CFE,
  4 progi,9 wywołań roli,5 odległości,22 mutacje,PRNG bez zmian.
  7/7 instrukcji przywróconych,debugger odłączony,error0.
- [ ] 3c. Wartości1/2 nie wystąpiły live;dalsze flagi i pełny selektor otwarte.
- [x] 4a. Francuskie/włoskie przyimki przy neutralnych metadanych100/100:
  48/0,42 mutacje;pozostałe metadane i pełna gramatyka nadal otwarte.
- [ ] 4b. Rzeczywiste metadane encji,pozostałe profile,resolver i GUI.
- [x] 5a. Jawny niejednorodny obraz świeżej alokacji:3072/0,119 mutacji,
  dwie fale utraty/odzyskania;regresje dotychczasowych filli zgodne.
- [ ] 5b. Pełne pule Odin,dowolne aliasy i dalsze ścieżki rodzica.
- [ ] 6. Aktywna81 live:nadal0 kandydatów w654 aktywnych rekordach.

[Kontrakt,raporty i odtworzenie](functions/action-target-cover.md).
Najbliższe:flagi od006C949B;uzupełnić live niezerowych wyników helpera.

## Seria 1–6 — wariant RNG(4), rodzaj akcji live i pamięć kolejki — 2026-10-24

- [x] 1a. Dopuszczony kandydat→RNG(4)→trzy bajty sterujące006C8CCC:
  12288/0,32049 RNG,wszystkie4 warianty,131 mutacji.
- [ ] 1b. Wspólna korekta006C8CCC,zależność006CB780,punktacja,pętla i zwycięzca.
- [x] 2a. Ciągły dispatcher→wariant:52/0,4764 RNG,59 mutacji.
- [ ] 2b. Rzeczywisty wybrany cel,dalsza akcja i pełne006CFE10.
- [x] 3a. Live32/0:18 akcji16 i14 akcji15,wszystkie4 warianty,
  3 granice0,143 mutacje.7/7 instrukcji przywróconych,odłączenie,error0.
- [ ] 3b. Live wspólnych korekt,wyboru zwycięzcy i dalszych skutków.
- [x] 4a. Francuskie profile z odwróconą kolejnością nazwLDB(1,0):48/0,
  42 mutacje,pełny bufor/wskaźnik,puste/długie/narodowe nazwy.
- [ ] 4b. Pozostałe profile,pełna gramatyka,resolver nazw i konstrukcja GUI.
- [x] 5a. Jawna zawartość świeżej alokacji:8 wartości,3072/0,119 mutacji;
  względemA5 różne liczniki w128 krokach i hashe w2688.
- [ ] 5b. Niejednorodne bufory,pełne pule Odin,dowolne aliasy i dalsze ścieżki rodzica.
- [ ] 6. Aktywna81 live:nadal0 kandydatów w654 aktywnych rekordach.

[Kontrakt,raporty i odtworzenie](functions/action-target-variant.md).
Następny krok:wspólny blok006C8CCC i jego zależność006CB780.

## Seria 1–6 — bramka kandydata, nowy mecz live i tłumaczenia — 2026-10-24

- [x] 1a. Selektor rodzaju16 i bramka006C8D8F: niezależnie73728/0,
  ciągły006C87E0→bramka12288/0,28488 RNG,107 mutacji.
- [ ] 1b. RNG(4) w006C8DEC,dalsza punktacja,pętla i wybór zwycięzcy.
- [x] 2a. Dispatcher→aktualizacja graczy→bramka:52/0,15 ocen,
  6 przejść/9 odrzuceń,4758 RNG,52 mutacje.
- [ ] 2b. Ciągła akcja po rzeczywistym wybraniu celu i pełne006CFE10.
- [x] 3a. Nowy mecz:32/0,14 przejść/18 odrzuceń,21 mutacji;
  5/5 instrukcji przywróconych,debugger odłączony,error0.
  Wspólna gałąź15/16/103; rodzaj callera nie był zapisywany.
- [ ] 3b. Live pełnego selektora i akcji,identyfikacja rodzaju i brakujące gałęzie.
- [x] 4a. Włoskie teksty dwuargumentowe i duński pomijający argument:
  48/0,42 mutacje,puste/długie/narodowe nazwy,bajty i wskaźnik wyniku.
- [ ] 4b. Pozostałe profile,pełna gramatyka,resolver nazw i konstrukcja GUI.
- [x] 5a. Dwie fale utraty i odzyskania kolejki:128×24=3072/0,
  119 mutacji,kontrola utraconych ownerów i ponowne użycie partycji.
- [ ] 5b. Pełny model pul Odin,dowolne wskaźnikowe aliasy i dalsze ścieżki rodzica.
- [ ] 6. Aktywna81 live:ponownie0 kandydatów,tym razem654 aktywne rekordy.

[Kontrakt,raporty i odtworzenie](functions/action-target-admission.md).
Następny krok:przyjęty kandydat→RNG(4) w006C8DEC. Nie jest to jeszcze pełny wybór celu.

## Seria 1–6 — współczynnik kandydata,32 live i pełny tekst English — 2026-10-24

- [x] 1a. Pierwszy współczynnik dostępnego kandydata006C8964..006C8B3C:
  12288/0 wPC24/53/64,16200 RNG,62 mutacje;471 rodzin zależnych od PC.
- [ ] 1b. Selekcja rodzaju akcji od006C8B3C, dalsza punktacja i wybór zwycięzcy.
- [x] 2a. Dispatcher→akcja→współczynnik:52/0,15 wywołań,4743 RNG,42 mutacje.
  Odwinięcie harnessu doED8E nie jest prawdziwym wyborem celu.
- [ ] 2b. Ciągła ścieżka z wybranym celem i pełnym006CFE10.
- [x] 3a.32 rzeczywiste oceny kandydatów/64 RNG/13 źródeł, replay32/0,
  44 mutacje.7/7 instrukcji przywróconych; debugger odłączony,error0.
- [ ] 3b. Live pełnego wyboru celu i dalszej akcji; brakujące odrzucenia/korekty.
- [x] 4a. Wszystkie17 obecnych szablonówEnglish/default:272/0 z gramatyką,
  pełnym buforem i zwracanym wskaźnikiem; ciągły renderer8192/0, razem83 mutacje.
- [ ] 4b. Inne języki, szersze nazwy i stany wejściowe, resolver i konstrukcja GUI.
- [x] 5a. Stare partycje używane po odzyskaniu bufora:128×12=1536/0,
  102 mutacje; hash i własność utraconego ownera zachowane.
- [ ] 5b. Pełny model pul Odin, dowolne wskaźnikowe aliasy i dalsze ścieżki rodzica.
- [ ] 6. Aktywna81 live:nadal0 kandydatów w671 aktywnych rekordach.

[Kontrakt i raporty](functions/action-target-factor.md).
Następna granica:selektor od006C8B3C. Stage-5 nadal otwarty.

## Seria 1–6 — brak celu, druga połowa i tłumaczenia — 2026-10-24

- [x] 1a. Akcja do0070ED8E z pełnym006C87E0 dla braku celu:12288/0,
  13068 odwiedzonych kandydatów odrzuconych przez warunki wejściowe,53 mutacje.
- [ ] 1b. Punktacja dostępnych kandydatów006C87E0 i dalsza akcja.
- [x] 2a. Ciągły dispatcher z pustym kubełkiem celu:52/0,4713 RNG,28 mutacji.
- [ ] 2b. Integracja ścieżek z wybranym celem i pełnym006CFE10.
- [x] 3a. Druga połowa:1 rzeczywiste wywołanie, replay1/0 i ujemna granica-50.
  Kolektor zakończony;9/9 instrukcji przywróconych, debugger odłączony.
- [ ] 3b. Live odrzucenia/korekta strony/zagnieżdżenia oraz nowy helper doED8E.
- [x] 4a. Sześć jednoargumentowych szablonów w9 tłumaczeniach:432/0;
  ciągły renderer+lookup+tekst:162/0. Razem48 mutacji i identyczne powtórzenia.
- [ ] 4b. Wieloargumentowe treści, pełna gramatyka wielojęzyczna i GUI.
- [x] 5a. Powtarzani odbiorcy, późna utrata i świeże odzyskanie kolejki:1024/0,
  90 mutacji. CRT:8 native workloadów,262144 alokacje,1024 pary grow/shrink.
- [ ] 5b. Pełny model pul Odin, dowolne aliasy i dalsze ścieżki pełnego rodzica.
- [ ] 6. Aktywna81 live:ponowne skany przed/po drugiej połowie bez kandydatów.

[Kontrakt, odtworzenie i ograniczenia](functions/stage5-action-followup.md).
To postęp w sześciu zakresach; pełne domeny i stage-5 nadal otwarte.

## Seria 1–5 — akcja do0070ED5F i pomiar live — 2026-10-24

- [x] 1. Port kolejnych dwóch losowań akcji:12288/0,29001 zdarzeń RNG,
  trzy precyzje x87,51 mutacji; koniec przed006C87E0.
- [x] 2. Dispatcher z rozszerzoną akcją:52/0,4713 zdarzeń RNG,
  identyczne powtórzenia i27 wykrytych mutacji.
- [x] 3. Rzeczywisty mecz:8 wejść akcji,24 losowania, replay8/0,
  232 wykryte mutacje;9 instrukcji przywróconych, debugger odłączony.
- [ ] 4. Aktywna reakcja81 live:0 kandydatów w671 aktywnych rekordach.
  Użytkownik ma tylko obecną karierę; nie modyfikowano jej w celu wymuszenia zdarzenia.
- [x] 5a. Angielska gramatyka:216/0; cztery nagłówki w9 tłumaczeniach:144/0.
- [ ] 5b. Pełna gramatyka wielojęzyczna, pozostałe treści3013 i GUI.

[Kontrakt, dowody i ograniczenia](functions/action-random-stage.md).
Pełna akcja i zamknięcie stage-5 nadal otwarte.

## Pełny419840 po utracie bufora — 2026-10-24

- [x] Nowi odbiorcy drugiej wysyłki:960/0 pełnego rodzica z odzyskaniem
  przez oryginalny CRT. Alokacja błędna1..8, pięć początkowych pojemności.
- [x] Istniejący odbiorca:960/0 stanów przed rzeczywistymC0000005 pod785F43;
  adres odczytu porównany, ograniczony do nieprzydzielonego zakresu<64KiB.
- [x] Wiadomości/kolejka/diagnostyka oraz wcześniejsze RNG/x87/relacje/lista/data
  porównane; stare utracone alokacje pozostają żywe i zachowują hash.
- [x]1920/0, identyczne powtórzenia,281mutacji wykrytych i7świeżych regresji.
- [ ] Dowolne aliasy/powtórzenia rodzica i duże przesunięcia od zerowej bazy.
  Przy większych przesunięciach nie można zakładać, że odczyt wywoła wyjątek.

[Kontrakt i granice](functions/parent-event-native-recovery.md),
[raport](experiments/parent-event-native-recovery-result.json).

## Nowa seria1–5 — renderer, pule i zdarzenie live — 2026-10-24

- [x] Zgodność EXE otwartego w Ghidrze `/older/cm0102.exe` z `game/cm0102.exe`:
  SHA-256 `0c78e7da6d0bcb4603fa179449bbe6d1b6b5e1c627a22c445d14d489bd9bff86`.
  Ghidra12.1.4/MCP7 na8089: dekompilacja działa. Starsza informacja o błędzie
  SleighLanguageDescription opisuje poprzednią konfigurację.
- [x] 1a. Oryginalny419C60/785830:16384/0 wyboru szablonu i odsyłaczy,
  w tym brak wywołania formattera dla nieobsługiwanych rodzajów.
- [ ] 1b. Pełna odmiana gramatyczna, zasoby innych języków i konstrukcja GUI.
- [x] 1c.96/0 pełnych buforów dla6 angielskich szablonów bez odmiany oraz
  3360/0 ciągłych419C60→66F4E0→CRT, z porównaniem tekstu i odsyłaczy.
  Lookup nazwy i konstrukcja GUI pozostają granicami; inne języki/odmiana otwarte.
- [x] 2a. CRT2/3:24 przebiegi fragmentacji, do16384 bloków;165888 początkowych
  bloków i26977536 zachowanych bajtów.8 profili inicjalizacji,3 faktyczne błędy
  OS i kontrola cleanup. Oryginalny memmove wymagał dodatkowych47 relokacji.
- [x] 2b.8 oryginalnych przebiegów błędów reserve/commit po rozgrzaniu puli,
  po32768 bloków, powrót do heap i kontrola całej zawartości.
- [ ] 2c. Pełny model alokatora pul Odin i szersze sekwencje błędów.
- [x] 3a.128 sekwencji po8 wysyłek:1024 kroki,256 kroków z utratą bufora,
  odzyskiwanie przez nowe partycje, zachowane stare alokacje/hashe/metadane.
- [x] 3b. Kanoniczny pełny419840:druga wysyłka odzyskuje bufor lub odczytuje
  nieprzydzielony adres<64KiB;1920/0.
- [ ] 3c. Szersze aliasy, powtórzenia i adresy zależne od mapowania.
- [x] 4a. Rzeczywisty expiry→historia→reakcja6→786090/2001:110 wejść,
  zgodny214-bajtowy payload w slocie29/ID30; indeks kontuzji unieważniony,
  wpis historii44 bajty rodzaju6. Cleanup4/4 i odłączenie potwierdzone.
- [ ] 4b. Aktywna81 live, wejścia/wyjścia/RNG i replay całego zdarzenia.
  Typ81 pomija archiwizację w62E700; wymaga osobnego scenariusza.
- [ ] 5. Pełny mecz:brak zintegrowanego silnika i dwóch pełnych śladów.
  OtwarteM1–M10 są zależnościami implementacji, nie samym zadaniem pomiarowym.

Nowe korpusy:20000/0, identyczne powtórzenia,394 wykryte mutacje,
7 świeżych regresji i records check; osobno8 native workloadów błędów regionów. To postęp w pięciu zakresach, nie pięć
zamkniętych punktów. [Zakres](functions/stage5-render-pools.md),
[raport korpusów](experiments/stage5-render-pools-result.json),
[dowód live i ograniczenia](experiments/recovery-observed-live-result.json).

## Punkty1–5 — kolejki/CRT/akcje/dostarczenie/live — 2026-10-23

- [x] Punkt1:640/0, w tym320 odzyskań bufora i320 kontrolowanych wyjątków
  C0000005 pod785F43/read214. Kontrola starego właściciela i wszystkich
  wiadomości/metadanych; nowy allow_recovery pozostaje jawną opcją modelu.
- [x] Punkt2:pełny419840 z oryginalnymi944CF1/945667/944E46;19200/0
  bazowych/krawędziowych (byte-identical doV/W) oraz9600/0 z błędami kolejki.
  90027 zapisów w domenie błędów, realne formatowanie diagnostyki.
- [x] Punkt3:4096/0 rzeczywistych784100/782B70 dla3013 i256/0
  splitpath/version/sprintf. Skorygowano rolę784100:obsługa akcji, nie tekst
  wiadomości. Zmapowany formatter419C60 pozostaje oddzielnym otwartym zakresem.
- [x] Punkt4:450/0 zainicjalizowanych pul CRT2/3 i przejść mały/duży blok.
  Mode2 malloc<=480, realloc małego bloku wymaga wyrównania<480;
  mode3 próg1016. Oryginalny memcpy z relokowanymi tablicami skoków.
- [x] Punkt5:12800/0 reakcji81 aż do końcowego broadcastu i wspólnego ring;
  2624/0 ciągłego expiry/historii/kolejki z oryginalnym CRT.
  Świeże dane izolowanej gry:6 wiadomości2001,12 zgodnych prywatnych replayów.
- [ ] Pozostałe granice:renderer419C60/lokalizacja, presja pamięci i błędy
  regionów CRT2/3, szersza kompozycja po wielu utratach/odzyskaniach bufora,
  pełny ślad expiry/history/aktywnej81 live i bramka pełnego meczu.

GhidraMCP7 działa na8089; endpointy dekompilacji zgłaszają błąd klasy.
Dekompilacja headless na osobnej kopii projektu readOnly zakończona sukcesem;
oryginalnego projektu i gry nie zmieniano.49666 nowych fixture w dziewięciu
korpusach; wszystkie powtórzenia identyczne,1115 mutacji wykrytych i28 świeżych
regresji bez różnic. Manifest aktualny i records check poprawny.

[Pełny zakres1–5](functions/stage5-next-five.md),
[raport odbiorczy](experiments/stage5-next-five-result.json).

## Punkt10 — późniejsze błędy alokacji i419AD0 — 2026-10-23

- [x] Dwa kolejne kontrakty: późniejsze błędy kolejki z realCRT oraz
  propagacja przez419AD0 z drugą trasąNULL/bez odbiorców.14960/0.
- [x] queue_heap_late:10880/0,90488 writes,86964 próby alokacji,
  8512 błędów (7888 po wcześniejszym sukcesie);61488 zapisów zachowanych
  mimo późniejszego błędu.1360 grup testowych, wszystkie16 pozycji błędu.
- [x] parent_queue_failure:4080/0,32160 writes,36480 prób alokacji,
  3840 błędów. Rodzic kończy wszystkie4080 prób;1920 drugich tras po
  błędzie (640 NULL,1280 bez odbiorców), bez sztucznego zatrzymania rodzica.
- [x] Uzupełniono port o7863F0(NULL)→globalB67A34=0 także bez allocation
  failure;40 takich kontroli. Nowy parent_event_followup_queue zachowuje
  wiadomość/counter/partycje i jawnie ogranicza trasę po utracie bufora.
- [x] Identyczne powtórzenia obu korpusów;3084 wykryte mutacje i25 świeżych
  regresji bez różnic. NativeABI/CW/TOP/SEH, zachowane prefiksy, stare bajty
  poza destinations, świeże sloty1..99 i własność sterty sprawdzone.
- [ ] Następne: po utracie bufora druga trasa z odbiorcą (osobno nowa/istniejąca
  partycja), pełny419840 z realCRT, formatter i diagnostyka tekstowa.
  CRT2/3/reakcja81/expiry/live/pełny mecz nadal otwarte.
  1360+510 kombinacji nie oznacza1870 kamieni TODO; etap5 nie jest zamknięty.

[Kontrakt i granice](functions/queue-heap-late.md),
[wyniki i25 regresji](experiments/queue-heap-late-result.json).

## Punkt10 — oryginalny CRT i pierwsza nieudana alokacja — 2026-10-23

- [x] Dwa nowe kontrakty: allocator/retry/ownership CRT mode0 i stan błędu
  kolejki3013.1000 kombinacji CRT ×8 fixture =8000/0; dodatkowo1920/0
  real785D40→CRT w trybach direct/broadcast/targeted.
- [x] CRT:1928 udanych alokacji OS,7928 wstrzykniętych błędów,4928 wywołań
  rzeczywistego dispatchera handlera (800 ujemnych zwrotów),200 free.
  Native preservation24618028 bajtów i rzeczywista własność HeapWalk zgodne.
- [x] Queue:1920 utraconych wskaźników;1536 starych alokacji nadal żywych.
  Partial start/next/total, NULL, message223, counter i globalB67A34 zgodne.
  Diagnostyka7680 wywołań adapterów; tekst diagnostyki nie jest portowany.
- [x] Port ma buffer_lost oraz jawne zerowanie globalnej flagi jako efekt.
  1920 dodatkowych sprawdzeń odrzucenia ponownego wejścia do modelu.
  To bramka modelu, nie dodatkowy guard w oryginale.
- [x] Identyczne powtórzenia,1052+281=1333 wykryte mutacje,23 świeże
  regresje poprzednich kontraktów i records check bez błędów.
- [ ] Kolejny zakres: późniejsza nieudana alokacja po udanych zapisach,
  propagacja przez rodzica, potem udany pełny rodzic z realCRT.
  Formatter/diagnostic text/CRT2/3/reakcja81/expiry/live nadal otwarte.
  To1000 domen testowych i dwa kontrakty, nie1000 kamieni TODO ani zamknięcie5.

[Kontrakt i granice](functions/crt-heap.md),
[wyniki i23 regresje](experiments/crt-heap-result.json).

## Punkt 10 — serie V1–V50 i W1–W50: rodzic z rosnącymi kolejkami — 2026-10-23

- [x] parent_event_grown łączy419840/419AD0/distributors/785D40 z tworzeniem
  partycji. Wspólne message/counter i relokowany bufor zachowane między dwiema
  dystrybucjami; bez resetowania start/next/unread/previous po pierwszej.
- [x] V1–V50:9600/0,7266 writes,6045 nowych partycji; W1–W50:9600/0,
  19116 writes,15774 nowych partycji. Refill8 miejsc, PC24/53/64.
- [x] 330+528=858 partycji utworzonych dopiero w drugim wywołaniu;
  348+1542=1890 użyć partycji utworzonej przez pierwsze. Allocation order,
  journal rozmiarów i całkowita pojemność zgodne; do16 nowych partycji.
- [x] Dwa identyczne korpusy;1635+1635=3270 mutacji wykrytych.
  Exact parent effects/destinations/message i block hashes porównane;
  native guards starego bufora i fresh slots2..99, ABI/CW/TOP/SEH,
  old/new allocation guards oraz observer equivalence zachowane.
- [x] Świeże21 regresji T/U/R/S/P/Q/O/N/M/L/K/J/I/H/G/F/active81/veto/gate/
  expiry/batch: wszystkie0 różnic; records check poprawny.
- [ ] Realloc945667 i parent944CF1 nadal są udanymi adapterami, a formatowanie
  pominięte przez actual human flags0. Oryginalny CRT/failure, formatter784100,
  diagnostyka, szersza polityka/aliasy, reakcja81/expiry/live są otwarte.
  V+W to100 domen, nie zamknięcie całego punktu10/stage5.

[Kontrakt V1–V50/W1–W50](functions/parent-event-grown.md),
[wynik V](experiments/parent-event-grown-base-result.json),
[wynik W](experiments/parent-event-grown-edges-result.json).

## Punkt 10 — serie T1–T50 i U1–U50: nowe partycje3013 — 2026-10-23

- [x] T1–T50: real785D40,5 starych pojemności ×10 profili braków;
  12800/0,10113 zapisów,10576 nowych partycji i8016 moving resizes.
- [x] U1–U50: real786780/7863F0 →785D40,2 tryby ×25 profili odbiorców;
  12800/0,19299 writes,17487 nowych partycji,16011 moving resizes.
  Do16 alokacji w fixture;1884 fixture z wieloma alokacjami.
- [x] 1280/608 nowych partycji powstało mimo późniejszego dedup wiadomości.
  Stare/orphan bloki, świeże sloty, destinations, metadane i allocation journal
  zgodne. Realclassification/copy/5FD210; formatter pominięty przez flags0.
- [x] Dwa identyczne korpusy;1673+1673=3346 mutacji wykrytych.
  Full native buffer/guard checks, block hashes i dokładne destinations;
  ABI/CW/TOP/SEH i observer equivalence zachowane.
- [x] Świeże19 regresji R/S/P/Q/O/N/M/L/K/J/I/H/G/F/active81/veto/gate/expiry/
  batch: wszystkie0 różnic; records check poprawny.
- [ ] 945667 to udany realloc adapter, nie oryginalny CRT/failure path.
  T/U są osobnymi próbami kolejek3013; kompozycja z rodzicem i dwiema
  dystrybucjami przy wzroście jest otwarta. Formatter, diagnostyka/live też.
  T+U to100 domen, nie zamknięcie całego punktu10/stage5.

[Kontrakt T1–T50/U1–U50](functions/parent-event-growing-queue.md),
[wynik T](experiments/parent-event-growing-queue-single-result.json),
[wynik U](experiments/parent-event-growing-queue-multi-result.json).

## Punkt 10 — serie R1–R50 i S1–S50: rodzic → ciągłe kolejki — 2026-10-23

- [x] Produkcyjny parent_event_delivered łączy419840/419AD0 z rzeczywistymi
  786780/7863F0/785D40/classification/copy/5FD210. Shared message/counter/
  positions/previous są zachowane pomiędzy dwoma wywołaniami dystrybucji.
- [x] R1–R50: guardy/topologie rodzica;9600/0,5865 writes,2265 dedup.
  S1–S50: aktywny rodzic ×25 profili odbiorców ×aux low/high;9600/0,
  15699 writes,6384 dedup i507 dwukrotnie zapisanych partycji po ID wrap.
- [x] Razem21564 real ring writes;540+1335 zapisów z drugiego wywołania.
  Counter wrap366/1014 fixture; next wraps114/198. Refill8 miejsc RNG.
- [x] Dwa identyczne korpusy;1601+1601=3202 mutacje wykryte.
  Dokładne wcześniejsze efekty rodzica i223-byte message/receivers/queue state
  porównane. Cały ring poza32 dopuszczonymi destinations bez zmian.
  ABI/CW/TOP/SEH, input/allocation guards i observer equivalence zachowane.
- [x] Świeże17 regresji P/Q/O/N/M/L/K/J/I/H/G/F/active81/veto/gate/expiry/batch:
  wszystkie0 różnic; records check poprawny.
- [ ] Domena existing16x100 i human flags0, więc formatter784100 niewykonany.
  Parent allocator/atexit/diagnostyka pozostają adapterami; auxiliary osobno.
  Nowe partycje, formatowanie, reakcja81/expiry/live i inne domeny są otwarte.
  R+S to100 domen, nie zamknięcie całego punktu10/stage5.

[Kontrakt R1–R50/S1–S50](functions/parent-event-delivered.md),
[wynik R](experiments/parent-event-delivered-base-result.json),
[wynik S](experiments/parent-event-delivered-edges-result.json).

## Punkt 10 — serie P1–P50 i Q1–Q50: wybór i16 kolejek3013 — 2026-10-23

- [x] P1–P50: rzeczywiste786780/7863F0, dwa tryby ×25 profili aktywności,
  primary/secondary kluby, null target i kontrolowane porażki785D40.
  12800/0,17446 selected,1339 stops; każdy ordinal1..16.
- [x] Q1–Q50: rzeczywiste785D40/classification/copy/5FD210,
  12800/0,22649 selected,10578 real ring writes i12071 deduplikacji.
  16 istniejących partycji ×100 slotów,113 position wraps,875 counter wraps.
- [x] Pełne message223, receiver order/returns/counter/partitions/destinations
  porównane. Cały ring poza dozwolonymi destinations bez zmian; input guards.
  ABI/CW/TOP/SEH zachowane, stany z/bez obserwatora zgodne.
- [x] P/Q powtórzone identycznie;1640+1640=3280 mutacji wykrytych.
  Świeże15 regresji O/N/M/L/K/J/I/H/G/F/active81/veto/gate/expiry/batch:0 różnic.
- [ ] P ma kontrolowane wyniki785D40; Q realne existing-ring writes.
  Są to osobne próby dystrybutora, jeszcze bez kompozycji419840/419AD0.
  Diagnostyka jest adapterem; Q używa real5FD210 przy human flags0,
  renderer784100 nie jest wykonywany. Alokacje/nowe partycje i live są otwarte.
  P+Q to100 domen, nie zamknięcie całego punktu10/stage5.

[Kontrakt P1–P50/Q1–Q50](functions/parent-event-distribution.md),
[wynik P](experiments/parent-event-distribution-route-result.json),
[wynik Q](experiments/parent-event-distribution-queue-result.json).

## Punkt 10 — serie N1–N50 i O1–O50: rzeczywisty419AD0 — 2026-10-23

- [x] N1–N50:10 wartości signed auxiliary+D ×5 układów odbiorców,
  guardy i dokładny payload3013/222 bajty; próg7500/7501, signed8 route,
  signed16 extra, równe/różne/null rekordy.12800/0,9600 prepared messages.
- [x] O1–O50: rzeczywiste419840 →419AD0, bez capture jego wejścia;
  9600/0,6000 wejść helpera,5400 przygotowanych wiadomości,6654 prób wysyłki.
  O obejmuje280845 RNG,54306 relacji,4200 appendów i1800 node failures.
- [x] N:10374 prób(3840 broadcast/6534 targeted,1026 null-targeted);
  O:6654 prób(915/5739,984 null-targeted). To helper attempts, nie queue delivery.
- [x] Dwa identyczne przebiegi N/O;500+2373=2873 mutacji wykrytych.
  Pełny stan z/bez obserwatorów zgodny, ABI/CW/TOP/SEH i guardy zachowane.
  Refill8 miejsc; payload i odbiorcy zgodne wPC24/53/64.
- [x] Świeże13 regresji M/L/K/J/I/H/G/F/active81/veto/gate/expiry/batch;
  wszystkie0 różnic; records check poprawny.
- [ ] Nowa granica786780/7863F0: ciała niewykonane, argumenty przechwycone.
  O wymaga separate auxiliary: source61==source niszczy name pointers+8/+C
  czytane przez419AD0. CRT allocator/atexit są adapterami jak w M.
  Reakcja81/expiry/outer queue/live i pozostałe domeny są otwarte.
  N+O to100 domen, nie zamknięcie całego punktu10/stage5.

[Kontrakt N1–N50](functions/parent-event-followup.md),
[Kontrakt O1–O50](functions/parent-event-complete.md),
[wynik N](experiments/parent-event-followup-result.json),
[wynik O](experiments/parent-event-complete-result.json).

## Punkt 10 — serie L1–L50 i M1–M50: daty i rzeczywista lista — 2026-10-23

- [x] L1–L50:10 lat ×5 dni, po256 fixture;54C5B0 dodatnia gałąź,
  pięć aliasów, cold/warm inicjalizacja i16-bitowe zawijanie dnia/roku.
  12800/0;6400 inicjalizacji,7088 zmian roku,1400 ujemnych wynikowych dni.
- [x] M1–M50: od oryginalnego wejścia419840 przez liczby/klub/datę do listy
  i przekazania419AD0; bez poprzednich checkpointów41994E/4199FB.
  9600/0,280845 RNG,54306 relacji,5400 polityki. Wszystkie czasy i8 refill sites.
- [x] 4200 rzeczywistych appendów68D0D0/68CFC0 z12-bajtowym payloadem;
  1800 odmów alokacji węzła (600 empty/1200 nonempty),10200 prób alokacji.
  Oryginalny allocator CRT zastąpiony adapterem guarded WindowsHeap.
- [x] 6000 przechwyceń419AD0;route1/2/4, explicit/fallback club i duration
  zgodne.1200 fixture z drugim wejściem, w tym600 po udanym czwartym węźle.
- [x] L/M powtórzone identycznie;432+2123=2555 mutacji wykrytych.
  ABI/CW/TOP/SEH i guardy buforów/alokacji zachowane; pełne stany z/bez
  obserwatorów zgodne. Rejestracja atexit przechwycona, bez host registration.
- [x] Świeże11 regresji: K9600/0,J12800/0,I38400/0,H/G po12800/0,
  F/active81/gate/batch po10240/0,veto20480/0,expiry routing2624/0.
- [ ] Granica419AD0: argumenty przechwycone, ciało helpera niewykonane.
  Inne partycje/parent-club, CRT allocator, ujemne daty, payload allocation
  failure, kompozycja reakcji81/expiry/outer dispatcher i live są otwarte.
  L+M to100 domen, nie zamknięcie całego punktu10/stage5.

[Kontrakt L1–L50](functions/parent-event-date.md),
[Kontrakt M1–M50](functions/parent-event-registered.md),
[wynik L](experiments/parent-event-date-result.json),
[wynik M](experiments/parent-event-registered-result.json).

## Punkt 10 — seria K1–K50: kompozycja I+J od wejścia00419840 — 2026-10-23

- [x] Produkcyjny `parent_event_combined`: guardy/liczby/klub konsumują jeden
  stan RNG. Oryginalne wejście00419840, bez adaptera/checkpointu przy41994E.
- [x] K1–K50:10 topologii ×5 układów relacji, po64 fixture ×PC24/53/64;
  9600/0. Guard prefiksu zatrzymuje również relacje/politykę części klubowej.
- [x] 6000 aktualizacji,274845 losowań,54306 relacji,5400 decyzji polityki.
  1200 fixture z drugim wywołaniem; idempotencja bez kolejnych efektów.
- [x] 1200 refillów we wszystkich6 miejscach RNG. Dokładne f80/EDX:EAX,
  słowa/flaga, relacje/wywołania i końcowy generator porównane z oryginałem.
- [x] Dwa identyczne przebiegi;2129 mutacji wykrytych. Obserwatory zachowują
  pełne osoby/aux/flagi/relacje/RNG; ABI/ESP/nieulotne rejestry/CW/TOP/SEH
  i guardy zachowane dla powrotu przez checkpoint do oryginalnego epilogu.
- [x] Świeże regresje: J12800/0,I38400/0,H/G po12800/0,
  F/active81/gate/batch po10240/0,veto20480/0,expiry routing2624/0.
- [ ] Granica4199FB: prywatny JMP do419AB9 przed datami/listą.
  Dalsze daty/lista/419AD0, inne partycje/parent-club, reakcja81/outer dispatcher,
  expiry/history i live są otwarte. To50 domen kompozycji, nie cały punkt10.

[Kontrakt K1–K50](functions/parent-event-combined.md),
[wynik](experiments/parent-event-combined-result.json).

## Punkt 10 — seria J1–J50: relacje/skład rodzica00419840 — 2026-10-23

- [x] Port fragmentu0041994E..004199FB: wpisy negatywne source/CF/BF,
  rzeczywista polityka600A50(club,1,1,0,0) w ograniczonej partycji,
  wszystkie50 miejsc rosteru i short-circuit losowań signed8(+59/+5B).
- [x] J1–J50:10 topologii rosteru ×5 układów relacji, po256 fixture.
  Null/self, wszystkie pozycje, powtarzające się osoby i wspólne bloki relacji.
- [x] 12800/0;548391 losowań,111078 wywołań relacji,11520 decyzji polityki,
  21969 zmienionych bloków.47107 zerowych bound bez przesunięcia RNG.
- [x] Refill w każdym z3 miejsc, wszystkie replacement choices0..2;
  dwukrotnie identyczny korpus;1364 mutacje wykryte. Porównano przebiegi
  z obserwatorami/bez; stos/CW/TOP/SEH i guardy osób/klubu/relacji zachowane.
- [x] Świeże regresje: I38400/0,H/G po12800/0,F/active81/gate/batch
  po10240/0,veto20480/0,expiry routing2624/0; records check poprawny.
- [ ] Granica: adapter wejścia przy41994E i prywatny RET przy4199FB;
  pełne ABI00419840 i kompozycja I+J nie są dowiedzione. Inne partycje,
  parent traversal, daty/lista,419AD0, outer dispatcher i live są otwarte.

[Kontrakt J1–J50](functions/parent-event-club.md),
[wynik](experiments/parent-event-club-result.json).

## Punkt 10 — seria I1–I50: prefiks rodzica00419840 — 2026-10-23

- [x] Port guardów i trzech signed16 przeliczeń source61+B/+9/+D,
  flagi idempotencji i uporządkowanego RNG41; dokładna arytmetyka x87.
- [x] 50 domen ×256 fixture ×PC24/53/64:38400/0,33792 aktualizacje,
  101376 losowań. Porównane dokładne f80 przed ftol oraz pełne EDX:EAX.
- [x] Null/count/flag guardy, skrajne słowa, refill w każdym miejscu,
  alias source61==source i powtórne wywołanie bez nowych losowań.
- [x] Dwa identyczne przebiegi;1198 mutacji wykrytych. Zachowane ABI,
  CW/TOP/SEH, kontekst, sąsiednie rekordy i flagi; audyt bajtów PE.
- [x] Świeże regresje: H/G po12800/0, F/active81/gate/batch po10240/0,
  veto20480/0, expiry routing2624/0; records check poprawny.
- [ ] Zakres kończy się przy0041994E: prywatny JMP do oryginalnego epilogu.
  Relacje klubowe, daty/lista i00419AD0 oraz spięcie parent reaction są otwarte.
  To50 domen prefiksu, nie ukończona cała funkcja ani cały punkt10.

[Kontrakt I1–I50](functions/parent-event-prefix.md),
[wynik](experiments/parent-event-prefix-result.json).

## Punkt 10 — seria H1–H50: reakcja81 → pełny updater → nestedBC0 — 2026-10-23

- [x] Nowy produkcyjny port biblioteczny `records.notify_reaction_81_full`
  uruchamia pełny updater przy każdym usunięciu flagi, zachowując pośrednie
  player/mapping/morale/gate/cache przed dalszymi decyzjami i RNG reakcji.
- [x] H1–H48: sześć konfiguracji updatera (normalna/type5/4E/49/4F/gate hit)
  × osiem subsetów20000/20/40. Każda domena ma256 przypadków.
- [x] H49/H50: aktywny nestedBC0 dispatcher i rzeczywista kolejka100 slotów,
  refill RNG oraz alias player==source61. Starszy type5-only API bez zmian.
- [x] 12800 przypadków /0 różnic,93032 ordered RNG,17958 rzeczywistych
  wywołań metod,2013 nested events:1190 po pierwszej,748 po drugiej i75
  po trzeciej metodzie.467 rzeczywistych zapisów do kolejki w H49/H50.
- [x] Migawki80 bajtów gracza/mapowania, gate/cache i eventu po KAŻDEJ
  metodzie porównane z oryginałem; dopiero potem boost/clamp morale i atrybuty.
  Wszystkie4 attribute choices, max12 draws i refill na11 callsites pokryte.
- [x] Powtórzenie identyczne;3349 mutacji wykrytych. Natywne przebiegi
  z obserwatorami/bez zgodne co do pełnego gracza/ringu, relacji, tabel,
  wiadomości, cache i RNG. ABI/x87/SEH i guardy sąsiednich rekordów zachowane.
  Mutacje zmieniają pojedynczy bajt w jednym pliku, bez tysięcy pełnych kopii.
- [x] Świeże regresje: G12800/0,F/E po10240/0,active81/batch po10240/0,
  veto20480/0,gate10240/0,expiry/parent-alternate2624/0; records check poprawny.
- [ ] Granica: final outer reaction notification nadal przechwycona przed786090,
  a nie dostarczona do kolejki. AD9C6C=null; rodzic00419840, połączenie
  expiry/history, szersze residual flags/aliasy, nowa alokacja/partycje i live
  pozostają otwarte. H to50 domen tej kompozycji, nie50 głównych zadań stage5.

[Kontrakt H1–H50](functions/notify-reaction-full.md),
[wynik](experiments/notify-reaction-full-result.json).

## Punkt 10 — seria G1–G50: pełny normalny prefiks867240 i metoda8674E0 — 2026-10-23

- [x] G1–G10: granice count, mapping−1/−2/INT_MIN, masked type05/45/85/C5,
  rozstrzygnięcie do innego wiersza gracza i rzeczywisty cache token0..8.
- [x] G11–G20: source61/clubID/4E/49, pełny866F60 i CF identity bypass.
  Prefiks działa od początku867240; nie zakłada wcześniejszego przejścia guardów.
- [x] G21–G30: D3 bypass,4F highbits70/7F, brak bitu40, null/empty/wrong
  lookup i gate hit; rzeczywisty stale cursor reset i zachowanie pozostałych flag.
- [x] G31–G40: wrapped44, signed3D/unsigned3E, siedem recursive masks,
  wszystkie128 subsetów; metody20/20000/40/80000000 i ich wcześniejszy stan flag.
- [x] G41–G50: nieobecny mask nadal uruchamia update/cleanup; obie pary
  schedule i first-only; cleanup mimo type5/4E/veto/gate early exit;
  aktywny postprocessing i kolejność siedmiu recursive cleanupów przed outer20.
- [x] 50×256=12800 przypadków /0 różnic,5120 events,17280 lookup calls,
  8064 cleanups. Nowy produkcyjny `records.player_update_full` składa pełny
  prefiks, istniejący veto/gate/event/ring/post i ogon oraz metodę8674E0.
  Rzeczywiste helpery natywne; obserwowane wyniki nie są wejściami portu.
- [x] Powtórzenie identyczne;1117 mutacji wykrytych. Natywne wywołania
  z obserwatorami/bez zgodne co do ringu, graczy, listy, flag, metadanych,
  cache i scratch; ABI/x87/SEH oraz guardy sąsiednich rekordów zachowane.
  8448 veto calls (1280 true),6144 gates (1024 hits),4480 recursive updates,
  2508 ring copies i2612 duplicate skips;424 postprocessor calls.
- [x] Świeże regresje: F/E/D po10240/0, veto20480/0, gate10240/0,
  active81 10240/0, post2001 4096/0, expiry/parent-alternate2624/0.
- [ ] Integracja całej reakcji81 z tym updaterem (pośrednie morale/flags/mapping
  i ordered RNG), alokacja/nowe partycje BC0, szersze aliasy oraz continuous
  reaction→expiry/queue/live pozostają otwarte.50 domen to podpunkty jednego
  kamienia milowego updatera, nie50 głównych punktów stage5.

[Kontrakt G1–G50](functions/player-update-full.md),
[wynik](experiments/player-update-full-result.json).

## Punkt 10 — seria F1–F10: aktywne postprocessing BC0 — 2026-10-23

- [x] F1–F5: rzeczywiste784100/782B70, kontrola wyłączona, word1/0100,
  managerflag1/80000000/FFFFFFFF z rzeczywistego005FD210 i ośmiu human rows.
- [x] F6/F7: dwa wywołania z różnymi klubami lub aliasem tego samego klubu.
  Rzeczywisty0053B900 dostaje rekord klubu (nie zawodnika); club.id względem
  AE235C−2*AE2350, oba wyniki porównane dla każdego wywołania.
- [x] F8/F9/F10: duplicate pomija enabled postprocessing; wrap99 z dwoma
  wywołaniami; pełny natywny867240→event→queue→post→tail i recursive cleanup.
- [x] 10240 przypadków /0 różnic,5692 kopie,4548 duplicate skips,
  8764 postprocessor/renderer calls,1172 true policy results,7168 recursive updates.
  BC0 renderer zawsze zwraca0, callback null, tylko scratch[0] zmieniony;
  pozostałe1999 bajtów i cała tablica human manager bez zmian.
- [x] Identyczne powtórzenie,739 mutacji wykrytych; obserwowany/nieobserwowany
  oryginał zgodny.2594 instrukcje i266 relokacji post/renderer sprawdzone
  z niezależnym dekoderem/PE; ABI/x87/SEH i guardy buforów zachowane.
  Świeże regresje: E10240/0,D10240/0,post2001 4096/0,active81 10240/0,
  expiry/parent-alternate2624/0. Records check poprawny.
- [ ] BC0 nie dochodzi do dalszego formatowania/callbacka ani00419840
  w sprawdzonej domenie; nie traktować tego jako portu00419840 lub innych typów.
  Następne: pełny prefiks867240 w produkcyjnej reakcji81, alokacja/nowe partycje
  w kompozycji BC0, szersze aliasy i ciągła reakcja→expiry/queue/live.

[Kontrakt F1–F10](functions/player-event-post.md),
[wynik](experiments/player-event-post-result.json).

## Punkt 10 — seria E1–E10: zdarzenie gracza → aktywna kolejka — 2026-10-23

- [x] E1/E2: rzeczywisty004D9460→7861E0→785D40→786010; równość
  handler.id==count−16 wpuszcza do aktywnego odbiorcy. Oryginalna klasyfikacja
  BC0→class4→byte0, pełna kopia223 bajtów do prywatnego ringu.
- [x] E3/E4/E5: aliasy rekordów nazw, licznik sequenceFFFFFFFF→0,
  aktualizacja źródła/licznika przed duplicate skip; dedykowany E5 zawsze pomija copy.
- [x] E6/E7/E8/E9: overwrite marker0/nonzero, unread, wszystkie100 pozycji,
  zawijanie99 i niezerowy start100/200; inne299 slotów/15 partycji bez zmian.
- [x] E10: pełny oryginalny867240→event→active queue→tail, następnie
  siedem rzeczywistych rekurencyjnych update/cleanup; Odin składa gate/event/ring/tail
  od8672F8, bez podstawienia przechwyconych wyników helperów.
- [x] 10240 przypadków /0 różnic,6208 kopii,4032 duplicate skips,
  4096 zawinięć sequence,1074 ring wraps,7168 recursive updates.
  Powtórzenie identyczne;691 mutacji wykrytych. Obserwowany/nieobserwowany
  oryginał zgodny co do pełnego ringu, graczy i metadanych; ABI/x87/SEH zachowane.
  Świeże regresje: queue2001 4096/0, gate10240/0, veto20480/0,
  active81 10240/0, expiry/parent-alternate2624/0; records check poprawny.
- [ ] Otwarte: formatowanie784100 i przechodnie00419840, nowa alokacja/partycje
  w tej integracji, pełny prefiks updatera w porcie reakcji, szersze aliasy,
  ciągła reakcja→expiry/queue oraz live. Ta seria zamyka istniejący ring
  dla BC0 z formatting word0/managerflag0, nie pełny graf kategorii12/stage5.

[Kontrakt E1–E10](functions/player-event-queue.md),
[wynik](experiments/player-event-queue-result.json).

## Punkt 10 — seria D1–D10: gate miss, zdarzenie i ogon updatera — 2026-10-23

- [x] D1–D5: port normalnego `004D9460`, konstruktor/date copy i siedem
  rzeczywistych parametrów: klub, źródło, trzy nazwy (także aliasy), poprzednie
  flagi i signed player3F>1. Porównane wszystkie223 inicjalizowane bajty eventu.
- [x] D6/D7: rzeczywisty `007861E0` z brakiem handlera lub nieaktualnym
  handlerem1..4 poniżej count−16; aktywny handler jest poza zakresem API.
- [x] D8/D9: ciągły oryginalny `00867240` przekracza wcześniejszą granicę
  gate(hit): brak bitu40 albo rzeczywista lista/wrong type → miss → event → tail.
- [x] D10: siedem rzeczywistych rekurencyjnych aktualizacji i cleanupów
  w kolejności10,1,4,8,100,80,10000; rekurencja kończy na wyczyszczonym4E.bit8.
  Dwa schedule pairs, wrapped44, unsigned3E i signed3D zgodne.
- [x] 10240 przypadków /0 różnic,3072 ciągłe oryginalne updatery,
  71680 parameter writes,7168 recursive updates; identyczne powtórzenie,
  436 mutacji wykrytych. Obserwowany/nieobserwowany oryginał zgodny.
  533 instrukcje/45 relokacji sprawdzone; bufory, dokładny cache pointer,
  ABI/x87/SEH zachowane. Świeże regresje: gate10240/0, veto20480/0,
  active81 10240/0, expiry/parent-alternate2624/0; records check poprawny.
- [ ] Produkcyjny port składa gate/event/tail od8672F8; pełny prefiks
  guardów867240 w ścieżce reakcji pozostaje do integracji. Aktywny785D40,
  przechodnie00419840, szersze aliasy i reakcja→queue/expiry/live otwarte.
  Dziesięć podpunktów tej serii nie zamyka punktu10 ani stage5.

[Kontrakt D1–D10](functions/player-update-event.md),
[wynik](experiments/player-update-event-result.json).

## Punkt 10 — seria C1–C10: gate008C5450 i rzeczywista lista — 2026-10-23

- [x] Pełny `records.player_record_gate`:008C5450→004CCA30→0068D1B0.
  C1–C5: brak bitu40, null/empty list, null payload z następnikiem i miss ID/typ.
  C6–C9: pierwsze/środkowe/ostatnie trafienie, duplikaty, opcjonalny wynik,
  rzeczywisty stride club581, reset kursora i nieliniowe łańcuchy.
- [x] C10:1024 ciągłe oryginalne metody→update→veto(false)→gate(hit)→cleanup,
  poza type5 i poza guardem4F==70. Oryginalne lookup/iterator zwracają
  rzeczywisty rekord; brak podstawiania wyniku helpera.
- [x] 10×1024 =10240 przypadków /0 różnic;4352 trafienia,22914 iterator calls.
  Powtórzenie identyczne,1078 mutacji wykrytych. Obserwowany/nieobserwowany
  oryginał zgodny co do końcowego stanu. Wszystkie4 adresy klubów sprawdzone.
- [x] 72 instrukcje i2 relokacje sprawdzone niezależnym dekoderem/PE.
  Kursor, flag byte, rzeczywisty matched pointer, wyjście/call counts i caller
  flags/cache/cleanup zgodne; pełne guardy buforów oraz ABI/x87/SEH zachowane.
  Regresje świeżych checkerów: veto20480/0, aktywna81 10240/0, parent2624/0;
  records/syntax/hash/diff check poprawne.
- [ ] Odin portuje gate/lookup/iterator; C10 jest walidacją oryginalnego
  callera w opisanej domenie, nie pełnym produkcyjnym portem metody/update.
  Gate miss→004D9460 i pełny updater,00419840, reakcja→queue/expiry/live otwarte.

[Kontrakt C1–C10](functions/player-record-gate.md),
[wynik](experiments/player-record-gate-result.json).

## Punkt 10 — seria B1–B10: pełny00866F60 i caller poza type5 — 2026-10-23

- [x] Pełny `records.player_update_veto`:287 instrukcji, brak callees/RNG.
  B1–B4: CF/D3/zero flags, signed modulo256 score, morale/aux-word5750/7250,
  siedem grup flag i kary count. B5–B9: wszystkie uporządkowane warunki veto,
  signed granice atrybutów i końcowa relacja morale/source59.
- [x] B10: rzeczywisty008674E0→00867240→00866F60→00549D60 poza type5.
  2048 wywołań callera, oba wyniki helpera; no-veto kończy na dalszym guardzie
  player4F highbits70. Bez podstawiania wyników helperów.
- [x] 10×2048 =20480 przypadków /0 różnic,10245 vetoes. Natywnie porównane
  DL/CL i konkretny exit: wszystkie11 true exits oraz false, count0..7,
  255 różnych score bytes. Powtórzenie identyczne,684 mutacje wykryte;
  obserwowany/nieobserwowany oryginał zgodny co do końcowego stanu.
- [x] Źródła/gracze/club/aux/mapping guardy, oryginalny cache/cleanup,
  ABI/x87/SEH zachowane. Regresja świeżych checkerów: aktywna81 10240/0,
  parent/alternate2624/0; records/syntax/hash/diff check poprawne.
- [ ] Pełne00867240 po wszystkich guardach,00419840, ciągła reakcja→queue/expiry
  i live nadal otwarte; aktywna81 API zachowuje swój wcześniejszy zakres type5.

[Kontrakt B1–B10](functions/player-update-veto.md),
[wynik](experiments/player-update-veto-result.json).

## Punkt 10 — seria A1–A10: aktywna reakcja81 — 2026-10-23

- [x] A1/A2/A3: trzy flagi20000/20/40, ich oddzielne pary RNG oraz
  oryginalna metoda008674E0. Usunięto7946 flag w całym korpusie.
- [x] A4: wspólne flagi, kolejność metod i00549D60; przy dwóch identycznych
  maskach czyszczona jest tylko pierwsza para pól tabeli pomocniczej.
- [x] A5: signed morale+15 z clamp[-100,100], także bez usuniętej flagi;
  sam boost morale pozostawia reaction0, nie uruchamia helperów relacji.
- [x] A6: rzeczywiste helpery membership/removal/insertion managera
  w aktywnej81, pełne listy i zagnieżdżone RNG(3).
- [x] A7/A8: signed word source61+B względem7250, korekta limitu o5,
  wszystkie cztery wybory RNG(4) i signed granice bajtów1/20.
- [x] A9: source61==player, po boost/clamp zmniejszenie tego samego+44.
- [x] A10: pełny ślad do12 losowań; refill na11 miejscach. Osobny trace16
  bez zmiany istniejącego shared trace8 i jego użytkowników.
- [x] 10×1024 =10240 przypadków /76190 losowań /0 różnic. Powtórzenie
  identyczne, obserwowany oryginał zgodny z nieobserwowanym;5397 mutacji.
  279 instrukcji helperów gracza i19 relokacji sprawdzonych dekoderem/PE.
  Oba wpisy tabeli, obie listy relacji, source/player/aux i cache lookupu zgodne.
  Zachowane guardy sąsiednich rekordów, nazw/klubu/managera oraz ABI/x87/SEH.
- [x] Regresja świeżych checkerów: poprzednia seria10240/0, club7680/0,
  parent/alternate2624/0; package records check, syntax/hash/diff poprawne.
- [ ] Zakres ograniczony: player+35 low6bits=5 i globalAD9C6C=null.
  Oryginalny00867240 wykonuje realny lookup/cache i wychodzi na tym guardzie;
  pełne przeliczenie gracza,00419840, szersze aliasy oraz queue/expiry/live otwarte.

[Kontrakt A1–A10](functions/notify-reaction-active.md),
[wynik](experiments/notify-reaction-active-result.json).

## Punkt 10 — seria R1–R10: aliasy, refill RNG, fallback81 — 2026-10-23

- [x] R1: współdzielone rekordy relacji przy różnych source/manager.
- [x] R2/R3: source==manager dla obu znaków efektu;00547AF0 odrzuca self,
  00547A10 nie. Porównane oba widoki wspólnego rekordu i duplikaty.
- [x] R4/R5/R6: rzeczywiste odnowienie RNG w pierwszym, zewnętrznym
  i zagnieżdżonym losowaniu. Oryginalny0090CFC0 i CRT00946A04;
  1024+1024+972 zaobserwowane odnowienia na pięciu miejscach wywołania.
- [x] R7/R8: typ81 wykonuje rzeczywisty004CF5A0; odrzucenia id>=count
  i mapowania -1/-2/INT_MIN. Wynik resolvera przechwycony i porównany.
- [x] R9/R10: rzeczywiście znaleziony gracz0..7, następnie brak source+61
  albo brak klubu; port przygotowuje reaction0/effect1 i zużywa jeden RNG.
- [x] 10×1024 =10240 przypadków /16881 losowań /0 różnic. Powtórzenie
  identyczne, obserwowany oryginał zgodny z nieobserwowanym;2062 mutacje.
  Wiadomość, obie tabele, obie listy, helpery, RNG i resolver zgodne.
  Guardy źródeł/klubu/managera/graczy/source61 oraz ABI/x87/SEH zachowane.
- [x] Regresje świeżych checkerów: no-club3072/0, club7680/0,
  parent/alternate2624/0; records check, syntax/hash/diff check poprawne.
- [ ] Pełna aktywna reakcja81, częściowo nachodzące aliasy, integracja
  kolejki/expiry i dowód live nadal otwarte. Seria nie zamyka stage5.

[Kontrakt dziesięciu podpunktów](functions/notify-reaction-batch.md),
[wynik](experiments/notify-reaction-batch-result.json).

## Punkt 10 — reakcje77–80 z klubem i rzeczywistymi relacjami — 2026-10-23

- [x] `records.notify_reaction_with_club`: obecny klub, opcjonalny direct
  manager i rekordy relacji. Oracle wykonuje pełny00630EE0, rzeczywiste
  membership/removal/insertion00547840/810,00547C50/C10,00547A10/AF0 oraz RNG.
- [x] 7680 przypadków /9575 losowań /0 różnic. 20 profili obejmuje brak
  managera/dodatkowych rekordów, puste/częściowe/pełne listy i duplikaty.
  Porównane wiadomość, obie tabele, obie listy, kolejność helperów i ślad RNG.
- [x] 603 zmiany list źródła;73 zagnieżdżone RNG(3) z wynikami0/1/2
  w obu helperach;171 RNG(0) bez przesunięcia kursora. Powtórzenie identyczne,
  obserwowany oryginał zgodny z nieobserwowanym;1752 mutacje wykryte.
- [x] 270 instrukcji sześciu helperów zweryfikowane niezależnym dekoderem
  i bajtami PE. Zachowane źródło/nazwy/klub/manager/guardy oraz ABI/x87/SEH.
  Regresja świeżych checkerów: no-club3072/0, parent/alternate2624/0;
  package records check i diff check poprawne.
- [ ] Pozostają aliasy source/manager i współdzielone rekordy relacji,
  type81, refill RNG, ciągła kolejka/expiry i dowód live.

[Kontrakt](functions/notify-reaction-club.md),
[wynik](experiments/notify-reaction-club-result.json).

## Punkt 10 — reakcje77–80 bez klubu, oryginalny RNG — 2026-10-23

- [x] `records.notify_reaction_no_club`: typy77–80, first0/1/128/255,
  null source club/nation, route1. Oryginalny pełny00630EE0, konstruktor,
  settery i RNG; dispatcher jest granicą przechwytującą222 bajty.
- [x] 3072 przypadki /3189 losowań /0 różnic; porównane pełne obie tabele,
  wiadomość, ślad i końcowy RNG. Powtórzenie identyczne; obserwator nie zmienia
  wyniku oryginału. 750 mutacji wykrytych, źródło/nazwy/ABI/x87/SEH zachowane.
- [x] RNG(4) daje wszystkie0..3;5 zawinięć bajtu; efekty+1 w12, -1 w45
  przypadkach. Oryginalna tabela51000 wartości sprawdzona bajtami EXE.
- [x] Regresja świeżych checkerów: przygotowanie4096/0, parent/alternate2624/0;
  package records check oraz diff check poprawne.
- [ ] Dalej: klub obecny i realne helpery relacji z managerem, type81,
  refill RNG oraz złożenie reakcji z kolejką/expiry. Bez dowodu live.

[Kontrakt](functions/notify-reactions.md),
[wynik](experiments/notify-reaction-result.json).

## Punkt 10 — kontrakt reakcji kategorii12 — 2026-10-23

- [x] Audyt statyczny `00630EE0`: 521 instrukcji zgodnych z niezależnym
  dekoderem/bajtami EXE, 128 wpisów kategorii, 24 kotwice gałęzi.
  Typy77–81, 18 miejsc RNG; rozdzielone first0/nonzero i signed AX.
- [x] Spisane zapisy stride31/79, bezwarunkowe kasowanie globalnego bitu
  dla nonzero-first77–80, oba strażniki pozytywnej reakcji77 oraz
  effect1/-1 ustawiany przed sprawdzeniem club. Type81 może ominąć dispatcher.
- [x] Powtarzalny skrypt audytu i raport; zakres następnego oracle obejmuje
  najpierw77–80, oryginalny RNG i stan, tabele, wiadomość oraz ABI.
- [ ] Port i natywne porównanie reakcji nadal otwarte. Wynik statyczny
  nie jest dowodem zgodności wykonania, helperów81 ani live.

[Kontrakt i macierz granic](functions/notify-reactions.md),
[raport statyczny](experiments/notify-reactions-static-result.json).

## Punkt 10 — ciągłe parent/alternate i rzeczywista decyzja route0 — 2026-10-23

- [x] `records.recovery_expiry_routed`: pełny parent/historia/polityka/gate
  → resolver parent/alternate → przygotowanie → oryginalny dispatcher
  → opcjonalny writer nowej partycji → unieważnienie, oryginalny RET8.
- [x] 2624 / 0 różnic, 82 sloty par × 8 profili × 4 stany wejściowe.
  1236 archiwizacji, 1312 unieważnień, 386 przygotowanych wiadomości.
  309 bez zapisu/bez alokacji: brak direct manager w source club mimo zgody
  gate i poprawnego odbiorcy resolvera. 77 kontroli direct manager alokuje,
  45 kopiuje, 32 pomija wpis po zawinięciu ID do0.
- [x] Odbiorcy1/2 w232/154 przypadkach, zmiany flag root155/parent78.
  Powtórzenie identyczne, 464 mutacje wykryte; wszystkie flagi, obserwowany
  manager i 222 bajty przygotowania, historia, kolejka i alokacja zgodne.
  Zachowane guardy/pozostałe źródła/ABI/x87/SEH i kolejność przed invalidation.
- [x] Regresja: direct expiry/create4096, manager gate8192, alternate1312:
  świeże build/replay bez różnic. Records package check przechodzi.
- [ ] Pozostają: reakcje kategorii12 (77..81), szersze aliasy/grafy,
  awarie I/O/alokacji, pełny cold refresh oraz pełna kolejność live.

[Kontrakt](functions/recovery-expiry-routed.md),
[wynik](experiments/recovery-expiry-routed-result.json).

## Punkt 10 — ciągłe wygaśnięcie z tworzeniem partycji — 2026-10-23

- [x] `records.recovery_expiry_delivery_create`: pełny parent/historia/polityka
  → gate/przygotowanie → rzeczywista nowa partycja/writer → unieważnienie.
  Stary total0/100, adapter CRT malloc/copy/free, pozostała logika oryginalna.
- [x] 4096 / 0 różnic; 1928 archiwizacji, 2048 unieważnień, 964 wejścia
  do dispatchera i alokacje. Faktycznych kopii484; pozostałe480 tworzą partycję,
  ale ID po wrap0 pasuje do pustego poprzedniego slotu i pomija zapis.
- [x] Powtórzenie identyczne, 272 mutacje wykryte; pełny hash nowego bloku,
  stare dane i 99 pozostałych slotów zgodne, ABI/x87/SEH zachowane.
  Regresje existing expiry/delivery4096 i standalone creation1024: 0 różnic;
  records package check przechodzi.
- [ ] Kolejne: parent/alternate w ciągłym expiry. Static route0 nadal wymaga
  bezpośredniego menedżera source club, niezależnie od gate/resolvera przodków.
  Pełna kolejność live, awarie I/O/alokacji i reakcje77..81 pozostają otwarte.

[Kontrakt](functions/recovery-expiry-delivery-create.md),
[wynik](experiments/recovery-expiry-delivery-create-result.json).

## Punkt 10 — rzeczywiste warianty wygaśnięcia i replay — 2026-10-23

- [x] Nowa próbka live: 6 wiadomości2001, w tym dwa warianty first=1,
  extra=0 zgodne z argumentami 0062E700; sloty14/24, sequence15/25.
  Te same source IDs miały wcześniej wariant first=0 (sloty7/15).
- [x] Wszystkie sześć wiadomości: niezależny port przygotowania bajtów0..213
  oraz prywatny oryginalny replay kolejki z zachowaniem/generowaniem ID:
  12 / 0 różnic, identyczne powtórzenie. Gra nie była modyfikowana.
- [ ] Zdarzenia wygaśnięcia są obecne w kolejce, ale nie instrumentowano
  pełnej kolejności historia → queue → invalidation w procesie gry.
  Tę kolejność nadal potwierdza kontrolowany pełny oracle, nie live trace.

[Obserwacja](experiments/notify-queue-live-observation.json),
[replay](experiments/notify-queue-live-replay-result.json).

## Punkt 10 — pierwsza rzeczywista wiadomość2001 — 2026-10-23

- [x] W izolowanej grze przechwycono wiadomość2001, slot7/sequence8,
  licznik kolejki13. Dwukrotne odczyty zgodne; prywatny oryginalny replay
  z zachowanym ID i generowaniem nowego: 2 / 0 różnic, identyczne powtórzenie.
- [ ] Pierwszy parametr wiadomości wynosi0, a 0062E700 przekazuje1.
  To dowód dla kolejki na rzeczywistych danych, nie dla pełnego wygaśnięcia.
  Pozostaje przechwycenie właściwego zdarzenia po zakończeniu kontuzji.

[Obserwacja](experiments/notify-queue-live-observation.json),
[replay](experiments/notify-queue-live-replay-result.json).

## Punkt 10 — wygaśnięcie/historia/rzeczywista kolejka — 2026-10-23

- [x] Kroki 1–4 w kontrolowanym zakresie: utworzenie/rozrost partycji
  1024 / 0, postprocessing 2001 4096 / 0, ciągłe przygotowanie/dostarczenie
  4096 / 0 oraz pełne wygaśnięcie/historia/dostarczenie 4096 / 0 różnic.
- [x] Pełny parent: 1928 archiwizacji, 2048 unieważnień, 964 powiadomienia;
  120 cichych typów81. Oryginalny RET8 i sprawdzona kolejność archiwizacja
  → powiadomienie → unieważnienie. 192 mutacje wykryte w złożonym checkerze.
- [x] Doprecyzowanie kroku 2: dla wiadomości2001 oryginalny renderer zwraca0;
  4500 realnych wywołań postprocessora bez generowania szablonu. Inne typy
  renderowalnych wiadomości nie są przez to zamknięte.
- [x] Regresja: 10 korpusów / 39 200 porównań / 0 różnic, 1135 mutacji
  wykrytych; świeże build/replay checkerów oraz records/numeric/random check.
  Zgodne hashe źródeł i korpusów. Adapter replayu przyszłych danych live ma
  osobny self-test 2 / 0; nie jest on zaliczony jako pomiar gry.
- [ ] Live: potwierdzona izolowana gra w cm-analysis, wczytana kariera,
  100 slotów / 16 manager rows / 1 aktywna partycja; dwukrotny odczyt zgodny.
  Dziewięć próbek przez około45 s: counter3 i brak wiadomości2001.
  Oczekiwane nowe wygaśnięcie;
  odczytu stanu nie zaliczono jako walidacji wykonania ścieżki.
- [ ] Złożony fixture nadal używa direct manager i istniejącej kolejki;
  nowe partycje oraz parent/alternate są osobno sprawdzone. Pozostają też
  awarie I/O/alokacji, reakcje77..81 i pełne cold refresh/match/live.

[Kontrakt, cztery raporty i odtwarzanie](functions/notify-expiry-integration.md),
[stan/próba live](experiments/notify-queue-live-result.json).

## Punkt 10 — rzeczywisty zapis do istniejącej kolejki — 2026-10-23

- [x] `records.notify_queue_existing`: oryginalne 00786090 → 007861E0
  → 00785D40 oraz klasyfikacja/kopia, rzeczywiste zapisy do prywatnego
  pierścienia 100 wiadomości. Rekord ma 223 bajty: dispatcher inicjalizuje
  +DE, którego nie obejmowała wcześniejsza granica payloadu 222 bajtów.
- [x] 4096 / 0 różnic; 3000 kopii, 1096 duplikatów, 30 zawinięć pozycji,
  800 zawinięć licznika ID. Powtórzenie identyczne, 56 mutacji wykrytych.
  Źródło/cel, pozycja, unread i counter zgodne; pozostałe sloty, ABI/x87/SEH
  zachowane. Formatowanie pomijane przez prawdziwy odczyt flagi0.
- [x] Środowisko: CrossOver i Ghidra działają, kompilatory dostępne;
  cm0102 niewidoczny w procesach, GhidraMCP:8080 niedostępny. Analiza i oracle
  wykonane z lokalnego EXE, bez modyfikowania gry; bajty/relokacje audytowane.
- [ ] Pozostają: tworzenie/rozrost partycji, formatowanie oraz ciągłe
  przygotowanie → kolejka i złożenie z wygaśnięciem/historią, potem live.

[Kontrakt i odtwarzanie](functions/notify-queue.md),
[wynik](experiments/notify-queue-result.json).

## Punkt 10 — alternate odbiorcy i mutacje flag w ciągłej wiadomości — 2026-10-22

- [x] Gotowy port `records.notify_manager_message` przeszedł bez zmian
  nowy ciągły oracle: gate/polityka → resolver/alternate/parent → prawdziwy
  odczyt flagi → konstruktor/settery → granica dispatchera.
- [x] 1312 / 0 różnic, wszystkie 82 pary × 16 profili: 1230 wiadomości,
  82 odrzucenia, tokeny 1/2 w 1065/165 przypadkach. Flaga źródła zmieniona
  246 razy, rodzica 82 razy; pierwszeństwo wcześniejszej pary i parent fallback
  sprawdzone. Powtórzenie identyczne, 320 mutacji wykrytych.
- [x] Wszystkie cztery flagi, odczyty/argument odbiorcy i 222 bajty wiadomości
  zgodne; pozostałe dane źródłowe oraz ABI/x87/SEH zachowane.
- [ ] Następne: rzeczywista kolejka 00786090 → 007861E0 → 00785D40;
  przyjęta kategoria 12 i pełne wygaśnięcie/refresh/live pozostają otwarte.

Walidacja zestawu przed commitem: pięć świeżych oracle, łącznie 21 792
przypadki / 0 różnic i 663 wykryte mutacje; trzy pakiety Odin przechodzą
`check -no-entry-point`. Zweryfikowano hashe 44 źródeł i pięciu korpusów.

[Kontrakt i odtwarzanie](functions/notify-alternate-message.md),
[wynik](experiments/notify-alternate-message-result.json).

## Punkt 10 — gate z menedżerami przodków i resolverem — 2026-10-22

- [x] `records.notify_manager_message`: ciągłe 00630EE0 → gate/polityka
  z 005FD480/005FD6B0 → resolver przez przodków → prawdziwy odczyt flagi
  → przygotowanie wiadomości. Obserwowany argument menedżera, bez stubu
  wyniku polityki/resolvera/odczytu; dispatcher pozostaje przechwyceniem.
- [x] 8192 / 0 różnic: 5104 wiadomości, 3088 odrzuceń; tokeny odbiorcy
  1/2 w 2550/2554 przypadkach. Powtórzenie identyczne, 224 mutacje wykryte,
  cztery flagi klubowe i 222 bajty wiadomości zgodne; ABI/x87/SEH oraz dane
  źródłowe zachowane. Status words bypassowane przez rzeczywiste flag=1;
  zachowana tożsamość wybranego menedżera przy kolejnych przodkach.
- [ ] Udany alternate lookup z mutacją flag, rzeczywista kolejka,
  przyjęta kategoria 12 oraz pełne wygaśnięcie/refresh/live pozostają otwarte.

[Kontrakt i odtwarzanie](functions/notify-manager-message.md),
[wynik](experiments/notify-manager-message-result.json).

## Punkt 10 — gate/wiadomość przez przodków bez menedżera — 2026-10-22

- [x] `records.notify_parent_message`: oryginalne gate i polityka z parent
  lookup, łańcuchy długości 1..4 w obu kierunkach slotów. Uprawniony menedżer
  źródła daje zgodę przed przejściem; pozostałe profile odrzuca koniec łańcucha.
- [x] 4096 / 0 różnic: 2048 wiadomości, 2048 odrzuceń, w tym 512 typów 77
  bez RNG. Powtórzenie identyczne, 46 mutacji wykrytych, 222 bajty wiadomości
  i argumenty zgodne; ABI/x87/SEH oraz dane źródłowe zachowane.
- [ ] Przodkowie z menedżerami i ciągły resolver po zgodzie pozostają otwarte.
  Dispatcher nadal tylko przechwytuje wiadomość; bez rzeczywistej kolejki.

[Kontrakt i odtwarzanie](functions/notify-parent-message.md),
[wynik](experiments/notify-parent-message-result.json).

## Punkt 10 — ciągłe gate i wiadomość dla trasy 0 — 2026-10-22

- [x] `records.notify_gated_message`: realne 00630EE0 → 007875E0
  → polityka/resolver/read → konstruktor/data/settery. Payload współdzielony
  z poprzednim portem, zachowana kolejność odrzucania i ignorowanych pól.
- [x] 4096 / 0 różnic, 2048 wiadomości / 2048 odrzuceń, w tym 512
  odrzuceń kategorii 12 bez RNG. Trasa low-byte=0, bezpośredni gate;
  argumenty przekazania i 222 zainicjalizowane bajty zgodne.
- [x] Powtórzenie identyczne, 32 mutacje wykryte; ABI/x87/SEH oraz
  source/club/nation/names/manager table zachowane. Regresja poprzedniej
  wymuszonej trasy po refaktorze: 4096 / 0 różnic i 41 mutacji wykrytych.
- [ ] Dispatcher jest granicą przechwycenia: niczego nie dopisano do
  kolejki. Gate przez rodziców, realna kolejka, przyjęta kategoria 12 oraz
  całe wygaśnięcie/zimne odświeżanie/live pozostają otwarte.

[Kontrakt i odtwarzanie](functions/notify-gated-message.md),
[wynik](experiments/notify-gated-message-result.json).

## Punkt 10 — pełny bounded resolver i korekta katalogu — 2026-10-22

- [x] `records.club_manager_resolve`: ciągłe 0053CA90 → 00540A50 /
  0053B3D0, do czterech klubów, wszystkie flagi +244 i token menedżera.
  Alternatywny klub bez menedżera prowadzi do rodzica oryginalnego źródła.
- [x] Nowe wejście ujawniło brak ostatniej pary: katalog ma 82, nie 81.
  Ostatni blok wpada w test bez JMP. Uzupełnione fixture/katalog/checkery,
  ponowiony wcześniejszy oracle: 1312 / 0 różnic, 984 złożenia, 88 mutacji.
  Wcześniejsze twierdzenie o kompletnych 81 parach wycofane.
- [x] Nowy cały resolver: 1312 / 0 różnic, 164 null / 903 token1 /
  245 token2; każdy z czterech flagów zmieniony w 82 przypadkach.
  Powtórzenie identyczne, 96 mutacji wykrytych. Cały resolver ma pomiar
  ABI/x87/SEH i pełnych zapisów; rzeczywiste helpery, bez atrap wyników.
- [x] Domknięcie trzech ciał: 1225 instrukcji; katalog obu kierunków
  sprawdzany statycznie, żeby końcowa para nie mogła znów wypaść.
- [ ] Gate/wiadomość/kolejka i reakcje RNG, pełne zimne odświeżanie/live
  pozostają otwarte. To resolver w bounded grafie, bez utworzenia wiadomości.

[Kontrakt i korekta poprzedniego wyniku](functions/club-manager-resolver.md),
[wynik](experiments/club-manager-resolver-result.json).

## Punkt 10 — alternatywne kluby i resolver menedżera — 2026-10-22

- [x] `records.club_alternate`: wcześniejszy podzbiór 81 par (korekta powyżej)
  00540A50, warunki narodu/flag, kierunek i rzeczywisty zapis club+244.
  Forward odrzuca tylko -1; reverse odrzuca każdy signed ujemny cel.
  Surowe wyniki adresowe pozostają oddzielone od bezpiecznego dereference.
- [x] 1296 przypadków / 0 różnic: 81 par × 16 profili, 729 trafień,
  243 wyzerowania flagi. Pierwszeństwo wcześniejszej lewej pary sprawdzone.
  `club_alternate_resolve`: 972 rzeczywiste złożenia 0053CA90 → 00540A50,
  405 niezerowych menedżerów; niebezpieczne adresy nie są odczytywane.
- [x] 1076 instrukcji i 502 relokacje helpera zgodne z EXE; identyczne
  powtórzenie i 88 mutacji wykrytych. ABI/x87/SEH sprawdzone wokół
  samodzielnego helpera; złożenie nie ma osobnego pomiaru ABI. Jeden korpus.
- [ ] Nadrzędny fallback resolvera, ciągłe gate/wiadomość/kolejka,
  reakcje losowe oraz pełne zimne odświeżanie/live pozostają otwarte.

[Kontrakt i odtwarzanie](functions/club-alternate.md),
[wynik](experiments/club-alternate-result.json).

## Punkt 10 — bezpośrednia bramka odbiorcy 007875E0 — 2026-10-22

- [x] `records.notify_gate_direct` i `notify_manager_flag`: cały oryginalny
  gate, bezpośredni resolver 0053CA90 i rzeczywisty odczyt 005FD210.
  Ustalona różnica argumentów (club,1,1,null,0) względem polityki wygaśnięcia.
  Nie ma zmiany wybranego menedżera; wynik odczytu +9A01 jest odrzucany.
- [x] 4096 przypadków / 0 różnic: 2048 zgód / 2048 odmów, w tym
  1640 zgód mimo zerowego odczytu i 1024 zgody dla ID poza tabelą.
  To syntetyczne sprawdzenie semantyki helpera, bez twierdzenia o live.
- [x] Oryginalny gate/polityka/resolver/read, brak atrap osiągniętych helperów;
  561 instrukcji i 76 relokacji zgodnych. Powtórzenie identyczne, 16 mutacji
  wykrytych, ABI/x87/SEH i club/table zachowane. Pozostał jeden korpus.
- [ ] Alternatywny/nadrzędny resolver 00540A50, złożenie gate/wiadomości,
  rzeczywista kolejka i kategoria 12 oraz pełne odświeżanie/live otwarte.

[Kontrakt i odtwarzanie](functions/notify-gate.md),
[wynik](experiments/notify-gate-result.json).

## Punkt 10 — przygotowanie wiadomości 00630EE0 — 2026-10-22

- [x] `records.notify_message_prepare`: 222 zainicjalizowane bajty,
  jedenaście parametrów, surowa data i flagi. Zachowane signed byte/word
  oraz unsigned word; dwa niezainicjalizowane końcowe bajty poza porównaniem.
- [x] 4096 przypadków / 0 różnic, 16 typów bez reakcji losowej × 256
  kodowań pierwszego bajtu. Oryginalny konstruktor, data i settery, oryginalny
  RET20; argumenty dispatchera sprawdzone na granicy z obserwatorem RET24.
  Nie wykonano dopisania powiadomienia do kolejki.
- [x] 622 instrukcje, 17 relokacji i 128 bajtów kategorii zgodnych
  z EXE; powtórzenie identyczne, 41 mutacji wykrytych, ABI/x87/SEH i wejścia
  zachowane. Wymuszony niski bajt trasy=1, bez gate i kategorii 12.
- [ ] Gate 007875E0, realny dispatcher/kolejka dla trasy 0 i reakcje/RNG
  typów 77..81 pozostają otwarte; potem ciągłe złożenie z wygaśnięciem.

[Kontrakt i odtwarzanie](functions/notify-message.md),
[wynik](experiments/notify-message-result.json).

## Punkt 10 — przodkowie z menedżerem, flaga wyzerowana — 2026-10-22

- [x] `records.club_notify_manager_chain`: rzeczywiste ścieżki
  00600A50 → 005FD480/005FD6B0, flagi bajtowe i warunek signed <400.
  Port zachowuje wybrany wskaźnik menedżera pomiędzy klubami.
- [x] 8192 przypadki / 0 różnic: bajty 0..255, dwie klasy helpera,
  brak relacji/399/400/-1 i cztery kształty polityki. 1530 zgód,
  6662 odmowy; 1024 przypadki ignorowania innego późniejszego menedżera.
- [x] Oryginalny caller i wszystkie osiągnięte helpery, bez atrap wyników;
  591 instrukcji i 78 relokacji sprawdzonych. Powtórzenie identyczne,
  32 mutacje wykryte; ABI/x87/SEH i pełne club/source/table zachowane.
  Wcześniejszy checker rodziców po ponownym buildzie: 4096 / 0 różnic.
- [ ] Pozostają skutki 00630EE0 i złożenie z wygaśnięciem/historią;
  inne argumenty/układy, null-diagnostyka i standalone output 005FD6B0
  poza bieżącym kontraktem. Pełne zimne odświeżanie i live otwarte.

[Kontrakt i odtwarzanie](functions/club-notify-manager.md),
[wynik](experiments/club-notify-manager-result.json).

## Punkt 10 — przejście do klubu nadrzędnego — 2026-10-22

- [x] `records.club_notify_parent` i `club_parent_address`: oryginalne
  00600A50 → 0053B3D0, surowy rekord powiązania i krok 581 bajtów.
  Bounded domena: najwyżej cztery kluby, przodkowie bez menedżera.
- [x] 4096 przypadków / 0 różnic: po 1024 dla długości 1..4,
  dwie kolejności fizycznych slotów, 1536 zgód i 2560 odmów.
  16384 dodatkowe rzeczywiste wyniki mapowania wskaźników porównane
  z adresem portu. Liczba 3840 przejść polityki jest wyliczona z fixtures,
  nie stanowi licznika zdarzeń zaobserwowanych w runtime.
- [x] Identyczne powtórzenie, 24 mutacje wykryte; ABI/x87/SEH i pełne
  club/table zachowane. Cykl i nieprzydzielony indeks odrzucane przez port;
  takie niepoprawne grafy nie były uruchamiane w oryginale.
- [ ] Przodkowie z menedżerem przy wyzerowanej fladze (005FD480/005FD6B0),
  skutki 00630EE0, złożenie z wygaśnięciem i pełne odświeżanie/live otwarte.

[Kontrakt i odtwarzanie](functions/club-notify-parent.md),
[wynik](experiments/club-notify-parent-result.json).

## Punkt 10 — bezpośrednia polityka powiadomień klubowych — 2026-10-22

- [x] `records.club_notify_immediate`: 00600A50 dla faktycznych argumentów
  wygaśnięcia (club,0,1,null,0), w domenie bez przejścia do klubu nadrzędnego.
  Rzeczywiste helpery 005FE040/0053B900/005409B0, bez podstawiania wyników.
- [x] 4096 przypadków / 0 różnic: 1536 zgód, 2560 odmów, obecność/ID
  menedżera, oba dwordy flag i granice signed ID klubu. Identyczne powtórzenie,
  8 mutacji wykrytych; ABI/x87/SEH oraz pełne club/table zachowane.
  407 instrukcji i 58 relokacji sprawdzonych. Pozostawiony jeden korpus.
- [ ] Przejście do klubu nadrzędnego i dalsze ścieżki po wyzerowaniu flagi,
  rzeczywiste skutki 00630EE0 oraz ciągłe złożenie z wygaśnięciem/historią
  pozostają otwarte. Wynik true jest decyzją, nie utworzonym powiadomieniem.

[Kontrakt i odtwarzanie](functions/club-notify.md),
[wynik](experiments/club-notify-result.json).

## Punkt 10 — ciągłe wygaśnięcie i historia plikowa — 2026-10-22

- [x] `records.recovery_expiry_history`: 0062E700 → 0058E340,
  archiwizacja oryginalnego urazu, publikacja offsetów i unieważnienie.
  Pełne wyjścia dla ID poza count/nieaktywnego indeksu oraz pominięcie typu 0x51.
- [x] 4096 przypadków / 0 różnic: cztery tryby pliku × wszystkie 256
  typów × cztery warianty wejścia. 2040 archiwizacji, 2048 unieważnień,
  8 cichych typów 0x51; po 1024 wyjścia ID i nieaktywnego indeksu.
- [x] Rzeczywisty zagnieżdżony CALL i oryginalny RET8, bez podmiany
  helperów; sześć adapterów CRT operuje na prawdziwym pliku tymczasowym.
  Podczas zapisu potwierdzony pełny pierwotny payload i aktywny indeks.
  Powtórzenie identyczne, 96 mutacji wykrytych, ABI/x87/SEH i strażniki zgodne.
- [ ] Powiadomienia klubowe 00600A50 → 00630EE0, błędy I/O i ciągłe
  złożenie dat/liczników/ogólnego ogona, pełne zimne odświeżanie/live otwarte.

[Kontrakt i odtwarzanie](functions/recovery-expiry-history.md),
[wynik](experiments/recovery-expiry-history-result.json).

## Punkt 10 — zapis historii urazu 0058E340 — 2026-10-22

- [x] `records.injury_history_add`: niezależny obraz pliku z węzłami
  48+4 bajty, head/tail jako offsety; cztery udane ścieżki dodania/nadpisania.
  Bounded domena: wyrównane węzły, maksymalnie 208 bajtów, bez błędów I/O.
- [x] 1024 przypadki / 0 różnic, wszystkie kodowania bajtów payloadu.
  Oryginalny helper od wejścia do RET12 steruje prawdziwym plikiem tymczasowym;
  sześć funkcji CRT podłączonych do CRT harnessu, bez podstawiania wyników I/O.
  To nie jest walidacja wnętrza oryginalnego CRT gry.
- [x] 485 instrukcji i 61 relokacji sprawdzonych, identyczne powtórzenie,
  20 mutacji wykrytych. Porównane head/tail/długość i bajty pliku,
  ABI/x87/SEH i payload zachowane. Plik tymczasowy i duplikaty usunięte.
- [ ] Złożenie z 0062E700 musi potwierdzić zapis przed unieważnieniem;
  powiadomienia klubowe, błędy I/O, pełne odświeżanie i live pozostają otwarte.

[Kontrakt i odtwarzanie](functions/injury-history.md),
[wynik](experiments/injury-history-result.json).

## Punkt 10 — ciche unieważnienie urazu 0062E700 — 2026-10-22

- [x] `records.recovery_expiry_silent`: cały helper od wejścia do RET8
  dla obecnego rekordu i osiągniętego typu 0x51, gdy flag=0 lub club+39=null.
  Rzeczywiste zapisy injury[0]=FF i row+0E=-1; zachowana kolejność wyjść.
- [x] 12288 przypadków / 0 różnic: 8192 unieważnienia, 2048 wyjść poza
  globalny count i 2048 wyjść nieaktywnego indeksu. Oryginalny helper bez
  atrap callees, 97 instrukcji zgodnych z dekoderem, 44 w warunkowym grafie.
  Identyczne powtórzenie, 24 mutacje wykryte; ABI/x87/SEH, rekord źródłowy
  i strażniki tabel zachowane. Pozostawiony jeden korpus.
- [ ] Typy inne niż 0x51 prowadzą do historii plikowej 0058E340;
  powiadomienie wymaga 00600A50 → 00630EE0. Te skutki oraz ciągłe złożenie
  dat/liczników/wygaśnięcia/ogona i pełne zimne odświeżanie/live są otwarte.

[Kontrakt i zakres](functions/recovery-expiry.md),
[wynik](experiments/recovery-expiry-result.json).

## Punkt 10 — liczniki aktywnego urazu — 2026-10-22

- [x] `records.recovery_active_partition`: pięć gałęzi podziału dni w
  0062C83A..0062C8B5. Zachowane signed progi, równości i ujemne wyniki;
  czwarty licznik pozostaje zerowy. Dni wejściowe ograniczone do 0..4096.
- [x] 65536 oryginalnych przebiegów fragmentu / 0 różnic; wszystkie pięć
  gałęzi, 11242 ujemne wyniki, 25664 żądania wygaśnięcia. Powtórzenie
  identyczne, 25 mutacji wykrytych, 41 instrukcji zgodnych z dekoderem EXE.
- [x] Argumenty manager/record/flag=1 na granicy 0062E700 potwierdzone;
  jego ciało zastąpione obserwatorem granicy, więc skutki wygaśnięcia nie
  są tu wykonywane ani uznane za przeniesione. Zachowany jeden korpus.
- [ ] Następne: pełne skutki 0062E700, złożenie dat/liczników/ogólnego
  ogona numerycznego, klubowe query/cache/RNG i pełne odświeżanie/live.

[Kontrakt i zakres](functions/recovery-partition.md),
[wynik](experiments/recovery-partition-result.json).

## Punkt 10 — polityka indeksu i złożenie z adresem daty — 2026-10-22

- [x] `records.club_record_upper_partition` i `club_date_selector`:
  005409B0 → 0076D780 dla obecnego rekordu. Odtworzone zawijanie SUB,
  porównanie ze znakiem i pełna flaga 32-bit, nie tylko jej dolny bajt.
- [x] 65536 przypadków oryginalnego predykatu/selektora/adresu, 0 różnic;
  prawdziwy zagnieżdżony predykat i przekazanie wyniku selektora do 0076E040.
  Wszystkie trzy indeksy; 23440 rozbieżności względem błędnego unsigned CMP,
  24576 niezerowych flag z zerowym dolnym bajtem. Powtórzenie identyczne,
  8 mutacji wykrytych, ABI/x87/SEH i pamięć wejściowa zachowane.
- [x] Regresja poprzedniego helpera adresu: ponowny build, 65536 / 0 różnic.
  Zapisany audyt 75 instrukcji i dwóch relokacji; zachowany jeden nowy korpus.
- [ ] Aktywny uraz/liczniki ogona, 0062E700, klubowe query/cache i RNG,
  pełne odświeżanie oraz live pozostają otwarte. Null-diagnostyka poza kontraktem.

[Kontrakt i odtwarzanie](functions/club-date-selector.md),
[wynik](experiments/club-date-selector-result.json).

## Punkt 10 — zimne odświeżanie: mapa i adres daty klubowej — 2026-10-22

- [x] Rozdzielone gałęzie aktywnego urazu/wygaśnięcia oraz obu wskaźników
  klubowych. Pięć kompletnych eksportów zależności, 538 instrukcji zgodnych
  z niezależnym disassembly oryginalnego EXE. Ujawnione dalsze wywołania,
  cache dat oraz zmiany tabeli urazów i historii; graf pozostaje otwarty.
- [x] `records.club_date_address`, pełne 0076E040: 65536 oryginalnych
  wywołań, 0 różnic, 256 kodowań indeksu, ujemne indeksy i zawijanie
  adresu 32-bit. Identyczne powtórzenie, 7 mutacji wykrytych, ABI/x87/SEH
  i wejściowa pamięć zachowane. Pozostawiony jeden korpus.
- [ ] Kolejne granice: polityka 005409B0 → 0076D780, liczniki aktywnego
  urazu, skutki 0062E700, query/cache klubowe i RNG. Dziedziny dotychczasowych
  pełnych portów pozostają ograniczone do uprzednio zweryfikowanych ścieżek.

[Mapa, kontrakt i odtwarzanie](functions/recovery-cold.md),
[wynik oracle](experiments/club-date-address-result.json).

## Punkt 10 — inwariant pierwszego gracza u callerów — 2026-10-22

- [x] Wszystkie siedem bezpośrednich CALL 006CFE10 wymaga niezerowego
  pierwszego wskaźnika: jeden jawny TEST/JZ, sześć poprzedzających odczytów
  [ESI+19E]. Rejestr gracza pozostaje niezmieniony do przekazania argumentu.
- [x] Spis Ghidry potwierdzony niezależnym skanem disassembly całego EXE;
  brak bezpośredniego JMP do helpera. Sprawdzone bajty bloków i 47 adresów
  bez rozpoznanych wejść omijających warunek. Zapisany odtwarzalny audyt.
- [ ] Dowód dotyczy zwykłego sterowania przy niezmapowanej stronie null;
  nie zastępuje live ani pełnej analizy pośrednich wywołań. Następne:
  zimne ścieżki odświeżania i pozostały graf helperów z punktu 10.

[Dowód, tabela wywołań i audyt](functions/action-entry-callers.md).

## Punkt 10 — first-null: potwierdzona granica poprawnego wejścia — 2026-10-22

- [x] Założenie, że first=null/second!=null można połączyć z pętlą jako
  normalną gałąź, wycofane. Oryginał skacze nad pierwszym ryzykiem, lecz
  podczas drugiego bezwarunkowo wykonuje 006D0039 MOV ECX,[ESI+6D]
  z ESI=0. Rzeczywisty odczyt adresu 0x6D kończy się ACCESS_VIOLATION.
- [x] 12288 przypadków, PC24/53/64: 6144 przechwycone oryginalne AV
  i 6144 rzeczywiste powroty dla obu null; 60642 RNG, 2304 odświeżenia
  i 2304 klasyfikacje przed wyjątkiem. Flagi 0/1/255/DEAD0000 niczego
  nie omijają. Baseline/observer i powtórzenia zgodne, pełne częściowe
  rows/date/RNG/locals porównane z niezależnymi portami; 39 mutacji wykrytych.
- [x] Przejęcie wyjątku/unwind jest wyłącznie odzyskaniem sterowania przez
  prywatny harness, nie poprawnym RET20 oryginału. Gotowe porty pełnego
  wejścia odrzucają first-null: sprawdzone względem akceptowanych wejść
  kontrolnych, przy zmianie tylko pierwszego tokena. Zachowany jeden korpus.
- [x] Inwariant dla siedmiu bezpośrednich wywołań potwierdzony statycznie;
  [osobny dowód](functions/action-entry-callers.md). Brak dowodu live.
  Zimne rekordy, pozostały graf helperów, caller/source+198/epilog,
  integracja i live nadal otwarte. Nie powstał sztuczny port normalnego wyniku.

[Kontrakt](functions/action-first-null.md), [format](structures/action-first-null-oracle-v1.md),
[wynik i audyt](experiments/action-first-null-result.json).

## Punkt 10 — ciągłe wejście/ryzyko/pętla dla obecnego pierwszego — 2026-10-22

- [x] `geometry.action_risk_loop`: od rzeczywistego 006CFE10 przez
  prefiks, oba ryzyka, zerową flagę, pełną pętlę i prawdziwe helpery
  do oryginalnego powrotu. Pierwszy obecny i field+4D>=4000; brak resetu
  RNG i podstawiania obserwowanych risk locals przy połączeniu.
- [x] 24576 przypadków / 180642 uporządkowanych RNG / 0 różnic,
  PC24/53/64: 130827 prefiks/ryzyko + 49815 pętla/zdarzenia. Po 6144
  przypadki każdej postaci pary, 18234 przebiegi przez oba indeksy.
  3267 rzeczywistych wywołań, 2436 rejestracji, wszystkie 11 kodów.
- [x] 18 sekwencji 2→5 z prawdziwego prefiksu/ryzyka: pierwsza zmienia
  RNG w 15 i rejestr w 9. Pełne rows/date scratch, aliasy, argumenty,
  stany po każdym zdarzeniu i końcowe zgodne; 48 nowych alokacji,
  221232 zwolnienia, 687 setterów. Baseline/observer i powtórzenia zgodne,
  ESP/rejestry/CW/TOP/SEH zachowane; 99 celowych mutacji wykrytych,
  wcześniejsza pętla i gałąź flagowana nadal bez różnic. Zachowany jeden korpus.
- [ ] First-null w poprzedzającym ryzyku pozostaje osobnym krokiem;
  dotychczasowa pełna pętla obejmuje first-null dopiero od 006D01FC.
  Ograniczenia zimnych ścieżek rekordów oraz caller/source+198/epilog,
  integracja i live nadal otwarte. Punkt 10 nie jest zamknięty.

[Kontrakt](functions/action-risk-loop.md), [format](structures/action-risk-loop-oracle-v1.md),
[audyt](experiments/action-risk-loop-audit.json), [wynik](experiments/action-risk-loop-result.json).

## Punkt 10 — pełna pętla po ryzyku z rzeczywistymi zdarzeniami — 2026-10-22

- [x] `geometry.action_loop_events`: oryginalne 006D01FC przez oba indeksy,
  korekty, wybór, rzeczywiste helpery zdarzeń/rejestrację i oryginalne powroty.
  Brak pierwszego/drugiego, oba null, osobni gracze i alias; jeden strumień
  RNG, aktualne pola/licznik/flaga/lista przekazywane między zdarzeniami.
- [x] 12288 przypadków / 48120 uporządkowanych RNG / 0 różnic,
  PC24/53/64. 12546 rzeczywistych wywołań, 5316 rejestracji, 1587 setterów;
  wszystkie 11 kodów i 19 miejsc CALL. 7065 przebiegów przez oba indeksy,
  282 rzeczywiste sekwencje 2→5: pierwsze zmienia RNG w 198 i listę w 129.
- [x] Stan listy po każdym zdarzeniu i stan końcowy zgodne; 2340 prawdziwych
  alokacji, 112932 zwolnienia, 99 zawinięć count 65535→0. Baseline/observer,
  arena i powtórzenia identyczne, ESP/rejestry/CW/TOP/SEH zachowane;
  82 celowe mutacje wykryte. Zachowany jeden korpus.
- [ ] Wejście oracle jest po ryzyku: factor/kind/severity są danymi wejściowymi,
  nie odpowiedziami helperów. Następne: ciągły prefiks/ryzyko → pętla, także
  first-null; pozostałe zimne rekordy, duże helpery, source+198, caller/epilog,
  integracja i live. Pełna pętla nie oznacza całego 006CFE10 ani punktu 10.

[Kontrakt](functions/action-loop-events.md), [format](structures/action-loop-events-oracle-v1.md),
[audyt](experiments/action-loop-events-audit.json), [wynik](experiments/action-loop-events-result.json).

## Punkt 10 — próg i wybór zdarzeń pojedynczej iteracji — 2026-10-21

- [x] `geometry.action_loop_selection`: oryginalne 006D038F przez próg
  i dispatch do granic wywołań zdarzeń. Własna komenda 5, match+8EA9=4,
  partner null/same/distinct, bezpośrednie klasy i losowania 5/9/11.
  Rozróżnione oryginalne wczesne RET20 i stop przed inkrementacją indeksu.
- [x] 49152 przypadki / 77052 RNG / 0 różnic, PC24/53/64. Wszystkie
  11 kodów, 19 miejsc CALL i wyniki trzech losowań wyboru; 37356 zapisanych
  argumentów wywołań, 519 wczesnych powrotów, 1024 triplety progów zależne od PC.
- [x] Zachowane oryginalne przejście: bez partnera losowy kod 2 powoduje
  dwa kolejne wywołania 2→5 (489 przypadków), a bezpośrednia klasa 2 tylko
  jedno. Baseline/obserwator i powtórzenia identyczne; arena oraz
  ESP/rejestry/CW/TOP/SEH zgodne. 40 mutacji wykrytych, w tym zamiana
  kolejności zdarzeń/RNG. Zachowany jeden korpus.
- [ ] To izolowany selektor: helpery zdarzeń są granicami rejestrującymi
  argumenty. Dalej połączyć korekty, prawdziwe efekty/rejestrację i kolejny
  indeks z ryzykiem; pełna pętla/caller/epilog/live pozostają otwarte.

[Kontrakt](functions/action-loop-selection.md), [format](structures/action-loop-selection-oracle-v1.md),
[audyt](experiments/action-loop-selection-audit.json), [wynik](experiments/action-loop-selection-result.json).

## Punkt 10 — korekty pojedynczej iteracji pętli — 2026-10-21

- [x] `geometry.action_loop_correction`: izolowane 006D0221..006D038F,
  oba indeksy bieżącego gracza, wskazanie match+F582, komenda/field+D9
  partnera, zmiany severity dla 34/44/47 i własna komenda 5/field+79.
  Obowiązkowy zapis f32 pomiędzy korektami i signed zero zachowane.
- [x] 49152 przypadki / 0 różnic, PC24/53/64; 18432 korekty partnera,
  17532 własnej komendy 5, 1674 zmiany severity. Wszystkie 47 pozycji
  tablicy i przypadki domyślne, osiem postaci wskazań/aliasów po 6144.
- [x] 664 triplety zależne od PC, 3552 ujemne zera, 4476 quiet-NaN
  wybierających próg 2 i 30720 ignorowanych NaN partnera. Powtórzenia
  identyczne, arena bez zapisów, ESP/rejestry/CW/TOP/SEH zgodne;
  9 celowych mutacji wykrytych. Zachowany jeden korpus.
- [ ] Dalszy próg/wybór/wywołania zdarzeń i przejście do drugiego indeksu
  pozostają otwarte. To osobna iteracja przed RNG, bez ciągłego połączenia
  z ryzykiem i rejestracją; pozostałe granice punktu 10 nadal obowiązują.

[Kontrakt](functions/action-loop-correction.md), [format](structures/action-loop-correction-oracle-v1.md),
[audyt](experiments/action-loop-correction-audit.json), [wynik](experiments/action-loop-correction-result.json).

## Punkt 10 — ciągły normalny wybór i dodatnia rejestracja — 2026-10-21

- [x] `geometry.action_single_event`: 006CFE10 → rzeczywiste ryzyko obu
  graczy → selektor pierwszego przy niezerowej fladze → oryginalny helper,
  rejestracja i efekty → oryginalny RET20. Pierwsze +4D>=4000; także pełny
  powrót bez zdarzenia. Jeden strumień RNG, bez podstawiania odpowiedzi.
- [x] 24576 przypadków / 156996 uporządkowanych RNG / 0 różnic,
  PC24/53/64. 24414 powrotów bez zdarzenia, 162 wybrane wywołania,
  120 dopuszczeń/rejestracji i 42 odrzucenia przez helper. Wszystkie kody
  1..5; 6144 przypadki każdej postaci aliasów, 36 dopuszczonych Same_Player.
- [x] 24 dopisania, 96 scaleń, 21 pierwszych trafień spośród duplikatów;
  27 przykładów odróżnia efekty/RNG po scaleniu od użycia wejściowego severity.
  51 rzeczywistych alokacji i 219459 zwolnień na prywatnej stercie,
  33 rzeczywiste settery; listy, arena, row/date scratch i ABI zgodne.
  Dwa korpusy identyczne; 69 celowych mutacji wykrytych, wcześniejsze
  selektor i gałąź niskiego pola nadal bez różnic. Zachowany jeden korpus.
- [ ] Otwarta pętla przy zerowej fladze/braku pierwszego gracza, pozostałe
  zimne ścieżki rekordów, duże helpery, source+198, epilog, integracja i live.
  To pełna wskazana gałąź, nie cała funkcja ani akcja. Punkt 10 otwarty.

[Kontrakt](functions/action-single-event.md), [format](structures/action-single-event-oracle-v1.md),
[audyt](experiments/action-single-event-audit.json), [wynik](experiments/action-single-event-result.json).

## Punkt 10 — selektor zdarzenia pierwszego gracza — 2026-10-21

- [x] `geometry.action_single_selection`: izolowane 006D011B z niezerową
  flagą, próg f32*10, signed-low32 wyniku signed64 __ftol, bezpośrednia
  klasa 1..5 albo rzeczywiste losowanie 11 i oryginalne tablice skoków.
- [x] 49152 przypadki / 65608 RNG / 0 różnic, PC24/53/64; 16798 wyborów,
  342 bezpośrednie klasy, wszystkie 256 bajtów klasy/severity. Baseline
  bez obserwatorów porównany z pełnym śladem; ESP/rejestry/CW/TOP sprawdzone.
- [x] Powtórzenia identyczne, 36 mutacji wykrytych, 2048 tripletów z progiem
  zależnym od PC. Regresja wcześniejszej gałęzi niskiego pola: 24576 przypadków
  / 163518 RNG / 0 różnic. Zachowany jeden korpus, duplikaty usunięte.
- [ ] Granica przed wywołaniem helpera zdarzeń. Kolejne zadanie: połączyć
  ciągłe ryzyko, selektor i rzeczywistą dodatnią rejestrację. Nadal otwarte
  flag-zero/two-player, zimne rekordy, duże helpery, epilog i live.

[Kontrakt](functions/action-single-selection.md), [format](structures/action-single-selection-oracle-v1.md),
[wynik](experiments/action-single-selection-result.json).

## Punkt 10 — wczesne zdarzenie i pełny powrót gałęzi — 2026-10-21

- [x] `geometry.action_low_event`: ciągłe 006CFE10 przez oba ryzyka
  i rzeczywiste 006D0980(-1,0,source,null), a następnie oryginalny RET20
  006D0104. Pierwsza ścieżka powrotu z obecnym graczem objęta portem/oracle;
  pozostałe wejścia kończą się przed normalnym wyborem w 006D0107.
- [x] 24576 przypadków / 163518 uporządkowanych RNG / 0 różnic,
  PC24/53/64. 15360 pełnych powrotów, 6873 dopuszczenia zdarzenia,
  8487 odrzuceń przez helper i 9216 normalnych zatrzymań. Ścisły próg
  4000 i oba sąsiednie f32 sprawdzone po 768 przypadków.
- [x] Pełne bajty obu graczy i aliasy, counter/flag, row/scratch, przejście
  stanu RNG bez resetowania oraz oryginalne argumenty/RET16 helpera.
  1752 dopuszczone aliasy source=second, lecz other=null; 13746 losowań
  bound=0, 27 zerowych drugich bramek, 6144 zachowane ignorowane NaN D5.
  Baseline/observer i powtórzenia identyczne; ESP/rejestry/CW/TOP/SEH
  oraz 42 mutacje sprawdzone. Duplikaty korpusu usunięte.
- [ ] To pełny powrót tylko gałęzi niskiego pola, nie cała funkcja ani akcja.
  Pozostają normalny wybór/dodatnie rejestracje, zimne ścieżki record refresh,
  duże helpery, source+198, rzeczywisty epilog i live. Punkt 10 otwarty.

[Kontrakt](functions/action-low-event.md), [format](structures/action-low-event-oracle-v1.md),
[audyt](experiments/action-low-event-audit.json), [wynik](experiments/action-low-event-result.json).

## Punkt 10 — drugi gracz, aliasy i wspólne odświeżanie — 2026-10-21

- [x] `geometry.action_pair_risk`: ciągłe 006CFE10..006D00DB, oba
  rzeczywiste lookup/refresh/class/hint i wspólny strumień RNG. Drugi
  mianownik/operand bierze dane drugiego gracza, lecz wybór gałęzi
  używa info+2D pierwszego. 1024 przypadki odróżniają tę zależność
  od błędnego użycia własnej cechy; 1884 tripletów drugiego f32 zależy od PC.
- [x] 24576 przypadków / 131979 RNG / 0 różnic, PC24/53/64, po 6144
  przypadki: brak drugiego, osobne rekordy, ten sam gracz, wspólne metadata.
  9216/2349 odświeżeń, 9216/6846 aktywnych urazów; 4608 sprawdzonych
  trafień cache drugiego lookup po wspólnym odświeżeniu, 888 podwójnych
  odświeżeń osobnych rekordów ze wspólnym date scratch. 153 ujemne bajty
  severity drugiego po podwojeniu i 309 zerowych losowań urazu.
- [x] Baseline/observer, powtórzenia i cała arena/seam/RNG/scratch zgodne;
  ESP/rejestry/CW/TOP/SEH i 42 mutacje sprawdzone. Regresja pierwszego
  gracza: 24576 przypadków / 125133 RNG / 0 różnic, identyczny korpus.
- [ ] Zatrzymanie przed zdarzeniem niskiego +4D; brak pełnego powrotu,
  wyboru/rejestracji zdarzeń, pozostałych dużych helperów, epilogu i live.
  Cold club/active-injury i szersze nakładanie obiektów nadal poza domeną.
  Punkt 10 pozostaje otwarty.

[Kontrakt](functions/action-pair-risk.md), [format](structures/action-pair-risk-oracle-v1.md),
[audyt](experiments/action-pair-risk-audit.json), [wynik](experiments/action-pair-risk-result.json).

## Punkt 10 — ciągłe odświeżanie i ryzyko pierwszego gracza — 2026-10-21

- [x] `geometry.action_first_risk` od 006CFE10 do 006CFFBE: prefiks
  severity → rzeczywiste 0062ED70/0062C680 → 0062EC00 → dodatkowe RNG
  i signed severity wrap → ryzyko → rzeczywiste 0062ECE0 (1/2 wywołania).
  Brak podstawionych odpowiedzi helperów; token lookup z realnego wskaźnika.
- [x] Niezależna arytmetyka x87 z dzieleniem, binary32 0.1, progiem
  mianownika, oryginalną kolejnością mnożeń i dwoma zapisami f32. 24576
  przypadków / 125133 RNG / 0 różnic, PC24/53/64. 9216 odświeżeń,
  9216 aktywnych urazów, 6144 normalizacje indeksu; 2617 tripletów
  wyniku f32 zależnych od PC. 207 ujemnych bajtów po podwojeniu severity.
- [x] Identyczne powtórzenie i baseline/observer dla całej areny, lokalnych,
  RNG i scratch. ESP/rejestry/CW/TOP/SEH, dozwolone zapisy i 38 mutacji
  sprawdzone. Native wykonuje rzeczywiste date/lookup/class/hint/ftol.
- [ ] Zatrzymanie prefiksu przed drugim graczem nie stanowi pełnego
  powrotu 006CFE10. Pozostają drugi gracz, wczesne zdarzenie, wybór/
  rejestracja zdarzeń, zimne club/active-injury refresh, pozostałe duże
  helpery, epilog i live. Punkt 10 nadal otwarty.

[Kontrakt](functions/action-first-risk.md), [format](structures/action-first-risk-oracle-v1.md),
[audyt](experiments/action-first-risk-audit.json), [wynik](experiments/action-first-risk-result.json).

## Punkt 10 — severity 006CFE10 i klasyfikacja urazu — 2026-10-21

- [x] `geometry.action_severity_prefix`: 50 instrukcji do 006CFEAC,
  obie wartości severity i dokładna kolejność 4/5/6/7/8/10 RNG. Osobny
  ślad o pojemności 10 bez zmiany istniejących API. `action_event_empty`
  obejmuje całą oryginalną funkcję wyłącznie przy obu graczach null,
  przez rzeczywisty RET20; odrzuca niepustą parę.
- [x] 24576 przypadków, w tym 12288 pełnych pustych powrotów i 12288
  zatrzymań prefiksu; 115917 RNG, 510 zerowych granic, 11256 zawinięć
  indeksu, PC24/53/64 i zero różnic. Bazowy/obserwowany RNG i powtórzenia
  zgodne; ESP/rejestry/CW/TOP sprawdzone; 27 mutacji wykrytych.
- [x] `records.injury_class`: pełne 0062EC00, signed dolny bajt ×13,
  oryginalne surowe dane tabeli. 1024 przypadki / 0 różnic, wszystkie
  256 bajtów i cztery warianty starszych bitów argumentu. Ujemne indeksy
  czytają poprzedzające dane PE; nie oznacza to poprawnych semantycznie ID.
- [ ] Obecni gracze wymagają rzeczywistych lookup/refresh, arytmetyki ryzyka,
  wyboru zdarzeń i połączenia z gotowym helperem rejestracji. Zatrzymanie
  prefiksu nie jest pełnym powrotem funkcji dla obecnego gracza. Brak nowego
  live i integracji całej akcji; punkt 10 nadal otwarty.

[Kontrakt](functions/action-severity.md), [format](structures/action-severity-oracle-v1.md),
[audyt](experiments/action-severity-audit.json), [wynik](experiments/action-severity-result.json).

## Walidacja przed commitem — 2026-10-21

Ponowiono ciągły oracle obu gałęzi (52 przypadki), późną bramkę (576),
numeric managera (12288), ujemne zdarzenia (24576), rejestrację (16384)
i dodatnie zdarzenia (12288): zero rozbieżności, identyczne powtórzenia
i wykryte mutacje. Test własny sondy: 6 wejść, 400 RNG, zero rozbieżności;
bez podłączania do gry. Pierwszy odczyt zależności przekroczył dawny limit
120 sekund, więc limit oczekiwania na ACK zwiększono do 600 sekund.
Ponowiony test przeszedł wraz z kontrolą obu wyjść i korekty późnej bramki.
Punkt 10 i cały etap pozostają otwarte w granicach opisanych poniżej.

## Punkt 10 — rejestracja i dodatnie kody zdarzeń — 2026-10-21

- [x] `records.register_event` i właściciel `Event_Registry`: cały 0062BE00 z konstrukcją, iteracją, dopisaniem i rzeczywistą własnością header/node/payload. 16384 przypadki / 13312 nowych alokacji / 157696 zwolnień / 0 różnic. Pierwsze dopasowanie przy duplikatach, kursor za znalezionym węzłem, signed sumy z zawijaniem od dołu, limit od góry, remisy różnych kodów i count wrap sprawdzone. Cleanup ponownie używa zweryfikowanego destruktora listy.
- [x] `geometry.action_event_registered`: pełne oryginalne 006D0980→0062BE00 dla dodatnich kodów, a potem dalsze RNG/zapisy na severity wynikającym z rzeczywistego scalenia. 12288 przypadków / 9216 rejestracji / 9984 alokacje / 109056 zwolnień / 22680 RNG / 0 różnic, PC24/53/64. Regresja ujemnego code zachowuje identyczny korpus 24576 przypadków / 46399 RNG / 0 różnic.
- [x] Native wykonuje oryginalne CRT new/malloc/free w trybie 0 i rzeczywiste HeapAlloc/HeapFree na prywatnych stertach. Pełne stany list, argumenty, manager/arena, kolejność alokacji/zwolnień i RNG, ESP/rejestry/CW/TOP/SEH sprawdzone. Powtórzenia identyczne; 46 mutacji wykrytych. Pozostawiono wyłącznie oryginalne korpusy.
- [ ] Kontrakt wymaga udanych alokacji, spójnego grafu własności i osobnych argumentów code/severity; CRT 2/3, new-handler/błędy i wyjątki poza walidacją. Dodatni port ma jawny węższy zakres numeric/pointer przed mutacją. Pozostały pełne 006CFE10/006C87E0/006CEB90, zimne ścieżki record refresh, epilog/integracja i live; punkt 10 nadal otwarty.

[Kontrakt i ograniczenia](functions/event-registration.md),
[audyt](experiments/event-registration-audit.json), [raport](experiments/event-registration-result.json).

## Punkt 10 — helper zdarzeń, ujemny code — 2026-10-21

- [x] `geometry.action_event`: cały 006D0980→007160E0 dla osiągniętego ujemnego bajtu code, z oryginalnym RET16. 24576 przypadków / 14787 dopuszczeń / 46399 uporządkowanych RNG / 0 różnic, PC24/53/64 i wszystkie signed byte severity. Porównano wszystkie 446 bajtów gracza, drugi word, flagę/licznik meczu, końcowy PRNG, dopuszczenie, wywołania settera i każdy rekord RNG. Pełny oryginał wykonuje własne ftol/RNG/setter; obserwatory nie dostarczają odpowiedzi.
- [x] 4915 aliasów other=source, 4860 osobnych obiektów, 5012 null, 3072 zawinięcia word+31, 776 inkrementacji z odziedziczoną flagą, 7006 zawinięć indeksu PRNG, 633 zerowe granice, 3853 zerowe wyniki drugiej bramki i obie wartości settera. Pokryto 0..4 losowań oraz wczesne wyjścia przed sprawdzeniem argumentów/numeric. Identyczne powtórzenie i 31 mutacji wykrytych, w tym zamiana kolejności RNG.
- [x] Audyt wszystkich 141+3 instrukcji, niezależny dekoder, szerokości stałych, 11 relokacji i zamknięty warunkowy CFG/stos. Native sprawdza pełną arenę między bazowym/obserwowanym przebiegiem, dopuszczalne zapisy, ESP/rejestry oraz CW/TOP. Duplikat korpusu i kopia mutacji usunięte.
- [ ] Dodatnie kody uruchamiają 0062BE00 i pozostają odrzucane w osiągniętej ścieżce portu. Potrzebne oryginalne alokowanie/przeszukiwanie/scalanie listy, potem pełne 006CFE10. Brak nowego live i integracji całej akcji; punkt 10 nadal otwarty.

[Kontrakt i ograniczenia](functions/action-event.md),
[audyt](experiments/action-event-audit.json), [raport](experiments/action-event-result.json).

## Punkt 10 — leniwy lookup i odświeżanie rekordu — 2026-10-21

- [x] `records.recovery_refresh_clubless`, `recovery_lookup_clubless`, `recovery_hint` oraz niezależna arytmetyka `numeric.recovery_clubless_values`. Pełny oryginalny 0062C680 w ograniczonej ścieżce, pełny wywołujący 0062ED70 oraz 0062ECE0, rzeczywiste helpery dat/ftol. 49152 porównania / 24566 odświeżeń / 0 różnic, PC24/53/64, wszystkie signed byte info+34, signed word granice i sąsiedzi progów. Kontrola wszystkich bajtów rekordu i scratch dat, wyniku lookupu/hintu, ESP/rejestrów/CW/TOP/SEH i guardów. Identyczne powtórzenia; 21 mutacji wykrytych.
- [x] Utrzymano oryginalne reguły dat (rok późniejszej daty przy pożyczce, rok różnicy mnożony przez 365), pomijanie pomocniczego dworda przy cache hit, signed narrowing wyniku ftol i ścisłe index>manager_limit. Globalny limit id i limit indeksu managera są osobnymi wejściami. Zwracany wiersz wynika z rzeczywistego stanu po odświeżeniu, bez gotowej odpowiedzi helpera na wejściu.
- [x] Audyt wszystkich bajtów pięciu funkcji, zgodny niezależny objdump, 74 relokacje i dziewięć stałych. Warunkowo zamknięty graf nie zawiera RNG; niespodziewane wywołanie RNG przerywa native oracle. Duplikaty korpusów i kopie mutacji usunięte; oba oryginały zachowane.
- [ ] Nadal brak pełnych zimnych ścieżek z klubem/aktywnym urazem, jednorazowej inicjalizacji/atexit i integracji z 006CFE10. Nowa walidacja nie obejmuje live ani pełnej akcji; punkt 10 pozostaje otwarty.

[Kontrakt i ograniczenia](functions/recovery-refresh.md),
[audyt](experiments/recovery-refresh-audit.json),
[raport](experiments/recovery-refresh-result.json).

## Punkt 10 — lista i zależność numeryczna — 2026-10-21

- [x] `records.destroy_owned_list`, oryginalny 0068D040 wraz z 0068D010/00944C94/009452CA, warunkowa ścieżka CRT mode=0 do rzeczywistego HeapFree. 4096 przypadków / 117860 rzeczywistych zwolnień / 0 różnic, 125 pustych list i 13096 null payloadów. Oryginał zachowuje count/tail/extra; kolejność zwolnień payload→node, stos/rejestry/CW/TOP, nagłówek/guardy i prywatna sterta sprawdzone. Odin rzeczywiście zwalnia wszystkie alokacje. Identyczny powtórzony korpus i 6 mutacji wykrytych.
- [x] `numeric.action_player_factor`, pełny oryginalny 007165B0 z rzeczywistym ftol i RET4: 73728 przypadków / 0 różnic, wszystkie signed byte +FF, trzy relacje wskaźników, PC24/53/64 i 32 f32. 1911 różnych wyników; brak zapisów do gracza/RNG, CW/TOP zachowane, identyczne powtórzenie i 8 mutacji wykrytych.
- [ ] Punkt 10 pozostaje otwarty: duże helpery 006C87E0/006CFE10/006CEB90 i przechodnie zależności, aliasy, pełne zdarzenia/RNG, powrót z akcji, zapis source+198 i integracja destruktora z rzeczywistą własnością lokalnej listy. CRT mode=2/3 niezweryfikowane; tryb działającej gry niezmierzony. Nie wykonano nowego live.

[Kontrakty, zakres i następne zależności](functions/action-lifecycle-and-factor.md),
[lista](experiments/owned-list-result.json), [helper x87](experiments/action-player-factor-result.json).

## Prefiks akcji i zwykła kontynuacja — 2026-10-21

- [x] Punkt 8: `geometry.action_prefix`, oryginalne 0070EC80..0070ED1F i prawdziwy RET4 na odrzuceniu. 12 288 przypadków / 12 288 RNG / 0 różnic; 8190 przejść, 4098 odrzuceń, 5850 wywołań korekty strony, 2646 zerowych granic, 258 zawinięć licznika. Stos, zainicjalizowane bajty ramki, rejestry, gracze i PRNG zgodne; 17 klas mutacji wykrytych. Pełne 65 536 signed word potwierdza górną granicę RNG 36582.
- [x] `geometry.decision_execution_prefix`: 52 ciągłe wejścia od 007110BB, 4741 RNG, 24 rzeczywiste wywołania przez oryginalne 007139CB/007139CD, korekty strony i zawinięcia licznika; 0 różnic. 52 próby scratch i 24 odrzucenia braku record+5D; 17 klas mutacji. EBX i maska po prefiksie wynikają z niezależnego poprzedniego portu, bez gotowego checkpointu jako wejścia.
- [x] Punkt 9: `geometry.decision_normal_continuation`, 00711A87..00711B1A: 24 576 wejść / 1296 obliczeń x87 / 0 różnic, pełna ramka i surowy wynik f80; 8 klas mutacji. Pokryto signed dzielenie, dodawanie z zawijaniem, role, obie strony, 6048 porównań NaN i 4032 nieskończoności. Brak RNG i zapisów do areny.
- [x] `geometry.decision_branch_step` łączy oba wyjścia: 52 wejścia / 4741 uporządkowanych RNG / 0 różnic. 28 normalnych kontynuacji (20 obliczeń) oraz 24 prefiksy akcji; maska BL-only ×2 i pełna ×26 na normalnej ścieżce. Powtórzenie i bazowy/obserwowany oryginał zgodne, 52 próby scratch i 13 klas mutacji wykrytych.
- [ ] Dalej punkt 10: reszta 0070EC80, duże helpery, rzeczywiste zakończenie akcji i epilog/lista; dalsza normalna kontynuacja od 00711B1A. Nowy zakres nie ma jeszcze live; wcześniejsze luki live pozostają otwarte.

[Kontrakt i raporty](functions/decision-execution.md#implemented-prefix-and-both-edge-composition--2026-10-21),
[formaty](structures/decision-branch-oracle-v1.md).
Porównywarki ciągłych dużych struktur kompilują się z -o:none; profil wykazał bardzo kosztowny LLVM EarlyCSE przy optymalizacji, której wydajność pozostaje niesprawdzona. Korpusy powtórne i robocze kopie mutacji są usuwane po udanym sprawdzeniu; oryginały zachowane.
To walidacja granic 00711B1A/0070ED1F, bez reszty akcji, source+198=0x10, zwalniania listy, nowego live i pełnego meczu.

## Granica wykonania i pierwszy helper akcji — 2026-10-21

- [x] Punkt 6 (planowanie): ustalono `007139CB → 0070EC80`, unconditional word source+198=0x10 po powrocie, RET4 oraz epilog i zwalnianie lokalnej listy. Zwykła kontynuacja zaczyna od porównania z 3,0 i korekty frame+44. Wybrana następna granica wykonawcza: **0070EC80..0070ED1F z wyjściem odrzucenia źródła**; dalsza część akcji pozostaje oddzielnym zadaniem.
- [x] Audyt oryginalnego EXE: 1788 osiągalnych instrukcji akcji, wszystkie 5 tablic skoków, 72 wywołania / 21 celów, 27 miejsc RNG i 3 wyjścia RET4. Ghidra pomijała 117 instrukcji ramion switch; uzupełniono je niezależnym dekoderem i sprawdzono cały graf. Zapisano też pełne 3824 instrukcje dispatchera i dwupoziomowy spis zależności. Spis nie jest pełnym grafem przechodnim akcji.
- [x] Punkt 7: samodzielny port `geometry.action_side_adjust`, cały `006BB950 → 00716450` dla rzeczywistego mnożnika 2,25. 12 288 konfiguracji / 491 520 porównań bitowych / 158 256 wywołań helpera, 0 różnic. Obie strony i trzy PC, signed record+5D, limity, 150 wyników ujemnego zera; powtórzenie i bazowy/obserwowany oryginał zgodne, 6 klas mutacji wykrytych. Kontrola areny dopuszcza wyłącznie +1A2; CW/TOP zachowane.
- [x] Punkty 8 i 9 zakończone w zakresie opisanym powyżej; pozostał pełny graf akcji/epilog (10) i live.

[Kontrakt i następne granice](functions/decision-execution.md),
[audyt](experiments/decision-execution-audit.json),
[oracle helpera](experiments/action-side-adjust-result.json).
Nie uruchamiano pełnego `0070EC80` ani nowego live; to zamknięta mała zależność i plan dalszej integracji.

## Tracer v4 i aktywne live do 00711A87 — 2026-10-21

- [x] Self-test rzeczywistego tracera: 6 wejść / 400 RNG, oba wyjścia (2 wcześniejsze), 2 korekty +4000, 27 klas mutacji wykrytych; replay powtórzony po zmianach numerycznych.
- [x] Anorthosis Famagusta–Zimbru, końcówka meczu, izolowana kopia: 32 wejścia / 977 RNG / 0 różnic, identyczne dwa replaye. Nowe miejsca RNG: 00711921 ×25, 007119B5 ×9, 007119BE ×9; bramka fixture ×4 i kontekst ×4. Wszystkie 87 miejsc kodu przywrócone i odczytane po odłączeniu.
- [x] Rzeczywiste wejścia ujawniły niższe atrybuty: manager F1=0x3E00D1B6 wymagał rozszerzenia dokładnej siatki do 2^-80 i domeny do 2^-16..5000. Oryginalny oracle: 12 288 przypadków / 24 576 porównań / 0 różnic. Pozycja +99=0,9258 mieści się na dotychczasowej siatce 2^-48; rozszerzono dolną granicę do 0,5. Regresja zapisanego pełnego callera: 3492 wejścia / 58 347 RNG / 86 943 zdarzenia numeryczne, 0 różnic.
- [ ] Live wcześniejszego wyjścia i korekty +4000: w tej próbce oba liczniki 0. Aktywne korekty dystansu również pozostają otwarte. Punkt 6: kontrakt wykonania akcji.

[Raport live](functions/decision-late-live-20261021.md), [format tracera](structures/decision-late-live-trace-v4.md).
To walidacja zmierzonego odcinka, nie całego meczu.

## Ciągła integracja do 00711A87 — 2026-10-21

- [x] Samodzielny `geometry.decision_late_step` od `007110BB`, jeden PRNG, surowe zależności helperów i dwa wyjścia; brak przechwyconych wyników pośrednich jako wejść.
- [x] Oryginalny ciągły oracle: 576 przypadków / 18 118 RNG / 78 strzałów / 24 dopisane rekordy, zero różnic. 525 zwykłych wyjść i 51 wcześniejszych ESP−4; 132 wywołania bramki, 72 kontekstu, 18 korekt +4000. Obie strony oraz aktywne kontrole kalendarza.
- [x] Audyt żywotności i 576 prób zmiany scratch oraz rzeczywistej delty ESP; bazowy i obserwowany oryginał zgodne, powtórzenie korpusu identyczne. Maska EBX rozróżnia znane BL od pełnego wyniku po zegarze.
- [x] Format DCP2 i porównywarka: 35 klas mutacji wykrytych, brak kalendarza/rekordu źródłowego/końcówki śladu odrzucany. Regresje zapisanych 432 przypadków do `007118EA` i 432 do `00711761` bez różnic.
- [x] Punkt 5: tracer i aktywne live zakończone w zakresie opisanym powyżej. Wykonanie `0070EC80` i stare aktywne live korekt dystansu nadal otwarte.

[Kontrakt i raporty](functions/decision-late-step.md),
[format oracle](structures/decision-late-step-oracle-v2.md).
To dowód ciągłej granicy na skonstruowanych wejściach, bez nowego live lub pełnego meczu.

## Zależność kolejnego bloku — 2026-10-21

- [x] Domknąć wariant `00600A50(club,0,fixture_byte,0,0)` i bramkę `006D42A0`: 32 768 konfiguracji / 65 536 wyników, zero różnic; bazowy/obserwowany oryginał i powtórzenie zgodne, 14 klas mutacji wykrytych.
- [x] Zweryfikować bajty ośmiu funkcji: 643 instrukcje. Rzeczywiste liczniki potwierdzają oba helpery dostępności, przejścia rodziców i nowy `005FE040`.
- [x] Oracle/port `007118EA..00711A87`: 24 576 przypadków / 25 017 RNG, zero różnic. 51 wcześniejszych wyjść ESP−4, 18 korekt +4000, 2799 wywołań bramki i 912 kontekstu. Bazowy/obserwowany oryginał i powtórzenie zgodne, 17 klas mutacji wykrytych. [Kontrakt i raport](functions/decision-late-gate.md#port-i-oracle--2026-10-21).
- [x] Regresja zapisanych korpusów: external lookup 12 288 przypadków / 36 864 wyniki oraz korekty dystansu 12 288 przypadków / 6120 RNG; zero różnic.
- [x] Ciągła integracja od `007110BB`, audyt żywotności rejestrów i oba wyjścia — zakończone w serii powyżej. Nowy blok nie ma jeszcze live.

[Kontrakt, dane i ograniczenia](functions/decision-eligibility.md).
Bieżąca obserwacja UI: Lazio–Vardar zakończone 1:0 (Full Time, 92).
Nie zebrano nowego live; aktywne korekty dystansu wymagają kolejnego scenariusza.

## Zaplanowana najbliższa seria — 2026-10-21

Plan wykonawczy i warunki odbioru: [STAGE-5-TODO](STAGE-5-TODO.md#najbliższa-seria-wykonawcza--2026-10-21).

1. [ ] Aktywne live korekt dystansu: trzy nowe miejsca RNG, power/double i korekta nakładania (otwarty punkt 20).
2. [x] Analiza, oryginalny oracle i port `00600A50 → 006D42A0` na surowych wejściach.
3. [x] Oracle i port `007118EA..00711A87`, w tym wcześniejsze wyjście do `007139CB` ze stanem ESP−4, bez zaliczania wykonania akcji.
4. [x] Ciągła integracja od `007110BB`, oba wyjścia, wspólny RNG, pełny stan i regresja.
5. [x] Kontrolowany tracer, następnie aktywne live nowego bloku z replayem i potwierdzonym cleanup.
6. [x] Kontrakt krawędzi i wybór prefiksu akcji; szczegółowe dalsze punkty 7–10 w STAGE-5-TODO.

Bieżące wyniki i ich ograniczenia są opisane powyżej. Ghidra potwierdziła
właściwy `cm0102.exe` i hash zgodny z kontraktami. Bieżący stan meczu
należy odczytać przed pomiarem; wcześniejsze raporty opisują poprzednie próby.

## Zlecona kolejność: scenariusz RNG → analiza → live — 2026-10-21

- [x] Rzeczywista gałąź byte 5: 38 wywołań z dwóch meczów / 1294 RNG / 38 RNG `00711714`, dwie dekrementacje `+100` (3→2 i 2→1). Zero różnic, cleanup 81/81 każdej serii. [Dowód](functions/decision-margin-active-20261021.md).
- [x] Analiza `007118EA..00711A87`: 121 instrukcji / 413 bajtów, dwa wyjścia i ich stos, nowa zależność `006D42A0 → 00600A50`; kontrakt kolejnego portu zapisany. [Dowody](functions/decision-late-gate.md).
- [ ] Tracer/replay rozszerzony do `007118EA`: kontrolowane 6 wywołań / 102 RNG / 13 nowych RNG / 3 wywołania power / 5 korekt nakładania, zero różnic i identyczne powtórzenie. Live ÍBV–Newcastle: 32 wywołania / 853 RNG / cztery strzały / 12 dopisań, zero różnic, cleanup 81/81. Pozostaje aktywne pokrycie nowych trzech RNG/power/nakładania: w próbce nie wystąpiły. [Dowód i ograniczenia](functions/decision-distance-live-20261021.md).

## Port następnego bloku i celowane live — 2026-10-21

- [x] Numeryka power→double: wszystkie n=0..32 × PC24/53/64 × oba flagi CRT, 198 zgodnych przypadków.
- [x] Port `00711761..007118EA`: 12 288 przypadków / 6120 RNG, zero różnic; 4 mutacje power i 13 całego bloku wykryte. Zachowane signed i16 oraz dolne 32 bity wyniku i64 __ftol.
- [x] Ciągły oracle do `007118EA`: 432 przypadki / 4656 RNG / 78 strzałów / 24 dopisania listy, zero różnic; 33 mutacje wykryte. Regresja do `00711761`: 432 / 4155 RNG, nadal zgodna. [Kontrakt i raporty](functions/decision-distance-adjust.md).
- [x] Aktywna gałąź `00711714` live zamknięta w kolejnych próbach ÍBV–Newcastle i Lazio–Vardar opisanych wyżej. Wcześniejsze próby Anderlecht–FC Haka miały zero trafień i nie były pokryciem gałęzi.

## Kolejne punkty 15 → 16 — 2026-10-21

- [x] Kontrakt `00711761..007118EA`: 98 instrukcji / 393 bajty, cele skoków i stałe zgodne z oryginałem. [Zakres i numeryka](functions/decision-distance-adjust.md).
- [x] Rozszerzyć kontrolowany tracer do `00711761`: sześć przebiegów / 60 RNG / trzy losowania nowego miejsca / dwie zmiany `+100`, zero różnic.
- [x] Pomiar 32 rzeczywistych przebiegów: Anderlecht–FC Haka, 1.08.2001, 673 RNG / dwa strzały / 11 dopisań listy / jedna zmiana `+39`, zero różnic; 78 instrukcji przywróconych. Jedna nowa korekta non-5, bez nowego RNG i zmian `+100`. [Dokładne pokrycie](functions/decision-margin-live-20261021.md).
- [x] Regresja starszej granicy: sześć live / 119 RNG, nadal zero różnic. Gra wstrzymana w 16. minucie przy 0:0.
- [x] Numeryka i port do `007118EA` (TODO 17) wykonane w kolejnej serii powyżej; aktywny nowy RNG/dekrementacja w meczu pozostają osobną luką (TODO 18).

## Zlecona kolejność 1 → 2 → 3 — 2026-10-21

- [x] Portować blok `007116A7..00711761` jako samodzielną kontynuację oraz wariant złożony z poprzednim dispatcherem.
- [x] Sprawdzić signed oceny, role, granice RNG i zawijanie `+100`: 27 648 przypadków / 10 368 RNG, zero różnic, 1559 przejść 0→255; 11 mutacji wykrytych.
- [x] Rozszerzyć ciągły oracle do `00711761`: 432 przypadki / 4155 RNG / 93 strzały, zero różnic, powtórzenie identyczne; 25 mutacji wykrytych. [Kontrakt i raporty](functions/decision-score-margin.md).
- [x] Rozpoznać zakres od `00711761` i rozszerzyć live — wykonane powyżej, w opisanych granicach pokrycia.

## Wyciszenie i dalsza kolejność 1 → 2 — 2026-10-20

- [x] Wyciszyć mecz przez Medium, następnie ustawić globalne Sound: Off i zatwierdzić. Ponowne otwarcie ustawień potwierdza Off.
- [x] Kontrolowany tracer pełnego dispatchera: sześć wywołań, trzy strzały, 57 RNG, dwukrotny replay zgodny.
- [x] Pomiar rzeczywistego dispatchera `007110BB..007116A7`: 38 przebiegów / 865 RNG / dwa strzały / dwie zmiany `+39`, zero różnic i identyczny replay. Cache porównane, bez zmian w próbce; 77 instrukcji przywróconych. [Raport](functions/decision-full-live-20261020.md).
- [x] Poprawić inline lookup kąta dla tej samej komórki, strażnik lewej trasy oraz domenę F1 od 0.5. Regresja 3492 wywołań wyboru, trzech integracji po 432 przypadki i 12288 przypadków numeryki zgodna. Mecz Arsenal–Barnsley zakończył się 2:1; to nie dowód zgodności pełnego meczu.
- [x] Wyznaczyć dalszą granicę: `007116A7..00711761`, 55 instrukcji / 186 bajtów, audyt wszystkich bajtów i skoków. [Kontrakt następnego portu](functions/decision-score-margin.md).

## Bieżące zlecenie 1 → 2 → 3 — zakończone w sprawdzonych zakresach

1. [x] Pełne wywołania wyboru z meczu: 6 / 107 RNG / 10 propozycji / 4 zwycięzców, 0 różnic.
2. [x] Ciągły dispatcher z bramką taktyki do `00711442`: 432 przypadki, 0 różnic.
3. [x] Blok ocen do `007116A7` i pełny helper strzału: 10 608 przypadków helpera i 432 integracji, 0 różnic.

Pełny odcinek dispatchera do `007116A7` ma dowód syntetyczny oraz 38 zgodnych rzeczywistych przebiegów live.

## Poprzednia zlecona kolejność 1 → 2 → 3 → 4

- [x] 1. Dokończyć pozostałe korekty punktacji `006C79D5..006C86E9`, w tym relacje i końcowe akcje, w jawnej domenie fixture’ów.
- [x] 2. Złożyć samodzielny `geometry.choice_caller`: strażniki, oceny, rzeczywisty RNG, propozycje i wybór. 3 492 pełne wywołania, 0 różnic; bez wyników helperów lub przechwyconych ocen jako wejść.
- [x] 3. Porównać pełny wybór, wyniki, zapisy i RNG: 3 492 wywołania, 58 347 zdarzeń RNG, 8 583 propozycje, 0 różnic; 162 rodzaje mutacji / 270 prób wykrytych. [Kontrakt i ograniczenia](functions/choice-caller-port.md).
- [x] 4. Włączyć wybór do dispatchera `007110BB..00711370`: 432 przypadki, 0 różnic, 13 mutacji wykrytych, oba miejsca wywołania. [Zakres integracji](functions/decision-choice-followup.md).
- [x] Osobna bramka live pełnego wyboru: sześć rzeczywistych wywołań, 107 RNG, dziesięć propozycji, czterech zwycięzców, 0 różnic. [Dowód](functions/choice-live-20261020.md).

## Uruchomiony mecz i pierwsze porównanie live — 2026-10-20

- [x] Samodzielnie otworzyć i uruchomić sparing po potwierdzeniu płyty: Arsenal–Barnsley, Highbury, pauza 3. minuta / 0:0.
- [x] Zebrać i porównać 32 rzeczywiste kroki `007110BB..007111F9`: 0 różnic, 7 losowań, 18 kopii listy, powtarzalny Odin; tracer odłączony, siedem instrukcji przywróconych.
- [x] Poprawić zbyt szeroką interpretację nieużywanych slotów powiązań i zachować ich surowe bajty. Regresja presji, numeryki, 432 przypadków integracji i self-test tracera zgodne. [Szczegóły](functions/decision-live-20261020.md).
- [x] Rozszerzyć live na pełny wybór `006C6A30`; dwukrotny replay identyczny, 13 rodzajów mutacji wykrytych, 20 instrukcji przywróconych. Pauza w 5. minucie / 0:0. Nie jest to pełny live dispatchera.

## Następna gałąź dispatchera — 2026-10-20

- [x] Rozpoznać `00711370..00711442` i przenieść bramkę taktyki z oryginalnym RNG: 27 648 przypadków / 18 432 losowania, 0 różnic, identyczne powtórzenie, 10 mutacji wykrytych. [Kontrakt i ograniczenia](functions/decision-tactic-gate.md).
- [x] Wyznaczyć następny blok `00711442..007116A7`: 161 instrukcji / 613 bajtów zgodnych z EXE; zależność strzału `00700BD0` wymaga osobnego domknięcia.
- [x] Połączyć bramkę z ciągłym oracle do `00711442`: 432 przypadki / 3981 RNG, 0 różnic, 14 mutacji wykrytych. [Kontrakt](functions/decision-choice-tactic.md).
- [x] Przenieść ocenę do `007116A7` z pełnym helperem strzału: 10 608 przypadków helpera / 72 309 RNG oraz 432 przypadki integracji / 3699 RNG / 93 strzały, 0 różnic. 20 mutacji integracji wykrytych. [Kontrakt](functions/decision-action-score.md).
- [x] Sprawdzić wybór bramkarza i zapisy obu cache/slotów: 1024 przypadki, 0 różnic. [Pełny helper](functions/shot-score-port.md).
- [x] Port `007116A7..00711761` i ciągły oracle — zakończone 2026-10-21 (TODO 14).

## Dalsza analiza za `007111F9` — równolegle do otwartego live

- [x] Wyeksportować komplet `006CC070`, `006CD3D0` i `006C6A30`; ustalić argumenty wywołań dispatchera oraz granicę dalszej zależności.
- [x] Domknąć i portować `006CC070` wraz z rzeczywiście używanym trybem 2 `006CD3D0`: 839 808 przypadków, 0 różnic, identyczne powtórzenie, pięć mutacji wykrytych.
- [x] Rozdzielić gotowe i brakujące zależności bez duplikowania istniejących portów relacji.
- [x] Domknąć pięć predykatów pozycyjnych: 459 008 porównań z oryginałem, 0 różnic, identyczne powtórzenie, pięć mutacji wykrytych.
- [x] Domknąć `007163C0 -> 005B5270`, zachowując cały zwrot EDX:EAX: 16 384 przypadki / 32 768 porównań dword, 0 różnic, cztery mutacje wykryte.
- [x] Domknąć `006CBC00 -> 006CD330 mode 2`: osobne reguły końców odcinka, 839 808 przypadków, 0 różnic.
- [x] Domknąć pełną `006F9F90` w jawnej domenie pitch/float i wejściowej tabeli kąta, wraz z `006CB9B0`, progiem x87 i rzeczywistym RNG: 98 304 przypadki, 0 różnic, 283 wejścia zależne od precyzji.
- [x] Domknąć `006FA1E0`, `006F4650` i pełną `006CB780` w jawnej domenie boiska/taktyki: 98 304 konfiguracje, 294 912 wyników funkcji oraz 196 608 porównań progu/tagu, 0 różnic; zachowane wszystkie wyniki AL=0/1/2.
- [x] Domknąć `006CBAD0` i `006BD5B0`: 55 296 konfiguracji / 110 592 porównania, 0 różnic; dziesięć mutacji wykrytych.
- [x] Domknąć `006E1CD0`: 20 480 przypadków, 0 różnic; pierwsza zgodna tożsamość wskaźnika, także null, bez filtrowania aktywności.
- [x] Domknąć cały wariant flag 0 `006BCE80` używany przez wybór kandydata: 12 288 przypadków, 8 256 rzeczywistych losowań, 80 538 ocen x87, 0 różnic; zachowane remisy i f32 poprzedniego best.
- [x] Domknąć `00713E90 -> 006CB6C0 / __ftol`: 196 608 przypadków (wszystkie słowa akcji × PC24/53/64), 0 różnic; 17 552 wejścia z progiem zależnym od precyzji, siedem mutacji wykrytych. [Kontrakt](functions/action-direction.md), [raport](experiments/action-direction-result.json).
- [x] Domknąć osiągalny fragment `006C76A1..006C76BD` (`00945FF0`, ×100, `__ftol`): 180 konfiguracji, 0 różnic; wyniki 2700/800/100, zachowany stos i CW x87, sześć mutacji wykrytych. [Kontrakt](functions/choice-power.md), [raport](experiments/choice-power-result.json).
- [x] Domknąć `00897DC0` z rzeczywistym wyznaczeniem indeksu, przejściami do rekordów nadrzędnych i dostępnością w jawnej domenie poprawnych rekordów: 12 288 konfiguracji / 36 864 porównania, 0 różnic. [Kontrakt](functions/external-lookup.md), [raport](experiments/external-lookup-result.json).
- [x] Zrobić statyczny audyt całego `006C6A30`: bajty 2 093 instrukcji zgodne z EXE, spójny ESP na 2 413 krawędziach CFG i obu powrotach, 89 CALL / 24 cele, siedem zapisów poza stosem, 24 `__ftol`, 40 stałych x87. [Audyt i kolejna seria](functions/choice-caller-audit.md). To nie jest jeszcze pełny dynamiczny read-set ani port callera.
- [ ] Rozpoznać pełny graf zależności `006C6A30`, wejścia rejestrowe, dodatkowe wyniki, zapisy i arytmetykę x87.
- [x] Uruchomić pierwszy oracle kompletnego wywołania `006C6A30` z porównaniem bazowy/obserwowany: 162 przypadki, 0 różnic, identyczne powtórzenie; 21 wyborów, 1 722 zdarzenia RNG i 2 529 konwersji, pełny replay RNG oraz kontrola `ftol` w Odin. [Akwizycja i luki pokrycia](structures/choice-caller-acquisition.md). Pełna punktacja/wybór w Odin nadal otwarte.
- [x] Rozszerzyć akwizycję do 492 przypadków: wszystkie 9 miejsc RNG i 24 `__ftol`, 31 800 zdarzeń RNG / 42 609 konwersji, 0 różnic bazowy/obserwowany; 3 969 propozycji, 522 remisy. Port końcowej redukcji zwycięzcy zgodny na punktach z oryginału; 11 mutacji wykrytych.
- [x] Dodać wygenerowane rekordy do pełnego callera: 588 przypadków, 0 różnic bazowy/obserwowany; 12 672 rzeczywiste zapytania odtworzone w Odin, w tym 3 654 w nowej serii i faktyczne przejścia do rekordów nadrzędnych / oba helpery dostępności. Format CCH3, 16 mutacji wykrytych.
- [x] Obliczać niezależnie pierwszy blok punktacji do `006C6EF0`: najbliższy przeciwnik, taktyka, korekta pozycji i dwie sekwencje x87. 6 270 punktów kontrolnych w 588 wywołaniach, 0 różnic; dodatkowo 62 784 przypadki / 251 136 porównań, 0 różnic. [Kontrakt i domena](functions/choice-initial.md). Format CCH4, 19 mutacji w pełnym korpusie.
- [x] Obliczać niezależnie korekty gola/taktyki do `006C6FC6`: 6 300 punktów kontrolnych w 660 wywołaniach, 0 różnic; wszystkie wyniki gola 0/1/2 × bit 32 źródła oraz pominięcie na połowie. Format CCH5, 24 mutacje wykryte. [Kontrakt i zakres](functions/choice-goal-adjust.md).
- [x] Ustalić kontrakt bloku managera `006C6FC6..006C711A`: 110 instrukcji / 340 bajtów zgodnych z EXE. Przenieść numeryczną sekwencję `−5 × F1²`: 12 288 przypadków / 24 576 porównań, 0 różnic; 544 wejścia z wynikiem całkowitym zależnym od PC. [Kontrakt i raport](functions/choice-manager-context.md).
- [x] Złożyć korekty kontekstu managera z lookupem i składem: 6 300 zgodnych punktów kontrolnych w 660 wywołaniach, 0 różnic; ścieżki 1/2/3 zapytań, rzeczywiste rekordy i surowe f80. Format CCH6, 30 mutacji wykrytych.
- [x] Rozszerzyć pełny caller o celowane null/duplikaty/nieaktywne pierwsze dopasowanie i różne strony źródła/kandydata: 96 nowych przypadków, wszystkie 16 kombinacji osiągnięte; dokładny indeks lookupu porównany z oryginałem. Całość: 756 wywołań, 6 396 punktów kontrolnych, 0 różnic, 34 mutacje wykryte; CCH7. [Macierz i zakres](functions/choice-manager-context.md#targeted-full-caller-identity-coverage-cch7).
- [x] Przenieść korekty pozycji/atrybutów i taktyki `006C711A..006C723B`: 81 instrukcji / 289 bajtów zgodnych z EXE; obie sekwencje x87 i końcowe lokalne oceny samodzielnie odtworzone. 6 540 punktów kontrolnych w 900 wywołaniach, 0 różnic, 41 mutacji wykrytych. [Kontrakt](functions/choice-position-adjust.md).
- [x] Przenieść bramkę atrybutów/RNG `006C723B..006C72C4`: 37 instrukcji / 142 bajty zgodne z EXE; samodzielny iloczyn, próg PC→double, bound, wynik RNG i decyzja wywołania sąsiada. 6 684 punktów kontrolnych w 1 044 wywołaniach, 0 różnic, 48 mutacji wykrytych; CCH9. [Kontrakt i zakres](functions/choice-attribute-gate.md).
- [x] Złożyć port `006BCE80` z callerem i dalszym blokiem do `006C740D`: niezależne wyniki, współrzędne, wspólny RNG, dystans i jakość. 1 140 wywołań / 6 780 punktów kontrolnych, 0 różnic, 56 mutacji wykrytych. Format CCHA. [Kontrakt i celowane pokrycie](functions/choice-neighbor-step.md).
- [x] Przenieść `006C740D..006C75DD`: wskaźnik bajtowy, kolejność dwóch RNG, korekta jakości i geometria wybranego celu. 1 332 wywołania / 6 972 punkty kontrolne, 0 różnic, 64 mutacje wykryte; wszystkie cztery ścieżki losowań. Format CCHB. [Kontrakt](functions/choice-lane-adjust.md).
- [x] Przenieść ważony licznik i jakość `006C75DD..006C76C6`: exact word 1, 0/+3, <=1.5/+1, korekta liniowa i bonus potęgowy. 1 476 wywołań / 7 116 punktów kontrolnych, 0 różnic; 70 mutacji wykrytych, licznik do 60, wszystkie bonusy 2700/800/100. Format CCHC. [Kontrakt](functions/choice-density-adjust.md).
- [x] Złożyć kierunek akcji źródła i warunkową karę RNG `006C76C6..006C771E`: 1 572 wywołania / 7 212 punktów kontrolnych, 0 różnic, 81 mutacji wykrytych. Porównane rzeczywiste argumenty, bajt wyniku, short oraz pełny strumień RNG. Format CCHD. [Kontrakt](functions/choice-action-adjust.md).
- [x] Przenieść oceny selectorów 52/55 `006C771E..006C77FF`: 1 716 wywołań / 7 356 punktów kontrolnych, 0 różnic, 88 mutacji wykrytych. Porównane surowe f80 i wynik ftol; 10 nowych fixture’ów zachowuje całkowite różnice PC24/53/64. Format CCHE. [Kontrakt](functions/choice-selector-adjust.md).
- [x] Przenieść korekty presji/kontekstu `006C77FF..006C78E9`: 2 004 wywołania / 7 644 punkty kontrolne, 0 różnic; trzy współczynniki, 48 nowych wzorców, wszystkie 97 mutacji wykryte. Format CCHF. [Kontrakt](functions/choice-pressure-adjust.md).
- [x] Przenieść gałąź taktyki exact word 1 `006C78E9..006C79D5`: predykaty źródła, rzeczywisty RNG 100 000, wczesne odrzucenie, korekta x87 i trzy zmiany kontekstu. 2 292 wywołania / 7 932 punkty kontrolne, 0 różnic; 12 celowanych przejść po draw=0, wszystkie 111 mutacji wykryte. Format CCHG. [Kontrakt](functions/choice-tactic-one.md).
- [x] Przenieść `006C79D5..006C7AAA`: taktyka źródła i pola karne źródła/celu; 2 676 wywołań / 8 316 punktów kontrolnych, 0 różnic, 121 mutacji wykrytych. [Kontrakt](functions/choice-source-box.md).
- [x] Przenieść `006C7AAA..006C7C54`: dwie oceny i premie flag, 2 964 wywołania / 8 604 punkty kontrolne, 0 różnic; 16 celowanych mutacji wykrytych. [Kontrakt](functions/choice-cross-adjust.md).
- [x] Przenieść korekty pozycji/dystansu `006C7C54..006C7FA1`: 2 964 wywołania / 8 136 końcowych punktów, 0 różnic, 11 celowanych mutacji. [Kontrakt](functions/choice-route-adjust.md).
- [x] Przenieść bliskość, wolną drogę i aktywność `006C7FA1..006C8257`: ten sam pełny korpus, 0 różnic, 10 celowanych mutacji. [Kontrakt](functions/choice-near-adjust.md).
- [x] Domknąć końcowe losowania, relacje, akcje i samodzielny caller. [Pełny port i raport](functions/choice-caller-port.md).
- [x] Zdefiniować jawną domenę wejść i obliczać punkty/propozycje samodzielnie w Odin. Korpus nie dowodzi wszystkich kombinacji grafu ani live.
- [x] Rozszerzyć niezależny port i natywny oracle dispatchera do granicy przed `00711370`, bez atrap osiąganych helperów.

`006C6A30` ma 2 093 instrukcje, 24 różne cele CALL i dziewięć statycznych
miejsc RNG. Już wstępne wyjście zużywa dwa losowania i zapisuje wynik — nie
jest pustą ścieżką. Pełny port pozostaje otwarty.
[Analiza i kontrakty](functions/corridor-choice.md),
[raport helpera korytarza](experiments/corridor-result.json).

[Stan zależności i kolejność oracle](functions/choice-dependencies.md).
Łańcuch `006F9F90 -> 006CBC00 -> 006CD330` ma już pełny oracle i port
w opisanej domenie, bez ograniczania do wariantu bez RNG: 22 710 faktycznych
losowań, powtórzenie identyczne, dziesięć wykrytych mutacji. Wybrane słowo
tabeli kąta jest jawnym wejściem; inicjalizacja tabeli pozostaje poza portem.
[Kontrakt i wyniki](functions/angle-gate.md). Łańcuch
`006CB780 -> 006FA1E0 / 006F4650` również jest domknięty:
[opis i wynik](functions/goal-predicate.md), [raport](experiments/goal-predicate-result.json).
Próg jest porównany z rzeczywistym f32 oryginału; kody 0/1/2 nie są spłaszczone
do bool. Wspólne porównanie kąta wydzielono bez zmiany wyników pełnego oracle.
`006CBAD0` i `006BD5B0` są już porównane z oryginałem:
[opis](functions/forward-guards.md), [raport](experiments/forward-guards-result.json).
Doszedł [lookup 006E1CD0](functions/record-lookup.md) z zachowaniem null
i pierwszego trafienia. Na poziomie bezpośrednich wywołań pozostają większe
grupy `00713E90`, `00897DC0` i runtime numeryczny `00945FF0`,
wraz z ich zależnościami i integracją pełnego wyboru. Nie jest to szacunek
trzech małych zadań ani zamknięty graf.


`006BCE80` jest już domknięta dla rzeczywistych flag 0 tego callera:
[opis i domena](functions/neighbor-choice.md), [raport](experiments/neighbor-choice-result.json).
1 801 remisów i 81 wejść ze zmianą wybranej komórki między PC są porównane
z oryginałem, razem z pełnymi ocenami f80 i losowaniami. Powtórzenie identyczne,
14 mutacji wykrytych. Nie rozszerza to pokrycia na inne flagi ani na live.

## Aktualne TODO sesji — kontynuacja za `007110BB`

- [x] Domknąć analizę `006CE310` i `006BCBD0`, w tym rzeczywiste argumenty rejestrowe, signedness, aliasy wyjść, listę kandydatów, stałe x87 i dalsze zależności.
- [x] Wybrać kolejną jawną granicę dispatchera dochodzącą do zapisu `player+29`; rozdzielić wariant trybu 4 i pozostałe ścieżki, ustalić komplet wejść/wyjść bez skracania trudnych gałęzi.
- [x] Przygotować powtarzalne oryginalne oracle zależności i wybranej granicy, z faktycznymi wywołaniami RNG oraz zmianami pamięci; bez atrap brakujących funkcji.
- [x] Rozszerzyć wersjonowany ślad o nowe pola/listy, argumenty i wyniki RNG oraz zapisy; zachować v1/v2 i wykrywanie pierwszej różnicy/brakujących danych.
- [x] Portować domknięte zależności i krok w Odin, porównać z oryginałem i utrzymać regresję geometrii oraz decyzji cache.
- [ ] Przechwycić zwykłe wywołania w ponownie przygotowanym izolowanym meczu (poprzedni proces Arsenal–Bolton już nie działa), odtworzyć komplet wejść/wyjść i oddzielić pokrycie live od syntetycznego.

Poprzednia seria została zapisana w commicie `c31ed07`. Nowa analiza wskazuje
zapis słowa `player+29` za obliczeniem zależnym od `006BCBD0`, odległości i
warunkowego RNG. `006CE310` dostarcza pięć bajtów pomocniczych; jej wynik sam
nie jest wykonaniem akcji. [Eksport](functions/decision-continuation-static.json).

Bieżący wynik: `006CE310` ma już pełny oracle i port: 262 144 przypadki,
1 572 864 porównań bajtowych, 0 różnic, identyczne powtórzenie i wykryte
mutacje wszystkich sześciu wyjść. [Opis](functions/score-context.md),
[raport](experiments/score-context-result.json). To gotowa zależność; wynik całej granicy podano poniżej.

`006BCBD0` ma już oracle wykonujący oryginalną listę i kopiowanie rekordów
na prawdziwej prywatnej stercie Win32 (jawny tryb CRT 0, udane alokacje).
Port: 1 536 przypadków, 4 608 porównań skalarnych i 2 055 168 bajtów
rekordów wyjściowych z paddingiem, 0 różnic. Osobno 3 146 112 kombinacji
arytmetyki x87, 0 różnic. Powtórzenia identyczne; siedem mutacji wykrywanych.
45 wejść helpera i 6 320 par numerycznych zależy od PC — port nie używa
naiwnego hostowego float64. [Opis i domena](functions/pressure.md),
[raport](experiments/pressure-result.json). Brak pomiaru live tej funkcji.

Punkty 1–2 zamknięte dla opisanej domeny udanej alokacji: wybrano wejście
`007110BB` i dwa wyjścia przed `007111F9` / `00711339` (tryb 4 wychodzi
wcześniej bez zapisu +29). Nie pomijamy trudnych gałęzi pozostałych trybów.
Punkty 3–5 również zamknięte w opisanej domenie syntetycznej. Oryginalna
pełna granica i port Odin: 3 072 przypadki, 0 różnic, identyczne powtórzenie,
13 wykrytych mutacji; 1 245 rzeczywistych wywołań RNG, w tym 474 rekurencyjne.
Porównano pełne ramki, surowy wynik pressure, słowo +29, cache/BL, listy
z kopiami rekordów oraz argumenty, wyniki i stany wszystkich losowań.
126 wejść zależy od precyzji x87. Tryb 4: 294 wcześniejsze wyjścia bez zapisu.
[Raport kroku](experiments/decision-step-result.json).

Ślad v3: 144 zgodne rekordy, identyczne powtórzenie, wykrywane mutacje
wartości i brakujące dane, sprawdzona pierwsza różnica oraz kody CLI.
Zachowano v1/v2; regresja geometrii, cache, score i pressure bez różnic.
[Kontrakt v3](structures/decision-step-trace-v3.md),
[raport śladu](experiments/decision-step-trace-result.json).
**Pozostał punkt 6: przechwyt i replay tej granicy w działającym meczu.**
Dotychczasowy live dotyczy poprzedniej granicy cache.

Przygotowano tracer nowej granicy z siedmioma punktami i parowaniem
zagnieżdżonego RNG. Kontrolowany proces wykonujący oryginalny kod:
64 pełne pary zgodne z niezależnym oracle i dwoma replayami Odin; 34 losowania,
14 rekurencyjnych, 66 dopisanych kopii rekordów, 7 wcześniejszych wyjść trybu 4.
[Raport testu przechwytu](experiments/decision-tracer-self-result.json),
[instrukcja i ograniczenia](structures/decision-step-acquisition.md).
Poprzednia pauza nie przetrwała zakończenia procesu. Nowa izolowana kopia działa,
ale narzędzie UI nie powiązało okna Wine; nie potwierdzono zwykłej fazy meczu
ani nie uzbrojono przechwytu decyzji. Punkt 6 pozostaje otwarty.
[Kontrakt i zależności](functions/decision-continuation.md).

## Zamknięte TODO poprzedniej serii

- [x] Zbadać `006CE110` i `006CE310` oraz potrzebne wcześniejsze warunki `006CB700`/`006CB780`: eksport instrukcji, rzeczywiste wejścia/wyjścia, odczyty/zapisy, wywołania PRNG i graf dalszych zależności. Zacząć od kontynuacji dispatchera za `00711096`.
- [x] Wybrać najmniejsze rozszerzenie gotowego podkroku dochodzące do konkretnej decyzji i jej skutku. Ustalić jawne granice, warunki wejścia, używane pola i wszystkie wyjścia; oddzielić przygotowanie parametrów zdarzenia od faktycznego zapisu jego skutków. Nie zgadywać znaczenia gałęzi na podstawie nazw.
- [x] Przygotować oryginalny oracle dla wybranej granicy: komplet zależności, przypadki zwykłe/graniczne i powtórzenie od tego samego stanu. Przechwycić rzeczywiste argumenty/wyniki RNG i zmienione pola; nie zastępować brakującej logiki atrapami ani zerami. Domknąć zależności przed portem.
- [x] Dostosować format śladu i porównywarkę do rozszerzonego kroku: porządek rzeczywistych losowań, stan przed/po, decyzja i trwałe zmiany; dodać czas symulacji, jeśli krok go używa. Przy zmianie kontraktu nadać nową wersję i zachować obsługę v1. Sprawdzić pierwszą różnicę oraz mutacje losowań, zapisów i brakujące dane.
- [x] Zaimplementować rozszerzony krok i jego konieczne zależności w Odin, porównać z przygotowanym oryginałem oraz utrzymać regresję gotowych helperów i podkroku przestrzennego. Wyjaśnić pierwszą rozbieżność przed poszerzeniem granicy.
- [x] Przygotować zwykłą fazę kolejnego izolowanego meczu (obecny jest na Full Time), przechwycić pełne używane wejścia i wynik rozszerzonego kroku na granicach rzeczywistych wywołań, odtworzyć w Odin. Raportować wyłącznie zmierzone gałęzie, osobno od korpusu syntetycznego; sprawdzić przywrócenie instrukcji i zaktualizować pozostały zakres etapu 5.

Cel tej serii: przejść od dwóch zapytań przestrzennych do porównanej decyzji
z jej rzeczywistymi skutkami. Punkty zaczepienia i obecna granica:
[podkrok dispatchera](functions/spatial-preparation.md).
Zakres dalszych zależności ustali analiza; lista nie zakłada, że sześć punktów
zamknie cały dispatcher lub etap 5. Pełne warunki odbioru pozostają w
[TODO etapu 5](STAGE-5-TODO.md).

## Decyzja cache — bieżąca seria

Zamknięto analizę, granicę, oracle, ślad v2 i port. [Opis granicy](functions/role-cache-step.md),
[format v2](structures/spatial-step-trace-v2.md). Oryginał: 12 288 przypadków,
identyczne powtórzenie. Odin: 1 044 480 porównań, 0 różnic, 246 obserwacji
zmiany pól zawodników. Ślad: 240 rekordów, 0 różnic, wykryte mutacje sześciu
grup i 13 brakujących pól, zachowana obsługa v1. Regresja przygotowania:
909 792 przypadki / 1 819 584 porównania, 0 różnic.

Granica `00711046..007110BA` wybiera cache i rzeczywiście zmienia wskaźniki
cache/pola składu. Nie obejmuje pełnego zdarzenia ani aktualizacji wyniku.
Brak wywołań RNG i odczytów czasu w tej domkniętej granicy; nierozwiązane
`006F9F90` należy do zewnętrznego warunku `006CB780`, nie do tej granicy.
Punkt 6 zamknięty: [pomiar live](experiments/role-cache-live-01-result.json),
Arsenal–Bolton, 22.08.2001, pierwsza połowa, zegar 62..200. Przechwycono
100 pełnych par wejście/wyjście: 8 500 porównań, 0 różnic, zgodny ślad v2
i powtórzenie Odin. Strony 0/1: 58/42; zwracane indeksy 20/0. We wszystkich
przypadkach oba cache były ważne (0,20) i pozostały bez zmian; nie zmieniły
się sloty. Gałęzie unieważnienia, odbudowy cache i zmiany slotów są pokryte
**korpusem syntetycznym**, nie tym pomiarem live. PRNG i x87 zachowane,
64 KiB meczu bez nieoczekiwanych zapisów, oba miejsca breakpointów odczytane
niezależnie po odłączeniu i przywrócone. Gra pozostaje na pauzie w 19. minucie
przy 0:0; wynik spotkania nie jest częścią walidacji.

Całe TODO tej serii (6/6) zamknięte w jawnej granicy. Etap 5 nadal otwarty.
Następne rozszerzenie wymaga kontynuacji za `007110BB`, domknięcia używanej
logiki `006CE310` i ustalenia kolejnego faktycznego skutku z instrukcji;
nie należy utożsamiać wyniku jej pomocniczych obliczeń z wykonaniem akcji.

## Zamknięta seria: minimum odległości i podkrok dispatchera

- [x] Port `006C3950` do Odin: jawne wejścia 20 kandydatów, słowa taktyczne, cel i include-busy; zachować filtr bitu 0, float32 oraz wyniki szczególne 0/5000. [Analiza](functions/minimum-distance.md).
- [x] Porównać port `006C3950` z 2 519 424 wynikami oryginału; sprawdzić mutację wyniku, granice domeny i pomijane ścieżki odczytu. Nie zaliczać odrzuceń API jako wyników oryginału.
- [x] Live `006C3950`: 40 wywołań / 0 różnic bitów z Odin; jedyny obserwowany caller `00711069`, include-busy=1, obie strony, licznik 790..826. 80 próbek x87 `027F`, PRNG bez zmian, mutacja wykryta, sześć miejsc instrukcji przywrócone. Odczyt rejestrów Wine przez TOP sprawdzony na znanych wynikach i TOP 6/7. [Raport](experiments/minimum-live-01-result.json).
- [x] Wybrano podkrok przygotowania danych przestrzennych `00711046..00711095` w `007109F0`: 24 instrukcje, wyjście przed `00711096`; minimum odległości i ważona liczba pobliskich przeciwników. Domknięto brakującą zależność `006C3A00`. Brak RNG i trwałych zapisów meczu w tym zakresie. To przygotowanie danych, nie pełna akcja. [Opis i graf](functions/spatial-preparation.md).
- [x] Format śladu v1 i pierwsza różnica: 234 oryginalne/Odin rekordy, powtarzalność obu przebiegów; mutacje zapytań/wyników, stanu, RNG, kolejności i dwóch rozbieżności wykryte. Sześć prób brakujących pól odrzuconych. Sekwencja RNG podkroku jest pusta; nie jest to walidacja kroku losującego. [Format](structures/spatial-step-trace-v1.md).
- [x] Port podkroku i `006C3A00`: 909 792 przypadki oryginalnych instrukcji / 1 819 584 porównania / 0 różnic, PC24/53/64, 13 scenariuszy, obie strony. Powtórzenie identyczne, mutacje float/count wykryte; bufory meczu/taktyk i prywatne globale RNG bez zmian. Następne zależności `006CE110`/`006CE310`, wcześniejsze `006CB700`/`006CB780` i dalsze decyzje/zdarzenia pozostają poza granicą. [Raport](experiments/spatial-preparation-port-result.json).

Wynik portu `006C3950`: 2 519 424 porównania bitów float32 / 0 różnic, 982 odrzucone współrzędne na czytanych ścieżkach, 5 sprawdzonych pominiętych ścieżek, mutacja wykryta. [Raport](experiments/minimum-distance-port-result.json).

**Ta seria sześciu punktów zamknięta w opisanym ograniczonym zakresie.**
Realizuje fragmenty M1/M4; podkrok przygotowania nie wykonuje jeszcze akcji z M5.
**Nie zamyka całego punktu 5 planu**.
Pełna lista pozostałych prac i warunki odbioru: [TODO etapu 5](STAGE-5-TODO.md).
Stan na 2026-10-16: brak własnego pełnego meczu i brak pełnego śladu meczu
porównanego z oryginałem. Dotychczasowe wyniki dotyczą ograniczonych fragmentów.

Aktualny stan izolowanej gry: Full Time Blackburn 1–2 Arsenal, 18.08.2001;
tracer odłączony i instrukcje przywrócone. Następny etap: poszerzyć podkrok
o decyzję i skutki zdarzenia po zbadaniu kolejnych zależności oraz pozyskać
jego pełne wejścia live. Ślad złożonego podkroku pochodzi z prywatnego PE;
live dotyczy osobno samego `006C3950`.

## Zamknięta seria: predykat wyboru i następny odbiorca geometrii

- [x] Ustalić jawny kontrakt API Odin dla `006C3010`: badany zawodnik, 20 kandydatów danej strony, słowo taktyczne i cel. Zachować signed-byte filtering, porównania float32 oraz regułę remisu dla słowa równego 1; opisać odrzucanie wejść spoza domeny osobno od zachowania oryginału.
- [x] Zaimplementować predykat `006C3010` w Odin, wykorzystując gotowy lookup `006F09B0`; bez PRNG i modyfikowania stanu meczu. Nie przypisywać znaczenia słowu taktycznemu 1 bez dodatkowego dowodu.
- [x] Porównać port z 839 808 zapisanymi wynikami oryginału: wszystkie 12 scenariuszy, obie strony, PC24/53/64; sprawdzić wykrycie mutacji wyniku i granice domeny API. Każdą różnicę wyjaśnić przed rozszerzeniem zakresu.
- [x] Rzeczywiste wywołania `006C3010`: przygotowano zwykły mecz Blackburn–Arsenal (18.08.2001), 100 wywołań / 0 różnic z Odin, obie strony i cztery adresy powrotu, 200 próbek x87 `027F`, PRNG bez zmian wewnątrz każdego wywołania. Wejścia i wynik potwierdzają 84 bliższych kandydatów, 7 remisów i 9 akceptacji; wszystkie słowa taktyczne = 1. Pięć miejsc instrukcji niezależnie sprawdzone po odłączeniu. [Raport](experiments/selector-live-01-result.json).
- [x] Zbadać następnego małego odbiorcę geometrii `006C3950`: instrukcje, zależności, filtrowanie kandydatów i wartości szczególne; przygotować przypadki oryginału przed decyzją o porcie. Uzupełnić mapę połączeń z dispatcherem na podstawie zweryfikowanych odwołań.

Kolejność nowej serii: kontrakt → port `006C3010` → pełne porównanie
syntetyczne → rzeczywiste wywołania → przygotowanie `006C3950`.
Punkt startowy: [kontrakt i przypadki oryginału](functions/nearest-candidate.md).
Przy każdym zakończonym punkcie dopisać wynik, zakres i odnośnik do raportu.
Dogrywka, karne, pełny scheduler i port całego dispatchera nie należą do tej listy.

**Pięć punktów tej serii zakończone w opisanym zakresie.** Następny etap:
port `006C3950` i porównanie z przygotowanym korpusem; dodatkowe gałęzie live
`006C3010` (inne słowa taktyczne i akceptacja przy zerowej odległości) pozostają
bez obserwacji. Stan izolowanej gry po tamtej serii: pauza, minuta 71, ekran Arsenal
Tactics po czerwonej kartce Henry'ego; tracer odłączony. Ślad selektora dotyczy
wcześniejszego licznika 4..55 w pierwszej połowie, nie późniejszej karty/pauzy.

Wynik analizy `006C3950`: 63 instrukcje, pięć zweryfikowanych wywołań (w tym dispatcher `007109F0`), filtr bitu 0 słowa taktycznego, wartości 0/5000. Przygotowano 2 519 424 przypadki oryginału / 0 różnic kontraktu, powtórzenie identyczne. [Opis](functions/minimum-distance.md).

Wynik pierwszych trzech punktów: API `Selection_Subject` / 20 kandydatów, port `is_nearest_candidate`, 839 808 porównań / 0 różnic; 1473 odrzucone współrzędne, 4 zaakceptowane pominięte ścieżki, mutacja wykryta. [Raport](experiments/nearest-candidate-port-result.json).

## Zamknięta seria: geometria, zegar i dokładny replay

- [x] Geometria `006F09B0`: sprawdzono wszystkie 20 instrukcji, signed-byte narrowing i domenę x=0..8/y=0..11; eksport 108 dokładnych float32 z `00A15E44` i niezależna kontrola danych PE.
- [x] Port lookupu w Odin: wszystkie 11 664 pary źródło/cel × PC24/53/64 = 34 992 porównania / 0 różnic; 982 wejścia spoza domeny odrzucone, mutacja wyniku wykryta. [Opis i raport](functions/pitch-distance.md).
- [x] Pierwszy pomiar zegara: 11 jednostek/min potwierdzone dzieleniem w dwóch odbiorcach oraz GUI 5/7/8 przy liczniku 59/82/93. Pauza: stały zegar i PRNG; zsynchronizowany cykl Resume/Pause: 160 próbek. 31 bezpośrednich instrukcji zapisu zweryfikowanych w Ghidrze; zapisy przez aliasy i pełny scheduler poza tym zakresem. [Raport](experiments/clock-observation-result.json).
- [x] Przerwa i koniec regulaminowego czasu `006BD930`: 77 + 53 wywołania, 263 próbki x87 `027F`, 3 losowania / 0 rozbieżności PRNG, bez odświeżeń wewnątrz helpera. Przerwa: 536/495/+40 → 495/990/+0, wynik 1; koniec: 1019/990/+28 → próg 0, seria 4, wynik 4 i ekran wykonawców karnych. Sekwencja wejść/wyjść, bez śladu każdego zapisu wewnątrz funkcji. [Opis](functions/period-boundaries.md).
- [x] Komplet zależności na wejściu jednego rzeczywistego callera po zmianie Bergkamp → Lauren: 547 rekordów przy zatrzymanym zdarzeniu debuggera, powtórny odczyt identyczny; wszystkie modelowane końcowe wyjścia i granice losowań kontra Odin: 136 porównań / 0 różnic, mutacja wykryta. To pierwszy caller grupy aktualizacji, slot 0, nie wywołanie samego Laurena. [Opis](functions/entry-caller-replay.md).
- [x] Wydzielono mały predykat wyboru `006C3010` z pętli `006B98C0`: 75 instrukcji, cztery zależności, jawne wejścia/AL, reguła remisu zależna od słowa taktycznego badanego zawodnika. Przygotowano 839 808 przypadków oryginału, 12 scenariuszy, obie strony i PC24/53/64; kontrakt bez różnic, powtórzenie identyczne. Port selektora pozostaje następnym etapem. [Opis](functions/nearest-candidate.md).

Kolejność: geometria → pomiar zegara → granice okresów → dokładny replay
wywołania → pierwszy fragment wyboru akcji. Nie zamykamy całego silnika
na podstawie ukończenia pojedynczej serii. Szczegóły i punkty zaczepienia:
[mapa przebiegu](functions/inplay-flow.md).

**Ta seria sześciu punktów jest zamknięta w opisanym zakresie.** Stan
izolowanej gry po tamtej serii: pauza przy 90. minucie, ekran Arsenal Penalty Takers;
tracery odłączone, instrukcje przywrócone. Nie przeprowadzono serii karnych.

Następny etap do realizacji: port `006C3010` do Odin i porównanie z zapisanymi
839 808 wynikami oryginału. Dalej: rzeczywisty ślad użycia predykatu oraz
kolejne małe fragmenty dispatchera. Dogrywka, karne, producenci doliczonego
czasu i kolejność pojedynczych zapisów okresu pozostają poza zamkniętą serią.

## Zamknięta seria: pierwszy pomiar podczas gry

- [x] Pierwszy pomiar podczas gry: 22 wywołania, 308 losowań, 374 próbki x87; helper Odin zgodny w 594 porównaniach. Pełny caller na osobnej migawce z 5. minuty: 132 przypadki / 28 116 porównań / 0 różnic.
- [x] Pierwsza zmiana zawodnika i przydziału pozycji: Edu → Ljungberg oraz Vieira ↔ Bergkamp; 11 wywołań po zmianie zawodnika, 10/11 po zmianie pozycji (limit tracera).
- [x] Rozszerzono pełny replay o Liverpool i kontekst meczu po zmianie zawodnika/pozycji; zwykłe kluby, bez nowej walidacji afiliacji.
- [x] Pierwsza mapa pętli stanu, progów okresów i odbiorców atrybutów; wybrano `006F09B0` jako małą zależność geometrii do następnego portu. Pełny zegar i dispatcher pozostają dalszym zakresem.
- [x] Uzupełniająco: sekwencja GUI Copy All → Paste → Undo; widoczna geometria przywrócona, Cancel pozostawił 50 389 bajtów kontekstu meczu bez zmian. Bez nowego dowodu binarnego wszystkich 132 punktów edytora.

Celem sesji jest pierwszy porównany fragment rzeczywistego przebiegu meczu.
Każdą rozbieżność wyjaśniamy przed rozszerzeniem zakresu. Kolejność zgodna
z etapem 5 [planu](PLAN.md); wybór fragmentu do portu zależy od analizy.

### Wyniki punktów 1–4 — pierwszy ograniczony zakres

- [x] Potwierdzono działający izolowany proces i ekran wyboru składu Arsenal–Liverpool.
- [x] Dodano dołączanie tracera do istniejącego procesu oraz adres powrotu i bajty zawodnika przed/po wywołaniu.
- [x] Test launch/detach/attach: 48 uporządkowanych trafień, x87 `0x027F`, poprawne zakończenie procesów testowych; kompilacja bez ostrzeżeń.
- [x] Pomiar po rozpoczęciu meczu i niezależna kontrola przywrócenia czterech instrukcji.
- [x] Końcowy helper na obserwowanych bajtach: 594 porównania z Odin, zero różnic, kontrolna mutacja wykryta.
- [x] Osobna migawka zatrzymanego meczu: 547 rekordów / 272 178 bajtów; powtórny odczyt całej kolekcji identyczny.
- [x] Pełny caller oryginał/Odin na tej migawce: 132 przypadki, 28 116 porównań, zero różnic; oba przebiegi powtarzalne, mutacja wykryta.

[Test tracera](experiments/inplay-tracer-self-test.json). Dołączanie w Wine
generuje dodatkowy breakpoint `ntdll!DbgBreakPoint`; obsługę sprawdzono
na kontrolowanym procesie przed użyciem w grze. Tracer zmienia tymczasowo
pamięć instrukcji i czas wykonania.

Raporty: [ślad podczas gry](experiments/inplay-trace-result.json),
[migawka w pauzie](experiments/inplay-snapshot-result.json),
[pełny replay](experiments/inplay-caller-result.json),
[mapa sterowania i następny port](functions/inplay-flow.md).
Stan po tamtej serii: pauza, minuta 5, Arsenal–Liverpool 0:0; tracer odłączony.
W śladzie 1 naturalne wywołanie `update=false` wraca do `006FCB0D`,
pozostałe 21 `update=true` do `006BBE20`. Druga seria jest ucięta po slocie 9.
Pełny replay migawki i ślad wywołań są oddzielnymi eksperymentami:
nie przechwycono kompletu rekordów zewnętrznych dokładnie na wejściach tych
22 wywołań. Nie deklarujemy pełnej zgodności całego śladu meczu.

[Copy All w GUI](experiments/tactic-copyall-gui-result.json): With Ball →
Copy All → Without Ball → Paste → Undo → Cancel. Sprawdzono menu i widoczną
geometrię zaznaczonej komórki. Próby inspekcji drugiej komórki nie zmieniły
widocznego zaznaczenia, więc nie zaliczono ich jako dodatkowego pokrycia.
Po Cancel prefiks meczu 50 389 bajtów jest identyczny z migawką w pauzie.
Całe 132 punkty nadal mają wcześniejszy oracle, a nie nową binarną próbę GUI.

**Lista tej serii zamknięta w powyższym ograniczonym zakresie.** Następny
konkretny etap: `006F09B0` i tablica `00A15E44` — sprawdzić instrukcje,
wyeksportować dokładne bity, ustalić domenę i porównać oryginał/Odin dla
wszystkich poprawnych par współrzędnych. Potem kolejni odbiorcy geometrii
i pomiar pętli `006B98C0` oraz przejść okresów `006BD930`.
Pełny zegar, dispatcher i ślad całego meczu pozostają otwarte.

## Zamknięte TODO poprzedniej sesji

- [x] Podstawowa walidacja GUI edytora taktyki.
- [x] Pierwszy rzeczywisty zrzut przed rozpoczęciem meczu i kontrola struktury.
- [x] Podstawowe zewnętrzne rekordy staff/player i prefiksy obu klubów.
- [x] Relacje, menedżer i używane wiersze selekcji oraz stan sesji.
- [x] Pierwszy replay API na rzeczywistych danych: selektor źródła, 4 przypadki / 8 porównań / 0 różnic.
- [x] Rekordy linków, wiersze bazy, runtime ID aliasów i bieżąca data.
- [x] Replay lookupu, korekty linku i helpera źródłowego: 31 zawodników, PC24/53/64, 279 porównań / 0 różnic.
- [x] Kontekst rozgrywek/powiązań i stabilny stan oraz tablica PRNG.
- [x] Adapter i wykonanie pełnego API na 22 zawodnikach: 132 przebiegi, bez odrzuceń, powtarzalny wynik; źródła sprawdzone w 93 porównaniach.
- [x] Pełny caller na przechwyconych wejściach kontra Odin: 132 przypadki / 28 116 porównań / 0 różnic.
- [x] x87 na granicach odświeżania oraz ślad kolejności PRNG: 22 wywołania, 308 losowań, 374 próbki `0x027F`, bez rozbieżności.

TODO sesji zamknięte w opisanym zakresie. Pomiar dotyczy przygotowania meczu Arsenal–Liverpool (12.08.2001), przed potwierdzeniem składu; nie całego spotkania. [Raport](experiments/live-match-trace-result.json).

Dalsze rozszerzenia poza zamkniętą listą: ślad podczas gry i zmian zawodników, kolejne konteksty/kluby oraz pełna sekwencja GUI Copy All.

## Aktualny zakres odświeżania — licznik i pełna lista pól

**Tworzenie roboczych float32 w ciągłym przebiegu: 34/34 sprawdzone, 0/34 pozostało.**
**Ciągły przebieg odświeżania floatów dochodzi do oryginalnego końca funkcji:
`0x006EC010..0x006EECA9`. Wszystkie 18 bloków korekt/warunków są sprawdzone.**
Najnowszy test całego callera: 98 304 przypadki, 45 219 840 porównań, zero różnic;
x87 PC24/53/64. Integracja aliasów i rodziców przeszła testy syntetyczne pełnego przebiegu.
Pełny caller sprawdzono też na migawkach przed meczem oraz w pauzie w 5. minucie:
po 132 przypadki / 28 116 porównań / zero różnic.
Na wejściu jednego późniejszego rzeczywistego wywołania przechwycono już
pełny graf zależności i potwierdzono 136 wartości wyjścia/granic losowań;
nie rozszerza to zgodności na wszystkie wywołania meczu.
Końcowy rekord linku jest jawnym wejściem API; jego faktyczne
pochodzenie w testowanym wariancie potwierdza migawka oryginalnego wskaźnika.
Zaznaczenie pól poniżej dotyczy ich tworzenia; późniejsze korekty mają osobną
checklistę. Pełny test obejmuje także końcowe wartości wszystkich 34 floatów.

| Warstwa | Ile pól | Co jest sprawdzone | Co pozostaje |
| --- | ---: | --- | --- |
| Robocze `float32`, `+0x71..+0xF5`, krok 4 | 34 | Tworzenie i końcowe korekty wszystkich 34; pełny replay rzeczywistych migawek przed meczem i w 5. minucie | Pełna zgodność śladu przy kolejnych wywołaniach i dalsze warstwy meczu |
| Dalsze `int16`, `+0x11A..+0x196`, krok 2 | 63 | Tworzenie63/63, dispatcher63/63, obliczana kara i cały caller; także obie rzeczywiste migawki | Pełne wejścia na granicach kolejnych wywołań |
| Wspólne `+0x3B` | 1 pomocnicze `int16` | Wyliczenie i integracja z karą, także w pełnym replayu rzeczywistych migawek | Pełna sekwencja wywołań meczu |

**34 + 63 to dwie warstwy wartości, a nie 97 niezależnych atrybutów profilu.**
Potwierdzenie liczby 34: wszystkie 3139 instrukcji funkcji zostały przejrzane
pod kątem unikalnych docelowych offsetów `FST/FSTP float ptr [ESI+offset]`.
Adresy zapisów i status każdego pola: [pełny spis](structures/working-attribute-inventory.json).
Mapa 63 dalszych pól: [dispatcher int16](structures/derived-attribute-table.json).

**Połączenie obu warstw z obliczaną karą i całym callerem:**
98 304 syntetyczne przypadki,45 219 840 porównań,zero różnic.
Obejmuje `006EECB0..006F05C7`, wszystkie63 wejścia/wyjścia int16,
dziesięć bajtów pomocniczych i `006F44A0..006F45F1` z14 losowaniami.
[Raport](experiments/refresh-caller-result.json), [zakres i ograniczenia](functions/refresh-caller.md).

### Checklist: tworzenie 34 roboczych float32

Nazwy w nawiasach pochodzą ze sprawdzonej mapy społeczności; nie wszystkie
zostały niezależnie potwierdzone w GUI. Nienazwanym polom nie przypisujemy
zgadywanych etykiet. Lista jest uporządkowana według offsetu, nie kolejności kodu.

- [x] `0x71` — tworzenie sprawdzone w ciągłym przebiegu.
- [x] `0x75` — tworzenie sprawdzone w ciągłym przebiegu.
- [x] `0x79` — tworzenie sprawdzone w ciągłym przebiegu.
- [x] `0x7d` — tworzenie sprawdzone w ciągłym przebiegu.
- [x] `0x81` — tworzenie sprawdzone w ciągłym przebiegu.
- [x] `0x85` — tworzenie sprawdzone w ciągłym przebiegu.
- [x] `0x89` — tworzenie sprawdzone w ciągłym przebiegu.
- [x] `0x8d` (Crossing) — tworzenie sprawdzone w ciągłym przebiegu.
- [x] `0x91` (Decisions) — tworzenie sprawdzone w ciągłym przebiegu.
- [x] `0x95` (Dribbling) — tworzenie sprawdzone w ciągłym przebiegu.
- [x] `0x99` (Finishing) — tworzenie sprawdzone w ciągłym przebiegu.
- [x] `0x9d` — tworzenie sprawdzone w ciągłym przebiegu.
- [x] `0xa1` — tworzenie sprawdzone w ciągłym przebiegu.
- [x] `0xa5` (Handling) — tworzenie sprawdzone w ciągłym przebiegu.
- [x] `0xa9` (Heading) — tworzenie sprawdzone w ciągłym przebiegu.
- [x] `0xad` — tworzenie sprawdzone w ciągłym przebiegu.
- [x] `0xb1` (LongShots) — tworzenie sprawdzone w ciągłym przebiegu.
- [x] `0xb5` — tworzenie sprawdzone w ciągłym przebiegu.
- [x] `0xb9` — tworzenie sprawdzone w ciągłym przebiegu.
- [x] `0xbd` — tworzenie sprawdzone w ciągłym przebiegu.
- [x] `0xc1` — tworzenie sprawdzone w ciągłym przebiegu.
- [x] `0xc5` — tworzenie sprawdzone w ciągłym przebiegu.
- [x] `0xc9` — tworzenie sprawdzone w ciągłym przebiegu.
- [x] `0xcd` — tworzenie sprawdzone w ciągłym przebiegu.
- [x] `0xd1` — tworzenie sprawdzone w ciągłym przebiegu.
- [x] `0xd5` — tworzenie sprawdzone w ciągłym przebiegu.
- [x] `0xd9` — tworzenie sprawdzone w ciągłym przebiegu.
- [x] `0xdd` — tworzenie sprawdzone w ciągłym przebiegu.
- [x] `0xe1` — tworzenie sprawdzone w ciągłym przebiegu.
- [x] `0xe5` — tworzenie sprawdzone w ciągłym przebiegu.
- [x] `0xe9` — tworzenie sprawdzone w ciągłym przebiegu.
- [x] `0xed` (Versatility) — tworzenie sprawdzone w ciągłym przebiegu.
- [x] `0xf1` — tworzenie sprawdzone w ciągłym przebiegu.
- [x] `0xf5` — tworzenie sprawdzone w ciągłym przebiegu.

### Checklist: tworzenie wejść 63 pól int16

**63/63 sprawdzone, 0/63 pozostało.** Odhaczenie oznacza tworzenie wejścia
z floatów, dla wszystkich 63 także połączenie z gotowym dispatcherem.
Kara pozostaje jawnym wejściem tego połączenia; pominięte obliczenia kary
oraz pól pomocniczych nie są nim objęte. Kolejność poniżej: offsety pól.

- [x] `0x11A` — wejście i połączenie z dispatcherem sprawdzone.
- [x] `0x11C` — wejście i połączenie z dispatcherem sprawdzone.
- [x] `0x11E` — wejście i połączenie z dispatcherem sprawdzone.
- [x] `0x120` — wejście i połączenie z dispatcherem sprawdzone.
- [x] `0x122` — wejście i połączenie z dispatcherem sprawdzone.
- [x] `0x124` — wejście i połączenie z dispatcherem sprawdzone.
- [x] `0x126` — wejście i połączenie z dispatcherem sprawdzone.
- [x] `0x128` — wejście i połączenie z dispatcherem sprawdzone.
- [x] `0x12A` — wejście i połączenie z dispatcherem sprawdzone.
- [x] `0x12C` — wejście i połączenie z dispatcherem sprawdzone.
- [x] `0x12E` — wejście i połączenie z dispatcherem sprawdzone.
- [x] `0x130` — wejście i połączenie z dispatcherem sprawdzone.
- [x] `0x132` — wejście i połączenie z dispatcherem sprawdzone.
- [x] `0x134` — wejście i połączenie z dispatcherem sprawdzone.
- [x] `0x136` — wejście i połączenie z dispatcherem sprawdzone.
- [x] `0x138` — wejście i połączenie z dispatcherem sprawdzone.
- [x] `0x13A` — wejście i połączenie z dispatcherem sprawdzone.
- [x] `0x13C` — wejście i połączenie z dispatcherem sprawdzone.
- [x] `0x13E` — wejście i połączenie z dispatcherem sprawdzone.
- [x] `0x140` — wejście i połączenie z dispatcherem sprawdzone.
- [x] `0x142` — wejście i połączenie z dispatcherem sprawdzone.
- [x] `0x144` — wejście i połączenie z dispatcherem sprawdzone.
- [x] `0x146` — wejście i połączenie z dispatcherem sprawdzone.
- [x] `0x148` — wejście i połączenie z dispatcherem sprawdzone.
- [x] `0x14A` — wejście i połączenie z dispatcherem sprawdzone.
- [x] `0x14C` — wejście i połączenie z dispatcherem sprawdzone.
- [x] `0x14E` — wejście i połączenie z dispatcherem sprawdzone.
- [x] `0x150` — wejście i połączenie z dispatcherem sprawdzone.
- [x] `0x152` — wejście i połączenie z dispatcherem sprawdzone.
- [x] `0x154` — wejście i połączenie z dispatcherem sprawdzone.
- [x] `0x156` — wejście i połączenie z dispatcherem sprawdzone.
- [x] `0x158` — wejście i połączenie z dispatcherem sprawdzone.
- [x] `0x15A` — wejście i połączenie z dispatcherem sprawdzone.
- [x] `0x15C` — wejście i połączenie z dispatcherem sprawdzone.
- [x] `0x15E` — wejście i połączenie z dispatcherem sprawdzone.
- [x] `0x160` — wejście i połączenie z dispatcherem sprawdzone.
- [x] `0x162` — wejście i połączenie z dispatcherem sprawdzone.
- [x] `0x164` — wejście i połączenie z dispatcherem sprawdzone.
- [x] `0x166` — wejście i połączenie z dispatcherem sprawdzone.
- [x] `0x168` — wejście i połączenie z dispatcherem sprawdzone.
- [x] `0x16A` — wejście i połączenie z dispatcherem sprawdzone.
- [x] `0x16C` — wejście i połączenie z dispatcherem sprawdzone.
- [x] `0x16E` — wejście i połączenie z dispatcherem sprawdzone.
- [x] `0x170` — wejście i połączenie z dispatcherem sprawdzone.
- [x] `0x172` — wejście i połączenie z dispatcherem sprawdzone.
- [x] `0x174` — wejście i połączenie z dispatcherem sprawdzone.
- [x] `0x176` — wejście i połączenie z dispatcherem sprawdzone.
- [x] `0x178` — wejście i połączenie z dispatcherem sprawdzone.
- [x] `0x17A` — wejście i połączenie z dispatcherem sprawdzone.
- [x] `0x17C` — wejście i połączenie z dispatcherem sprawdzone.
- [x] `0x17E` — wejście i połączenie z dispatcherem sprawdzone.
- [x] `0x180` — wejście i połączenie z dispatcherem sprawdzone.
- [x] `0x182` — wejście i połączenie z dispatcherem sprawdzone.
- [x] `0x184` — wejście i połączenie z dispatcherem sprawdzone.
- [x] `0x186` — wejście i połączenie z dispatcherem sprawdzone.
- [x] `0x188` — wejście i połączenie z dispatcherem sprawdzone.
- [x] `0x18A` — wejście i połączenie z dispatcherem sprawdzone.
- [x] `0x18C` — wejście i połączenie z dispatcherem sprawdzone.
- [x] `0x18E` — wejście i połączenie z dispatcherem sprawdzone.
- [x] `0x190` — wejście i połączenie z dispatcherem sprawdzone.
- [x] `0x192` — wejście i połączenie z dispatcherem sprawdzone.
- [x] `0x194` — wejście i połączenie z dispatcherem sprawdzone.
- [x] `0x196` — wejście i połączenie z dispatcherem sprawdzone.

Tworzenie wszystkich wejść domknięte do `0x006F0425`; potem działa sprawdzony
dispatcher `0x006F0426..0x006F05B6`. Wyliczenie kary i pomocniczych bajtów
przed tworzeniem wejść oraz późniejsze `0x006F44A0` pozostają poza tą kompozycją.
Szczegóły: [pierwsze wejścia int16](functions/derived-input-head.md), [kolejne trzy grupy](functions/derived-input-opening.md), [komplet 63 wejść](functions/derived-inputs-complete.md).

### Dalsze korekty — ostatnia seria

- [x] `0x006EE239..0x006EE2CC`: limit staff i sześć mnożników.
- [x] `0x006EE2CD..0x006EE36D`: flaga `0x40000`, rzeczywisty PRNG `bounded(50)`.
- [x] `0x006EE36E..0x006EE45A`: powiązany rekord, signed progi i reputacja klubu.
- [x] `0x006EE45B..0x006EE496`: maska `0x17`, jakość i `staff57`.
- [x] `0x006EE497..0x006EE4CB`: maska `0x2088`, próg `4250`.
- [x] `0x006EE4CC..0x006EE502`: maska `0x38DA00`, jakość `1` / poniżej `6`.
- [x] `0x006EE503..0x006EE61C`: flaga `0x20000`, ścieżka bez losowania / `bounded(20)`.
- [x] `0x006EE61D..0x006EE72D`: flaga `0x40`, ścieżka bez losowania / `bounded(25)`.
- [x] `0x006EE72E..0x006EE744`: rzeczywiste wcześniejsze wyjście dla `record40=0`; uwzględniony wpływ bajtu na wcześniejszy wybór źródła.
- [x] Cztery funkcje porównujące relacje klub/menedżer: port i 393 216 porównań z oryginałem, bez różnic.
- [x] `0x006EE745..0x006EE82B`: relacja z klubem przeciwnika, korekty `+75` i `+F5`.
- [x] `0x006EE82C..0x006EE918`: relacja z menedżerem przeciwnika, korekty `+75` i `+F5`.
- [x] `0x006EE919..0x006EE9B2`: relacja z własnym klubem, korekta `+F5`.
- [x] `0x006EE9B3..0x006EEA75`: relacja z własnym menedżerem, korekty `+E1` i `+F5`.
- [x] `0x006EEA76..0x006EEBD9`: relacja z zawodnikiem wskazanym przez oryginalny selektor; porównany także wybrany slot.
- [x] `0x006EEBDA..0x006EEC43`: pierwszy signed iloraz z zapamiętanego linku, próg binary64 `1.01`, odejmowanie od `+E1`.
- [x] `0x006EEC44..0x006EECA9`: drugi iloraz, dodawanie do `+E1`, oryginalne zakończenie funkcji.


Szczegóły, testy i ograniczenia: [korekty wspólne](functions/refresh-shared-corrections.md), [losowania 20/25 i record40](functions/refresh-trait-draws.md), [korekty relacji](functions/refresh-relation-corrections.md), [pełny przebieg i końcowe korekty](functions/refresh-complete.md).

### Pozostałe bramki poza powyższą checklistą

- [x] Wszystkie wspólne/kontekstowe korekty floatów do `0x006EECA9`.
- [x] Tworzenie wszystkich **63/63 wejść int16** i połączenie z floatami oraz dispatcherem; kara jest jawnym wejściem.
- [x] `00540A50`: wszystkie82 pary aliasów, obie strony, priorytet i zmiany flag.
- [x] `005409B0/0053B3D0`: klasyfikacja i indeks rodzica.
- [x] `00600A50` z rodzicami oraz `008982B0/00897590`: resolver, wiersz i slot źródłowy na grafie.
- [x] Połączenie resolverów z lookupem rekordów i pełnym odświeżaniem: aliasy, wybór pierwszego/drugiego rekordu, rodzic i dziedziczona kontrola.
- [x] Pełne odświeżanie połączone z obliczaną karą, bajtami pomocniczymi i `0x006F44A0`; pełny caller sprawdzony syntetycznie.
- [x] Podstawowa walidacja GUI: zakładki,drag/Undo,Copy/Paste,Reflect,ograniczenia Overview; Copy All ma osobny oracle, bez nowej próby GUI.
- [ ] Rzeczywisty mecz: wejścia, x87 i kolejność PRNG.

Poniżej znajduje się **chronologiczny dziennik** wcześniejszych etapów.
Starsze listy TODO opisują stan z chwili wpisu; aktualny zakres i licznik są powyżej.

## Historia — pierwsza seria

- [x] Połączyć się z Ghidrą i potwierdzić badany program oraz SHA-256.
- [x] Sporządzić manifest plików i rozpoznać deklarowaną wersję EXE (3.9.68; modyfikacje nadal do sprawdzenia).
- [ ] Zebrać konkretne ustalenia z forum i porównać je z naszym EXE.
- [x] Odczytać techniczny wpis Side Arrows i potwierdzić adres, pola oraz stałe formuły w EXE.
- [ ] Znaleźć odwołania do index.dat, staff.dat i club.dat.
- [x] Znaleźć loader index.dat i sekcje club/staff w indeksie.
- [x] Odtworzyć wstępny układ rekordów index.dat i porównać z plikiem.
- [x] Opisać pierwsze funkcje odczytu i szkic struktur danych.
- [x] Uruchomić diagnostyczny czytnik indeksu w Odin i zweryfikować 22 sekcje.
- [x] Uruchomić pełny proces kopii gry i odczytać ścieżkę EXE, CWD, PRNG i konteksty wątków.
- [ ] Potwierdzić pełny kontrolowany scenariusz GUI i meczu.
- [x] Wykonać izolowany fragment oryginalnego EXE w CrossOver z kontrolowanymi wejściami i x87.
- [x] Wybrać niewielki algorytm do pilotażu: skalowanie kary przez wszechstronność, 0x006EF5AF–0x006EF5D4.
- [x] Odtworzyć fragment skalowania w Odin i porównać z oryginalnymi instrukcjami: 3932160 przypadków, zero różnic.

## Bieżący etap — pełna kara pozycyjna

- [x] Zlokalizować dwie funkcje odczytujące maski pozycji: 0x006C38C0 i 0x006C38F0.
- [x] Potwierdzić inicjalizację czterech wskaźników tablic pozycji w kontekście meczu: [opis](structures/match-position-tables.md).
- [ ] Ustalić znaczenie bitów oraz rozdzielenie pozycji bazowej i strzałki.
- [x] Powiązać maski w PCT, obiekcie taktyki i kontekście meczu.
- [x] Odczytać 40 taktyk w Odin i sprawdzić 440 par masek niezależnym dekoderem.
- [x] Sprawdzić oryginalne przebudowanie masek z siatek: 40 bazowych i 440 celowo zmienionych kopii, zero różnic.
- [x] Powiązać statycznie etykiety With Ball/Without Ball z indeksami siatek oraz maski z rysowaniem Overview.
- [x] Przenieść funkcję obsługi edycji: 6600 operacji z porównaniem stanu i cofania, zero różnic.
- [ ] Potwierdzić powyższe kontrolowaną edycją w pełnym GUI gry.
- [x] Przenieść wyznaczanie masek z siatek do Odin: 6363 taktyki i 5320 operacji edycji, zero różnic.
- [x] Zweryfikować remisy, uśrednianie pozycji i aktualizację markerów, w tym nietypowy remis z GK.
- [ ] Odtworzyć obliczanie kary przed skalowaniem i wpływ na atrybuty.
- [x] Odtworzyć naliczanie bazowe: 6291456 porównań, zero różnic.
- [x] Odtworzyć połączone naliczanie z drugą maską, skalowaniem i zmianą stanu: 18874368 porównań, zero różnic.
- [x] Zlokalizować tabelę 63 dalszych przeliczeń pól i zapisać statyczną mapę gałęzi.
- [ ] Powiązać te pola z nazwami atrybutów i zweryfikować ich przeliczenia wykonaniem.
- [x] Odtworzyć osiem gałęzi i dispatcher 63 pól: 27561216 porównań, zero różnic.
- [x] Odczytać deklaracje player oraz źródło InMatchAttributesRaw; 20 bloków starych bajtów zgodnych z EXE.
- [x] Powiązać osiem bajtów nazwanych w społeczności z roboczymi polami float w 0x006EC010.
- [ ] Rozpoznać znaczenie złożonych pól int16, zachowując odrębność od atrybutów profilu.
- [x] Zmierzyć x87 w pełnym procesie po starcie: cztery wątki z 0x027F (53 bity).
- [ ] Przechwycić rzeczywisty control word x87 oraz wejścia podczas meczu.
- [ ] Porównać pełny algorytm z oryginałem na kontrolowanych scenariuszach.

## Dalsze etapy

- [x] Odtworzyć arytmetykę PRNG i jawny stan: 3 800 031 losowań, zero różnic.
- [ ] Przechwycić kolejność losowań podczas meczu oraz kontrolować pozostałe seedy/zegary.
- [ ] Odtworzyć pojedynczy mecz bez GUI.
- [ ] Odtworzyć aktualizację dnia i sezonu.
- [ ] Zintegrować interfejs raylib i sprawdzić długie przebiegi.

## Potwierdzone ustalenia

- Ghidra: cm0102.exe, PE, x86 32-bit little-endian, baza 0x00400000.
- SHA-256: 0c78e7da6d0bcb4603fa179449bbe6d1b6b5e1c627a22c445d14d489bd9bff86.
- Obecna baza Ghidry zawiera 9241 funkcji; liczba może zmieniać się wraz z analizą.

Szczegółowy zakres i kryteria: [PLAN.md](PLAN.md).

Wyniki pierwszej sesji: [INITIAL_FINDINGS.md](INITIAL_FINDINGS.md).
Manifest obejmuje 812 plików. Powstały [czytnik Odin](../tools/inspect_db/main.odin), [raport sekcji](database_sections.csv) oraz [opis czytników](functions/database-readers.md).

Forum działa przez przeglądarkę. [Rejestr źródeł](sources.md) rozróżnia twierdzenia autora i wyniki weryfikacji.

Zakończono pilotaż [fragmentu kary pozycyjnej](functions/positional-penalty.md): [raport](experiments/penalty-pilot-result.json), [kod Odin](../src/sim/penalty/penalty.odin), [powtarzalny eksperyment](../tools/penalty_oracle/README.md). Pełna gra i debugger podczas meczu pozostają niesprawdzone. Osiągnięto pierwszy kamień milowy dla izolowanego skalowania, nie dla pełnej kary ani meczu.

Nazwy i komentarze pięciu czytników dodano w Ghidrze; zapis zmian: [ghidra_annotations.json](ghidra_annotations.json). Nie potwierdzono jeszcze zapisu projektu na dysk przez GUI.

Najnowszy wynik: [połączone naliczanie kary](functions/positional-penalty-combined.md), [raport 18,8 mln przypadków](experiments/penalty-full-result.json). Następny punkt: pochodzenie masek w taktyce oraz mapowanie i test dalszych pól atrybutów.

Kolejny etap zakończony: [63 przeliczenia pól](functions/derived-attributes.md), [raport 27,5 mln porównań](experiments/derived-attributes-result.json). Robocze nazwy wejść są w [mapie społeczności](structures/player-record-community-labels.json); nazwy złożonych wyjść i ślad meczu nadal otwarte.

Najnowszy etap: [pochodzenie masek taktyki](structures/tactic-layout.md), [raport 480 eksperymentów](experiments/tactics-normalization-result.json). W 115 z 440 miejsc taktyk obie maski się różnią; drugą maskę potwierdzono jako odtwarzaną z siatek, a nie bezwarunkowo przejmowaną z pliku. Następny punkt: interpretacja stanów/UI i port klasyfikatora pozycji.

2026-10-15: stan analizy zapisany i wypchnięty jako `a414b5a` na `origin/main`. Kolejny krok: port `split_position` i `reference_point` w `src/legacy/tactics/reference.odin`. Wyczerpujące porównanie wszystkich poprawnych masek 0..8191, dwóch stanów i 12 komórek: **192 048 punktów, zero różnic** względem oryginalnego x86. [Raport](experiments/tactic-reference-result.json). Uruchomienie: `python3 tools/penalty_oracle/run_reference.py`. Wybór najbliższej pozycji, remisy, aktualizacja markerów i etykiety UI pozostają do przeniesienia; funkcja punktów wzorcowych jest gotowa.


Najnowszy wynik: **[klasyfikator siatek w Odin](functions/tactic-classifier.md)**. Punkty wzorcowe: 192 048 porównań. Klasyfikacja: 6363 przypadki / 69 993 wywołania. Sekwencje edycji: 5320 wywołań z porównaniem masek, markerów, podsumowania i całych siatek po każdym kroku. Wszystkie porównania zgodne. Odtworzono szczególną regułę remisu obejmującego GK. Następny punkt: kontrolowana edycja taktyki w pełnej grze, potwierdzenie etykiet stanów oraz powiązanie wejść klasyfikatora i kary z rzeczywistym stanem meczu.


Kolejny etap bez dodatkowego ponaglenia: **[PRNG i seeding](functions/random-stream.md)**. Port tabelowego generatora i CRT przeszedł 3 800 031 losowań / 4 019 343 porównania stanu, zero różnic dla trzech precyzji x87. Zapisano [1285 miejsc wywołań w zakresie meczu](structures/random-match-callers.json), potwierdzono statycznie argument `-seed` i zewnętrzne reseedowanie CRT. Następna bramka to kontrolowany ślad pełnej gry.

Próba GUI: kopia gry w ignorowanym `build/runtime-game` została uruchomiona przez CrossOver, a następnie zakończona po sprawdzeniu procesu. Nie potwierdzono widoku gry. Computer Use zgłasza oczekiwanie na dokończenie uprawnień w oknie konfiguracji; brak sterowania GUI nie blokuje analizy statycznej i izolowanych eksperymentów. Oryginalny katalog `game/` nie służył jako katalog roboczy próby.

Diagnostyka GUI: użytkownik potwierdził włączenie Nagrywania ekranu i Dostępności. Po resecie sesji CUA i ponownej próbie CrossOver narzędzie nadal zgłasza `Computer Use permissions are not granted`. Do sprawdzenia po pełnym ponownym uruchomieniu aplikacji ChatGPT/Codex; nie zakładamy, że brakuje któregoś systemowego przełącznika.


Aktualny etap: **[edytor i nazwy stanów](functions/tactic-editor.md)**. Potwierdzono statycznie With Ball → stan 1 i Without Ball → stan 0 oraz drogę masek do rysowania Overview. Oryginalny callback edycji porównano z Odin: 2641 sekwencji / 6600 operacji, zero różnic, w tym kopia do cofania i blokady.

**[Pełny proces i izolacja](experiments/runtime-isolation.md)**: dostęp Computer Use działał po dodaniu helpera do nagrywania ekranu; poprzedni brak uprawnień jest rozwiązany. Pozostały przekroczenia czasu obsługi okien Wine/CrossOver. Odtworzono przekierowanie CWD przez rejestr; oddzielna butelka `cm-analysis` wskazuje kopię gry. Dwa odczyty procesu potwierdzają izolację, stabilny PRNG i x87 0x027F w czterech wątkach ([raport](experiments/runtime-startup-result.json)). Nie jest to jeszcze pomiar meczu. Użytkownik został zapytany, czy Mac jest odblokowany; odpowiedź pozwoli wykluczyć jedną z przyczyn timeoutów GUI.


Dalszy krok: reguły widoczności Overview i siatek są w `src/legacy/tactics/visibility.odin`. Porównano 638 000 wyników na 2320 taktykach, w tym wszystkie wartości signed-char markerów i wielokrotne nakładanie; zero różnic ([raport](experiments/tactic-visibility-result.json)). Nazwy i komentarze sześciu funkcji eksportowano do [ghidra_editor_annotations.json](ghidra_editor_annotations.json).

Automatyczna kontynuacja: włączono heartbeat tego czatu co godzinę (`kontynuacja-analizy-cm-01-02`). Ma przechodzić do kolejnych wykonalnych etapów, aktualizować tę listę i nie ponawiać bez końca niezmienionych błędów GUI. Powiadomienia dotyczą istotnych wyników albo nowych blokad.

2026-10-15: użytkownik potwierdził odblokowanie Maca. Ponowny odczyt CrossOver nadal kończy się `timeoutReached`; blokada ekranu jest wykluczona i nie ma nowego dowodu na brak uprawnień. Analiza statyczna trwa dalej: potwierdzono bezpośrednią ścieżkę intro 0x005CCCD0 → 0x005CD0BD → parser `-seed` 0x0081B890. Losowanie wyboru obrazu intro poprzedza parser, dlatego snapshot startowy nie potwierdza zastosowania argumentu. Szczegóły w [opisie PRNG](functions/random-stream.md).

2026-10-15, kolejna próba: **GUI gry dostępne**. Po zamknięciu procesów i czystym starcie przez vendorowy launcher `cm0102.app` można odczytać okno i wysyłać wejście. Escape przeprowadził z czarnego intro do Setup Game; Start New Game → Select League(s) → Next wyświetla prośbę o CD. Potrzebna ścieżka do lokalnego nośnika, o którą zapytano użytkownika. Meczu ani edycji taktyki jeszcze nie potwierdzono. Raport odczytu procesu odświeżono; probe zawiera teraz kandydaty adresów ze stosu. Szczegóły: [izolacja i GUI](experiments/runtime-isolation.md).

2026-10-15: **CD wykryte, ładowanie bazy rozpoczęte**. Zamontowane
`/Volumes/CM0102` jest już przypisane jako D: w `cm-analysis`.
Potwierdzenie OK usunęło komunikat Insert CD; widoczny postęp ładowania
Player histories. Kontynuacja do kontrolowanej rozgrywki.

Po odczycie nośnika gra pokazała „CD Not Required”, następnie formularz
Enter Name. Baza została załadowana. Wprowadzanie tekstu przez typeText
pozostawiło tylko ostatnie litery (M / S); klawisze Tab i Return działają,
lecz kliknięcia na tym etapie zgłaszają `noWindowsAvailable`. Ponowne
powiązanie aplikacji i Raise nie usunęły błędu. Zrzuty okna nadal działają.
Nie potwierdzono zatwierdzenia menedżera ani wejścia do meczu.

2026-10-15, kontynuacja niezależna od GUI: rozpoznano statycznie
**[akcję Undo edytora](functions/tactic-undo.md)**. Przycisk ma akcję 15;
fragment `0x008A1312..0x008A133B` kopiuje 0x3C1F bajtów z backupu do
taktyki i zużywa dostępny krok cofania, zachowując sam backup. Brak
przeliczenia klasyfikatora i resetu flagi `changed` w tym fragmencie.
Test wykonania Undo i jego port pozostają do wykonania; wcześniejszy
raport edytora potwierdzał jedynie tworzenie kopii.

2026-10-15: **Undo przeniesione i porównane: 24 576 przypadków, zero
różnic** ([raport](experiments/tactic-undo-result.json)). Test oryginalnych
42 bajtów wykrył i skorygował wcześniejsze założenie: `changed` leży
w kopiowanym obszarze, więc Undo przywraca jego wartość z backupu.
Model edytora przechowuje teraz również `backup_changed`. Porównano
pola częściowej taktyki, zachowanie kopii oraz flag; pełny handler/UI
i sekwencje wielu oryginalnych wywołań pozostają osobną walidacją.

Dalsza walidacja Undo: 49 152 oryginalne wywołania na 24 576 przypadkach.
Po drugim cofnięciu cały bufor UI pozostaje niezmieniony; zero różnic
w porównaniu obsługiwanych pól z Odin.

2026-10-15: na prośbę użytkownika wstrzymano godzinowe wznawianie
(status PAUSED). Dwa kolejne etapy wykonano w jednej turze:
- [x] Odbicie komórki: 140 sekwencji, 6960 operacji / 76 560
  klasyfikacji; zero różnic względem oryginalnego 0x005B47A0.
- [x] Kopiowanie/wklejanie komórek i całych stanów: 140 sekwencji,
  8080 operacji / 456 720 klasyfikacji; zero różnic.
- [x] Przenieść i porównać callback UI wklejania, w tym gating,
  schowek oraz tworzenie kopii Undo w sekwencjach operacji.
Szczegóły: [operacje siatek](functions/tactic-grid-operations.md),
raporty tactic-mirror-result.json i tactic-clipboard-result.json.

2026-10-15: **Callback UI wklejania przeniesiony do Odin**:
140 sekwencji / 46 000 operacji wklejania i Undo, zero różnic
([raport](experiments/tactic-paste-result.json)). Porównano bieżącą
taktykę, backup, podsumowania oraz flagi po każdej operacji. Oryginalny
callback dodatkowo sprawdzono pod kątem niezmienności całego UI przy
odrzuceniu, pełnej kopii Undo i zachowania schowka. Uwzględniono także
nietypowe bajty trybu i rodzaju schowka. Szczegóły:
[operacje siatek](functions/tactic-grid-operations.md).
Następna bramka: edycja i wklejanie w pełnym GUI oraz powiązanie
masek i atrybutów z rzeczywistym stanem meczu.

2026-10-15: na prośbę użytkownika ponownie uruchomiono automatyczną
kontynuację kolejnych bramek co godzinę. Poprzednia automatyzacja nie
istniała już w aplikacji; utworzono aktywny heartbeat tego czatu
`kontynuacja-analizy-cm-01-02`. Powiadomienia tylko o istotnych wynikach,
ukończeniu, nowych blokadach lub wymaganej akcji użytkownika.

2026-10-15: **Akcje kopiowania z trwałym schowkiem zakończone**:
140 sekwencji / 120 800 operacji kopiowania, wklejania i Undo,
zero różnic ([raport](experiments/tactic-copy-actions-result.json)).
Kopiowanie działa przy blokadzie edycji; Overview zachowuje poprzedni
schowek. Porównano oba bufory schowka po każdym kroku. Wykonano
oryginalne ciała akcji 16/17, nie cały dispatcher wejścia.

Dostęp Computer Use w tej sesji potwierdzony przez bibliotekę @oai/sky:
lista aplikacji i odczyt panelu CrossOver działają. Odczyt launchera
`/Users/pushupek/Applications/CrossOver/cm0102.app` ponownie zgłosił
`timeoutReached`; bramka pełnego GUI pozostaje otwarta.

2026-10-15: **Połączenie masek taktyki z karą w częściowym kontekście
meczu przeniesione i porównane**. Nowy port
`src/legacy/match/positions.odin`: trzy czytniki masek, flagi slotów
oraz naliczanie kary i aktualizacja właściwego licznika drużyny.
40 par PCT, 15 728 640 odczytów masek, 168 960 obliczeń kary,
zero różnic ([raport](experiments/match-positions-result.json)).
Szczegóły i granice: [tablice pozycji](structures/match-position-tables.md).
- [x] Zweryfikować połączenie tablic obu drużyn, slotów i flag z karą
  na rzeczywistych maskach PCT w syntetycznym kontekście.
- [ ] Przechwycić i porównać te wejścia w uruchomionym meczu.
- [ ] Odtworzyć wcześniejsze odświeżanie i tworzenie pól atrybutów;
  późniejszy dispatcher 63 pól ma już osobny port i raport.

2026-10-15: **Pierwsze robocze atrybuty przed karą przeniesione**:
Decisions (+0x91) i Handling (+0xA5) z funkcji 0x006EC010.
18 874 368 porównań bitów float32, zero różnic przy x87 24/53/64.
[Raport](experiments/working-attributes-result.json),
[opis zakresu](functions/derived-attributes.md). Port ma jawną ograniczoną
domenę modyfikatora (wielokrotności 2^-16, |x|<=65536).

## TODO tej sesji — stan po roboczych atrybutach

- [x] Callback wklejania: blokady, schowek, backup Undo — 46 000 operacji.
- [x] Akcje kopiowania i trwały schowek — 120 800 operacji.
- [x] Połączenie masek obu drużyn z karą — 15 728 640 odczytów
  i 168 960 obliczeń kary.
- [x] Pierwsze dwa robocze pola float (Decisions, Handling)
  — 18 874 368 porównań.
- [ ] Odtworzyć wcześniejsze wyliczenie wspólnego +0x3B i modyfikatora.
- [ ] Odtworzyć pozostałe robocze float i tworzenie kombinacji int16.
- [ ] Potwierdzić edycję w pełnym GUI — odczyt gry ostatnio timeout;
  sam panel CrossOver i Computer Use działają.
- [ ] Przechwycić wejścia, x87 i PRNG podczas rzeczywistego meczu.

Wyniki powyżej mają zero różnic w zapisanych korpusach; nie oznaczają
ukończenia całego odświeżania atrybutów ani walidacji pełnego meczu.

2026-10-15: **Całkowita korekta przed tworzeniem +0x3B przeniesiona**:
0x006EC3F0..0x006EC4CC, port `refresh_adjustment`.
8 388 608 porównań, zero różnic ([raport](experiments/refresh-adjustment-result.json)).
Potwierdzono dzielenie w stronę zera, zawijanie sumy int8 przed clampem
oraz specjalny zakres tylko dla maski równej dokładnie 1.
[Opis i zależności](functions/refresh-inputs.md).
- [x] Odtworzyć całkowitą korektę z pól +0x33/+0x31 i trzech bajtów staff.
- [ ] Odtworzyć dalsze float od 0x006EC4CD i wszystkie zapisy +0x3B.
- [ ] Odtworzyć tworzenie lokalnego modyfikatora +0x14.
Cały wcześniejszy punkt wyliczenia +0x3B i modyfikatora pozostaje otwarty.

2026-10-15: **Kontekstowy float stos+0x1C przeniesiony**:
0x006EC4CD..0x006EC646, port `refresh_context_float`.
221 184 porównań float32, zero różnic dla x87 24/53/64
([raport](experiments/refresh-float-result.json)). Potwierdzono gałęzie
8/10, wybór dzielnika, próg 12/13, skalowanie wyłącznie maski równej 1
oraz pomijanie obliczeń dla zerowego signed bajtu wejściowego.
Szczegóły: [wejścia odświeżania](functions/refresh-inputs.md).
- [x] Odtworzyć kontekstowy float od 0x006EC4CD.
- [ ] Odtworzyć wszystkie zapisy +0x3B od 0x006EC647.
- [ ] Odtworzyć tworzenie lokalnego modyfikatora +0x14.
Wcześniejszy float +0x18 pozostaje wejściem nowego portu;
całe odświeżanie 0x006EC010 nadal nie jest zakończone.

2026-10-15: **Arytmetyka wszystkich zapisów +0x3B przeniesiona
w trzech oddzielnych blokach**: obie inicjalizacje, korekta i końcowe
ograniczenia/przeskalowanie. 22 020 096 porównań int16, zero różnic
przy x87 24/53/64 ([raport](experiments/refresh-common-result.json)).
Zachowano zawijanie słowa, kolejność limitów i oryginalny __ftol.
- [x] Odtworzyć arytmetykę zapisów +0x3B od 0x006EC647.
- [ ] Odtworzyć helper 0x0053CE90 i tworzenie lokalnego modyfikatora
  +0x14 pomiędzy zapisami.
- [ ] Połączyć bloki ze wszystkimi zmianami modyfikatora i porównać
  całą ścieżkę, bez pomijania wywołań pomiędzy blokami.
Zakres i domeny: [wejścia odświeżania](functions/refresh-inputs.md).
Nie jest to jeszcze pełne odświeżanie 0x006EC010 ani ślad meczu.

2026-10-15: **Helper powiązania i pierwsze utworzenie modyfikatora
połączone z inicjalizacją +0x3B**. Oryginalny nieprzerwany przedział
0x006EC647..0x006EC858: 98 304 scenariusze, 294 912 porównań pól,
zero różnic ([raport](experiments/refresh-modifier-result.json)).
Porównano helper, +0x3B i bity float32 dla x87 24/53/64.
- [x] Port bezpośredniego lookupu helpera 0x0053CE90/0x004CF5F0
  oraz fallbacku bez aliasu (club+0x53=NULL).
- [x] Port pierwszego tworzenia lokalnego modyfikatora +0x14
  i porównanie połączonego przedziału z inicjalizacją.
- [ ] Ogólne rozwiązywanie aliasów klubu przez 0x00540A50;
  port lookupu jawnie odrzuca nieznany wynik resolvera.
- [ ] Późniejsze zmiany modyfikatora 0x006EC859..0x006EC9C5.
- [ ] Połączenie pełnej ścieżki ze sprawdzonym finałem +0x3B.
Szczegóły i zakres: [wejścia odświeżania](functions/refresh-inputs.md).

2026-10-15: **Późniejsze zmiany modyfikatora i finał +0x3B połączone**.
Nieprzerwany oryginalny zakres 0x006EC647..0x006ECA83:
1 179 648 scenariuszy, 3 538 944 porównania pól, zero różnic
([raport](experiments/refresh-section-result.json)).
Wykonano rzeczywiste helpery i wszystkie bloki między inicjalizacją
a finałem +0x3B; wcześniejsze floaty i korekta są jawnymi wejściami.
Opis zawijania int16 i nieosiągalnych dodatnich progów residual:
[wejścia odświeżania](functions/refresh-inputs.md).

## Aktualne TODO tej sesji — po zintegrowanym +0x3B

- [x] Callback wklejania, Undo, akcje kopiowania i trwały schowek.
- [x] Połączenie masek obu drużyn i flag slotów z karą pozycyjną.
- [x] Robocze Decisions i Handling w opisanej domenie liczbowej.
- [x] Korekta całkowita i kontekstowy float poprzedzające +0x3B.
- [x] Inicjalizacja, korekta, pierwsze i późniejsze zmiany modyfikatora
  oraz finał +0x3B — jeden nieprzerwany test oryginału.
- [ ] Odtworzyć generator wcześniejszego float stos+0x18
  i połączyć go z już sprawdzonym kontekstowym float stos+0x1C.
- [ ] Odtworzyć ogólne aliasy klubu w 0x00540A50;
  obecny port wymaga znanego wyniku resolvera w fallbacku.
- [ ] Odtworzyć pozostałe robocze atrybuty i tworzenie kombinacji int16.
- [ ] Połączyć i zweryfikować pełne odświeżanie 0x006EC010.
- [ ] Pełne GUI: potwierdzić edycję taktyki — ostatni odczyt gry timeout;
  panel CrossOver i Computer Use działały.
- [ ] Przechwycić wejścia, x87 i kolejność PRNG podczas rzeczywistego meczu.

Wszystkie ukończone punkty mają zero różnic w zapisanych korpusach;
nie jest to deklaracja zgodności całej funkcji ani pełnego meczu.

2026-10-15: na prośbę użytkownika kontynuować kolejne wykonalne punkty
bez ponaglania i przypominać aktualne TODO po każdych trzech zakończonych
etapach. Przy szerokim punkcie rozdzielać rzeczywiste, nazwane zależności;
nie oznaczać całego punktu jako gotowego po częściowej walidacji.

Zakończona seria trzech zależności generatora +0x18:
1. [x] Helper różnicy dat 0x0054CDB0: 3 014 656 porównań, zero różnic.
2. [x] Helper źródłowy 0x006EBD70 z rzeczywistym lookupem i datami:
   86 016 scenariuszy / 172 032 porównania, zero różnic.
3. [x] Numeryczny generator +0x18 (wiek/staż/drużyna) i połączenie
   z kontekstowym +0x1C: 1 376 256 scenariuszy / 6 881 280 porównań,
   zero różnic, również dla znaku zera. Regresja kontekstowego float
   221 184 porównania, zero różnic.
Szczegóły i granice: [generator źródłowy](functions/refresh-source.md).
Licznik do kolejnego przypomnienia TODO: 0 z 3 nowych etapów.

## Aktualne TODO po serii generatora

- [x] Kopiowanie/wklejanie, Undo, schowek i połączenie masek z karą.
- [x] Decisions i Handling oraz ścieżka +0x3B/modyfikatora.
- [x] Daty, helper źródłowy i numeryczne tworzenie +0x18/+0x1C.
- [ ] Wybór zawodnika źródłowego 0x00897590 i pełne połączenie początku
  odświeżania — nadal zależność generatora, nie ukończony cały początek.
- [ ] Właściwe tworzenie lokalnych +0x24/+0x28 i pozostałych roboczych
  atrybutów oraz kombinacji int16.
- [ ] Ogólne aliasy klubu 0x00540A50.
- [ ] Pełna integracja i porównanie 0x006EC010.
- [ ] Walidacja edycji taktyki w GUI (ostatnio timeout gry).
- [ ] Dane meczu, rzeczywisty x87 i kolejność PRNG.

2026-10-15: kolejna seria trzech etapów zakończona:
1. [x] Selekcja źródła 0x00897590 i mapowanie wiersza:
   67 200 scenariuszy / 134 400 porównań, zero różnic.
2. [x] Rzeczywisty wybór osadzonego zawodnika oraz lokale +0x24/+0x28:
   98 304 scenariusze / 491 520 porównań, zero różnic.
3. [x] Cały początek od wejścia 0x006EC010 do 0x006ECA83:
   98 304 scenariusze / 786 432 porównania, zero różnic. Porównano
   selekcję, helper źródłowy, pięć floatów i finał +0x3B; oryginał
   wykonał własny prolog i wszystkie helpery wewnątrz tego zakresu.
Opis, raporty i ograniczenia: [selekcja źródła](functions/source-selection.md).
Pierwszą próbę wrappera z pominiętą inicjalizacją lokalnego pola odrzucono;
końcowy raport pochodzi z wykonania od rzeczywistego wejścia funkcji.
Licznik do kolejnego przypomnienia TODO: 0 z 3 nowych etapów.

## Aktualne TODO po połączeniu początku odświeżania

- [x] Selekcja źródła dla sprawdzonych ścieżek bez rodziców/ogólnych aliasów.
- [x] Początek 0x006EC010..0x006ECA83: generator, lokale i +0x3B.
- [x] Wcześniejsze porty schowka, masek/kary oraz Decisions/Handling.
- [ ] Pozostałe robocze atrybuty i tworzenie kombinacji int16.
- [ ] Ogólne aliasy klubu 0x00540A50 i przechodzenie po rodzicach
  w 0x00600A50, wykraczające poza obsługiwane ścieżki selekcji.
- [ ] Cała funkcja odświeżania 0x006EC010 i pełna integracja z karą.
- [ ] Walidacja GUI edytora — ostatnio timeout gry.
- [ ] Rzeczywisty mecz: wejścia, x87 i kolejność losowań PRNG.

2026-10-15: kolejny etap atrybutów roboczych:
1. [x] Baza +0x7D, 0x006ECA84..0x006ECADC: signed wiek >36,
   modyfikator zapisany w binary64, wynik binary32. 215 040 porównań,
   zero różnic dla x87 24/53/64. Dalsze korekty pola nadal otwarte.
   Szczegóły: [baza +0x7D](functions/working-base.md).
Licznik do kolejnego przypomnienia TODO: 1 z 3 nowych etapów.
Następny zakres: korekty klubu i masek +0x7D od 0x006ECADD.

2026-10-15: zakończono dwa następne etapy serii atrybutów roboczych:
2. [x] Cały helper 0x00544410 z oryginalną konwersją 0x00945640:
   1 376 256 porównań, zero różnic dla x87 24/53/64.
3. [x] Korekty i skala +0x7D, 0x006ECB0C..0x006ECBC9, z rzeczywistym
   helperem i czytnikami masek: 319 488 porównań bitowych, zero różnic.
   Wynik resolvera sterowania klubem jest wejściem; wywołanie resolvera
   w 0x006ECADD..0x006ECB0B i ciągłe połączenie z bazą nadal otwarte.
Szczegóły: [helper i finał +0x7D](functions/working-finish.md).
Próba z przepełnieniem signed i128 podczas kwadratu mantysy 64-bitowej
została odrzucona; oba raporty końcowe wykonano po poprawce ws_square.
Licznik do kolejnego przypomnienia TODO: 0 z 3 nowych etapów.

## Aktualne TODO po serii pola +0x7D

- [x] Selekcja źródła w sprawdzonych ścieżkach i początek do 0x006ECA83.
- [x] Baza +0x7D oraz helper managera i numeryczny finał tego pola.
- [ ] Resolver sterowania klubem przed finałem +0x7D i ciągłe połączenie
  z początkiem funkcji. Następnie pozostałe pola od +0x8D i kombinacje int16.
- [ ] Ogólne aliasy klubu 0x00540A50 i pozostałe ścieżki rodziców 0x00600A50.
- [ ] Cała funkcja odświeżania 0x006EC010 i pełna integracja z karą.
- [ ] Walidacja GUI edytora — ostatnio timeout gry.
- [ ] Rzeczywisty mecz: wejścia, x87 i kolejność PRNG.

2026-10-15: zakończona seria trzech etapów integracji +0x7D:
1. [x] Resolver 0x00600A50(club,0,1,NULL,0), w obsługiwanych ścieżkach
   bez rodziców, z rzeczywistymi stanami sesji: 1184 porównania, zero różnic.
2. [x] Ciągły zakres 0x006ECA84..0x006ECBC9, oryginalny resolver,
   helper managera i maski: 196 608 scenariuszy / 393 216 porównań,
   zero różnic. Porównana także oryginalna lokalna flaga common>150.
3. [x] Cały początek 0x006EC010..0x006ECBC9: 98 304 scenariusze /
   983 040 porównań, zero różnic. Obejmuje selekcję do przemapowanych
   wierszy dla managerów, lokale, common, +0x7D i flagę high.
Szczegóły i ograniczenia: [ciągły początek do +0x7D](functions/refresh-through-7d.md).
Licznik do kolejnego przypomnienia TODO: 0 z 3 nowych etapów.

## Aktualne TODO po pełnym połączeniu +0x7D

- [x] Początek 0x006EC010..0x006ECBC9, w tym +0x7D i resolver w
  obsługiwanych ścieżkach; wcześniejsze schowki, maski i kara bez zmian.
- [ ] Pozostałe atrybuty robocze od +0x8D (następny zakres 0x006ECBCA)
  i późniejsze kombinacje int16.
- [ ] Ogólne aliasy 0x00540A50, przechodzenie po rodzicach i pozostałe
  warianty 0x00600A50. Nie oznaczamy całego resolvera jako gotowego.
- [ ] Cała funkcja odświeżania 0x006EC010 i pełna integracja z karą.
- [ ] Walidacja GUI edytora — ostatnio timeout gry.
- [ ] Rzeczywisty mecz: wejścia, x87 i kolejność losowań PRNG.

2026-10-15: kolejna seria trzech etapów +0x8D:
1. [x] Baza 0x006ECBCA..0x006ECC06: 43 008 porównań bitowych,
   zero różnic dla x87 24/53/64.
2. [x] Pełny skaner taktyki 0x005B8DC0 z getterem i wybór przeciwnej
   drużyny w 0x006D5B20: 5 767 168 porównań, zero różnic.
3. [x] Ciągły początek 0x006EC010..0x006ECCB5, do korekty masek
   i dolnego ograniczenia +0x8D: 98 304 scenariusze / 1 081 344 porównania,
   zero różnic. Nieliniowy krok od 0x006ECCB6 nadal NIE jest portowany.
   20 550 rekordów tego korpusu wymaga dalszego nieliniowego kroku.
Szczegóły: [baza i maski +0x8D](functions/working-8d-masks.md).
Licznik do kolejnego przypomnienia TODO: 0 z 3 nowych etapów.

## Aktualne TODO po bazie i maskach +0x8D

- [x] Początek 0x006EC010..0x006ECCB5 w sprawdzanych domenach.
- [ ] Nieliniowy finał +0x8D od 0x006ECCB6, w tym oryginalny helper
  potęgowania 0x00945FF0 (następny etap); potem pozostałe pola i int16.
- [ ] Ogólne aliasy klubów, rodzice i pozostałe warianty resolvera.
- [ ] Cała funkcja odświeżania i pełna integracja z karą.
- [ ] Walidacja GUI edytora — ostatnio timeout gry.
- [ ] Rzeczywisty mecz: wejścia, x87 i kolejność PRNG.

2026-10-15: przygotowano dodatkową zależność nieliniowego finału +0x8D:
- [x] Referencyjny oracle pełnego oryginału 0x006ECCB6..0x006ECCEF,
  z rzeczywistym helperem potęgowania: 393 216 wykonań. Potwierdzono
  196 608 ścieżek bez zmiany dla high=0 i zachowanie control word.
- Dla 65 536 wejść z high=1 tryb 24-bitowy różni się od 53/64 w 3071
  wynikach float32. W tym korpusie tryby 53 i 64 mają te same wyniki.
- [ ] Port nieliniowego kroku nadal otwarty: FYL2X/F2XM1 i pośrednie
  zaokrąglenia nie zostały zastąpione niezweryfikowanym hostowym pow.
Opis i granice: [oryginalny helper potęgowania](functions/working-8d-power.md).
Licznik do kolejnego przypomnienia TODO: 1 z 3 nowych etapów
(ukończona referencja oryginału, nie ukończony port).

2026-10-15: zamknięto serię nieliniowego finału +0x8D w opisanej domenie:
1. [x] Referencja oryginalnego pow przygotowana wcześniej (393 216 wykonań).
2. [x] Deterministyczny port Q96 z jawnymi zaokrągleniami x87 24/53/64:
   6 475 866 porównań końcowego float32, zero różnic. Bez hostowego log/pow.
   Przybliżenie transcendentalne nie jest dowodem zgodności wewnętrznych
   80-bitowych wyników ani wszystkich wejść/sprzętów.
3. [x] Ciągły 0x006EC010..0x006ECCEF, razem z rzeczywistym CRT pow:
   98 304 scenariusze / 1 081 344 porównania, zero różnic.
   20 550 rekordów korpusu przechodzi przez nieliniowy krok.
Szczegóły i granice: [finał +0x8D](functions/working-8d-power.md).
Licznik do kolejnego przypomnienia TODO: 0 z 3 nowych etapów.

## Aktualne TODO po nieliniowym finale +0x8D

- [x] Ciągły początek 0x006EC010..0x006ECCEF, końcowe +0x7D i +0x8D
  w sprawdzanych domenach, z oryginalnymi helperami w oracle.
- [ ] Przedłużenie ciągłego odświeżania od 0x006ECCF0 przez Decisions
  (+0x91; wcześniejszy samodzielny port istnieje), kolejne pola i int16.
- [ ] Ogólne aliasy klubów, rodzice i pozostałe warianty resolvera.
- [ ] Cała funkcja odświeżania i pełna integracja z karą.
- [ ] Walidacja GUI edytora — ostatnio timeout gry.
- [ ] Rzeczywisty mecz: wejścia, x87 i kolejność PRNG.

2026-10-15: zakończona seria trzech etapów Decisions / +0x95:
1. [x] Rozszerzony kontrakt modyfikatora float32 dla Decisions i Handling,
   bez zmiany starego API 2^-16: 1 769 472 porównania obu oryginalnych
   fragmentów, zero różnic, x87 24/53/64.
2. [x] Całe +0x95 (0x006ECD32..0x006ECDC9), w tym skalowanie modyfikatora
   przez binary64(0.35), maska i dolne ograniczenie: 294 912 porównań,
   zero różnic.
3. [x] Ciągły 0x006EC010..0x006ECDC9: 98 304 scenariusze /
   1 277 952 porównania, zero różnic. Wprowadzona maska 0x8AC uruchamia
   nową korektę w 24 576 przypadkach; porównano wszystkie wcześniejsze pola.
Szczegóły: [Decisions i +0x95](functions/working-decisions-95.md).
Licznik do kolejnego przypomnienia TODO: 0 z 3 nowych etapów.

## Aktualne TODO po Decisions i +0x95

- [x] Ciągły początek do 0x006ECDC9: wcześniejsze generatory, +0x7D,
  +0x8D, Decisions +0x91 i całe +0x95 w sprawdzanych domenach.
- [ ] Pole +0x99 od 0x006ECDCA, ciągła integracja Handling i pozostałe
  pola robocze oraz kombinacje int16.
- [ ] Ogólne aliasy klubów, rodzice i pozostałe warianty resolvera.
- [ ] Cała funkcja odświeżania i pełna integracja z karą.
- [ ] Walidacja GUI edytora — ostatnio timeout gry.
- [ ] Rzeczywisty mecz: wejścia, x87 i kolejność PRNG.

2026-10-15: zamknięto serię trzech etapów +0x99:
1. [x] Baza i uporządkowane maski 0x006ECDCA..0x006ECEA9:
   294 912 porównań, zero różnic (x87 24/53/64).
2. [x] Cały finał +0x99 z rzeczywistą klasyfikacją object+0xF9 i CRT pow:
   2 359 296 porównań, zero różnic. W 129 933 grupach przełączenie
   klasyfikatora pomija rzeczywiście zmieniające wynik potęgowanie.
3. [x] Ciągły 0x006EC010..0x006ECEF6: 98 304 scenariusze /
   1 376 256 porównań, zero różnic; porównano wszystkie 14 wyników.
Szczegóły: [pełne +0x99](functions/working-99.md).
Licznik do kolejnego przypomnienia TODO: 0 z 3 nowych etapów.

## Aktualne TODO po pełnym +0x99

- [x] Ciągły początek do 0x006ECEF6, razem z końcowymi +0x7D/+0x8D,
  Decisions, +0x95 i pełnym +0x99 w sprawdzanych domenach.
- [ ] Ciągła integracja Handling od 0x006ECEF7 (uwaga: nadpisuje dawny
  kontekstowy local+0x1C przez common binary64), potem +0xA9 i dalsze
  pola robocze oraz kombinacje int16.
- [ ] Ogólne aliasy klubów, rodzice i pozostałe warianty resolvera.
- [ ] Cała funkcja odświeżania i pełna integracja z karą.
- [ ] Walidacja GUI edytora — ostatnio timeout gry.
- [ ] Rzeczywisty mecz: wejścia, x87 i kolejność PRNG.

2026-10-15: Handling (+0xA5) połączony z ciągłym 0x006EC010..0x006ECF3E:
98 304 scenariusze / 1 474 560 porównań, zero różnic. Diagnostyczny trampoline
zachowuje dawny kontekst local+0x1C przed jego nadpisaniem; wykonuje następnie
przeniesione oryginalne FSTP/MOV bez zmiany rejestrów, flag ani stosu x87.
Aktualna checklista: 6/34, następne Heading +0xA9.
Licznik do kolejnego przypomnienia TODO: 1 z 3 ukończonych pól.

2026-10-15: Heading (+0xA9) połączony do 0x006ECFAD:
393 216 osobnych porównań finału nieliniowego (próg 18, binary64 1.2)
oraz 98 304 scenariusze / 1 572 864 porównania ciągłego przebiegu,
zero różnic. Model Q96 zachowuje ograniczenia opisane przy +0x8D.
Aktualna checklista: 7/34, następne LongShots +0xB1.
Licznik do kolejnego przypomnienia TODO: 2 z 3 ukończonych pól.

2026-10-15: LongShots (+0xB1) połączony do 0x006ECFE2:
98 304 scenariusze / 1 671 168 porównań, zero różnic. Arytmetyka używa
sprawdzonego working_attribute_float z rzeczywistym wspólnym modyfikatorem.
Aktualna checklista: 8/34, następne +0xB5. Zakończono trzy pola:
Handling +0xA5, Heading +0xA9, LongShots +0xB1.
Licznik do kolejnego przypomnienia TODO: 0 z 3 ukończonych pól.

2026-10-15: +0xB5 połączone do 0x006ED086:
491 520 porównań oryginalnej krzywej oraz 98 304 scenariusze /
1 769 472 porównania ciągłego przebiegu, zero różnic. Zachowano poszerzony
binary32(2.2) = 2.200000047683716, pierwszy wynik binary32 i opcjonalną
potęgę binary64(1.2) ponad progiem 16. Zakres drugiego kroku rozszerzono
w osobnym helperze, bez zmiany wcześniej zweryfikowanego API Heading.
Aktualna checklista: 9/34, następne +0xB9.
Licznik do kolejnego przypomnienia TODO: 1 z 3 ukończonych pól.

2026-10-15: +0xB9 połączone do 0x006ED3E4:
98 304 scenariusze / 1 867 776 porównań, zero różnic. Nowy skaner
0x005B8960 i wybór własnej taktyki: 5 767 168 osobnych porównań, zero różnic.
Korpus poszerzono o maskę 0x898 i przesunięcie zależne od wariantu, by objąć
obie ścieżki player+0x12 oraz wszystkie gałęzie skalowania pozycyjnego.
Odrzucono próbę z błędnym odczytaniem ESP+0x24 przy dwóch wypchniętych
argumentach: rzeczywistym celem zapisu jest local+0x1C. Stary local24
jest tylko zachowywany i dopuszcza małe skończone reszty dla p=64.
Nowa diagnostyka zachowuje wszystkie pięć prefixowych lokalnych wartości
przed Handling; oryginalne FSTP/MOV nadal wykonują się po przechwyceniu.
Aktualna checklista: 10/34, następne +0xBD.
Licznik do kolejnego przypomnienia TODO: 2 z 3 ukończonych pól.

2026-10-15: +0xBD połączone do 0x006ED426: 98 304 scenariusze /
1 966 080 porównań, zero różnic. W oryginale wspólna wartość pozostaje
na stosie x87 do następnego pola; jedynie syntetyczny koniec testu ją usuwa.
Checklista 11/34. Zamknięto trójkę B5, B9, BD; przypomniano TODO.

2026-10-15: +0xC5 połączone do 0x006ED529: 98 304 scenariusze /
2 064 384 porównania, zero różnic. Uwzględniono binary64 1.0125 dla
maski taktyki przeciwnika, klamrowanie rozszerzonego wyniku i próg 18
z wykładnikiem 1.25. Checklista 12/34; licznik przypomnienia 1/3.

2026-10-15: +0xC9 połączone do 0x006ED56B: 98 304 scenariusze /
2 162 688 porównań, zero różnic. Modyfikator *0.5 zapisany jako binary64,
FST binary32 i porównanie zera przed zdjęciem rozszerzonego wyniku x87.
Checklista 13/34; licznik przypomnienia 2/3. Następne +0xCD.

2026-10-15: +0xCD połączone do 0x006ED926: 98 304 scenariusze /
2 260 992 porównania, zero różnic. Uwzględniono zależność od local18 z B9,
reputację, dystans pozycyjny i wpływ menedżera. Oryginalna ścieżka CRT dla
ujemnej podstawy wykonuje się po relokacji danych NaN/status/errno w prywatnym
obrazie testowym; instrukcje obsługi błędu nie są zastąpione atrapą.
Checklista 14/34; zamknięto C5, C9, CD i przypomniano TODO.

2026-10-15: +0xD1, +0xDD, +0xE9 sprawdzone kolejno w ciągłym przebiegu:
- D1: 98 304 scenariusze / 2 359 296 porównań, zero różnic.
- DD: 98 304 scenariusze / 2 457 600 porównań, zero różnic.
- E9: 98 304 scenariusze / 2 555 904 porównania, zero różnic.
Korpus rozszerzono o wieki 37,38,39,40 dla granic mnożników D1.
D1 używa .8 powyżej39 i .9 powyżej37; DD odejmuje zapisany binary64
modyfikator*.67; E9 zużywa wspólne ze stosu x87 bez odejmowania modyfikatora.
Granica 0x006EDA07, checklista 17/34, następne F1 od 0x006EDA08.
Zamknięto trójkę D1, DD, E9; licznik przypomnienia 0/3.
Szczegóły i ograniczenia: [B9–E9](functions/refresh-b9-through-e9.md).

2026-10-15: +0xF1 połączone do 0x006EDB27: 98 304 scenariusze /
2 654 208 porównań bez różnic. Korpus obejmuje ability79/80/124/125.
Gałąź skill43>10 i ability>=125 zachowuje local28 z D1; własna taktyka
mnoży rozszerzony wynik bez pośredniego FST. Próg17, wykładnik binary64(1.2).
Checklista18/34; licznik przypomnienia1/3.

2026-10-15: +0x71 połączone do 0x006EDBD0: 98 304 scenariusze /
2 752 512 porównań bez różnic. Uwzględniono tryby meczu0/1/8/32,
sumę player44+player3D zawijaną do i8, ograniczenia player1B,
stałą binary64(2/3), poszerzone binary32(.2), próg12 i potęgę1.25.
Checklista19/34; licznik przypomnienia2/3; następne79.

2026-10-15: +0x79, +0x75, +0x81, +0x85, +0x89, +0x9D i +0xA1
kolejno zweryfikowane w ciągłym przebiegu: po 98 304 scenariusze, odpowiednio
2 850 816 / 2 949 120 / 3 047 424 / 3 145 728 / 3 244 032 /
3 342 336 / 3 440 640 porównań, wszystkie bez różnic.
79 stosuje mnożnik wieku przed *.5 bez pośredniego FST; 75 nie dodaje .2.
81/85/89 dodają poszerzone binary32(.2). 9D zachowuje pierwotną precyzję
mnożenia wieku i odejmuje modifier*binary32(.1); A1 używa stałej
binary64 o bitach3FE2492492492492. Checklist26/34, następneAD.
Przypomnienia TODO wykonane przy20/34 i23/34, przy26/34 zamknięto89/9D/A1.

2026-10-15: +0xAD i +0xC1 sprawdzone: po98 304 scenariusze,
3 538 944 i3 637 248 porównań, zero różnic. AD używa oryginalnej
stałej binary32 bits3D088889; C1 zachowuje porządek signed porównań
sumy i8 oraz oryginalne granice zapisów/potęgowania. Checklista28/34.
Szczegóły dalszego odcinka: [F1–F5](functions/refresh-f1-through-f5.md).

2026-10-15: +0xD9 i +0xD5 sprawdzone w ciągłym przebiegu:
po98 304 scenariusze, 3 735 552 i3 833 856 porównań bez różnic.
D9 korzysta z tego samego player3D co suma dla71/C1; D5 sprawdza
rzeczywistą tożsamość wskaźników rozgrywek i kategorie4/5/8/9/12/-1.
Checklista30/34, następneE1; trójkaAD/C1/D9 zamknięta i przypomniano TODO.
Kompilację przyspieszono po rozpoznaniu rekurencyjnej analizy wyrównania
zagnieżdżonych wyników: nowe wewnętrzne snapshoty odF1 mają struct #packed.
Nie są strukturami pamięci gry ani zewnętrznym ABI. Wszystkie dotknięte
porównania odF1 doD5 ponowiono, zero różnic i aktualne odciski źródeł.

2026-10-15: E1/E5/ED sprawdzone: po98 304 scenariusze,
3 932 160 / 4 030 464 / 4 128 768 porównań bez różnic.
E1 iED konwertują signed bajty bez dodatkowych mnożników; E5 zachowuje
osobne limity trybów1/8/32, w tym wyjątek20->19 dla trybu1.
Checklista33/34, następneF5. Zamknięto trójkęD5/E1/E5 i przypomniano TODO.

2026-10-15: F5 sprawdzone do0x006EE238: 98 304 scenariusze /
5 308 416 porównań, zero różnic; powtórzono po finalnym ograniczeniu
zakresu local24. Obejmuje wszystkie34 tworzone pola oraz ponowne porównanie
11 wartości po dwóch blokach wspólnych korekt. Korpus F5 dodaje wszystkie
granice wieku i parzyste/nieparzyste sumy i8. Liczniki gałęzi i odciski
źródeł są wrefresh-through-f5-result.json. F5 jest bezwarunkowo tworzone
dopiero przy006EE231; wcześniejszy warunkowy zapis006EE071 zostaje nadpisany.
API skończone wyklucza staff5B=-20/-21 (mianownik0) oraz niezerowy
abs(local24)<2^-64. Nie oznacza to gotowej funkcji ani walidacji meczu.
**Checklista tworzenia pól zamknięta:34/34.** Następny etap:
0x006EE239..0x006EECA9, następnie63 int16, aliasy i pełna integracja/GUI/mecz.

2026-10-15: trzy kolejne bloki korekt do0x006EE45A sprawdzone:
589 824 scenariusze /23 003 136 porównań fragmentu, zero różnic;
86 016 rzeczywistych losowań i28 896 zawinięć PRNG, zgodny wynik ipełny stan.
Ciągły przebieg od0x006EC010:98 304 scenariusze /9 142 272 porównania,
zero różnic. Obejmuje unsigned database0A>8, signed staff5B<15,
wyjście staffID>=limit, flagę40000 iwarunkowe bounded(50), signed progi
link44=-25/-75, other44=15, staff5B=10, other0B=3750 oraz club80+250.
Zamknięto trzy punkty; przypomniano TODO. Następny zakres:006EE45B..006EECA9.

2026-10-15: kolejne trzy bloki masek17/2088/38DA00 sprawdzone do006EE502:
4 423 680 porównań oryginalnego fragmentu, zero różnic; wszystkie32 pojedyncze
bity, osiem kombinacji, wszystkie256 wartości signed staff5B, progi4250/4251.
Ciągły przebieg:98 304 scenariusze /9 240 576 porównań bez różnic, razem
z wcześniejszymi wartościami i stanem PRNG. Zapis snapshotu przed flagami
zachowuje oryginalny TEST oraz równoważne kierunki JZ/fallthrough.
Zamknięto drugą trójkę i przypomniano TODO. Osiem bloków korekt jest gotowych;
34/34 tworzone pola pozostają sprawdzone. Następny zakres:006EE503..006EECA9.
Nowe API korekt ogranicza wartości do zera lub2^-120<=abs(value)<=2^120,
aby zachować zapas do przepełnienia i nie przeładowywać subnormalnych wyników.
Oba wcześniejsze raporty tej serii ponowiono po finalizacji tego kontraktu.

2026-10-15: trzy następne punkty zakończone do0x006EE744.
Osobno dwie korekty trait:393 216 scenariuszy /16 515 072 porównania,
zero różnic;290 112 losowań,4 800 ścieżek bez losowania,48 192 przypadki
dwóch losowań i71 328 zawinięć. Zachowano kolejność20000->40 oraz
różne granice20/25, signed progi4/5,5/6,9/10 i5250/5251.
Ciągły przebieg:98 304 scenariusze /13 467 648 porównań bez różnic.
Obejmuje21 840 nowych losowań,7 200 przypadków dwóch nowych pobrań,
5 520 sekwencji50+20+25,5 400 zawinięć po wcześniejszym punkcie oraz
24 576 rzeczywistych wyjść record40=0. Bajty1/128/255 kontynuują.
Odrzucono wcześniejszą próbę fixture z record40 zmienionym bez aktualizacji
home alternate/row:różnica PC24 profile2 pattern1 raw1 w pierwszym local.
record40 wpływa również na006EC06D/006EC108; po powiązaniu wyboru źródła
oba odczyty oryginalnego selektora oraz cały dalszy ciąg są zgodne.
Snapshot przed trait zachowuje poprzednie wartości i PRNG, wykonuje oryginalne
MOV-y oraz zapisuje high przed możliwym wcześniejszym wyjściem.
Zaktualizowano raporty z odciskami źródeł; przypomniano TODO po trzech punktach.
Następny zakres:006EE745..006EECA9. Tworzenie34/34 pozostaje sprawdzone.

## Relacje — funkcje porównujące wskaźniki

Zamknięto osobną bramkę czterech funkcji `0x00547D60`, `0x00547D30`,
`0x00547810`, `0x00547840`. Port zachowuje tożsamość wskaźnika i warunki null.
Walidacja: 98 304 konfiguracje, 393 216 porównań, zero różnic.
Dwa różne obiekty z identycznym ID pozostają różne; wszystkie 4096 masek
trafień w 12 miejscach, duplikaty, puste miejsca i puste argumenty są sprawdzone.
Szczegóły: [funkcje relacji](functions/refresh-relation-helpers.md).

Granica ciągłego przebiegu pozostaje `0x006EE744`; implementacja korekt
od `0x006EE745` jest następnym krokiem. Licznik przypomnienia TODO: 1 z 3.

## Relacje — cztery bloki korekt i integracja

Zamknięto dwie kolejne bramki: izolowany port czterech bloków klub/menedżer
oraz ich połączenie z pełnym dotychczasowym odświeżaniem.
Izolowany test: 98 304 przypadki / 3 342 336 porównań / zero różnic.
Ciągły przebieg: 98 304 przypadki / 16 809 984 porównania / zero różnic.
Granica przesunięta do `0x006EEA75`; 15 bloków korekt/warunków sprawdzonych.
Przypomniano aktualne TODO po trzech bramkach razem z funkcjami pomocniczymi.
Licznik do następnego przypomnienia: 0 z 3.
Szczegóły: [korekty relacji](functions/refresh-relation-corrections.md).

## Koniec funkcji odświeżania floatów — trzy kolejne bramki

1. Relacja z wybranym zawodnikiem: ciągły test do `006EEBD9`,
   98 304 przypadki / 20 250 624 porównania / zero różnic. Wybrany slot
   porównany z wartością AL z oryginalnego wywołania selektora.
2. Izolowane końcowe korekty `+E1`: 221 184 przypadki /
   7 520 256 porównań / zero różnic, osobne punkty końcowe obu gałęzi.
3. Pełny przebieg do oryginalnego RET `006EECA9`: 98 304 przypadki /
   23 986 176 porównań / zero różnic. Porównane wszystkie wcześniejsze
   punkty, 34 końcowe floaty, PRNG oraz faktyczny zapamiętany link i jego
   trzy signed int32. Żadnego zastępowania końcowego epilogu.

Aktualny TODO: wejścia 63 int16; aliasy/rodzice i warianty resolvera;
pełne połączenie z karą pozycyjną; GUI edytora; rzeczywiste wejścia, x87 i PRNG.
Przypomniano TODO po trzech bramkach. Licznik następnego przypomnienia: 0 z 3.
Szczegóły i ograniczenia: [pełne odświeżanie](functions/refresh-complete.md).

## Pierwsze sześć wejść int16 — trzy bramki

1. `006EECBE..006EECE9`: bajt pomocniczy BL; wszystkie 256 signed wejść
   przy x87 PC24/53/64, 768 porównań bez różnic.
2. `006EF840..006EFA24`: tworzenie `+11A,+11C,+11E,+120,+122,+124`;
   98 304 przypadki / 589 824 porównania / zero różnic.
3. Połączenie pełnego odświeżania floatów, bajtu pomocniczego, sześciu wejść
   oraz pierwszych sześciu wpisów oryginalnego dispatchera:
   98 304 przypadki / 25 362 432 porównania / zero różnic.
   Kara jest jawnie wstrzyknięta po tworzeniu wejść. Nie domyka to
   pominiętej części kary ani pomocniczych bajtów wywołującej funkcji.

Tworzenie wejść int16: 6/63 gotowe,57 pozostało. Następny fragment006EFA25.
Aktualne TODO przypomniano po trzech bramkach; licznik przypomnienia0 z3.
Pozostają także aliasy/rodzice, pełne połączenie z wyliczeniem kary,
GUI edytora oraz rzeczywiste wejścia/x87/PRNG meczu.

## Kolejne trzy grupy wejść int16 — stan18/63

Sprawdzono grupy zapisywane do:

1. `+18C,+190,+18E` (`006EFA25..006EFACE`).
2. `+126,+128,+12A` (`006EFACF..006EFB28`).
3. `+12C,+196,+12E,+130,+132,+134` (`006EFB29..006EFC1B`).

Izolowany test trzech kolejnych punktów końcowych:294912 przypadków,
2064384 porównania, zero różnic, PC24/53/64.
Połączenie z pełnym odświeżaniem floatów, pierwszymi sześcioma wejściami
oraz oryginalnym dispatcherem:98304 przypadki,27721728 porównań,zero różnic.
Dispatcher wykonuje63 wpisy, ale dowód tworzenia wejść obejmuje tylko18;
pozostałe45 wartości fixture nie są traktowane jako odtworzony kod gry.
Kara pozostaje jawnym wejściem, wstrzykniętym po tworzeniu wejść.

TODO:45 wejść int16 (następny kod006EFC1C), aliasy/rodzice klubów,
pełne wyliczenie kary i integracja,GUI edytora,rzeczywiste wejścia/x87/PRNG.
Przypomniano TODO po trzech grupach. Licznik przypomnienia:0 z3.
Szczegóły: [kolejne wejścia int16](functions/derived-input-opening.md).

## Domknięcie wszystkich63 wejść int16

Trzy kolejne grupy oryginału:

1. `006EFC1C..006EFEC7`: osiem wejść, stan26/63.
2. `006EFEC8..006F01F0`: siedemnaście wejść, stan43/63.
3. `006F01F1..006F0425`: dwadzieścia wejść, stan63/63.

Test izolowany trzech punktów końcowych:294912 wykonań,7667712 porównań,
zero różnic. Nowa kompozycja `refresh_to_derived_all` wykonuje także pełny
builder wszystkich63 wejść i dispatcher wszystkich63 wyników.
Test integracyjny:98304 przypadki,40108032 porównania,zero różnic,
PC24/53/64. Wszystkie wcześniejsze punkty i PRNG nadal sprawdzane.
Kara jawna; pominięte obliczenia kary, bajtów pomocniczych i006F44A0
nadal wymagają połączenia. Nie jest to jeszcze cała funkcja callera/mecz.

TODO przypomniano po trzech grupach: aliasy/rodzice i resolver;
pełna kara oraz pominięte etapy callera;GUI edytora;realne wejścia/x87/PRNG.
Licznik do następnego przypomnienia0 z3.
Szczegóły: [komplet wejść int16](functions/derived-inputs-complete.md).

## Resolvery klubów — trzy zamknięte bramki

1. `00540A50`:82 uporządkowane pary runtime ID, obie strony, warunki kraju
   i+244, zmiana parametru direction oraz czyszczenie+244 przy błędnym celu.
   39840 przypadków /159360 porównań /zero różnic.
2. `005409B0/0053B3D0`: signed próg afiliacji i indeks rodzica z rekordu
   kraju, trzy rozmiary bazy i trzy liczby klubów dodatkowych.
   4608 przypadków /9216 porównań /zero różnic.
3. `00600A50` z dziedziczonym kontekstem staff, bramkami sesji i przejściem
   do rodzica; połączone `008982B0/00897590`: wiersz i slot źródłowy.
   49152 przypadki /147456 porównań /zero różnic. Dwa poziomy rodziców,
   różne obiekty staff o tym samym ID i signed/progowe flagi sesji.

Razem316032 porównania bez różnic. Te testy nie zastępują wcześniejszego
pełnego korpusu float/int16: nowe API grafu i aliasów wymagają jeszcze
połączenia z lookupem rekordów i pełnym callerem. Oryginalne ścieżki
błędów/logowania oraz cykle nie są wykonywane; model odrzuca błędne migawki.
Dokumentacja: [resolvery klubów](functions/club-resolvers.md).
TODO przypomniano po trzech bramkach; licznik0 z3.

## Integracja resolverów — kolejne trzy bramki

1. Lookup `004CF5F0` i korekta `0053CE90`: pierwszy/drugi rekord,
   priorytet trafień bezpośrednich nad aliasem, alias odwrotny, braki i mutacje flag.
   65536 przypadków /262144 porównania /zero różnic.
2. Pełne odświeżanie oraz63 wejścia i63 wyjścia dispatchera z aliasami
   i różnymi rekordami pierwszym/drugim:98304 przypadki /40108032 porównania,
   zero różnic, PC24/53/64.
3. Ten sam przebieg z grafem rodziców, klubem3/95, dziedziczoną kontrolą
   staff i obiema stronami meczu:98304 przypadki /40108032 porównania,
   zero różnic. Klub95 pozostawia zapamiętany link pusty, przez co oryginał
   pomija zależne korekty i losowania; ten wariant także porównano.

Regresja bazowego pełnego przebiegu:40108032 porównania, zero różnic.
Graf integracyjny obejmuje jedno przejście do rodzica; dwa przejścia pokrywa
osobny test resolvera. Kara pozostaje jawnym wejściem. Nie jest to test meczu.
Raporty: [lookup](experiments/club-link-result.json),
[aliasy](experiments/refresh-with-aliases-result.json),
[graf](experiments/refresh-with-club-graph-result.json).

Aktualne TODO po trzech bramkach:
- [ ] Wyliczenie kary i pominięte etapy `006EECEA..006EF83F`.
- [ ] Integracja późniejszego `006F44A0`.
- [ ] GUI edytora.
- [ ] Rzeczywiste wejścia meczu, x87 i kolejność PRNG.

Licznik przypomnienia TODO:0 z3.

## Cały caller — trzy kolejne bramki

1. Obliczana kara `006EECBE..006EF5D7`, licznik drużyny i dispatcher63 pól:
   98304 przypadki /40206336 porównań /zero różnic.
   Skalowanie korzysta z odświeżonego `+ED`, także0 i wartości ujemnych.
2. Dziesięć bajtów `+10E..+117`, kod `006EF5D8..006EF83F`:
   98304 przypadki /41189376 porównań /zero różnic.
3. `006F44A0..006F45F1`,14 losowań i10 bajtów `+104..+10D`:
   98304 przypadki /45219840 porównań /zero różnic.
   Porównano każdą granicę, wynik i końcowy stan PRNG;274174 wywołania
   z ujemną granicą,936 z zerową,64824 przypadki zawinięcia tabeli.

Cały caller `006EECB0..006F05C7` wykonuje oryginalną karę, pomocnicze
bajty i końcowy helper. Nie wstrzykuje już gotowej kary ani nie pomija helpera.
Dotyczy syntetycznych migawek i PC24/53/64, nearest-even, CRT mode0.
Kontrola zgodności starego API:18874368 przypadków,zero różnic.

Aktualne TODO po trzech bramkach:
- [ ] Walidacja GUI edytora i widocznych etykiet stanów.
- [ ] Rzeczywiste migawki wejść meczu i ich połączenie z portem.
- [ ] Przechwycenie rzeczywistego x87 i śladu kolejności PRNG podczas meczu.

Licznik przypomnienia TODO:0 z3.
Szczegóły: [cały caller](functions/refresh-caller.md).

## Przygotowanie odczytu rzeczywistego kontekstu meczu

Bramki GUI i rzeczywistego meczu nadal otwarte. Aktualna próba probe:
`cm-analysis` zawiera0 procesów `cm0102.exe`. W bieżącej turze brak narzędzi
Komputer; użytkownik potwierdził możliwość ponownego dołączenia pluginu.
Nie uruchamiano gry i nie odświeżano starego raportu startowego.
[Stan gotowości](experiments/runtime-readiness-result.json).

Dodano `tools/runtime_probe/capture_match.py` i `match_snapshot.c`:
wykrywanie kontekstu po czterech wskaźnikach taktyki i samoodwołaniach
pierwszych zawodników obu stron; odczyt50389 bajtów, w tym40 obiektów
zawodników i tablic taktyki. Skan ograniczony do256MiB, odrzucane są
niepełne odczyty, niejednoznaczność i przekroczenie budżetu.

Test narzędzia:15 kontroli. Osobny proces odczytał kontrolowany obiekt
procesu testowego; zapis porównano bajt po bajcie. Sprawdzono także
odrzucanie uszkodzonych wskaźników/stron/slotów i limitu skanowania.
[Test kolektora](experiments/match-capture-self-test.json).
To przygotowanie do migawki meczu; zewnętrzne rekordy staff/player/club
nie są jeszcze zbierane, a odczyty nie są atomowe.

TODO bez zmian:GUI edytora; rzeczywiste wejścia meczu; x87 i ślad PRNG.
Nie zaliczono kolejnej bramki meczu na podstawie testu kolektora.

## Ponowny start i weryfikacja kolektora na działającym procesie

Uruchomiono istniejącą kopię `build/runtime-game/cm0102.exe` w `cm-analysis`,
`-windowed -seed12345 -nonetwork`. Moduł i CWD potwierdzają izolację.
Odczyt4 wątków:każdy x87 `0x027F`, PRNG stabilny między dwoma odczytami.
To obserwacja po starcie; GUI ani mecz nie zostały potwierdzone.

Próba kolektora ujawniła równoważne mapowanie modułu przez dysk `Y:`.
Poprawiono walidację: rozwiązuje mapowania `dosdevices` i porównuje lokalną
ścieżkę EXE, nadal wymagając właściwego CWD. Test8 przypadków:poprawne
aliasy Z/z/Y akceptowane, obcy katalog/dysk, UNC i ścieżka względna odrzucane.
Regresja kolektora:15 kontroli zgodnych, w tym zapis z procesu testowego.

Skan działającej gry:24150072 bajty,0 błędów odczytu,bez przekroczenia
limitu,0 kandydatów kontekstu meczu. Nie zapisano migawki meczu.
[Wynik skanu](experiments/match-scan-result.json).
Narzędzia Komputer nadal nie są udostępnione tej turze. Gra pozostaje
uruchomiona; potrzebny dostęp do GUI, aby przejść dalej.
TODO GUI/rzeczywiste wejścia/x87 i ślad PRNG nadal otwarte.

## GUI dostępne alternatywną drogą — 2026-10-16

Brak pluginu Komputer nie blokuje już odczytu: `CGWindowList` wskazuje okno
CM, a `screencapture -l` zapisuje wyłącznie jego obraz. WinAPI potwierdza
PID/uchwyt/tytuł, ustawia fokus i wysyła rzeczywiste wejście myszy/klawiatury.
Samo `PostMessage` nie zmieniało ekranu; `SendInput` działa. Obraz GDI
BitBlt/WM_PRINTCLIENT był niedostępny, dlatego dowód obrazu pochodzi z macOS.

Utworzono neutralnego menedżera `test manager`, objęto Arsenal i zakończono
konfigurację. Ekran News potwierdza powołanie i datę14 lipca2001.
Pełne teksty przetrwały wpisywanie znak po znaku — wcześniejsza blokada
formularza menedżera jest rozwiązana.

GUI edytora:
- [x] Overview,With Ball iWithout Ball: wybór zakładki i różna geometria.
- [x] Przesunięcie lewego FC w Without Ball: punkt zmienia położenie,
  a nazwa taktyki otrzymuje gwiazdkę.
- [x] Undo przywraca widoczne położenie i usuwa gwiazdkę.
- [ ] Copy/Paste i cofnięcie — skopiowano komórkę Without Ball,
  wysłano przełączenie With Ball i otwarcie Edit; wynik wklejenia jeszcze
  niezweryfikowany. W tym miejscu przerwano na prośbę o commit/push.
- [ ] Reflect i cofnięcie oraz blokada edycji punktu w Overview.

[Raport i hashe lokalnych zrzutów](experiments/tactic-gui-result.json).
To obserwacje wizualne, bez nowej migawki bajtów UI; mapowanie stanów0/1
nadal pochodzi z wcześniejszej analizy instrukcji i testów callbacków.
Aktualne TODO: dokończyć powyższe GUI, rzeczywista migawka i integracja
wejść meczu, przechwycenie x87 i kolejności PRNG podczas meczu.

## Dokończenie trzech przypadków GUI — 2026-10-16

1. Copy komórki Without Ball → Paste With Ball: widoczna geometria odpowiada
   źródłu i pojawia się gwiazdka. Undo odtwarza With Ball i usuwa gwiazdkę.
2. Reflect: po asymetrycznej edycji źródła lewa komórka odbija punkt do prawej.
   Undo odtwarza geometrię celu oraz wybór komórki źródłowej; wcześniejsza
   edycja źródła pozostaje, zgodnie z jednopoziomowym cofnięciem.
3. Overview: kontrolowany drag nie zmienia widocznego punktu. Copy/Copy All/
   Paste/Reflect są niedostępne mimo niepustego schowka.

Komórkę piłki wybiera prawy przycisk myszy. Po testach Cancel i potwierdzenie
odrzuciły wszystkie testowe zmiany. Dowód jest wizualny; brak nowego odczytu
bajtów UI i pełnej równości binarnej. Copy All ma wcześniejszy oracle,
nie zaliczono go jako nowego testu GUI. [Raport](experiments/tactic-gui-result.json).

Commit8483311 wypchnięto na origin/main. Powyższe dopisano już po nim.
TODO przypomniano po trzech przypadkach:
- [ ] Rzeczywista migawka meczu i połączenie wejść z portem.
- [ ] Rzeczywiste x87 i ślad kolejności PRNG podczas meczu.
Licznik przypomnienia:0 z3. Najbliższy sparing:Arsenal–Waterford Utd,
23 lipca2001 (wyjazd). Rozpoczęto Continue Game z14 lipca;
widoczny etap przeliczania Inter-Toto Cup. To nie jest jeszcze mecz Arsenalu.

## Pierwszy rzeczywisty zrzut meczu — 2026-10-16

Wybrano jedenastkę Arsenalu i zatwierdzono wejście do sparingu. Ekran gry
pokazuje Waterford Utd–Arsenal, 23 lipca 2001, minutę 0, wynik 0:0,
przycisk Kick Off Match. Gra pozostaje przed pierwszym gwizdkiem.

Kolektor znalazł dokładnie jeden kontekst, odczytał 115466424 bajty bez
błędów i przekroczenia limitu. Zapisano 50389 bajtów pod adresem 0x94ea190;
dwa kolejne odczyty były identyczne. Audit potwierdził cztery wskaźniki taktyki,
31 obsadzonych rekordów, po 11 unikalnych pozycji startowych każdej strony,
9 pustych miejsc rezerwowych Arsenalu i skończone wartości 34 floatów
każdego obsadzonego rekordu. Zapisano także 63 wartości int16 na rekord.
To kontrola struktury i wyjść, nie porównanie z ponownie obliczonym API.

Próbki x87 przed i po odczycie: 0x027F. Nie ustalają precyzji wewnątrz
callera i nie stanowią śladu PRNG. Pełny replay wymaga rekordów zewnętrznych.
[Dowód GUI](experiments/live-match-gui-result.json),
[zrzut](experiments/live-match-capture-result.json),
[audit](experiments/live-match-audit-result.json). Binarny zrzut i obraz
są lokalne w ignorowanym build/. Następny punkt: kolekcja rekordów zewnętrznych.

## Podstawowe rekordy zewnętrzne — 2026-10-16

Odczytano31 rekordów staff po110 bajtów i31 player po70 bajtów,
rekord spotkania przez+41 oraz oba kluby przez+244:65 rekordów,6808 bajtów.
Każdy rekord odczytano dwukrotnie, a całość ponownie po przejściu wskaźników;
wszystkie wyniki zgodne. Wszystkie40 obiektów inline nadal są identyczne
z wcześniejszym prefiksem. Ekran gry nadal pokazuje Kick Off,0:0,23 lipca.

Nowy kolektor nie modyfikuje pamięci procesu. Kontrolowany test4096 bajtów
przeszedł, niepoprawny adres odrzucono; osiem błędnych planów/procesów
odrzucono bez wyniku. Kompilacja-Wall-Wextra-Werror bez ostrzeżeń.
[Raport rzeczywisty](experiments/live-match-records-result.json),
[test kolektora](experiments/record-collector-self-test.json).
Dane surowe pozostają lokalnie w build/live-match-records.json.

Nie jest to jeszcze pełny replay API:pozostają relacje,menedżerowie,
tablice sesji i strumień PRNG. Zakończono drugi podpunkt od ostatniego
przypomnienia TODO; licznik2/3.

## Relacje i selektor na rzeczywistym meczu — 2026-10-16

Dalsza kolekcja:59 rekordów,2119 bajtów. Obejmuje12 rekordów relacji,
menedżera Arsenalu, stan właściwej sesji, progi baz oraz zwykłe/alternatywne
wiersze obu drużyn i używane identyfikatory staff. Waterford ma pustego
menedżera w tym zrzucie. Poprzednie65 rekordów i40 obiektów inline oraz
wskaźnik meczu i liderzy pozostały identyczne. Wszystkie nowe rekordy
odczytano ponownie po przejściu zależności; zero różnic. Test offline
potwierdza dokładną trasę odczytu i odrzuca6 mutacji wejść.

Wykryto istotną granicę:staff_limit15879 nie określa rozmiaru tablicy.
Wiersz Waterford zawiera wygenerowane rekordy do indeksu15902; odczytane
ID potwierdzają ich istnienie. Kolektor używa niezależnego limitu fizycznych
indeksów oraz kontroli odczytu. Nie zmieniono logiki portu.

Po trzecim zakończonym punkcie przypomniano TODO. Następnie zakończono
pierwszy replay rzeczywistych wejść:oryginalny selektor i Odin zgadzają się
w4 przypadkach /8 porównaniach. Waterford row3751 slot2 w obu wariantach;
Arsenal row517 slot7 albo alternatywny pusty row4279 i fallback slot0.
To wykonanie oryginału w prywatnym PE, bez ingerencji w działającą grę.
Nie jest pełnym replayem odświeżania ani śladem rzeczywistych wywołań.

[Zależności](experiments/live-match-session-result.json),
[test kolektora](experiments/session-collector-checks.json),
[replay selektora](experiments/live-source-selector-result.json).
Pozostają linki i wiersze bazy oraz dopięcie pełnego API; następnie
x87 wewnątrz odświeżania i kolejność PRNG. Licznik po przypomnieniu:1/3.

## Linki i helper źródłowy na rzeczywistych wejściach — 2026-10-16

Kolekcja rozszerzona o196 rekordów /2596 bajtów:12 wierszy bazy po79 bajtów,
12 linków po80 bajtów,82 pary runtime ID aliasów,trzy ID krajów aliasów,
korzenie tablic i bieżącą surową datę.19 zawodników ma ID>=staff_limit
i pomija lookup;pozostałych12 ma bezpośredni link do klubu. Nie trzeba
było odczytywać klubów docelowych aliasów. Każdy nowy odczyt i cała
kolekcja powtórzone; wcześniejsze dane zewnętrzne,sesja i40 obiektów
inline nadal identyczne. To sekwencyjny odczyt,nie atomowa migawka.

Offline:test dokładnego przejścia,odrzucenie2 zbyt dużych indeksów oraz
braku pierwszego linku z pominięciem drugiego. Replay:31 zawodników razy
trzy precyzje PC24/53/64 =93 przypadki,279 porównań,zero różnic.
Oryginalne004CF5F0,0053CE90 i006EBD70 wykonują lookup,korektę i helper
źródłowy wraz z datami w prywatnym PE;wyniki zgodne z Odin. Wskaźniki
i indeksy linków przeniesiono do lokalnych buforów,bez zmiany rekordów.
Ścieżka aliasu odrzucana w tym korpusie;inicjalizacja CRT dat pominięta
zweryfikowaną flagą. Nie jest to jeszcze pełne odświeżanie.

[Zebrane dane](experiments/live-match-links-result.json),
[test kolektora](experiments/link-collector-checks.json),
[replay](experiments/live-refresh-source-result.json).
Po kolejnych trzech punktach przypomniano całe TODO;licznik0/3.
Dalej:pozostałe rekordy kontekstu i adapter pełnego API,pełny replay,
potem x87 wewnątrz odświeżania i kolejność wywołań PRNG.

## Kontekst i podłączenie pełnego API — 2026-10-16

Pobrano122 rekordy /204391 bajtów:rekord rozgrywek,powiązane kluby,kraje
zawodników,specjalne ID,CRT mode oraz stan i całą tablicę PRNG. Rekord
rozgrywek ma ID72 i kategorię1;specjalny globalny ID wynosi31. Tablica
51000 elementów ma oczekiwany hash EXE. Stan obserwowany:CRT1763917602,
index16899,bias26915. Jest stabilny przed/po odczycie. Cały wcześniejszy
prefiks50389 bajtów i wszystkie rekordy pozostały identyczne;nowe rekordy
odczytano ponownie. Offline:6 uszkodzonych stanów/tabel odrzuconych.
To nie jest atomowa migawka ani stan przechwycony na wejściu odświeżania.

Adapter tworzy jawne wartości API dla22 zawodników boiskowych,zachowując
tożsamości wskaźników dla relacji. Nie obejmuje grafu afiliacji ani pełnego
callera dla rezerwowych bez prawidłowego slotu flag. Źródła adaptera
sprawdzono przeciw93 wcześniej wykonanym wynikom oryginalnego helpera.
Pełne refresh_caller wykonało132 niezależne przebiegi:22 zawodników,
PC24/53/64 i oba warianty update_state. Bez odrzuceń;powtórny przebieg
z identycznymi wejściami dał identyczny plik wyników. Zapisano bity34 floatów,
63 wejścia/wyjścia int16,karę/licznik,bajty pomocnicze/losowane i stan PRNG.

To sprawdzenie adaptera i wykonania API,nie dowód zgodności pełnych wyników
z oryginalnym callerem. Każde wywołanie resetuje wejścia i PRNG do tej samej
obserwacji przed Kick Off;precyzja/update to warianty testu,nie zmierzone
argumenty oryginalnych wywołań.

[Kontekst](experiments/live-match-context-result.json),
[test kolektora](experiments/context-collector-checks.json),
[wejścia](experiments/live-refresh-input-result.json),
[wykonanie API](experiments/live-refresh-api-result.json).
Następne:oryginalny pełny caller na tych samych wejściach i porównanie,
a następnie x87 i kolejność PRNG w działającym meczu. Licznik TODO:2/3.

## Pełny caller na zapisanym meczu — 2026-10-16

Zakończono porównanie oryginału z Odin:22 zawodników boiskowych,
PC24/53/64 i update=false/true:132 przypadki /28116 porównań /0 różnic.
Obejmuje34 float32 bitowo,63 wejścia i63 wyjścia int16,karę/licznik,
10 bajtów pomocniczych,10 wynikowych,14 granic i14 wyników losowań
oraz końcowy CRT/index/bias. Oryginał i Odin dają powtarzalny wynik;
kontrolowana zmiana pojedynczego bitu jest wykrywana.

Harness odtwarza zapisane dynamiczne adresy w osobnym procesie,bez dostępu
do uruchomionej gry. Nie nadpisuje istniejących obszarów:kolizja alokacji
przerywa replay. Sprawdza zgodność nakładających się zapisanych bajtów.
Globale/table kopiowane są do prywatnego PE;wskaźniki PRNG relokowane.
Każdy przypadek przywraca wszystkie dane wejściowe;hooki diagnostyczne
wykorzystują dopełnioną kopię bieżącego zawodnika. Kod arytmetyczny
oryginału i wcześniejsze helpery wykonują się przez dotychczasowy harness.

Pięć sekcji obiektowych i relokacje domyślnego harnessu są identyczne
z kompilacją źródła548ef6b. Nie uruchamiano ponownie całego starego
korpusu syntetycznego,bo opcjonalny tryb nie zmienił jego kompilacji.
[Replay](experiments/live-refresh-caller-result.json),
[kontrola kompilacji](experiments/refresh-caller-build-isolation.json).

Granice:jeden zrzut przed Kick Off,zwykłe kluby i gracze z poprawnymi
slotami;nie ma dowodu całej symulacji meczu. Precyzja i update to jawne
warianty testu,nie zmierzone argumenty wejściowe działającego oryginału.
Pozostały pomiar x87 i kolejność PRNG w żywym meczu. TODO przypomniano
po trzecim punkcie;licznik0/3.

Test podłączenia/odłączenia do nowej izolowanej kopii (bez uzbrajania):
0 przechwyconych wywołań, poprawne odłączenie, siedem instrukcji bez zmian
i ta sama tożsamość procesu. [Raport](experiments/decision-idle-smoke-result.json).

## 2026-10-25 — przerwana próba direction coverage

Użytkownik potwierdził, że nie zamknął gry. Kolektor zapisał first-chance
`0xC0000005` przy `0090C510` w wątku 212, przed odłączeniem debuggera.
Przywrócenie 56/56 instrukcji i `error: 0` dotyczy sprzątania kolektora;
nie potwierdza poprawnej pracy gry. Proces następnie zniknął.
Raport: `research/experiments/direction-coverage-live-crash.json`.

Przyczyna pozostaje otwarta. Starszy log uruchomienia nie jest dowodem
dla tej próby. Rozszerzono diagnostykę o parametry wyjątku, ochronę
strony, rejestry, stos i licznik wyjątków. Kolejne kroki: sprawdzić
bezpieczne zatrzymanie pomiaru i odtworzyć awarię z pełną diagnostyką.
Ta próba nie zalicza punktu live ani poprawki awarii gry.
