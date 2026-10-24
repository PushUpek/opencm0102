# Kandydat: bramka akcji15/16/103 — 2026-10-24

Zamknięty zakres tej serii kończy się na dopuszczeniu lub odrzuceniu pierwszego
kandydata. Dopuszczenie nie oznacza wybrania zwycięzcy. Kolejną granicą jest
losowanie `RNG(4)` w `006C8DEC`, a następnie wspólna punktacja i pętla wyboru.

## 1. Instrukcje i model

Selektor `006C8B3C` kieruje rodzaj16 do `006C8D62`, wspólnego także dla15/103.
Oryginalne `00717410 → 006C38C0` odczytuje słowo roli źródła z tablicy meczu,
po indeksie slotu0..10. Rola1 ustala bazę3; w pozostałych przypadkach bit0x100
słowa kandydata+198 ustala bazę5, brak bitu bazę10. Slot poza0..10 daje rolę0.

`006C8D8F` sumuje signed-byte atrybuty+10A/+10D, odejmuje dystans i zapisuje
próg f32. Następnie dzieli bazę przez zapisany współczynnik f32, wykonuje
oryginalne `__ftol` i `RNG` w `006C8DC6`. Kandydat przechodzi tylko gdy wynik
losowania jest mniejszy od progu; równość odrzuca. Każda operacja uwzględnia
PC24/53/64 i jawne zapisy x87. Oryginał wykonuje losowanie także z granicą0.

- Arytmetyka: `src/sim/numeric/action_target_gate.odin`.
- RNG/bramka: `src/sim/geometry/action_target_gate.odin`.
- Współczynnik i wybór bazy: `src/sim/geometry/action_target_admission.odin`.
- Niezależny oryginalny blok:73728/0,24576 naPC,23383 przejścia,
  50345 odrzuceń,10428 granic0,6444 przepełnienia kursora,84 mutacje.
- Ciągły oryginał od006C87E0:12288/0,3561 przejść,8727 odrzuceń,
  28488 RNG,107 mutacji. Arena,CW,TOP i wyniki baseline/observer zgodne.
  Przejście kończy się jawnym odwinięciem przy006C8DE5; odrzucenie wykonuje
  prawdziwy iterator i zwracaNULL dla pojedynczego kandydata.

Raporty: `experiments/action-target-gate-result.json` oraz
`experiments/action-target-admission-result.json`.

## 2. Ciągły dispatcher

`decision_execution_admission.odin` używa zmienionych przez dispatcher rekordów
zawodników i stanu RNG po wcześniejszych działaniach. Słowo roli jest jawnym
wejściem wybranym z tablicy dla aktualnego slotu źródła, a nie oczekiwaną bazą.

Rzeczywisty oryginalny caller od007110BB daje52/0,15 wywołań nowej bramki,
6 przejść,9 odrzuceń,4758 RNG i52 wykryte mutacje. Dodatkowo52 perturbacje
scratch oraz kontrola stosu. Źródłowa rola1 wystąpiła12 razy, baza10 trzy razy;
baza5 jest pokryta osobnym oracle i live, nie tym korpusem dispatchera.

Raport: `experiments/decision-execution-admission-result.json`.
Obserwator0070ED8E służy odwinięciu harnessu. Dalsza akcja i pełne006CFE10
pozostają otwarte, podobnie jak wybranie zwycięzcy spośród wielu kandydatów.

## 3. Live

Self-test na oryginalnym bloku:32/0,12 przejść i20 odrzuceń, normalny koniec
procesu potomnego. Przywrócone5/5 instrukcji i odłączenie,error0.

Nowy mecz w zweryfikowanym procesie316,wątek320:32/0,14 przejść i18 odrzuceń,
32 RNG,PC53. Baza5:31 razy,baza10:raz. Replay powtórzony identycznie,
21 mutacji. Przywrócone5/5 instrukcji,odłączenie,error0.

Kolektor zaczyna we wspólnej gałęzi006C8D8F, więc rodzaj wywołania15/16/103
nie jest zapisany. Nie należy na tej podstawie przypisywać wszystkich ocen
rodzajowi16. Bazy3,granic0 i przepełnienia kursora w tym śladzie nie było;
są pokryte kontrolowanymi przypadkami oryginału. Wspólny punkt odrzucenia
006C986B jest ignorowany, gdy nie trwa obserwowana bramka.

Raporty: `experiments/target-gate-tracer-self-test.json`,
`experiments/target-gate-live-result.json`. Gra została odłączona od debuggera.

## 4. Tłumaczenia i nazwy

`localization_translated_multi.odin` odwzorowuje wybrane profile zasobu bez
nawiasowej gramatyki: włoskiID4,klucze9885A4/988698,oraz duńskiID6,988310.
Włoskie profile używają dwóch nazw; duński pomija drugi argument angielskiego
szablonu. Włoski988698 pomija trzeci argument. Mapowanie pochodzi z rekorduLDB.

48/0,pełne1024 bajty i zwracany wskaźnik,16 zestawów nazw: puste,63-bajtowe,
apostrofy,procenty,spacje i bajty znaków narodowych. Początkowa spacja klucza
9885A4 pozostaje także w tłumaczeniu, a zwracany wskaźnik pomija ją.
42 mutacje,identyczny native repeat,1815 dodatkowych operandów relokacji
sprawdzonych z disassembly. W oryginale wykonuje się również natywna gramatyka
języka przy przygotowaniu fallbacku; port dotyczy wybranych wyników zasobu.
Nie jest to pełny port gramatyki,konwersjiUTF-8,resolvera nazw ani GUI.

## 5. Kolejka

Nowa sekwencja128×24=3072/0 obejmuje utratę alokacji przy krokach6 i14,
świeże odzyskanie i ponowne użycie starych oraz opuszczonych partycji.
Warianty awarii pierwszej/drugiej alokacji;119 mutacji,identyczny native repeat.
Natywne kontrole potwierdzają własność i niezmienność utraconych ownerów.

Model kolejki nie wymagał zmiany. Bufor po odzyskaniu jest świeży,A5; nie
uogólniać wyniku na dowolną zawartość pamięci,wskaźnikowe aliasy ani pełne pule.
Raport dla punktów4–5: `experiments/admission-followup-result.json`.
Regresje: English272/0,tłumaczenia jednoargumentowe432/0,stara sekwencja1536/0;
sprawdzone pakiety numeric,geometry,records.

## 6. Aktywna81

Skan odczytowy po nowym live:15893 rekordy personelu,654 aktywne,pula2800,
zero kandydatów81. Stan kariery nie był sztucznie zmieniany. Brakuje rzeczywistego
zdarzenia i punkt pozostaje otwarty. Raport:
`experiments/reaction81-admission-prerequisite.json`.

## Odtworzenie

```sh
python3 tools/penalty_oracle/run_action_target_gate.py
python3 tools/penalty_oracle/run_action_target_admission.py
python3 tools/penalty_oracle/run_decision_execution_admission.py
python3 tools/penalty_oracle/run_admission_followup.py
python3 tools/runtime_probe/run_target_gate_self_test.py
python3 tools/runtime_probe/audit_target_gate_live.py
```

Pierwszy oracle wymaga zachowanego korpusu `action-target-factor-original.bin`;
generuje go wcześniejszy `run_action_target_factor.py`. Audyt live odczytuje
zachowany pomiar; nie uzbraja debuggera. EXE wgame/ i kopia runtime zachowały
oryginalnySHA256. Stage-5 i końcowa bramka pełnych meczów nadal są otwarte.
