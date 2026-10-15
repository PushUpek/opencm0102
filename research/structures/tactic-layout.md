# Taktyki PCT i pochodzenie masek — 2026-10-15

EXE SHA-256 `0c78e7da6d0bcb4603fa179449bbe6d1b6b5e1c627a22c445d14d489bd9bff86`.

Potwierdzono drogę od lokalnych plików PCT do dwóch tablic używanych przy karze pozycyjnej. Częściowy czytnik Odin działa na wszystkich 40 plikach. Przeliczanie masek jest już przeniesione do Odin i porównane z oryginalnym x86; szczegóły oraz ograniczenia opisano w [klasyfikatorze](../functions/tactic-classifier.md).

## Układ wspólnego prefiksu

Loader: 0x005B5D10 (`cm_tactic_load_file`). Offsety dyskowe i offsety obiektu to odrębne przestrzenie:

| Offset w PCT | Liczba bajtów | Docelowy offset obiektu taktyki T | Zawartość |
| --- | ---: | --- | --- |
| 0x000 | 4 | — | marker/wersja |
| 0x004 | 50 | +0x33 | obszar nazwy, interpretowany przez loader |
| 0x036 | 200 | +0x65 | ustawienia, szczegóły jeszcze nieodtworzone |
| 0x0FE | 4 | +0x187B | pole wejściowe następnie przeliczane jako podsumowanie formacji |
| 0x102 | 22 | +0x12D | pierwsza maska, 11 × uint16 |
| 0x118 | 11 | +0x143 | znaczniki miejsc zawodników |
| 0x123 | 22 | +0x14E | druga maska, 11 × uint16 |
| 0x139 | 1056 | +0x164 | siatki, 11 × 2 × 12 × para int16 x/y |

Punkt siatki: `T+0x164+((slot*2+state)*12+cell_x*4+cell_y)*4`. Slot 0..10, state 0..1, cell_x 0..2, cell_y 0..3. Współrzędne punktu: x 0..26, y 0..35. Nie utożsamiamy komórki położenia piłki z położeniem samego zawodnika.

Lokalne warianty:

- 27 plików: 1428 bajtów, marker 0x07F4B971;
- 3 pliki: 1432 bajty, ten sam marker;
- 10 plików: 1476 bajtów, marker 0x07F4B973.

Przy wywołaniu dla PCT loader odejmuje od markera 0x075BCD15, otrzymując odpowiednio 0x0098EC5C lub 0x0098EC5E. Wspólny prefiks ma w obu wersjach te same offsety. Pozostałych wariantów, końców pliku i pełnego importu TCT czytnik Odin jeszcze nie obsługuje.

## Powiązanie z obiektem meczu

Taktyki są osadzone w kontekście meczu: pierwsza przy `M+0x91E2`, druga 0x18E3 bajtów dalej. Stąd:

- `M+0x91E2+0x12D = M+0x930F` — pierwsza tablica dla side=0;
- `M+0x91E2+0x14E = M+0x9330` — druga tablica dla side=0;
- dla side=1 dochodzi 0x18E3.

Są to dokładnie adresy, na które inicjalizacja 0x006B7F20 kieruje wskaźniki +0x8EBC/+0x8EC0 i +0x8EC4/+0x8EC8. Czytniki 0x006C38C0 i 0x006C38F0 dostarczają te maski funkcji naliczającej karę.

## Maski są odtwarzane z siatek

Po odczycie loader dla każdego slotu pobiera pierwszy punkt stanu 0 i przekazuje go do 0x005B3560 (`cm_tactic_set_grid_point_and_reclassify`). Ta funkcja:

