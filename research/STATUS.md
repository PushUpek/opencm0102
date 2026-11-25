# STATUS — 2026-11-25

## Pełna piramida angielska (92 kluby / 4 ligi), silnik 1:1 w Match Day, CMSV v3, głębia kariery i standalone app (2026-11-25)

Domknięcie pełnego, niezależnego od `build/` wydania desktopowego **OpenCM 01/02** z pełnym pokryciem testami bez wycieków pamięci (`mem.Tracking_Allocator`):

- **4-szczeblowa piramida angielska + Liga Mistrzów (`src/sim/season/multi_league.odin`):**
  **English Premier Division** (20 klubów), **First Division** (24), **Second Division** (24) i **Third Division** (24) — łącznie **92 realne kluby z `game/Data/`** z automatycznymi awansami i spadkami (3 w dół / 3 w górę na wszystkich 3 granicach dywizji) oraz **European Champions Cup** (top 4 z Premier + 12 topowych klubów z Hiszpanii, Włoch, Niemiec i Francji). Checki: `stage7_multi_league`, `stage7_english_pyramid` (2 sezony, `4 072` mecze ligowe, `0` wycieków).
- **Przepięcie pełnego silnika meczowego 1:1 (`src/sim/season/full_match_engine.odin`):**
  `Match Day` napędzany bezpośrednio przez pętlę `006B6BD0` (`src/sim/match`), z **boiskiem 2D na żywo (siatka 9×12, 22 zawodników, ruch piłki)**, wstrzykiwaniem taktyki i zmian w locie do 1 MiB areny oraz pełnym przebiegiem 90 minut na dowolnych seedach sezonowych (`fallbacks = 0`). Check: `stage7_full_match_engine` (`783/783` rootów kanonicznych `1-0` + 5 pełnych meczów sezonowych, `3 805` rootów, `0` fallbacków).
- **Pełna niezależność od artefaktów `build/` (`src/sim/random/table_loader.odin`, `src/sim/season/engine_seed.cmes`):**
  Tablica PRNG (51 000 wpisów) czytana bezpośrednio z `game/cm0102.exe` (`0x6A2454`, z deterministycznym fallbackiem `builtin-lcg`), a skompresowany szablon silnika wbudowany w binarkę (`#load("engine_seed.cmes")`, `deflate.inflate_zlib`). Check: `stage7_standalone_engine` (`build_deps=0`, `0` wycieków).
- **Głębia kariery + `CMSV v3` (`src/sim/season/career_depth.odin`, `src/sim/save/multi_save.odin`):**
  Manager **Inbox / News**, **Board Confidence** (oczekiwania zarządu, trofea, oferty pracy), **przedłużanie kontraktów**, darmowe transfery **Bosman (£0)**, skauting po wszystkich 4 dywizjach (**Wonderkids ≤21**), oraz kompletny zapis `CMSV v3` z sumą FNV-1a. Checki: `stage7_multi_save_v3`, `stage7_career_depth`.
- **UI, `New Game`, `OpenCM0102.app` i równoległy audyt (`src/app/main.odin`, `Makefile`, `tools/audit/run_checks.py`):**
  Ekran startowy **New Game** (wybór dowolnego z 92 klubów), przewijanie list kółkiem myszy, target `make bundle` → `build/OpenCM0102.app`, zrównoleglony `run_checks.py` z content-addressed cache (`#load`-aware, pełny audyt ~45 s przy ciepłym cache).
- **Weryfikacja:** **14/14** pakietów Odin PASS (`0` ostrzeżeń, `0` importów `raylib` w `src/sim/` i `src/legacy/`), pełny audyt **592 PASS / 7 KNOWN-RED / 0 FAIL**.

## Systemy świata i kariery: finanse, transfery, rozwój/regeny, FA Cup, CMSV v2 (2026-11-24)

Rozszerzenie bez-GUI silnika sezonu (`src/sim/season/`) i aplikacji `raylib`
(`src/app/main.odin`) o pełną pętlę kariery:

- **Finanse i rynek transferowy** (`src/sim/season/economy.odin`): budżety
  transferowe, salda klubów, wyceny i tygodniówki piłkarzy, poniedziałkowe
  rozliczenie płac i wpływy z biletów za mecze domowe, negocjacje transferowe
  (`attempt_transfer` z walidacją budżetu, minimalnej kadry ≥16 i ceny) oraz
  okresowe transfery AI.
- **Rozwój, starzenie się, emerytury i regeny** (`src/sim/season/development.odin`):
  realny wiek z `dob` (`staff.dat`), wzrost CA u młodych (≤24) w stronę potencjału,
  spadek u weteranów (≥32), emerytury (≥35) i generowanie 16–18-letnich regenów.
- **FA Cup** (`src/sim/season/cup.odin`): 5-rundowy puchar dla 20 drużyn Premier
  Division (19 meczów/sezon) z dogrywką i serią rzutów karnych na PRNG CM 01/02.
- **Zapis `CMSV v2`** (`src/sim/save/save.odin`): pełna serializacja stanu
  kariery (finanse, transfery, FA Cup, wiek/emerytury/regeny) z sumą FNV-1a.
- **UI `raylib`** (`src/app/main.odin`, `make app` → `build/opencm0102`): nowe
  zakładki **Transfers** (filtr pozycji, przycisk `Buy`, log transferów) i
  **FA Cup** (drabinka i wyniki po dogrywce/karnych), plus Age/Value/Wage w `Squad`.
- **Weryfikacja (`stage7_career_systems`):** 3 pełne sezony (`1 140` meczów
  ligowych, `57` meczów FA Cup, `3` zdobywców pucharu, `20` transferów, `93`
  emerytury i `93` regeny, `CMSV v2` roundtrip, **0 wycieków pamięci**),
  pełny audyt **586 PASS / 7 KNOWN-RED / 0 FAIL**, **14/14** pakietów Odin PASS.

## Etap 7 domknięty: zapis CMSV v1, 5 sezonów (0 wycieków), aplikacja `raylib` (2026-11-24)

**Wszystkie etapy projektu wg [PLAN.md](PLAN.md) (Etapy 0–7) zamknięte w
zdefiniowanym zakresie.** Weryfikacja `tools/runtime_probe/audit_stage7.py`:

- **Własny wersjonowany zapis (`src/sim/save/save.odin`, `CMSV v1` + FNV-1a):**
  `stage7_save_roundtrip` — zapis w połowie sezonu (`190/380` meczów, `54 229 B`)
  → odczyt → dogranie do `380` meczów zgodne bit-do-bitu; **3/3 kontrole
  negatywne** wykryte, **0 wycieków pamięci**.
- **Wielosezonowe testy integralności, pamięci i wydajności (`stage7_multi_season`):**
  **5 sezonów Premier Division** z rzędu (**1 900 meczów**, **1 210 dni**,
  **4 662 goli** = `2.45`/mecz) w **~10.7 ms**, powtórka bitowo identyczna,
  **0 wycieków pamięci i 0 bad frees** (`mem.Tracking_Allocator`).
- **Aplikacja okienkowa `raylib` (`src/app/main.odin`, `make app` → `build/opencm0102`):**
  widoki Table / Squad / Fixtures, sterowanie `+1d` / Next Matchday / Sim Season
  oraz Save/Load `CMSV v1`; **0 importów `raylib` w `src/sim/` i `src/legacy/`**.
- **Pokrycie i regresja:** **664 pliki Odin** (**14/14 pakietów PASS**), **1 395**
  unikalnych adresów VA z `cm0102.exe`, pełny audyt **584 PASS / 7 KNOWN-RED /
  0 FAIL**. Jawna lista nieodtworzonych systemów opublikowana.
[Raport Etapu 7](experiments/stage7-integration-result.json),
[raport pokrycia](STAGE-7-COVERAGE-2026-11-24.md).

## Etap 6 domknięty: aktualizacja dnia i pełny sezon Premier Division (2026-11-24)

**Etap 6 (kompletna doba + pełny sezon jednej ligi, bez GUI) zamknięty w
zdefiniowanym zakresie wg [PLAN.md](PLAN.md) §6.**
Zmapowano główną pętlę dnia `0x005CCCD0` i dzienną regenerację `0x0062B7B0`,
dodano 3 nowe pakiety Odin (`src/legacy/db`, `src/sim/day`, `src/sim/season`,
łącznie **12/12 pakietów Odin PASS**, `0` zależności GUI/raylib) oraz 5 nowych
checkerów w profilu `core`:

