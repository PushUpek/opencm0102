# Zdarzenie po interwencji i32 pełne obiegi — 2026-11-04

Kontynuacja [zdarzenia po interwencji](LOOP-CARRIER-PRIOR-2026-11-04.md).
**32 pełne /33 podjęte /55 żądanych** wywołań roota bez resetu.
Pełna arena1 MiB i **24780 uporządkowanych wywołań RNG bez różnic** na006C6297
w33. obiegu. Osobny budżet32 kończy się w całości, bez granicy, z24760 RNG.
Poprzednia zweryfikowana kontynuacja miała31 pełnych obiegów.
**Punkty3–4 i G2/G3 pozostają otwarte.**

## Wybór wykonawcy

Dodatkowy kod wynosi−1, więc006F17C2 pomija jego obsługę i przechodzi do006F1AC7.
Podstawowy kod1F79 prowadzi do rzeczywistego wywołania006CEB90 na006F1AED
z argumentami **strona1, rodzaj6, argument3=0**. Piłka jest w centralnej
części boiska; odległość do bramki atakowanej jest nie mniejsza niż4.1.

Adapter korzysta z tej samej, wcześniej odtworzonej klasy oceny co dalszy
wybór wykonawcy rodzaju7: dla kolejnych aktywnych kandydatów signed low-word
FTOL(A1−distance×float_spill(distance)), ścisłe porównanie wyników i zachowanie
pierwszego kandydata przy remisie. Zachowuje kolejność20 rekordów, test slotu,
metadanych oraz wykluczenie bramkarza. Nieobsługiwane alternatywy rodzaju,
pasa przy linii bocznej, bliskości bramki lub własnego pola bramkowego
pozostają jawnymi granicami.

To wybór obliczony z surowych rekordów, bez podanej odpowiedzi selektora.
Na006F1AF2 wynik wynosi **2000785E**, arena jest zgodna, liczba RNG nadal24755.
Wywołanie na osiągniętej gałęzi nie wykonuje losowań ani przestawiania graczy.
Rozszerzono przeniesienie instrukcji prywatnego obrazu o nową gałąź rodzaju6;
chroniony plik EXE pozostaje niezmieniony.

## Rzeczywisty komentarz1F79

Wcześniejszy etap tylko przygotował kod1F79. Teraz adapter wykonuje komentarz
na006F1B3E z rzeczywistymi argumentami callera: strona źródła1 i sentinele255
w polach zawodników. Dla aktualnej flagi1 wybrany wykonawca nie jest wstawiany
jako zawodnik do tej wiadomości. Alternatywa flagi7 z kodem21E2 pozostaje
jawną granicą.

Na006F1B43 arena, zainicjalizowany wynik wyboru i **24757 RNG** są zgodne.
Dwa nowe losowania należą do rzeczywiście wyemitowanego komentarza.

## Pełny powrót z interwencji

Podstawowy kod1F79, flaga30=0 i aktualna geometria prowadzą do006F1C5F.
Komenda45 należy do klasy specjalnej006CB650, więc oryginał pomija
006BB8D0/00716E10 i przechodzi wprost do006F1DDE. Port zachowuje tę gałąź,
zamiast przypisywać jej nieosiągnięte rozpoczęcie fazy.

Wspólna końcówka zapisuje położenie źródła jako położenie piłki5/4,
ustawia8EAE na stronę1, zeruje bieżącego posiadaczaF582 i odejmuje25 od
WORD35 przeciwnika. Na **00713B87** helper wrócił do callera akcji17;
stan źródła nie został jeszcze zapisany przez instrukcję callera.
Pełna arena i24757 RNG są zgodne.

Po usunięciu tego zatrzymania caller zapisuje17, kończy dispatcher i wraca
do rzeczywistej pętli. Budżet32 kończy się bez granicy z24760 RNG.
Próba55 dochodzi do wznowienia zdarzenia6 w33. obiegu.

## Następna granica przed zegarem

**006C6297** to gałąź przygotowania taktycznego wznowienia przy8EBB≠0 i zdarzeniu6.
Pierwsze32 obiegi są pełne, a33. zatrzymuje się przed zegarem i przed aktualizacją
energii/kondycji. Oryginał i port mają zgodną arenę i24780 RNG.

Checker uwzględnia ten punkt w istniejącym kontrakcie granic przed zegarem:
0 wywołań energii,0 wywołań kondycji i brak przesunięcia jednostki w ostatnim
niepełnym obiegu. Zachowuje pełne porównanie pamięci, RNG i blokady granicy.
Nie uznaje33. próby za pełny obieg ani za przesunięcie zegara.

## Weryfikacja

| Profil | Budżet | Pełne/podjęte | RNG | Granica |
|---|---:|---:|---:|---|
| carrier-event-taker |55|31/32|24755|006F1AF2|
| carrier-event-message |55|31/32|24757|006F1B43|
| carrier-event-return |55|31/32|24757|00713B87|
| carrier-event-resume |32|32/32|24760|brak|
| carrier-event-resume |55|32/33|24780|006C6297|

Pięć scenariuszy na końcowych źródłach ma identyczne powtórzenia oryginału
i neutralny obserwator. Świeżo zbudowany checker: **289/289 regresji pętli PASS**.
Próby przekłamań: **114/116/125/116/117 wykryte**; nieaktywne deskryptory **2/2/2/2/2** osobno.
Nowe próby obejmują domeny kolejnych adapterów i rzeczywisty zakres komentarza1F79.
Surowa umiejętnośćA1 wykonawcy jest przekłamywana w profilach obserwujących
wynik selektora; przy późniejszym powrocie ten wynik nie jest już używany
na aktualnej gałęzi, więc nie jest tam liczony jako wykryte przekłamanie.
Wszystkie wcześniejsze kontrole sekwencji RNG, w tym wywołania z zakresem0,
pozostają aktywne.

Archiwum komentarza ma **1713 surowych plików /216 etykiet**,
rejestr **432 kontroli**. Czyste odtworzenie siedmiu archiwów potwierdza
SHA **2222 surowych /1103 pochodnych** plików.
Ochrona różniącej się lokalnej tablicy RNG przeszła kontrolę.

[Raport zbiorczy](experiments/carrier-phase-integration-20261104.json).
[Regresje](experiments/regression-carrier-phase-loop-batch-2026-11-04.json).
[Odtworzenie](experiments/loop-carrier-phase-clean-restore-20261104.json).
Raport zbiorczy sprawdza aktualne hashe źródeł, korpusów, dowodów instrukcji,
checkera, skryptu prób przekłamań, archiwum i chronionych plików.

Odtwarzanie: restore_loop_scenarios.py, następnie replay_loop_graph.py ze
źródłem `loop-restart-live-20261028c-calendar-later-20261029-club-later-story-later`, flagą profilu z tabeli i odpowiednim `--calls 32`
lub `--calls 55`. Profile wymagają uruchamiania sekwencyjnego. Dla etykiet
wynikowych check_loop_continuation_guards.py przyjmuje
`--commentary --audit-unused-scope`.

Dalsza praca: połączyć gałąź taktyczną006C6297, jej konsekwencje oraz właściwe
wznowienie zdarzenia6, po czym kontynuować tę samą pętlę do następnej granicy.

To prywatne wykonanie oryginału z jawnego composite, bez nowego pomiaru live
ani zmian EXE, zapisu, tablicy RNG i wejścia. **32 pełne obiegi nie spełniają55
dlaG2**. Obiegi roota nie stanowią wymaganej dlaG3 serii co najmniej20 akcji
tej samej klasy. Punkty3–4 pozostają otwarte.
