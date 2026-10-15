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
- [x] Uruchomić pełny proces kopii gry i odczytać ścieżkę EXE, CWD, PRNG i konteksty wątków.
- [ ] Potwierdzić pełny kontrolowany scenariusz GUI i meczu.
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
- [x] Powiązać statycznie etykiety With Ball/Without Ball z indeksami siatek oraz maski z rysowaniem Overview.
- [x] Przenieść funkcję obsługi edycji: 6600 operacji z porównaniem stanu i cofania, zero różnic.
- [ ] Potwierdzić powyższe kontrolowaną edycją w pełnym GUI gry.
- [x] Przenieść wyznaczanie masek z siatek do Odin: 6363 taktyki i 5320 operacji edycji, zero różnic.
- [x] Zweryfikować remisy, uśrednianie pozycji i aktualizację markerów, w tym nietypowy remis z GK.
- [ ] Odtworzyć obliczanie kary przed skalowaniem i wpływ na atrybuty.
- [x] Odtworzyć naliczanie bazowe: 6291456 porównań, zero różnic.
- [x] Odtworzyć połączone naliczanie z drugą maską, skalowaniem i zmianą stanu: 18874368 porównań, zero różnic.
- [x] Zlokalizować tabelę 63 dalszych przeliczeń pól i zapisać statyczną mapę gałęzi.
- [ ] Powiązać te pola z nazwami atrybutów i zweryfikować ich przeliczenia wykonaniem.
- [x] Odtworzyć osiem gałęzi i dispatcher 63 pól: 27561216 porównań, zero różnic.
- [x] Odczytać deklaracje player oraz źródło InMatchAttributesRaw; 20 bloków starych bajtów zgodnych z EXE.
- [x] Powiązać osiem bajtów nazwanych w społeczności z roboczymi polami float w 0x006EC010.
- [ ] Rozpoznać znaczenie złożonych pól int16, zachowując odrębność od atrybutów profilu.
- [x] Zmierzyć x87 w pełnym procesie po starcie: cztery wątki z 0x027F (53 bity).
- [ ] Przechwycić rzeczywisty control word x87 oraz wejścia podczas meczu.
- [ ] Porównać pełny algorytm z oryginałem na kontrolowanych scenariuszach.

## Dalsze etapy

- [x] Odtworzyć arytmetykę PRNG i jawny stan: 3 800 031 losowań, zero różnic.
- [ ] Przechwycić kolejność losowań podczas meczu oraz kontrolować pozostałe seedy/zegary.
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

2026-10-15: stan analizy zapisany i wypchnięty jako `a414b5a` na `origin/main`. Kolejny krok: port `split_position` i `reference_point` w `src/legacy/tactics/reference.odin`. Wyczerpujące porównanie wszystkich poprawnych masek 0..8191, dwóch stanów i 12 komórek: **192 048 punktów, zero różnic** względem oryginalnego x86. [Raport](experiments/tactic-reference-result.json). Uruchomienie: `python3 tools/penalty_oracle/run_reference.py`. Wybór najbliższej pozycji, remisy, aktualizacja markerów i etykiety UI pozostają do przeniesienia; funkcja punktów wzorcowych jest gotowa.


Najnowszy wynik: **[klasyfikator siatek w Odin](functions/tactic-classifier.md)**. Punkty wzorcowe: 192 048 porównań. Klasyfikacja: 6363 przypadki / 69 993 wywołania. Sekwencje edycji: 5320 wywołań z porównaniem masek, markerów, podsumowania i całych siatek po każdym kroku. Wszystkie porównania zgodne. Odtworzono szczególną regułę remisu obejmującego GK. Następny punkt: kontrolowana edycja taktyki w pełnej grze, potwierdzenie etykiet stanów oraz powiązanie wejść klasyfikatora i kary z rzeczywistym stanem meczu.


Kolejny etap bez dodatkowego ponaglenia: **[PRNG i seeding](functions/random-stream.md)**. Port tabelowego generatora i CRT przeszedł 3 800 031 losowań / 4 019 343 porównania stanu, zero różnic dla trzech precyzji x87. Zapisano [1285 miejsc wywołań w zakresie meczu](structures/random-match-callers.json), potwierdzono statycznie argument `-seed` i zewnętrzne reseedowanie CRT. Następna bramka to kontrolowany ślad pełnej gry.

Próba GUI: kopia gry w ignorowanym `build/runtime-game` została uruchomiona przez CrossOver, a następnie zakończona po sprawdzeniu procesu. Nie potwierdzono widoku gry. Computer Use zgłasza oczekiwanie na dokończenie uprawnień w oknie konfiguracji; brak sterowania GUI nie blokuje analizy statycznej i izolowanych eksperymentów. Oryginalny katalog `game/` nie służył jako katalog roboczy próby.

Diagnostyka GUI: użytkownik potwierdził włączenie Nagrywania ekranu i Dostępności. Po resecie sesji CUA i ponownej próbie CrossOver narzędzie nadal zgłasza `Computer Use permissions are not granted`. Do sprawdzenia po pełnym ponownym uruchomieniu aplikacji ChatGPT/Codex; nie zakładamy, że brakuje któregoś systemowego przełącznika.


Aktualny etap: **[edytor i nazwy stanów](functions/tactic-editor.md)**. Potwierdzono statycznie With Ball → stan 1 i Without Ball → stan 0 oraz drogę masek do rysowania Overview. Oryginalny callback edycji porównano z Odin: 2641 sekwencji / 6600 operacji, zero różnic, w tym kopia do cofania i blokady.

