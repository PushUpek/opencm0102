# G2 — 25 pełnych obiegów zapisanego okna i

Pracowano wyłącznie na zapisanych zrzutach. `g4-live-20261108i` przechodzi
z **4 do 25 pełnych obiegów**, zegar **939→964**, **19 988 zgodnych RNG**,
**50/50 próbek kolejki i pól fizycznych**. Dalszy fragment ma **20 588 zgodnych
RNG**, 25 pełnych obiegów i **51/51 próbek** (ostatnia to rzeczywiste wejście
w obieg 26). Nie dopisano powrotu ani końcowej areny.

**G2 pozostaje otwarta.** Następna granica to `006E9B8A` w obiegu o indeksie
25, przed natywnym RNG `006EA117`. Tutaj wynik rzeczywiście zależy od grafu
`005C6710`, którego ten zrzut nie zawiera. Zegar portu zdążył przejść 964→965;
nie oznacza to ukończenia obiegu. Nie podstawiono pustego grafu ani danych
z innego meczu. Zapisane fixture+14 jest niezerowe (`0432DFAC`), więc nie daje
też dowodu na stały fałsz warunku.
Audyt rekordów wejściowych i wyjściowych e/i/l/m/n potwierdza brak odczytów
`00AE2C74` oraz `00AE2378`, także w zagnieżdżonym refresh. Rekord klubu jest
zachowany, lecz nie zastępuje globalnego kontekstu.
[Pokrycie wejść](experiments/g2-calendar-direction-input-audit-2026-11-08.json).

## Zmiany i dowody

Brak kalendarza jest teraz jawnym `calendar_unknown`; przechwycona pusta
tabela nadal pozostaje znanym pustym wejściem. `decision_fixture_gate`
może pominąć odczyt kalendarza tylko dla poprawnego bezpośredniego liścia,
poprawnego indeksu i identycznych wyników obu końcowych gałęzi logicznych.
Nie tworzy wartości tabeli, nie wykonuje przejścia po rodzicach i nie
akceptuje błędnego indeksu. Oryginalny helper nie zmienia stanu ani RNG.

Oracle oryginału porównuje **32 768 przypadków dla każdego z dwóch
kalendarzy** (wszystkie pary dwordów wyzerowane albo zablokowane), łącznie
**65 536 porównań bez różnic**. Przy nieznanym kalendarzu: **1881** przypadków
rozstrzygniętych, **1840** nadal wymagających danych, **11 163** kontroli
odrzucających znane puste tabele, brak indeksu lub przejście po rodzicu.
Reszta przypadków kończy się przed tym brakującym odczytem albo jest poza
domeną uproszczenia. Zwykły profil korpusu pozostał bajtowo identyczny.
Oba profile powtórzono, a mutacje natywnych wyników są wykrywane.
[Raport](experiments/decision-calendar-lazy-2026-11-08.json).

Pierwszy adapter kierunku odbioru używa teraz istniejącego kontraktu
nieznanego kontekstu, tak jak pozostałe adaptery. Dopuszcza wyłącznie wyniki
niezależne od predykatu `005C6710`; zależne pozostają jawną granicą. Nie
zmieniano kernela geometrii. Jego dotychczasowy korpus ma **98 304 przypadki**
i sprawdza obie wartości predykatu. Przy replayu częściowym oczekiwana granica
kontekstu jest porównywana z naturalnym zatrzymaniem; nie wymusza dawnego
punktu kontrolnego przed wcześniejszymi wywołaniami niezależnymi od grafu.

Odtworzono późny niegłówkowy odbiór: iloraz liczników `q+5 / q+4` z zapisem
f32 i aliasem bajtu stosu, kontrolę minuty oraz warunki komentarza `21CD`
(wynik przeciwnika, próg 0.725, ocena, licznik i znacznik `FD`). Znacznik
ustawia się dopiero po udanym dodaniu komentarza. Gałąź główkowa pozostaje
na swojej dotychczasowej granicy. Kernel ilorazu sprawdzono wyczerpująco:
**196 608/196 608** par bajtów dla PC24/53/64, także dzielnik zero; zachowano
rekord zawodnika oraz CW/TOP. Powtórzenie identyczne, mutacja bitu wykryta.
Ten oracle dowodzi obliczenia ilorazu, nie całego komentarza.
[Raport](experiments/reception-success-ratio-2026-11-08.json).

