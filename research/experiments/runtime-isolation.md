# Pełny proces gry i izolacja eksperymentu — 2026-10-15

## Co już potwierdzono

Po dodaniu `Codex Computer Use.app` do nagrywania ekranu narzędzie odczytało
natywne okno CrossOver oraz komunikat gry `Already Running`. Poprzednia blokada
uprawnień nie jest aktualnym ograniczeniem. Późniejsze odczyty panelu i aplikacji
Wine przekraczały czas oczekiwania; nie traktujemy tego jako potwierdzenia
znaczenia przycisków w edytorze gry.

`game/` pozostaje materiałem referencyjnym. Utworzono kopię APFS w
`build/runtime-game`. EXE kopii zachowuje SHA-256
`0c78e7da6d0bcb4603fa179449bbe6d1b6b5e1c627a22c445d14d489bd9bff86`.

## Istotny odczyt z kodu startowego

0x0068D370 otwiera nazwany mutex jednej instancji. Po błędzie 183 pokazuje
`Already Running`. Następnie odczytuje `Location` z rejestru instalacji i wywołuje
zmianę katalogu roboczego (0x00953344). Dlatego uruchomienie kopii EXE z
`--workdir build/runtime-game` nie wystarcza do izolacji plików.

W działającej, odrębnej butelce należy zmienić tylko kopię klucza:

```text
HKLM\Software\Wow6432Node\Sports Interactive Ltd\Championship Manager 01-02
Location = Z:\Users\pushupek\Side Projects\cm-01-02\build\runtime-game
```

Nie zmieniono tego klucza w źródłowej butelce `cm01-02`.

## Przygotowane kopie

Najpierw skopiowano butelkę do `build/bottles/cm-analysis`, korzystając z
vendorowego `cxbottle --copy`. Prywatne butelki CLI akceptują ścieżkę absolutną
(potwierdzone w lokalnym `lib/perl/CXBottle.pm`). W tej nieuruchomionej kopii
zmieniono powyższy klucz `Location` w `system.reg`.

Następnie wykonano kopię do standardowego katalogu CrossOver jako `cm-analysis`:

```bash
CXROOT='/Applications/CrossOver.app/Contents/SharedSupport/CrossOver'
"$CXROOT/bin/cxbottle" --bottle cm-analysis \
  --copy '/Users/pushupek/Side Projects/cm-01-02/build/bottles/cm-analysis'
```

Ta butelka ma UUID `68D89C27-E8EC-44D6-91DF-E8B12F7D1911`. Jej stan CLI:
`Mode=private`, `Status=uptodate`. Po ponownym otwarciu CrossOver jest widoczna
na liście butelek. Nie należy ponownie wykonywać kopiowania na istniejącym celu.

Próba własnego launchera `build/CM Analysis.app` nie dała potwierdzonego okna;
nie jest zalecaną ani zweryfikowaną metodą uruchamiania. Próby te pozostają
lokalnymi artefaktami w ignorowanym `build/`.

Działający start procesu do odczytu:

```bash
"$CXROOT/bin/wine" --bottle cm-analysis --no-update --no-gui \
  --workdir '/Users/pushupek/Side Projects/cm-01-02/build/runtime-game' \
  '/Users/pushupek/Side Projects/cm-01-02/build/runtime-game/cm0102.exe' \
  -windowed -seed 12345 -nonetwork
```

Obecność `-seed 12345` w wierszu poleceń jest potwierdzona odczytem procesu.
Nie potwierdza jeszcze wykonania ścieżki parsowania tego argumentu. Zastany stan
CRT nie jest stanem bezpośrednio po dwóch losowaniach inicjalizacji z seedem
12345; uruchamianie/menu oraz zakładanie gry wymagają odrębnego śladu.

## Odczyt pełnego procesu

[Raport](runtime-startup-result.json) jest generowany przez
`python3 tools/runtime_probe/run.py --bottle cm-analysis`.

Potwierdzono odczytem pamięci:

- moduł EXE w `build/runtime-game`;
- CWD w tej samej kopii, a nie w katalogu źródłowej instalacji;
- stan generatora zgodny między dwoma kolejnymi odczytami;
- wskaźnik końca tabeli 0x00AD4130;
- cztery wątki z x87 control word **0x027F**: precyzja 53-bitowa,
  zaokrąglanie do najbliższej wartości.

