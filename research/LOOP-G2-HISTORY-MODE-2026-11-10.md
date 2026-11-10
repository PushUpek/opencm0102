# G2: pełny mecz D z historią i poprawka RNG — 2026-11-10

**G2/T10 nadal otwarta.** Nowy pełny natywny zapis ma brakującą historię
od kickoffu. Port D potwierdzono do116 pełnych obiegów i początku kolejnego;
B zachowuje257 pełnych obiegów. Kolejną granicą obu jest006E1415.

## Nowy natywny mecz

`g2-full-live-20261109d`, HSV–Man Utd, 28 lipca2001, wynik1:0.
807 obiegów,805 zwykłych; przerwa root415/status4, FT root806/status2.
Zegar0→1014, okresy495/990/0;633497 RNG w pętli i67 w wywołującym,
bez luk w zapisanej osi RNG.190 wejść/wyjść command11.
1614 pełnych próbek40×446B zgodnych z held entry/exit; brak zmian
zawodników między obiegami.289 natywnych pomiarów szerokości odtworzono
z tekstów CFG i zachowanych surowych metryk fontu, bez użycia natywnych
wyników szerokości jako wejść portu. Tracer error0,6/6 instrukcji przywrócone.

Na wejściu clock0/period495 zapisano AE236C/B74350 i cały wymagany graf:
31 info,31 indeksów,11 rekordów,76 wierszy. Dwukrotny odczyt podczas
zatrzymanego obiegu; audyt zapisanych wskaźników potwierdza pokrycie kadry.
Cztery niezależnie usunięte wymagane wiersze są odrzucane. Późniejszych
snapshotów nie użyto do uzupełniania wejścia B.
[Surowa integralność](experiments/g2-full-live-20261109d-acquisition-integrity.json),
[pełne rekordy](experiments/g2-full-live-20261109d-full-players.json),
[graf historii](experiments/g2-full-live-20261109d-coach-history-graph.json).

## Naprawa adaptera dryblingu

`loop_dribble_contest` przekazuje teraz rzeczywisty bajt match+8EBB jako
`Action_Post_Direction_Context.mode`. Oryginał sprawdza ten bajt w0070EE3D.
Poprzednio adapter zostawiał0 i pomijał osiągnięte0070EEA9, w tym wywołanie
RNG z limitem0 w obiegu37. Nie zmieniało ono stanu PRNG, ale naruszało
porównanie pełnej kolejności wywołań. Nowy zapis wykrył ten brak.

Po poprawce:116 pełnych obiegów, clock0→174,91345 RNG całego okna,
91353 z początkiem root116.233/233 pełnych próbek zawodników i kolejki
zgodnych, brak różnic. Przystanek przed006E2000:006E1415, następne natywne
RNG006BBC4E. Nie przesunięto zegara ani energii przez niepełny obieg.
[Pełny raport ciągłego replayu](experiments/g2-full-live-20261109d-gate-check.json),
[pełne rekordy portu](experiments/g2-full-live-20261109d-mode-20261110-full-player-comparison.json),
[okno116](experiments/g2-full-live-20261109d-prefix116-window.json),
[początek kolejnego obiegu](experiments/g2-full-live-20261109d-partial91353-window.json).

Pierwsza próba bez przygotowanych zasobów komunikatów oraz próba przed
poprawką mode pozostają zapisane oddzielnie. Aktualny raport pełnego meczu
ma status niepełnego odtworzenia:caller_display9/67 porównuje prefiks z
całym meczem; brak pełnego wyniku wynika z zatrzymania przy trenerze.
Osobne okna regresji kończą się na faktycznie zapisanym prefiksie i PASS.
Nie tworzono końcowej areny dla krótszego okna.

## Pozostała walidacja

Dwa nowe składniki: końcowy wynik006E6092..006E615F i rzeczywisty odczyt
kondycji0062C590 na ograniczonym, sprawdzonym zakresie recovery; każdy
196608 przypadków PC24/53/64,0 różnic, repeat/CW/TOP iłącznie5 mutacji PASS.
Nie są jeszcze połączone z całym006E2F20.
[Szczegóły](LOOP-G2-COACH-FINAL-RECOVERY-2026-11-09.md).

Świeże6/6 wybranych regresji PASS: oba składniki, D116/partial91353,
B257/partial202126.9/9 pakietów `make check` PASS.
Świeży prywatny checker B:515 próbek zgodnych, brak różnic.
Manifest zawiera517 wpisów; nie wykonano całego517/517 w tej kontynuacji.
[Regresja](experiments/regression-g2-history-mode-2026-11-10.json),
[B pełne rekordy](experiments/g2-full-live-20261109b-mode-20261110-full-player-comparison.json).

Przerwany C zachowano jako niepełny75 obiegów; bez końcowego zrzutu i
bez deklaracji przywrócenia instrukcji w zakończonym procesie.
[Przebieg akwizycji](LOOP-G2-HISTORY-CAPTURE-2026-11-09.md).

## Następny krok

Złożyć rzeczywiste006E2F20 na zapisanym kontekście D: lookup relacji,
zweryfikowane składniki oceny, pozostałe gałęzie i skutki recovery.
Dopiero potem połączyć obliczoną macierz z006E2000, zapisami składu/zmian,
bramkarzem i006E1AA0, a następnie przejść HT/FT i końcową publikację.
Nie wstawiać do produkcyjnego przydziału macierzy wyników z oryginału.
Do normalizacji historii i preferencji mogą być potrzebne kolejne jawnie
wersjonowane pola; zachować odtwarzalność starszych scenariuszy114.
Nowy zapis D zawiera wymagane źródła historii; nie nagrywać kolejnego meczu
bez wskazania rzeczywiście brakującego surowego wejścia.

[Archiwum17](fixtures/loop-g2-history-full-d-coach-tail-2026-11-09.zip),
[manifest integralności](experiments/loop-g2-history-full-d-coach-tail-archive-2026-11-09.json).
Poprzednie16 archiwów G2 pozostaje zachowanych.
