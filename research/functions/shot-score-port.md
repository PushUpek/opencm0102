# Samodzielny helper strzału 00700BD0

`geometry.shot_score` składa wybór bramkarza, wybór akcji, bazową ocenę,
korekty kąta/pogody/dystansu i końcowy komunikat. Wejścia to surowe rekordy,
taktyki, tożsamości cache bramkarzy, stan meczu, rzeczywisty kąt docelowy,
pogoda/boisko, stan PRNG i jego tabela. Nie przyjmuje wyników helperów ani ocen.

## Dowód

- Statyczny audyt: 1572 instrukcje / 5135 bajtów zgodnych z EXE, 14 pozycji
  tablicy skoków i 56 selektorów, 51 miejsc RNG, 14 konwersji `__ftol`.
- `keeper_lookup`: 1024 przypadki, 2052 zmienione bajty, 640 zwrotów null,
  zero różnic; sześć mutacji wykrytych. Odświeża oba cache i zachowuje naprawy slotów.
- Wybór akcji do `00701311`: 1536 przypadków, 1194 zdarzenia RNG, zero różnic.
- Bazowa ocena do `00701711`: 1536 przypadków, 7092 RNG, zero różnic, zapis `+39`.
- Cały oryginalny helper: 10 608 przypadków przy PC24/53/64, w tym wszystkie
  108 pól × dwie strony × 14 akcji, 72 309 zdarzeń RNG, zero różnic.
  1083 wczesne wyjścia, 9525 pełnych przejść, dziesięć rodzajów mutacji wykrytych.

Wariant pełny nie podmienia powrotu oryginalnego helpera. Porównuje signed AX,
bajt akcji, komunikat u16, każdy bajt stanu meczu po wywołaniu i pełny RNG
(z miejscem, granicą, wynikiem, zagnieżdżeniem i stanami przed/po). Wykonania
bazowe i obserwowane mają identyczną pełną arenę, wyjścia i RNG; powtórzenie
oryginału jest identyczne. CW i głębokość stosu x87 zachowane.

## Arytmetyka i ograniczenia

Używamy dokładnych binarnych operandów f32/f64 i osobnego rundowania przy
każdej operacji PC24/53/64, nearest-even. Podpisane bajty/shorty, zawijanie
operacji całkowitych i `__ftol` są jawne. Potęgi całkowite 7/8 odtwarzamy
niezależnym mnożeniem; zgodność dotyczy konsumowanych wyników całkowitych
w domenie dystansów siatki, nie wewnętrznego f80 ani ogólnego CRT `pow`.

Domena: poprawne wskaźniki/tożsamości składu i taktyki, współrzędne boiska,
wybrane akcje ze sprawdzonego korpusu, skończone pola f32 o module zero albo
`2^-32..32768`. Zero bramkarza jest poprawnym wynikiem osobnego lookup,
ale pełny helper wymaga istniejącego bramkarza tak jak oryginał. Diagnostyczna
ścieżka raportowania błędu po nierozstrzygniętej akcji `FF` jest w audycie,
ale nie stanowi domeny portu ani dynamicznego dowodu.
Nie jest to pomiar strzałów z meczu ani dowód całego silnika.

```
python3 tools/choice_audit/shot_score.py
python3 tools/penalty_oracle/run_keeper_lookup.py
python3 tools/penalty_oracle/run_shot_selection.py
python3 tools/penalty_oracle/run_shot_selection.py --base
python3 tools/penalty_oracle/run_shot_selection.py --full
```

Raporty: `keeper-lookup-result.json`, `shot-selection-result.json`,
`shot-base-result.json`, `shot-score-result.json`, `shot-score-audit.json`
w `research/experiments/`. Integracja: [dispatcher do 007116A7](decision-action-score.md).
