# Postęp analizy CM 01/02

Aktualizacja: 2026-10-15. Lista jest aktualizowana podczas pracy w tym czacie.

## Pierwsza seria

- [x] Połączyć się z Ghidrą i potwierdzić badany program oraz SHA-256.
- [x] Sporządzić manifest plików i rozpoznać deklarowaną wersję EXE (3.9.68; modyfikacje nadal do sprawdzenia).
- [ ] Zebrać konkretne ustalenia z forum i porównać je z naszym EXE.
- [x] Odczytać techniczny wpis Side Arrows i potwierdzić adres, pola oraz stałe formuły w EXE.
- [ ] Znaleźć odwołania do index.dat, staff.dat i club.dat.
- [x] Znaleźć loader index.dat i sekcje club/staff w indeksie.
- [x] Odtworzyć wstępny układ rekordów index.dat i porównać z plikiem.
- [x] Opisać pierwsze funkcje odczytu i szkic struktur danych.
- [x] Uruchomić diagnostyczny czytnik indeksu w Odin i zweryfikować 22 sekcje.
- [ ] Sprawdzić możliwość kontrolowanego uruchamiania oryginału.
- [x] Wykonać izolowany fragment oryginalnego EXE w CrossOver z kontrolowanymi wejściami i x87.
- [x] Wybrać niewielki algorytm do pilotażu: skalowanie kary przez wszechstronność, 0x006EF5AF–0x006EF5D4.
- [x] Odtworzyć fragment skalowania w Odin i porównać z oryginalnymi instrukcjami: 3932160 przypadków, zero różnic.

## Bieżący etap — pełna kara pozycyjna

- [x] Zlokalizować dwie funkcje odczytujące maski pozycji: 0x006C38C0 i 0x006C38F0.
- [x] Potwierdzić inicjalizację czterech wskaźników tablic pozycji w kontekście meczu: [opis](structures/match-position-tables.md).
- [ ] Ustalić znaczenie bitów oraz rozdzielenie pozycji bazowej i strzałki.
- [x] Powiązać maski w PCT, obiekcie taktyki i kontekście meczu.
- [x] Odczytać 40 taktyk w Odin i sprawdzić 440 par masek niezależnym dekoderem.
- [x] Sprawdzić oryginalne przebudowanie masek z siatek: 40 bazowych i 440 celowo zmienionych kopii, zero różnic.
- [ ] Potwierdzić kółko/strzałkę oraz nazwy stanów siatek przez edycję w działającej grze.
- [ ] Przenieść wyznaczanie masek z siatek do Odin; obecnie portowany jest tylko częściowy odczyt PCT.
- [ ] Odtworzyć obliczanie kary przed skalowaniem i wpływ na atrybuty.
- [x] Odtworzyć naliczanie bazowe: 6291456 porównań, zero różnic.
- [x] Odtworzyć połączone naliczanie z drugą maską, skalowaniem i zmianą stanu: 18874368 porównań, zero różnic.
- [x] Zlokalizować tabelę 63 dalszych przeliczeń pól i zapisać statyczną mapę gałęzi.
- [ ] Powiązać te pola z nazwami atrybutów i zweryfikować ich przeliczenia wykonaniem.
- [x] Odtworzyć osiem gałęzi i dispatcher 63 pól: 27561216 porównań, zero różnic.
- [x] Odczytać deklaracje player oraz źródło InMatchAttributesRaw; 20 bloków starych bajtów zgodnych z EXE.
- [x] Powiązać osiem bajtów nazwanych w społeczności z roboczymi polami float w 0x006EC010.
- [ ] Rozpoznać znaczenie złożonych pól int16, zachowując odrębność od atrybutów profilu.
- [ ] Przechwycić rzeczywisty control word x87 oraz wejścia podczas meczu.
- [ ] Porównać pełny algorytm z oryginałem na kontrolowanych scenariuszach.

## Dalsze etapy

- [ ] Odtworzyć PRNG i kontrolę losowości.
- [ ] Odtworzyć pojedynczy mecz bez GUI.
- [ ] Odtworzyć aktualizację dnia i sezonu.
- [ ] Zintegrować interfejs raylib i sprawdzić długie przebiegi.

## Potwierdzone ustalenia

- Ghidra: cm0102.exe, PE, x86 32-bit little-endian, baza 0x00400000.
- SHA-256: 0c78e7da6d0bcb4603fa179449bbe6d1b6b5e1c627a22c445d14d489bd9bff86.
- Obecna baza Ghidry zawiera 9241 funkcji; liczba może zmieniać się wraz z analizą.

Szczegółowy zakres i kryteria: [PLAN.md](PLAN.md).

Wyniki pierwszej sesji: [INITIAL_FINDINGS.md](INITIAL_FINDINGS.md).
Manifest obejmuje 812 plików. Powstały [czytnik Odin](../tools/inspect_db/main.odin), [raport sekcji](database_sections.csv) oraz [opis czytników](functions/database-readers.md).

Forum działa przez przeglądarkę. [Rejestr źródeł](sources.md) rozróżnia twierdzenia autora i wyniki weryfikacji.

Zakończono pilotaż [fragmentu kary pozycyjnej](functions/positional-penalty.md): [raport](experiments/penalty-pilot-result.json), [kod Odin](../src/sim/penalty/penalty.odin), [powtarzalny eksperyment](../tools/penalty_oracle/README.md). Pełna gra i debugger podczas meczu pozostają niesprawdzone. Osiągnięto pierwszy kamień milowy dla izolowanego skalowania, nie dla pełnej kary ani meczu.

Nazwy i komentarze pięciu czytników dodano w Ghidrze; zapis zmian: [ghidra_annotations.json](ghidra_annotations.json). Nie potwierdzono jeszcze zapisu projektu na dysk przez GUI.

Najnowszy wynik: [połączone naliczanie kary](functions/positional-penalty-combined.md), [raport 18,8 mln przypadków](experiments/penalty-full-result.json). Następny punkt: pochodzenie masek w taktyce oraz mapowanie i test dalszych pól atrybutów.

Kolejny etap zakończony: [63 przeliczenia pól](functions/derived-attributes.md), [raport 27,5 mln porównań](experiments/derived-attributes-result.json). Robocze nazwy wejść są w [mapie społeczności](structures/player-record-community-labels.json); nazwy złożonych wyjść i ślad meczu nadal otwarte.

Najnowszy etap: [pochodzenie masek taktyki](structures/tactic-layout.md), [raport 480 eksperymentów](experiments/tactics-normalization-result.json). W 115 z 440 miejsc taktyk obie maski się różnią; drugą maskę potwierdzono jako odtwarzaną z siatek, a nie bezwarunkowo przejmowaną z pliku. Następny punkt: interpretacja stanów/UI i port klasyfikatora pozycji.
