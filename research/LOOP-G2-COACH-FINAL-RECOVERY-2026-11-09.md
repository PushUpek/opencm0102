# G2: końcowa ocena i odczyt kondycji — 2026-11-09

**G2/T10 otwarta.** Dwa kolejne składniki potrzebne do006E2F20 mają
niezależne porównanie z rzeczywistymi instrukcjami. Nie są jeszcze używane
przez produkcyjny wybór zmian; liczba pełnych obiegów portu B pozostaje257.

## Końcowy wynik006E6092..006E615F

`records.coach_final_score`: progi ID staff, surowa obecność klubu/kraju
oraz nation+11C, równość wskaźników (także NULL==NULL), bonus klubowy
max(score+5, zapis binary64(score*1.05)), policy==800 oraz trzy warianty
łączenia oceny z dopasowaniem pozycji. Stała9689B8 ma bity3FF0CCCCCCCCCCCD.

Oracle wykonuje oryginalny CRT945640: FISTP QWORD i wykorzystanie EAX.
Przypadki powyżej INT_MAX ujawniły potrzebę zachowania dolnych32 bitów;
lokalna implementacja nie używa dla tego fragmentu saturacji signed32.
Test sprawdza końcowy wynik i zmodyfikowaną pozycję; początkowe score/position
są wejściami rejestrów po wcześniejszych fragmentach. Nie waliduje ich
wyliczenia ani opcjonalnego ogona listy człowieka od006E615F.

196608 przypadków PC24/53/64,0 różnic, identyczny repeat, CW/TOP zachowane,
2 mutacje wyników wykryte.
[Raport](experiments/coach-final-score-2026-11-09.json).

## Kondycja0062C590

`records.recovery_condition_clubless` wywołuje istniejący port0062C680,
realizuje klasyfikację urazu0062C400 na surowych48-bajtowych wierszach,
oblicza signed16 iloczyn recovery+8/+A i wariant procentowy.
Porównanie obejmuje cały wynik,31 bajtów recovery i8 bajtów scratch daty.
Obsługuje NULL, ID poza limitem, brak info, ciepłe rekordy z klubem/urazem
oraz zimny refresh bez klubu i aktywnego urazu. Inne zimne ścieżki jawnie
odrzuca, zgodnie z zakresem istniejącego helpera.

Native oracle wykonuje rzeczywiste0062C590/0062C400/0062C680/0054CC30/CRT,
bez wstrzykiwania wyników pomocniczych.196608 przypadków PC24/53/64,
0 różnic, identyczny repeat, CW/TOP zachowane,3 mutacje wykryte.
[Raport](experiments/recovery-condition-2026-11-09.json).

## Weryfikacja i następny krok

Wybrane2/2 regresje i9/9 pakietów `make check` PASS. Manifest zawiera515
wpisów; nie uruchomiono całego manifestu w tej kontynuacji.
[Regresja](experiments/regression-g2-coach-final-recovery-2026-11-09.json).
Świeży prywatny checker na B:515 pełnych próbek zgodnych, brak różnic,
exit3 na dotychczasowej granicy trenera.
[Porównanie pełnych rekordów](experiments/g2-full-live-20261109b-final-recovery-20261109-full-player-comparison.json).
Nowy pełny pomiar D zakończono, breakpointy przywrócono i sprawdzono
graf historii. [Kontynuacja i poprawka adaptera](LOOP-G2-HISTORY-MODE-2026-11-10.md):
D116 pełnych obiegów/233 pełne próbki, granica006E1415.
Dalsza praca: połączyć cały006E2F20 (łącznie z surowymi lookupami,
pozostałymi gałęziami i skutkami recovery), rzeczywistą macierz ocen,
006E2000 i zapisy zmian. Osobne komponenty nie domykają G2.