- `stage6_date_calendar`: `0054A3F0`/`0054C5B0`/`0054C8E0`/`0054CDB0` (`2 557` dni, `0` różnic),
- `stage6_db_load`: pełny loader `index.dat` (`22` tabele, `13 214` klubów, `169 342` staff, `20` klubów Premier Division z `game/Data/`),
- `stage6_day_recovery`: dzienna pętla `0062B7B0` → `recovery_active_partition` (`14` dni, pomijanie weekendów, wygasanie kontuzji, `0` różnic),
- `stage6_league_table`: terminarz Bergera (`38` kolejek / `380` meczów), sortowanie i niezmienniki tabeli,
- `stage6_premier_division_season`: pełny 380-meczowy sezon English Premier
  Division 2001/02 na realnych kadrach `game/Data/` i PRNG CM 01/02 (`242` dni,
  `919` goli = `2.42`/mecz, `178`H/`111`D/`91`A, `63` kontuzje meczowe, `1`
  treningowa, `966` żółtych kartek, `repeat_identical=true`, `0` błędów;
  rozkład sezonu jawnie oznaczony jako walidacja statystyczna wg `PLAN.md` §6).

[Raport Etapu 6](experiments/stage6-day-season-result.json),
[przegląd i granice zakresu](G6-STAGE6-DAY-SEASON-2026-11-24.md),
[mapa 005CCCD0](STAGE-6-PLAN.md).

## G5 / M10 domknięta — zamknięcie Etapu 5 (2026-11-24)

**Etap 5 (G0–G5 / M1–M10) zamknięty w zdefiniowanym zakresie.**
Skrypt weryfikacyjny `tools/runtime_probe/audit_stage5_m10.py` potwierdził oba
niezależne pełne mecze w jednym uruchomieniu z identycznym powtórzeniem i bez
zależności od GUI/raylib (`src/sim/` czyste, 9/9 pakietów Odin PASS):

- **Mecz A (towarzyski, G2, capability 138):** 1. FC Köln – Man Utd **0:3**,
  **739/739** kroków, **575 609 + 80** RNG, **1 478** pełnych próbek `40×446B`,
  końcowa arena **1 MiB** i rejestr zdarzeń — **0 różnic** (4 rożne, 22 auty,
  11 wolnych, 5 wykopów, 170 podań `11`, 1 żółta kartka, 1 kontuzja, 6 zmian).
- **Mecz B (Premier Division, G4, capability 157):** Leeds – Man Utd **1:0**,
  **783/783** kroków, **612 113 + 110** RNG, **1 566** pełnych próbek `40×446B`,
  końcowa arena **1 MiB** i rejestr zdarzeń — **0 różnic** (7 rożnych, 13 autów,
  24 wolne, 13 wykopów, 143 podania `11`, 3 żółte kartki, samobój, rozliczenie
  ligowe + epilog `006D4A20`).
- **Łącznie:** **1 522/1 522** kroków, **1 187 722 + 190** uporządkowanych RNG,
  **3 044** pełnych próbek `40×446B`, **2 × 1 MiB** końcowej areny — **0 różnic**;
  pełny audyt **577 PASS / 7 KNOWN-RED / 0 FAIL**; **8/8** mutacji negatywnych
  wykrytych. Jawna lista niepokrytych warunków opublikowana.
[Raport M10](experiments/stage5-m10-result.json),
[przegląd zamknięcia G5](G5-STAGE5-M10-2026-11-24.md).

## G4 domknięta dla pełnego meczu ligowego (2026-11-24)

**Capability 157: 783/783 kroki własnego Leeds United – Manchester United 1:0**
(Premier Division, 26 sierpnia 2001, Elland Road, `Ferdinand og 7'`), od Kick Off
(`root 0`, `clock 0`) przez własne HT (`root 387`, `status 4`, `clock 495`,
`period 990`) do własnego FT (`root 782`, `status 2`, `clock 1011`, `period 0`).
**612 113** uporządkowanych losowań RNG silnika i **110** losowań wywołującego,
**828** zdarzeń akcji (`143/143` `command 11`), **1 566** pełnych próbek
zawodników `40×446B` i kolejki/fizyki, kompletny rejestr zdarzeń (`15 → 23`)
oraz końcowa arena **1 MiB** — **0 różnic**.
Powtórka identyczna, **4/4 mutacje negatywne** wykryte (arena 1 MiB, rejestr
zdarzeń, RNG, pełny rekord zawodnika); pełny audyt: **577 PASS / 7 KNOWN-RED /
0 FAIL** (`research/experiments/regression-20261124-190913.json`), 9/9 pakietów
Odin PASS. Nowy check regresyjny: `loop_g4_league_20261124b_coach157_full_match`.
G4 odebrana dla pełnego meczu ligowego z przechwyconym kontekstem wejściowym;
dogrywka, seria rzutów karnych, czerwone kartki i inne rozgrywki pozostają
osobnym zakresem. Starsze checki zachowane bez zmian.
[Dowody, kryteria i granice odbioru](G4-LEAGUE-2026-11-18.md).

## G4: pełny mecz ligowy —2026-11-19

**G4 otwarta; G2 odebrana w dotychczasowym zakresie.** Najnowszy
pełny pomiar E:Bolton–Manchester United1:3,715 natywnych kroków,
HT357/FT714,534263 RNG silnika i131 wywołującego,1430 próbek40×446B.
Brak luk RNG i zmian zawodników między krokami;6 instrukcji przywróconych.
28 dokładnych źródeł pozyskiwania przypiętych;nowy kolektor danych
sezonowych wykonał osobne odczyty na zatrzymanym wejściu i wyjściu.

Własny replay155 E:123 pełne kroki,clock0→184,94144 zgodne RNG,
246 próbek kolejki/fizyki;niezależnie247 zgodnych pełnych próbek
zawodników wraz z następnym wejściem.Mutacja wykryta,plik przywrócony.
Następna granica006E2F20 w kroku123;nie zaliczamy własnego HT/FT.
Port D151 poprawiono z8 do104 pełnych kroków/80797 RNG i209 pełnych
próbek;następna granica006F7EA1 to faul w polu karnym. C159 zachowane.
Nowa gałąź preferencji sezonowej trenera:49152 porównania całego
oryginalnego006E2F20 dla9A0CB/9A1CB,0 różnic,powtórka i3 mutacje.
Dowód obejmuje zerową flagę sezonową;dodatnia pozostaje unknown.
Pełny własny mecz ligi,końcowa publikacja i arena1MiB nadal do odbioru.
[Dowody i pozostałe warunki](G4-LEAGUE-2026-11-18.md).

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

## G4: plan pełnego meczu towarzyskiego (2026-11-16)

Friendly omija łańcuch domestic (restart ścieżką prostą, sportowaną —
okno `17a` przeszło 56 obiegów bez granicy). Plan: `--full-match` od
zegara 0, slow komentarz, pełne konteksty, po gwizdku kontekst
formatera → replay całego meczu.

Specyfikacja domestic (dla późniejszej sesji): HANDOFF rundy 83–90.

## G4: bramka trenera — zmierzone wejścia (2026-11-16)

`CG which 0 style 1 mgr 537126672 clock 0 prev 255 flags true ckpt 0
support 113`: styl = 1 (bramka „neutral” wymaga 2), menedżer niezerowy,
zegar 0. Natyw porównuje styl z tabelami `0xA15934`/`0xA1594C`
(statyczne dane gry, poza areną).

To kolejna warstwa: model tabel globalnych z EXE.

## G4: restart domestic = łańcuch nieopisanych fragmentów (2026-11-16)

`0x6C5ABF` to **realny kod** (porównanie stylu/taktyk z globalnymi
tabelami `0xA15934`/`0xA1594C`), a nie marker. Czyli po zdjęciu
`0x6DF9C8` odsłania się kolejny nieopisany fragment, i tak dalej.

Formuła domestic jest gotowa na papierze (stałe, `pow(v,1.5)`,
mnożnik 10.0), ale **przejście root 0 wymaga domknięcia łańcucha** —
to nie jedna funkcja.

## G4: formuła domestic gotowa — brakuje `pow(v,1.5)` (2026-11-16)

Pełna kolejność operacji gałęzi `0x6DF9FC` odczytana:
`v = league[0x3E]/5`, opcjonalny mnożnik klubowy, `x = pow(v,1.5)·d`,
`z = 1 + x³/(y·50+250)`, a przy `z < 1` mnożnik **10.0** (stała
`0x9688B0`) na zapisany factor.

**Blokada:** natyw potęguje wykładnikiem **ułamkowym** (1.5), a portowy
`n.sb_power` obsługuje tylko całkowite. Potrzebna nowa procedura
w `src/sim/numeric`.

## G4: formuła `0x6DFA94` — `_CIpow` i stałe 1.5/50/250 (2026-11-16)

`0x945FF0` to CRT `_CIpow` (power), więc gałąź liczy `pow(value,1.5)`
ze stałymi `0x968940`=1.5, `0x968FF8`=50.0, `0x968898`=250.0. Różnica
bajtów `esp[0x1c]-esp[0x18]` i pola `match[0x12]/0x18/0x1AD` wchodzą
w dalsze mnożenia — kolejność operacji w `0x6DFAD2..` do potwierdzenia.

