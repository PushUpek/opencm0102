# Powrót pierwszej oceny i przejście do drugiej drużyny — 2026-10-29

Punkty 3–4 oraz G2/G3 pozostają otwarte. Osiągnięta gałąź oceny pierwszej
drużyny006DF460 wraca już do przygotowania wznowienia006C54A0. Pętla przechodzi
do drugiej drużyny i jej prawdziwego wywołania ratingu006E86D0.
**4 pełne /5 podjętych /55 żądanych**, **2999 RNG**. Nie zwiększono liczby
pełnych obiegów ani nie wykonano nowego pomiaru live. Wszystkie nowe próby są
prywatnym wykonaniem oryginału z wcześniejszego rzeczywistego wejścia
`loop-restart-live-20261028c`, przy jednym niezerowanym stanie portu.

## Połączone fragmenty

- `006DF5C4..006DF7E4`: współczynnik ratingów, udziałów zdarzeń i zegara,
  z właściwymi stałymi binary64, kolejnością działań x87, signed byte
  i zapisem/reloadem double. Dwa rzeczywiste006CBBB0 liczą aktywne sloty,
  zapisują match+4/+5 i korygują kontekst wyniku ich różnicą.
- Dalsza osiągnięta gałąź006DF460: wczesny czas, zerowy wynik i flagi kontekstu,
  status0 pierwszej strony, różne kraje klubów i NULL manager. Pozostałe
  domeny mają jawne granice. Nie zadeklarowano kompletności całego helpera.
- Końcowy współczynnik **0.7509405371512177**, bity **3FE807B47309C3D0**, jest
  porównany niezależnie przy006E019D, przed porównaniem z pamięcią poprzedniej
  oceny. To ważne, bo sam końcowy zwrot2 nie wykryłby części błędów arytmetyki.
- Rzeczywisty zwrot do006C56C6: **AL=2**, arena1 MiB i RNG bez różnic.
  W osiągniętym przypadku różnica względem poprzedniego współczynnika jest
  mniejsza niż0.5, więc oryginał zachowuje poprzednią nastawę.
- `006C56C6..006C56F1`: porównanie wyniku z poprzednią nastawą, warunkowe
  flagi zmiany i przejście do match+9102. Następnie drugie006DF460 pobiera
  rzeczywiste argumenty006E86D0; kolejność ratingów klubów wynosi10000/8000.

[Raport integracji i chronione SHA](experiments/restart-tactical-integration-20261029.json).

## Niezależne punkty porównania

| Zakres | Granica | RNG | Pełne/podjęte/żądane |
|---|---|---:|---:|
| Współczynnik i liczby zawodników |006DF7E4|2999|4/5/55|
| Końcowy współczynnik pierwszej oceny |006E019D|2999|4/5/55|
| Powrót pierwszej oceny do wznowienia |006C56C6|2999|4/5/55|
| Drugie wywołanie oceny drużyny |006DF460|2999|4/5/55|
| Argumenty ratingu drugiej drużyny |006E86D0|2999|4/5/55|

Raporty:
[factor](experiments/loop-restart-live-20261028c-restart-factor-calls55-result.json),
[value](experiments/loop-restart-live-20261028c-restart-tactical-value-calls55-result.json),
[return](experiments/loop-restart-live-20261028c-restart-tactical-return-calls55-result.json),
[second team](experiments/loop-restart-live-20261028c-restart-second-team-calls55-result.json),
[second rating](experiments/loop-restart-live-20261028c-restart-second-rating-entry-calls55-result.json).
Każdy porównuje pełną arenę, uporządkowany RNG i zainicjalizowane wartości
callera. Powtórzenie oryginału oraz przebieg bez pasywnych obserwatorów są
identyczne. Wszystkie zachowują zgodność z394 losowaniami zmierzonego live
prefiksu; dalsze2999 pozostają prywatną kontynuacją.

Wspólny adres006DF460 lub006E86D0 nie oznacza już zawsze pierwszego wywołania.
Jawny bit zakresu25 (0x02000000) rozróżnia przejście po pierwszej ocenie do
drugiej drużyny. Brak tego bitu zachowuje dawną semantykę korpusów. Port nie
otrzymuje zwrotu pierwszego helpera ani współczynnika jako rozwiązania wejścia.

## Weryfikacja

- [176/176 regresji pętli PASS](experiments/regression-restart-tactical-loop-batch-2026-10-29.json)
  na jednym świeżym checkerze. Zachowane wszystkie171 wcześniejszych prób.
- Celowe przekłamania: [19/19 factor](experiments/loop-restart-live-20261028c-restart-factor-calls55-guards.json),
  [13/13 value](experiments/loop-restart-live-20261028c-restart-tactical-value-calls55-guards.json),
  [9/9 return](experiments/loop-restart-live-20261028c-restart-tactical-return-calls55-guards.json),
  [16/16 second rating](experiments/loop-restart-live-20261028c-restart-second-rating-entry-calls55-guards.json).
  Usunięcie znacznika zakresu drugiej drużyny jest obowiązkowym wykryciem.
  Nieaktywny odziedziczony znacznik fazy4 jest osobno wyłączony z liczby wykryć.
- Próby zmieniające seed/current/relation jednocześnie w wejściu i oczekiwanej
  arenie dotyczą punktów porównujących wynik obliczenia. Nie są uruchamiane
  jako oczekiwane wykrycia przy samym zwrocie z cache lub przy argumentach
  następnego helpera, gdzie zmiana może zgodnie z kodem nie wpływać na wynik.
- Archiwum komentarzy: **788 surowych plików/100 etykiet**; audyt318 pozycji.
- [Czyste odtworzenie sześciu archiwów](experiments/loop-restart-tactical-clean-restore-20261029.json):
  **1296 surowych/642 pochodnych identycznych**. Ochrona różnego lokalnego
  pliku sprawdzona. Chronione EXE, izolowana kopia, test.sav i tabela RNG
  zachowały poprzednie SHA.

```sh
PYTHONDONTWRITEBYTECODE=1 python3 tools/runtime_probe/replay_loop_graph.py \
  loop-restart-live-20261028c --restart-second-rating-entry --calls 55
```

## Następny blok

Rating drugiej drużyny ma niepustego trenera i dane managera. Dla11 zawodników
tego samego klubu relacja jest już obsługiwana; pozostali11 mają inne
podstawowe narodowości. Trzeba połączyć005408C0→0053D980 z surowymi ID krajów,
drugą narodowością, limitem staff i warunkowym ratingiem klubu.

W tym zrzucie ID trenera15892 i limit15893 wykluczają fallback wymagający
ID<limit-16. Żadna z podstawowych narodowości obcych zawodników ani kraj ich
klubu nie trafia do warunkowej gałęziUSA (ID150). Wszystkie te dane są
przechwycone; następnym krokiem jest ich typowana integracja i porównanie
22 ratingów oraz sum drugiej drużyny. To analiza surowych zależności, nie
zaliczona walidacja wyniku niezaimplementowanego helpera. GałąźUSA wymaga
osobnego kontekstu daty i pozostaje poza obecnym kontraktem.

Po tym trzeba wrócić do drugiej oceny nastawienia, następnie do pozostałego
przygotowania wznowienia i ponowić próbę55. G2 nadal wymaga55 pełnych
jednostek; G3 co najmniej20 akcji jednej klasy bez resetu. Liczenie22
zawodników/ratingów nie jest spełnieniem G3.