To jest stan procesu podczas oczekiwania po starcie; nie potwierdzono wejścia
do meczu ani konkretnego ekranu menu. Próba debuggerem źródłowej instancji
pokazała główny wątek przy 0x0068D55A, w ścieżce obsługi komunikatów. Dodatkowy
wątek utworzony przy dołączaniu debuggera zgłosił błąd 0xFFF50DE4; nie uznajemy
go za dowód błędu samej gry. Debugger został odłączony. Późniejszy probe nie
używa zdalnego wstrzykiwania kodu ani debug-break thread.

Pozostałe ograniczenia: brak potwierdzonej edycji w GUI, brak odczytu stanu
podczas meczu i brak pełnego atomowego śladu. Na komputerze wykryto też dwie
instalacje z identycznym bundle ID CrossOver (`CrossOver.app` oraz
`CrossOver Preview.app`); Computer Use zgłasza niejednoznaczność dla samego
bundle ID. Do wyboru aplikacji stosujemy pełną ścieżkę.

## Potwierdzony dostęp do GUI (2026-10-15)

Po zamknięciu przez użytkownika CrossOver i procesów ponownie działa odczyt
panelu oraz wybór `cm-analysis`. Wykonaj polecenie uruchomiło kopię gry z
`-windowed -seed 12345 -nonetwork`. Przycisk zapisania polecenia utworzył
vendorowy launcher `/Users/pushupek/Applications/CrossOver/cm0102.app`.
Pierwszą instancję testową zakończono po diagnostyce; czysty start przez ten
launcher pozwolił Computer Use odczytać okno Championship Manager 01/02
i wysyłać klawisze bez timeoutu. Początkowo obraz był czarny; po Escape
pojawiło się menu Setup Game. Użytkownik także potwierdził widoczność menu.

Potwierdzone działania GUI: Start New Game → Select League(s), domyślnie
England → Next. Ostatni krok wyświetla **Insert CD: Please insert the CM01/02
CD and click on OK**. W repozytorium nie znaleziono obrazu ISO/CUE/DMG.
Poproszono o ścieżkę do lokalnego nośnika. Rozgrywki ani meczu nie rozpoczęto.

Odczyt pierwszej instancji miał CRT 1255958651, bias 19164 i indeks 7587:
CRT/bias odpowiadają inicjalizacji seedem 12345, indeks jest większy o trzy.
To zgodność stanu, nie przechwycony ślad parsera. Po czystym starcie raport
został wygenerowany ponownie i dotyczy nowej instancji (Windows PID 568),
z innym stanem generatora podczas intro. Nie należy łączyć obu obserwacji.

Probe rozszerzono o filtrowane kandydaty adresów kodu z pierwszego 1 KiB
stosu każdego wątku. Nie są to zweryfikowane ramki wywołań. W pierwszej
instancji kandydat 0x0081C46E odpowiada instrukcji po wywołaniu 0x0090C120;
ta funkcja sprawdza `GetFileAttributesA`, a argumentem w tym miejscu jest
`auto_setup.cfg`. Nie ma podstaw do wcześniejszej hipotezy o synchronizacji.
W nowej instancji kandydaci 0x0068D55A i 0x005CCFD8 są zgodni z obsługą
komunikatów podczas intro. Samo próbkowanie nie dowodzi zakleszczenia.

Aktualizacja: użytkownik potwierdził zamontowanie płyty. Odczyt systemu
plików wykazał `/Volumes/CM0102` oraz istniejące przypisanie
`cm-analysis/dosdevices/d:` do tego woluminu. Po kliknięciu OK gra
zaakceptowała nośnik i rozpoczęła ładowanie bazy (Player histories).
Nie zmieniano plików nośnika ani mechanizmu sprawdzania CD.

Po odczycie nośnika gra pokazała „CD Not Required”, następnie formularz
Enter Name. Baza została załadowana. Wprowadzanie tekstu przez typeText
pozostawiło tylko ostatnie litery (M / S); klawisze Tab i Return działają,
lecz kliknięcia na tym etapie zgłaszają `noWindowsAvailable`. Ponowne
powiązanie aplikacji i Raise nie usunęły błędu. Zrzuty okna nadal działają.
Nie potwierdzono zatwierdzenia menedżera ani wejścia do meczu.
