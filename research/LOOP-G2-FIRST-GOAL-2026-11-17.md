# G2: pierwszy zakończony obieg z golem — 2026-11-17

**G2 pozostaje otwarta.** Na niezmienionym pełnym zapisie
`g2-complete-20261116a` port przeszedł z70 do **210 pełnych obiegów**,
clock0→292, **165050 RNG** w zamkniętym oknie. Pierwszy gol jest w root167;
porównanie przechodzi przez jego wyjście, wyświetlenie komentarzy i wznowienie.
Z początkiem root210:165058 zgodnych RNG i **421 pełnych próbek zawodników,
kolejki i fizyki bez różnic**. Brak rozjazdu RNG przed zatrzymaniem.

[Zakończony prefiks210](experiments/g2-complete-20261116a-coach119-prefix210-window.json),
[pełne rekordy portu](experiments/g2-complete-20261116a-goal210-final-20261117-full-player-comparison.json),
[pełny gate](experiments/g2-complete-20261116a-coach119-gate-check.json).
To nie jest porównanie całej areny po golu ani własnego HT/FT.
Osobne porównanie callera do wejścia root210:22/22 losowania pomiędzy
obiegami i liczby91 wywołań pomiaru szerokości są zgodne, także po golu.
[Renderer prefiksu](experiments/g2-goal210-caller-prefix-2026-11-17.json).

## Korzyść i odroczony faul

006F8427 zapisuje rzeczywiste argumenty006BB9A0 do pending-slot, zeruje
wynik kierunku i wraca do istniejącej ścieżki. Obsłużony wariant extra=0.
Drugi zawodnik jest surowym, przeliczonym wskaźnikiem z tej samej areny.
Nie dostarcza się natywnej decyzji o korzyści ani gotowego stanu slotu.

006BB19A korzysta z istniejącego, osobno zweryfikowanego006EA4E0 poprzez
action_direction_apply. Zapisuje wynikowy flag w475A, zachowuje kolejność
komentarzy20FC..2107, próbę7, pozycję zapisaną w slocie i restart6/7/5.
Oryginalny jump table wybranych komend kieruje wprost do czyszczenia slotu,
pomijając protest i skalowanie. Obsługa kartek oraz protestu nadal ma jawne
granice; nie zostały zastąpione wynikiem false.

## Wybór akcji i strzał

Wybrany kolega w dispatcher case1 trafia do istniejącego006FA250 z pięcioma
rzeczywistymi argumentami. Stary częściowy fragment opisywał inne miejsce
w kodzie i powodował bound0 zamiast85 w root82. Ten rozjazd jest zachowany
w raporcie pending-pair2; końcowe porównanie nie ma go.

Własna połowa boiska kieruje0071364E/0071365B wprost do fallbacku;
nie wykonuje próby skrzydłowego RNG120. To usuwa rozjazd w root139.
Rzeczywisty0071370E korzysta z istniejącego wyboru celu006FA490.
Odrębny wynik selection oddziela tę ścieżkę od nieprawidłowych danych.

Po chybieniu00703D3B korzysta z istniejącego007172D0 i odświeżenia zawodnika.
Podział signed multiply-high odpowiada truncate(-penalty/50) na całej
osiągalnej dziedzinie0..200:201 sprawdzeń statycznych/0 różnic, osobno od
natywnego dowodu pętli. Dodano też atrybucję presji00706060 dla jednej osoby
oraz ścieżkę grupową2132. Dwuosobowy wariant z dodatnią próbą pozostaje
granicą007060B4.

## Gol, historia i renderer

Pierwszy gol zawodnika z początkowego składu przechodzi uporządkowane testy
signed16 liczników3D/3F/41/43/45 do200A..2012. Nie jest wymuszany wariant
rezerwowego2010. Wcześniejszy ligowy17e i jego sondy pozostają zachowane.

Kontekst118 dołącza dokładne46 bajtów dwóch surowych rekordów story z wejścia.
Zachowuje kolejność i duplikaty; parent_id pochodzi z rekordu wskazanego przez
player+F9. NIL bez potwierdzonego managera pozostaje nieznany. Tablica pusta
z potwierdzonym managerem jest odrębnym stanem. Model00717470 i CRT bsearch
pozostają istniejącymi, sprawdzonymi implementacjami. Flaga21B6 ma rzeczywisty
zapis do match+BF2+side*4000.

