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
