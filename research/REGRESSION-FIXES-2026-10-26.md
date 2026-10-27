# Poprawki regresji — 2026-10-26

Punkt wyjścia: [audyt](AUDIT-2026-10-26.md), commit `f42aa52`.

## Tactic lookup

Checker nadal oczekiwał `(x + side*9 + y)*12`, choć port używał poprawnego
`(x + (side + slot*2)*9)*12 + y`. Świeży odczyt instrukcji Ghidry
`006C2D03..006C2D35` potwierdza dodanie `y` na końcu.
Poprawiono wyłącznie oczekiwanie checkera; test przechodzi 2/2.
[Dowód instrukcji](experiments/tactic-lookup-original-proof-2026-10-26.json).

## Case 63 — naprawiony na bieżących źródłach

Przebudowany checker przed zmianą odtworzył `outgoing argc=9`, oczekiwane 0.
Po wykonaniu wywołania fazy `006BB9A0` pod `0070EF39` port wznowienia
zachowywał metadane dziewięciu argumentów już wykonanego wywołania.
`action_post_phase_resume` zeruje teraz te metadane przed obliczeniem
ewentualnego następnego wywołania, zachowując obliczony stan i RNG.

Ujawniło to drugą różnicę: adapter checkera zaczynał etap carrier od starego
stanu, pomijając zapisany przez follow blok fazy, i sprawdzał pośredni świat
follow względem końcowego świata po carrier. Generator i nowy stały checker
`tools/check_decision_execution_follow` przekazują obliczony świat follow
do carrier, po czym porównują końcowy świat ostatniego wykonanego etapu.
Pełne porównanie 64 KiB nie zostało usunięte.

| Korpus | Przypadki | RNG | Wynik |
|---|---:|---:|---|
| zachowany `ee5a7e9b…`, zawiera case 63 | 422 | 31059 | 0 różnic |
| seed 0 `f1781702…` | 422 | 41856 | 0 różnic |
| bieżący `36a5f11c…` | 422 | 31017 | 0 różnic |

Celowe zmiany **końcowego świata** i **liczby argumentów** w kopii korpusu
case 63 nadal są wykrywane jako exit 3. Osobny oracle helperów:
3072 przypadki, 6225 RNG, 0 różnic.
[Wyniki i mutacje](experiments/case63-fixed-2026-10-26.json),
[regresja z przebudową źródeł](experiments/follow-fixed-2026-10-26.json).

Historyczny checker binarny w profilu known-red pozostaje niezmienionym
repro starej usterki. Bieżący werdykt daje `decision_follow_regression`
w core, używający tego samego zachowanego korpusu i bieżących źródeł.

## Runner i kompilacja

- Core rozszerzony z 21 do **138** pozycji: 115 jawnych checkerów Makefile,
  bieżąca regresja follow oraz oracle helperów.
- Standalone checkery nie wymagają pozornego korpusu. Dodatkowe wejścia
  są sprawdzane i hashowane. Manifest zachowuje liczbę przypadków.
- Known-red wymaga konkretnego kodu wyjścia i komunikatu. Crash lub timeout
  nie może udawać oczekiwanej rozbieżności.
- `make check` przerywa po pierwszej porażce pakietu; hook obejmuje też
  `src/sim/match`.
- **138/138 PASS**, dziewięć pakietów kompiluje się, comparator wykrywa
  6/6 mutacji. Po pierwszym wspólnym przebiegu z `--no-build` wykonano
  końcową pełną przebudowę wszystkich 138 checkerów: ponownie 138/138.
  [Raport pełnej przebudowy](experiments/regression-rebuilt-2026-10-26.json).

Korpusów x86 nie regenerowano. Wyniki dotyczą zapisanych domen i nie
zamykają całego dispatchera, pełnego meczu ani G2/G3.
