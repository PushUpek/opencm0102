# G2: kontekst pełnego przeliczenia zawodnika

G2 pozostaje otwarta. W korpusie `gates-live-20261106-full-regulation`
port nadal odtwarza 176 pełnych obiegów i 139 199 kolejnych RNG, po czym
dochodzi do `006EECB0` w obiegu 176. Adapter przeliczenia jest teraz podłączony do `loop_action_effects`, ale
stary korpus nie zawiera pełnego kontekstu wejściowego. Nie rozszerza to
jego wyniku 176 obiegów.

## Utrwalone wejście i porównanie x86

Kolektor `--refresh-context` czyta zależności przy pierwszym zatrzymanym
wejściu do `006B98C0`, przed odblokowaniem wątku gry. Zbiera rekordy
zawodników, sztabu, klubów, historii i relacji, stan sesji oraz kontekst
przeliczenia i tabelę RNG. Końcowy powtórny odczyt wszystkich rekordów
musi być identyczny. Surowe grupy i gotowy pakiet wartości zapisuje osobno;
wejście pętli wiąże ten plik hashem i opisem zatrzymania.

- Test na wcześniejszym zapisanym grafie: **22 zawodników, 502 rekordy**,
  pakiet identyczny z dotychczasowym adapterem; zmieniona migawka i brak
  zależności są odrzucane.
  [Raport](experiments/loop-refresh-capture-self-test-2026-11-07.json).
- Nowe wejście `gates-live-20261107-refresh`: **22 zawodników, 499 rekordów**.
  Oryginalny kod x86 uruchomiony w prywatnym procesie na odtworzonych
  adresach porównano z `legacy_match.refresh_caller`: **132 wywołania,
  28 116 porównań, zero różnic**, identyczne powtórzenie i wykryta mutacja
  pojedynczego bitu. Warianty obejmują PC24/53/64 oraz `update_state`
  false/true. Każdy wariant zaczyna od tej samej migawki; nie jest to ciąg
  wywołań podczas meczu.
  [Raport](experiments/gates-live-20261107-refresh-refresh-check.json).

Nowa rejestracja meczu zakończyła się limitem czasu rejestratora (kod 22)
po **420 parach wejście/powrót**, przy statusie przerwy 4. Zapisano
329 996 losowań pętli i 30 losowań poza pętlą; kontrola całego zapisanego
przebiegu RNG nie wykryła luk. Fizyczny odczyt potwierdził przywrócenie
6/6 miejsc breakpointów. Brakuje migawki końcowej i rejestru po meczu.
[Raport częściowego zapisu](experiments/gates-live-20261107-refresh-partial.json).

Ten mecz ma inną ścieżkę niż `full-regulation`. Po dalszej integracji port
przechodzi w nim **55 obiegów / 44 000 RNG / 110 próbek pierścienia i stanu**
bez różnic. Przeniesiono `00713989` i pełny wybór celu `006FA490`, odtworzono
renderer także bez RNG oraz poprawiono domyślną flagę odbiorcy. Pierwszy
pozostały błąd jest w obiegu 55, w zakresie losowania `00711EFC`.
[Wyniki i dalszy krok](LOOP-G2-SELECTION-2026-11-07.md).

## Adapter bieżącego stanu i podłączenie

`src/sim/match/loop_refresh.odin` wiąże kontekst z hashem całej początkowej
areny i identyfikatorami sztabu. Przy wywołaniu ponownie sprawdza tożsamości
oraz kluby, odczytuje aktualne rekordy zawodników, sloty, obie tablice ról,
flagi taktyki, liczniki, kondycję i pola przeliczenia. Korzysta z bieżącego
`s.model.random` i przekazanej tabeli RNG. Wynik zapisuje dopiero po udanym
przeliczeniu. Odrzucenie nie zmienia areny ani stanu RNG.

Przy zmianie `+17` funkcja `loop_action_effects` wywołuje ten adapter,
a następnie przechodzi do zwykłej korekty akcji. Bez kontekstu nadal zwraca
jawną granicę `006EECB0`. Kontekst innego wejścia jest odrzucany.

**264 wywołania / 121 440 porównań bajtów / zero różnic** z oryginalnym x86:

- 132 wywołania na zapisanym wejściu, PC24/53/64 i update false/true;
- 132 wywołania po kontrolowanej zmianie `+17`, `+118`, slotów, kondycji,
  umiejętności źródłowych, liczników drużyn oraz wszystkich pól RNG;
  kontekst pozostaje początkowy, a zmiany są wprowadzane po jego związaniu;
