# Dispatcher do 007118EA — pomiar live 2026-10-21

ÍBV–Newcastle, 7.08.2001, Inter-Toto Cup Final Leg 1, Hásteinsvöllur.
Pomiar na izolowanej kopii oryginalnego EXE o SHA-256
`0c78e7da6d0bcb4603fa179449bbe6d1b6b5e1c627a22c445d14d489bd9bff86`.

32 rzeczywiste wywołania `007110BB..007118EA`, 853 uporządkowane RNG,
cztery strzały, 12 dopisań listy i trzy zmiany słowa źródła `+39`.
Dwa niezależne powtórzenia replay Odin: zero różnic pełnej ramki, BL,
RNG, listy oraz netto zmian meczu. Każda z 11 klas mutacji wykryta we
wszystkich 32 wejściach. Przywrócenie 81 miejsc instrukcji sprawdzone
odczytem przed i po rejestracji.

[Raport](../experiments/decision-distance-live-20261021-result.json),
[manifest](../experiments/decision-distance-live-20261021-capture-result.json),
[cleanup](../experiments/decision-distance-live-20261021-cleanup.json).

Dodatkowy pomiar Lazio–Vardar obejmuje 32 wejścia / 1144 RNG, 32 nowe
losowania gałęzi byte 5 i dwie dekrementacje `+100`; zero różnic i cleanup
81/81. [Dowód gałęzi](decision-margin-active-20261021.md).

## Granice pokrycia

W tej próbce **nie wystąpiło żadne z trzech nowych miejsc RNG**, power ani
korekta nakładania. Nie było też RNG `00711714` i zmian `source+100`.
Osobna filtrowana próbka ÍBV–Newcastle ma sześć rzeczywistych RNG
`00711714` (150 RNG łącznie), bez zmian `+100`, również zero różnic.
[Raport](../experiments/decision-margin-active-20261021-c-result.json).

Porównanie pełnej ramki obejmuje zapisany double `+9C` i ocenę `+14`, ale
bez aktywnego zapisu tych pól nowy blok ma tu jedynie pokrycie strażników.
Aktywne gałęzie mają kontrolowane dowody, nie dowód live. TODO 20 pozostaje
otwarte w części dotyczącej nowych aktywnych korekt. Nie jest to dowód
zgodności całego meczu ani ogólnej funkcji CRT power.

```
python3 tools/runtime_probe/run_decision_full_capture.py --distance-adjust --label decision-distance-live-20261021 --calls 32
python3 tools/runtime_probe/check_decision_full_capture.py decision-distance-live-20261021 --distance-adjust
```
