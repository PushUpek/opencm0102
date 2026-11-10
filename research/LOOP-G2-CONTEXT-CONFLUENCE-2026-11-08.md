# G2 — 26 pełnych obiegów bez wyboru brakującego kontekstu

Na zapisanym `g4-live-20261108i` port przechodzi teraz **26 pełnych obiegów**,
wcześniej 25. Zegar **939→973**, **20 607 zgodnych losowań RNG**, **52/52 próbek
pierścienia oraz pól fizycznych**. Następne rzeczywiste wejście rozszerza
zgodny prefiks do **20 616 RNG i 53/53 próbek**. Nie utworzono nowego pomiaru
live, końcowej areny ani brakującego powrotu.

**G2 otwarta.** Bieżąca granica to `006DF460` w obiegu o indeksie 26, przed
RNG `006C59CA`. Zegar następnego obiegu nie został zwiększony. Wymagane jest
przygotowanie taktyczne wznowienia: brakuje zapisanych zależności trenerów,
menedżerów i seeda. To ta sama klasa braków, którą opisano dla okna l;
nie zastąpiono ich bieżącym stanem procesu ani rekordami innego meczu.

## Dlaczego można było przejść 006E9B8A

Brakujący predykat `005C6710` pozostaje nieznany. W osiągniętym starciu
komenda 19 dawała dwie możliwości bajtu siły: **1 lub 0**. Pozostałe wyniki
helpera, zapisy zawodników oraz RNG były wspólne. Port zachowuje teraz obie
możliwości dla udanych komend 19/33/34; inne komendy nadal zatrzymują się,
jeżeli rzeczywiście potrzebują tego kontekstu. Te trzy komendy nie mają
zależnego od siły końcowego skalowania energii.

Adapter starcia posiadacza piłki rozstrzyga obie możliwości przez istniejący
czysty `action_direction_apply`. Kontynuuje wyłącznie, gdy identyczne są
**całe rekordy obu zawodników, flaga, float, liczniki i uporządkowany RNG**.
Porównania na kopiach stanu nie zgłaszają dodatkowych wywołań obserwatorowi;
wspólny efekt wykonywany jest na rzeczywistym strumieniu dokładnie raz.
Gdy efekty się różnią, granica to `006F142F`, przed wywołaniem `006CFCD0`.

Drugi odczyt siły w tym adapterze to `s8(score) > RNG(7)+2`. Obie możliwości
muszą być <=2, co gwarantuje fałsz dla dowolnego prawidłowego losowania.
Inaczej adapter zatrzymuje się na `006F13D5`. Jest to celowo ograniczona
domena: nie wybiera kontekstu na podstawie późniejszego natywnego wyniku.
Bajt w diagnostycznym scratch może reprezentować jedną z możliwości;
wszystkie dalsze odczyty tego bajtu w tej ścieżce są już rozstrzygnięte,
a rzeczywiste zapisy i RNG są wspólne.

## Dalsza ścieżka rzeczywistego obiegu

Wybór wykonawcy bliskiego rzutu wolnego typu 6 korzysta z istniejącego
selektora typu 6/7, z rzeczywiście przechwyconymi wskazaniami menedżera.
Rodzaj komentarza i jego argumenty zachowują reguły typu 6.

Kontynuacja po zwykłym faulu korzysta z istniejącego
`loop_dribble_foul_tail`: te same komentarze, `006BB8D0` (skalowanie energii
drużyny) i próby dyscypliny `00716E10`. Dla tego adaptera podstawowy komunikat
to `1F79`, więc dodatkowy warunek dla `1F7A` nie występuje. Nowy pełny powrót
jest potwierdzony rzeczywistymi próbkami serii oraz RNG. Nie porównano całej
areny po tym powrocie.

Przed kolejnym wznowieniem zrealizowano także RNG(6) po 60. minucie.
Niezerowe losowanie omija opcjonalne późne zmiany; zero nadal zatrzymuje się
na `006C55ED` przed niezaimplementowanym skanowaniem. W zapisanym i występuje
gałąź niezerowa, po której wykonanie dochodzi do brakującego kontekstu
przygotowania wznowienia `006DF460`.

## Sprawdzenia oryginału i mutacje

Nowy oracle wykonuje po **24 576 natywnych przypadków** dla siły i siły-1,
razem **49 152**. Obejmuje PC24/53/64, aliasowanie zawodników, ujemne wartości
i zawijanie bajtu, kartki, różne zegary, pełne rekordy i rzeczywisty RNG.
Oryginalny ABI, CW/TOP i zakres zapisów pozostają zachowane. Każdy profil
powtórzono bajtowo identycznie; domyślny wcześniejszy korpus pozostał bez zmian.

