# TODO zamknięcia etapu 5 — pojedynczy mecz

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


Stan: 2026-10-26. Zakres i bramka wynikają z [punktu 5 planu](PLAN.md).
Ta lista dotyczy całego etapu; krótsze serie wykonawcze są w
[PROGRESS.md](PROGRESS.md). Zamknięcie serii nie zamyka etapu.
Lista wykonawcza G0–G5: [TODO-EXECUTION.md](TODO-EXECUTION.md);
stan: [STATUS.md](STATUS.md). G0 domknięta 2026-10-25.

**T9, kolejny krok 2026-10-26:** [zintegrowany prefiks rzeczywistej pętli](functions/match-loop-prefix.md),
36 oryginalnych przypadków z całym stanem 1 MiB i końcowym PRNG, 0 różnic.
`units55` zatrzymuje się na pierwszej granicy zamiast ją pomijać. Pozostaje
`006F4C62` na normalnej ścieżce i `006B9BEC` na migawce decyzji; G2 otwarta.

**Po audycie, 2026-10-26:** [regresje](REGRESSION-FIXES-2026-10-26.md)
138/138 core; case 63 naprawiony na bieżących źródłach. Nowy
[port/live](PORT-LIVE-2026-10-26.md): 4 wywołania fragmentu decyzji,
135 RNG, 0 różnic. To odtwarzanie niezależnych wejść; T8 i G2/G3 nadal otwarte.

**Audyt 2026-10-26:** [wyniki i kolejność dalszej pracy](AUDIT-2026-10-26.md).
Core 21/21; osobne checkery Makefile 114/115 (czerwony `tactic-lookup`).
G1 ma jawny wyjątek T8 deferred; G2–G5 nadal otwarte. 55 ponowień po
granicy `006CFE10` nie jest ciągłym meczem. Pełny graf pętli ma 51 callees;
wcześniejsze procenty i liczniki helperów nie stanowią odbioru bram.
Ta aktualizacja nie zamyka żadnego M1–M10 i nie podnosi procentu etapu.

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

## Zlecone punkty1–5 — odbiór ograniczonych domen — 2026-10-23

- [x] **1. Druga wysyłka po utracie bufora.**640/0:320 ponownych alokacji
  przezrealloc(NULL),320 odczytówNULL+214 pod785F43. Własność starego bufora,
  częściowy stan przed wyjątkiem i oba kolejne wywołania porównane.
- [x] **2. Pełny419840 z realCRT.**19200/0 w domenachV/W; oba korpusy
  identyczne z wcześniejszym adapterem. Dodatkowe9600/0 z błędem kolejki
  oraz prawdziwym tekstem diagnostyki. Real944CF1/lista i945667/kolejka.
- [x] **3.784100 i diagnostyka.**4096/0 z włączonym postprocessorem3013.
  Korekta nazwy:784100 jest handlerem akcji, jego selektor782B70 zwraca0
  dla3013.256/0 real splitpath/version/sprintf plus integracja z pełnym
  rodzicem; adapterem pozostaje wyłącznie pokazanie okna5E8290.
- [x] **4. CRT2/3: domena sukcesu.**450/0, oryginalna inicjalizacja pul,
  malloc/realloc/free/memcpy; przejścia mały/duży blok i zachowanie bajtów.
- [x] **5. Reakcja81, expiry i próby live.**12800/0 aktywnej81 wraz z
  końcową wysyłką i wspólną kolejką;2624/0 expiry/historia/queue z realCRT.
  Świeży snapshot gry:6 wiadomości2001,12 zgodnych prywatnych replayów.

Wynik zbiorczy:49666/0, identyczne powtórzenia,1115 wykrytych mutacji,
28 świeżych regresji bez różnic. Odbiór dotyczy jawnych domen, nie całych
klas zachowań. Otwarte dalej:

- [ ] Pełna treść/nagłówek3013 w419C60 i lokalizacja. Nie jest to784100.
- [ ] Presja pamięci/fragmentacja i błędy inicjalizacji/regionów CRT2/3.
- [ ] Szersze aliasy/sekwencje wielu błędów i odzyskań oraz pełny parent po
  utracie bufora z kolejnymi odbiorcami; obecny błąd pełnego419840 to broadcast.
- [ ] Ślad wykonania expiry/history/reakcji81 live. Snapshot+replay nie dowodzi
  wykonania całego zdarzenia w grze; nie zamyka też bramki pełnego meczu.

[Kontrakty1–5 i narzędzia](functions/stage5-next-five.md),
[raport zbiorczy](experiments/stage5-next-five-result.json).

## Późniejsze błędy CRT i rodzic419AD0 — 2026-10-23

- [x] Real786780/7863F0→785D40→CRT mode0: udane powiększenia i błędy
  alokacji1..16, istniejące partycje, counter/ID wrap, dedup i unread.
  1360 kombinacji ×8 fixture =10880/0;90488 zapisów i7888 późnych błędów.
- [x] Real419AD0 do powrotu, z pierwszą nieudaną dystrybucją oraz drugą
  trasą bez enqueue:4080/0;1920 drugich tras po błędzie (640 NULL,1280
  bez pasujących odbiorców). Wcześniejsze zapisy pozostają zachowane.
- [x] Port parent_event_followup_queue, dokładna wiadomość/metadane/journal;
  dodatkowo uzupełnione zerowanie globalB67A34 przez NULL-target7863F0,
  w tym40 przypadków bez błędu alokacji.
- [x] Dwa powtórzenia identyczne;1849+1235=3084 wykryte mutacje;
  25 świeżych korpusów regresji bez różnic i records check poprawny.
- [ ] Druga trasa wybierająca odbiorcę po utracie bufora: osobno istniejąca
  i nowa partycja, ponowna alokacja i własność poprzedniego bufora.
- [ ] Pełny419840 z błędami i udanymi alokacjami oryginalnego CRT;
  potem formatter/diagnostic text, CRT2/3, reakcja81/expiry/live i mecz.

To dwa kontrakty, a1360+510 to kombinacje testowe, nie1870 ukończonych
punktów planu. Failures są wstrzyknięte na Windows API; udane wywołania
wykonują realHeapAlloc/HeapReAlloc, nowe bajty są jawnie seedowaneA5.
Stage5 i punkt10 pozostają otwarte. [Kontrakt](functions/queue-heap-late.md),
[raport](experiments/queue-heap-late-result.json).

## CRT i błędy kolejki — partia „kolejne1000” — 2026-10-23

Zakres tej partii to dwa kontrakty.1000 oznacza kombinacje testowe CRT,
nie1000 ukończonych punktów planu. Etap5 i punkt10 pozostają otwarte.

- [x] Oryginalne944E46/944CF1/945667/9452CA/94895B w CRT mode0:
  malloc/new/realloc, wyrównanie, granice rozmiaru, handler i własność bufora.
  1000 domen ×8 fixture =8000/0;1052 wykryte mutacje.
- [x] Real785D40→CRT przy błędzie pierwszej alokacji, także786780/7863F0:
  1920/0,281 mutacji; metadane/NULL/message/counter/global zgodne.
  Stary bufor pozostaje własnością callera mimo utraty wskaźnika przez kolejkę.
- [x] Jawny buffer_lost i skutek zerowania globalnej flagi w porcie;
  1920 sprawdzeń odrzucenia ponownego wejścia do modelu.
- [x] Powtórzenia obu korpusów identyczne;23 świeże regresje bez różnic.
- [ ] Błąd późniejszej alokacji po wcześniejszych zapisach oraz propagacja
  przez419AD0/419840. Potem udana integracja rodzica z oryginalnym CRT.
- [ ] Formatter784100 i rzeczywiste formatowanie diagnostyki; CRT2/3,
  reakcja81/expiry/live oraz bramka pełnego meczu nadal otwarte.

Błędy OS są wstrzyknięte na granicy HeapAlloc/HeapReAlloc. Nie doprowadzamy
systemu do braku pamięci. Powtórne wejście odrzuca API modelu; nie przypisujemy
tej dodatkowej bramki oryginalnej grze. V/W zachowują poprzednie ograniczenia.
[Kontrakt](functions/crt-heap.md), [raport](experiments/crt-heap-result.json).

## Seria C1–C10:008C5450 i lista rekordów — 2026-10-23

Pełny gate008C5450, lookup004CCA30, iterator0068D1B0 i ciągły caller
z dopasowaniem. Dalszy004D9460 i00419840 nadal otwarte.

- [x] C1. Brak bitu40: bez lookupu i zmiany kursora.
- [x] C2. Null list: miss czyści wyłącznie bit40.
- [x] C3. Pusta lista: reset kursora i wywołanie iteratora.
- [x] C4. Null payload: koniec wyszukiwania mimo następnika.
- [x] C5. Niepasujące ID/typy rekordów: pełne przejście i miss.
- [x] C6. Pierwsze/środkowe/ostatnie dopasowanie typu2.
- [x] C7. Duplikaty ID: pierwsze pasujące ID+typ2 wygrywa.
- [x] C8. Opcjonalne wyjście i rzeczywisty adres club+index*581.
- [x] C9. Reset/pominięcie kursora, nieliniowe łańcuchy i zachowanie innych bitów.
- [x] C10. Metoda→update→veto→008C5450→lookup/iterator→cleanup po guardzie4F.

Wynik:10240/0,4352 trafienia,22914 wywołań iteratora; identyczne
powtórzenie i1078 mutacji. Port gate/listy, oryginalny ciągły caller w oracle.
[Kontrakt i ograniczenia](functions/player-record-gate.md).

## Seria B1–B10: pełny helper00866F60 — 2026-10-23

Port całego helpera i ciągła ścieżka metody gracza poza type5;
00419840 i pełna aktualizacja po wszystkich strażnikach pozostają otwarte.

- [x] B1. Wczesne wyjścia CF/D3==source oraz flags==0.
- [x] B2. Signed porównania i modulo256 w wyniku bajtowym.
- [x] B3. Morale i signed progi5750/7250 pola source61+B.
- [x] B4. Zliczanie siedmiu grup flag i kary zależne od count.
- [x] B5. Source59<15 i player4E bit1.
- [x] B6. Progi25/18 dla grup1000002/20020/200.
- [x] B7. Flaga4, source57>15 i source5B<10.
- [x] B8. Grupy2808/82200 oraz player40 bit8.
- [x] B9. Flagi1/10/100 i końcowy próg morale.
- [x] B10. Rzeczywiste008674E0→00867240→00866F60→00549D60 poza type5.

Wynik:20480/0, w tym2048 ciągłego callera; wszystkie11 true exits i false,
count0..7,255 score bytes; identyczne powtórzenie i684 mutacje.
[Kontrakt i ograniczenia](functions/player-update-veto.md).

## Seria A1–A10 aktywnej reakcji81 — 2026-10-23

Domena: globalAD9C6C=null, player+35 low6bits=5, rzeczywiste metody
usuwania flag i ich osiągalne helpery. Nie jest to pełny graf przeliczenia gracza.

- [x] A1. Flaga20000: porównanie RNG i oryginalna metoda usunięcia.
- [x] A2. Flaga20: porównanie RNG i oryginalna metoda usunięcia.
- [x] A3. Flaga40: porównanie RNG i oryginalna metoda usunięcia.
- [x] A4. Wspólne flagi, kolejność wywołań i czyszczenie wpisów pomocniczych.
- [x] A5. Morale: signed +15 i ograniczenia -100/100, także bez usuniętej flagi.
- [x] A6. Rzeczywiste helpery relacji managera w aktywnej reakcji81.
- [x] A7. Signed próg source61+B i korekta limitu RNG o5.
- [x] A8. Cztery warianty zmian atrybutów i signed granice1/20.
- [x] A9. Source61==player: alias morale i atrybutu pomocniczego.
- [x] A10. Długa sekwencja RNG i odnowienie kursora na różnych wywołaniach.

