# G2: nowy zapis z historią — 2026-11-09

## Bieżący pomiar D

`g2-full-live-20261109d`: HSV–Man Utd, 28 lipca 2001. Świeża, pojedyncza
instancja izolowanej gry: Windows PID204, macOS PID42819, okno139580.
Wczytano `test-loop-temp27`, zweryfikowano ekran Kick Off i zegar0.
Użytkownik jawnie autoryzował lokalne skrypty sterowania po timeoutach CUA.

Pełny pomiar wykonano z `--full-match --refresh-context --late-calendar
--restart-names --restart-domestic --restart-world --coach-history`.
Kopia wszystkich21 źródeł zgadza się z SHA-256 tożsamości pomiaru.
Odczyt wejścia zakończony: zegar0, okres495, oba korzenie historii,
31 info,31 indeksów i11 rekordów historii;76 wierszy odczytano dwukrotnie
w tym samym zatrzymanym obiegu. Pełny zapis natywny zakończony:807 obiegów (805 zwykłych), zegar0→1014,
HT root415/status4, FT root806/status2, okresy495/990/0.633497 RNG pętli
i67 RNG wywołującego;190 wejść/wyjść command11.1614 pełnych próbek
40×446B zgodnych z held entry/exit, bez zmian zawodników między obiegami.
Tracer error0, wszystkie6 instrukcji przywrócone. GUI FT:HSV1:0 Man Utd.
To pełny natywny zapis; nie oznacza pełnego odtworzenia portu G2.
[Pełne rekordy](experiments/g2-full-live-20261109d-full-players.json),
[integralność surowego zapisu](experiments/g2-full-live-20261109d-acquisition-integrity.json).
[Pokrycie korzeni](experiments/g2-full-live-20261109d-coach-history-coverage.json),
[pełny graf zapisanej kadry](experiments/g2-full-live-20261109d-coach-history-graph.json),
[cztery brakujące wiersze odrzucone](experiments/g2-coach-history-graph-guards-2026-11-09.json).
[Kontrola uzbrojenia](experiments/g2-full-live-20261109d-arm-check.json).

Przerwa natywna:root415, status4, zegar495, okres990; GUI Half Time0:0.
Drugą połowę wznowiono przez zweryfikowane okno, bez przerwania tracera.

## Przerwany pomiar C

`g2-full-live-20261109c` zachowano jako niepełny:75 kompletnych natywnych
obiegów, zegar0→115,58073 RNG i150 pełnych próbek zawodników.
Po zamknięciu duplikatu Mac Menu Helper zniknęło połączenie wineserver;
odczyt starego PID1188 zwracał OpenProcess error87. Nie ma końcowego
zrzutu ani potwierdzenia przywrócenia instrukcji w tym zakończonym procesie.
Zachowano surowe wejście, refresh, trace, tożsamość i kopię źródeł.
[Przerwanie](experiments/g2-full-live-20261109c-interrupted-acquisition.json),
[reset wyłącznie osieroconych procesów](experiments/g2-full-live-20261109c-process-reset.json).
Nie zamykać żadnego Menu Helper w trakcie nowego pomiaru.

## Zmiana koordynatora

Dodano opcjonalne `--pid`, zachowując sprawdzenie ścieżek izolowanego EXE
i katalogu roboczego. Ten sam jawny PID jest używany przy początkowym
odczycie oraz końcowej kontroli sprzątania. Test silnika breakpointów po
tej zmianie:16 trafień, wyjście dziecka0. Nie zastępuje testu pełnego meczu.

**G2/T10 otwarta**. Ostatni potwierdzony port B:257 pełnych obiegów,
515 pełnych próbek. Cztery bloki oceny nie są jeszcze połączone z pełnym
006E2F20 ani zmianami składu. Starsze16 archiwów pozostaje bez zmian.
