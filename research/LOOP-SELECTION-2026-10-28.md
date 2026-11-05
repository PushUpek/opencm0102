# Akcja 9, powrót selektora i odbiór — 2026-10-28

Punkty 3–4 pozostają otwarte. Wspólny stan portu i prywatnego oryginału kończy
7 wywołań `006B98C0`, ósme zatrzymuje się na `006E9B8A` po 6030 uporządkowanych
wejściach RNG. Żądano 55 wywołań. Cała arena 1 MiB jest zgodna. Osobna próba
kończy normalnie 5/5 korzeni po 4072 RNG. To nadal syntetyczne wywołania ze
stabilnego zrzutu zatrzymanej gry V3, bez nowego pomiaru wejść live.

## Co podłączono

- Wspólne przygotowanie oceny i ranking akcji 9, osiągnięta gałąź selektora.
- Rzadki komentarz `215B`, zwykły `1F70`, kolejka i helper pogody. Naprawiony
  argument pogody: oryginał używa kodu tymczasowego rekordu wejściowego nawet
  po ujemnym wyniku filtra; wcześniejszy port przekazywał zmieniony kod wiadomości.
- Losowania fazy/intensywności, lot, skan i oczekujące przybycie piłki.
- Właściwy powrót do `006FA490`, lookup i NULL-result. Zachowanie oryginalnego
  celu Y w argumentach rodzica mimo modyfikacji argumentów akceptacji.
- Jawny terminalny powrót dispatchera: nie kontynuujemy oceny po ukończonej akcji.
- `006C9CD0`: wyłącznie osiągnięty pusty zbiór kandydatów obu drużyn.
  Niepusty zbiór pozostaje granicą przed efektami; bez zastępowania wyniku helpera.
- Odbiór kąta <=90 przez istniejący forward-roster guard i rzeczywisty obrót.
- `006E996E..006E9B8A`: obliczenie siły, skutki zawodnika i wpływ sędziego przez
  istniejący pełny helper kierunku, z jawnym zatrzymaniem przed kontekstem człowieka.

## Niezależne porównania

Wszystkie etykiety poniżej mają prefiks `loop-commentary-paused-v3-20261027-`.
Raporty `research/experiments/<etykieta>-result.json` zachowują hashe wejść,
instrukcji, źródeł, powtórzenia i wynik porównania z oryginalnym PE.

| Scenariusz | RNG | Granica | Ukończone / podjęte |
| --- | ---: | --- | --- |
| selection-score-calls55 | 3873 | `006FAF21` | 4 / 5 |
| selection-rank-calls55 | 3875 | `006FB4D2` | 4 / 5 |
| selection-classify-calls55 | 3895 | `006FD2A1` | 4 / 5 |
| selection-message-calls55 | 3897 | `006FD647` | 4 / 5 |
| selection-ball-calls55 | 3902 | `006FFD85` | 4 / 5 |
| selection-complete-calls55 | 3934 | `006CFD70` | 4 / 5 |
| selection-lookup-calls55 | 3936 | `006FAB89` | 4 / 5 |
| selection-return-calls5 | 4072 | normalny powrót | 5 / 5 |
| selection-return-calls55 | 6000 | `006F6DAC` | 7 / 8 |
| receive-low-calls55 | 6001 | `006F6E96` | 7 / 8 |
| receive-low-complete-calls55 | 6029 | `006E996E` | 7 / 8 |
| receive-direction-power-calls55 | 6030 | `006E9B8A` | 7 / 8 |

Na ostatnim checkpoincie porównano także dwa zainicjalizowane wyjścia helpera,
surowe bity współczynnika i korektę. Wyjście 0 wskazuje lokalną zmienną rodzica,
która na gałęzi bez zdarzenia nie została zainicjalizowana; nie jest porównywana
przed jej rzeczywistym zapisem. Analogicznie w ramce komentarza porównujemy
wyłącznie zainicjalizowany bajt celu, bez niezdefiniowanych trzech starszych bajtów.

## Regresje i odtwarzalność

- [140 scenariuszy pętli](experiments/regression-selection-loop-batch-2026-10-28.json)
  przeszło na jednym świeżo zbudowanym checkerze; raport ma pełne wyniki i hashe.
  Nie jest to deklaracja uruchomienia całego standardowego profilu core.
- [Helpery komentarza i lookup](experiments/regression-selection-helpers-2026-10-28.json):
  1536 przypadków komentarza, 1578 wywołań, 42668 RNG oraz 20 przypadków lookup.
- [Pełny kierunek](experiments/regression-selection-direction-2026-10-28.json):
  27 wcześniej zapisanych wejść live, 20 aktywnych ogonów, 92 RNG, zero różnic.
  Ta ponowna walidacja nie stanowi nowego przechwycenia live.
- Guards: selection-message 25/25, receive-low 18/18,
  receive-low-complete 8/8, receive-direction-power 12/12 celowych uszkodzeń wykrytych.
  Flagi zakresu są zmieniane tylko na checkpointach, których dotyczą.
- Archiwum komentarza: 492 pliki, 62 etykiety. [Czyste odtworzenie pięciu archiwów](experiments/loop-selection-clean-restore-20261028.json):
  999 surowych plików i 497 pochodnych identycznych; różniący się lokalny plik zachowany.
- Hashe obu EXE i izolowanego `test.sav` zachowane w raporcie helpera kierunku.

## Następna granica

`006E9B8A` prowadzi do grafu `005C6710`: fixture przez `match+4792`, fixture+14,
global `00AE2C74`, context+4 i liczba klubów `00AE2378`. V3 ma niezerowe fixture+14,
ale nie zawiera globalnego kontekstu człowieka. Zerowa wartość prywatnego PE nie
jest dowodem wartości procesu gry. Należy przechwycić cały ten graf w nowym,
stabilnym scenariuszu i znormalizować jego jawne wskaźniki, potem połączyć dalszą
część istniejącego `action_direction_complete` i powrót odbioru. Nie wolno dopisać
brakujących wartości do V3 jako rzekomo zmierzonych.

G2 nadal wymaga 55 ukończonych jednostek i rzeczywistej kompozycji pętli/okresu/
dispatchera bez atrap sterowania. G3 wymaga co najmniej 20 akcji tej samej klasy
bez resetowania stanu. Obecne 7 ukończonych korzeni nie spełnia tych warunków.
