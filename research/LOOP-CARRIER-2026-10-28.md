# Ruch posiadacza i cztery pełne korzenie — 2026-10-28

Dalszy ciąg i aktualna granica: [odbicie i odzyskanie piłki](LOOP-DEFLECTION-2026-10-28.md), 3866 RNG → `006FA490`.

Ten sam proces oryginału i ten sam `Match_State` kończą **cztery pełne wywołania
`006B98C0` po 3120 uporządkowanych RNG**, z całą areną 1 MiB bez różnic.
Próba żądająca 55 wywołań wykonuje cztery pełne i piąte częściowe: **3669 RNG**,
zero różnic areny, losowań oraz obserwowanych lokalnych wartości, granica
**`006F6040`**, przyjęta próba przechwytu. Punkty 3–4 i G2/G3 pozostają otwarte.

Wejście `loop-commentary-paused-v3-20261027` pochodzi ze stabilnego surowego
zrzutu zatrzymanej gry. Nowe wyniki są syntetycznym wywołaniem korzenia
w prywatnym oryginale. Nie są nowym pomiarem live; wcześniejszy pomiar live
obejmuje 394 RNG. Nazwy wejścia i archiwum zachowują datę jego pozyskania.

## Osiągnięte odcinki

| Sufiks scenariusza V3 | RNG | Granica | Pełne / podjęte / żądane wywołania |
| --- | ---: | --- | --- |
| `carrier-score-calls55` | 2161 | `006F0E2D` | 2 / 3 / 55 |
| `carrier-selected-calls55` | 2161 | `006F0E5D` | 2 / 3 / 55 |
| `carrier-message-calls55` | 2163 | `006F39A5` | 2 / 3 / 55 |
| `carrier-complete-calls3` | 2343 | normalny powrót `0` | 3 / 3 / 3 |
| `carrier-complete-calls55` | 2913 | `0070030D` | 3 / 4 / 55 |
| `action7-complete-calls4` | 3120 | normalny powrót `0` | 4 / 4 / 4 |
| `action7-complete-calls55` | 3632 | `006FCF2C` | 4 / 5 / 55 |
| `rare-complete-calls55` | 3669 | `006F6040` | 4 / 5 / 55 |

Każde wykonanie oryginału powtórzono identycznie. Wyłączenie obserwatora
lokalnych wartości pozostawia identyczny stan i RNG. Porównania na granicach
sprawdzają osiągnięte i zainicjalizowane wartości; normalne powroty mają pustą
tabelę ABI i porównują całą arenę oraz uporządkowane losowania.

## Integracja i poprawki

- Prefiks ruchu komendy 15: zmęczenie, ocena umiejętności, pogoda, faza i RNG.
  Rzeczywisty selektor `006C87E0` wraca bez przeciwnika; wynik nie jest wejściem portu.
- Osiągnięte powodzenie ruchu bez przeciwnika: liczniki, ocena, faza i komentarz
  `1F48`, rzeczywista kolejka komentarzy oraz wspólna końcówka ruchu.
- Końcówka ruchu posiadacza aktualizuje pozycję piłki i wraca przed korektą
  ustawienia zawodnika bez piłki. Usunięto nieprawidłowy dodatkowy RNG(360);
  źródło: oryginalne warunki powrotu przy `006F41BA` i odpowiadająca gałąź strony 0.
- Akcja 7 w czwartym przebiegu: osiągnięta punktacja akceptacji, klasyfikacja
  kierunku, komentarz `21E4`, faza piłki i skan boiska. Akcja 7 przekazuje tryb 0
  do przechwytu i nie wykonuje początkowego RNG(4) rodziny 1F/3C/3D.
- Następny odbiór fazy 0, komenda 13: rzeczywiste odrzucenie kandydatów bramką
  tego rodzaju i powrót bez przeciwnika, ryzyko oraz przejęcie piłki. Wspólne
  moduły dopuszczonego kandydata są podłączone, ale ta próba nie stanowi dowodu
  osiągnięcia dopuszczonej gałęzi rodzaju 13.
- Rzadki gate w piątym przebiegu ujawnił ponowne użycie slotów stosu:
  `006FCC6B` zapisuje bajt X w dawnym slocie fazy, a `006FCCCF` bajt Y w dawnym
  slocie współczynnika pogody. Model zachowuje te zapisy po wykorzystaniu
  współczynnika w obliczeniu rozrzutu, a także aktualne znaczenie EBP/EBX.
- Diagnostyka przechwytu jest emitowana wyłącznie po faktycznym przechwyceniu
  jego wywołania. Globalny bufor sondy sprzed innej akcji nie jest wartością
  lokalną aktualnej ramki. Granice nowych komentarzy są kwalifikowane
  rzeczywistym miejscem CALL, aby wcześniejszy komentarz nie kończył próby.

Oryginalna sonda zawiera zweryfikowane relokacje i miejsca RNG nowych zakresów,
w tym prefiksu ruchu, jego tablicy skoków i gałęzi akcji 7. Brakujące gałęzie
pozostają jawnymi granicami. Rzadkie obliczenie `006FCF2C` przechodzi w osiągniętej ścieżce pola karnego
bez dodatkowego komentarza, po czym wykonuje zwykłą akcję i dochodzi do
przyjętej próby przechwytu. Dalszy odcinek to `006F6040`: helper zdarzenia
i skutki przechwytu. Zawodnik 24, jakość -100, tryb 2, dystans 1, próg 16,
ocena 190 i komenda 36 pochodzą z rzeczywistych argumentów i rejestrów oryginału.

## Powtarzalność

Piąte archiwum zawiera **348 surowych plików / 44 etykiety**. Czyste odtworzenie
pięciu archiwów daje **855 surowych / 425 pochodnych plików identycznych**
i zachowuje odmienne pliki lokalne. Guards wykrywają **112/112** mutacji na
końcowej granicy, **7/7** przy czterech normalnych powrotach i **12/12** przy
wyjściu selektora.

Cztery ukończone wywołania nie zastępują 55 jednostek G2 ani co najmniej 20
akcji jednej klasy G3. Nadal potrzebna jest dalsza integracja i odbiór live.

## Poprawka punktu kontrolnego

Pierwsza dodatkowa regresja dała 114/115 PASS. Podłączony ruch ujawnił, że
kwalifikacja callera `006FB512` zerowała lokalny checkpoint także dla dawnego
`006F0CCF`, przez co port wykonywał więcej instrukcji niż zapisany scenariusz.
Ograniczono to zerowanie do właściwego checkpointu ryzyka `006CFFBE`.
Powtórzenie obejmujące dawny ruch, trzy scenariusze ryzyka i siedem nowych
odcinków daje **11/11 PASS**; pierwszy raport z błędem pozostaje zachowany.
Nie dopasowano oczekiwanych danych korpusu.

[Zbiorczy raport regresji](experiments/regression-loop-carrier-final-2026-10-28.json)
zawiera **123 unikalne sprawdzenia PASS po poprawce i powtórzeniu**. Agreguje
115 wcześniejszych odcinków, siedem nowych, poprawkę checkpointu z testami
kontrolnymi oraz dodatkowy rzadki odcinek. Nie jest nowym pełnym przebudowaniem
całego core; raport wskazuje źródłowe uruchomienia i ich hashe.

Tożsamość oryginalnego EXE i istniejącego zapisu gry pozostała bez zmian;
`git diff --check` oraz parsowanie narzędzi Python również przechodzą.