## Regresja zapisanych okien

| Źródło | Pełne zgodne obiegi | Dłuższy prefiks RNG | Granica |
| --- | ---: | ---: | --- |
| g4-live-20261108e | 1 | 1635 | 006D0980 |
| g4-live-20261108i | 25 | 20588 | 006E9B8A |
| g4-live-20261108l | 3 | 2255 | 006DF460 |
| g4-live-20261108m | 2 | 2428 | 006E9B8A |
| g4-live-20261108n | 14 | 11038 | 006D0980 |
| full-regulation 20261106 | 176 | 139199 | 006EECB0 |

W l nadal są osobno trzy obliczone losowania renderera. Refresh 20261107 ma
55 pełnych zgodnych obiegów, potem pierwszą rozbieżność RNG 44554 przy
`00711EFC`: bound portu 5386, natywny 5322. Kolejne powroty portu nie są
kolejnymi zgodnymi obiegami. Zmiany w i nie naprawiają tej rozbieżności.

Pochodne okna i mają osobne sprawdzenia core: pełne prefix25 i partial20588.
Baseline przechodzi dla obu. Celowe uszkodzenie RNG na indeksie **20 000**,
pola fizycznego na ostatnim wejściu, oczekiwanej granicy oraz odebranie
flagi nieznanego kalendarza kończy się kodem 3. Ostatni wariant wraca do
starego zatrzymania po 4 obiegach i 3993 RNG.
[Mutacje](experiments/g4-live-20261108i-calendar-window-mutations.json).

Zgodność próbek dotyczy pierścienia, 40 bajtów player+10A i 216 liczników
komórek, poza RNG i metadanymi obiegów. To nie jest porównanie wszystkich
bajtów końcowej areny ani domknięcie zwykłego okna G2.

## Odtwarzanie

```bash
python3 -B tools/penalty_oracle/run_decision_calendar_lazy.py
python3 -B tools/penalty_oracle/run_reception_success_ratio.py
python3 -B tools/runtime_probe/check_loop_series_capture.py g4-live-20261108i
python3 -B tools/runtime_probe/prepare_loop_prefix_window.py g4-live-20261108i 25
python3 -B tools/runtime_probe/prepare_loop_partial_window.py g4-live-20261108i
odin build tools/check_loop_prefix -o:speed -out:build/g2-calendar-loop-checker
python3 -B tools/runtime_probe/check_calendar_window_mutations.py
python3 -B tools/audit/run_checks.py --only decision_calendar_lazy --only reception_success_ratio --only loop_g4_live_20261108i_prefix25 --only loop_g4_live_20261108i_partial20588
```

Canonical replay kończy się kodem 3 na jawnej granicy; pochodne sprawdzenia
kończą się zerem. Archiwalny snapshot raportu użytego do partial20588 pozostaje
osobnym wejściem pochodzenia i nie zależy od przyszłych zmian raportu głównego.

## Końcowa kontrola i pakiet

**473/473 core PASS**, bez błędów, pominięć lub brakujących korpusów.
[Raport core](experiments/regression-g2-calendar-lazy-core-2026-11-08.json).
**9/9 pakietów `make check` PASS**. Składnia narzędzi Python, hashe źródeł
obu raportów natywnych, hash oryginalnego EXE i `git diff --check` poprawne.

Pakiet `research/fixtures/loop-g2-calendar-lazy-2026-11-08.zip` zawiera wejścia
nowych sprawdzeń, surowy zrzut i, oba pochodne okna, raporty, disassembly
późnego odbioru, źródła i diff roboczy. Cztery wcześniejsze pakiety pozostają
niezmienione i są wskazane hashem. Nie dołączono prywatnego EXE ani wszystkich
historycznych wejść całego core. CRC i SHA256 wszystkich członków sprawdzone.
[Manifest archiwum](experiments/loop-g2-calendar-lazy-archive-2026-11-08.json).