**[Pełny proces i izolacja](experiments/runtime-isolation.md)**: dostęp Computer Use działał po dodaniu helpera do nagrywania ekranu; poprzedni brak uprawnień jest rozwiązany. Pozostały przekroczenia czasu obsługi okien Wine/CrossOver. Odtworzono przekierowanie CWD przez rejestr; oddzielna butelka `cm-analysis` wskazuje kopię gry. Dwa odczyty procesu potwierdzają izolację, stabilny PRNG i x87 0x027F w czterech wątkach ([raport](experiments/runtime-startup-result.json)). Nie jest to jeszcze pomiar meczu. Użytkownik został zapytany, czy Mac jest odblokowany; odpowiedź pozwoli wykluczyć jedną z przyczyn timeoutów GUI.


Dalszy krok: reguły widoczności Overview i siatek są w `src/legacy/tactics/visibility.odin`. Porównano 638 000 wyników na 2320 taktykach, w tym wszystkie wartości signed-char markerów i wielokrotne nakładanie; zero różnic ([raport](experiments/tactic-visibility-result.json)). Nazwy i komentarze sześciu funkcji eksportowano do [ghidra_editor_annotations.json](ghidra_editor_annotations.json).

Automatyczna kontynuacja: włączono heartbeat tego czatu co godzinę (`kontynuacja-analizy-cm-01-02`). Ma przechodzić do kolejnych wykonalnych etapów, aktualizować tę listę i nie ponawiać bez końca niezmienionych błędów GUI. Powiadomienia dotyczą istotnych wyników albo nowych blokad.

2026-10-15: użytkownik potwierdził odblokowanie Maca. Ponowny odczyt CrossOver nadal kończy się `timeoutReached`; blokada ekranu jest wykluczona i nie ma nowego dowodu na brak uprawnień. Analiza statyczna trwa dalej: potwierdzono bezpośrednią ścieżkę intro 0x005CCCD0 → 0x005CD0BD → parser `-seed` 0x0081B890. Losowanie wyboru obrazu intro poprzedza parser, dlatego snapshot startowy nie potwierdza zastosowania argumentu. Szczegóły w [opisie PRNG](functions/random-stream.md).

2026-10-15, kolejna próba: **GUI gry dostępne**. Po zamknięciu procesów i czystym starcie przez vendorowy launcher `cm0102.app` można odczytać okno i wysyłać wejście. Escape przeprowadził z czarnego intro do Setup Game; Start New Game → Select League(s) → Next wyświetla prośbę o CD. Potrzebna ścieżka do lokalnego nośnika, o którą zapytano użytkownika. Meczu ani edycji taktyki jeszcze nie potwierdzono. Raport odczytu procesu odświeżono; probe zawiera teraz kandydaty adresów ze stosu. Szczegóły: [izolacja i GUI](experiments/runtime-isolation.md).

2026-10-15: **CD wykryte, ładowanie bazy rozpoczęte**. Zamontowane
`/Volumes/CM0102` jest już przypisane jako D: w `cm-analysis`.
Potwierdzenie OK usunęło komunikat Insert CD; widoczny postęp ładowania
Player histories. Kontynuacja do kontrolowanej rozgrywki.

Po odczycie nośnika gra pokazała „CD Not Required”, następnie formularz
Enter Name. Baza została załadowana. Wprowadzanie tekstu przez typeText
pozostawiło tylko ostatnie litery (M / S); klawisze Tab i Return działają,
lecz kliknięcia na tym etapie zgłaszają `noWindowsAvailable`. Ponowne
powiązanie aplikacji i Raise nie usunęły błędu. Zrzuty okna nadal działają.
Nie potwierdzono zatwierdzenia menedżera ani wejścia do meczu.

2026-10-15, kontynuacja niezależna od GUI: rozpoznano statycznie
**[akcję Undo edytora](functions/tactic-undo.md)**. Przycisk ma akcję 15;
fragment `0x008A1312..0x008A133B` kopiuje 0x3C1F bajtów z backupu do
taktyki i zużywa dostępny krok cofania, zachowując sam backup. Brak
przeliczenia klasyfikatora i resetu flagi `changed` w tym fragmencie.
Test wykonania Undo i jego port pozostają do wykonania; wcześniejszy
raport edytora potwierdzał jedynie tworzenie kopii.

2026-10-15: **Undo przeniesione i porównane: 24 576 przypadków, zero
różnic** ([raport](experiments/tactic-undo-result.json)). Test oryginalnych
42 bajtów wykrył i skorygował wcześniejsze założenie: `changed` leży
w kopiowanym obszarze, więc Undo przywraca jego wartość z backupu.
Model edytora przechowuje teraz również `backup_changed`. Porównano
pola częściowej taktyki, zachowanie kopii oraz flag; pełny handler/UI
i sekwencje wielu oryginalnych wywołań pozostają osobną walidacją.

Dalsza walidacja Undo: 49 152 oryginalne wywołania na 24 576 przypadkach.
Po drugim cofnięciu cały bufor UI pozostaje niezmieniony; zero różnic
w porównaniu obsługiwanych pól z Odin.

2026-10-15: na prośbę użytkownika wstrzymano godzinowe wznawianie
(status PAUSED). Dwa kolejne etapy wykonano w jednej turze:
- [x] Odbicie komórki: 140 sekwencji, 6960 operacji / 76 560
  klasyfikacji; zero różnic względem oryginalnego 0x005B47A0.
- [x] Kopiowanie/wklejanie komórek i całych stanów: 140 sekwencji,
  8080 operacji / 456 720 klasyfikacji; zero różnic.
- [ ] Przenieść i porównać callback UI wklejania, w tym gating,
  schowek oraz tworzenie kopii Undo w sekwencjach operacji.
Szczegóły: [operacje siatek](functions/tactic-grid-operations.md),
raporty tactic-mirror-result.json i tactic-clipboard-result.json.
