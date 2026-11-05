# Nowe wejście live i akcja 11 — 2026-10-28

Punkty 3–4 oraz G2/G3 pozostają otwarte. Nowy scenariusz pochodzi z rzeczywistego
wejścia meczu HSV–Man Utd. Port i oryginalny x86 wykonują z tego wejścia
**4 pełne /5 podjętych /55 żądanych** wywołań bez resetu, do **006E86D0 po2999 RNG**.
Osobny budżet4 kończy się normalnym powrotem po2994 RNG.
Historyczny wariant syntetycznyV3 zachowuje wynik11/12/55 i8439 RNG; to osobny
scenariusz, nie jedenaście obiegów z nowego pomiaru.

## Co zostało zmierzone w grze

`loop-restart-live-20261028c`: izolowana kopia CrossOver, PID Windows204,
`cm0102.exe -windowed -seed12345 -nonetwork`. Istniejący menedżer est test,
Man Utd, mecz towarzyski HSV–Man Utd, 28 lipca. Próba dodania innego menedżera
została anulowana; wykorzystano istniejący skład. Gra po pomiarze została na
pauzie, na ekranie taktyki po kontuzji Roya Keane'a. Nie zapisywano gry.

Zatrzymano prawdziwe wejście006B98C0: match030FBD10, argument1, CW027F (PC53),
clock1 i state0. Kolektor odczytał291 regionów zmiennych oraz3122 read-only,
w tym95 regionów kontekstu ratingu. Po potwierdzeniu odczytu wejścia tracer
uzbroił dopiero breakpointy końca zakresu i RNG. Pozwala to przygotować mecz
bez zatrzymywania każdego wcześniejszego losowania.

Zmierzony oryginalny prefiks kończy się przy007103E0 po394 RNG. Wejście i wyjście
mają powtórzone fizyczne odczyty. Tracer zakończył się zerror0, a wszystkie trzy
bajty breakpointów fizycznie potwierdzono po przywróceniu (81/83/51).
Dwie wcześniejsze próby nie dostarczyły korpusu: pierwsza nie doczekała wejścia,
a druga została przerwana przed nim. Żadnej nie zaliczono do pokrycia.

[Surowy pomiar i kontrola przywrócenia](experiments/loop-restart-live-20261028c-capture-check.json).
[Port kontra rzeczywisty prefiks394 RNG](experiments/loop-restart-live-20261028c-measured-prefix-check.json):
cała arena1 MiB i uporządkowany RNG bez różnic. Ten pomiar obejmuje tylko
prefiks, bez pełnego obiegu live. Dalsze obiegi wykonuje prywatny proces
oryginału i jeden stan portu, z tego samego surowego wejścia.

## Usunięte osiągnięte granice

- Akcja11: wspólny ranking, koszt ruchomego odbiorcy w końcowej tercji,
  wybór wiadomości, faza i siła piłki, skan bez dodatkowego losowania trybu.
  Tablica oryginału kieruje11 i7 do tej samej gałęzi skanu.
- Odbiór bez przeciwnika w fazie1: rzeczywisty wybór21CC/21DB/21DC/1F47,
  z zachowaniem kolejności i warunkowości obu losowań.
- Podanie31 w niezerowej fazie: właściwa grupa wiadomości203E..2059,
  zależna od ruchu odbiorcy i wcześniejszego stanu posiadania.
- Odbicie za linię boczną: połączono istniejący port006CD490 i kolejkę
  komentarzy z006CD770; pozostałe gałęzie linii końcowej nadal mają granicę.

Kolejne pełne porównania zatrzymywały się przy712,714,729,730,736 i737 RNG.
Próby55 zatrzymane wcześniej niż oryginał były nieudane i nie zostały utrwalone
jako PASS. Po usunięciu kolejnych granic finalne porównanie osiąga2999 RNG.
Żadna odpowiedź helpera ani końcowa wartość z oracle nie jest wejściem portu.

[4/5/55, granica006E86D0](experiments/loop-restart-live-20261028c-restart-rating-entry-calls55-result.json).
[Normalny powrót czterech obiegów](experiments/loop-restart-live-20261028c-restart-rating-entry-calls4-result.json).
Porównano całą arenę1 MiB, ordered RNG i zainicjalizowane ABI. Powtórzenie
oryginału oraz przebieg z pasywnym obserwatorem są identyczne.

## Regresje i odtwarzanie

- [169/169 scenariuszy pętli PASS](experiments/regression-rating-loop-batch-2026-10-28.json)
  na jednym świeżo zbudowanym checkerze, w tym rzeczywisty prefiks394 RNG.
- [14/14 przekłamań wykrytych](experiments/loop-restart-live-20261028c-restart-rating-entry-calls55-guards.json):
  argumenty ratingu, ratingi klubów, arena, PRNG, budżet, descriptorRST1
  i rzeczywisty kontekst kierunku. Jeden odziedziczony znacznik zakresu fazy4
  jest na tej ścieżce nieaktywny i został jawnie wyłączony z liczby wykryć.
  Opcja `--audit-unused-scope` raportuje takie znaczniki osobno;
  domyślny tryb wcześniejszych kontroli pozostaje ścisły.
- Archiwum komentarzy732 pliki/93 etykiety, manifest audytu311 pozycji.
  Utrwalono również rzeczywiste wejście, wyjście, trace i kontrolę odpięcia.
- [Czyste odtworzenie sześciu archiwów](experiments/loop-rating-clean-restore-20261028.json):
  **1240 surowych/614 pochodnych identycznych**, z potwierdzoną odmową
  nadpisania różnego lokalnego pliku.
- SHA oryginalnego EXE, izolowanej kopii, test.sav i tabeli RNG pozostają
  zgodne z uprzednimi wartościami; hashe są w raporcie pomiaru.

## Następny odcinek

Nowy zrzut zawiera rzeczywisty seed12345, staff, dane zawodników, trenerów,
klubów i narodowości. Trzeba nadać temu grafowi typowane relokacje i połączyć
samodzielny port006E86D0 z agregacją006DF460 do006DF59D. Pierwsza osiągnięta
drużyna ma NULL trenera i NULL właściciela klubu, więc wszystkie22 aktywne
rekordy używają relacji bez partnera. Dla drugiej drużyny11 rekordów ma ten sam
klub, a11 wymaga dalszej oceny narodowości. To [analiza surowych tożsamości](experiments/live-restart-rating-dependencies-20261028.json),
nie wynik helpera. Nie należy wymuszać jednej relacji na oba zespoły.

Samodzielny rating ma już63 360 porównań/0 różnic, ale jego integracja z tym
grafem i następnym score context nadal wymaga osobnego oracle. Po tym należy
ponawiać ciągłą próbę55 i usuwać pierwszą osiągniętą granicę. G2 wymaga55 pełnych
jednostek, G3 co najmniej20 akcji jednej klasy bez resetowania; obecne wyniki
nie spełniają tych warunków.
