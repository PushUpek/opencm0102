# Selekcja źródła i połączony początek odświeżania

## Rzeczywiste wejścia selektora — 2026-10-16

Z meczu Waterford Utd–Arsenal przed rozpoczęciem pobrano zwykłe i alternatywne
wiersze obu klubów oraz wszystkie używane przez nie identyfikatory staff.
`tools/runtime_probe/replay_source_selector.py` wykonuje oryginalne
008982B0 i00897590 w prywatnie mapowanym PE i porównuje port Odin:
4 przypadki,8 porównań,zero różnic.

| Strona | Alternate | Wiersz | Slot |
| --- | --- | ---: | ---: |
| Waterford | false | 3751 | 2 |
| Waterford | true | 3751 | 2 |
| Arsenal | false | 517 | 7 |
| Arsenal | true | 4279 | 0 (fallback, pusty wiersz) |

Próg staff wynosi15879; wiersz Waterford zawiera poprawne indeksy do15902.
Próg służy klasyfikacji i nie jest rozmiarem alokacji tablicy runtime.
Port już sprawdza indeks względem faktycznej długości staff_ids; kolektor
nie może odrzucać rekordu tylko dlatego, że index>=staff_limit.

To replay przechwyconych wejść w izolowanym harnessie, nie ślad wywołań
wewnątrz działającej gry i nie pełny replay odświeżania atrybutów.
[Raport](../experiments/live-source-selector-result.json),
[kolekcja zależności](../experiments/live-match-session-result.json).

EXE SHA-256 `0c78e7da6d0bcb4603fa179449bbe6d1b6b5e1c627a22c445d14d489bd9bff86`.
2026-10-15. Ta seria zamyka trzy kolejne etapy w opisanych domenach.

## 1. Wybór wiersza i miejsca

Port `src/legacy/match/source_selection.odin`.
0x00897590 wywołuje 0x008982B0, następnie skanuje 20 miejsc w kolejności.
Obiekt selekcji+0x601 wskazuje tablicę wierszy po 145 bajtów; wiersz+2
zawiera 20 int32 indeksów, a wiersz+0x52 docelowy identyfikator.
Indeks -1 jest pomijany. Pozostałe indeksują rekordy po 110 bajtów
w globalnej tablicy 0x00AE23BC, której pierwsze int32 porównuje się z celem.
Zwracane jest pierwsze dopasowanie, nie ostatnie ani maksimum.

Przy braku dopasowania zwraca 0 lub -1 zależnie od niezerowego trzeciego
argumentu. Jeżeli helper wiersza zwrócił -1, selektor zwraca 0 niezależnie
od tego argumentu. Nie wolno utożsamiać 0 z potwierdzonym trafieniem.
W początku odświeżania oryginał przekazuje trzeci argument równy 0.

0x008982B0 używa 0x00600A50(club,1,1,NULL,0), 0x005409B0 i 0x0053B900.
Dla sprawdzonych ścieżek bez przechodzenia po klubach nadrzędnych:

- Zwykły wiersz to ID klubu.
- Klub z managerem (club+0xCF), którego signed ID >= global staff_limit-16,
  przy żądaniu alternatywnego wiersza może być przemapowany.
- ID klubu >= clubs-extra_clubs daje wtedy -1.
- Pozostałe: clubs+staff_limit-manager_id-1; jeżeli ID klubu >=
  clubs-2*extra_clubs, dodaje się jeszcze 16.
- Wynik musi mieścić się w [0,clubs+32); poza tym oryginał ma diagnostykę.

Port odrzuca nieobsługiwane przechodzenie po rodzicach i nieprawidłowe
indeksy, zamiast wykonywać arbitralne odczyty pamięci. Pełne 0x00600A50
z dowolnymi argumentami nie jest przedmiotem tego portu.

