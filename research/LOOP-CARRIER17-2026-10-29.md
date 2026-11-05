# Ruch z piłką: caller i ranking komendy 17 — 2026-10-29

Połączono osiągniętą gałąź dispatchera od00713A8E z rzeczywistym wywołaniem
006F09F0 oraz rankingiem komendy17. Port dochodzi do pierwszego dopuszczonego
kandydata selektora **006C8964 po4376 RNG**, z identyczną areną1 MiB i kolejnością
losowań. Nadal **5 pełnych /6 podjętych /55 żądanych** wywołań roota w jednej
ciągłej pętli. Szósty obieg pozostaje częściowy; punkty3–4 i G2/G3 są otwarte.

## Zakres połączenia

Caller wybiera17, jeśli zapisany stan zawodnika nie wynosi17/18; alternatywa
wybiera18. W osiągniętym przypadku zapisany stan wynosi13, aktor to slot6,
cel(0,0), dodatkowy kontekst i tryb mają0. Sześć rzeczywistych argumentów
porównano niezależnie, zamiast podstawiać wynik helpera. Stan17 zapisywany jest
po powrocie helpera; do tej instrukcji wykonanie jeszcze nie doszło.

Domena kontynuacji jest jawna: FF324>=5 dla callera, >=6 dla rankingu17,
>=7 dla wejścia do selektora. Flaga zakresu jest lokalna dla tego callera
i przywracana przy wyjściu. Inne konteksty i tryby zachowują granice00713B82
lub00713BB0, a gałąź komentarza przy niezerowym match+1A7 —00713AC8.
Komenda18 nie ma jeszcze połączonego rankingu i zatrzymuje się na006F0CCF.

Ranking17 wykorzystuje player+13C; komenda15 nadal korzysta z+138. Zachowano
obliczenia zmęczenia, pogody, fazy i kondycji wraz z kolejnością RNG.
Osiągnięty wynik rankingu to **126** po czterech dodatkowych losowaniach.

Selektor nie ma tu pustego zbioru: pierwszy kandydat przechodzi warunki slotu
oraz statusu+2B. Port zatrzymuje się przed obliczeniem jego współczynnika
na006C8964. Nie zastąpiono tego kandydata NULL ani wynikiem z późniejszego
oryginalnego przebiegu. Kolejne prace: współczynnik i dopuszczenie kandydata,
wybór celu, właściwy wynik akcji, komentarz oraz powrót do callera i roota.

## Porównania

| Punkt | Granica | RNG | Pełne/podjęte |
|---|---|---|---|
| Caller i argumenty17 |006F0CCF|4372|5/6|
| Ranking17, wynik126 |006F0E2D|4376|5/6|
| Pierwszy dopuszczony kandydat |006C8964|4376|5/6|

Każdy zapis obejmuje całą ciągłą pętlę od tego samego wejścia, pełną arenę,
uporządkowany RNG i zainicjalizowane argumenty callera. Powtórzenia oryginału
były identyczne; wykonanie bez obserwatorów także. Pułapki nowej ścieżki są
kwalifikowane rzeczywistym callerem, więc wcześniejsze wywołania helpera
z komendą15 przechodzą przez dotychczasowe kontynuacje.

Wejście pozostaje tym samym jawnym wariantem kontrolowanym
`loop-restart-live-20261028c-calendar-later-20261029-club-later-story-later`.
Historyczny held root i późniejsze odczyty kalendarza, klubów oraz ID nie są
jednoczesnym capture. Nie było nowych odczytów live ani zmian wejścia, EXE,
zapisu gry i tablicy RNG. Ten wynik nie stanowi odbioru live ani G2/G3.

## Weryfikacja i odtwarzanie

[Raport integracji](experiments/carrier17-integration-20261029.json) zawiera
hashe, argumenty, wynik rankingu i ograniczenia. Świeżo zbudowany wspólny
checker: **204/204 PASS**
([regresja](experiments/regression-carrier17-loop-batch-2026-10-29.json)).
Testy przekłamań: **35/35,39/39,36/36 PASS**, w tym mutacja surowego atrybutu13C
przy rankingu17 oraz wyłączenie nowej domeny w obu arenach. Po dwa nieaktywne
przypadki raportowane osobno: odziedziczony zakres i wcześniejsza zmiana
wyniku, która zostaje nadpisana przed nowym checkpointem. Nie są liczone
jako wykryte przekłamania.

Archiwum komentarzy/pętli zawiera1033 surowe pliki i131 etykiet; rejestr audytu
ma347 kontroli. Czyste odtworzenie siedmiu archiwów potwierdziło **1542 surowe
pliki i763 pochodne replay**, z zachowaniem różniącego się lokalnego pliku
([raport](experiments/loop-carrier17-clean-restore-20261029.json)).

Dwa wcześniejsze poprawne checkpointy natywne nie zostały dodatkowo
powtórzone po końcowej poprawce kwalifikowanych pułapek: automatyczny przegląd
uprawnień nie wykonał tej operacji z powodu limitu usługi przeglądającej.
Końcowy checkpoint006C8964 przeszedł natywne porównanie z poprawionym
narzędziem, a wszystkie trzy korpusy przeszły świeży wspólny checker.