Łańcuch domestic jest zmapowany na poziomie stałych i wywołań; brakuje
kolejności operacji i buildera.

## G4: zmierzone wejścia domestic (root 0 pełnego meczu) — 2026-11-16

Z instrumentacji: `row[0x72]` = **16** (strona 0) i **3** (strona 1),
`stats[0x72]` = 40, `c` = (0,0), `own[0x80]` = 5993/9999,
`league[0x3E]` = 20. Natyw: strona 0 pomija gałąź (`16>=5`), strona 1
wchodzi w builder i przy `built[0x72] > 3` w `0x6DF9FC`.

Reszta (`0x6DFA94..`) to długa formuła float na `match[0x12/0x18/0x1AD]`
i różnicy `row[0x72]`, do zdekodowania.

## G4: `0x6DF9FC` rozłożone — stałe 5.0 / 0.0002 / 1.0 (2026-11-16)

Gałąź dodatkowa domestic: `value = league[0x3E]/5.0` (albo 1.0), a przy
`fixture[0x14]→[0x69] >= 10` i `club_id > field*500` mnożnik
`((club-field) + (club-5000))*0.0002 + 1.0`. Do dopisania w
`loop_restart_domestic_factor`: porównanie buildera, ta gałąź
i mnożnik 0.825 przy `c[0]+c[1] > 6`.

Eksperymenty wycofane, drzewo czyste.

## G4: restart ma łańcuch bramek — `0x6DF9C8` → `0x6C5ABF` (2026-11-16)

Test: pominięcie gałęzi buildera (`built[0x72] <= row[0x72]`) pozwala
przejść `0x6DF9C8` (4 → 5 losowań), ale root 0 i tak się nie domyka —
nowy stop **`0x6C5ABF`** w `loop_restart_coach_gate` (bramka „neutral
option”). Czyli restart ma **łańcuch bramek**, a pełny mecz stoi na
pierwszej.

Eksperyment wycofany (założenie niezweryfikowane). Wniosek: bez modelu
buildera `0x4A4850` dalsze obchodzenie bramek nie ma sensu.

## G4: `0x6DF9C8` — stałe odczytane, zakres pracy mniejszy (2026-11-16)

Stałe z `0x6DFB2E`: `0x968EF8` (0.0114), 1.0, 0.25, 5.0 — **już
w porcie** (scale + clamp). Brakuje tylko: (a) builder/porównanie
`built[0x72]` vs `row[0x72]`, (b) gałęzi `built > row`
(`0x6DF9FC..`), (c) mnożnika **0.825** (`0x96AFB8`) przy
`c[0]+c[1] > 6`.

To zawęża implementację w `loop_restart_domestic_factor` do trzech
punktów — reszta łańcucha jest już sportowana.

## G4: pierwszy PEŁNY MECZ przechwycony (20261117e) — 2026-11-16

`g4-live-20261117e`: Bolton – Man Utd, Premier Division, `--full-match`
(1200 obiegów), start **root 0 na zegarze 0** ✔:

- **830 obiegów**, zegar **0 → 1016**, okresy **[0, 495, 990]**,
- **645 642 losowania**, `outside_rng = 82`, `action11` 150/150,
- **okno przerwy**: root 410, zegar 495 → 496 ✔,
- kontekst formatera zebrany po gwizdku: **499 szablonów, 77 glifów**
  (odczyt powtórzony identyczny).

**Replay:** port zatrzymuje się **w root 0** na **`0x6DF9C8`** — bo
mecz **ligowy** (obie drużyny w Premier Division) kieruje kickoffowy
restart na ścieżkę **domestic**, a ta wymaga modelu buildera
`0x4A4850`. Czyli pełnomeczowe okno jest zablokowane tą samą granicą,
co okno `17c`.

Check: `loop_g4_live_20261117e_fullmatch` (known-red, manifest **534**).

## G4: `0x4A4850` to builder struktury (0x27C), nie lookup (2026-11-16)

`0x4A4850` buduje na stosie strukturę (`sub $0x27C`, seria
`call 0x54A110`) ze źródła `[league_record+8]`; port potrzebuje tylko
bajtu `[built+0x72]` (porównanie z `row[0x72]`), ale builder robi
konwersję — nie da się założyć równości. To wielogodzinne modelowanie
bez nowego przechwytu.

Priorytet: najpierw **rank 13** w oknie 17a, potem builder.

## G4: pierwsze okno ligowe z restartem domestic (20261117c) — 2026-11-16

Nowy przechwyt `g4-live-20261117c` (Bolton – Man Utd, **Premier
Division**, zegar 352..441, `outside_rng = 0`) z
`--restart-world --restart-domestic`.

**Replay:** 6 obiegów, **4222 losowania bez rozjazdu**, pierścień 13/13,
fizyczne 13/13 — port **po raz pierwszy wchodzi w ścieżkę domestic**
(obie drużyny w tych samych rozgrywkach). Stop: **`0x6DF9C8`**
w `loop_restart_domestic_factor`.

**Natyw przy `0x6DF9C8` NIE kończy** — woła `0x4A4850` (lookup klubu
przez tablicę `0xADADFC`) i idzie dalej; port tej funkcji nie ma.

Check: `loop_g4_live_20261117c_domestic` (known-red, manifest **533**).
Uwaga: okno ma refresh **v113**, nie v111.

## G4: `0x600A50` — błędy baz w end-rank i rozjazd 410 vs 397 (2026-11-16)

Disasembler pokazał, że natyw przy `0x6FAFFB` czyta **`match[0xF9]`**
(nie `player[0xF9]`) i woła `0x600A50(club,0,1,0,0)`; port czytał
`a[p+0xF9]` — poprawione. Portowy warunek `club!=meta[...]` nie
istnieje w natywie — usunięty. Po odblokowaniu bramki `0x6FAF59` port
idzie dalej (**120/120 próbek**, było 113), ale pojawia się rozjazd:
natyw `bound 410`, port `397` (różnica 13 w `rank`).

Bramka `0x6FAF59` przywrócona (inaczej psuje
`loop_refresh_partial61076_20261107`); poprawka `0xF9` uśpiona.

## G4: okno 20261117a — 55 → 56 obiegów (2026-11-16)

Kod **`0x2156`** dopisany do „live transition” w `loop_carrier_outcome`
(natyw: `call 0x6D6F70` + `jmp 0x6F3A67` — ten sam wzorzec co
`0x1F50`/`0x1F51`).

**Wynik:** **44 723 losowania** (było 43 872), **56 obiegów**,
pierścień **113/113**, fizyczne **113/113**. Stop: `0x6FAF59`
(bramka capability w `loop_dispatch_action_call`).

**Uwaga:** zdjęcie warunku `<113` z bramki `0x6FAF59` przesuwa stop
dalej (na `0x600A50`), ale **psuje starszy check**
`loop_refresh_partial61076_20261107` (jego partial oczekuje granicy
`0x6FAF59` przy 76 obiegach) — dlatego warunek **przywrócony**.
Aby go zdjąć, trzeba najpierw przebudować ten starszy partial.

## G4: okno 20261117a — 55 → 56 obiegów (2026-11-16)

Dwie zmiany w porcie:
1. kod **`0x2156`** dopisany do zbioru „live transition” w
   `loop_carrier_outcome` (natyw: `call 0x6D6F70` + `jmp 0x6F3A67` —
   identycznie jak 0x1F50/0x1F51),
2. zdjęty warunek capability z bramki **`0x6FAF59`**
   (`loop_accept_end_rank` ma pełny model).

**Wynik:** **44 723 losowania** (było 43 872), **56 obiegów**, pierścień
**113/113**, fizyczne **113/113**. Nowy stop: **`0x600A50`** w
`loop_accept_end_rank` — porównanie klubu zawodnika (`p+0xF9`) z meta
(`0x1C+side*4`); klub czyta się jako surowy wskaźnik `0x459C1B07`,
a meta ma token zmapowany (`0x2000xxxx`) — do ustalenia mapowanie.

## G4: kontekst formatera dla 20261117a — 55 obiegów, caller rozwiązany (2026-11-16)

Po końcowym gwizdku zebrany kontekst formatera (**86 szablonów,
75 glifów**, odczyt powtórzony identyczny). Raport przebudowany:

- **display zgodny**: `port_draws 3 = live_draws 3` — losowania
  wywołującego są wreszcie **modelowane**,
- **43 872 losowania bez rozjazdu**, **55 obiegów**,
- pierścień **111/111**, fizyczne **111/111**,
- brak blokera „caller consumes RNG between root calls”,
- stop w obiegu 55 na **`0x6F361C`** („nested player-selection
  continuation”).

Check `loop_g4_live_20261117a_kickoff12` zastąpiony przez
`loop_g4_live_20261117a_prefix55` (known-red) z rejestrem i wejściem
display.

## G4: okno od kick-offu (20261117a) — restart przy 0:0 BEZ granicy (2026-11-16)