`python3 tools/penalty_oracle/run_source_selector.py`:
[raport](../experiments/source-selector-result.json), **67 200 scenariuszy,
134 400 porównań, zero różnic**. Porównano wiersz i signed slot; oryginał
wykonuje wszystkie wymienione helpery. Obejmuje 32 profile managera,
7 konfiguracji, 3 wartości argumentu alternatywnego, 4 wartości domyślnego
wyniku oraz 25 układów trafień/braków/duplikatów. Wiersze mają różne
przesunięcia trafień, by zamiana wiersza nie była ukryta przez ten sam slot.
[Lista operandów Ghidry](../experiments/source-selector-static.json)
stanowi podstawę relokacji prywatnego obrazu.

## 2. Lokalne +0x24 i +0x28

Port `src/sim/penalty/refresh_locals.odin` rozszerza +0x18 o kolejne
wartości wybranego zawodnika. Numer miejsca źródła jest używany w
M+0x4796+(side*20+slot)*0x1BE. Czytnik maski nadal akceptuje tylko
sloty 0..10; źródłowe sloty 11..19 otrzymują z niego dolne słowo zero.

- blend=(signed player05+2*signed player39)*binary64(0.1), ograniczone
  do [0,20] i zapisane jako double.
- local28=F32(source*blend*binary64(0x3F747AE147AE147B)).
- Dla pierwszej maski równej dokładnie 1:
  local24=F32((source-20)*0.5).
- Dla pozostałych masek:
  local24=F32((source*signed player44*binary64(0.05)-15)*0.5).
- Wiek signed <18 mnoży oba lokale przez F32 0.75; <21 przez
  F32(0x3F59999A); <24 przez F32(0x3F666666). Każdy zapis ma osobne
  zaokrąglenie; ujemne zero jest zachowywane.

`python3 tools/penalty_oracle/run_refresh_locals.py`:
[raport](../experiments/refresh-locals-result.json), **98 304 scenariusze,
491 520 porównań, zero różnic** dla trzech precyzji x87. Porównano slot,
helper źródłowy i trzy float32. Oryginał wykonuje 0x006EC0C0..0x006EC349,
w tym drugą selekcję i trzy wywołania helpera źródłowego. Pierwsza selekcja
jest osobnym rzeczywistym wywołaniem. Wybrany obiekt jest osadzony w M;
nie jest zawsze tożsamy z bieżącym zawodnikiem.

## 3. Pełny początek 0x006EC010..0x006ECA83

`src/legacy/match/refresh_pipeline.odin` łączy wybór źródła, generator,
pięć lokalnych floatów i finał +0x3B. Model selekcji używa stabilnego
snapshotu; oryginał w tym przedziale wybiera źródło dwukrotnie. Korpus
jest deterministyczny i nie obejmuje współbieżnych zmian tych danych.

`python3 tools/penalty_oracle/run_refresh_pipeline.py`:
[raport](../experiments/refresh-pipeline-result.json), **98 304 scenariusze,
786 432 porównania, zero różnic** dla x87 24/53/64. Wyniki to slot,
wartość źródłowa, lokale +0x18/+0x24/+0x28/+0x1C/+0x14 oraz końcowy
signed int16 +0x3B. Obejmuje trafienie, brak, duplikaty i indeks rekordu 0,
32 profile, wszystkie packed bytes, obie strony i różne miejsca źródła.
Nie wyczerpuje wszystkich kombinacji wejść.

Początkową próbę krótszego wrappera odrzucono: nie inicjalizował local1C,
co ujawniło się przy zerowym bajcie kontekstu. Końcowy oracle wykonuje
nieprzerwany oryginał **od wejścia 0x006EC010**, z jego prologiem,
inicjalizacją lokalnych pól, obiema selekcjami i helperami. Dopiero pod
0x006ECA84 wstawia prywatny zapis pięciu floatów do obszaru diagnostycznego
oraz epilog, kończąc przed tworzeniem następnych roboczych atrybutów.
Nie ma atrap ani podmieniania logiki pomiędzy etapami. Pliki game/ bez zmian.

Nadal nie jest to cała funkcja 0x006EC010. Pozostałe robocze pola,
rodzice klubów/ogólne aliasy i żywy mecz pozostają otwarte. Obsługiwane
wskaźniki i indeksy są poprawne; oryginalne ścieżki diagnostyczne z NULL
lub odczytami poza buforami nie stanowią domeny portu.
