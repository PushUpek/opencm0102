# Wznowienie środkowe i zagnieżdżony ruch — 2026-11-04

**28 pełnych /29 podjętych /55 żądanych** wywołań roota bez resetu. Pełna arena
1 MiB i **21992 uporządkowanych RNG bez różnic** do006F7A8F w częściowym29. call.
**Punkty3–4 i G2/G3 pozostają otwarte.**

## Odbiór poprzedniego połączenia

Przed nowymi zmianami zweryfikowano zachowane wyniki contest-ball-entry,
contest-ball-return, contest-busy i contest-complete:21 362 RNG bez różnic,
28 pełnych obiegów oraz **259/259 regresji** na aktualnych wówczas źródłach.
Połączony action_result006CD770, ball-out, busy i zakończenie starcia prowadzą
od poprzednich24 pełnych obiegów do28. Czyste odtworzenie siedmiu archiwów:
1982 surowe pliki /983 pochodne. [Raport odbioru](experiments/contest-ball-integration-20261104.json).

## Nowy layout006C4AA4

Osiągnięte wejście: strona0, piłka(2,3), bez posiadacza. Ta gałąź ustawia
8EB1=255, wylicza kolumnę4-RNG2+RNG2 oraz wiersz ballY+3=6. Dla każdej z
obu drużyn i20 slotów odczytuje surowy gridF56E/F572 z indeksem
(role*2+own)*108+column*12+row. Dekoduje oba nibble pozycji i wykonuje
kolejno grid_move, update_y_max, warunkowy step_vertical(use_grid=true)
oraz zerowanie busy. W tej gałęzi warunek kroku dotyczy obu drużyn.

Obsługa jest ograniczona do osiągniętego kontekstu strony0 i(2,3). Inne
nieprzeniesione ramiona zachowują006C486B. Nie nadano im pokrycia na podstawie
lustrzanego kodu. Wszystkie odczyty i wyniki są obliczane ze źródłowego stanu.
Na006C49DF arena i21364 RNG są zgodne; osobno porównuje się ABI selektora
(side0,kind7,NULL). Następnie istniejący selektor i przygotowanie wykonawcy
wracają do wspólnej pętli.

## Zagnieżdżone007103E0 i naprawa powrotu

Dalsza komenda55 po przyjęciu akcji wybiera zawodnika i warunkowo wywołuje
007103E0 z006FA3CF. Na granicy calla porównano aktualny wskaźnik this i zegar;
pełna arena oraz21838 RNG są zgodne. Oryginalny wynik losowania nie jest
wejściem portu.

Podłączono istniejący off-ball i jego position_chain jako wewnętrzny call.
Pierwsze porównanie wykazało dwubajtową różnicę: stan0x100 trafiał do zawodnika
zewnętrznego wywołania, nadpisując jego komendę55. Wewnętrzny position_chain
był oddawany do obsługi przez wrapper roota, który miał własnego aktora.
Teraz wewnętrzny ruch kończy się lokalnie, zapisuje stan właściwego zawodnika
i wraca do006FA250. Dopiero wtedy następuje sprzątnięcie zewnętrznego calla.
Rama dispatchera, cache i argumenty są zachowane i przywrócone po udanym
powrocie; rzeczywiste zmiany areny i RNG pozostają w jednym stanie.

Po naprawie **cała arena i21992 RNG są zgodne**, bez maskowania dwóch bajtów
lub zmniejszania zakresu porównania. Dalsza granica dotyczy przyjęcia piłki:
niezerowy pierwszy RNG5 w006F732D zeruje frame54, a skok006F7342 prowadzi do
**006F7A8F**. Snapshot obejmuje aktualny zegar, wybranego zawodnika i wyzerowaną
flagę. Dalsza gałąź przyjęcia nie jest jeszcze potwierdzona.

| Wariant | Pełne/podjęte | RNG | Granica |
|---|---|---|---|
| restart7-mid-layout |28/29|21364|006C49DF|
| restart7-mid-complete |28/29|21838|006FA3CF|
| restart7-nested-complete |28/29|21992|006F7A8F|

## Weryfikacja i granice dowodu

Wszystkie trzy punkty mają identyczne powtórzenia i neutralny obserwator,
na końcowych źródłach. Świeży checker: **262/262 regresji pętli PASS**.
Próby przekłamań: **82/81/83 wykryte**, nieaktywne deskryptory **2/2/2**
wydzielone. Nowe próby cofają domeny layoutu, wykonawcy i wewnętrznego calla;
wspólne próby zmieniają surowe wejścia przy zachowaniu odpowiadających im
bajtów oczekiwanej areny, aby wymuszać wykrycie różnic przeliczenia.

Archiwum: **1497 plików /189 etykiet**, rejestr405 kontroli.
Czyste odtworzenie siedmiu archiwów: **2006 surowych /995 pochodnych**,
zgodne SHA256; ochrona różniącego się pliku lokalnego PASS.

[Integracja](experiments/restart7-mid-integration-20261104.json),
[regresja](experiments/regression-restart7-mid-loop-batch-2026-11-04.json),
[odtworzenie](experiments/loop-restart7-mid-clean-restore-20261104.json).

Źródło to nadal jawny wariant złożony z zatrzymanego wcześniejszego wejścia
roota i osobnych odczytów kalendarza, klubów oraz story. Bez nowych pomiarów
live. Wejście, EXE gry i runtime, test.sav oraz tablica RNG zachowują SHA256.
28 rootów nie jest dowodem20 akcji tej samej klasy dlaG3; G2 wymaga55 pełnych
jednostek.