Wynik:10240/0,76190 RNG,7946 usuniętych flag, max12 draw/call,
refill na11 miejscach; identyczne powtórzenie i5397 mutacji.
[Kontrakt i ograniczenia](functions/notify-reaction-active.md).

## Seria 10 podpunktów reakcji — 2026-10-23

Domena każdego punktu jest porównywana z oryginalnym00630EE0; nie zamyka
pełnej kategorii12 ani integracji z kolejką.

- [x] R1. Współdzielony rekord relacji przy różnych source/manager.
- [x] R2. Source==manager, dodatni efekt i skutki na wspólnym rekordzie.
- [x] R3. Source==manager, ujemny efekt i strażnik00547AF0.
- [x] R4. Odnowienie RNG przy pierwszym losowaniu kategorii12.
- [x] R5. Odnowienie RNG przy losowaniu relacji w00631347/006313E4.
- [x] R6. Odnowienie RNG w zagnieżdżonym helperze pełnej listy.
- [x] R7. Typ81: rzeczywisty resolver odrzuca source.id>=count.
- [x] R8. Typ81: rzeczywisty resolver odrzuca ujemny indeks mapowania.
- [x] R9. Typ81: rzeczywisty resolver znajduje gracza, brak source+61.
- [x] R10. Typ81: gracz i source+61 obecne, brak source club.

Wynik:10240/0,16881 RNG, identyczne powtórzenie,2062 mutacje.
Rzeczywiste aliasy/CRT/resolver, zgodny obserwowany i nieobserwowany oryginał.
[Zakres i ograniczenia](functions/notify-reaction-batch.md).

## Najbliższa seria wykonawcza — 2026-10-21

Punkt wyjścia: samodzielny port i ciągły oracle `007110BB..007118EA`
są gotowe w opisanej domenie. Live do tej granicy jest zgodne, ale nie
uruchomiło nowych korekt dystansu. Następny blok `007118EA..00711A87`
ma już osobny oracle/port oraz ciągłą integrację od `007110BB` z obiema
krawędziami wyjścia. Nowa granica ma 32 zgodne wejścia live; wcześniejsze wyjście i korekta +4000 pozostają niezaobserwowane.

Kolejność wykonania poniżej; punkty 1 i 2 można przeplatać, jeśli szukanie
rzadkiej gałęzi live nie daje trafień. Brak trafień pozostawia lukę otwartą.

- [ ] **1. Domknąć aktywne live korekt dystansu (otwarty punkt 20).**
  Najpierw potwierdzić bieżący proces, izolowaną kopię EXE i fazę meczu;
  stan z poprzedniego raportu nie określa obecnej minuty ani spotkania.
  Dobrać scenariusz na podstawie strażników: tryb 2 i dodatni dystans dla
  power oraz zerowy dystans tabeli i exact count 1 dla drugiej korekty.
  Jeśli potrzebny filtr, wybierać rzeczywiste wejścia bez nadpisywania stanu.
  Odbiór: rzeczywiste trafienia `007117BF`, `00711896`, `007118AF`, aktywny
  zapis double `frame+9C` i obliczenie `frame+14`; dwa identyczne replaye,
  zero różnic i potwierdzone przywrócenie instrukcji. Osobno raportować
  trafienia każdej gałęzi, również jeśli korekta netto wyniosła zero.
  [Strażniki](functions/decision-distance-adjust.md),
  [dotychczasowe live](functions/decision-distance-live-20261021.md).
- [x] **2. Domknąć `00600A50 → 006D42A0`.**
  Z Ghidry i bajtów EXE ustalić konwencję, pełny osiągalny graf, odczyty,
  zapisy i ewentualny RNG. Wydzielić jawny kontrakt wejść, potem oryginalny
  oracle i port Odin, bez podawania gotowego wyniku helpera jako wejścia.
  Odbiór: porównanie rzeczywistych wyników i skutków, obu stron, typów
  fixture 1/9/innych, bitu 0x4000 oraz byte 3/4/innych; powtórzenie
  i wykrywane mutacje. Dodatkowe przypadki wynikają z analizy `00600A50`.
  [Znany kontrakt](functions/decision-late-gate.md).
  Wynik: 32 768 przypadków / 65 536 porównań, 0 różnic; bazowy i obserwowany
  oryginał identyczne, powtórzenie zgodne, 14 klas mutacji wykrytych.
  [Pełny kontrakt i ograniczenia](functions/decision-eligibility.md).