- porównywany jest cały rekord 446 bajtów, oba liczniki i końcowy RNG;
  normalizuje się wyłącznie wskazane pola wskaźnikowe, które x86 zachowuje;
- powtórzenia x86 identyczne, mutacja wyniku wykryta, zapisy poza dozwolonymi
  zakresami nie występują; test odrzuca obcą arenę i zmienioną tożsamość.

[Raport adaptera](experiments/gates-live-20261107-refresh-adapter-check.json).
Wariant zmienionego stanu jest syntetyczny. To porównanie adaptera, nie nowy
pełny przebieg meczu. Dotychczasowy interfejs wartości zwraca po przeniesieniu
wspólnych typów identyczny wynik SHA-256
`ea356d5a5eb742020bf41c026c7a57cc7de15749c81f532ea1223ee87cf39bed`.

Po integracji: **455/455 core PASS**, `make check` PASS; odcinek `j`
**55/55**, a `halftime-edge` **2/2**, z pełną zgodnością próbek pierścienia.
[Regresja](experiments/regression-g2-refresh-core-2026-11-07.json).
Runner regresji ponownie wykorzystuje identyczne kompilacje w jednym
uruchomieniu, sprawdzając źródła, flagi i checksum binarki. Wszystkie
455 przypadków wykonano osobno; oczekiwania manifestu pozostają te same.

Zapisy `+1D4`, `+1DC` i `+1E0` z oracle są diagnostyką dodaną przez hooki,
nie efektami gry. Adapter nie przenosi ich do stanu silnika.

## Pozostałe ograniczenia G2

- Stary `full-regulation` nie ma tego kontekstu. Nie uzupełniać go danymi
  z nowego meczu na podstawie indeksów zawodników.
- Nowy korpus ma zgodny przedrostek 55 obiegów. Pierwsza różnica jest na
  `00711EFC` w obiegu 55: zakres RNG 5386 w porcie wobec 5322 w x86.
  [Diagnostyka](LOOP-G2-SELECTION-2026-11-07.md). Krótszy test nie ma końcowej
  areny i rejestru; nie zastępuje wymaganego porównania pełnego meczu.
- Związanie obejmuje początkowe tożsamości i 22 aktywne przypadki. Zmiana
  składu lub przeliczenie gracza bez zapisanego przypadku pozostaje granicą.
  Historia, relacje, data i kontekst sesji pochodzą z jednego zatrzymania;
  ich zmiana wymaga rozszerzenia adaptera.
- Odbiór G2 nadal wymaga pełnego meczu, końcowej areny, rejestru zdarzeń,
  statusów i publikacji `006D26B0`.

## Odtwarzanie

Surowe wejścia, kontekst, częściowy ślad, odczyt przywróconych breakpointów
i wyniki obu implementacji zachowano w
[archiwum](fixtures/loop-refresh-held-root-2026-11-07.zip).
[Manifest](experiments/loop-refresh-held-root-archive-2026-11-07.json)
zawiera rozmiary i hashe; ZIP sprawdzono przez ponowny odczyt wszystkich plików.
Rozpakować w katalogu repozytorium z zachowaniem ścieżek `build/`.

Wejścia i wyniki porównania całego rekordu adaptera są w osobnym
[archiwum](fixtures/loop-refresh-arena-adapter-2026-11-07.zip), z
[manifestem hashy](experiments/loop-refresh-arena-adapter-archive-2026-11-07.json).
Oba warianty mają osobne pakiety i wyniki x86/Odin; wariant zmienionego stanu
pozostaje jawnie syntetyczny.

```sh
python3 -B tools/runtime_probe/check_loop_refresh_context.py
python3 -B tools/runtime_probe/replay_loop_refresh_context.py gates-live-20261107-refresh
python3 -B tools/runtime_probe/check_loop_refresh.py gates-live-20261107-refresh
python3 -B tools/runtime_probe/check_loop_series_capture.py gates-live-20261107-refresh --prefix-only
```

Pierwsze polecenie używa wcześniejszego archiwum `live-match-*`. Drugie
potrzebuje kompilatora Odin, MinGW, oryginalnego EXE i butelki `cm-analysis`;
nie podłącza się do działającej gry. Ostatnie ma oczekiwany kod wyjścia 3,
ponieważ port zatrzymuje się na niezaimplementowanej gałęzi.
