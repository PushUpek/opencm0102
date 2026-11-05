# Rating drużyny i kontekst wyniku — 2026-10-29

Punkty 3–4 i G2/G3 pozostają otwarte. Ciągła próba z rzeczywistego wejścia
`loop-restart-live-20261028c` przechodzi rating i kontekst wyniku:
**4 pełne /5 podjętych /55 żądanych**, **2999 RNG do006DF5C4**.
Nie przybył pełny obieg. Nie wykonano nowego pomiaru w działającej grze;
prywatny oryginalny x86 i jeden stan portu kontynuują uprzedni zrzut live.
Historyczny syntetycznyV3 pozostaje osobnym scenariuszem11/12/55.

## Połączenia

`006C54A0 → 006DF460 → 006E86D0 → 006DF59D → 006CE310 → 006DF5C4`.

Samodzielny `records.player_rating` jest podłączony do rzeczywistego callera.
Adapter pobiera seed, ID, zdolności i relację z surowych rekordów. Bierze
pod uwagę rzeczywistego trenera albo właściciela klubu; brak przechwyconego
rekordu nie jest zastępowany zerem ani odpowiedzią helpera. Pierwsza osiągnięta
drużyna ma NULL trenera oraz właściciela, więc na tej ścieżce wykonuje się
obsługiwana relacja bez partnera. Dotyczy to22 aktywnych zawodników obu składów,
ponieważ006DF460 ocenia oba składy z perspektywy jednej drużyny.

Odtworzono przejście po40 slotach, pominięcie nieaktywnych, signed AX,
sumowanie obu stron, mnożenie przez50 i signed dzielenie przez11 oraz wybór
kolejności według team+18. Wszystkie22 wyniki zawodników są porównane osobno;
nie wystarcza zgodność sum. Przeskalowane sumy: **5431 i7340**.

Następnie wykonuje się istniejący port `geometry.score_context` z rzeczywistym
fixture, wynikami, flagami i okresem. Pięć wartości wyjściowych oraz AL są
porównane przy powrocie006DF5C4. W osiągniętym przypadku wszystkie sześć
wartości to0; szerokie warianty tego helpera mają wcześniejszy osobny oracle.
Nie zaliczono tego jako sześciu nowych klas akcji.

[Agregacja do006DF59D](experiments/loop-restart-live-20261028c-restart-rating-aggregate-calls55-result.json).
[Agregacja i kontekst do006DF5C4](experiments/loop-restart-live-20261028c-restart-score-context-calls55-result.json).
W obu przypadkach cała arena1 MiB, uporządkowany RNG i zainicjalizowane
obserwacje ABI są zgodne. Oryginał powtórzono, a odczyt wyników zawodników
wyłączono w osobnym przebiegu: stan, RNG i pozostałe zainicjalizowane wartości
pozostają identyczne.

## Graf danych i poprawka harnessu

Opcjonalny descriptor `RAT1` przyFF130 oznacza obecność zmierzonego kontekstu
ratingu; FF134 zawiera rzeczywisty seed12345. Typowane są pola staff+1A,+1E,
+39,+61,+69 i club+53,+CF. Wskaźniki muszą mieć zmierzony rekord lub rzeczywistą
wartość NULL. Zachowano aliasy i historyczne layouty scenariuszy bezRAT1.

Pierwsze porównanie ujawniło błąd harnessu: etykiety globali ratingu były
odtwarzane pod adresami procesu gry, podczas gdy instrukcje prywatnego obrazu
EXE czytały jego kopię danych. Oryginał dostawał przez to początkowy seed0,
a port zmierzony12345. Próba nie przeszła i nie została uznana za dowód.
W trybie agregacji dwanaście globali (seed, limit staff i stałe narodowości)
trafia teraz do prywatnego modułu. Bajty wejścia nadal pochodzą wyłącznie
ze zrzutu. Wyników helperów nie podstawiono.

[Kontrola12 globali,22 wyników i chronionych plików](experiments/restart-rating-integration-20261029.json)
potwierdza odpowiedni rodzaj każdego regionu grafu oraz zgodność SHA EXE,
izolowanej kopii EXE, test.sav i tabeli RNG z uprzednimi wartościami.

## Weryfikacja i odtwarzanie

- [171/171 regresji pętli PASS](experiments/regression-restart-rating-loop-batch-2026-10-29.json),
  jeden świeży checker; zachowane wszystkie169 wcześniejszych scenariuszy.
- [62/62 celowych przekłamań wykrytych](experiments/loop-restart-live-20261028c-restart-score-context-calls55-guards.json).
  Obejmuje wyniki każdego slotu, liczbę wywołań, sumy, kontekst wyniku,
  budżet, RNG i brak descriptoruRAT1. Dodatkowe próby zmieniają seed,
  current ability i surowy WORD relacji jednocześnie w wejściowej i końcowej
  arenie: odrzucenie wynika wtedy z obliczonych wartości, a nie z prostego
  porównania zmienionego bajtu z niezmienionym oczekiwaniem.
- Jeden odziedziczony znacznik zakresu fazy4 jest nieaktywny na tej ścieżce;
  pozostaje jawnie wyłączony z liczby wykrytych przekłamań.
- Archiwum komentarzy: **748 plików/95 etykiet**. Manifest audytu313 pozycji.
- [Czyste odtworzenie sześciu archiwów](experiments/loop-restart-rating-clean-restore-20261029.json):
  **1256 surowych/622 pochodnych identycznych**. Odmowa nadpisania różnego
  lokalnego pliku również sprawdzona.

```sh
PYTHONDONTWRITEBYTECODE=1 python3 tools/runtime_probe/replay_loop_graph.py \
  loop-restart-live-20261028c --restart-score-context --calls 55
```

## Co pozostaje

Następna osiągnięta granica to006DF5C4: dalsza arytmetyka oceny nastawienia
006DF460 i jej rzeczywista kontynuacja w przygotowaniu wznowienia. Należy
porównać czynniki zależne od ratingów, udziałów zdarzeń i zegara, zachowując
x87 oraz zapis double do local_10. Przy niezerowym match+8EA5 kolejne
wywołania to006CBBB0 dla obu stron. Następnie trzeba ponowić ciągłą próbę55. Obsługa ratingu drugiej drużyny jako callera może wymagać
niezaimplementowanej jeszcze międzynarodowej relacji; nadal ma jawną granicę.
Zerowy match+8EA5 również pozostaje osobną ścieżką, zatrzymaną przed kontekstem.
Nie zamknięto całego006DF460 ani kompletnego wznowienia.

G2 wymaga55 pełnych jednostek, G3 co najmniej20 akcji jednej klasy bez resetu.
Obecne4 pełne obiegi z wejścia live ani historyczne11 syntetycznych nie
spełniają tych warunków.