Kontekst119 zachowuje wykazany surowymi bajtami graf tabeli ligi z NULL
league+8. Poprzedni normalizer nie tworzył DOM1 bez obiektu statystyk.
Przeliczenie uwzględnia alias league/direction-human-context: jego+4 jest
typowanym wskaźnikiem konkurencji. Nie zakłada się pustych standings na
podstawie braku rekordu.

00708D16..00708E81 korzysta z lokalnego score_context sprzed gola, z
inkrementacją jego pierwszego bajtu jak w0070847E. Ponowne obliczenie po
publikacji błędnie przewidywałoby kolejny gol agregatu. Po właściwych próbach
5/minuta/50 i reakcjach narodowych ustawia stronę przeciwną, zeruje carrier,
ustawia restart8 oraz1CA=0 i kończy dispatcher.

Pierwszy komentarz `GOAL FOR <tc>!!` odsłonił brak markera kapitalizowanego
zespołu.006D8193..006D81E4 wykonuje wielkie litery przez0090C2D0; nie ma
losowania name-mode. Obsługa c/C zachowuje wejściowy tekst dla pomiaru
szerokości. Po poprawce porównanie przechodzi poza root168 do210.

## Trener i kolejna granica

Wygenerowani zawodnicy z id>=staff_limit nie mają rekordu regeneracji.
Oryginalne0062C590/0062ED70 zwracają przed jego odczytem. Adapter nie wymaga
wtedy wiersza, a observer nie zapisuje do nieistniejącego rekordu. Brak
wiersza dla id w zakresie nadal jest błędem; zimna regeneracja nadal ograniczona.

PolitykiA0CB/A1CB wyłączają premię80000 za trzy preferencje zespołu.
Całe oryginalne006E2F20 i jego rzeczywiste callees: **49152 przypadki,
trzy precyzje x87,0 różnic**, powtórzenie identyczne, CW/TOP zachowane,
3 mutacje wyniku/wiersza/dat wykryte. Zmieniono wyłącznie kontrolowane surowe
parametry generatora istniejącego oracle, nie ciało oryginału ani jego wyniki.
[Raport](experiments/coach-preference-score-2026-11-17.json).

Preflight zastosowania składu pozwala119 na permutację aktywnych pozycji;
przed zapisem sprawdza wszystkich kandydatów. Nie obsługuje wejścia z ławki
ani usunięcia aktywnego gracza. W tym meczu root210 wymaga rzeczywistej
zmiany15904→15912 i kilku przestawień, dlatego port zatrzymuje się **006E141A**
przed tymi zapisami. Sam wariant permutacji bez zmiany nie jest osobnym
dowodem wykonania tego obiegu.

## Walidacja i dalsze prace

Regresja368 wpisów: **361 PASS /7 KNOWN-RED /0 FAIL**. Obejmuje zachowane
ligowy122, okno60, B257, D172, F partial154732, nowy prefiks210 oraz obie
rodziny polityk oceny trenera.9 pakietów make check PASS.
[Regresja](experiments/g2-goal210-regressions-2026-11-17.json).

Nie zmieniono oryginalnego EXE ani surowej akwizycji.114 i wejściowe115..117
pozostają niezmienione;118/119 są osobnymi wyprowadzeniami z tego wejścia.
Są to nadal areny wejściowe. Terminalna arena i stan rejestru nie mogą być
wymyślone z późniejszego przebiegu lub zastąpione stanem portu.
Pakiet23: [manifest](experiments/loop-g2-first-goal-archive-2026-11-17.json).
Wszystkie poprzednie22 pakiety pozostają wymagane i niezmienione.

Dalej: zastosowanie zmiany006E141A..006E1933, dodanie006CDD00 i usunięcie
006CDD50 z flagąFF, komunikaty zmian i następujące aktualizacje kapitana/AI.
Potem reszta tego meczu do HT/FT oraz rzeczywiste porównanie końcowej areny.
