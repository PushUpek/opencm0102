# Pełne006CB780 i wspólna korekta do006C949B — 2026-10-24

## Helper

`src/sim/geometry/action_target_cover.odin` odwzorowuje pełne006CB780 dla
źródła i osiąganych współrzędnych boiska0..8/0..11,stron0/1 oraz rekordów
powiązanych z obserwowanym meczem alboNULL. Wybrany runtime word kąta i tablice
ról są jawnymi wejściami; nie są zastąpione oczekiwanymi wynikami helperów.

- Odrzucenie według połowy boiska i niezerowej liczby zawodników w kubełku.
- Próg:f32 odległość źródła do bramki+0.5;gdy warunek kąta/pozycji006F4650
  nie zachodzi,dodatkowe1.0 z kolejnym zapisemf32. PC24/53/64 zachowane.
- Do20 przeciwników:slot<0 lub rola1 pominięte. Odległość<=próg daje0.
- Do20 własnych:odległość<próg daje2. Brak takiego rekordu daje1.
- Role pochodzą z00717410→006C38C0;NULL kontekstu lub slot>10 daje rolę0.
  Kąt mode0 używa zweryfikowanego porównania słów z progiem75.
- Helper nie zużywa PRNG i nie zapisuje areny meczu.

Natywny6144/0,po2048 naPC. Wyniki0/1/2:4848/972/324,2592 progi,
16173 wywołania roli,2994 odległości.60 mutacji,identyczny repeat,
baseline/observer oraz niezmienne arena,PRNG,CW,TOP.
Raport: `experiments/action-target-cover-result.json`.

## Ciągły dispatcher

`decision_execution_common.odin` kontynuuje wariant do006C949B,w tym rzeczywiste
006CB780 i skan20 zawodników własnej strony. Dla strony0 liczy aktywne rekordy
zY>Yźródła,dla strony1 zY<Yźródła. Oryginał zapisuje wynik licznika wlocal32,
wynik helpera wlocal33,a cache wlocal1B.

52/0,15 bramek,6 ścieżek wspólnej korekty,4764 RNG,62 mutacje i52 perturbacje
scratch. Te6 ścieżek miało helper2 i licznik19; pozostałe wartości helpera
są pokryte osobnym6144-korpusem. Kontrola stosu,frame,zaktualizowanych zawodników,
RNG i baseline/observer zgodna. Dane kątów,ról i kubełków pochodzą z wejścia
areny/modelu,a nie z przechwyconego oczekiwanego wyniku.

Raport: `experiments/decision-execution-common-result.json`.
Odwinięcie przy006C949B jest jawne;nie wybrano jeszcze zwycięzcy. Dalsze
flagi006C949B..006C955D,punktacja i pętla pozostają otwarte,tak jak006CFE10.

## Kolektor i stan live

Kolektor zapisuje źródło,40 kompaktowych rekordów,runtime role i wybrany kąt,
kubełek,próg,liczby wywołań helperów,wyjście0/1/2 oraz stan PRNG przed/po.
Rekordy z nieobsługiwanym kontekstem są pomijane przed aktywacją.

Self-test odwiedził wszystkie trzy wyjścia i punkty progu/ról/odległości:
32/0,wyniki20/9/3,normalny koniec procesu potomnego.7/7 instrukcji przywróconych,
odłączenie,error0. `experiments/target-cover-tracer-self-test.json`.

Pierwsze okno wPID316,TID320 zakończyło się bez wywołań i jest zachowane jako
`experiments/target-cover-live-observation.json`. Po potwierdzeniu wznowienia
meczu nowy pomiar dał32/0,PC53,22 mutacje i identyczny replay. Wszystkie
wyniki były0:28 wywołań odpadło przed progiem,4 obliczyły próg;łącznie9
wywołań roli i5 odległości. PRNG bez zmian w każdym wywołaniu.7/7 instrukcji
przywróconych,debugger odłączony,error0.

Callerzy:00711041×12,006C8CFE×4,006C6F02×7,006C6B0E×2,006BC446×2,
006BC8AB×5. W tym4 wywołania z analizowanej wspólnej korekty selektora.
Wartości1/2 nie wystąpiły w tym live;pozostają pokryte kontrolowanym6144
korpusem i self-testem. Raport: `experiments/target-cover-live-result.json`.
Pomiar nie obejmuje dalszych flag ani pełnego wyboru zwycięzcy.

## Profile językowe

`localization_prepositions.odin`:francuskieID2 prefiksy{à la}/{la} i włoskiID4
{alla},wyłącznie neutralne metadane100/100. W tym konkretnym stanie oryginał
zastępuje marker jedną spacją,nie dobiera rzeczywistego rodzajnika encji.
Inne metadane i nieznane markery są odrzucane przez API.

48/0 w3 profilach,42 mutacje,pełny bufor1024 i zwracany wskaźnik. Nazwy zLe/La/
Les,L',małymi literami,spacjami,puste i bajtE9. Wykonywany oryginalny formatter
oraz jego ścieżka językowa. Nie jest to pełna francuska/włoska gramatyka,
resolver nazw ani GUI. Raport: `experiments/cover-followup-result.json`.

## Niejednorodna pamięć kolejki

`parent_event_growing_queue` przyjmuje teraz opcjonalne `allocation_image:[]u8`.
Pusty obraz zachowuje poprzedni allocation_fill,domyślnieA5. Niepusty obraz
określa rzeczywiste początkowe bajty alokacji według absolutnego offsetu;
po realloc zachowany stary prefiks nie jest nadpisywany. Po utracie i nowej
alokacji cały obszar jest świeży. Wymagana pojemność jest sprawdzana przed
przydzieleniem nowej partycji. ID/marker nowych slotów nadal inicjalizuje kolejka.

Natywny adapter stosuje8 ziaren i wzórseed+37*offset+(offset>>8),z zawężeniem
bajtu.128×24=3072/0,z dwiema falami utraty/odzyskania i ponownym użyciem starych
partycji.119 mutacji,identyczny repeat,niezmienność utraconych ownerów i własność
sprawdzone natywnie. Nie zakładamy takiej zawartości rzeczywistej pamięciWindows.
Walidacja dotyczy oddzielnego,niealiasującego obrazu;nie dowodzi dowolnych aliasów
ani pełnego alokatora/pul Odin.

Regresje:English272,tłumaczenia jednoargumentowe432,włoskie/duńskie48,
francuskie z zamianą nazw48,sekwencje1536 i3072 oraz3072 z ośmioma fillami;
wszystkie bez różnic. Pakiety numeric,geometry,records sprawdzone.

## Typ81 i następna granica

Obecna kariera:15893 rekordy personelu,654 aktywne,pula2800,zero kandydatów81.
Odczyt bez zmiany kariery,nieatomowy i nie jest śladem zdarzenia.
`experiments/reaction81-cover-prerequisite.json`. Punkt nadal otwarty.

Następne:flagi006C949B..006C955D,dalsza
punktacja,pętla i zwycięzca,ciągła akcja. Pełne języki/GUI,pule i reakcja81
pozostają otwarte. Stage-5 wymaga nadal bramki pełnych meczówM10.

```sh
python3 tools/penalty_oracle/run_action_target_cover.py
python3 tools/penalty_oracle/run_decision_execution_common.py
python3 tools/penalty_oracle/run_cover_followup.py
python3 tools/runtime_probe/run_target_cover_self_test.py
python3 tools/runtime_probe/audit_target_cover_live.py
```