- [x] **3. Oracle i port `007118EA..00711A87` z dwoma wyjściami.**
  Objąć signed zegar i próg `trunc(clock/11) > draw+70`, strażniki,
  trzy uporządkowane miejsca RNG, rzeczywisty `006CE310(mode=1)` i aliasy
  pięciu wyjść ramki. Zbadać żywotność rejestrów na obu krawędziach.
  Odbiór: pełna ramka, PRNG, zapisy zależności, zawijanie `+14`, byte `+5F`,
  wybrany adres wyjścia i ESP+0 albo ESP−4 zgodne; testy granic,
  powtórzenie i mutacje. Wcześniejszą ścieżkę kończyć przed `007139CB`
  z jawnym PUSH 1; wykonanie `0070EC80` jest osobnym punktem 6.
  Wynik: 24 576 przypadków / 25 017 RNG, 0 różnic; 51 wcześniejszych
  wyjść, 18 korekt, identyczne powtórzenie, 17 klas mutacji wykrytych.
  [Kontrakt i raport](functions/decision-late-gate.md#port-i-oracle--2026-10-21).
- [x] **4. Złożyć ciągły dispatcher od `007110BB` z nowym blokiem.**
  Najpierw uzgodnić żywotność rejestrów: poprzednia granica eksportuje BL,
  osobny nowy blok pełny EBX; nie zakładać zgodności wyższych bitów.
  Zachować jeden stan PRNG, pełny stan po wcześniejszych krokach oraz
  rozróżnienie zwykłego i wcześniejszego wyjścia. Rozszerzyć format i
  porównywarkę o wymagane dane; brak zależności ma przerwać replay.
  Odbiór: bazowy i obserwowany oryginał zgodne, samodzielny Odin zgodny,
  oba wyjścia pokryte, powtórzenie identyczne, mutacje wykryte;
  regresja poprzedniej granicy i helperów zmienionych przy integracji.
  Wynik: 576 przypadków / 18 118 RNG, 0 różnic; 51 wcześniejszych wyjść,
  18 korekt, 35 klas mutacji wykrytych i trzy odrzucenia brakujących danych.
  W 576 wejściach potwierdzono zmianę scratch bez zmiany kontraktu oraz
  rzeczywistą deltę ESP. BL zawsze porównywane, wyższe bity EBX jawnie
  maskowane na pominiętych ścieżkach. Regresje dwóch granic po 432 przypadki
  zgodne. [Kontrakt i raport](functions/decision-late-step.md).
- [x] **5. Rozszerzyć tracer i zebrać aktywne live nowego bloku.**
  Najpierw kontrolowany self-test obu wyjść, następnie pełne rzeczywiste
  wejścia i replay. Szukać końcówki meczu według progu zegara, nie samego
  widoku minuty. Raportować osobno przejście strażników, każde nowe RNG,
  helper, zapisy i wcześniejszą krawędź.
  Odbiór: zgodne aktywne przebiegi, dwa replaye i cleanup wszystkich
  uzbrojonych miejsc; niezaobserwowane ścieżki pozostają jawną luką.
  Wynik: self-test 6 wejść / 400 RNG, oba wyjścia i dwie korekty;
  live 32 wejścia / 977 RNG, w tym nowe miejsca 25/9/9, po 4 wywołania
  obu helperów, zero różnic i identyczne powtórzenie. Cleanup 87 miejsc
  potwierdzony. Live: 0 wcześniejszych wyjść i 0 korekt +4000 — luka
  pozostaje otwarta, podobnie jak punkt 1.
  [Raport i ograniczenia](functions/decision-late-live-20261021.md).
- [x] **6. Przejść od decyzji do pierwszego wykonania akcji — wybór granicy.**
  Rozpoznać `007139CB → 0070EC80`, zapis `source+198=0x10`, epilog
  oraz zwykłą kontynuację od `00711A87`. Ustalić graf zależności i wybrać
  najmniejszą pełną granicę wykonania z rzeczywistymi skutkami.
  Odbiór planowania tej granicy: kontrakt wejść/wyjść, wszystkie osiągalne
  zależności, zapisy, RNG i warunki zakończenia. Potem oracle → port →
  integracja → live. Nie nadawać akcji znaczenia wyłącznie z kodu 0x10.
  Wynik planowania: obie krawędzie, thiscall/RET4 i epilog rozpoznane;
  graf 0070EC80 ma 1788 instrukcji, 5 tablic skoków, 72 wywołania do
  21 celów i 27 miejsc RNG. Uzupełniono 117 instrukcji brakujących w ciele
  funkcji Ghidry. Wybrano prefiks 0070EC80..0070ED1F z wyjściem odrzucenia
  źródła; kompletna zależność tego prefiksu obejmuje ftol, PRNG i mały
  łańcuch z punktu 7. Pełny graf przechodni reszty akcji pozostaje otwarty
  w punkcie 10. [Kontrakt i audyt](functions/decision-execution.md).
- [x] **7. Oracle i port 006BB950 → 00716450 dla mnożnika akcji 2,25.**
  12 288 przypadków / 491 520 porównań pól / 158 256 wywołań helpera,
  zero różnic. Obie strony, PC24/53/64, signed record+5D, limity i ujemne
  zero; bazowy/obserwowany oryginał oraz powtórzenie zgodne, 6 klas mutacji
  wykrytych. Tylko +1A2 może zmieniać się w arenie. Brak live i pełnej akcji.
  [Raport](experiments/action-side-adjust-result.json).
- [x] **8. Oracle, port i integracja prefiksu 0070EC80..0070ED1F.**
  Sprawdzić pierwsze RNG przed strażnikiem tożsamości, oba wyjścia,
  argument 0/1/inny, zmianę przeciwnej strony i własnego licznika +8D46,
  zawijanie bajtu, pełny fizyczny kontrakt ramki/rejestrów oraz wejścia
  z poprzedniego dispatchera. Nie zastępować helperów gotowymi wynikami.
  Wynik: 12 288 samodzielnych wejść / 12 288 RNG, 0 różnic; 4098 odrzuceń,
  2646 zerowych granic i 258 zawinięć licznika, 17 mutacji wykrytych.
  Integracja od 007110BB: 52 wejścia / 4741 RNG, 24 rzeczywiste wywołania
  prefiksu i zawinięcia licznika, 0 różnic. Powtórzenie, 52 próby scratch,
  24 odrzucenia brakujących danych i 17 mutacji zgodne.
  [Raporty i zakres](functions/decision-execution.md#implemented-prefix-and-both-edge-composition--2026-10-21).
- [x] **9. Oracle i port zwykłej kontynuacji 00711A87..00711B1A.**
  Objąć float +18, double 3,0, signed korektę +44, role 006C38C0,
  +10A/+9D i korekty +14/+10. Zweryfikować x87, żywotność scratch,
  brak RNG i połączenie z obiema dotychczasowymi maskami EBX.
  Wynik: 24 576 przypadków / 1296 obliczeń x87, pełna ramka i wynik f80
  zgodne; 8 mutacji wykrytych, NaN i nieskończoności porównania pokryte.
  Cały krok obu krawędzi: 52 wejścia / 4741 RNG / 0 różnic, 28 zwykłych
  przejść (20 obliczeń) i 24 prefiksy akcji; maski EBX FF ×2 i FFFFFFFF ×26
  na normalnej krawędzi, 13 mutacji wykrytych. Brak nowego live.
  [Raport](experiments/decision-branch-step-result.json).
- [ ] **10. Domknąć pozostały graf wykonania 0070EC80 i epilog.**
  - [x] Samodzielny port rzeczywistego zwalniania listy 0068D040:
    4096 przypadków / 117860 rzeczywistych zwolnień / 0 różnic;
    kolejność payload→node, null payload, count/tail/extra zachowane,
    stos/rejestry/CW/TOP i prywatna sterta sprawdzone. Oracle CRT mode=0;
    tryby 2/3 i integracja z własnością listy dispatchera pozostają otwarte.
  - [x] Zależność 007165B0: niezależny port x87, 73728 przypadków,
    signed byte -128..127, PC24/53/64, null/equal/different pointers,
    0 różnic; pełny oryginalny helper z ftol/RET4, 8 mutacji wykrytych.
    [Kontrakty i granice](functions/action-lifecycle-and-factor.md).
  - [x] Ograniczona ścieżka 0062ED70→0062C680 i 0062ECE0: rzeczywiste
    odświeżanie rekordu bez klubu/aktywnego urazu, daty i ich cache,
    signed narrowing/x87 oraz wybór wiersza po odświeżeniu. 49152 przypadki /
    24566 odświeżeń / 0 różnic, PC24/53/64, powtórzenia zgodne,
    21 mutacji wykrytych; zero RNG w tej warunkowo zamkniętej ścieżce.
    Zachowano oddzielny globalny limit id i manager+8 oraz ścisłe index>limit.
    [Kontrakt i raport](functions/recovery-refresh.md).
  - [x] 006D0980→007160E0 dla osiągniętego ujemnego code byte:
    pełne zapisy/RNG i RET16, 24576 przypadków / 46399 RNG / 0 różnic,
    14787 dopuszczeń; alias other=source, zawijanie word+31, dziedziczona
    flaga, obie wartości settera, 0..4 RNG i PC24/53/64. Powtórzenie zgodne,
    31 mutacji wykrytych. [Kontrakt](functions/action-event.md).
  - [x] Dodatnie kody 006D0980: port 0062BE00 z rzeczywistą alokacją listy,
    pierwszym dopasowaniem, kursorem i signed scalenie code/severity.
    16384 przypadki / 13312 alokacji / 157696 zwolnień / 0 różnic.
    Pełne 006D0980→0062BE00: 12288 przypadków / 9216 rejestracji /
    22680 RNG / 0 różnic; 46 mutacji wykrytych, regresja ujemnych kodów
    bez zmian. Oryginalny CRT mode=0, udane alokacje; tryby 2/3 i błędy
    alokacji poza kontraktem. [Kontrakt](functions/event-registration.md).
  - [x] Prefiks severity 006CFE10..006CFEAC i pełna ścieżka bez obu graczy
    przez oryginalny RET20: 24576 przypadków / 115917 uporządkowanych RNG /
    0 różnic, PC24/53/64; 12288 pełnych pustych powrotów. Wszystkie 10
    miejsc, 4..10 losowań (bez niemożliwego 9), 510 zerowych granic,
    11256 zawinięć indeksu; powtórzenia zgodne i 27 mutacji wykrytych.
    Zależność 0062EC00: signed indeks ×13, 1024 przypadki obejmujące
    wszystkie bajty i ignorowane starsze bity argumentu / 0 różnic.
    [Kontrakt i ograniczenia](functions/action-severity.md).
  - [x] Ciągły prefiks → lookup/refresh → ryzyko pierwszego gracza,
    006CFE10..006CFFBE: 24576 przypadków / 125133 RNG / 0 różnic,
    PC24/53/64, 9216 rzeczywistych odświeżeń i 9216 aktywnych wierszy.
    Oryginalne lookup/date/class/hint/ftol bez podstawiania odpowiedzi;
    zapisy f32 przed mnożnikiem hint, signed severity wrap, rzeczywiste
    zmiany wiersza/scratch. 2617 tripletów zależnych od PC, zgodne
    powtórzenie i 38 mutacji wykrytych. [Kontrakt](functions/action-first-risk.md).
  - [x] Ryzyko drugiego gracza i ciągłe 006CFE10..006D00DB:
    24576 przypadków / 131979 RNG / 0 różnic, PC24/53/64. Gałąź według
    info+2D pierwszego, operand drugiego; 1024 rozróżniające przykłady.
    Brak drugiego, osobni gracze, ten sam gracz i wspólne metadata:
    po 6144 przypadki; kolejność lookup/RNG/date scratch i 4608 trafień
    cache po wspólnym odświeżeniu. Powtórzenia zgodne, 42 mutacje wykryte;
    regresja pierwszego gracza zachowuje identyczny korpus.
    [Kontrakt i granice](functions/action-pair-risk.md).
  - [x] Wczesne zdarzenie niskiego +4D: ciągłe ryzyko obu graczy →
    oryginalne 006D0980(-1,0,source,null) → rzeczywisty RET20 006D0104.
    24576 przypadków / 163518 RNG / 0 różnic, PC24/53/64; 15360 pełnych
    powrotów (6873 dopuszczenia, 8487 odrzuceń), 9216 zatrzymań przed
    normalnym wyborem. Ścisły próg 4000, pełne zapisy/aliasy, 13746
    zerowych granic, 6144 ignorowane NaN D5; 42 mutacje wykryte,
    powtórzenia zgodne. [Kontrakt i granice](functions/action-low-event.md).
  - [x] Izolowany selektor pierwszego gracza przy niezerowej fladze:
    006D011B → próg f32*10 / signed-low32 __ftol → kod 1..5.
    49152 przypadki / 65608 RNG / 0 różnic, PC24/53/64; wszystkie bajty
    klasy i severity, obie oryginalne tablice skoków i pełne ślady RNG.
    2048 tripletów zależnych od PC, powtórzenia zgodne, 36 mutacji wykrytych.
    Granica przed helperem, bez rejestracji i ciągłego prefix/risk.
    [Kontrakt i granice](functions/action-single-selection.md).
  - [x] Ciągłe 006CFE10 → oba ryzyka → selektor przy niezerowej fladze
    i obecnym pierwszym graczu → rzeczywista dodatnia rejestracja/efekty
    → wszystkie sześć oryginalnych RET20 tej gałęzi. 24576 przypadków /
    156996 RNG / 0 różnic, PC24/53/64; 120 rejestracji wszystkich pięciu
    kodów, 24 dopisania, 96 scaleń, 51 prawdziwych alokacji. 27 przykładów
    odróżnia poprawne efekty po scaleniu severity; aliasy i pełne zwalnianie
    list sprawdzone; powtórzenia identyczne, 69 mutacji wykrytych.
    [Kontrakt i granice](functions/action-single-event.md).
  - [x] Izolowane korekty jednej obecnej iteracji pętli 006D0221..006D038F:
    match+F582, komenda/field+D9 partnera, severity 34/44/47, własna
    komenda 5 i field+79. 49152 przypadki / 0 różnic, PC24/53/64;
    wszystkie pozycje tablicy, aliasy, signed zero/NaN, 664 triplety
    zależne od PC, powtórzenia identyczne, 9 mutacji wykrytych.
    Przed RNG, bez połączenia z ryzykiem/rejestracją.
    [Kontrakt i granice](functions/action-loop-correction.md).
  - [x] Izolowany selektor pętli od 006D038F: próg, komenda 5,
    match+8EA9=4, partner/null, klasy i losowania 5/9/11. 49152 przypadki /
    77052 RNG / 0 różnic, PC24/53/64; wszystkie 11 kodów i 19 CALL,
    519 wczesnych powrotów, 489 podwójnych wywołań losowego 2→5.
    Granice zamiast helperów; 40 mutacji wykrytych, powtórzenia zgodne.
    [Kontrakt i granice](functions/action-loop-selection.md).
  - [x] Pełna pętla po ryzyku od 006D01FC: oba indeksy, korekty,
    selektor, prawdziwe zdarzenia/rejestracja, przejście do następnego gracza
    i oryginalne powroty. 12288 przypadków / 48120 RNG / 0 różnic,
    PC24/53/64; 5316 rejestracji, wszystkie 11 kodów/19 CALL i 282 sekwencje
    2→5. Stan listy po każdym zdarzeniu, 2340 alokacji/112932 zwolnienia,
    aliasy i first-null sprawdzone; 82 mutacje wykryte, powtórzenia zgodne.
    Factor/kind/severity nadal wejściem po ryzyku.
    [Kontrakt i granice](functions/action-loop-events.md).
  - [x] Ciągłe 006CFE10 → prefiks/oba ryzyka → zerowa flaga → gotowa
    pętla/prawdziwe zdarzenia → oryginalny powrót, pierwszy obecny,
    +4D>=4000. 24576 przypadków / 180642 RNG / 0 różnic, PC24/53/64;
    2436 rejestracji i 18 rzeczywistych sekwencji 2→5, cztery postacie
    par po 6144. Risk locals wyliczane niezależnie, bez resetu RNG;
    powtórzenia zgodne, pełne snapshoty/listy/ABI i 48 alokacji sprawdzone;
    99 celowych mutacji wykrytych, wcześniejsze regresje przechodzą.
    [Kontrakt i granice](functions/action-risk-loop.md).
  - [x] First-null rozstrzygnięte jako niepoprawne wejście oryginału:
    first=null/second!=null powoduje AV na 006D0039, odczyt [ESI+6D]=0x6D.
    12288 przypadków, PC24/53/64: 6144 przechwycone AV i 6144 prawdziwe
    powroty dla obu null, 60642 RNG; częściowe stany zgodne, powtórzenia
    identyczne, 39 mutacji wykrytych. Gotowe pełne wejścia portu odrzucają
    tę kombinację; prywatny unwind wyjątku nie jest RET20 oryginału.
    [Kontrakt i dowód](functions/action-first-null.md).
  - [x] Inwariant siedmiu bezpośrednich wywołań 006CFE10: pierwszy
    wskaźnik niezerowy przy zwykłym dojściu do CALL. Jeden jawny TEST/JZ,
    sześć wcześniejszych odczytów [ESI+19E]; 47 adresów bez wejść bocznych.
    Audyt bajtów EXE i pełnego spisu CALL/JMP; dowód statyczny, bez live.
    [Dowód i ograniczenia](functions/action-entry-callers.md).
  - [x] Rozdzielić zimne ścieżki 0062C680: aktywny uraz, wygaśnięcie,
    oba wskaźniki klubowe i dwa miejsca RNG. Pięć pełnych eksportów helperów,
    538 instrukcji zgodnych z niezależnym dekoderem EXE; graf przechodni otwarty.
    [Mapa zależności](functions/recovery-cold.md).
  - [x] 0076E040: niezależny port adresu daty klubowej i oracle całego
    oryginalnego helpera; 65536 przypadków, wszystkie 256 indeksów bajtowych,
    znak i zawijanie 32-bit; powtórzenie oraz 7 mutacji sprawdzone.
    [Wynik](experiments/club-date-address-result.json).
  - [x] 005409B0 → 0076D780: polityka indeksu daty dla obecnego rekordu,
    zawijane odejmowanie i porównanie ze znakiem. Rzeczywiste złożenie
    selektora z 0076E040: 65536 przypadków / 0 różnic, identyczne powtórzenie,
    8 mutacji wykrytych; wcześniejszy helper adresu nadal 65536 / 0 różnic.
    [Kontrakt i dowód](functions/club-date-selector.md).
  - [x] Aktywny uraz: podział czterech liczników 0062C83A..0062C8B5,
    pięć gałęzi i granice wygaśnięcia. 65536 przypadków / 0 różnic,
    identyczne powtórzenie, 25 mutacji wykrytych; 25664 obserwowane żądania
    0062E700, bez wykonania jego skutków. [Kontrakt](functions/recovery-partition.md).
  - [x] Pełne 0062E700 w domenie cichego unieważnienia: typ 0x51,
    flag=0 lub club+39=null; wcześniejsze wyjścia zachowane. 12288 przypadków,
    8192 rzeczywiste unieważnienia / 0 różnic, oryginalny RET8, bez atrap
    callees; identyczne powtórzenie i 24 mutacje wykryte.
    [Kontrakt i ograniczenia](functions/recovery-expiry.md).
  - [x] 0058E340: udane operacje historii plikowej, cztery ścieżki
    dodania/nadpisania węzła. 1024 przypadki / 0 różnic, rzeczywisty plik
    tymczasowy, identyczne powtórzenie i 20 mutacji wykrytych. Oryginalna
    logika listy do RET12; sześć funkcji CRT przez adaptery harnessu.
    [Kontrakt i granica CRT](functions/injury-history.md).
  - [x] 0062E700 → 0058E340: ciągła archiwizacja przed unieważnieniem,
    pełne rows/offsety/plik; 4096 przypadków / 0 różnic, 2040 archiwizacji,
    2048 unieważnień, identyczne powtórzenie i 96 mutacji wykrytych.
    Rzeczywisty CALL/RET8 i plik przez adaptery CRT; błędy I/O poza domeną.
    [Kontrakt i kolejność](functions/recovery-expiry-history.md).
  - [x] 00600A50: bezpośrednie decyzje dla argumentów wygaśnięcia
    (club,0,1,null,0), z prawdziwymi 005FE040/0053B900/005409B0.
    4096 przypadków / 0 różnic, 1536 zgód / 2560 odmów, identyczne
    powtórzenie i 8 mutacji wykrytych. [Kontrakt](functions/club-notify.md).
  - [x] 00600A50 → 0053B3D0: mapowanie rodzica i łańcuchy do czterech
    klubów z przodkami bez menedżera. 4096 przypadków / 0 różnic,
    16384 osobne oryginalne zwroty wskaźników, identyczne powtórzenie,
    24 mutacje wykryte. [Zakres](functions/club-notify-parent.md).
  - [x] Przodkowie z menedżerem po wyzerowaniu flagi: rzeczywiste
    005FD480/005FD6B0, bajty +9A05/+9A06 i signed próg relacji <400.
    Zachowany wybrany wskaźnik menedżera między klubami. 8192 przypadki,
    0 różnic, 1530 zgód / 6662 odmowy, identyczne powtórzenie, 32 mutacje
    wykryte; poprzednia regresja 4096 / 0 różnic. Bounded graf i faktyczne
    argumenty wygaśnięcia, bez null/diagnostyki i standalone output helpera.
    [Kontrakt](functions/club-notify-manager.md).
  - [x] 00630EE0: przygotowanie 222 zainicjalizowanych bajtów wiadomości,
    oryginalny konstruktor/settery i argumenty na granicy 00786090.
    4096 przypadków / 0 różnic, identyczne powtórzenie i 41 mutacji wykrytych.
    Wymuszona trasa omija gate, dispatcher jest obserwatorem — bez kolejki.
    [Kontrakt](functions/notify-message.md).
  - [x] 007875E0: bramka dla bezpośredniego menedżera bieżącego klubu,
    rzeczywiste (club,1,1,null,0), resolver i odczyt 005FD210. Odczyt nie
    zmienia menedżera, a jego wynik jest ignorowany. 4096 / 0 różnic,
    po 2048 zgód/odmów, identyczne powtórzenie i 16 mutacji wykrytych.
    [Kontrakt](functions/notify-gate.md).
  - [x] 00540A50: 82 uporządkowane pary, oba kierunki i zapis club+244;
    niezależny port oraz bezpieczne złożenie z 0053CA90. 1312 / 0 różnic,
    984 ciągłe przypadki resolvera, identyczne powtórzenie, 88 mutacji wykrytych.
    [Kontrakt i asymetria](functions/club-alternate.md).
  - [x] 0053CA90: ciągły nadrzędny fallback z mutującym 00540A50 i
    0053B3D0; 1312 / 0 różnic, wszystkie flagi czterech klubów i menedżer,
    oryginalne helpery/powrót, identyczne powtórzenie, 96 mutacji wykrytych.
    Nowy audyt skorygował katalog 81→82 par i wcześniejszy oracle ponowiono.
    [Kontrakt i korekta](functions/club-manager-resolver.md).
  - [x] Ciągłe gate → przygotowanie wiadomości dla trasy 0:
    4096 / 0 różnic, 2048 wiadomości / 2048 odrzuceń, w tym 512
    odrzuconych typów reakcyjnych bez RNG. Oryginalne gate/helpery/powrót,
    identyczne powtórzenie, 32 mutacje wykryte. Dispatcher nadal obserwatorem,
    bez zapisu do kolejki. [Zakres](functions/notify-gated-message.md).
  - [x] Złożenie gate/wiadomości z przodkami bez menedżera: 4096 / 0
    różnic, długości 1..4 i oba kierunki slotów; 2048 wiadomości / 2048
    odrzuceń, 46 mutacji wykrytych. Oryginalna polityka/parent lookup,
    dispatcher obserwatorem. [Zakres](functions/notify-parent-message.md).
  - [x] Gate przez przodków z menedżerami → resolver → odczyt flagi
    → wiadomość: 8192 / 0 różnic, 5104 wiadomości / 3088 odrzuceń,
    oba helpery polityki i dwa tokeny odbiorców, 224 mutacje wykryte.
    Oryginalne helpery i obserwowany argument odczytu; bez kolejki.
    [Zakres](functions/notify-manager-message.md).
  - [x] Gate/wiadomość z udanym alternate lookup i mutacjami flag:
    1312 / 0 różnic, 82 pary × 16 profili, 1230 wiadomości / 82 odrzucenia,
    246 zmian flagi źródła i 82 rodzica; 320 mutacji wykrytych. Oryginalne
    helpery/odczyt, dispatcher obserwatorem.
    [Zakres](functions/notify-alternate-message.md).
  - [x] Istniejąca 100-slotowa kolejka trasy 0: oryginalny dispatcher,
    writer, klasyfikacja i kopia 223 bajtów; 4096 / 0 różnic, 3000 zapisów,
    1096 duplikatów, 30 zawinięć i 56 mutacji wykrytych. Prywatny bufor,
    bez stubów osiągniętych helperów. [Zakres](functions/notify-queue.md).
  - [x] Tworzenie/rozrost partycji: 1024 / 0 różnic, 96 mutacji; prawdziwy
    oryginalny writer i żądanie alokacji, adapter CRT malloc/copy/free.
    Postprocessing 2001: 4096 / 0 różnic, 4500 realnych wywołań, 72 mutacje;
    renderer zwraca0 dla tego ID, bez szablonu tekstu.
    [Zakres integracji](functions/notify-expiry-integration.md).
  - [x] Przygotowanie → rzeczywista kolejka: 4096 / 0 różnic, 56 mutacji.
    Wygaśnięcie → historia → powiadomienie: 4096 / 0 różnic, 1928 archiwizacji,
    2048 unieważnień i 964 powiadomienia; 192 mutacje. Oryginalny RET8,
    kolejność sprawdzona przed unieważnieniem, direct manager/istniejąca kolejka.
  - [x] Live-derived przygotowanie i kolejka: 6 wiadomości2001, dwa warianty
    first=1/extra=0 zgodne z wygaśnięciem; 12 / 0 różnic, powtórzenie identyczne.
    Porównano payload0..213 oraz pełny zapis/stan kolejki w prywatnym oracle.
  - [x] Ciągłe expiry/historia z nową partycją: 4096 / 0 różnic,
    964 alokacje, 484 kopie i 480 pominięć przy ID wrap0; poprzednia
    partycja zachowana, cały nowy blok zgodny, 272 mutacje wykryte.
    [Zakres](functions/recovery-expiry-delivery-create.md).
  - [x] Ciągłe expiry/historia z parent/alternate i rzeczywistym routingiem:
    2624 / 0 różnic, 386 przygotowanych wiadomości, z czego309 bez zapisu
    i alokacji przy braku bezpośredniego menedżera źródła. 77 alokacji kontrolnych,
    wszystkie flagi/odbiorcy/payloady zgodne, 464 mutacje wykryte.
    [Zakres](functions/recovery-expiry-routed.md).
  - [ ] Pełny live trace kolejności historia → queue → invalidation oraz
    szersze kombinacje grafów/aliasów nie zostały jeszcze zweryfikowane.
  - [ ] Kategoria zdarzenia 12 w 00630EE0: RNG/reakcje dla typów 77..81.
    - [x] Kontrakt statyczny: first0/nonzero, signed AX, stride31/79,
      18 miejsc RNG, warunki relacji i pominięcia dispatchera81.
      521 instrukcji/128 kategorii/24 kotwice sprawdzone z EXE.
      [Kontrakt](functions/notify-reactions.md).
    - [x] Oracle/port77–80 bez source club/nation:3072/0,3189 RNG,
      pełne obie tabele i wiadomość, zgodny obserwowany/nieobserwowany
      oryginał, identyczne powtórzenie,750 mutacji. Oryginalny RNG bez refill.
      [Wynik](experiments/notify-reaction-result.json).
    - [x] Rozszerzenie77–80 o obecny klub i rzeczywiste helpery relacji:
      7680/0,9575 RNG,603 zmiany list,73 zagnieżdżone RNG(3),171 RNG(0)
      bez przesunięcia. Zgodny obserwowany/nieobserwowany oryginał,
      powtórzenie identyczne,1752 mutacje. Osobne obiekty i rekordy relacji.
      [Kontrakt](functions/notify-reaction-club.md).
    - [x] Seria R1–R10: wspólne rekordy/source==manager, refill RNG na
      pięciu miejscach wywołania oraz rzeczywisty resolver i cztery fallbacki81.
      10240/0,16881 RNG,2062 mutacje. [Kontrakt](functions/notify-reaction-batch.md).
    - [x] Seria A1–A10: aktywna81 dla player-type5, globalAD9C6C=null,
      rzeczywiste metody usuwania flag/cleanup/relacji, morale i atrybuty,
      alias player==source61, refill RNG. 10240/0,76190 RNG,5397 mutacji.
      [Kontrakt](functions/notify-reaction-active.md).
    - [x] Seria B1–B10: pełny00866F60 i ciągły caller metody poza type5
      do dalszego guarda4F. 20480/0,684 mutacje, wszystkie wyjścia helpera.
      [Kontrakt](functions/player-update-veto.md).
    - [x] Seria C1–C10: pełny008C5450/004CCA30/0068D1B0, rzeczywiste listy
      i side effects; caller po4F kończy na gate(hit).10240/0,1078 mutacji.
      [Kontrakt](functions/player-record-gate.md).
    - [x] Seria D1–D10: normalny004D9460 z rzeczywistym konstruktorem,
      datą/siedmioma parametrami i dispatch bez aktywnego handlera;
      continuous867240 po gate miss, ogon i siedem rekurencyjnych cleanupów.
      10240/0,3072 continuous,7168 recursive updates,436 mutacji.
      Port gate/event/tail od8672F8; natywny caller obejmuje wcześniejsze guardy,
      których pełna produkcyjna integracja pozostaje otwarta.
      [Kontrakt](functions/player-update-event.md).
    - [x] Seria E1–E10: rzeczywisty004D9460→aktywny785D40→ring dla BC0,
      classification/copy, sequence wrap/duplicate, unread/overwrite, wrap99,
      start100/200 i pełny natywny updater z siedmioma recursive cleanupami.
      10240/0,6208 copies,4032 duplicates,691 mutacji. Managerflag0/word0;
      produkcyjna kompozycja gate/event/ring/tail od8672F8.
      [Kontrakt](functions/player-event-queue.md).
    - [x] Seria F1–F10: aktywne784100/782B70 dla BC0, cały word DD6BEC,
      rzeczywiste manager flags, dwa kluby/alias, duplicate i wrap, pełny caller.
      10240/0,8764 renderer calls,739 mutacji. Renderer0/callback null;
      downstream00419840 nie jest osiągany w tej domenie BC0.
      0053B900 porównuje ID klubu, nie zawodnika.
      [Kontrakt](functions/player-event-post.md).
    - [x] G1–G10: pełny resolver/cache prefiksu867240 i low6-bit type guards.
    - [x] G11–G20: source/club/player guards, rzeczywisty veto i CF bypass.
    - [x] G21–G30: D3/4F guards i pełna kompozycja record gate hit/miss/cursor.
    - [x] G31–G40: tail,128 recursive subsets i rzeczywiste mask-removal methods.
    - [x] G41–G50: cleanup także po early exit, obie schedule pairs,
      aktywny postprocessor i siedem recursive cleanupów przed outer20.
      Łącznie12800/0,5120 events,17280 lookups,8064 cleanups,1117 mutacji;
      produkcyjny pełny normalny prefiks/updater i metoda8674E0.
      [Kontrakt i50 domen](functions/player-update-full.md).
    - [x] H1–H8: reakcja81 z normalnym pełnym updaterem ×8 subsetów flag.
    - [x] H9–H16: ta sama kompozycja z resolved type5 early exit.
    - [x] H17–H24: kompozycja z4E.bit8 absent.
    - [x] H25–H32: kompozycja z49 nonzero.
    - [x] H33–H40: kompozycja z4F highbits70.
    - [x] H41–H48: kompozycja z prawidłowym rekordem type2 w gate.
    - [x] H49/H50: rzeczywisty nestedBC0 queue, refill i player==source61.
      12800/0,93032 RNG,17958 metod,2013 events,467 real queue writes,
      3349 mutacji. Migawki po każdej metodzie; rodzic AD9C6C=null,
      końcowa wiadomość reakcji przechwycona przed outer dispatcherem.
      [Kontrakt i50 domen](functions/notify-reaction-full.md).
    - [x] I1–I50: guardy i prefiks00419840 do0041994E, source61+B/+9/+D,
      idempotencja flagi, alias i refill w trzech losowaniach41; PC24/53/64.
      38400/0,101376 RNG,1198 mutacji; dokładne f80 i EDX:EAX ftol.
      [Kontrakt i50 domen](functions/parent-event-prefix.md).
    - [x] J1–J50:0041994E..004199FB,10 topologii rosteru ×5 układów relacji;
      oryginalne547AF0/600A50/RNG, współdzielone bloki, signed bounds i refill.
      12800/0,548391 RNG,111078 relacji,1364 mutacje. Polityka(club,1,1,0,0),
      club ID0/manager15 lub16; adapter fragmentu, nie pełne ABI rodzica.
      [Kontrakt i50 domen](functions/parent-event-club.md).
    - [x] K1–K50: kompozycja I+J od oryginalnego wejścia00419840 do4199FB,
      wspólny generator, guardy/alias/powtórne wejście, PC24/53/64.
      9600/0,274845 RNG,54306 relacji,2129 mutacji; refill we wszystkich6 miejscach.
      ABI do checkpointu sprawdzone; daty/lista/419AD0 nadal niewykonane.
      [Kontrakt i50 domen](functions/parent-event-combined.md).
    - [x] L1–L50: dodatni54C5B0,10 lat ×5 dni, aliasy/cold/warm/wrap;
      12800/0,432 mutacje. [Kontrakt](functions/parent-event-date.md).
    - [x] M1–M50: kompozycja przez daty/czas/listę68D0D0/68CFC0,
      9600/0,280845 RNG,4200 appendów,1800 node-allocation failures,
      2123 mutacje. Refill wszystkich8 miejsc, payload12, listy0..4 węzły,
      route1/2/4. Alokator jest adapterem WindowsHeap, a419AD0 granicą capture.
      [Kontrakt i50 domen](functions/parent-event-registered.md).
    - [x] N1–N50: rzeczywisty419AD0/77BBE0/785790,222-bajtowe3013,
      próg7500, signed argumenty, równe/różne/null targets.12800/0,500 mutacji.
      [Kontrakt](functions/parent-event-followup.md).
    - [x] O1–O50:419840 → rzeczywisty419AD0,9600/0,6654 downstream attempts,
      2373 mutacje. Auxiliary osobno, bo source alias nakłada słowa na name pointers.
      Granica786780/7863F0, bez queue delivery.
      [Kontrakt](functions/parent-event-complete.md).
    - [x] P1–P50: rzeczywiste786780/7863F0 selection;12800/0,
      kontrolowane stop ordinals1..16,1640 mutacji. Bez efektów785D40.
    - [x] Q1–Q50: real785D40/classification/copy/5FD210,16x100 existing ring,
      12800/0,10578 real writes,12071 dedup,1640 mutacji. Formatowanie pominięte
      przez rzeczywiste zerowe human flags; diagnostyka adapterem.
      [Kontrakt100 domen](functions/parent-event-distribution.md).
    - [x] R1–R50/S1–S50:419840/419AD0 → dystrybutor → wspólny existing ring,
      19200/0,21564 real writes,8649 dedup,3202 mutacje. Dwa wywołania
      zachowują message ID/counter/positions/previous;507 double-write partitions.
      [Kontrakt100 domen](functions/parent-event-delivered.md).
    - [x] T1–T50/U1–U50: real3013 new partitions,25600/0,28063 alokacji,
      29412 writes,3346 mutacji. Udany realloc adapter przenosi stare bajty;
      do16 nowych partycji w jednym distribution. Formatter niewykonany.
      [Kontrakt100 domen](functions/parent-event-growing-queue.md).
    - [x] V1–V50/W1–W50: rodzic z rosnącym ringiem,19200/0,
      26382 writes,21819 nowych partycji,3270 mutacji.858 partycji utworzonych
      w drugim wywołaniu i1890 użyć nowych partycji po pierwszym;
      kolejność allocation/start/size i wspólny message/counter zachowane.
      [Kontrakt100 domen](functions/parent-event-grown.md).
    - [ ] Formatter784100/diagnostyka,
      CRT realloc/failure; inne partycje/parent-club,
      CRT allocator/ujemne daty,
      payload-allocation failure i spięcie
      niepustego parent context AD9C6C z reakcją81; dostarczenie final
      outer reaction notification; alokacja/partycje w kompozycji BC0
      i inne typy zdarzeń z niepustym rendererem/callbackiem,
      częściowo nakładające się rekordy i szersze aliasy aktywnej81,
      ciągła integracja reakcji z kolejką/expiry i dowód live.

    Sama decyzja polityki lub gotowy payload nie jest dodanym powiadomieniem.
  - [ ] Złożenie dat/liczników/wygaśnięcia/ogólnego ogona;
    potem query/cache klubowe i uporządkowane RNG w ciągłym odświeżaniu.
  - [ ] Pełne 006C87E0/006CFE10/006CEB90 oraz przechodnie zależności,
    w tym pozostałe zimne ścieżki 0062C680 z klubem/aktywnym urazem i RNG.
  - [ ] Aliasy, uporządkowane RNG/zdarzenia, pełny powrót z akcji,
    source+198=0x10 i rzeczywisty epilog w ciągłym oracle/porcie.
  - [ ] Integracja zakończenia akcji z następnym krokiem i live.
  Dwupoziomowy spis wywołań nie jest pełną zależnością przechodnią.
  Opracować duże helpery 006C87E0/006CFE10/006CEB90 i pozostałe cele,
  aliasy źródła/innych graczy, zdarzenia oraz zwalnianie lokalnej listy.
  Potem pełny oracle → port → integracja → live. Walidatory nowych dużych
  struktur używają -o:none; wydajność zoptymalizowanej kompilacji wymaga
  osobnego sprawdzenia po zaobserwowanym koszcie LLVM EarlyCSE.
  Osobno szukać brakujących
  live z punktu 1 oraz wcześniejszego wyjścia/korekty +4000 z punktu 5.

Rezultat tej serii: szerszy, sprawdzony odcinek dispatchera i przygotowane
przejście do wykonania akcji. Nie zamyka M4 ani etapu 5. Następny cel
integracyjny to sekwencja decyzja → wykonanie → stan wejściowy następnego
kroku, zanim rozszerzymy zakres na pełny mecz.

## Ile pozostało

Nie mamy jeszcze samodzielnego silnika rozgrywającego pełny mecz ani pełnego
meczu porównanego zdarzenie po zdarzeniu z oryginałem. Większość pracy nad
właściwą symulacją akcji pozostaje przed nami. Liczba porównań małych funkcji
nie mierzy procentu gotowości całego meczu.

Mamy mocno sprawdzone fragmenty przygotowania: PRNG, pełny caller odświeżania
atrybutów, rzeczywiste migawki i jeden pełny replay wywołania na jego wejściach,
operacje taktyczne, lookup geometrii i predykat `006C3010`. Mamy również pomiary
zegara i dwóch granic okresów. Są to zależności przyszłego silnika; nie stanowią
jeszcze zintegrowanej inicjalizacji, schedulera ani przebiegu meczu.

Doszły port i 40 rzeczywistych wywołań `006C3950` oraz ograniczony podkrok
przygotowania dwóch zapytań przestrzennych dispatchera: 909 792 przypadki,
zero różnic obu wyjść i 234 zgodne rekordy formatu śladu v1. To częściowy
postęp M1/M4, bez wykonania pełnej akcji czy zamknięcia któregoś kamienia.
Szczegóły: [podkrok przestrzenny](functions/spatial-preparation.md).

Rozszerzenie `00711046..007110BA` obejmuje teraz `006CE110`: wybór cache
i trwałe zmiany wskaźników oraz pól slot/alternate-slot. Domknięto zależności
tej granicy i zaimplementowano port Odin. Oryginalny korpus: 12 288 przypadków
w PC24/53/64, identyczne powtórzenie; port: 1 044 480 porównań, 0 różnic,
246 obserwacji zmiany pól zawodników. Ślad v2: 240 zgodnych rekordów,
mutacje i brakujące dane wykrywane, v1 nadal obsługiwany. To dalszy częściowy
postęp M1/M4. Pomiar rozszerzenia w zwykłej fazie meczu Arsenal–Bolton (22.08.2001)
jest zakończony: 100 pełnych par, 8 500 porównań i ślad v2 bez różnic,
identyczne powtórzenie Odin, niezależnie potwierdzone przywrócenie breakpointów.
Zegar 62..200, pierwsza połowa; oba cache były ważne i nie zmieniały się,
bez zmian slotów. Odbudowę/unieważnienie i skutki w slotach potwierdza korpus
syntetyczny, nie ta próbka live. [Raport live](experiments/role-cache-live-01-result.json). [Analiza i raporty](functions/role-cache-step.md),
[kontrakt v2](structures/spatial-step-trace-v2.md).

Ślad zapisuje stan przed/po i zmiany netto w kolejności offsetów; nie jest
dziennikiem pojedynczych instrukcji zapisu. Wybrana granica nie czyta zegara
i nie losuje. Nie potwierdza więc wykonania gałęzi RNG, pełnej akcji, zmiany
wyniku ani zgodności całego meczu. Zewnętrzne warunki i dalszy dispatcher,
w tym zależność `006F9F90` z `006CB780`, pozostają poza portem.

Pozostałe prace ujęto w **10 kamieni milowych** poniżej. Nie są równej wielkości;
część ma już gotowe zależności. Nie jest to szacunek dziesięciu sesji, liczby
funkcji ani czasu. Rozmiar głównego dispatchera i graf jego zależności nadal
wymagają rozpoznania, więc wiarygodny termin lub procent nie są obecnie znane.

Następna seria jest rozpoczęta: `006CE310` ma oryginalny oracle i port Odin
(262 144 przypadki, 1 572 864 porównań, 0 różnic, powtórzenie i sześć mutacji).
To dodatkowa zależność M4. Analiza
`006BCBD0` ma już oracle/port w domenie udanej alokacji na prywatnej
stercie Win32 (jawny tryb CRT 0): 1 536 przypadków helpera, zgodne skalary
i pełne kopie rekordów. Arytmetyka x87: 3 146 112 kombinacji, 0 różnic.
Cały krok `007110BB` do wyjść przed `007111F9` / `00711339` ma już oracle
i port: 3 072 zgodne przypadki, identyczne powtórzenie, 1 245 rzeczywistych
wywołań RNG (474 rekurencyjne), 13 wykrywanych mutacji. Ślad v3 obejmuje
pełną ramkę, listy i stan losowań: 144 zgodne rekordy, zachowana obsługa
v1/v2 i regresja wcześniejszych fragmentów. Tryb 4 wychodzi wcześniej bez
zapisu +29; pozostałe ścieżki obejmują zapis obliczonego słowa.
To częściowy postęp M1/M4, nadal bez pełnej akcji czy zamknięcia kamienia.
**Przechwyt i replay nowej granicy w meczu pozostają otwarte.**
Gotowy tracer przeszedł kontrolowany test na oryginalnym kodzie: 64 pary,
34 losowania (14 rekurencyjnych), 66 dopisanych kopii, 0 różnic względem
oracle i replay Odin. To przygotowanie narzędzia M1, bez nowego pokrycia live.
Poprzedni proces meczu zakończył się; ponownie uruchomiona izolowana kopia
wymaga przygotowania fazy meczu (obecnie narzędzie UI nie wiąże okna Wine).
[Przechwyt i ograniczenia](structures/decision-step-acquisition.md).
[Bieżąca analiza](functions/decision-continuation.md),
[format v3](structures/decision-step-trace-v3.md),
[raport kroku](experiments/decision-step-result.json).

Dalsza zależność M4 `006CC070` (korytarz komórek, rzeczywisty tryb 2
`006CD3D0`) ma pełny oracle i port: 839 808 przypadków, 0 różnic,
identyczne powtórzenie, pięć wykrywanych mutacji. To kolejny mały helper;
`006C6A30` z 24 bezpośrednimi zależnościami i dziewięcioma miejscami RNG
pozostaje do domknięcia. Nie zamyka to M4 ani otwartego pomiaru live.
[Analiza](functions/corridor-choice.md), [raport](experiments/corridor-result.json).

Dodatkowo domknięto pięć predykatów pozycji (459 008 porównań, 0 różnic)
i lookup 64-bitowych flag `007163C0 -> 005B5270` (16 384 przypadki,
32 768 porównań dword, 0 różnic). Odtwarzane są obie części EDX:EAX,
nie tylko wynik pokazany przez dekompilator. Porty relacji zostają użyte
ponownie; pełny graf i oracle `006C6A30` nadal otwarte.
[Stan zależności](functions/choice-dependencies.md).

Domknięto również `006CBC00 -> 006CD330 mode 2` (839 808 zgodnych
przypadków) oraz pełną `006F9F90` w jawnej domenie wejść: 98 304 przypadki,
0 różnic, 22 710 rzeczywistych losowań i 283 wejścia zależne od PC.
Port zachowuje próg x87, signed licznik i warunkowo niezmieniany wynik bajtowy.
Wybrane słowo tabeli kąta jest przechwytywanym wejściem; nie odtworzono jej
inicjalizacji ani całego wyboru kandydata. [Analiza](functions/angle-gate.md).
To kolejne zależności M4, bez zamknięcia M4 ani pomiaru live.

Łańcuch `006CB780 -> 006FA1E0 / 006F4650` ma już oryginalny oracle i port:
98 304 konfiguracje, 294 912 wyników i 196 608 porównań rzeczywistego progu/tagu,
0 różnic; powtórzenie identyczne, siedem mutacji wykrytych. Zachowano AL=0/1/2,
ścisłe/nieścisłe nierówności i pełne słowo taktyczne. Regresja całej bramki kąta
przeszła po wydzieleniu współdzielonego porównania.
[Analiza](functions/goal-predicate.md). Pełny wybór i live nadal otwarte.

Kolejne gotowe zależności M4: `006CBAD0`/`006BD5B0` (55 296 konfiguracji,
110 592 porównania, 0 różnic) i `006E1CD0` (20 480 przypadków, 0 różnic).
Zachowano dokładną kolumnę/kierunek, zero zamiast dodatniości licznika,
pełne słowo taktyczne oraz tożsamość null w lookupie. Powtórzenia identyczne,
mutacje wykrywane. [Predykaty](functions/forward-guards.md),
[lookup](functions/record-lookup.md). Duże zależności, pełny caller i live
pozostają otwarte.

Domknięto również `00713E90` i jego lookup kąta: 196 608 przypadków,
0 różnic dla zwrotu, zapisu short i obserwowanego progu/delty;
17 552 wejścia rozróżniają precyzje x87. [Kontrakt](functions/action-direction.md).
To nadal zależność M4, bez zamknięcia pełnego wyboru lub live.

Większy helper `006BCE80` ma już pełny oracle i port dla literalnych flag 0
używanych przez `006C6A30`: 12 288 przypadków, 0 różnic, 8 256 rzeczywistych
losowań i 80 538 porównanych ocen f80. 81 wejść zmienia wybraną komórkę
w zależności od PC; port zachowuje te różnice, remisy i zapis best jako f32.
Powtórzenie identyczne, 14 mutacji wykrytych. [Analiza](functions/neighbor-choice.md).
To dalsza zależność M4; pełny caller i live pozostają otwarte.

Domknięto osiągalny fragment potęgowania `006C76A1..006C76BD`:
180 konfiguracji PC24/53/64, flagi CRT, głębokości stosu i sticky precision,
0 różnic dla końcowego wyniku 2700/800/100. Obejmuje oryginalne
`00945FF0`, mnożenie przez 100 i `__ftol`; nie jest ogólnym portem pow.
[Kontrakt](functions/choice-power.md), [raport](experiments/choice-power-result.json).
Rodzina `00897DC0` została domknięta w domenie opisanej poniżej; pełny wybór i live pozostają otwarte.

Rodzina `00897DC0` ma teraz oracle i port w jawnej domenie poprawnych
rekordów: 12 288 konfiguracji / 36 864 porównania, 0 różnic. Obejmuje
wyznaczenie indeksu, rzeczywiste przejścia do rekordów nadrzędnych i oba
helpery dostępności. [Kontrakt i ograniczenia](functions/external-lookup.md).
Pełny graf/stany callera `006C6A30`, jego oracle/port oraz live pozostają otwarte.

Statyczny audyt całego `006C6A30` potwierdza bajty 2 093 instrukcji,
spójny stos przez pełny CFG, 89 CALL do 24 funkcji oraz dokładne wyjścia.
Pozostały 24 callerowe konwersje `__ftol`, akwizycja całego stanu i zmiennej
długości śladu RNG, pełny oracle/port oraz live.
[Kontrakt i kolejna seria](functions/choice-caller-audit.md).

Działa pierwsza akwizycja **kompletnego** wywołania `006C6A30`: 162 przypadki,
0 różnic bazowy/obserwowany i identyczne powtórzenie, 21 wyborów kandydata.
Odin odtwarza 1 722 zdarzenia RNG i sprawdza 2 529 konwersji; nie odtwarza
jeszcze pełnej punktacji ani wyboru. W nowszej serii poniżej domknięto pokrycie miejsc RNG/`ftol`; dodatkowe
ścieżki, pełny port oraz live pozostają otwarte.
[Format, wynik i luki](structures/choice-caller-acquisition.md).

Rozszerzona akwizycja ma 492 przypadki i obejmuje wszystkie bezpośrednie
miejsca RNG oraz wszystkie 24 `__ftol`: 31 800 losowań, 42 609 konwersji,
0 różnic bazowy/obserwowany. Port końcowej redukcji zgadza się dla 3 969
propozycji, w tym 522 remisów i do sześciu zmian zwycięzcy w wywołaniu.
Punkty nadal pochodzą z oryginału; pełny port punktacji/callera i live są otwarte.
[Format CCH2 i zakres dowodu](structures/choice-caller-acquisition.md).

Pełny caller obejmuje już wygenerowane rekordy: 588 przypadków,
0 różnic bazowy/obserwowany; 12 672 rzeczywiste zapytania odtworzone przez
port Odin, w tym 3 654 w nowej serii. Potwierdzono przejścia do rodziców,
oba helpery dostępności i atrybut właściciela 399/400; 16 mutacji wykrytych.
[Format CCH3 i domena](structures/choice-caller-acquisition.md). Nadal otwarte:
pełna domena stanu, samodzielna punktacja w Odin, integracja i live.

Pierwszy blok punktacji `006C6A30` jest już obliczany samodzielnie w Odin:
najbliższy przeciwnik, taktyka, pozycja i dwie sekwencje x87. Wszystkie
6 270 punktów kontrolnych w 588 wywołaniach są zgodne. Szerszy oracle:
62 784 przypadki / 251 136 porównań, 0 różnic; 3 702 zestawy wejść
dają wynik całkowity zależny od precyzji. [Kontrakt](functions/choice-initial.md).
- [x] Korekty gola/taktyki `006C6EF0..006C6FC6`: Odin samodzielnie wywołuje
  predykat kandydata i używa bitu 32 flag zawodnika źródłowego. 6 300 punktów
  kontrolnych w 660 wywołaniach, 0 różnic; wszystkie sześć kombinacji gola/flagi
  oraz pominięcie korekty. Bazowy i obserwowany oryginał zgodne, powtórzenie
  identyczne, 24 mutacje wykryte. [Kontrakt](functions/choice-goal-adjust.md),
  [raport](experiments/choice-caller-acquisition-result.json). Format CCH5.
- [x] Obliczyć korekty kontekstu managera przed sąsiadem i akcjami; ukończone w kolejnej serii poniżej.

Dalsza punktacja i samodzielne generowanie propozycji, pełny stan, integracja
oraz live nadal pozostają otwarte.


## Seria: kontekst managera i dalsza punktacja `006C6A30`

- [x] 1. Ustalić granice `006C6FC6..006C711A`, kolejność zapytań i tożsamości rekordów; sprawdzić bajty i stałe w EXE.
- [x] 2. Przenieść sekwencję x87 pola `+F1` (`006C70F7..006C711A`) i porównać surowe f80 oraz wynik `ftol` z oryginałem dla PC24/53/64.
  Wynik punktów 1–2: 110 instrukcji / 340 bajtów zgodnych z EXE; 12 288
  przypadków / 24 576 porównań numerycznych, 0 różnic, cztery mutacje wykryte.
  [Kontrakt](functions/choice-manager-context.md),
  [raport](experiments/choice-manager-numeric-result.json).
- [x] 3. Złożyć korekty managera z rzeczywistym portem lookupu i wyszukiwaniem rekordów składu; obliczać punkty od wejścia, bez wyników helperów z korpusu.
  Złożony port i punkt kontrolny `006C711A`: 6 300 zgodnych wyników w 660
  wywołaniach; ścieżki z 1/2/3 zapytaniami: 27/6 096/177. Powtórzenie identyczne,
  30 mutacji wykrytych, także wejściowego słowa kontekstu i aktywności
  pierwszego dopasowania. [Kontrakt](functions/choice-manager-context.md).
- [x] 4. Rozszerzyć istniejący punkt kontrolny w pełnym callerze o celowane gałęzie null/duplikatów, nieaktywne pierwsze dopasowanie i różne strony źródła/kandydata. 96 nowych wywołań obejmuje 16 kombinacji wariantu i relacji stron, każda po sześć wyników; porównany dokładny indeks pierwszego dopasowania z oryginału. Pełny korpus: 756 wywołań / 6 396 punktów kontrolnych, 0 różnic; 34 mutacje wykryte. Format CCH7. [Macierz i ograniczenia](functions/choice-manager-context.md#targeted-full-caller-identity-coverage-cch7).
- [x] 5. Przenieść blok korekt pozycji/atrybutów i priorytetów taktyki `006C711A..006C723B`: predykat pola karnego, dwie sekwencje x87, pozycja źródła i maski. 6 540 punktów kontrolnych w 900 wywołaniach, 0 różnic; 24 kombinacje maski/pozycji źródła, 41 mutacji wykrytych. Dwa z 12 nowych zestawów atrybutów mają wynik całkowity zależny od PC. [Kontrakt i zakres](functions/choice-position-adjust.md). Format CCH8.
- [x] 5b. Przenieść bramkę `006C723B..006C72C4`: signed-byte iloczyn ×38, próg x87 z oryginalnym double 0.1, niezależny bound i rzeczywisty RNG oraz warunek wejścia do sąsiada. 6 684 punktów kontrolnych w 1 044 wywołaniach, 0 różnic; 24 kombinacje atrybutów/taktyki, 48 mutacji wykrytych. Losowanie nadpisuje slot iloczynu przed FCOMP; porównywany jest draw <= threshold. [Kontrakt i niepokryte warunki](functions/choice-attribute-gate.md). Format CCH9.
- [x] 5c. Złożyć istniejący port sąsiada `006BCE80` z callerem do `006C740D`: wspólny PRNG, samodzielny wynik/współrzędne, clamp, dystans i korekta jakości. 6 780 punktów kontrolnych w 1 140 wywołaniach, 0 różnic, 56 mutacji wykrytych; 16 celowanych wzorców × obie strony × PC24/53/64. Przechwycone wyniki helpera nie są wejściem portu. [Kontrakt i zakres](functions/choice-neighbor-step.md). Format CCHA.
- [x] 5d. Przenieść `006C740D..006C75DD`: zawijany wskaźnik bajtowy, dwa warunkowe RNG, selector 54, korekta jakości i geometria celu. 6 972 punktów kontrolnych w 1 332 wywołaniach, 0 różnic; 32 wzorce × obie strony × PC, wszystkie cztery kolejności losowań, 64 mutacje wykryte. Format CCHB. [Kontrakt i zakres](functions/choice-lane-adjust.md).
- [x] 5e. Przenieść ważony licznik przeciwników i korektę `006C75DD..006C76C6`: exact word 1, dystans 0/+3 i <=1.5/+1, liniowa korekta oraz złożony bonus 2700/800/100. 7 116 punktów kontrolnych w 1 476 wywołaniach, 0 różnic, 70 mutacji wykrytych; 24 celowane wzorce obejmują licznik 60 i obie blokady bonusu. Format CCHC. [Kontrakt i zakres](functions/choice-density-adjust.md).
- [x] 5f. Złożyć kierunek akcji źródła `00713E90` i karę RNG `006C76C6..006C771E`: samodzielne argumenty/kierunek/short, rzeczywiste rekordy źródła i wspólny RNG. 7 212 punktów kontrolnych w 1 572 wywołaniach, 0 różnic; 16 wzorców obejmuje stany 128/255, zerowe short i podpisane granice RNG. 81 mutacji wykrytych, CCHD. [Kontrakt i zakres](functions/choice-action-adjust.md).
- [x] 5g. Przenieść oceny selectorów 52/55 `006C771E..006C77FF`: oryginalna pozycja kandydata przy dystansie do bramki, próg źródło–cel <3, licznik i kolejność x87. 7 356 punktów kontrolnych w 1 716 wywołaniach, 0 różnic; 24 wzorce, 10 fixture’ów z całkowitym wynikiem zależnym od PC, 88 mutacji wykrytych. Format CCHE. [Kontrakt i zakres](functions/choice-selector-adjust.md).
- [x] 5h. Przenieść korekty presji/kontekstu `006C77FF..006C78E9`: priorytet dystansu przeciwnika i pola karnego, trzy współczynniki, dwie konwersje x87 oraz ruch celu. 7 644 punkty kontrolne w 2 004 wywołaniach, 0 różnic; 48 wzorców × obie strony × PC24/53/64, 97 mutacji wykrytych. Format CCHF. [Kontrakt i zakres](functions/choice-pressure-adjust.md).
- [x] 5i. Przenieść gałąź taktyki exact word 1 `006C78E9..006C79D5`: rzeczywiste predykaty źródła, RNG `006C7909`, odrzucenie, x87 i trzy korekty kontekstu. 7 932 punkty kontrolne w 2 292 wywołaniach, 0 różnic; 48 wzorców × obie strony × PC, 12 przejść po rzeczywistym draw=0, 111 mutacji wykrytych. Format CCHG. [Kontrakt i zakres](functions/choice-tactic-one.md).
- [x] 5j. Przenieść `006C79D5..006C7AAA`: taktyka źródła i pola karne źródła/celu, dwie konwersje x87 oraz wcześniejsze odrzucenie. 2 676 wywołań / 8 316 punktów kontrolnych, 0 różnic; 64 nowe wzorce, 121 mutacji wykrytych. CCHH. [Kontrakt](functions/choice-source-box.md).
- [x] 5k. Przenieść `006C7AAA..006C7C54`: rzeczywisty predykat, dwie oceny, bit 34 i flagi kierunków. 2 964 wywołania / 8 604 punkty kontrolne, 0 różnic; 48 nowych wzorców, 16 celowanych mutacji wykrytych (filtrowany zestaw). CCHI. [Kontrakt](functions/choice-cross-adjust.md).
- [x] 5l. Przenieść `006C7C54..006C7FA1`: pozycje, zapisy f32, cofnięcie, licznik, linia i cztery konwersje. 2 964 wywołania / 8 136 końcowych punktów, 0 różnic, 11 celowanych mutacji. CCHJ. [Kontrakt](functions/choice-route-adjust.md).
- [x] 5m. Przenieść `006C7FA1..006C8257`: korekty bliskości, oba rzeczywiste helpery wolnej drogi, podpisana aktywność i cztery konwersje. 2 964 wywołania / 8 136 punktów, 0 różnic, 10 celowanych mutacji. CCHK. [Kontrakt](functions/choice-near-adjust.md).
- [x] 5n. Domknąć `006C8257..006C86E9`: końcowe RNG, relacje rekordów, wybór akcji i propozycje. [Pełny port](functions/choice-caller-port.md).
- [x] 6. Złożyć samodzielne oceny i propozycje: 3 492 wywołania / 9 132 punkty kandydatów, 0 różnic, 162 rodzaje mutacji / 270 prób wykrytych. Jawne ograniczenia w kontrakcie pełnego portu.
- [x] 7. Zintegrować dispatcher `007110BB..00711370`: 432 przypadki, 4 044 zdarzenia RNG, 90 dopisanych rekordów, 0 różnic, 13 mutacji wykrytych. [Kontrakt](functions/decision-choice-followup.md).
- [x] 8. Domknąć live pełnego `006C6A30`: sześć wywołań z meczu Arsenal–Barnsley, czterech zwycięzców, dziesięć propozycji, 107 RNG, 0 różnic; 13 rodzajów mutacji wykrytych, 20 instrukcji przywróconych. Osobny wcześniejszy krok dispatchera: 32 wywołania / 0 różnic. [Dowód i granice](functions/choice-live-20261020.md).
- [x] 9. Rozpoznać gałąź od `00711370`: audyt 71 instrukcji / 210 bajtów, samodzielny port do `00711442`, 27 648 przypadków, 0 różnic, 10 mutacji wykrytych. Dalsza granica `007116A7` i zależność `00700BD0` opisane w [kontrakcie](functions/decision-tactic-gate.md).
- [x] 10. Połączyć bramkę taktyki z ciągłym oracle `007110BB..00711442`: 432 przypadki, 3981 RNG (288 bramki), 21 korekt, 0 różnic, 14 mutacji wykrytych. [Kontrakt](functions/decision-choice-tactic.md).
- [x] 11. Przenieść ocenę `00711442..007116A7` i pełny helper strzału `00700BD0`: helper 10 608 przypadków / 72 309 RNG, integracja 432 przypadki / 3699 RNG i 93 strzały; 0 różnic, 20 mutacji integracji wykrytych. [Kontrakt](functions/decision-action-score.md).
- [x] 12. Rzeczywisty trace/replay `007110BB..007116A7`: 38 przebiegów, 865 RNG, dwa strzały i dwie zmiany `+39`, zero różnic. Cache porównane, w próbce bez zmian; 77 instrukcji przywróconych. [Pomiar i ograniczenia](functions/decision-full-live-20261020.md).
- [x] 13. Rozpoznać gałąź od `007116A7`: następny zamknięty blok `007116A7..00711761`, 55 instrukcji / 186 bajtów, rola źródła, jedno RNG i potencjalny zapis `source+100`; bajty i granice skoków zgodne z EXE. [Kontrakt](functions/decision-score-margin.md).
- [x] 14. Port `007116A7..00711761`: 27 648 przypadków / 10 368 RNG, signed granice i zawijanie `+100` zgodne; 11 mutacji. Ciągły oracle do `00711761`: 432 przypadki / 4155 RNG / 93 strzały, zero różnic, identyczne powtórzenie, 25 mutacji. [Kontrakt i dowody](functions/decision-score-margin.md).
- [x] 15. Rozpoznać `00711761..007118EA`: 98 instrukcji / 393 bajty, wszystkie bajty, pięć skoków i osiem stałych zgodne z EXE; power→double, sześć __ftol i trzy RNG opisane w [kontrakcie](functions/decision-distance-adjust.md).
- [x] 16. Live do `00711761`: 32 przebiegi / 673 RNG / dwa strzały, zero różnic; jedna korekta nowego bloku, `+100` zachowane, 78 instrukcji przywróconych. Nowy RNG nie wystąpił live; kontrolowany tracer ma trzy takie losowania i dwie zmiany `+100`. [Dowód i granice](functions/decision-margin-live-20261021.md).
- [x] 17. Numeryka i port `00711761..007118EA`: 198 przypadków power→double oraz 12 288 przypadków całego bloku / 6120 RNG, zero różnic. Ciągły oracle do `007118EA`: 432 przypadki / 4656 RNG / 78 strzałów, 33 mutacje wykryte. EAX z __ftol zachowuje dolne 32 bity wyniku i64. [Kontrakt i dowody](functions/decision-distance-adjust.md).
- [x] 18. Rzeczywista gałąź `match+1AB+side == 5`: ÍBV–Newcastle sześć wywołań / 150 RNG i Lazio–Vardar 32 / 1144 RNG, razem 38 rzeczywistych losowań `00711714`. W Lazio dwie dekrementacje `source+100`: 3→2 i 2→1 po wyniku RNG=0. Zero różnic, identyczny replay, cleanup 81/81 obu serii. [Dowód i ograniczenia](functions/decision-margin-active-20261021.md).
- [x] 19. Kontrakt `007118EA..00711A87`: 121 instrukcji / 413 bajtów, pięć wywołań, zwykłe wyjście ESP+0 i wcześniejsze `007139CB` z ESP−4. Helper `006D42A0` (52 instrukcje / 129 bajtów) rozpoznany, `00600A50` pozostaje zależnością do domknięcia. Arytmetyka zegara zgodna dla 65 536 signed words. [Kontrakt](functions/decision-late-gate.md).
- [ ] 20. Rozszerzyć rzeczywisty trace/replay do `007118EA`, z nowymi trzema RNG, zapisanym double i zmianami oceny. Rejestrator i replay gotowe: kontrolowane 6 wywołań / 102 RNG, 13 losowań nowych miejsc, 3 power, 5 korekt nakładania, zero różnic. Live ÍBV–Newcastle: 32 wywołania / 853 RNG / cztery strzały, zero różnic; cleanup 81/81. **Pozostaje live aktywnych nowych korekt**: w próbce brak nowych RNG, power i nakładania. [Pomiar i luka pokrycia](functions/decision-distance-live-20261021.md).

Każdy punkt zamykamy kodem lub kontraktem, raportem i zakresem dowodu.
Integracja do `007116A7` jest sprawdzona na syntetycznych wejściach i w 38 rzeczywistych przebiegach live. Rozszerzenie do `00711761` ma też 32 zgodne wywołania live, z jawną luką pokrycia gałęzi nowego RNG. Cały dispatcher i etap 5 pozostają otwarte.

## Zlecona kolejność 1 → 2 → 3 → 4

1. [x] Dokończyć korekty za `006C79D5`, końcowe relacje i akcje.
2. [x] Złożyć pełny caller z surowych wejść, bez przechwyconych ocen.
3. [x] Porównać wybór, wyjścia, zapisy i RNG; pełny zestaw mutacji zakończony.
4. [x] Zintegrować wybór z dispatcherem do `00711370` i porównać z rzeczywistym kodem oryginału.

Następne: aktywne korekty dystansu live (punkt 20), zależność `00600A50` i port od `007118EA`, zgodnie z najbliższą serią powyżej. Punkt 18 i analiza statyczna punktu 19 są ukończone. Cały dispatcher i etap 5 pozostają otwarte.

## Kamienie milowe i warunki odbioru

### M1. Powtarzalny scenariusz i porównywarka śladu

- [ ] Utrwalić scenariusze referencyjne: hash EXE i danych, stan początkowy,
  taktyki, składy, pełny stan PRNG oraz polecenia użytkownika z kolejnością
  zastosowania. Zweryfikować powtarzalność kontrolowanego zakresu oryginału.
- [ ] Zdefiniować format śladu i porównywarkę pierwszej rozbieżności: numer
  kroku, czas symulacji, zdarzenie, zmienione pola, wywołania PRNG i stan po kroku.
  Każdy odczyt/zapis potrzebny do replayu ma mieć źródło; brak danych jest błędem,
  a nie domyślnym zerem. Rozszerzać ślad wraz z mapowaniem kolejnych ścieżek.

Odbiór: dwa powtórzenia kontrolowanej sekwencji dają ten sam ślad; celowa zmiana
zdarzenia, pola lub stanu PRNG zostaje wskazana w pierwszym różniącym się kroku.
Dotychczasowe tracery obejmują wybrane funkcje, nie pełny przebieg spotkania.
Częściowy wynik: wersjonowane v1/v2 i porównywarka pierwszej różnicy działają
dla dwóch ograniczonych granic. Powtarzalność oracle i replayu Odin jest
sprawdzona; nie zastępuje to powtórzenia pełnej sekwencji meczu.

### M2. Kompletny stan wejściowy i inicjalizacja bez GUI

- [ ] Złożyć model meczu i adapter rzeczywistych wejść: zawodnicy obu stron,
  role i pozycje, atrybuty, taktyki, kontekst rozgrywek oraz wszystkie pozostałe
  zależności ujawnione przez używane ścieżki inicjalizacji.
- [ ] Połączyć gotowe odświeżanie z inicjalizacją; porównać stan przed pierwszą
  akcją i zużycie PRNG z oryginałem. Nie utożsamiać migawki meczu z portem jego
  tworzenia; jawnie wskazać, które dane są wejściem scenariusza.

Odbiór: program konsolowy z tych samych wejść tworzy zgodny stan startowy;
nie wymaga interakcji z oknem gry, żeby uruchomić własną symulację.

### M3. Zegar, kolejka zdarzeń i przejścia okresów

- [ ] Odtworzyć sterowanie pętlą `006B98C0`, kolejność aktualizacji, kolejki,
  doliczony czas i zależności od pauzy/poleceń. Oddzielić czas symulacji od czasu
  rzeczywistego. Domknąć istotne zapisy przez aliasy, nie tylko bezpośrednie.
- [ ] Zaimplementować i porównać przejścia okresów `006BD930`: wznowienie,
  przerwa, regulaminowy koniec oraz warunkowe przejścia do dogrywki/karnych.
  Zaobserwowane dotąd dwa przejścia nie pokrywają wszystkich tych gałęzi.

Odbiór: zgodna kolejność kroków i zmian stanu na zapisanych scenariuszach;
11 jednostek/min i zgodność samych progów nie wystarczają.

### M4. Wybór akcji, pozycje i posiadanie

- [ ] Uzupełnić graf `006B98C0 → 007103E0 → 007109F0`, stany dispatchera,
  selektory zawodników/celów, ruch i przejęcia posiadania. Zależności mapować
  według instrukcji i wywołań; znaczeń akcji nie wyprowadzać tylko z nazw.
- [ ] Portować małymi fragmentami z pełnymi wejściami, zmianami stanu i PRNG.
  `006F09B0`, `006C3010` i `006C3950` mają już porty i osobną walidację.
  Gotowe jest też przygotowanie przestrzenne oraz rozszerzenie przez `006CE110`
  ze skutkami cache/slot; ich raporty nie zamykają całego M4.
  Bieżąca ciągła granica portu: `007110BB..00711A87` oraz wcześniejsze
  wyjście przed `007139CB` (ESP−4, argument 1), bez wykonania dalszej akcji.
  Najbliżej pozostają rozszerzenie tracera i aktywne live nowego bloku,
  osobno otwarte live korekt dystansu. Szczegóły w najbliższej serii.

Odbiór: spójna sekwencja wyboru i wykonania akcji, porównana z oryginałem;
nie tylko izolowane wyniki predykatów.

### M5. Otwarta gra i wynik akcji

- [ ] Odtworzyć podania, przyjęcia/prowadzenie, pojedynki i odbiory oraz ich
  wpływ na pozycje, posiadanie i kolejkę następnych zdarzeń.
- [ ] Odtworzyć strzały, interwencje bramkarza, bramki i wznowienia po nich.
  Porównać decyzje, wszystkie istotne skutki i kolejność losowań.

Odbiór: zapisane ciągi akcji dają te same zdarzenia i stan, w tym zmianę wyniku;
identyczny końcowy wynik przy innym przebiegu nie zamyka tego punktu.

### M6. Stałe fragmenty, przepisy i zdarzenia szczególne

- [ ] Odtworzyć auty, rożne, wolne, karne w meczu oraz pozostałe ujawnione
  rozstrzygnięcia przepisów, np. spalone; ustalić ich rzeczywistą kolejność.
- [ ] Odtworzyć faule, kartki, wykluczenia i kontuzje. Osobno pokryć logikę
  dogrywki i serii karnych, gdy scenariusz ją uruchamia.

Odbiór: przypadki oryginału dla każdej zaimplementowanej ścieżki, w tym skutki
dla składu i wznowienia. Widok kartki lub karnych w GUI nie jest walidacją portu.

### M7. Stan zawodników podczas meczu

- [ ] Połączyć zmiany zawodników i pozycji z właściwym momentem zastosowania,
  odświeżaniem atrybutów i ograniczeniami zmian/wykluczeń.
- [ ] Odtworzyć zmęczenie, kondycję, oceny oraz istotne modyfikatory w trakcie
  gry i ich wpływ na kolejne akcje; rzeczywiste zależności ustalić w analizie.

Odbiór: zgodne stany przed/po poleceniu i późniejszy przebieg, nie wyłącznie
zgodny caller odświeżania na osobnym zestawie danych.

### M8. Zakończenie meczu i stan przekazywany dalej

- [ ] Odtworzyć końcowe statystyki, wynik, oceny i aktualizacje zawodników oraz
  rekordów meczu, które wykonuje zakończenie spotkania.
- [ ] Wyznaczyć granicę między zakończeniem meczu a aktualizacją dnia z etapu 6;
  opisać kolejność i interfejs przekazania danych.

Odbiór: zgodny końcowy stan meczu i jego bezpośrednie skutki na scenariuszach;
pełny trening, transfery, finanse czy symulacja ligi nie są dopisywane do etapu 5.

### M9. Zintegrowany silnik bez GUI i rozdzielenie prezentacji

- [x] Złożyć inicjalizację, kroki, polecenia i zakończenie w jeden program Odin
  uruchamiający pełny mecz konsolowo; usunąć zależność wyniku od GUI/raylib.
- [x] Ustalić wpływ komentarza/dźwięku/prezentacji na PRNG oryginału. Zachować
  losowania wpływające na zgodność nawet przy braku prezentacji, zamiast
  zakładać, że można je pominąć lub przenieść do innego strumienia.

Odbiór: powtarzalny własny pełny mecz z tych samych wejść i PRNG, z wyjściem
w postaci śladu i stanu. Brak GUI nie może zmieniać wymaganej kolejności RNG.

### M10. Końcowa bramka zgodności etapu 5

- [x] Porównać co najmniej dwa jawnie wybrane pełne mecze z oryginałem,
  na poziomie kolejności zdarzeń, istotnych zmian stanu i PRNG. W zestawie
  mają wystąpić bramki i zwykły koniec spotkania; dodatkowe zdarzenia szczególne
  pokryć scenariuszami celowanymi. To minimalny zestaw odbiorczy, nie dowód
  zgodności wszystkich możliwych meczów.
- [x] Wyjaśnić i usunąć każdą pierwszą rozbieżność przed rozszerzeniem zakresu.
  Zapisać manifest scenariuszy, wyniki regresji oraz jawną listę niepokrytych
  warunków. Przegląd tej listy ma poprzedzać oznaczenie etapu jako zamkniętego.

Odbiór: silnik bez GUI oraz zgodne wybrane pełne ślady, zgodnie z bramką planu
([G5-STAGE5-M10-2026-11-24.md](G5-STAGE5-M10-2026-11-24.md),
[stage5-m10-result.json](experiments/stage5-m10-result.json)).
Testy statystyczne są dodatkiem; miliony zgodnych wyników pojedynczych funkcji
ani zgodny końcowy wynik meczu nie zastępują tej bramki.

## Najbliższy krok i zasady postępu

Kontynuować od granicy0070FC7B przed006CD770 po przejęciu piłki, połączyć
apply/phase przez selekcję dispatchera i rozszerzać ślady całego kroku meczu.
Filtry, replay, wymagane rodziny rekurencyjne, ciągły cleanup i pomiar pełnego
kierunku są opisane w najnowszej serii powyżej. Helper kierunku006E9820 ma
pełny port w opisanej domenie, a obie tablice callera i argument0 mają
niezależne porównania. Granice kolejnych helperów oraz wąskie pokrycie aktywnego
kierunku w replay pozostają jawne w bieżącej serii i jej kontrakcie.
Starsze sekcje dokumentują historyczne etapy, nie bieżącą listę braków.
Prace nad M1–M9 będą się częściowo przeplatać; numeracja określa rezultaty,
a nie obowiązek ukończenia wszystkich funkcji jednego obszaru przed kolejnym.
Każdy zamknięty punkt musi wskazywać kod, raport i niepokryty zakres.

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
