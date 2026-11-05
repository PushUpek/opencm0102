# Obie oceny nastawienia i bramka menedżera — 2026-10-29

Punkty3–4 i G2/G3 pozostają otwarte. Wspólna pętla przechodzi już obie
osiągnięte oceny006DF460, ich powroty, warunkowe zmiany nastawienia i początek
dalszego przygotowania wznowienia. **4 pełne /5 podjętych /55 żądanych**,
**3000 RNG**, nowa granica **006C5985**, przed rzeczywistym005FD210.
Nie przybył pełny obieg. To prywatna kontynuacja wcześniejszego rzeczywistego
wejścia `loop-restart-live-20261028c`, nie nowy pełny obieg live.

## Rating drugiej drużyny

Połączono005407E0→005408C0→0053D980 na surowych tożsamościach klubów,
narodowości i krajów, z drugą narodowością, dziesięcioma stałymi krajów,
limitem staff i ratingiem klubu. Jawny descriptorNAT1 przyFF170 rozróżnia
przechwycony graf od jego braku. Nie podstawiono gotowej kategorii relacji.

Obsługiwane są bezpośrednie tożsamości, grupa pięciu ID, para krajów,
asymetryczna para i warunkowy fallback ratingu. Mieszany rating dzieli każdy
signed WORD osobno przez2. Brak kontekstu, potrzebna a nieobecna podstawowa
narodowość oraz warunkowa gałąźUSA/dat nadal dają jawną granicę.

[Druga agregacja](experiments/loop-restart-live-20261028c-restart-second-rating-aggregate-calls55-result.json):
**22 osobne wyniki i sumy8190/5900 zgodne**; ratingi klubów10000/8000.
Porównano całą arenę1 MiB, RNG i zainicjalizowane obserwacje callera.

[Niezależny oracle relacji](experiments/player-relation-result.json):
**4096 surowych grafów /0 różnic**, pełne oryginalne005407E0/005408C0 oraz
osiągnięte gałęzie0053D980. Obejmuje NULL, właściciela/trenera, aliasy,
grupy narodowości, progi13999/14000, granicęID<limit-16, signed ID i oddzielne
signed połówki. Korpus powtórzony, surowa arena bez zmian,6/6 przekłamań
wykrytych. Warunkowy lookupUSA przerywa oracle zamiast dostarczać fikcyjny
wynik. Nowy checker zachowuje **63 360 wcześniejszych ratingów PASS**
z niezmienionymi licznikami23220 manager/15840 relation.

## Ocena nastawienia i powrót do wznowienia

| Punkt porównania | Wynik |
|---|---|
| Współczynnik drugiej strony,006DF7E4 |zgodny bit po bicie|
| Przed korektą menedżera,006DFE06 |1.0|
| Po korekcie,006DFEA4 |0.9333333333333333|
| Powrót drugiego006DF460,006C56C6 |AL=4|
| Powrót obu ocen,006C56F1 |nastawy2/4; flagi zmian zgodne|
| Dalszy caller,006C5985 |3000 RNG; ID15892,16 wierszy,index15|

Oryginał wykonuje także rzeczywistą funkcję potęgowania00945FF0. Port liczy
kwadrat surowego pola manager+0E w osiągniętej gałęzi; **kontrakt tej korekty
jest obecnie ograniczony do wartości9 iPC53**. Inne wartości/precyzje mają
granicę przed potęgowaniem. Nie zadeklarowano ogólnej równoważności biblioteki
pow ani porównania jej nieużywanego dalej bitowego wyniku. Porównany jest
rzeczywisty współczynnik po korekcie oraz pełny stan i zwrot całego callera.

Dalsza gałąź zachowuje kolejność oczekiwania/RNG, WORD zegara, byte8EB7,
short-circuit testów trenera i warunkowegoRNG50. Kod resetuje lokalne flagi
zmian przy każdym wejściu we wznowienie, tak jak oryginalny caller.
Pozostałe wyniki meczu, kraje rozgrywek, minuty poza aktualnym kontraktem
oraz dalsze przypadki oceny nadal mają jawne granice.