Przechwyt `g4-live-20261117a` (HSV – Man Utd, zegar **1..90**, od
pierwszego gwizdka) z pełnym zestawem kontekstów, w tym
**`--restart-world --restart-domestic`**.

**Replay:** **12 obiegów bez żadnej granicy**, **9626 losowań bez
rozjazdu**, pierścień **24/24**, fizyczne **24/24**. Pierwszy restart
przy **0:0** przechodzi ścieżką `loop_restart_tactical_simple` — ta
granica (`0x6DF460`/`0x6DF7E4`) **nie występuje**. Pozostaje tylko
znane ograniczenie: losowania wywołującego (display) — stop na wejściu
obiegu 12 (`loop-prefix case=12 live root entry`).

Nowy check: `loop_g4_live_20261117a_kickoff12` (known-red, 532 pozycje
w manifeście).

**Do zrobienia:** kontekst formatera dla tego okna po końcowym
gwizdku → wtedy caller draws zostaną modelowane i okno pójdzie dalej.

## G4: restart wymaga nowego przechwytu (`--restart-domestic`) — 2026-11-15

Instrumentacja pokazała, że `0x6DF7E4` nie jest błędem kodu: model
`loop_restart_domestic_factor` potrzebuje **rekordu `0x50` pod
`team+0x37`** (fixture drużyny), którego przechwyt `20261116a` nie ma
(są tylko `meta` i `direction-fixture-club`; 337 rekordów).

