# Wykonawca wznowienia stanu7 — 2026-10-30

Kontynuacja [przygotowania wznowienia](LOOP-RESTART7-CONTINUATION-2026-10-30.md).
**21 pełnych /22 podjęte /55 żądanych** wywołań roota bez resetu.
Osiągnięty selektor006CEB90(side0,kind7,NULL) oraz jego powrót są połączone
z pętlą. Pełna arena1 MiB i **16247 uporządkowanych losowań bez różnic**.
Dwudziesty drugi call dochodzi do00710AAF po aktualizacji zegara, energii
i kondycji. Nie jest jeszcze pełnym obiegiem. **Punkty3–4 i G2/G3 otwarte.**

## Wybór wykonawcy

Rzeczywiste wejście: strona0, stan7, piłka(4,2), bez posiadacza przed
przygotowaniem. Po ustawieniu zawodników selektor006CEB90 używa tablicy
006CF6E4; kind7 kieruje do006CF1F4. Piłka w środkowym pasie, w odległości
co najmniej4.1 od atakowanej bramki, prowadzi do fallback006CF556.
Ta osiągnięta gałąź nie pobiera RNG ani zewnętrznych klubowych preferencji.

Obliczenia korzystają z bieżącego stanu po layoutach, nie z zapisanego
wyniku selektora:

- iteracja20 slotów własnej drużyny, pominięcie nieaktywnych i bramkarza
  poza własnym polem bramkowym;
- slot>10 lub NULL info6D zostaje oznaczony255;
- ocena player+A1 minus kwadrat dystansu do piłki, z odtworzonym zapisem
  float32 dystansu oraz konwersjąFTOL do signed16;
- pierwszy kandydat inicjuje wynik, późniejszy zastępuje go tylko przy
  ściśle większej ocenie; remisy zachowują kolejność.

Oryginał zwraca wskaźnik znormalizowany20004E8E (slot4). Port oblicza go
samodzielnie. Punkt006C49E4 porównuje wskaźnik jako osobne metadata oraz
całą arenę; liczba RNG pozostaje15847. Pozostałe gałęzie selektora zachowują
jawne granice. Lustrzane warunki strony1 nie stanowią nowego dowodu live.

## Powrót do pętli

Podłączono006C49E4..006C4A3F: grid_move wykonawcy do piłki, faza8EA9=0,
ustawienie posiadacza006F0630, wyliczenie kierunku006F4920 względem(4,10)
dla strony0 oraz zapis player+19C=200. Następnie następuje rzeczywisty
powrót do callera, aktualizacja czasu/energii/kondycji i dalszy dispatch.
Pełna arena potwierdza także pozycje innych graczy, wskaźniki siatki,
liczniki i pozostałe skutki całego przebiegu.

| Wariant | Pełne/podjęte | RNG | Granica | Zegar w częściowym call |
|---|---|---|---|---|
| restart7-taker |21/22|15847|006C49E4|przed aktualizacją|
| restart7-complete |21/22|16247|00710AAF|po aktualizacji|

Następny krok wynika z oryginalnej tablicy713D5C: stan7, indeks5, wskazuje
00710D64. To wyzerowanie stanu i wywołanie006C6A30 z selektorem55 na00710DAA,
a dalej komenda55 poprzez006FA250. Nowe porównanie zatrzymuje się przed
wykonaniem tej gałęzi; nie dowodzi jeszcze zgodności jej wyniku.

## Sprawdzenie i odtwarzalność

Oba warianty mają identyczne powtórzenia oryginału i potwierdzoną neutralność
obserwatora. Świeżo zbudowany checker: **246/246 regresji pętli PASS**.
Próby przekłamań: **62/62 i63/63 wykryte**, po dwa nieaktywne deskryptory
wydzielone. Nowe próby cofają domeny wykonawcy i powrotu oraz zmieniają surową
ocenęA1 kandydata jednocześnie w wejściu i oczekiwanej arenie, aby wymusić
wykrycie różnicy obliczenia, zamiast samej różnicy surowego bajtu.

Archiwum pętli: **1369 surowych plików /173 etykiety**, rejestr389 kontroli.
Czyste odtworzenie siedmiu archiwów: **1878 surowych /931 pochodnych plików**
zgodnych SHA256; ochrona różniącego się lokalnego pliku PASS. Dowód instrukcji
zachowuje sprawdzoną relokację006CF25A →00A15E44.

[Raport integracji](experiments/restart7-taker-integration-20261030.json),
[regresja](experiments/regression-restart7-taker-loop-batch-2026-10-30.json),
[czyste odtworzenie](experiments/loop-restart7-taker-clean-restore-20261030.json).

To prywatne wykonanie oryginalnego kodu z tego samego jawnego wariantu
złożonego: wcześniejsze zatrzymane wejście roota i osobne odczyty kalendarza,
klubów oraz story. Bez nowych odczytów live i bez zmian game/runtime EXE,
test.sav, tablicy RNG oraz wejścia. 21 obiegów roota nie jest dowodem20 akcji
tej samej klasy wymaganych przez G3; G2 wymaga55 pełnych jednostek.