W parach oryginalnych wyników **22 437** ma wspólny efekt, **2139** różny.
Port klasyfikuje je bez różnic; żadne porównanie spekulacyjne nie emituje
wywołań obserwatora. Drugi profil jest dodatkowo sprawdzany niezależnie.
Mutacja natywnego wyjścia jest wykrywana.

Rozszerzony checker kierunku zachowuje **98 304/98 304** natywnych przypadków
i sprawdza **123** przypadki odroczonej siły: właściwa możliwość odpowiada
oryginalnemu wynikowi dla konkretnego predykatu z tego wiersza. Pozostałe
brakujące zależności zachowują wcześniejsze granice.
[Oracle i hashe](experiments/direction-apply-confluence-2026-11-08.json).

Pełne prefix26 i częściowe partial20616 mają dwa osobne sprawdzenia core.
Wykrywane są mutacje RNG na indeksie **20 610**, pola fizycznego na ostatnim
wejściu, granicy i flagi nieznanego kalendarza. Cofnięcie obsługi do poziomu
110 zatrzymuje okno na poprzednim `006E9B8A` po 25 pełnych obiegach.
[Raport mutacji](experiments/g4-live-20261108i-context-confluence-mutations.json).

## Zgodność wcześniejszych okien

Poziom obsługi 111 jest metadanymi replayu, nie natywnym polem gry. Starsze
pochodne okna zachowują poziom 110 i swoje pierwotne granice. Ich konteksty
refresh nie są przepinane do innej areny: nowe przygotowania używają
`*.loop-refresh-v111.json`, wcześniejsze `*.loop-refresh.json` pozostają
zgodne bajtowo z archiwami dla i/l/n. Wiązanie SHA256 nadal obejmuje całą
początkową arenę. Dla nowych częściowych okien sprawdzana jest naturalna
granica; oczekiwany adres nie steruje wcześniejszymi wywołaniami.

Pozostałe canonical replaye zachowują wynik: e 1/1635, l 3/2255, m 2/2428,
n 14/11038 oraz full-regulation 176/139199 (pełne zgodne obiegi/dłuższy RNG).
L ma także trzy osobne losowania renderera. Refresh nadal różni się pierwszy
raz w obiegu 55, RNG 44554 przy `00711EFC`: port 5386, natywny 5322.
Późniejsze 63 powroty portu nie są 63 zgodnymi obiegami.

## Odtwarzanie

```bash
python3 -B tools/penalty_oracle/run_direction_apply_confluence.py
python3 -B tools/runtime_probe/check_loop_series_capture.py g4-live-20261108i
python3 -B tools/runtime_probe/prepare_loop_prefix_window.py g4-live-20261108i 26
python3 -B tools/runtime_probe/prepare_loop_partial_window.py g4-live-20261108i
odin build tools/check_loop_prefix -o:speed -out:build/g2-context-confluence-loop-checker
python3 -B tools/runtime_probe/check_context_confluence_window_mutations.py
python3 -B tools/audit/run_checks.py --only direction_apply_confluence --only direction_apply_confluence_other --only loop_g4_live_20261108i_prefix26 --only loop_g4_live_20261108i_partial20616
```

Canonical replay nadal kończy się kodem 3 na jawnej granicy. Pochodne okna
kończą się zerem. G2 wymaga dalszej zgodności i pełnych zależności; samo
zwiększenie liczby pełnych obiegów nie zamyka bramki.

## Końcowa kontrola i archiwum

**477/477 core PASS**, bez błędów, brakujących korpusów lub pominięć.
[Końcowa regresja z hashami wejść](experiments/regression-g2-context-confluence-core-2026-11-08.json).
Po pełnej kompilacji ponowiono cały profil na tych samych plikach binarnych,
po poprawieniu ścieżek do osobnych kontekstów refresh i liczby RNG pełnego
okna. Zachowano pierwszy raport kompilacji i hashe wszystkich plików
binarnych oraz źródeł; końcowy przebieg i te hashe są zgodne.
[Pochodzenie kompilacji](experiments/g2-context-confluence-build-provenance-2026-11-08.json).
**9/9 pakietów `make check` PASS**; Python, `git diff --check`, hash EXE i
hashe źródeł nowego raportu natywnego są poprawne.

Pakiet: `research/fixtures/loop-g2-context-confluence-2026-11-08.zip`.
Zawiera surowy zrzut i, nowe pochodne okna, korpusy natywne, raporty,
źródła oraz diff roboczy. Pięć wcześniejszych archiwów pozostaje niezmienione
i jest wskazane hashem. Nie dołączono prywatnego EXE ani wszystkich starych
wejść całego profilu core. CRC i SHA256 każdego członka sprawdzono.
[Manifest archiwum](experiments/loop-g2-context-confluence-archive-2026-11-08.json).
