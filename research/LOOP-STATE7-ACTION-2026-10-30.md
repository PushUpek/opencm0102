# Stan7, selektor55 i dalsza pętla — 2026-10-30

Kontynuacja [wykonawcy wznowienia](LOOP-RESTART7-TAKER-2026-10-30.md).
**23 pełne /24 podjęte /55 żądanych** wywołań roota bez resetowania stanu.
Jeden prywatny proces oryginału, jeden Match_State portu. Pełna arena1 MiB
oraz **18089 uporządkowanych RNG bez różnic** na006FCF2C w częściowym24. call.
Poprzedni wynik to21 pełnych obiegów i granica00710AAF. **Punkty3–4 oraz
G2/G3 pozostają otwarte.**

## Dispatch i wybór celu

Oryginalna tablica713D5C dla stanu7 wskazuje00710D64. Wykonano wyzerowanie
stanu oraz rzeczywisty006C6A30(selector55) z00710DAA. Adapter korzysta ze
wspólnego pełnego choice_caller, bieżących zawodników, siatki, taktyk i
surowych kontekstów. Nie otrzymuje wybranego celu ani jego oceny jako wejścia.

Na00710DAF oryginał i port zwracają20004CD0 (slot3), ocenę3079, komendę55,
flagę moved=0 i cel(3,5). Osobne metadata porównują wskaźnik, ocenę i cztery
wyjścia, obok pełnej areny i RNG. Następnie zapisano źródłu198=55 i
sprawdzono wszystkie siedem argumentów akcji na00710E0A. Osiągnięty cel ma
ocenę>=2000; zaimplementowany fallback dla NULL/niższej oceny nie jest nowym
pokryciem dynamicznym.

Wspólny adapter wcześniejszego stanu2 zachowuje selector54 i swój caller.
Punkty006FAF21 i006FB4BC dla nowej kontynuacji są ograniczone do komendy55
z00710E0A; wcześniejsze akcje przechodzą te same adresy bez przedwczesnego
zatrzymania. Bez tej kwalifikacji checker zatrzymywał się już w4. obiegu.

## Ranking i skutki komendy55

Tablica7000A0 dla55 wskazuje slot3 i006FB17D: signed16 noise/5 z dzieleniem
w stronę zera, atrybut player+182, odejmowanie w WORD i premia300. Dalej
wspólne dwa RNG i wynik rankingu na006FB4BC. Ustawiona przez tę gałąź flaga
frame13=1 pomija ponowny selektor celu i rzadką dodatkową bramkę — odtworzono
oba skoki, zamiast dopisywać losowania nieobecne w oryginale.

Dalszy osiągnięty przebieg:

- komentarz1F7D dla centralnego celu; osobne ramię szerokiego celu używa21BC;
- własna gałąź fazy piłki dla55: test odległości3 i pola bramkowego,
  RNG40/warunkowe RNG3 oraz czas1..3; osiągnięto ramię odległości>=3;
- wspólne dalsze korekty, skan toru006CCB60 w trybie4 z oryginalnej tablicy
  006CD2CC, bez dodatkowego losowania trybu;
- istniejące przechwycenia, oczekiwanie na piłkę i powrót do parenta.

W ten sposób22. i23. root kończą się bez resetu. Dwudziesty czwarty dochodzi
do006FCF2C z komendą60 i źródłem(2,5), poza dotychczas obsługiwanymi strefami.
Nie potwierdzono zgodności za tą granicą.

## Nowa granica i kontrola obserwatora

Guard oryginału zatrzymuje006FCF2C tylko poza reprezentowanymi strefami;
wcześniejsze osiągnięte ramiona bramkowe/recovery wykonują się nadal.
Snapshot tego miejsca obejmuje aktualny zegar i rzeczywiste siedem argumentów
bieżącej akcji. Ogólny historyczny snapshot action-message przechowywał tu
rejestry komentarza z poprzedniej akcji — obecny komentarz nie jest jeszcze
inicjalizowany. Zastosowano osobny snapshot aktualnego ABI. Nie zmieniono
porównania pełnej areny, kolejności RNG ani stanu przed granicą.

| Wariant | Pełne/podjęte | RNG | Granica |
|---|---|---|---|
| state7-choice |21/22|16285|00710DAF|
| state7-action |21/22|16285|00710E0A|
| state7-execute |21/22|16288|006FAF21|
| state7-rank |21/22|16290|006FB4BC|
| state7-complete |23/24|18089|006FCF2C|

## Weryfikacja

Wszystkie warianty na końcowych źródłach, identyczne powtórzenia i neutralny
obserwator. Świeży checker: **251/251 regresji pętli PASS**.
Próby przekłamań: **68/70/78/81/75 wykryte**, po dwa nieaktywne deskryptory wydzielone.
Nowe testy cofają domeny każdego adaptera i zmieniają surowy atrybut182
wykonawcy jednocześnie w wejściu i oczekiwanej arenie; różnica musi wynikać
z przeliczenia rankingu/RNG, nie samego oczekiwanego bajtu.

Archiwum pętli: **1409 surowych plików /178 etykiet**, rejestr394 kontroli.
Czyste odtworzenie siedmiu archiwów: **1918 surowych /951 pochodnych** plików,
zgodne SHA256; ochrona różniącego się lokalnego pliku PASS.

[Integracja](experiments/state7-action-integration-20261030.json),
[regresja](experiments/regression-state7-action-loop-batch-2026-10-30.json),
[czyste odtworzenie](experiments/loop-state7-action-clean-restore-20261030.json).

Źródło pozostaje tym samym jawnym wariantem złożonym: wcześniejsze zatrzymane
wejście roota plus osobne odczyty kalendarza, klubów i story. To prywatne
wykonanie oryginału, bez nowych pomiarów live. Wejście, game/runtime EXE,
test.sav i tablica RNG zachowują SHA256. 23 rooty nie dowodzą20 akcji tej
samej klasy dlaG3; G2 wymaga55 pełnych jednostek.
