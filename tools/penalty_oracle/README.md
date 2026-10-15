# Izolowany test oryginalnego kodu x86

```bash
python3 tools/penalty_oracle/run.py
```

Wymaga lokalnych MinGW i Odin oraz CrossOver z istniejącą butelką `cm01-02`. Można wskazać inną przez `--bottle`. CrossOver wymaga możliwości uruchomienia wineserver poza ograniczeniem sandboxa blokującym jego gniazdo.

Runner weryfikuje SHA-256 oryginału, kompiluje lokalny program Windows/x86 i wykonuje wyłącznie fragment 0x006EF5AF–0x006EF5D4 z jego oryginalnym helperem konwersji 0x00945640. Nie uruchamia entrypointu gry. Mapuje sekcje EXE do prywatnej pamięci, przesuwa dwa adresy stałych i dodaje RET po ostatnim oryginalnym zapisie. Pliku gry nie zmienia. Nie jest to pełny loader Windows: nie rozwiązuje importów ani nie uruchamia inicjalizacji.

Wyjście binarne pozostaje w ignorowanym `build/`. Kolejność: precyzje 24/53/64, w każdej wszechstronność 1..20, w każdej kara -32768..32767. Każdy wynik to little-endian int16. Łącznie 3932160 wyników, 7864320 bajtów.

Runner porównuje wszystkie wyniki z `src/sim/penalty`, sprawdza zachowanie control word przez helper i zapisuje raport z sumami kodu oraz wyniku w `research/experiments/penalty-pilot-result.json`.

Test potwierdza zachowanie izolowanego fragmentu w CrossOver. Nie dowodzi działania całego meczu ani tego, jakiego control word używa gra podczas meczu. Przypadki spoza wszechstronności całkowitej 1..20 i inne tryby zaokrąglania nie należą do zakresu portu.

## Kara bazowa i połączony fragment

```bash
python3 tools/penalty_oracle/run_extended.py
```

Opcjonalnie `--stage base` lub `--stage full`, oraz `--bottle NAZWA`. Raporty: `research/experiments/penalty-base-result.json` i `penalty-full-result.json`.

`base.c` wykonuje przedział 0x006EECBE–0x006EF1B4. `full.c` rozszerza go do 0x006EF5D7 i porównuje również bajt stanu drużyny. Nie wykonują wcześniejszego odświeżenia atrybutów ani późniejszych przeliczeń całej funkcji. Dokładna domena i kolejność pętli są zapisane w raportach i checkerach Odin. Wyjście bazowe ma 2 bajty na przypadek, połączone 3 bajty: little-endian int16 kary i uint8 stanu drużyny. Duże wyniki pozostają w ignorowanym build/.

## Dalsze 63 pola

```bash
python3 tools/penalty_oracle/run_derived.py
```

`derived.c` wykonuje osiem oryginalnych gałęzi, następnie rzeczywisty dispatcher 63 pól. Kończy przed 0x006F44A0. Pierwsza część pliku wyniku: precyzja, kara, kategoria, wszystkie stare wartości int16; druga: precyzja, kara, seed, 63 wyniki. Wszystkie wyniki to little-endian int16. Kary i konstrukcja wektorów są jawne w kodzie i raporcie `research/experiments/derived-attributes-result.json`.

## Odtwarzanie masek taktyki

```bash
python3 tools/penalty_oracle/run_tactics.py
```

Uruchamia oryginalne przeliczanie siatek na wszystkich lokalnych PCT oraz kopiach z jedną zmienioną drugą maską. Testuje 40 bazowych i 440 zmienionych wejść. Porównuje odtworzone maski z bazowymi oraz surowy czytnik Odin z odczytem Python. To nie port samej normalizacji do Odin. Wynik każdej normalizacji ma 59 bajtów: pierwsze 11 uint16, drugie 11 uint16, 11 znaczników i uint32 podsumowania formacji. Raport: `research/experiments/tactics-normalization-result.json`.

Reference-point port: `python3 tools/penalty_oracle/run_reference.py` compares
192,048 points from original `0x005B7E60` with Odin, covering all valid masks
below 8192, both states and all 12 cells. Report:
`research/experiments/tactic-reference-result.json`. Classifier validation is covered by the following experiments; UI labels for
the states remain unconfirmed.


Grid classifier: `python3 tools/penalty_oracle/run_classifier.py` compares both
mask arrays, all markers and the formation summary on 6,363 deterministic cases.
It covers all four second-mask selection branches, including the original GK
side fallback during averaging. Report: `research/experiments/tactic-classifier-result.json`.

Point editing: `python3 tools/penalty_oracle/run_tactic_actions.py` compares
5,320 edits in 101 sequences. After every edit it checks the same fields plus
all 1,056 grid bytes. It exercises both states, all slots/cells and corner points,
then deterministic sequences of random edits. The original harness also asserts
that runtime field T+0x187F is cleared (this field is absent from Partial_Tactic).
Report: `research/experiments/tactic-actions-result.json`.

These are isolated-function comparisons. Full-game UI state labels and complete
PCT/TCT loader compatibility remain unverified. See `research/functions/tactic-classifier.md`.

Random stream: `python3 tools/penalty_oracle/run_random.py` compares 3,800,031
draws and 4,019,343 complete state/result snapshots across three x87 precision
modes. Includes every table index, all nonzero 16-bit seeds, signed boundary
bounds, overflow-sensitive large bounds and long streams with wrapping.
The immutable table is extracted locally from the verified EXE into ignored
`build/random-table.bin`. The original seed diagnostic formatting call is skipped;
seed-zero clock access is excluded. Call-order compatibility with a live match
is separate work. See `research/functions/random-stream.md` and
`research/experiments/random-result.json`.

Editor wrapper: `python3 tools/penalty_oracle/run_tactic_editor.py` compares
6,600 edits/gated edits in 2,641 sequences against original 0x008A9E90. Checks
current and backed-up supported tactic fields, return value, undo and change
flags (2,242 bytes per operation). The original wrapper maps With Ball mode 2
to grid state 1 and Without Ball mode 3 to state 0; Overview/locked edits are
blocked. UI labels are mapped statically in 0x00899EA0. This is not a live GUI
interaction test. See `research/functions/tactic-editor.md`.


Visibility helpers: `python3 tools/penalty_oracle/run_tactic_visibility.py`
compares 638,000 helper results on 2,320 tactics. Includes every signed marker
byte, multi-way duplicates and duplicate points in both grids. The first other
matching slot is decisive. Actual 3x4 cells only; original wider bounds are
outside the port's domain. See `research/experiments/tactic-visibility-result.json`.
