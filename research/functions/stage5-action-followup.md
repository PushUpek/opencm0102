# Seria 1–6: dalsza akcja, live, teksty i pamięć — 2026-10-24

## 1. Dalsza akcja: pełny helper tylko w domenie braku celu

`action_target_none` wykonuje port akcji do0070ED8E. Oryginalny006C87E0
uruchamia się w całości: odczytuje stronę przez00714D30, zeruje caller+2C,
sprawdza cache przy fazie-1 i przechodzi kubełek przestrzenny. Domena obejmuje
pusty kubełek, niedodatni licznik oraz do11 kandydatów odrzucanych przez
ujemny+19 albo signed+2B>=2. Dostępny kandydat powoduje odmowę portu,
a nie zastąpienie oryginalnej punktacji wynikiemNULL.

12288/0 w PC24/53/64,8190 kontynuacji i4098 odrzuceń prefiksu. Oryginał
porównany przed/po obserwacji, powtórzenie identyczne. Obserwator liczy wejścia
do pętli kandydatów; port porównuje także ich liczbę i nowy bajt ramki.
53 mutacje wykryte. Porównano cały net write footprint areny, stan/RNG,
rejestry i znane bajty ramki. Nie porównano całego statusu x87 ani dowolnych
niezainicjalizowanych bajtów stosu.

Pełna punktacja dostępnych kandydatów,006CFE10 i dalsza akcja pozostają otwarte.
To rozszerzenie obsługiwanej domeny; nie pełne zamknięcie0070EC80.

## 2. Ciągły dispatcher

`decision_execution_target_none` łączy dotychczasowy dispatcher, akcję i pełną
oryginalną006C87E0 w domenie pustego kubełka przy współrzędnych0,0.
52/0,15 wywołań akcji,4713 zdarzeń RNG;28 mutacji wykrytych.
Obserwowany i bazowy oryginał identyczny;52 perturbacje scratch, stos/CW
sprawdzone. Zatrzymanie przed006CFE10 i przed zapisem source+198.

## 3. Rzeczywista druga połowa

Sprawdzony kolektor rozszerzono do limitu64 wejść. Kontrolowany self-test na
oryginalnym kodzie:64/0,42 przyjęte,22 odrzucone,30 wywołań korekty strony,
normalne zakończenie dziecka po odłączeniu. To self-test, nie mecz.

W rzeczywistym oknie180 sekund wystąpiło jedno wejście0070EC80..0070ED5F:
trzy losowania, w tym granica-50 pod0070ED3C i wynik-28. Kolejna granica202,
wynik162. Replay1/0, dwa identyczne przebiegi,29 mutacji wykrytych.
Nowe pokrycie live:ujemna granica. Nadal brak live odrzucenia, korekty strony
oraz zagnieżdżenia RNG. Nie obserwowano nowego helpera doED8E.

Cleanup:9/9 instrukcji przywróconych, detached=true,error0. Globalne
breakpointy RNG wpływają na szybkość gry;44987 trafień nie oznacza44987 akcji.

## 4. Tekst wiadomości3013

Rozszerzono obsługę zasobu o dwa pełne teksty z jednym nazwiskiem i sekwencje
\\n. Łącznie sześć szablonów, osiem nazw (w tym pusta,63-bajtowa, apostrof,
procent i podwójne spacje), dziewięć języków:432/0,24 mutacje.

Dodano `render_3013_translated`:plan wiadomości→lookup language.ldb→tekst.
Ciągły oryginał419C60→66F4E0→66FBB0:162/0, trzy wybrane plany na każdy
z sześciu szablonów i dziewięciu języków. Sprawdzono cały1024-bajtowy bufor,
klucz, język i plan odsyłaczy;24 mutacje wykryte, powtórzenie identyczne.

Nazwa i konstruktory tekstu/linków GUI pozostają adapterami. Plik oraz
new/delete także używają host adapterów. Lookup i formatowanie wykonują
oryginalny kod. Brak dowodu pełnego GUI, wieloargumentowych treści oraz
wszystkich reguł gramatycznych. Sprawdzone kodowania zachowują bajty zasobu.

## 5. Kolejka i odzyskanie alokatora

128 sekwencji po8 wysyłek,1024/0. Odbiorcy0 i1 powtarzają się przed utratą
bufora; błąd pierwszej albo drugiej alokacji następuje później, a następna
wysyłka ma świeżych odbiorców. Porównano wiadomości, partycje, liczniki,
metadane/hashe i journal alokacji;90 mutacji wykrytych. Oryginał sprawdza
własność i zachowanie utraconych bloków. Dowolne odwołania do partycji
utraconego bufora i cały rodzic419840 pozostają poza tą nową sekwencją.

Osiem native workloadów CRT2/3 wyłącza błędy reserve/commit po20000 alokacji,
a następnie wykonuje kolejne alokacje oraz1024 pary grow/shrink. Łącznie
262144 początkowe alokacje i92143616 sprawdzonych bajtów. Powtórzenia
identyczne; zawartość, heap i cleanup poprawne. To oryginalny alokator oraz
inwarianty, nie porównanie pełnego modelu pul Odin ani dowód, że wszystkie
późniejsze alokacje ponownie trafiły do puli.

Pięć regresji bez różnic:gramatyka216, tłumaczenia nagłówków144,
angielskie formatowanie96, ciągły angielski renderer3360, starsza kolejka1024
kroki. `geometry` i `records` przechodzą `odin check`.

## 6. Aktywna81 live

Ponownie sprawdzono ten sam proces i manager przed/po pomiarze drugiej połowy.
Brak kandydatów; raport zapisuje rzeczywiste liczniki obu odczytów. To odczyty
warunku wejściowego, nie atomowe migawki ani przechwycenie zdarzenia81.
Nie zmieniano kariery w celu wymuszenia zdarzenia. Próba nadal otwarta.

## Raporty i odtworzenie

- [Akcja](../experiments/action-target-none-result.json): `python3 tools/penalty_oracle/run_action_target_none.py`
- [Dispatcher](../experiments/decision-execution-target-none-result.json): `python3 tools/penalty_oracle/run_decision_execution_target_none.py`
- [Self-test](../experiments/action-random-extended-tracer-self-test.json): `python3 tools/runtime_probe/run_action_random_extended_self_test.py`
- [Druga połowa](../experiments/action-random-second-half-live-result.json): `python3 tools/runtime_probe/audit_action_random_extended_live.py` (utrwalony ślad)
- [Tekst/kolejka/CRT](../experiments/stage5-action-followup-result.json): `python3 tools/penalty_oracle/run_stage5_action_followup.py`
- [Ciągły renderer tłumaczeń](../experiments/render3013-translated-result.json): `python3 tools/penalty_oracle/run_render3013_translated.py`
- [Warunek81](../experiments/reaction81-second-half-prerequisite.json).

Następna granica implementacji:punktacja dostępnego kandydata006C87E0 od006C8964.
Seria nie zamyka stage-5 ani sześciu szerokich domen z listy.