[Zbiorczy raport i chronione SHA](experiments/restart-coach-integration-20261029.json).
Osobne raporty:
[factor](experiments/loop-restart-live-20261028c-restart-second-factor-calls55-result.json),
[manager entry](experiments/loop-restart-live-20261028c-restart-second-manager-entry-calls55-result.json),
[manager value](experiments/loop-restart-live-20261028c-restart-second-manager-value-calls55-result.json),
[tactical return](experiments/loop-restart-live-20261028c-restart-second-tactical-return-calls55-result.json),
[teams return](experiments/loop-restart-live-20261028c-restart-teams-return-calls55-result.json),
[coach gate](experiments/loop-restart-live-20261028c-restart-coach-gate-calls55-result.json).
Powtórzenia oryginału i przebiegi bez pasywnych obserwatorów pozostają identyczne.

## Rzeczywista pozostała zależność

005FD210 czyta flagę pod03666226, wybraną z kalendarza16 wpisów przez
ID15892−staff_limit15893+16=index15. Stary zrzut zawiera root i header,
ale nie zawiera tych czterech bajtów. Port zatrzymuje się **przed odczytem**.
DescriptorCAL1 zawiera wyłącznie już zmierzony rozmiar tabeli; brakująca flaga
nie została ustawiona na0 jako domyślną odpowiedź.

[Późniejszy odczyt działającej gry](experiments/restart-calendar-live-20261029.json)
potwierdził flagę0 i stabilny pełny fragmentD1 B przy dwóch odczytach. Root,
header, staff trenera, seed i limit staff są identyczne z wcześniejszymi
rekordami. Surowe bajty są [zachowane osobno](experiments/restart-calendar-live-20261029-raw.json).
**To nie jest pomiar jednoczesny ze starym wejściem root i nie został do niego
włączony jako potwierdzony historyczny stan.**

Dodano opcję `--restart-calendar` do kolektora zatrzymanego wejścia i pauzy.
Zbiera root, header orazD1 B każdego z maksymalnie32 wierszy, z ponownym
odczytem całości. Wymaga `--restart-context`. [Kontrola kolektora](experiments/restart-calendar-collector-check-20261029.json)
potwierdza stabilny i pusty graf oraz odrzucenie przekroczenia budżetu
lub zmienionego wiersza. Silnik breakpointów po tych zmianach przeszedł
self-test16 trafień, czyste odpięcie i child exit0; test nie dotykał gry.

Następny krok: nowe zatrzymane wejście z pełnym kalendarzem albo wyraźnie
oznaczony wariant kontrolowany z późniejszym rekordem; następnie połączenie
istniejącego `records.notify_manager_flag`, dalsze bramki i006C4290 dla
osiągniętego wznowienia. Żaden z wariantów nie upoważnia sam przez się do
zamknięcia55 jednostek/G2 ani20 akcji jednej klasy/G3.

## Regresje, przekłamania i odtwarzanie

- [183/183 regresji pętli PASS](experiments/regression-restart-coach-loop-batch-2026-10-29.json)
  na świeżym wspólnym checkerze; wszystkie176 wcześniejszych scenariuszy zachowane.
- Nowe kontrole przekłamań, odpowiednio do siedmiu punktów:
  **58/58,21/21,12/12,12/12,11/11,15/15,14/14**.
  Raporty mają ten sam prefiks co raporty pozytywne i końcówkę `-guards.json`.
  Obejmują brakNAT1/CAL1 i zakres drugiej drużyny. Jeden odziedziczony,
  nieaktywny znacznik fazy4 pozostaje osobno wyłączony z liczby wykryć.
- Semantic test relacji zmienia wejściowy i końcowy WORD równocześnie,
  a potem wymaga odrzucenia z powodu obliczonych wyników. Używa istotnej
  zmiany WORDu: mała zmiana może zgodnie z oryginałem zniknąć po dzieleniu
  lub zaokrągleniu i nie jest wtedy dowodem błędu portu/checkera.
- Archiwum komentarzy844 pliki/107 etykiet, manifest audytu326 pozycji.
- [Czyste odtworzenie siedmiu archiwów](experiments/loop-restart-coach-clean-restore-20261029.json):
  **1353 surowych/670 pochodnych identycznych**; ochrona różnego lokalnego
  pliku także potwierdzona. Korpus drugiej agregacji został odświeżony po
  dodaniu typowanej relokacji team+1F; nie zaakceptowano rozbieżnego odtworzenia.
- Oryginalny EXE, izolowana kopia, test.sav i tabela RNG zachowały wcześniejsze SHA.

```sh
PYTHONDONTWRITEBYTECODE=1 python3 tools/runtime_probe/replay_loop_graph.py \
  loop-restart-live-20261028c --restart-coach-gate --calls 55
PYTHONDONTWRITEBYTECODE=1 python3 tools/penalty_oracle/run_player_relation.py
```
