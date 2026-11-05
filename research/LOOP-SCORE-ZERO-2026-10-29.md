# Zerowy wynik dispatchera i cel ruchu — 2026-10-29

Port przeszedł osiągniętą gałąź0071272C, wrócił do wspólnego dispatchera
oraz połączył wyznaczanie celu i obrót zawodnika. Zgodność do **00713A8E po4372
losowaniach**. Nadal **5 pełnych /6 podjętych /55 żądanych** wywołań roota,
w jednym procesie oryginału i jednym stanie portu. Szósty obieg jest częściowy;
punkty3–4 i bramki G2/G3 pozostają otwarte.

## Zakres i wejście

Użyto tego samego jawnego wariantu
`loop-restart-live-20261028c-calendar-later-20261029-club-later-story-later`.
Nie zmieniono jego surowego wejścia ani nie dodano kolejnych odczytów live.
Historyczny rzeczywisty held root i późniejsze odczyty kalendarza, klubów i ID
nie są jednoczesnym capture. Ten krok to prywatna kontynuacja kontrolowanego
wariantu, nie nowy pomiar live ani odbiór G2/G3.

## Gałąź zerowego wyniku

Po rzeczywistym RNG z progiem polaE1 i ewentualnym RNG(4) port przechodzi
warunki strony, połowy boiska i atrybutów106/10B. Osiągnięty zawodnik ma
side0, pozycję(8,7), atrybut95 równy13. W tym przebiegu wykonuje się rzeczywisty
CRT `_CIpow(13,3)`, dodanie przesunięcia i `__ftol` w oryginale. Port oblicza
wartość arytmetycznie, bez podstawionego wyniku helpera.

EDI jest stałą1000 załadowaną przy00711F50 i zachowaną przez pośrednie calle.
Odejmowany jest od niej1000 wyłącznie dla właściwej gałęzi pola bramkowego.
Tu przesunięcie pozostaje1000, dodatek do wyniku wynosi3197, a lokalny wynik
frame+14 zmienia się z-600 na2597; frame+20=1000. Obie wartości porównano.

Jawna domena obliczenia potęgi obejmuje PC53 i dokładne całkowite wejścia0..32.
Inna precyzja, niecałkowity argument lub wartość spoza zakresu daje granicę
00712828; w tym kroku niezależny zintegrowany przebieg potwierdza osiągnięte13,
nie wszystkie możliwe wartości tej domeny. Nie zastąpiono CRT tabelą odpowiedzi.

Po tym fragmencie port realizuje dalsze warunki odległości, x i pola109,
warunkowy RNG polaB1 oraz arytmetykę w polu bramkowym. Osiągnięty x=8 pomija
te dodatkowe bloki. Powrót prowadzi bezpośrednio do00712C91, z pominięciem
zwykłego bloku flag0071294B. Stan gałęzi zerowany jest przy każdym nowym
wejściu do bramki, więc wcześniejsze dispatchery nie dziedziczą tej decyzji.

## Dalszy cel ruchu

Po powrocie wykonują się istniejące moduły kierunku, marginesów, rankingu,
wyboru akcji i bramki ruchu. Pierwsza kolejna niepołączona ścieżka pojawiła się
na0071396F. Połączono jej osiągniętą alternatywę: obecny sąsiad, tryb4 lub
niezerowy atrybut109. Alternatywa bez tych warunków zachowuje granicę00713989.

Wartości współrzędnych z frame+1F/+35 ograniczane są signed do0..8 i0..11.
W tym przebiegu są to-1/-1, czyli ograniczony cel **(0,0)**; nie jest to(7,7).
Frame+3C i+38 mają0 i zostały niezależnie porównane. Zgodnie z kierunkiem
strony wybierany jest cel bezpośredni lub pośredni z dzieleniem całkowitym,
a rzeczywisty006F4920 obraca zawodnika. Port używa istniejącego modułu obrotu.
Na00713A8E nie wykonano jeszcze dalszego przemieszczenia z piłką.

## Dowody

| Punkt | Granica | RNG | Pełne/podjęte |
|---|---|---|---|
| Potęga i zmiana wyniku |0071284B|4361|5/6|
| Powrót całego osiągniętego bloku |00712C91|4361|5/6|
| Dalszy wybór ruchu z piłką |0071396F|4369|5/6|
| Cel i powrót z obrotu |00713A8E|4372|5/6|

[Raport integracji](experiments/score-zero-integration-20261029.json) zawiera
hashe wejścia, źródeł i korpusów oraz wartości lokalne. Każdy punkt: pełna
arena1 MiB, uporządkowany RNG i zainicjalizowane obserwacje callera zgodne;
powtórzenie oryginału identyczne, przebieg bez obserwatorów identyczny.
Nie są to cztery niezależne resety udające jedną pętlę: każdy korpus wykonuje
cały budżet od tego samego wejścia w pojedynczym oryginalnym procesie.

[Świeży wspólny checker](experiments/regression-score-zero-loop-batch-2026-10-29.json):
**201/201 PASS**. Testy przekłamań **87/87,87/87,87/87 i89/89**; po jednym
nieaktywnym odziedziczonym zakresie osobno. Obejmują wyzerowanie nowej domeny
w obu arenach i mutacje surowego argumentu95 do14 oraz13.5. Wyniki mutacji to
kontrole czułości, nie dodatkowe zmierzone przebiegi oryginału.

Archiwum pętli:1009 surowych plików /128 etykiet. Audyt rejestruje344 kontrole;
wszystkich344 nie wykonywano w tym kroku.
[Czyste odtworzenie siedmiu archiwów](experiments/loop-score-zero-clean-restore-20261029.json):
**1518 surowych i751 pochodnych plików identycznych**, lokalne różniące się
dane chronione. Hashe EXE gry, kopii runtime, zapisu i RNG pozostały zgodne
z wartościami ochronnymi. Stare wejście held20261028c pozostało bez zmian.

## Dalsza pierwsza granica

Kontynuować caller00713A8E: warunkowy komentarz1F44, wybór komendy17/18,
wywołanie006F09F0 i dalszą pracę z piłką. Dotychczasowy loop_carrier_score
obsługuje osiągniętą komendę15 z zerowym czwartym argumentem; inne ścieżki
muszą być połączone i porównane na właściwym callerze.

Próba eksploracyjna po usunięciu starej granicy doszła w prywatnym oryginale
do komentarza20D2 przy006F329C, podczas gdy port zatrzymał się wcześniej na
0071396F. Nie zaliczono tej niezgodnej próby. Następnie wyrównano porównanie
na pierwszej granicy portu i osobno potwierdzono obrót do00713A8E. Nie ma
zgodnego szóstego pełnego obiegu ani nowego G3. G2 wymaga55 pełnych jednostek,
a G3 co najmniej20 akcji tej samej klasy bez resetowania stanu.
