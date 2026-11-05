# Szósty pełny obieg po ruchu z piłką — 2026-10-29

Połączono osiągniętą ocenę kandydata, bramkę komendy17, powrót selektora,
komentarz20D2, przemieszczenie i powrót do roota oraz jego losowanie zależne
od akcji17. Wynik: **6 pełnych /7 podjętych /55 żądanych** wywołań roota
w jednym procesie oryginału i jednym stanie portu. Cała arena1 MiB oraz
**5140 uporządkowanych losowań** są zgodne. Siódmy obieg jest częściowy.
**Punkty3–4 i bramki G2/G3 pozostają otwarte.**

## Osiągnięta ścieżka

Pierwszy kandydat selektora komendy17 to slot30, token20007BDA. Istniejący
moduł współczynnika został podłączony do rzeczywistych flag, ról i atrybutów.
Współczynnik wynosi0.16275939345359802, odległość13.530625343322754.
Dwa RNG mają próg30 minus signed atrybut106; tutaj atrybut wynosi3.

Bramka17 jest osobna od bramki16. Dla osiągniętego kandydata spoza roli
bramkarza jej baza wynosi12/8 zależnie od flagi100 w stanie, albo3 dla źródła
w roli bramkarza. Próg to signed atrybuty10A+10D minus połowa odległości,
z zapisem double; porównywany wynik zawiera losowanie oraz signed atrybut104
źródła. Osiągnięty próg **10.234687328338623**, wynik **48**: odrzucenie.
Nie podstawiono NULL ani wyniku helpera. Po obejściu rzeczywistej listy
selektor wraca z NULL; zaakceptowany kandydat nadal kończy się granicą006C8F1D,
a niepołączona alternatywa roli bramkarza —006C8E11.

Caller ruchu otrzymuje komendę17, ale źródło nadal ma zapisany stan13.
Wartość17 zostaje zapisana dopiero po powrocie całego helpera. Wcześniejszą
notatkę o stanie15 poprawiono na podstawie zarchiwizowanej areny.
Dla osiągniętego celu kolejnej komórki(7,6), pozycji(8,7), strony0 i zerowych
argumentów dodatkowego kontekstu oraz trybu wybierany jest komentarz20D2.
Port klasyfikuje go z geometrii i stanu; obsługę innych niepołączonych wyjść
pozostawia na rzeczywistych granicach.

Komentarz wykonuje istniejący moduł kolejki/replay. Następnie siatka,
reakcje, koszt energii i aktualizacja piłki prowadzą do powrotu helpera,
zapisu stanu17 oraz powrotu do roota. Nowa bramka roota oblicza
`FTOL(2010 - atrybut71 * 100)` dla17 i odpowiednik z atrybutuC1 dla18.
Zerowy wynik RNG ustawia flagę ograniczania kolejnych wywołań zawodników,
która utrzymuje się do końca tego obiegu. Warunkowy RNG(10) i porównanie
z signed atrybutem104 zachowują kolejność oryginału. Ten przebieg potwierdza
osiągnięte wykonanie; nie stanowi osobnej walidacji wszystkich alternatyw
flagi ani komendy18.

## Dwie poprawki regresji

Wspólny wynik ruchu ogranicza przyrost w player+19C od góry do zera.
Oryginalne x87 porównuje zero z wartością. Port miał przeciwny kierunek
ograniczenia: w nowym przebiegu dawał125 zamiast80. Po poprawce80 i cała
arena zgadzają się z oryginałem przed komentarzem.

Adapter siatki aktualizuje piłkę razem z ruchem jej posiadacza. Ten konkretny
caller006F3A67 wykonuje jednak reakcje innych zawodników przed publikacją
nowej pozycji piłki. Zachowano jego kolejność, pozostawiając wspólny adapter
siatki bez zmiany kontraktu. Diagnostyka oryginału pokazała dla zawodnika22:
piłka(8,7), obrót z(6,7) do(6,8). Przed poprawką port widział już piłkę(7,6)
i obracał do(5,8). Kąt wynosił303 zamiast348 przy identycznym RNG.
Po poprawce348 i pełna arena są zgodne.
[Zapis diagnostyczny przed poprawką](experiments/carrier17-ball-publication-diagnostic-20261029.json)
zachowuje tę rozbieżność oraz argumenty obu wywołań.

## Porównania ciągłej pętli

| Punkt | Granica | RNG | Pełne/podjęte |
|---|---|---|---|
| Współczynnik kandydata17 |006C8B3C|4378|5/6|
| Próg i wynik bramki17 |006C8F0A|4379|5/6|
| Powrót selektora z NULL |006F0E5D|4379|5/6|
| Wynik i komentarz20D2 |006F329C|4381|5/6|
| Powrót ruchu do roota |006BA3B9|4393|5/6|
| Przejście bramki roota i szósty pełny obieg |006C8964|5140|6/7|

Każdy korpus wykonuje cały budżet od wspólnego wejścia w jednej ciągłej
pętli. Powtórzenie oryginału oraz wykonanie bez obserwatorów dają identyczny
stan, RNG i zainicjalizowane obserwacje. Pięć wcześniejszych checkpointów
powtórzono na końcowych źródłach po obu poprawkach.

Nowa granica006C8964 dotyczy już **innego callera, komendy15 i kandydata
2000785E (slot28)**. Źródło2000520A jest na(7,6) ze stanem17. Ten przypadek
nie dziedziczy zakresu zakończonego callera17. Native wrapper przywraca
zakres na rzeczywistym powrocie, a port przy wyjściu ze swojego adaptera.
Następna praca to współczynnik/bramka i dalszy wynik selektora15 w siódmym
obiegu; dotychczasowa walidacja pustej listy tego nie obejmuje.

## Weryfikacja i ograniczenia

[Raport integracji](experiments/carrier17-continuation-integration-20261029.json)
zawiera obserwacje, hashe wejścia, źródeł, korpusów i chronionych plików.
Świeży wspólny checker: **210/210 PASS**, obejmujący także wcześniejsze
scenariusze po obu poprawkach
([regresja](experiments/regression-carrier17-continuation-loop-batch-2026-10-29.json)).
Testy przekłamań: **44/44,48/48,43/43,41/41,39/39,37/37 PASS**.
Obejmują surowe atrybuty pierwszego kandydata17 oraz wyłączenie domeny.
Po dwa nieaktywne przypadki na scenariusz są wyłączone z liczby wykryć,
z jawnym powodem w raportach.

Archiwum pętli:1081 surowych plików /137 etykiet; rejestr audytu353 kontroli.
Czyste odtworzenie siedmiu archiwów: **1590 surowych plików i787 pochodnych
replay zgodnych**, z zachowaniem różniących się lokalnych danych
([raport](experiments/loop-carrier17-continuation-clean-restore-20261029.json)).

Wejście pozostaje tym samym jawnym wariantem kontrolowanym:
`loop-restart-live-20261028c-calendar-later-20261029-club-later-story-later`.
Held root oraz późniejsze odczyty kalendarza, klubów i ID nie pochodzą
z jednoczesnego capture. Nie dodano odczytów live, nie zmieniono wejścia,
EXE, zapisu gry ani tablicy RNG. Sześć pełnych prywatnych wywołań nie jest
odbiorem G2 (55 pełnych jednostek) ani G3 (20 akcji tej samej klasy bez resetu).
