# G2: składniki oceny trenera i surowa historia — 2026-11-09

**G2/T10 pozostaje otwarta.** Odtwarzanie nagrania B nadal przechodzi257
pełnych obiegów, zegar0→318, do006E1415 przed006E2000. Nowe helpery
nie są jeszcze połączone z pełną oceną006E2F20 ani wyborem zmian.
Archiwum prefix257 i wcześniejsze504/504 PASS są historycznym, zamrożonym
punktem odniesienia. Poniżej opisano nowy, węższy zakres walidacji.

## Przeniesione składniki

| Składnik | Oryginał | Sprawdzenie |
|---|---|---|
|Dopasowanie zawodnika do pozycji|006E3076..006E3623|196608 przypadków, PC24/53/64, zero różnic|
|Odczyt historii, zwykłe rodzaje1..6|007C1E30→007C3920→007C2150|196608 przypadków, dokładne80-bitowe wyniki x87, zero różnic|
|Historia z osobnego rzeczywistego zrzutu|te same trzy funkcje|1674 zapytania na rekordach31 zawodników, zero różnic|

Każdy oracle powtórzono bajtowo identycznie; mutacja jednego bitu wyniku
została wykryta. CW i TOP zachowane. Oryginalny EXE nie jest zmieniany;
wykonywany jest prywatny obraz PE z relokacją danych i tablic skoków.

Dopasowanie pozycji uwzględnia priorytet bitów roli, bramkarza, nieznaną
rolę, role poboczne, policy200/400 i podpisane premie. Rola główna8/10
ma inne reguły niż poboczna. W gałęzi20 x87 bierze maksimum atrybutu
oraz średniej, po czym CRT obcina wynik. Nie wolno wyprowadzać tej operacji
wyłącznie z niepełnej dekompilacji. Helper jawnie odrzuca atrybuty poza0..20.

Historia obejmuje pola1..22 poza19, brak rekordu, indeks zawodnika poza
licznikiem, signed WORD/DWORD oraz rzeczywiste wygładzanie małej liczby
występów. Zachowano binary32 stałą0.05 i zwrot wartości x87 bez wymuszenia
przedwczesnego zapisu do float/double. Rodzaje złożone100..102, pole19
oraz ścieżki okien błędu pozostają nieobsługiwane. Używane fallbacki są
ograniczone do zakresu obsługiwanego przez istniejący soft-binary codec.

[Pozycja](experiments/coach-role-fit-2026-11-09.json),
[historia](experiments/player-history-2026-11-09.json),
[rzeczywiste rekordy](experiments/coach-history-paused-original-2026-11-09.json).

## Dane i kolejny zapis

Audyt4293 surowych rekordów wejścia B i jego refresh-context wykazał brak
AE236C oraz B74350. Nie przyjęto wartości początkowych z EXE ani wartości
z innej chwili jako danych wejścia B.
[Audyt pokrycia](experiments/g2-full-live-20261109b-coach-history-coverage.json).

Nowy collector `--coach-history` zapisuje licznik, menedżera z agregatami,
oryginalne indeksy39B i dostępne rekordy32B wszystkich sześciu rodzajów
historii dla wskaźników staff+61. Odczyt jest powtarzany dla całego grafu;
zmiana w trakcie zbierania lub indeks przekraczający budżet przerywa zapis.
[Sprawdzenie collectora](experiments/coach-history-collector-2026-11-09.json).
Kontrolny silnik breakpointów:16 trafień, odczepienie i wyjście dziecka0.
To test narzędzia, nie nowy przebieg meczu.

Zebrano osobny stabilny snapshot `g2-coach-history-paused-20261109` przy
zegarze1022 i okresie0. Odczytano269 rekordów stanu i3123 readonly;
PRNG pozostało niezmienione. Zrzut nie jest trafieniem breakpointu ani
zapisem nowego meczu. Służy wyłącznie niezależnym testom komponentów.
Nie podłączono jego historii do starego kickoffu B.
[Przechwycenie i źródła](experiments/coach-history-paused-acquisition-2026-11-09.json).

Następny pełny zapis powinien użyć dotychczasowego zestawu opcji plus
`--coach-history`, od kickoffu nowego meczu. Nie ma aktywnego tracera.
Pełny zapis powinien nadal zawierać direction, calendar, refresh, nazwy,
world/domestic, rejestr zdarzeń i pełne rekordy zawodników.

## Walidacja i pozostała praca

Nowe trzy wpisy regresji: **3/3 PASS**. `make check`: **9/9 pakietów PASS**.
Świeża kopia diagnostyczna aktualnych źródeł ponownie dopasowała515 pełnych
próbek zawodników B bez różnic; zatrzymanie nadal006E1415, exit3.
[Pełne rekordy](experiments/g2-full-live-20261109b-coach-rating-20261109-full-player-comparison.json).
Nie oznacza to świeżego przebiegu całego rozszerzonego manifestu.
[Regresja komponentów](experiments/regression-g2-coach-rating-components-final-2026-11-09.json).

Do przejścia006E1415 brakuje połączenia pełnego006E2F20: kondycji,
aktualnej oceny, historii, istniejącego player_rating006E86D0, opcji taktyki
i końcowych wag. Potem trzeba połączyć zweryfikowany przydział006E2000,
zapisy slotów/zmian, odświeżanie bramkarza i006E1AA0. Kontrolowana macierz
z oracle nadal nie jest dopuszczalnym wejściem produkcyjnego G2.

[Archiwum komponentów](fixtures/loop-g2-coach-rating-components-2026-11-09.zip)
i [manifest](experiments/loop-g2-coach-rating-components-archive-2026-11-09.json).
Poprzednie14 archiwów G2 pozostaje zachowanych.
