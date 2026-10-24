# Wariant dopuszczonego kandydata — 2026-10-24

## Zamknięty fragment

Po bramce006C8D8F dopuszczony kandydat wykonuje `RNG(4)` w006C8DEC.
Skok przez oryginalną tablicę006C9C70 wybiera:

| Wynik RNG | local11 | local12 | local13 |
| --- | --- | --- | --- |
| 0 | 42 | 44 | 33 |
| 1 | 45 | 44 | 33 |
| 2 | 43 | 44 | 33 |
| 3 | 46 | 44 | 33 |

To surowe bajty sterujące; ich znaczenia nie przypisano na podstawie wyglądu
akcji wGUI. Wszystkie ścieżki trafiają do006C8CCC. Port kończy się przed tym
wspólnym blokiem korekt. Odrzucony kandydat nie wykonuje nowego losowania.

Kod: `src/sim/geometry/action_target_variant.odin`,
`tools/penalty_oracle/action_target_variant.c` oraz odpowiadający checker.

Natywny test od rzeczywistego wejścia006C87E0:12288/0,PC24/53/64,32049 RNG,
3561 dopuszczonych kandydatów,131 mutacji. Warianty0/1/2/3 wystąpiły odpowiednio
889/898/873/901 razy. Powtórzenie i baseline/observer identyczne. Sprawdzone
CW,TOP,arena i pola wynikowe callera. Kandydaci odrzuceni wykonują prawdziwy
iterator i zwracająNULL; zaakceptowani są jawnie odwijani przy006C8CCC.
Nie jest to rzeczywisty wybór zwycięzcy.

Raport: `experiments/action-target-variant-result.json`.

## Dispatcher

`decision_execution_variant.odin` kontynuuje wcześniejszą,zweryfikowaną ścieżkę
na zaktualizowanych rekordach zawodników i stanie RNG. Ciągły oryginał od007110BB:
52/0,15 bramek,6 wywołańRNG(4),4764 RNG ogółem,59 mutacji oraz52 perturbacje
scratch. Zachowany kontrakt stosu i zgodność baseline/observer.

Raport: `experiments/decision-execution-variant-result.json`.
Granica0070ED8E nadal służy harnessowi do odwinięcia; reszta akcji i pełne
006CFE10 pozostają poza kontraktem. Dane wybranego zwycięzcy nie są fabrykowane.

## Live z identyfikacją rodzaju

Kolektor zapisuje teraz signed-byte rodzaju z `[ESP+258]` przy006C8D8F,próg,
losowanie bramki,warunkoweRNG(4),trzy bajty oraz stan PRNG po wariancie.

- Self-test na oryginalnym helperze:32/0,6 przejść/26 odrzuceń,normalny koniec
  procesu potomnego,7/7 instrukcji przywróconych,odłączenie,error0.
- Rzeczywisty mecz:32/0,18 akcji rodzaju16 i14 rodzaju15.11 kandydatów
  dopuszczonych,21 odrzuconych,43 RNG. PC53,baza5 trzydzieści razy,baza10 dwa.
- Warianty0/1/2/3:2/2/5/2,trzy granice0 w bramce. Brak przepełnienia kursora
  i brak rodzaju103 w tym śladzie. Replay identyczny,143 mutacje.
- Kolektor zakończony:7/7 instrukcji przywróconych,debugger odłączony,error0.
  Wspólne punkty odrzucenia/korekt poza aktywnym blokiem są ignorowane.

Raporty: `experiments/target-variant-tracer-self-test.json`,
`experiments/target-variant-live-result.json`. Ten pomiar identyfikuje rodzaj
callera,w odróżnieniu od wcześniejszego śladu bramki. Nadal nie obejmuje
pełnego wyboru celu ani późniejszych skutków akcji.

## Francuskie argumenty

Wybrane profile ID2:9887BC,9888B4,988A88 odwracają nazwy przez mapowanie
LDB `(1,0)`.48/0,42 mutacje,pełny bufor1024 bajtów i zwracany wskaźnik,
16 zestawów nazw: puste,63-bajtowe,spacje,apostrofy,procenty i bajty narodowe.
Kod formattera nie wymagał zmiany: wcześniejszy model respektuje mapowanie
argumentów rekordu. Oryginalny formatter i jego ścieżka językowa wykonują się
natywnie; adapterami pozostają plik i alokacje. Brak pełnej gramatyki/resolvera/GUI.

## Świeża pamięć kolejki

`parent_event_growing_queue` przyjmuje teraz jawny `allocation_fill:u8`,
domyślnieA5,na końcu dotychczasowej sygnatury. Ta wartość opisuje pamięć
zapewnianą przez adapter alokatora; nie jest przypisywana zachowaniuWindows.
Oryginalny kod kolejki sam inicjalizuje ID/marker nowych partycji,pozostałe
bajty zachowują zawartość dostarczoną przez alokację.

128×24=3072/0 z dwiema falami awarii/odzyskania i wartościami
00,01,5A,A5,FF,7F,80,33.119 mutacji,powtórzenie identyczne. Sprawdzone stare
partycje,hash,liczniki,ABI,własność i niezmienność utraconych ownerów. W porównaniu
z poprzednim,A5-korpusem licznik partycji różni się w128 krokach,a hash w2688.
Zatem parametr wpływa na obserwowalny stan,nie tylko na padding raportu.

Nie jest to model dowolnej niejednorodnej pamięci,pul ani wskaźnikowych aliasów.
Natywny adapter ma domyślneA5 dla dotychczasowych scenariuszy. Regresje:
English272/0,jednoargumentowe tłumaczenia432/0,włoskie/duńskie48/0,
poprzednie sekwencje kolejki1536/0 i3072/0; pakiety numeric,geometry,records.
Raport punktów4–5: `experiments/variant-followup-result.json`.

## Typ81 i dalsze prace

Ponowny skan tego samego,zweryfikowanegoPID316:15893 rekordy personelu,
654 aktywne,pula2800,zero kandydatów81. Nie zmieniano kariery w celu
wyprodukowania zdarzenia. `experiments/reaction81-variant-prerequisite.json`.

Następna zależność:006CB780 wywoływana przez wspólny blok006C8CCC; potem
korekta flag,punktacja od006C955D,pętla i zwycięzca. Pełne006CFE10,
pozostałe języki i GUI,pule oraz aktywna81 nadal są otwarte. Stage-5 wymaga
nadal pełnych meczów zgodnych z bramkąM10.

## Odtworzenie

```sh
python3 tools/penalty_oracle/run_action_target_variant.py
python3 tools/penalty_oracle/run_decision_execution_variant.py
python3 tools/penalty_oracle/run_variant_followup.py
python3 tools/runtime_probe/run_target_variant_self_test.py
python3 tools/runtime_probe/audit_target_variant_live.py
```

Ostatni skrypt odczytuje zachowany ślad i nie uzbraja debuggera.