**To jest moment „potrzeba nowego przechwytu”**: restart przy
nie-remisie (okna `a` i `e`) wymaga nagrania z `--restart-domestic`
(dociąga graf fixture'ów ligi). Okno `f` nadal wymaga tylko
modelowania komponentu `0x714xxx`.

## G4: `0x6CF4D7` — stałe odczytane, potrzebna zmiana sygnatury (2026-11-15)

Gałąź `x<2||x>6` używa `DISTANCE_BITS[dy*9+dx]` (lub 1000.0 poza
zakresem), progu **6.1** (double) i formuły `2·player[0xA1] −
0.5·player[0xAD]` albo `0x6F09B0(player,x,y)` (ta sama tabela
z pozycji zawodnika). Natywne `0x6CEB90` dostaje zawodnika w `edi`,
a portowa `loop_kind7_select_taker(s, side)` go nie ma — potrzebna
zmiana sygnatury i przekazanie z `loop_receive_apply`.

Kod niezmieniony, brak regresji.

## G4: plan trzech zadań modelowych (2026-11-15)

W HANDOFF-ie runda 71 zawiera pełny plan i fakty dla trzech otwartych
celów (wszystkie na istniejących przechwytach, bez nowego meczu):

1. **okno `f`** — krok reakcji `0x714xxx` (flaga `0x5B5270&0x200000`,
   `rng(age)`, `rng(5)`, `0x6BCE80`, blok `0x7142E8` z `rng(50/276)`,
   porównanie float, `0x6F09F0`/`0x6C2BE0`),
2. **okno `e`** — `0x6CF4D7`: tablica `DISTANCE_BITS` (9×12) zamiast
   granicy dla `x<2||x>6` i porównanie z `0x96D310`,
3. **okno `a`** — `0x6DF7E4`: diagnoza błędu w modelu domestic.

Każde to osobny, kilkugodzinny komponent; żadne nie wymaga przechwytu.

## G4: brakujący komponent — krok reakcji `0x714xxx` (2026-11-15)

Trace okna `f` pokazuje **357** losowań na `0x71433F` (w obiegu 1 już
na pozycjach 395, 398, 411, 426…), a port nie ma **żadnego** modelu
`0x714xxx` — w całym przebiegu rysuje granicę 50 tylko dwa razy
(w `action_severity`). To brakujący **komponent** (krok reakcji
zawodnika przed off-ballem), nie pojedyncze losowanie.

Pełny opis łańcucha (0x5B5270 → rng(age)/rng(5) → 0x6BCE80 → blok
0x7142E8 z rng(50/276) i porównaniem float → 0x6F09F0/0x6C2BE0) jest
w HANDOFF-ie. Wymaga wielogodzinnego modelowania, **nie** nowego
przechwytu.

## G4: `0x71433F` jest warunkowe — dowód przez regresję (2026-11-15)

Bezwarunkowe dodanie losowania `50` przed `loop_off_ball` **pogarsza**
wynik: rozjazd przenosi się z obiegu 1 (1592) do **obiegu 0 (396)**.
Czyli blok `0x7142E8..0x71434B` to **jedna z kilku gałęzi akcji**
(bliźniak `0x7141E8..0x71424B`), a nie krok bezwarunkowy. Wynik
losowania jest argumentem `0x6F09F0`; stałe to 2.5 i 1.02e-4.

**Następny krok:** znaleźć switch wybierający te bloki i podłączyć
właściwą gałąź z warunkiem wejścia.

## G4: okno `f` — pierwsze brakujące losowanie `0x71433F` (2026-11-15)

Porównanie sekwencji port↔natyw: przy porcie #396 port losuje `65`
(`loop_off_ball.odin:37`), a natyw `50` w **`0x71433F`** — natyw ma
**jedno dodatkowe losowanie** (bound 50 lub 276 z `al&0x40`), przez co
cała dalsza sekwencja jest przesunięta (port 649, natyw 686 losowań
w obiegu 1). Port nie ma modelu `0x714xxx` — kod do sportowania
(`0x7142E8..0x71434B`) jest w HANDOFF-ie.

**Następny krok:** dodać ten krok (losowanie + porównanie float
w `0x71434B`) przed `loop_off_ball`.

## G4: port bierze gałąź kierunku z `-1` zamiast helpera (2026-11-15)

Z licznikiem losowań: port wykonuje **1553** losowania, ostatnie
`bound -1` w `loop_shot_after_contest.odin` (gałąź kierunku), gdy natyw
jest w `0x7024B4` i woła `0x6CFE10` (`rng(102)`). `defender[0x31]`
ma `0xFFFF` — port czyta pole nieustawione w tym stanie.

**Następny krok:** prześledzić `0x702400..0x7024F9` i wstawić segment
przed gałęzią kierunku w `loop_receive_selector`.

## G4: okno `f` — rozjazd to ścieżka w obiegu 1, nie caller (2026-11-15)

Pierwsza różnica to **pierścień komentarzy na wejściu obiegu 1**
(bajty `+5`: port 1 / natyw 0; `+12`: port 0 / natyw 2 — licznik
odczytu). Jedno losowanie wywołującego (`0x6DB2E8`, `rng(5)`) jest
dopiero na pozycji **1756**, czyli po rozjeździe 1592 — więc przyczyną
jest inna gałąź w obiegu 1, nie brakujące losowanie.

Wstawienie `action_severity_prefix` w `loop_receive_selector` nie
zostało wykonane (port nie wchodzi w tę gałąź) — eksperyment wycofany.

**Następny krok:** porównać kody w slotach pierścienia na wejściu
obiegu 1 i prześledzić rozgałęzienie w `0x702050`.

## G4: `0x6CFE35` — helper poprawny, winna ścieżka (2026-11-15)

`tools/sev_probe` na stanie z natywnego losowania 1592 odtwarza
dokładnie **102, 4, 102, 57** (granice natywne 1592..1595) — czyli
`action_severity_prefix` jest poprawny, a rozjazd w oknie `f` wynika
wyłącznie z niepodłączonego segmentu `0x7024A0..0x7024F9` (wywołanie
helpera przy `0x7024B4`).

Do zrobienia: podłączyć ten segment (helper + `edi==0` → `0x70354D` +
porównanie `0x70(esp)` z `match[0x19C]` → `0x702644`).

## G4: druga połowa nagrana (okno `f`), rozjazd w obiegu 1 (2026-11-15)

Przechwyt `g4-live-20261116f`: **60 obiegów, zegar 671..737**,
`period 990`, `outside_rng=1`, `action11` 6/6, `restored` 6/6 —
tracer podpięty na ekranie Half Time i uzbrojony przed „Re-start
Match”.

**Replay:** 1 pełny obieg, potem **rozjazd RNG przy 1592**: natyw
`bound 102` na `0x6CFE35`, port `0`; stop w obiegu 1 na `0x702F35`
(„positioned actor reception”). Pierścień różni się na wejściu obiegu 1.

Check: `loop_g4_live_20261116f_secondhalf` (**known-red**). Manifest:
531 pozycji; audyt core: 525 pass + 5 known-red.

**Do zrobienia:** wyjaśnić `0x6CFE35` (dlaczego bound 0 zamiast 102) —
najpewniej stan po restarcie połowy.

## G4: nowe okno `e` (20261116e) — mecz od kick-offu, 0:0 (2026-11-15)

Po restarcie gry nagrane `g4-live-20261116e`: **80 obiegów, zegar
165..266**, `period 495`, `outside_rng=12`, `action11` 10/10,
`restored` 6/6, z rejestrem zdarzeń i tablicami `RST1`/`RTA1`.

**Replay:** **2748 losowań bez rozjazdu**, 3 pełne obiegi, pierścień
7/7, fizyczne 7/7; stop w obiegu 3 na **`0x6CF4D7`** — selekcja
wykonawcy stałego fragmentu, gdy `x<2 || x>6` w
`loop_kind7_select_taker` (ten podprzypadek nie jest jeszcze
sportowany).

Nowy check core: `loop_g4_live_20261116e_partial2748` (**530 checków**
w manifeście).

**Uwaga operacyjna:** gra po restarcie ma nowy pid (7868) i nowe okno
(173128); tracer podpiął się poprawnie i przechwyt przeszedł w całości.

## G4: nowe okno `a` (20261116a) z rejestrem zdarzeń i tablicami restartu (2026-11-15)

Przechwyt `g4-live-20261116a` (pierwsza połowa, zegar 308..406, 60
obiegów) jest **pierwszym**, który ma:

- `event_registry` w `input.json` (klasa granicy `0x6D0980` z okna `c`),
- `'RST1'` pod `0xFF120` i `'RTA1'` pod `0xFF130` (klasa restartu z okna `e`).

**Replay:** 3 pełne obiegi, **1897 losowań** bez rozjazdu, pierścień 7/7,
fizyczne 7/7; stop w obiegu 3 na **`0x6DF7E4`** — mecz **0:1**, a
`loop_restart_tactical_simple` modeluje tylko remis (kontekst
`c[0..4] == 0`); gałąź „domestic” (v113) przy wymuszonym wywołaniu
kończy się błędem (`ok=false`), więc wymaga osobnej pracy.

Nowy check: `loop_g4_live_20261116a_prefix3` (**known-red**).

**Wniosek:** do przejścia `0x6DF7E4` potrzebny jest restart przy
**remisie** (ścieżka prosta, w pełni sportowana) albo naprawa modelu
domestic. Rejestr zdarzeń jest już w przechwycie, więc granica
`0x6D0980` będzie testowalna, gdy port dojdzie do obiegu z rejestrem.

## G4: wszystkie trzy okna wyczerpane — potrzeba nowego meczu (2026-11-15)

Sprawdzone, czego brakuje każdej otwartej granicy:

| okno | stop | czego wymaga | skąd |
|---|---|---|---|
| `b` (1111b) | obieg 20, wejście | losowania wywołującego `0x6DB2E8` (`rng(5)`) | kontekst formatera **tej samej instancji** (pid 296 już nie istnieje) |
| `c` (1115c) | `0x6D0980` | `loop_event_registry` (rejestr zdarzeń) | przechwyt z `--event-registry` |
| `e` (1115e) | `0x6DF460` | tablica restartu `'RST1'` pod `0xFF120` | przechwyt z `--restart-context` |

**Sprawdzone w danych:** żaden z 28 korpusów w `build/` nie ma
`0xFF120 == 'RST1'`, a żadne z okien `b`/`c`/`e` nie ma
`event_registry` w `input.json`. `prepare_loop_entry_replay.py` wpisuje
`'RST1'` tylko gdy przechwyt zawierał `--restart-context`.

**Wniosek:** dalszy postęp wymaga **nowego meczu** i przechwytu z
rozszerzonym zestawem kontekstów. Zalecana komenda:

```
python3 tools/runtime_probe/run_loop_entry_capture.py --label g4-live-20261116a \
  --until offball --series-units 60 \
  --refresh-context --recovery --choice --commentary --late-calendar --direction-context \
  --event-registry --restart-context --restart-calendar --entry-timeout 3600
```

Kontekst formatera trzeba zebrać **po ostatnim gwizdku** (przy aktywnym
meczu odczyt się zmienia).

## G4: okno `e` — dwie bramki odbioru zdjęte, stop w obiegu 10 (2026-11-15)

Po zdjęciu dwóch nadmiarowych warunków capability w
`loop_receive_apply` (bramka `0x6F7E2A` → `loop_receive_secondary_notice`
i `0x6F8236` → `loop_dribble_foul_tail`, oba modele już istniały):

- okno `e` przechodzi **cały obieg 9** i wchodzi w obieg 10,
- **8143 zgodne losowania** (było 8124), pierścień **21/21**, fizyczne **21/21**,
- nowy stop: **`0x6DF460`** w obiegu 10 — „restart tactical preparation”.

Model display (kontekst formatera zebrany po ostatnim gwizdku) konsumuje
losowania wywołującego między obiegami. Check okna `e` zmieniony z
partial-8124 na **known-red** `loop_g4_live_20261115e_prefix10`
(oczekuje `early stop in continuous run 10`).

## G4: druga połowa złapana — okno `e` (2026-11-15)

Preflight (`2` obiegi) potwierdził gotowość pipeline'u i stan meczu
(`period 990` = druga połowa). Następnie nagrane
`g4-live-20261115e`: **60 obiegów, zegar 757..877**, 8 losowań
wywołującego, `action11` 8/8, `restored` 6/6, 34 zdarzenia
`formatter_width`.

**Replay:** brak rozjazdu RNG przez **8124** losowania, **9 pełnych
obiegów**, pierścień 19/19, fizyczne 19/19; stop w obiegu 9 na
**`0x6F7E2A`** („ball reception continuation is not integrated”).
Nowy check core: `loop_g4_live_20261115e_partial8124` (**528 checków**).

**Kontekst formatera:** `capture_loop_formatter_context.py` nie
przechodzi na żywym meczu — powtórny odczyt „immutable renderer inputs
changed during read”. Definicje i rekordy fontu są stabilne
(sprawdzone), więc zmienia się któryś z odczytów szablonów/glifów
podczas aktywnej gry. Do modelu `0x6DB2E8` potrzebny jest odczyt przy
zatrzymanej grze (np. po zakończeniu meczu albo z pauzą).

## G4: świeże okno `c` na żywym meczu — 40 obiegów, 3933 losowania (2026-11-15)

Nagrane `g4-live-20261115c` (druga połowa, zegar 132..178, 40 obiegów,
**0 losowań wywołującego** — to okno nie wyświetla komentarzy między
obiegami). Port bez rozjazdu RNG przechodzi **4 pełne obiegi** (3933
losowania, pierścień 9/9, fizyczne 9/9) i zatrzymuje się w obiegu 4 na
**`0x6D0980`** — „nested player-selection continuation”. Nowy check:
`loop_g4_live_20261115c_partial3933` (core, **527 checków**).

To okno jest niezależnym testem zmian z tej sesji na świeżym przebiegu:
brak rozjazdu przez 4 obiegi potwierdza, że poprawki `00700BD0`/`00702050`
nie psują innych ścieżek.

## G4: okno b przechodzi obieg 19 — stop na losowaniach między obiegami (2026-11-15)

**Odblokowanie błędu z rundy 51:** adres tablicy liczników `00717470` to
`match + (code+side*1000)*4 - 0x7AE2` — w poprzedniej rundzie zgubiłem
mnożenie przez 4. Wpisy dla naszych kodów leżą **w arenie** (np.
`0x21A2` → `+2982`), więc bramkę da się odtworzyć z przechwytu.

**Bramka staffu:** limit z `0x00ae2364` to **15893** (odczyt z żywego
procesu); gracz 7 ma 8149 < 15893, więc bramka przepuszcza. Przypadek
`0x21A2` (`0x7178EF`) wymaga `gracz == match[0xF5AA]`,
`match[0xF5A6] != 0`, `player[0xA] ∈ 1..2` i rysuje `rng(25)`
(`0x717924`) — zgodne ze śladem (losowanie 15774).

**Emisje:** `0x210F` niesie slot i stronę **bramkarza** (`player=0,
side=1` w pierścieniu), `0x1F75` — `player=255, side=strzelec,
other=255`.

**Wynik okna `b`:** **20 powrotów obiegów** (było 19 z granicą),
**15779** zgodnych losowań, pierścień komentarzy 40/40, próbki
fizyczne 40/40, **brak granicy** (`early stop = null`). Jedyny
mismatch: stan RNG na wejściu obiegu 20 (port 38150 vs natyw 38154) —
natyw zużywa jedno losowanie **między obiegami** (renderer/display),
którego port jeszcze nie modeluje.

**Check:** `loop_g4_live_20261111b_prefix20` (known-red) z
`failure_expect = "loop-prefix case=20 live root entry"`; po
zamodelowaniu losowań wywołującego check wraca do core.

## G4: okno b zamknięte w audycie (524 checki, 2026-11-15)

Nowy check core `loop_g4_live_20261111b_partial15772` odtwarza 19 pełnych
obiegów okna `b`, 15772 losowania i 39 próbek fizycznych i **wymaga**
stopu na `0x7092D0`; każdy dalszy postęp musi tę asercję zaktualizować.
Stop `0x7092D0` jest teraz przypisany do brakującego modelu gałęzi
`ratio > 51` (zdjęty fałszywy warunek capability). Pomiar stanu:
`a[0x4782]=939 < 1680` — emisja `0x2020` nie może zajść; gracz
oczekujący = 25 (strona 1, slot 5), strzelec = 7, bramkarz = 20,
`rating 344`, `score 456`, ratio 57. Szczegóły w HANDOFF runda 50
(wcześniejsze wnioski z pierścienia komentarzy wycofane).

## G4: okno b — 15772 losowania, stop na 0x7092D0 (2026-11-15, runda 2)

**Poprawki:**
1. `006BBA80` sportowane w nowym `loop_pending_event.odin`: rozstrzyga
   oczekujący slot komentarza przed `00702050`. Jedyne RNG to `rng(200)`
   (`0x6BBB00`), wołane tylko gdy slot jest zajęty, gracz z innej strony
   i pozycja poza strefą (typ 8 pomija strefę); niezerowy wynik czyści
   slot. Zwracane 1/2 jest argumentem 4 `00702050` — w porcie trafia do
   `Loop_Shot_Contest.pending_event`.
2. `loop_shot_release`: usunięty nadmiarowy warunek
   `action==3 && 0xFF324<113`; gałąź `0x70365D..0x703693` jest w porcie
   i odtwarza kolejne losowania natywne (bez rozjazdu).

**Wynik okna `b`:** brak rozjazdu RNG przez **15772** losowania (było
15750), obiegi 0–18, próbki fizyczne 39/39, akcje 22/22 w prefiksie;
stop w obiegu 19 na `0x7092D0` (strażnik `loop_shot_keeper_clean`:
capability 111 < 113; po zdjęciu warunku capability ten sam adres
przez `ratio > 51`). Wcześniej `0x713CAA`.

**Następny krok:** `0x7092D0` — gałąź czystej obrony dla `ratio > 51`
i wyższa flaga bramkarza (`007097A9`), potem `0x70A54B`/`0x70A042`/
`0x709BE3`.

## G4: okno b — obiegi 0–18, stop dopiero na 0x713CAA (2026-11-15)

**Przyczyna rozjazdu 317/402 (obieg 19):** to nie egzekutor `0x6FA250`.
Natyw wchodzi w **przypadek 3** przełącznika `0x71373A`, bo test
`8EA9==4` w `0x7135E7` porównuje dystans instrukcją `FCOMP qword
[0x00968950]`, czyli z **double 2.0**, a nie z zerem. Gracz 7 jest 1.0
jednostki od celu (`pitch_distance`), więc `1.0 < 2.0` → `bl=1` nie
zapala się; kod idzie `0x713640 → 0x71373A` z `bl=3` →
`0x713BC3 → 0x713C83` → `shot_base 0x700BD0`.

W `0x700BD0` selekcja przy stanie meczu 4 ustawia akcję **3** bez
losowań, więc ogon `0x7014E8..` liczy
`p[0x11A+3*2] (=435) − d2 (=0) + d3 (=−33) = 402` — dokładnie tyle, ile
ma ślad natywny w `0x701707`. Port (runda 42) brał `action=0x3D`
i czytał `p+0x11A+0x3D*2 = 350`, stąd 317.

**Zmiany:**
1. `loop_dispatch_route`: `choice==3` → `loop_dispatch_finish` gdy
   `f[0x2BC]==4`, inaczej `loop_dispatch_shot_score` (istniejący port
   `0x713C4D..0x713CDB`).
2. `loop_dispatch_choice_7135db`: próg dystansu **2.0** zamiast `0`
   (`FCOMP qword [0x00968950]`; dekompilacja: `2.0 <= fVar23`).

**Wynik (okno `b`):** brak rozjazdu RNG przez **15750** losowań (było
15749 z rozjazdem), obiegi **0–18**, próbki fizyczne 39/39, akcje
zgodne (22 zdarzenia), stop w obiegu 19 na `0x713CAA` — wywołanie
`0x6BBA80` przed `0x702050` (wcześniej stop na `0x701502`).

**Następny krok:** `0x6BBA80` — rozstrzygnięcie oczekującego zdarzenia
(`match+0x475A`/`0x4761`, `rng(200)` w `0x6BBB00`, czyszczenie slotu),
potem `0x702050` (`loop_dispatch_shot_commit`).

## G4: okno b — obiegi 0–18 po wpięciu komentarza 0x6FB630 (2026-11-14)

**Poprawka:** w `loop_accept_defender` gałąź `0x6FB630` (draw==0, flaga
pusta) nie zwraca już granicy, tylko woła `commentary_slot_write`
z mapowaniem odtworzonym z `0x6E9820`: kod = trzeci argument
`0x6CFC60` (`selected[2]`), `player_id = selected[0]`,
`arg3 = FIXTURE_BASE+p`, `arg5 = 1` (bajt statusu), `x,y` z `p`,
`arg8/arg9 = direction.outputs[0..1]`, a potem kontynuuje od
`0x6FC0E5`.

**Wynik:** okno `b` — brak rozjazdu RNG, **obiegi 0–18** (było 0–9),
wszystkie próbki fizyczne zgodne; stop w obiegu 19 na `0x7135DB`
(kolejne wejście do bloku wyboru z `choice==3`, do dopięcia).
Okno `h` bez zmian: obiegi 0–6, stop `0x6F936B`.

## G4: okno b — obiegi 0–9 po dopięciu gałęzi y-side (2026-11-14)

**Poprawka:** w `loop_dispatch_direct` na końcu bloku `choice==3` dodana
gałąź natywu `0x713640/0x713690`: gdy `(side==1 && y>=6) || (side==0 &&
y<6)`, `f[0x2BC]!=4` i `f[0x58]!=0`, wybór to case 1 → akcja
(`loop_dispatch_action_call`) **bez progu `0xFF324>=112`**. Wcześniej port
zwracał tu granicę `0x7135DB`.

**Wynik (okno `b`):** brak rozjazdu RNG, port przechodzi **obiegi 0–9**
(wcześniej 0–2) i zatrzymuje się na początku obiegu 10 na granicy
`0x6FB61E` (`loop_accept_defender.odin:46`, `direction.value!=0`).
Natyw w tym miejscu zaczyna od `rng(10)` (`0x6FB620`).

**Następny krok:** dopiąć kontynuację `0x6FB61E` — losowanie `rng(10)`,
gałąź `0x6FB66C` i dalsze; potem kolejne obiegi.

## G4: błąd normalizacji `+0x39` — rozjazd okna b usunięty (2026-11-14)

**Znaleziona przyczyna (nie w porcie):** `prepare_loop_entry_replay.py`
normalizował `player+0x39` jako **4-bajtowy wskaźnik**, a to nie jest
wskaźnik — to para 16-bitowych wartości, z których druga (`+0x3B`) jest
składnikiem wagi comparatora listy graczy. Nadpisanie 4 bajtów psuło
`+0x3B` (8193 zamiast 156 u natywu) **w każdej arenie replayu**, więc
port sortował na ~30× większych wagach i dostawał inną kolejność.

**Poprawka:** usunięcie `0x39` z listy pól do normalizacji w
`prepare_loop_entry_replay.py`.

**Wynik (okno `b`):** replay nie ma już rozjazdu RNG
(`odin_first_rng_divergence: null`), pierwsze **7 próbek fizycznych**
zgodnych, port przechodzi obiegi 0–2. Zatrzymuje się dopiero na
początku obiegu 3 na granicy `0x7135DB` („nested player-selection
continuation is not integrated", `player_calls=2`).

**Okno `h` (ta sama poprawka):** również **brak rozjazdu RNG**; port
przechodzi obiegi 0–6 i zatrzymuje się w obiegu 7 na granicy `0x6F936B`.
To zamyka pierwotny objaw „obieg 0 okien h/i" z punktu 1–2.

**Następny krok:** dopiąć `0x7135DB` (okno `b`, obieg 3) i `0x6F936B`
(okno `h`, obieg 7), potem kolejne obiegi.

## G4: okno b — rozjazd na bramce gracza 30 (2026-11-12)

**Narzędzie:** `match_roll` wyłącza `Debug_Draws` i drukuje `ROLL`, więc
strumień portu to `DRAW` **plus** `ROLL`. Porównywanie tylko `DRAW` dawało
fałszywy rozjazd przy 411. Po zsumowaniu obu: prefiks zgadza się do **455**,
pierwsza różnica to **456**.

**Pomiar (456):** port robi `ROLL(50)` w `selection_entry2.odin:134`
(próg selekcji), natyw robi `20` w bramce off-ball `0x7104CD`.
Gracz: **30** (side 1, rola 2064). Port ma `match_side = 1` → bramka
fałszywa; natyw bramkę przechodzi, więc jego `0x8EAE` ≠ 1 — zmieniło się
wcześniej w tej samej jednostce, w łańcuchu akcji poprzedniego gracza
(losowania 441–454: 25/21/10/150, 102/13/102/92, 50000/1000/120).

**Wykluczone:** kolejność listy z sortu — wagi portu w korzeniu 0 są
monotoniczne, a odstępy 30/26/9 to ~35 tys. i ~80 tys., więc różnica
1 ulp energii nie zamienia ich miejscami (`action_result` też odpada:
natyw odpala go przy RNG 782–795, po rozjeździe).

**Następny krok:** w łańcuchu akcji gracza 5 natyw przechodzi na
posiadanie side 0 (`match_side == (side==0)` → losowanie 20, potem
gałąź SELECTED → `rng(25)`, zgodne ze śladem). Główny podejrzany:
`loop_receive_apply` (`0x6F7B20`) — jedyna funkcja portu ustawiająca
`a[0x8EAE]=a[p+0x27]` i zerująca `0xF582`. Sprawdzić, czy natyw wchodzi
w `0x6F7B20` w tym łańcuchu i podłączyć apply w porcie. Po naprawie
replay `b` ma przejść 456.

## G4: sort listy graczy zweryfikowany oracle'em (2026-11-11, noc)

**Zrobione:** oryginalne `00945333/00945487` z komparatorem `006BD840`
uruchomione w prywatnym procesie (obraz pod zadeklarowaną bazą, trzy
absolutne operandy przeliczone) i porównane z `player_list_qsort` /
`player_list_compare`: **12 288 przypadków / 0 różnic** — równe wagi,
carrier, priorytet `0x91DE`, 2–40 pozycji i trzy precyzje x87; powtórka
identyczna, mutacja wykryta. Check `player_list_sort` w profilu core
(523 checki). [Dowody](experiments/player-list-sort-2026-11-11.json),
[narzędzie](../tools/penalty_oracle/run_player_list_sort.py).

**Wniosek:** hipoteza „permutacja remisów w qsortcie bibliotecznym różni
kolejność graczy" jest **odrzucona** — port sortuje tak samo jak
oryginał, także przy równych wagach. Rozjazd okien `h`/`i` w obiegu 0
musi pochodzić ze **stanu wejściowego sortowania** (pola zawodników
`+0x3B/+0x4D/+0x104/+0x105`, carrier `0xF582`, priorytet `0x91DE` albo
skład listy `0x8EB8`), a nie z samego sortu.

**Następny krok:** zrzucić w porcie listę i wagi w punkcie `0x6BD760`
i porównać je z natywnym przebiegiem na tej samej arenie; dopiero potem
szukać różnicy w `accumulate`/`condition_update`.

## G4: stan po sesji 2026-11-11 (noc)

**Nowe:** okno `g4-live-20261111b` (druga połowa, 40 obiegów, zegar
228–274, 32 237 RNG) — kolejka i stan fizyczny zgodne, ale rozjazd RNG
w obiegu 0 przy 456 (`0x7104CD`, 20 vs 50).

**Narzędzia:** `random.Debug_Player` — każde losowanie `DSH_DRAW` ma
granicę, miejsce i gracza; poprawione porównanie trybu na strict
less-than (`8ef1ed4`).

**Zweryfikowane i wierne:** filtr `0x1AA`, filtr pozycji piłki (nie na
ścieżce), rzut monetą `0x8EAE`, operandy trybu, stała `0.0078125`,
bramka kandydatów `0x6F4600`.

**Otwarte:** 2 × 900 dla p29 — oryginał ich tam nie ma; potrzebny ślad
stosu wywołań `loop_scan_reactions`. Do tego T15/T16 (ciągły przebieg)
i arytmetyka publikacji.

## G4: stan po sesji 2026-11-10 (wieczór)

**Zrobione:** T14 domknięte; pięć nowych okien live (w tym 23 obiegi /
17 905 RNG w oknie `a`); przechwyt bloku kierunku `0xFF100` i rekordów
klubów/nacji graczy; ślad losowań `DSH_DRAW` z miejscem wywołania;
oracle publikacji 34 560/34 560; handoff i ocena bramy.

**Otwarte (twarde):** port staje w **obiegu 0** okien `h`/`i` — kolejność
graczy po sortowaniu listy różni się od natywnej, mimo że budowa listy,
waga comparatora (0.005), priorytet `0x91DE`, carrier i znak są zgodne.
Pozostaje permutacja remisów w qsortcie (`00945333/00945487`).
Do tego: arytmetyka publikacji `006D26B0` (port nie odtwarza mieszania).

**Czego brakuje do G4:** ciągłego przebiegu 495/990 (wymaga żywego meczu)
oraz ukończenia portu publikacji.

**Doprecyzowanie (2026-11-11):** okno `g4-live-20261111b` (40 obiegów,
zegar 228–274) ma zgodną kolejkę i stan fizyczny, ale port **nie emituje
zdarzeń akcji** (natyw 49), bo wpis akcji `0x6F09F0` jest w porcie wołany
tylko ze ścieżki carriera. Oryginał woła go z kodu decyzji
(`0x7139xx–0x7142xx`, np. `0x71395C` z kodem `0xF`) — tego fragmentu
port nie ma. To pierwszy brak do uzupełnienia przed dalszymi obiegami.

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

## Audyt stanu bram (2026-11-08, po profilu z 21:37)

Ponowny profil core na drzewie po 21:37: **492/492 PASS** (wszystkie
checkery przebudowane), known-red **1/1**, `make check` **9/9**.
Bramy bez zmian: G0 i G1 zamknięte (T8 nadal deferred), G2/G4/G5 otwarte.
G3 zamknięta dla komendy 11 i **potwierdzona na bieżącym kodzie** (replay `h`:
20/20 łańcuchów, 69 obiegów, 53 963 RNG); otwarte zostaje `display dequeue`
w oknie 74. Nowe, nieudokumentowane okno `g2-live-20261108f`
(60 obiegów, 46 132 RNG, 30 wejść komendy 11) zatrzymuje port w obiegu 31
na `007135DB`; 24 729 RNG i 63/63 próbek kolejki. Publikacja `006D26B0`:
**34 560/34 560** niezgodnych. Brak wpisu `f` w manifeście i archiwum fixture.
[Raport](AUDIT-2026-11-08.md).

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

## G4: żywe okna i oracle publikacji (2026-11-08)

**Żywe przechwyty** (mecz Man Utd – Charlton, pełny zestaw flag):
`e` 128–201 (1 635 RNG), `i` 939–977 (3 993), `l` 242–292 (679),
`m` 539–605 (2 424), `n` 932–983 (5 755 — 7 pełnych obiegów). Razem
ponad 14 tysięcy uporządkowanych losowań zgodnych z żywym meczem, z
kolejką i akcjami. Okna z 2026-11-08 zatrzymują się na `007103E0`; późniejsze (`a`) idą
dalej (23 obiegi, `006DF460`), a `h`/`i` stają w obiegu 0 na kolejności
graczy. Łańcuch
prześledzony do `loop_pair_direction_input` (brak bloku `0xFF100`).

**Zamknięte luki wejścia:** osoba (`player+0x14`), limity klubu,
pogoda, kalendarz (bramka fikstury i późna bramka), blok kierunku
(collector czyta globalny graf kierunku; `0xFF100` to wyłącznie
deskryptor syntetycznej areny, nie offset natywnego meczu).

**Publikacja `006D26B0`:** oracle izolowany działa na **34 560/34 560**
przypadków (0 faultów, 70 trójek ocen; odczyt z rekordu, do którego
funkcja faktycznie pisze). Port ma pierwszy blok (ocena bazowa, korekty,
delta) i harness porównujący; pełna arytmetyka oceny jeszcze nie
przetranskrybowana.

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


## Aktualizacja wspólnej pętli — 2026-10-27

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

# Stan bieżący — 2026-11-06

## Co działa

- **G3 zamknięta dla komendy 11.** Odcinek `h`: **20/20 pełnych łańcuchów
  w jednym przebiegu** — 69 obiegów, 53 963 RNG, 139/139 próbek pierścienia.
  Dwudziesty łańcuch kończy się przejściem do komendy 9 w obiegu 68, a pierwsza
  granica wypada w obiegu 69, przed decyzją trenera `006E1090`.
- **Wspólny scenariusz kontrolowany**: pętla `006B98C0 → 007103E0 → 007109F0`
  kończy **55 z 55 obiegów** bez resetu i bez granicy; arena 1 MiB, zegar 72,
  **43 648 losowań** i guards **134/134** wykrytych przekłamań.
- **Live — druga połowa i koniec czasu**: `j` — **55/55 obiegów,
  42 364 losowania i 110/110 próbek pierścienia**, pełna zgodność
  znormalizowanej areny. `k` — 23 powroty do zegara 1015,
  port zgodny przez **23 obiegi i 18 184 RNG**, kończy okres 990 i dochodzi do
  oceny zawodnika `006D26B0`; końcowa migawka zgadza się w okresie, wyniku,
  zawodniku meczu, trzech współczynnikach resetu i 40/40 rezerwach.
- **Pełny mecz 990**: `full-regulation` — **809 obiegów**, zegar 0→1015,
  przerwa w obiegu 414, status 2 w obiegu 808, **635 439 RNG pętli
  + 110 formatera**, 1618/1618 próbek pierścienia, 426 pomiarów
  szerokości i 195/195 akcji komendy 11. Port przechodzi obieg 0
  (neutralna taktyka po restarcie) i zatrzymuje się w obiegu 5 na
  port dochodzi do `006F873D` po 5019 RNG; komentarz `0x1FEC`, `RNG(7)`, taker 7/0 i `0x21E2/0x21E1` zgodne; pierścień 11/11, display 53 okna.
- **Pozostałe odcinki live**: `c` — 40 obiegów i 31 801 RNG; `d` — 29 wykonań
  komendy 11 i przejście przerwy (539→495, 495→990, `AL=4`, 0–2); `g` — 110
  próbek pierścienia i 216/216 bajtów formatera; `i` — 39 wykonań komendy 11,
  10 obiegów i 12 łańcuchów do `006E1090`.
- **Wykonanie akcji `006FAD40`** i komenda 11 działają w głównej ścieżce: wynik,
  posiadanie i następna akcja zgodne; `006BD930` jest przechodzone w `k` przy
  zegarze 1015, z czterema dodatkowymi losowaniami (`006CE460(0)`).
- Po poprawkach `j` przeszło **314/314 korpusów pętli** oraz dziewięć
  pakietów w `make check`. Wcześniejszy pomiar pozostałych testów core
  dał 141/141. [Raport](experiments/regression-nonloop-core-2026-11-06.json)
- EXE `0c78e7da…`, `test.sav` i tablica RNG bez zmian; Ghidra 8089 działa.

## Co blokuje G2

Przerwa i stan po wznowieniu zgadzają się w krótkim odcinku
`halftime-edge`. T10 ma już ciągły pomiar 990 jednostek (809 obiegów,
status 2), ale port dochodzi do `006F873D` po 5019 RNG; później blokuje publikacja `006D26B0` (99 RNG).

| Brama | Stan | Warunek pozostały do odbioru |
|---|---|---|
| G0 | zamknięta | 455/455 core w przebiegu z 2026-11-05 (jeden segfault kompilatora powtórzony zielono) + known-red 1/1; zachować repro |
| G1 | operacyjnie zamknięta z T8 deferred | te same wejścia live i port/live; brak wspólnego stanu startowego minuty |
| G2 | otwarta | **55/55 obiegów live** z pełną areną w `j`, przerwa i wznowienie w `halftime-edge` oraz pomiar pełnego meczu 990 (809 obiegów, status 2). Port dochodzi do obiegu 5 (`006F873D`) po 5019 RNG |
| G3 | zamknięta dla komendy 11 | **20/20** pełnych łańcuchów w odcinku `h`. Pierwsza granica po nich to decyzja trenera `006E1090` |
| G4 | otwarta | koniec regulaminowego czasu: port dochodzi do `006D26B0`, migawka zgodna w okresie, wyniku, MOTM, 3 współczynnikach i 40/40 rezerwach; przerwa i regeneracja 480/480; brak przepisów i pełnego stanu zawodników; pomiar 990 gotowy, port dochodzi do `006F873D` po 5019 RNG |
| G5 | otwarta | brak dwóch pełnych meczów porównanych na poziomie zdarzeń, stanu i RNG |

## Następne

1. Rozszerzyć tracer o RNG z innych wątków (tid/site/stan): oracle pokazał, że `0090CFC0(36818,2)` zużywa 1 wpis, więc brakujące 4 jednostki to ukryte losowania wątku 496; potem ponowić capture i dopiero wracać do coach gate; szkic pętli w `build/refactor-continuation-wip.patch`, a potem
   dojść do przerwy i wznowienia w ciągłym przebiegu 990 jednostek.
   Pomiar `full-regulation` jest gotowy; port przechodzi obieg 0.
2. Domknąć końcówkę regulaminową `006D26B0` do natywnego statusu 2.
   Oryginał wykonuje jeszcze 99 losowań, pierwsze przy `006D30B0`.

**Blokada architektoniczna (2026-11-06):** kontynuacja tego samego
korzenia po odbiorze (stan 7) wymaga pre-clock/restart bez
`clock_tick`; wszystkie warianty zawrócenia pętli albo są odrzucane
przez Odina, albo przesuwają zegar (20–21 vs 14). To wymaga refaktoru
`match_loop_step`, nie kolejnej granicy. Stan: 5019 RNG, `006F873D`,
`g2_full_match_complete=false`.

Lista zależności: [CRITICAL-PATH.md](CRITICAL-PATH.md).

# Audyt 2026-10-26 (historyczny, commit `f42aa52`)

Ocena z tamtego audytu i dowody: [AUDIT-2026-10-26.md](AUDIT-2026-10-26.md).

**Następny krok T9 wykonany:** [rzeczywisty prefiks pętli](functions/match-loop-prefix.md)
łączy wejście, zegar, energię, statystyki i prefiks kondycji. Oracle x86:
36 przypadków, cały 1 MiB i PRNG, 0 różnic; granica `006F4C62`.
`units55` kończy po jednej próbie na pierwszej granicy (`006B9BEC` dla
migawki decyzji), bez fikcyjnych 55 jednostek. G2 nadal otwarta.
Pełna przebudowa regresji po tych zmianach: **139/139 PASS** —
[raport](experiments/regression-loop-prefix-2026-10-26.json).

**Po audycie:** [regresje naprawione](REGRESSION-FIXES-2026-10-26.md),
core **138/138**, dawny case 63 przechodzi na bieżących źródłach.
[Nowy port/live](PORT-LIVE-2026-10-26.md): 4 rzeczywiste wywołania,
135 RNG, 0 różnic; 78 mutacji wykrytych. Zakres: `007110BB..00711A87`,
nie ciągła minuta. T8 i G2/G3 pozostają otwarte.

Mamy porty funkcji i lokalne kompozycje, ale nadal brak ciągłej symulacji
pięciu minut i pierwszej klasy akcji porównanej end-to-end z oryginałem.
Nie podnosimy historycznego szacunku ~30% etapu 5 za liczbę commitów/helperów;
ten audyt nie wylicza nowego procentu.

## Co działało (stan z audytu)

- Core: 139/139 kontroli; dziewięć pakietów kompiluje się.
- Comparator: 6/6 mutacji; loader fixture z powtarzalnym digestem,
  40 zawodników/22 taktyki/216 komórek/2 kluby/96 wpisów.
- Caller wyboru i ciągłe fragmenty decyzji; pomocniki zegara/kolejek,
  kontrola okresów, reset/statystyki, części dispatchera i selekcji.
- Porty wyniku/następstwa akcji, posiadania, prób, energii, komentarza
  i wpisu kolejki; lokalne kompozycje `position_chain` i `emit_action`.
- Ghidra 8089 i dekompilacja działają; hash EXE zgodny z manifestem.

## Co blokowało kolejny gate (stan z audytu)

1. Starszy `match_step` pozostawał przekrojem decyzji do `006CFE10`.
   Nowy `match_loop_step` zaczynał od rzeczywistego wejścia `006B98C0`,
   ale nie dochodził do dispatchera.
2. `units55` używał nowego wejścia i zatrzymywał pierwszą granicę:
   1 próba, 0 jednostek na migawce; pełne 55 jednostek pozostało do odbioru.
3. Fixture pochodzi z decyzji przy zegarze 990 i wyniku 2–1; zegar przekroju
   ustawiany jest na 0. Live i port nie mają wspólnego stanu startowego.
4. Skutki okresów i część selekcji/wykonania akcji nadal były granicami.
5. Pokrycie pętli wymagało korekty: pełny graf ma 51 bezpośrednich callees;
   stare 25/50 i listy JSON są niespójne. Nie używamy 50% jako wyniku audytu.

## Regresje i dowody (stan z audytu)

- [Core 139/139 po pełnej przebudowie](experiments/regression-loop-prefix-2026-10-26.json).
- [Case 63 po poprawce](experiments/case63-fixed-2026-10-26.json): trzy
  korpusy po 422 przypadki i dwa wykryte uszkodzenia kopii korpusu.
- Wszystkie 115 checkerów Makefile w core; `tactic-lookup` zielony.
- [Port/live](experiments/port-live-20261026-result.json): 4/4, 135 RNG,
  0 różnic, identyczny replay, przywrócone instrukcje.
- [Ghidra i pełny graf pętli](experiments/audit-ghidra-2026-10-26.json).
- [Historyczne porównanie port/live](experiments/g1-compare-2026-10-25.json):
  różne scenariusze, `partial_blocked_same_state`.