1. Zapisuje punkt w siatce.
2. Dla obu stanów ocenia 31 kandydatów pozycji z tabeli 0x009CC368.
3. Pobiera wzorcowe punkty przez 0x005B7E60, liczy sumę odległości w 12 komórkach, po przeskalowaniu x do 9 kolumn i y do 12 wierszy; dla bitu roli 0x2 podwaja koszt.
4. Zachowuje kandydatów o minimalnym koszcie. Bierze pod uwagę obecną pierwszą maskę przy rozstrzyganiu remisów.
5. Wybiera pierwszą maskę oraz drugą z kandydatów przeciwnego stanu. Preferuje zgodność z pierwszą maską, następnie zgodny bok; ma też gałąź łączącą dwóch kandydatów.
6. W razie zmiany pierwszej maski aktualizuje znaczniki i podsumowanie formacji. Drugą zapisuje niezależnie.

Dlatego pierwsza/druga tablica nie oznacza na stałe stanu 0/1. Jest to para pozycji wynikająca z obu siatek i zasad wyboru. Powiązanie z kółkiem i strzałką w UI pozostaje do potwierdzenia przez kontrolowaną edycję działającej gry. Różne maski są wskazówką, nie kompletnym dekoderem widocznej strzałki.

## Eksperyment z oryginalnym kodem

Raport: `research/experiments/tactics-normalization-result.json`.

- Czytnik Odin: 40 plików, 440 par masek, 10560 punktów siatek z kontrolą zakresu.
- Niezależne odczytanie masek Pythonem: wszystkie 440 par zgodne.
- Oryginalne przeliczanie x86 na 40 bazowych taktykach: maski nie zmieniły się w żadnym slocie.
- 440 kopii kontrolnych: w każdej celowo zastąpiono jedną drugą maskę inną wartością, zachowując siatki. Oryginalna funkcja odtworzyła wszystkie maski do wartości bazowych w 440/440 przypadków.
- Razem 480 udanych przypadków, zero różnic względem oczekiwanych tablic. Pierwsza i druga maska różnią się w 115 z 440 miejsc w oryginalnych plikach.

Program mapuje EXE do prywatnej pamięci i relokuje trzy odwołania do tabeli pozycji, dwa operandy dispatchera podsumowania formacji oraz osiem jego celów. Żaden helper nie jest zastępowany atrapą. Obsługa wyjątków przerywa program przy błędzie; runner wymaga czystego zakończenia i właściwej długości wyniku. Poprzednie próby z niepełną relokacją nie są zaliczane jako wyniki.

Nie uruchamiano entrypointu gry. To test funkcji przeliczającej na prawdziwych danych oraz kontrolowanych mutacjach, a nie pełny test loadera ani obserwacja UI. Oryginalne pliki pozostają niezmienione.

## Konkretne przykłady

- `442_default.pct`: obie maski jednakowe we wszystkich 11 miejscach.
- `433_default.pct`: slot 6, 0x0410 → 0x0810; slot 10, 0x0110 → 0x0090.
- `41212_default.pct`: slot 6, 0x0110 → 0x0090; slot 7, 0x0410 → 0x0810.

Numeracja slotów zaczyna się od zera. W świetle mapy bitów różnice te przesuwają rolę M z półboku do skrajnego boku. Nazwy ról pochodzą z deklaracji player zestawionej z lokalnymi odczytami atrybutów; dokładny związek z edytorem taktyki wymaga osobnego potwierdzenia.

## Narzędzia

```bash
/opt/homebrew/bin/odin run tools/inspect_tactics -- game/Data/*.pct
python3 tools/penalty_oracle/run_tactics.py
```

Czytnik: `src/legacy/tactics/pct.odin`. Duże pakiety kopii i pliki wykonywalne pozostają w ignorowanym build/. Nazwy i komentarze siedmiu funkcji dodano w Ghidrze oraz zapisano w `research/ghidra_tactic_annotations.json`.

Port i rozszerzone porównania z 2026-10-15: [opis klasyfikatora](../functions/tactic-classifier.md). W szczególności gałąź uśredniania z GK nie używa zwykłego domyślnego centrum ze `split_position`.
