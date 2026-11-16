# G2: komentarze i początek publikacji gola — 2026-11-16

**G2 pozostaje otwarta.** Ligowy17e nadal ma122 ukończone obiegi,
clock0→157,94578 RNG w zamkniętym oknie. Prefiks następnego obiegu doszedł
z95399 do95413 zgodnych losowań i granicy00708A46 — przed wywołaniem
predykatu komentarzy drużyny006D4B70. Nie jest to ukończony obieg z golem.

[Gate](experiments/g4-live-20261117e-gate-check.json),
[częściowe okno95413](experiments/g4-live-20261117e-partial95413-window.json),
[pełne rekordy](experiments/g4-live-20261117e-publication122-20261116-full-player-comparison.json).
245 pełnych próbek zawodników, kolejki i fizyki pozostaje zgodnych. Te próbki
kończą się na wejściu obiegu123; nie porównują zapisu wyniku ani innych pól
areny wewnątrz częściowego obiegu. Ślad natywny nie został zmieniony.

## Własna kontynuacja

Wynik klasyfikacji strzału1/14/15 jest przekazywany przez keeper/goal do
komentarzy. Wyszukanie kryjących006D59B0/006D5A10 korzysta z istniejącego
007160F0 i mapy tożsamości; nie przepisuje natywnych linków.

Odczyt instrukcji poprawił rozróżnienie dwóch wartości: local78 to zawodnik
wybrany do blokowania strzału, a argument5 to niski bajt dawnego frame+78
wywołującego. Dla osiągniętej trasy są obaj wskazani:1 kryjący, command57,
różnica aux+2E>3, komentarz21C4. Dane debugujące są wyłącznie w izolowanej
kopii build/g2-goalnotice-debug-20261116; nie w produkcji ani wejściu replayu.

Dalsza własna ścieżka obejmuje komentarz pierwszego gola2010, istniejący
actor21B6, kolejne próby actor219F/21A0/21A1/21B0/21B3/21B4/21B5 i próby
pending-slot. Korzysta z istniejącego score_context006CE310. Zakres późnych
komentarzy wyniku jest jawnie ograniczony do osiągniętego gola przed minutą60,
bez golden goal i flagi agregatu2. Inne warianty mają granice.

006BB8D0 wydzielono z istniejącego loop_foul_scale_team do wspólnego
loop_team_scale_reserve. Część wykonująca próby sprawcy00716E10 pozostaje
w callerze faulu. Gałąź gola wywołuje tylko skalowanie z float0.02, dodaje
signed16 oceny150/-135 aktywnym zawodnikom i zwiększa właściwy bajt wyniku.
Zapis jest przed granicą00708A46; zgodność całego stanu po golu pozostaje
niepotwierdzona do czasu osiągnięcia rzeczywistego root_return.

Dodano także granicę006DFA9E dla domestic rank poza PC53; nie stosuje się
modelu PC53 do nieobsługiwanej precyzji.

## Walidacja

Pełny core z poprzedniego punktu (pakiet20):531 PASS,7 KNOWN-RED,0 FAIL.
Jego zakres i źródła pozostają zamrożone w archiwum20.
Po powyższych zmianach ponownie uruchomiono wszystkie checkery loop_prefix
oraz trzy modele domestic —363 wpisy:356 PASS,7 KNOWN-RED,0 FAIL:
[regresja końcowa](experiments/g2-goal-final-loop-regressions-2026-11-16.json).
Wcześniejszy błąd starego partial95399 ujawnił kasowanie sondy przez checker.
Zachowano raport355/7/1, następnie przywrócono wyłącznie final-root probe
00707582/00708A46 dla zapisanych testów częściowych. Pełny replay nadal
ma checkpoint0; nie dostaje wyników natywnych. Oba partiale przechodzą
w końcowej regresji356/7/0.
9 pakietów make check PASS, diff bez błędów białych znaków.
Wyniki B257, D172, F partial154732 i okna60 są w tej regresji.
Nie wykonano nowego pomiaru natywnego ani porównania HT/FT/terminalnej areny.

Pakiet21: [manifest](experiments/loop-g2-goal-publication-archive-2026-11-16.json).
Pakiet20 i poprzednie archiwa pozostają niezmienione.

Dalej:006D4B70 dla21A3..21AF (porządek, RNG, liga, historia), dokończenie
publikacji i wznowienia, porównanie wyjścia obiegu z golem, a następnie reszta
meczu do HT/FT. Sam prawidłowy zapis natywny831 obiegów nie zamyka G2.
