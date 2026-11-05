# Kalendarz, bramki menedżera i dalsze wznowienie — 2026-10-29

Połączono następny odcinek wspólnej pętli, do **006C668E po 3005 losowaniach**.
Nadal **4 pełne / 5 podjętych / 55 żądanych** obiegów. Punkty 3–4 i bramki
G2/G3 pozostają otwarte; w tym kroku nie przybył pełny obieg ani pomiar live.

## Pochodzenie danych

Oryginalne wejście `loop-restart-live-20261028c` zachowano bez zmian. Jego
prywatna kontynuacja pozostaje udowodniona do 006C5985 po 3000 RNG, przed
005FD210. Brakuje w nim historycznego wiersza kalendarza menedżera, index15.

Nowy `prepare_loop_calendar_variant.py` tworzy oddzielną etykietę
`loop-restart-live-20261028c-calendar-later-20261029`. Dodaje pełny surowy
wiersz D1B z [późniejszego odczytu](experiments/restart-calendar-live-20261029-raw.json)
jako readonly. Pięć otaczających rekordów jest identycznych ze starszym
wejściem. To sprawdza spójność wariantu, ale nie dowodzi jednoczesności.
Metadane wejścia, capture, cleanup i manifest archiwum jawnie opisują złożenie
starszego roota z późniejszym odczytem. Brakujące dane nie dostają domyślnego
wyniku helpera.

## Połączenie i porównania

Descriptor CAL2 zawiera jawne sloty adresów pełnych wierszy; brak slotu oznacza
brak danych i zatrzymanie. `records.notify_manager_flag` odczytuje właściwy
wiersz, zwracając flagę0. Następnie caller przechodzi osiągnięte bramki obu
menedżerów i pętlę strategii, a istniejący kontekst wyniku uczestniczy w wyborze
dodatkowego komentarza. Inne tryby sterowania i ścieżki wymagające dalszych
helperów mają jawne granice.

| Porównanie prywatnej kontynuacji | Granica | RNG |
|---|---|---|
| Powrót rzeczywistego 005FD210 |006C598A|3000|
| Obie bramki i pętla strategii |006C626A|3000|
| Wybór dodatkowego komentarza |006C668E|3005|

[Raport integracji](experiments/loop-calendar-composite-integration-20261029.json)
zapisuje hashe wejścia, generatora, późniejszego odczytu i korpusów.
Każdy wariant porównano z oryginałem: pełna arena, uporządkowany RNG,
zainicjalizowane obserwacje callera, powtórzenie oryginału oraz przebieg bez
obserwatorów zgodne. Końcowa obserwacja zawiera zainicjalizowany WORD zegara;
nie porównuje nieznanego wskaźnika jako dowodu zgodności.

## Walidacja

[Wspólny świeżo zbudowany checker](experiments/regression-calendar-composite-loop-batch-2026-10-29.json):
**186/186 PASS**, hash binarki nie zmienił się przez cały przebieg.
Testy przekłamań wykryły **15/15, 19/19 i 15/15** aktywnych mutacji; po jednym
nieaktywnym odziedziczonym zakresie wyłączono osobno. Obejmują usunięcie
CAL2, wyzerowanie wymaganego slotu15 oraz zmianę surowej flagi w obu arenach,
aby wynik nie przechodził wyłącznie dzięki oczekiwanemu zrzutowi.

Archiwum pętli zawiera 875 surowych plików i 111 etykiet. Rejestr audytu ma
329 wpisów; nie oznacza to wykonania wszystkich 329 w tym kroku.
[Czyste odtworzenie siedmiu archiwów](experiments/loop-calendar-composite-clean-restore-20261029.json):
1384 surowe i 685 pochodnych plików identycznych; różniący się lokalny plik
pozostaje chroniony. Hashe EXE gry, kopii runtime, zapisu i tablicy RNG
pozostały zgodne z wartościami ochronnymi w raporcie integracji.

## Pierwsza pozostała granica

006C668E poprzedza pobranie klubu z fixture oraz globalnego kontekstu B67A44,
potrzebnego callerowi 0069EB50. Druga gałąź ma analogiczny punkt006C6420.
Najpierw należy ustalić osiągnięty przebieg 00544820 (w tym 00540A50 i graf
rozgrywek); jego wczesny zwrot może ograniczyć wymagane zależności. Nie wolno
zastępować tej funkcji samym testem partycji ID klubów ani zerem z niepełnego
prywatnego obrazu. Potem pozostają pozostałe helpery komentarza i wznowienie
006C4290.

Próba kontynuacji bez pełnych zależności zakończyła prywatny oracle błędem
odczytu przy00544835. Nie jest awarią gry ani zaliczonym pokryciem. Końcowe
porównanie zatrzymuje się przed odczytem brakującego kontekstu.

Do zamknięcia punktu3 potrzebny jest dalszy powrót do ciągłej pętli i odbiór
według zdefiniowanych warunków; punkt4 wymaga usunięcia kolejnych faktycznie
osiągniętych granic. Ten krok usuwa trzy kolejne granice tylko w opisanym
wariancie kontrolowanym. G2 nadal wymaga55 pełnych jednostek, a G3 co najmniej
20 akcji tej samej klasy bez resetowania stanu.
