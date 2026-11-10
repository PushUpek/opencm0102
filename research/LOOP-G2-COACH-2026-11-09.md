# G2: wybór zmian trenera — 2026-11-09

Port przechodzi 257 pełnych obiegów HSV–Man Utd od kickoffu, zegar0→318.
202121 losowań dotyczy tych pełnych obiegów;202126 obejmuje początek
następnego obiegu. Wszystkie515 próbek pełnych rekordów zawodników są
zgodne. Zatrzymanie006E1415 następuje przed006E2000, bez postępu zegara
ani wywołań zawodników w root257. **G2/T10 pozostaje otwarta.**

## Bieżący zakres

| Element | Walidacja | Zakres |
|---|---|---|
|006E0FE0 komparator kandydatów|196608 przypadków, PC24/53/64,0 różnic|NULL, brak aux, status-2, priorytet bramkarza, osobne FTOL(score+energy)|
|00945333 sortowanie|12288 całych permutacji, PC24/53/64,0 różnic|włącznie z remisami; oryginalny CRT i rzeczywiste717410/6C38C0|
|006E2000 przydział|8192 przypadki,0 różnic|co najmniej tylu kandydatów co pozycji, wystarczająco poprawnych kandydatów, bez rezerw; macierz ocen kontrolowana wyłącznie w oracle|
|006E1090→006E1415|ciągły zapis meczu,202126 RNG|kandydaci, role, opcje, polityka; brak wstrzykniętej odpowiedzi selekcji|

Oba oracle powtórzono; wynik był identyczny bajtowo. Zmiana pojedynczego
bitu oczekiwanego wyniku była wykrywana. Komparator/sortowanie sprawdzają
zachowanie CW i TOP. Oracle przydziału zastępuje006E2F20 kontrolowaną
macierzą oraz używa calloc/free dla prywatnego obrazu PE; te adaptery
istnieją tylko w teście i nie są częścią portu meczu.

[Komparator i CRT](experiments/coach-candidate-compare-2026-11-09.json),
[przydział](experiments/coach-assignment-2026-11-09.json),
[pełne rekordy](experiments/g2-full-live-20261109b-coach257-full-player-comparison.json).

Komentarze wyników8..11, sprawdzone wcześniej w kopii miss9, są teraz
włączone dla capability114. Stare capability113 zachowuje wcześniejsze
granice. Jawne coach-context w preparerze relokuje team+23,+2B,+3B
na podstawie zapisanych typowanych wskaźników. Nie uzupełnia danych gry.
Default113 pozostał bajtowo zgodny z archiwum:6 wyjść włącznie z pełnym
korpusem i kontekstem refresh. Powtórzenie114 było również identyczne.
[Zgodność preparera](experiments/g2-coach-preparation-compatibility-2026-11-09.json).

## Dalsza praca

Brakuje rzeczywistego006E2F20, który ocenia parę zawodnik–pozycja.
Zawiera role, historię, kondycję, ocenę menedżera, opcje taktyczne i
powiązania klubowe. Nie można uznać macierzy z oracle za jego port.
Po implementacji należy połączyć go z coach_assignment, odtworzyć
zmiany slotów/ewentualne wejścia i zejścia, odświeżyć bramkarza oraz
obsłużyć006E1AA0. Obecny algorytm przydziału jest ograniczony do
candidate_count>=position_count; mniejsza pula i rezerwy są otwarte.

Oryginalny006E1090 od razu wraca przy team+17=0. Obecny mecz wywołuje
ścieżkę strony0 z team+17=9. Pierwsze losowania:006E12A5(2000),
006E12B1(-4000); po nich następne RNG w nagraniu to006BBC4E(20).
Samo dopasowanie tych dwóch losowań nie dowodzi zgodności selekcji.

Zweryfikowane dekompilacje lokalnego, niezmienionego EXE:
build/g2-coach-decompile-20261109.log (006E1090; późniejszy brak funkcji
006E0DF0 nie unieważnia wcześniejszej dekompilacji),
build/g2-coach-helpers-decompile-20261109.log,
build/g2-coach-rating-decompile-20261109.log,
build/g2-coach-history-decompile-20261109.log.
Komparatory006E0DF0/0FE0 są potwierdzone też disassembly.
Wariant0DF0 dla puli<11 pozostaje jawną granicą006E1105.

Świeża walidacja: **504/504 PASS**, bez pominięć; `make check`:9 pakietów PASS.
[Końcowa regresja](experiments/regression-g2-coach-final-core-2026-11-09.json),
[pochodzenie kompilacji](experiments/g2-coach-build-provenance-2026-11-09.json).
Pierwszy przebieg miał503 PASS/1 FAIL: checker nie klasyfikował nowej granicy
006E1415 jako zatrzymania przed przygotowaniem zegara/kondycji. Po poprawce
checkera przebudowano341 testów pętli i uruchomiono ponownie wszystkie504.
Nie była to rozbieżność stanu zawodników ani RNG. Historyczne499 PASS
pozostaje w archiwum prefix256.

Dodatkowy [test przygotowania argumentów](experiments/coach-prefix-inputs-2026-11-09.json)
uruchamia oryginalne006E1090→006E1415 na arenie obliczonej przez port.
Wszystkie145 słów kandydatów, ról, opcji i polityki są identyczne;
powtórzenie bajtowo zgodne, arena wejściowa i CW/TOP zachowane.
Test używa kontrolowanych RNG100 dla2000 i-3000 dla-4000, a nie deklarowanych
wartości z nagrania. Zastąpienie czystego00600A50 zerem jest ograniczone do
zaobserwowanego przypadku club+CF=NULL, gdzie wynik nie jest używany.
To dowód komponentu i ABI, nie całej kontynuacji trenera.

[Archiwum prefix257](fixtures/loop-g2-coach-prefix257-2026-11-09.zip),
[manifest i kontrola integralności](experiments/loop-g2-coach-prefix257-archive-2026-11-09.json).
Poprzednie13 archiwów pozostaje zachowanych. G2/T10 nadal otwarta.
