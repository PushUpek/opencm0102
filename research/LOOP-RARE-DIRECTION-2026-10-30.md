# Centralna rzadka akcja i kierunek starcia — 2026-10-30

Kontynuacja [komendy55](LOOP-STATE7-ACTION-2026-10-30.md).
**24 pełne /25 podjętych /55 żądanych** wywołań roota bez resetu.
Pełna arena1 MiB i **18850 uporządkowanych losowań bez różnic**, do0070FC0A
w częściowym25. call. Poprzedni wynik kończył się w24. call na006FCF2C.
**Punkty3–4 oraz G2/G3 pozostają otwarte.**

## Osiągnięte ramię006FCF2C

Źródło strony0 w(2,5), komenda60. Poza wcześniejszą strefą bramkową/recovery
oryginał nadal oblicza parametr fazy z odległości do atakowanej bramki.
Dalsza droga006FD24F przy abs(x-4)=2 omija opcjonalne centralne RNG2 i
komentarz215E. Wraca do wspólnej klasyfikacji006FD2A6 bez dodatkowego RNG.
Połączono dokładnie osiągnięty kontekst. Inne dotychczas nieobsługiwane
ramiona centralne i boczne nadal zachowują006FCF2C.

Dwudziesty czwarty root kończy się bez resetu. W kolejnym root osiągnięto
starcie z dribble, nowy call0070EE2E →006CFC60:

- target20006FA8, source20005744;
- komenda33, czwarty argument-1, wejściowa flaga1C=0;
- rzeczywiste wskaźniki outputów caller28/24/1C są rozdzielone od parametrów
  wartościowych; ich odpowiedzi nie są wejściem portu.

## Pełny moduł kierunku w nowym callerze

Zastosowano istniejący action_direction_complete z aktualnymi zawodnikami,
sędzią, staff5C/5D, karami drużyn, taktykami i surowym kontekstem DIR.
Prefiks zachowuje phase475A..4769, balanceF5BA, clock i strony wskaźników.
Kontekst jest budowany przed wykonaniem; wynik helpera nie jest przechwyconą
odpowiedzią dostarczaną portowi.

Na0070EE33 **AL=0, output24=0, flaga1C=0**, arena i18847 RNG zgodne.
Caller nie odczytuje nietkniętego output28 w tym ramieniu. Snapshot pomija
więc ten niezainicjalizowany bajt, zachowując porównanie wszystkich bajtów
areny i pełnego RNG. Dla niezerowego zdarzenia moduł ustawia output28 przed
użyciem; taka alternatywa nie stanowi dodatkowego pokrycia tego przebiegu.

Dalsza kompozycja action_post_direction aktualizuje zawodników, liczniki,
role i ich koszty. Jedno kolejne RNG prowadzi do komentarza1F62 na0070FBCC.
Porównano osobno siedem aktualnych argumentów i wybór kolejki: zwycięzca3
strony1, źródło9 strony0, extra0. Nie porównuje się historycznych rejestrów
innego callera jako nowego ABI.

## Komentarz i przejęcie piłki

Wykonano rzeczywisty komentarz, następnie set_carrier dla zwycięzcy.
Odtworzono signed low-word winner_score-bp-200 oraz clamp[-200,200]
na target+19C. **-95 jest wynikiem obliczenia**, nie dostarczoną odpowiedzią.
Dwa RNG komentarza zwiększają całkowitą liczbę do18850. Wszystkie skutki
kolejki, zawodników, posiadacza i reszta areny są zgodne.

Następna granica **0070FC0A** poprzedza progi komendy33 i dalsze warunki fazy.
Dla osiągniętego cooldown=-95 dalsza droga prowadzi do wywołania006CD770
na0070FC7B. Zgodność za0070FC0A nie jest jeszcze potwierdzona.

| Wariant | Pełne/podjęte | RNG | Granica |
|---|---|---|---|
| rare-mid-complete |24/25|18844|0070EE2E|
| rare-direction-return |24/25|18847|0070EE33|
| rare-contest-message |24/25|18848|0070FBCC|
| rare-contest-carrier |24/25|18850|0070FC0A|

## Weryfikacja i odtwarzalność

Każdy wariant na końcowych źródłach ma identyczne powtórzenie i potwierdzoną
neutralność obserwatora. Świeży checker: **255/255 regresji pętli PASS**.
Próby przekłamań: **74/73/80/75 wykryte**; nieaktywne deskryptory **2/2/2/2**
wykazane osobno. Nowe próby cofają domeny kolejnych adapterów i zmieniają
surowy staff5C źródła przy jednoczesnej zmianie wejścia i oczekiwanej areny;
wykrycie wynika z przeliczenia, nie samego oczekiwanego bajtu.

Archiwum pętli: **1441 plików /182 etykiet**, rejestr398 kontroli.
Czyste odtworzenie siedmiu archiwów: **1950 surowych /967 pochodnych** plików,
zgodne SHA256; ochrona różniącego się lokalnego pliku PASS.

[Raport integracji](experiments/rare-direction-integration-20261030.json),
[regresja](experiments/regression-rare-direction-loop-batch-2026-10-30.json),
[czyste odtworzenie](experiments/loop-rare-direction-clean-restore-20261030.json).

To nadal prywatne wykonanie oryginału z jawnego wariantu złożonego:
wcześniejsze zatrzymane wejście roota i osobne odczyty kalendarza, klubów
oraz story. Bez nowych pomiarów live. Wejście, game/runtime EXE, test.sav i
tablica RNG zachowują SHA256.24 rooty nie dowodzą20 akcji tej samej klasy
wymaganych przezG3; G2 wymaga55 pełnych jednostek.
