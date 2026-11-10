# G2 — nowy odcinek drugiej połowy i graf ligi (2026-11-08)

Po naprawach ocen z [poprzedniego kroku](LOOP-G2-KEEPER-2026-11-08.md)
nagrano dalszy rzeczywisty odcinek Man Utd–Blackburn, `g2-live-20261108b`:
**60 pełnych obiegów**, zegar **499→567**, okres 990, **46 314 RNG**,
**120 kompletnych próbek 40×446 bajtów**. Oba końce zatrzymano i odczytano
dwukrotnie. Jest końcowa arena i końcowy rejestr dla całych 60 obiegów.
Przywrócono **6/6 breakpointów** i odłączono debugger. Nie jest to pomiar
samego przejścia przerwy ani kontynuacja odtworzonego stanu Odina.

[Audyt pełnych rekordów](experiments/g2-live-20261108b-full-players.json).
Żaden bajt graczy nie zmienił się pomiędzy powrotem obiegu a kolejnym
wejściem. Odcinek nie zawiera wywołań renderera, pomiarów szerokości ani
losowań wywołującego; do replayu nie dopisano metryk czcionki na podstawie
domyślnego wyboru fontu.

## Aktualny replay

**10 pełnych obiegów**, zegar **499→517**, **7612 RNG**. Dłuższy fragment:
**7617 RNG**, **21/21 próbek** kolejki i pól fizycznych, granica **006DF8A0**
przed zegarem kolejnego obiegu; następne natywne losowanie **006C59CA**.
[Replay](experiments/g2-live-20261108b-gate-check.json),
[pełne okno](experiments/g2-live-20261108b-prefix10-window.json),
[fragment](experiments/g2-live-20261108b-partial7617-window.json).

Osobna [diagnostyka pełnych rekordów](experiments/g2-live-20261108b-flight-full-player-comparison.json)
potwierdza **21/21 próbek po 17 840 bajtów**, pierwsza różnica `null`.
[Mutacja](experiments/g2-live-20261108b-flight-full-player-mutation.json)
wykrywa bit zmieniony w próbce 1, graczu 0, polu `+35`; pochodny pakiet
przywrócono, surowy zapis pozostaje bez zmian.

W nowym odcinku podłączono pionowe wyjście piłki przez istniejący port
`006CD490`, także wtedy, gdy wywołuje go przesunięcie piłki z `006BBE40`.
Granica i jej jawne punkty diagnostyczne starszych trybów są zachowane.
Przygotowanie wejścia sprawdza i normalizuje dodatkową fizyczną kopię
rekordu fikstury dokładnie tak samo jak `meta`: równość adresu, rozmiaru
i wszystkich 80 bajtów jest wymagana. Wcześniej surowa kopia nadpisywała
już znormalizowane wskaźniki klubów, co prawidłowo odrzucał refresh.

## Zebrane i brakujące zależności

Rejestrator ma nową opcję `--restart-domestic`. Do fizycznych rekordów obu
zatrzymanych końców dodaje fiksturę, slot ligi, jej obiekt, nagłówek tabeli
statystyk i komplet 20 rekordów po 118 bajtów; łącznie **25 rekordów / 3846
bajtów**. Nie przekazuje wyniku `004A4850`. Dane są dwukrotnie odczytywane,
przed użyciem sprawdzane są zakresy i maksymalnie 128 zespołów. Próbny
odczyt na ekranie przerwy posłużył tylko do weryfikacji rejestratora,
nie został użyty jako wejście wcześniejszego nagrania.

Granica `006DF8A0` jest teraz zaopatrzona w surowe dane statystyk, ale kod
gałęzi krajowej nadal wymaga portu. Dalsza analiza `006DF9FC` pokazała także
odczyty `league_object+3E` i `competition+69`, wykraczające poza pierwotny
odczyt. Kolejny wariant rejestratora odczytuje odpowiednio 64 i 107 bajtów.
Nie uznano tych brakujących pól za zera ani nie połączono późniejszego stanu
gry z wejściem `g2-live-20261108b`. Dalszy mecz jest przygotowywany z tym
rozszerzeniem.

**G2 otwarta.** Pełna końcowa arena 60 obiegów jest zapisana, lecz port
nie doszedł do jej porównania. Nie sumować tego okna z 50 obiegami początku
tego meczu ani z 76 obiegami starszego nagrania.

## Regresja i utrwalenie

**488/488 core PASS**, bez błędów, brakujących korpusów lub pominięć;
**9/9 pakietów `make check` PASS**. Pierwsza pełna kompilacja miała
487/488: checker błędnie wymagał przygotowania kondycji po ostatnim
obrocie okna prefix10. Oryginalna ścieżka wyjścia piłki przez `006B9F5F`
wykorzystuje pozostały czas obiegu i wraca wcześniej; zapisany zegar
zmienia się 508→517, bez wywołań przygotowania zawodników. Checker
rozpoznaje tę drogę wyłącznie dla ciągłego zwykłego powrotu z aktywnym
wznowieniem, pełnym przebiegiem energii, zerem wywołań graczy/kondycji
i wielojednostkowym skokiem zegara. Nadal wymaga rzeczywistych próbek,
zegara i wszystkich uporządkowanych losowań.

Po tej zmianie zbudowano ponownie **332/332** sprawdzenia używające tego
checkera, a następnie wykonano cały profil na sprawdzonych kompilacjach.
[Pełna regresja](experiments/regression-g2-domestic-capture-core-2026-11-08.json),
[kompilacja checkera](experiments/regression-g2-domestic-capture-loop-rebuild-2026-11-08.json),
[pochodzenie kompilacji](experiments/g2-domestic-capture-build-provenance-2026-11-08.json).

Pakiet: `research/fixtures/loop-g2-domestic-capture-2026-11-08.zip`;
[manifest](experiments/loop-g2-domestic-capture-archive-2026-11-08.json).
Surowe dane, źródła akwizycji odpowiadające jej pierwotnym hashom oraz
bieżące źródła są zachowane osobno. Pakiet nie obejmuje prywatnego EXE
gry ani wszystkich historycznych korpusów profilu core. Poprzednie archiwa
pozostają nienaruszone.
