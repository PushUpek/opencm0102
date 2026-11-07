# G2 — blokada `006BC833`: enumeracja kandydatów (2026-11-06)

Cel: domknięcie G2 tą samą metodą co pomiary live (korpus `j`, kolektor
`trace_loop_entry`, weryfikacja `check_loop_series_capture`). Ten dokument
zapisuje diagnozę pierwszej różnicy; nie jest odbiorem bramy.

## Weryfikacja śladu i kontynuacja (2026-11-07)

Korpus `full-regulation` rejestruje wszystkie cztery losowania pomiędzy
obiegami 5 i 6. Są to wywołania formatera `006DB2E8` o zakresie 5
(`outside_rng`). Kursor rośnie z 36 819 na powrocie obiegu 5 do 36 823
na wejściu obiegu 6. Kontrola stanu po każdym wpisie wykazuje zero luk
w 22 dostępnych śladach. Usunięcie wpisów `outside_rng` z pełnego meczu
daje 40 wykrytych luk, z pierwszą na wejściu do obiegu 6. Zastępuje to
hipotezę z rund 23–25 o dodatkowych losowaniach innego wątku.

Z istniejącego śladu odtworzono ogon odbioru przy fladze 7, ustawienie
zawodników i wybór wykonawcy rzutu wolnego, warunek premii po odbiorze
w fazie 4, a następnie zapis i obsługę odroczonej fazy 8. Weryfikator
rozlicza osobno losowania pętli i formatera oraz ma pojemność na pełny
ślad RNG. Zgłoszony brak publikacji końcowej blokuje odbiór pełnego meczu.

Replay od kickoffu przechodzi **176 pełnych obiegów** oraz zgodny przedrostek
**139 199 losowań pętli** i **353/353 próbek pierścienia**. Odtwarza 220 zdarzeń
akcji i 23 losowania formatera (14 okien szerokości). W obiegu 176 zatrzymuje
się na `006EECB0`, przed pełnym przeliczeniem zawodnika po zmianie atrybutu `+17`.
Zegar tego obiegu: 227 → 228. Dane obejmują też RNG części wykonanego obiegu 176,
bez zaliczania jego powrotu.
[Aktualny raport](experiments/gates-live-20261106-full-regulation-gate-check.json)


Przeliczenie `006EECB0` jest podłączone po zmianie atrybutu `+17`, gdy wejście zawiera kontekst z tego samego zatrzymania. Adapter bieżącej areny: **264 wywołania / 121 440 porównań bajtów / 0 różnic** z x86, również po zmianie stanu i RNG. Stary korpus nie zawiera tego kontekstu, więc jego wynik 176 obiegów pozostaje bez rozszerzenia. [Dowody i następny krok](LOOP-REFRESH-INTEGRATION-2026-11-07.md).

Dalszy pomiar z kontekstem przeliczenia przechodzi **55 obiegów / 44 000 RNG / 110 próbek pierścienia i stanu**, bez różnic. Pełny wybór celu: **331 776 przypadków / 1 028 808 losowań x86**, zero różnic na jawnie zadanych losowaniach. Pierwsza pozostała różnica nowego śladu: zakres `00711EFC` w obiegu 55 (5386 wobec 5322). [Dowody i kontynuacja](LOOP-G2-SELECTION-2026-11-07.md).


Kontynuacja od poprzedniej granicy 109 / `006F7B20`:

- Flaga 1 przy odbiorze przechodzi do fazy 6; wybór wykonawcy z bliska
  używa tych samych preferencji menedżera co rodzaj 7. Podłączono komentarz
  `21E0`, układ atakującej strony 0 i rzeczywisty warunek rezygnacji ze strzału.
- Specjalny odbiór wykonuje rzut `006F8E22`, komentarz wybranej komendy
  i losowy komentarz drużynowy. Protest `00716C90` odtwarza osiągnięte
  upomnienie 9 i komentarze; gałęzie kart pozostają jawnymi granicami.
  Po rozrzuceniu piłki premia wynosi 200 przy fazie niezerowej, 120 przy
  zatrzymaniu rywala. Losowanie komentarza `RNG(7)` występuje tylko w drugim
  przypadku — wcześniej błędnie uruchamiało się także po proteście.
- Rzut rożny `006C4470` ustawia obie drużyny, wybiera wykonawcę z preferencji
  menedżera 2/3 i wykonuje dośrodkowanie komendą 52. Podłączono ranking,
  pominięcie selektora obrońcy, komentarz `1F80`, fazę lotu i skan przechwytów.
  Preferencje rogów są wyliczane z surowych, już zapisanych rekordów menedżera
  `+6E..+7D`; kontrola niezmienności tych danych obejmuje teraz również ten zakres.

Kontynuacja od granicy 111 / `006C9E48`:

- Starcie o bezpańską piłkę uwzględnia korekty kąta obu kandydatów, kolejność
  uczestników oraz dwie sekwencje kierunek → zdarzenie, poprzedzone oceną ryzyka.
  Osiągnięty wynik aktualizuje komentarz, statystyki i posiadacza. Zwiększenie
  zajętości przegranego używa drugiego wyjścia selektora (`first[5]`), zgodnie
  z przekazaniem argumentów w EXE. Pozostałe wyniki starcia mają jawne granice.
- Podłączono boczny wybór celu strony 1 w fazie 4 z pionową kotwicą tej strony,
  dalszy rzut wolny rodzaju 6 przez preferencje menedżera oraz powrót posiadacza
  po specjalnym wstępie w polu karnym. Komentarz `1F53` korzysta ze wspólnego
  przejścia po akcji 17.
- Przy linii końcowej dispatcher wykonuje ocenę lub `RNG(10)` i wybór zagrania.
  Komenda 94 odtwarza `RNG(2)`, `RNG(3)`, korektę celu i wspólną ocenę kierunku.
  Ranking i wykonanie tej akcji opisano poniżej.

Kontynuacja od granicy 137 / `006FAF21`:

- Komenda 94 korzysta z pola umiejętności `p+12A` i osobnego wpisu tabeli
  rankingu, komentarzy jak komenda 8, domyślnego rozkładu fazy lotu i skanu
  przechwytów w trybie 4. Dodatkowe premie dla dwóch zgodnych ról skrzydłowych
  pozostają jawną granicą `006FAF8D`.
- Wspólna ścieżka wyboru celu w fazie 4 odtwarza cztery flagi kąta, kolejność
  losowań i kotwice obu stron. W atakującej połowie wybiera komendę 92 i krok 1,
  w broniącej komendę 91 i krok 2; uwzględnia brak korekty celu przy linii końcowej
  oraz losowanie przy zerowym `p+10B`. Dotychczasowe checkpointy zachowują stare ścieżki.
- Niższa ocena bramkarza nie zatrzymuje już wyboru obrońcy. Przy niższej ocenie
  wybranego obrońcy kod pomija pojedynek kierunku, ale wykonuje jego statystyki.
  Tor strzału do środka bramki obsługuje także ukośny przebieg po siatce.
- Osiągnięta interwencja obrońcy wykonuje ocenę zdarzenia, komentarz `1F84`,
  odbicie przez `006CD770` i statystyki. Wywołujący `006CD471` zwiększa licznik
  interwencji drugi raz i zapisuje zawodnika w `F5AE`.

Kontynuacja od granicy 170 / `00703A83`:

- Dla wyniku interwencji AL=1 i oceny strzału powyżej 240 odtworzono losowanie
  `00703B32`, warunkowe statystyki strzelca, obsługę odbicia poza boisko
  i ustawienie `match+1CD`. Strzał kończy się przy zachowaniu odbitej piłki.
  Odbiór korpusu potwierdza powrót obiegu 170 i następne pięć pełnych obiegów.
- Argument komentarza `1F84` pochodzi z wariantu strzału (6 dla osiągniętego
  zagrania), a nie z komendy obrońcy 36. Ta poprawka usuwa różnicę w pierścieniu
  na powrocie obiegu 170; same losowania nie wykrywały tego błędu.
- Przy zerowym losowaniu `006FCADF` odtwarzane są `RNG(3)` i zmiana atrybutu
  przez `007172D0`, z progiem aktywności 7500 i ograniczeniem do 1..20.
  Natywne instrukcje porównano z portem w **2106 przypadkach bez RNG**,
  w PC24/53/64: [raport](experiments/loop-attribute17-2026-11-07.json).
  Gałęzie helpera z losowaniami nie należą do tego osobnego dowodu.

Następny krok: adapter pełnego przeliczenia `006EECB0` → `006EC010`.
W obiegu 176 następnym RNG oryginału jest `006F44C1`; dalsze losowania
należą do przeliczania pochodnych umiejętności. Istniejące porty
`src/legacy/match/refresh_*` mają jawne wejścia, ale potrzebują podłączenia
rzeczywistych rekordów i kontekstu tego wywołania. Nie wolno pominąć
przeliczenia ani odtwarzać wynikowych pól z kolejnej próbki.

Dalsza integracja obejmuje tabelę komentarzy starcia przewoźnika piłki,
wykonawcę i komentarz rzutu wolnego rodzaju 7 w dwóch kolejnych miejscach,
znacznik koloru `<O>` oraz pionowy wybór celu dla bocznego wywołania dispatchera.
Porównanie z instrukcjami `006F1E6F..006F1E94` wykazało, że oba testy roli
przy odjęciu energii dotyczą przeciwnika; użycie roli źródła w pierwszym teście
powodowało różnicę 3 punktów oceny podania i granicy RNG 3019 zamiast 3022.
Po poprawce znika pierwsza różnica RNG w obiegu 70.

Oryginalne `006BAB90` blokuje oczekujący komentarz przy braku posiadacza piłki.
Port wcześniej przepuszczał ten przypadek, dodając losowanie zdarzenia w obiegu
76. Poprawiono ten warunek i symetryczne zwalnianie slotu dla obu stron.
Osobne wykonanie oryginalnego fragmentu x86 i portu daje **18/18 porównań**
bez różnic ([raport](experiments/commentary-pending-gate-2026-11-07.json)) (obie strony, brak / dwie strony posiadacza, trzy relacje współrzędnych).
Skorygowano sprzeczne z oryginałem oczekiwanie przypadku 13 w `check_player_lookup`.

Po obiegu 107 potrzebna jest litera `E` w tekście „Excellent first touch…”.
Jej metryki pochodzą z zapisanego `halftime-edge`, font 5; wszystkie 64 wspólne
metryki są identyczne. Pochodzenie i hash źródła zapisano w kontekście formatera.
Nie zastąpiono brakującej metryki szerokością przybliżoną.

**G2 pozostaje otwarta**: wymagane jest jeszcze przejście wszystkich 809 obiegów,
zgodność końcowej areny/rejestru/statusów oraz publikacja `006D26B0`.

Walidacja po tych zmianach: **455/455 core PASS**, `make check` PASS,
`j` **55/55 obiegów**, `halftime-edge` **2/2 obiegi**, przerwa i wznowienie zgodne.
[Pełny raport regresji](experiments/regression-g2-core-2026-11-07.json).

## Środowisko (sprawdzone)

- butelka `cm-analysis` istnieje, `Location` wskazuje
  `Z:\…\build\runtime-game`; gra `cm0102.exe` (pid 8601) stoi na **Full Time**
  HSV–Man Utd — nowy pomiar wymaga wczytania `test-loop-temp27.sav`.
- self-test kolektora: **16 trafień breakpointów, detach OK**
  (`run_loop_entry_capture.py --self-test`).
- Ghidra MCP `:8089` dekompiluje (`FUN_006e1090` 2 224 B, `FUN_006bc030`
  2 966 B, `FUN_006db2d0` 545 B).

## Odczyty z korpusu `j`

`check_loop_series_capture.py gates-live-20261106j` na bieżących źródłach:

- **21 pełnych obiegów**, 16 676 uporządkowanych losowań,
- pierścienie kolejki **43/43**, porównanie wywołującego **matched**
  (6 losowań formatera, 18 szerokości),
- pierwsza różnica: **indeks 12 487, `006BC833`, zakres 75 w oryginale,
  25 w porcie**,
- akcja w obiegu 21: port celuje w `536901726`, oryginał w `536900834`
  (inny zawodnik).

## Instrumentacja (chwilowa, cofnięta)

Za zmienną `CM_LINK_DEBUG` port wypisywał `p`, `q`, atrybut `+0x10A`, zakres
i indeks RNG dla każdego `link_score`. Przy indeksie 12 485 port ma:

```
CAND p 22786 q 31260 (special, carrier)
LINKDBG p 22786 q 31260 attr 6 bound 75 idx 12483
CAND p 22786 q 31260 (non-special, carrier → skip)
CAND p 22786 q 30814
LINKDBG p 22786 q 30814 attr 6 bound 75 idx 12485
```

Oryginał wykonuje **trzecie** losowanie przy indeksie 12 487 z zakresem 75 —
czyli **to samo `p` (attr 6) i jeszcze jednego kandydata**. Port kończy
enumerację po dwóch kandydatach.

Wniosek: różnica nie leży w formule zakresu (`(21-attr)*5` jest zgodna), tylko
w **enumeracji/filtrach kandydatów** `link_candidate` (port `006BC030`): jeden
kandydat jest pomijany. Podejrzane filtry: `q == carrier`,
`a[q+0x101] == 3`, półpozycja (`position_half`), `goal_side_offset >= limit`
(`limit = 0` przy fladze `0x400` i `attr != 0`).

## Dlaczego `j`, a nie `h`

- `h` ma 125 powrotów i migawkę końcową, ale **brak próbek szerokości/fontu**,
  więc porównanie wywołującego nie powstaje i blokada
  „The caller consumes RNG between root calls.” zostaje.
- `j` ma 55 powrotów, migawki obu końców, wywołującego zgodnego i pierścienie
  43/43 — po naprawie enumeracji to najlepszy kandydat na dowód G2
  (55 obiegów + końcowa arena + wywołujący).
- `j` obejmuje tylko okres 990; skutki przerwy wymagają osobnego porównania
  z odcinka `d`.

## Następne kroki

1. Odtworzyć enumerację `006BC030` dokładnie z dekompilacji (komórki, offsety
   listy, trzy filtry) i porównać z `link_candidate`.
2. Ponowić `check_loop_series_capture.py gates-live-20261106j`; celem jest
   55 obiegów z końcową areną.
3. Jeśli port dojdzie do 55 obiegów — przygotować wpis odbioru G2 z `j`
   i osobne porównanie skutków przerwy z `d`.
4. Nowy capture dopiero po naprawie: gra stoi na końcu meczu, trzeba wczytać
   zapis i rozpocząć sparing (GUI albo `test-loop-temp27.sav`).

---

## Runda 1 — co wykluczone (2026-11-06)

1. **Hipoteza odwróconej półpozycji jest błędna.** Zamiana warunku
   `006BC831` na przeciwny pogorszyła wynik z 21 do 10 obiegów (zakres 45 vs
   75), więc oryginalny warunek w `link_candidate` jest poprawny. Zmiana
   cofnięta; baseline 21 obiegów odtworzony.
2. **Enumeracja komórek jest zgodna z oryginałem.** Dla `p=22786`
   (`tx=2`, `ty=1`, strona 0) port czyta te same 12 komórek i te same offsety
   listy (`count` pod `cell+0x58+opponent`, tokeny pod `cell+(opponent*11+j)*4`).
   Komórki `(1,1)` i `(3,1)` mają po jednym tokenie: nośnik `31260` (pomijany)
   i `30814` (oceniany).
3. **Różnica jest w liście graczy, nie w filtrze krycia.** Po `p=22786` port
   przechodzi do `p=19218` (attr 16), a oryginał wykonuje jeszcze losowanie
   z zakresem 75 (attr 6) przy indeksie 12 487. Ten sam zbiór komórek daje
   inne pierwszeństwo graczy.

Podejrzenia na następną rundę:

- sortowanie listy graczy (`build_player_list` + `sort_player_list`,
  granica `006BD760`) — remisy w komparatorze mogą zmieniać kolejność,
- stan po zmianie zawodnika (`006E1090`) — port nie modeluje zmian, więc
  podmieniony zawodnik może mieć inny atrybut `+0x10A`.

Następny krok: porównać komparator listy z oryginałem na korpusie `j`
(wydruk kolejności przy indeksie 12 480–12 490), a jeśli kolejność się zgadza —
port `006E1090`.

---

## Runda 2 — asembler i bilans kandydatów (2026-11-06)

**Polaryzacja półpozycji jest ostatecznie potwierdzona w asemblerze**
(`0x6bc7a3..0x6bc7c1`): strona 1 → pomiń przy `ty >= 6`, strona 0 → pomiń przy
`ty < 6`. To dokładnie warunek w porcie; wcześniejsza „poprawka” była błędna.

**Bilans losowań przy `p=22786` (attr 6, strona 0, `tx=2`, `ty=1`):**

| indeks RNG | oryginał | port |
| ---: | --- | --- |
| 12 483 | zakres 75 | zakres 75 (kandydat specjalny = nośnik `31260`) |
| 12 485 | zakres 75 | zakres 75 (`q=30814`, komórka `(3,1)`) |
| 12 487 | zakres 75 | **zakres 25** (`p=19218`, attr 16) |

Oryginał ocenia **trzy** pozycje z tym samym `p` (trzy losowania 75), port —
dwie. W portowej enumeracji komórki `(1,1)` (nośnik, pomijany) i `(3,1)`
(`30814`) mają po jednym tokenie, reszta 8 komórek ma `count=0`. Skoro
oryginał widzi jeszcze jednego kandydata, to **stan komórek/liczników
w arenie różni się** w tym momencie, mimo zgodnych 12 483 wcześniejszych
losowań.

Wniosek: dalsza diagnoza wymaga porównania **stanu** (liczniki komórek,
`+0x10A` graczy) w obiegu 21, a nie kolejnych hipotez o filtrach.

Plan:

1. Rozszerzyć kolektor o zrzut małego digestu stanu przy każdym wejściu
   i powrocie korzenia (liczniki komórek 0x215E.., `+0x10A` 40 graczy).
2. Wykonać nowy odcinek live (~25 obiegów) — gra stoi na Full Time, trzeba
   wczytać `test-loop-temp27.sav` i rozpocząć sparing.
3. Porównać digest w obiegu, w którym port się rozjeżdża; różnica wskaże,
   czy to zmiana zawodnika (`006E1090`),czy inny nieportowany zapis.

---

## Runda 3 — digest stanu w kolektorze (2026-11-06)

`trace_loop_entry.c` dopisuje do każdego zdarzenia `root_entry`/`root_return`:

- `p10a` — 40 bajtów `+0x10A` zawodników (baza `match+0x4796`, krok `0x1BE`),
- `cellcounts` — 216 bajtów liczników komórek (`match+0x215E`, 108 × 90,
  po dwa bajty na stronę).

Odczyt to dwa `ReadProcessMemory` (~28 KB i ~9,7 KB), więc koszt jest
pomijalny. Kompilacja z `-Werror` przechodzi, self-test silnika breakpointów:
**16 trafień, detach OK**. Pola są dodatkowe — weryfikator czyta znane klucze,
więc starsze ślady pozostają zgodne.

Uwaga przy przyszłych edycjach: `0x1be+0x10a` jest w C sklejane jako wykładnik
(`e+…`); trzeba nawiasów `(i*0x1be)+0x10a`.

Następny krok: capture ~25 obiegów z digestem, potem porównanie stanu
w obiegu rozjazdu (dotąd `j` rozjeżdża się w 21.).

---

## Runda 4 — przywrócenie zapisu i wejście w GUI (2026-11-06)

- Okno gry zniknęło (proces wisiał bez okna). Restart izolowanej kopii:
  `wine --bottle cm-analysis --no-update --no-gui --workdir build/runtime-game
  build/runtime-game/cm0102.exe -windowed -seed 12345 -nonetwork`.
- Ekran startowy → **Restore Saved Game** → `test-loop-temp27` → OK → dialog
  „CD Not Required” → OK. Kariera wczytana: **Thursday 26.7.01 EVE**.
- Metryki wejścia: okno 800×628, **klient 800×600** (pasek tytułu 28 pkt),
  origin klienta `(356, 204)`; `game_input.exe <pid> <hwnd> click <x> <y>`
  przyjmuje współrzędne klienta i sam robi `ClientToScreen` + `SendInput`.
- Wejście przestało docierać do gry po wczytaniu zapisu: okno nie jest
  pierwszym planem (macOS blokuje aktywację, pierwszy plan ma Teams), a Wine
  ignoruje wtedy postowane kliknięcia i klawisze. **Nie forsowałem fokusu**,
  bo komputer jest w użyciu.

Do zrobienia po zwolnieniu maszyny: fokus na okno gry → `Continue Game`
do sparingu (28.07) → wybór 11 zawodników → kick off → attach kolektora
z digestem (`--series-units 25`).

## Runda 5 — sandbox, fokus i wejście (2026-11-06)

- **Ważne dla przyszłych sesji:** domyślny sandbox harnessa
  (`workspace-write`) **nie pozwala pisać do butelki CrossOver**
  (`wineserver: could not save registry branch … Operation not permitted`),
  przez co proces gry pada i okno znika. Grę trzeba uruchamiać z pełnym
  dostępem (`danger-full-access`); dopiero wtedy okno jest stabilne.
- Uruchomienie z pełnym dostępem: okno wstało, zapis `test-loop-temp27`
  wczytany ponownie (26.7.01 EVE), „CD Not Required” zamknięte.
- **Wejście nie dociera do gry, gdy okno nie jest aktywne.** Wine ignoruje
  wtedy `SendInput` i `PostMessage`; `System Events`/aktywacja przez harness
  zwraca „naruszenie przywilejów” (-10004). Kliknięcia w dialogi działały
  tylko wtedy, gdy okno było na pierwszym planie.
- Konsekwencja: dalsze przejście do sparingu wymaga **jednego kliknięcia
  użytkownika w okno gry** (nadanie fokusu). Potem `Continue Game` → 28.07 →
  skład → kick off i attach kolektora z digestem.

## Runda 6 — inwarianty siatki (2026-11-06)

Wymusiłem zrzut areny dokładnie w miejscu rozjazdu (powrót obiegu 21,
`CM_DUMP_RNG`, instrumentacja cofnięta) i sprawdziłem spójność siatki
`0x215E`:

| kontrola | wynik |
|---|---|
| liczniki komórek w zakresie 0..11 | OK |
| każdy token w liście wskazuje gracza (baza/krok) | OK |
| każdy gracz aktywny dokładnie raz w siatce | OK (22/40) |
| `+0x28` = pozycja w liście komórki | OK |
| gracz w komórce odpowiadającej `+0x102/+0x103` | OK |

Jedyne „anomalie” to 18 zawodników z ławki (`slot=-1`), których nie ma w
siatce — zgodnie z oryginałem. Czyli **siatka nie jest zepsuta**; różnica
stanu nie jest naruszeniem inwariantów, tylko odmienną zawartością
(pozycje/przypisania), której nie da się ocenić bez stanu oryginału.

Wniosek: bez digestu z żywego śladu dalsze diagnozowanie to zgadywanie.
Kolektor jest gotowy; potrzebny jest tylko **działający mecz**.

## Runda 7 — co poprzedza rozjazd (2026-11-06)

Zrzut areny przy rozjeździe pokazał spójną siatkę, więc szukam, co zmieniło
komórki tuż przed obiegiem 21. Akcje z żywego śladu:

| obieg | komenda | aktor→cel | z → do |
|---:|---:|---|---|
| 20 | 54 (0x36) | 32061840 → 32064516 | (0,3) → **(1,1)** |
| 20 | 7 | 32064516 → 32064070 | (1,1) → (3,1) |
| 20 | 31 | 32064070 → 32064516 | (3,1) → (1,1) |
| 21 | 7 | 32064516 → 32063178 | (1,1) → (3,0) |

Pierwszy rozjazd dotyczy źródła w wierszu `y=1` (`p=22786`, `tx=2`, `ty=1`),
a jego kandydaci pochodzą dokładnie z komórek `(1,1)` i `(3,1)` — czyli z miejsc,
do których przeniosły zawodników komendy 54 i 7 w obiegu 20. To silna
poszlaka, że **semantyka repozycjonowania przy wznowieniu (komenda 54)**
zapisuje pozycję/siatkę inaczej niż oryginał (bez różnicy w RNG, bo te
przejścia nie losują).

Następny krok: porównać `loop_restart_throwin` (i obsługę komendy 7) z
dekompilacją 006F46B0/006F0630 — dokładnie offsety zapisu pozycji i kolejność
`grid_move`; ewentualnie potwierdzić digestem z żywego meczu.

## Runda 8 — launcher i niestabilność (2026-11-06)

- Uruchomienie przez vendorowy launcher
  `~/Applications/CrossOver/cm0102 (cm-analysis).app` **daje okno na
  pierwszym planie** (czego nie dawał bezpośredni `wine`), ale każde
  kliknięcie w grę nadal kończy się zniknięciem okna — także przy pełnym
  dostępie do butelki. To nie jest problem sandboxa (ten był w rundzie 5),
  tylko stabilności gry/launchera przy interakcji.
- Wniosek: **nie prowadzę dalej automatyzacji GUI** — to psuje stan i nic
  nie wnosi. Live wymaga meczu uruchomionego przez użytkownika; attach
  kolektora działa bez GUI.
- Port: `loop_dispatch` obsługuje stan 6 (komenda 54) przez własną ścieżkę
  `loop_dispatch_throwin_choice` z granicami `00710F26`/`00710F81`/`00710E0A`;
  w `j` port nie zatrzymał się na żadnej z nich, więc różnica jest w
  *skutkach* akcji (pozycja/siatka), nie w decyzji.

### Runda 8 — próby wejścia (podsumowanie)

| Ścieżka | Wynik |
|---|---|
| `wine` bezpośrednio (pełny dostęp) | okno wstaje, kliki w dialogi działają, „Continue Game" zamyka okno |
| launcher `cm0102 (cm-analysis).app` | okno **na pierwszym planie** (kolorowe przyciski), zapis wczytuje się |
| klik w „Continue Game" / spacja | brak reakcji, data stoi na 26.7.01 EVE |
| aktywacja przez AppleScript | `-10004` (brak przywilejów) |

Wniosek: w tej sesji nie da się prowadzić gry; potrzebny jest mecz
uruchomiony przez użytkownika. Kolektor i digest są gotowe — attach nie
wymaga GUI.

### Runda 9 — wejście działa częściowo

- Launcher + fokus: klik w **Game Options otwiera menu** — czyli mysz
  dociera do gry i mapowanie współrzędnych (origin `(356,204)`, klient
  800×600) jest poprawne.
- Mimo to **„Continue Game" nie postępuje**: klik (45,115) i (45,129),
  dwuklik oraz `Return` nie zmieniają daty (26.7.01 EVE) ani listy newsów.
- Podejrzenie: ten zapis jest w stanie, w którym kontynuacja wymaga
  decyzji niedostępnej z tego ekranu (np. mecz do rozegrania z wyborem
  składu) albo gra czeka na interakcję, której nie widzimy w OCR.

Blokada pomiaru: brak nowego meczu. Kolektor z digestem gotowy.

## Runda 10 — pierwsze udane pomiary live z digestem (2026-11-06)

Uruchomienie meczu przez użytkownika + uzbrojenie kolektora (plik `.arm`)
dało dwa odcinki drugiej połowy:

| Etykieta | Obiegi | RNG | Zegar | Okres | Akcje 11 | Przywrócone bajty |
|---|---:|---:|---|---:|---:|---:|
| `gates-live-20261106s` | 25 | 19 224 | 192–217 | 495 | 5 | 6/6 |
| `gates-live-20261106t` (z `--choice`) | 25 | 19 592 | 496–533 | 990 | 15 | 6/6 |
| `gates-live-20261106u` (z `--choice`) | 25 | 19 162 | 698–738 | 990 | 8 | 6/6 |

Każdy `root_entry`/`root_return` ma digest `p10a` (40 B) i `cellcounts` (216 B).
`u` ma `outside_rng=1` (kliknięcie wznowienia między obiegami) — do wyjaśnienia.

**Nowy, wcześniejszy próg portu:** oba porównania (`t`, `u`) zatrzymują się
w **obiegu 0** na `0x006D6F70` z powodem „nested player-selection
continuation is not integrated” (`loop_selected`, gdy zawodnik stoi na
piłce i potrzebny jest obrót + kolejka komentarza). To próg **przed**
znanym `006BC833`, więc kolejność pracy się zmienia: najpierw domknąć
`006D6F70` w `loop_selected` (wykorzystać istniejący `loop_commentary`),
potem wrócić do `006BC833`.

Przy okazji: `missing_port_ring` w obiegu 0 wskazuje, że przygotowanie
replaya dla tych stanów nie odtwarza wskaźnika kolejki `0x8F7A` — do
sprawdzenia razem z `006D6F70`.

## Runda 11 — pełny mecz 990 i nowy próg w obiegu 0 (2026-11-06)

Uruchomiony pełny mecz od kickoffu dał odcinek
`gates-live-20261106-full-regulation`:

| Pole | Wartość |
|---|---|
| obiegi | **809** (807 zwykłych + przerwa + koniec) |
| zegar | **0 → 1015** |
| okresy | **495 / 990 / 0** |
| przerwa | obieg 414: 531 → 495, 495 → 990, status 4 |
| koniec | obieg 808: zegar 1015, okres 0, **status 2** |
| RNG pętli | **635 439** |
| RNG wywołującego | **110**, wszystkie `006DB2E8` (83 × p1, 27 × p2) |
| pierścień | 1618/1618 próbek |
| szerokości | 426, z czego 110 poniżej 300 (RNG formatera w 52 oknach; brak kontekstu fontu — bez liczenia znaków) |
| akcje 11 | 195/195 |
| przywrócone bajty | 6/6 |

Kolektor `--full-match` prowadzi serię przez status 4 do końcowego
statusu 2; weryfikator rozpoznaje format serii `0x33533247` (budżet
w nagłówku, pierścień w każdej próbce), a `prepare_loop_entry_replay`
przygotowuje 809 obiegów. Po tych zmianach `j` (55/55) i
`halftime-edge` są nadal zielone, `loop_live` przechodzi, `make check`
jest czysty.

**Wynik odtworzenia:** port **przechodzi obieg 0** — przy kickoffie
styl 2 bez rekordu menedżera trafia w neutralną grupę taktyk
(`loop_restart_neutral_flags` z `006C5D28`), bez konsultowania
poprzedniego stylu. Zgadza się 5 powrotów i **5013 losowań**; pierścień
kolejki 11/11 i display 53 okien (110 tokenów). Port zatrzymuje się
w **obiegu 5**; `006F7A32` zużywa `RNG(30)` (wynik 17),
`006CFCD0` wykonuje się z flagą 7 bez losowań, komentarz
`0x1FEC` i `RNG(7)` zgadzają się, selekcja `006CEB90` wybiera
aktora **7/0**, a `0x21E2`/`0x21E1` zgadzają się do 5019. Port
dochodzi do **`006F873D`**. `g2_full_match_complete=false`;
drugi, znany z odcinka `k`, to publikacja `006D26B0` i 99 losowań
(pierwsze `006D30B0`).

## Runda 12 — pierwszy obieg i kolejny próg (2026-11-06)

1. **`006C5ABF` przechodzi.** Gałąź neutralna jest już w
   `loop_restart_coach_gate`; warunek `previous>=3` blokował ją tylko
   dlatego, że stary styl w arenie startowej to `0xff`. Dla
   `style==2`, `manager==0`, `mode>=110` i `checkpoint==0` port stosuje
   `005B50D0(0x20000/0x800/0x2000)` i `005B5290(0x400000)` na
   20 slotach, tak jak `006C5D28`.
2. **Kolejka i display.** `check_loop_series_capture` przyjmuje teraz
   pochodny kontekst formatera (494 szablony z próbek szerokości i
   pierścieni kolejki, glify fontu 5 z odcinka `i`). Pierścień zgadza
   się 11/11, `--display-live` przechodzi 53 okna i 110 tokenów;
   brakuje tylko 4 rzędów szerokości z literami spoza mapy glifów.
3. **Taker i próg 006F873D.** Port zużywa `RNG(30)` w `006F7A32`
   (wynik 17), wykonuje `006CFCD0` z flagą 7, komentarz `0x1FEC`,
   wybiera aktora `7/0` (grupa takerów stałego fragmentu z
   `free_kick_takers`) i emituje `0x21E2`/`0x21E1` (5013–5018
   zgodne). Zatrzymuje się na `006F873D`; dalsza część po takerze
   jest następnym krokiem.

Następny krok: sportować `006CFCD0` i komentarz przyjęcia w obiegu 5,
potem ponowić `check_loop_series_capture.py gates-live-20261106-full-regulation`;
dopiero na końcu zostaje `006D26B0`.
[Raport](experiments/gates-live-20261106-full-regulation-gate-check.json)

## Runda 13 — po takerze brakuje 4 losowań tego samego obiegu (2026-11-06)

Po usunięciu granicy `006F873D` port dochodzi do powrotu obiegu 5, ale
stan RNG jest o **4 losowania krótszy** (kursor 36 819 vs 36 823).
Pierwsze brakujące miejsca oryginału:

| indeks | adres | zakres | gdzie |
|---:|---|---:|---|
| 5021 | `006B9BF2` | 2 | pętla `006B98C0`, okolice `006B9BEC` |
| 5022 | `006B9BFB` | 20 | pętla `006B98C0` |
| 5023 | `006C5821` | 50 | bramka trenera `006C54A0` |
| 5024 | `006C6397` | 10 | strategia po restarcie |

To nie jest już taker ani komentarz: port kończy akcję przyjęcia i wraca
z korzenia, a oryginał wykonuje jeszcze **kontynuację tego samego
obbiegu** (pętla przed zegarem + bramka trenera). Następny krok to
wpięcie tej kontynuacji po stanie 7, zamiast granicy `006F873D`.

Bez tego `odin_matched_rng` zatrzymuje się na 5019, a powrót obiegu 5
ma inny kursor RNG.

## Runda 14 — próba zawrócenia pętli po czasie akcji (2026-11-06)

Sprawdziłem najprostszą hipotezę: po `loop_post_time` w gałęzi
`a[0x8EB2]!=0 || a[0x1A8]!=0` port powinien wrócić do początku pętli
`006B98C0`, a nie kończyć korzeń. Próba `continue` (z warunkiem
`out.unit_advanced` i bez niego) **nie dodała brakujących losowań**:
port nadal kończy się na 5021 i kursorem 36 819, a oryginał ma
36 823. Zmiana została cofnięta, żeby nie ruszać ścieżki kontrolowanej.

Wniosek: brakujące `006B9BF2`/`006B9BFB` oraz `006C5821`/`006C6397`
nie leżą w `loop_post_time` ani w samym `loop_receive`; trzeba
przebudować **powrót z akcji do pętli** tak, aby po stanie 7 ten sam
korzeń wykonał jeszcze pre-clock i bramkę trenera. To większa zmiana
strukturalna niż zwykła granica; wymaga osobnego porównania z
korpusami kontrolowanymi.

## Runda 15 — akcja nie wraca przez górę `loop_prefix` (2026-11-06)

Debug góry `for {}` w `loop_prefix` (clock 9–13) pokazał tylko dwa
wejścia: clock 9 i 10, stan 0, `1A8=0`. Po akcji przyjęcia (stan 7)
**nie ma kolejnego wejścia** w to `for`, mimo `continue` po
`loop_post_time`. Czyli akcja nie jest wykonywana w tym player-loopie:
jest dispatchowana z `loop_dispatch`/`loop_receive` i wraca inną
ścieżką do `match_loop_step`.

Konsekwencja: zmiana `continue` w `loop_prefix` nie może dodać
`006B9BF2`/`006B9BFB`/`006C5821`/`006C6397`. Następny krok to
prześledzić powrót z dispatchera akcji do `match_loop_step` i dopiero
tam wpiąć ten sam obieg (pre-clock + bramka trenera). Wszystkie próby
z tej rundy cofnięte; stan wrócił do `006F873D`/5019.

## Runda 16 — `break` po czasie przyjęcia nadal nie dodaje losowań (2026-11-06)

Właściwa gałąź po odbiorze to nie góra `loop_prefix`, tylko
`006BA743`: po `loop_post_time(false)` port wracał z korzenia. Zamiana
`return out` na `break` z pętli graczy (wejście do zewnętrznej pętli)
**nadal nie dodała** `006B9BF2`/`006B9BFB`/`006C5821`/`006C6397`:
obserwacja zatrzymuje się na 5021, kursor 36 819 vs 36 823. Zmiana
cofnięta.

Wniosek: po `break` zewnętrzna pętla nie dochodzi do tych miejsc —
najprawdopodobniej kończy się wcześniej na granicy restartu/bramki
trenera. Następny krok: prześledzić zewnętrzną pętlę po `break` i
sprawdzić, który warunek restartu zwraca przed `006B9Bxx`.

## Runda 17 — `continue` z wnętrza pętli akcji odrzucony przez kompilator (2026-11-06)

Debug pokazał, że po odbiorze port wychodzi z pętli graczy przy
**clock=14, state=7** i kończy korzeń. Próba zawrócenia do
zewnętrznej pętli przez `continue` (z etykietą, `for true`, `for
running`) kończy się błędem Odina: `'continue' only allowed in
non-inline loops`. `break` z pętli graczy wraca do kodu kończącego
korzeń, a nie do góry pętli.

Wszystkie zmiany cofnięte; stan wrócił do `006F873D`/5019.
Następny krok to **rozbicie pętli akcji na procedurę zwracającą
„reenter”** (albo mały state machine) i wywołanie jej w pętli w
`match_loop_step`. To większy refactor niż dotychczasowe granice.

## Runda 18 — wariant `for _ in 0..<N` + flaga też odrzucony (2026-11-06)

Kolejna próba obejścia braku etykiet: zewnętrzna pętla jako
`for _ in 0..<1000000`, flaga `restart_same_unit`, `break` z pętli
graczy i `continue` po niej. Kompilator nadal zgłasza
`'continue' only allowed in non-inline loops` (minimalny przypadek
z `for _ in` + `continue` kompiluje się, więc problem jest w
strukturze tego konkretnego bloku). Zmiana cofnięta.

Wniosek bez zmian: trzeba wyciągnąć ciało pętli akcji do procedury
zwracającej „reenter” (albo state machine) i wywołać ją w pętli w
`match_loop_step`. To jedyna droga, która nie walczy z ograniczeniem
`continue` w tym bloku.

## Runda 19 — wrapper `for reenter` działa, ale przesuwa zegar (2026-11-06)

Owinąłem dotychczasową pętlę w `for reenter { ... }` i po czasie
przyjęcia ustawiłem `reenter=true; break`. To się kompiluje (bez
`continue`) i **wraca do góry pętli**, ale:

- zegar po powrocie to **20–21**, a oryginał kończy korzeń na **14**,
- RNG nadal zatrzymuje się na 5021 (kursor 36 819 vs 36 823),
- dodanie wczesnego `return` po restarcie (przed `clock_tick`) daje
  zegar 20, nie 14.

Czyli pre-clock/restart w tej kontynuacji **nie może** przechodzić
przez `loop_pre_event`/`loop_restart_prefix` w obecnej postaci — one
przesuwają zegar. Brakujące 4 losowania wymagają dedykowanej procedury
kontynuacji tego samego korzenia, bez `clock_tick`.

Zmiana cofnięta; stan wrócił do `006F873D`/5019. To potwierdza, że
problem jest architektoniczny: pętla `match_loop_step` miesza
„następny obieg” z „kontynuacją tego samego obiegu”.

## Podsumowanie blokady — kontynuacja tego samego korzenia (2026-11-06)

Po siedmiu rundach prób (`continue`, etykiety, `for-in`, `for
reenter`, `break`, wczesny `return`) jedyny wniosek jest stały:
`match_loop_step` nie potrafi wykonać kontynuacji tego samego
korzenia po odbiorze (stan 7) bez przejścia przez `clock_tick`.
Brakujące losowania `006B9BF2`/`006B9BFB` (pętla) i
`006C5821`/`006C6397` (bramka trenera) wymagają pre-clock/restart
**bez** przesuwania zegara; każde zawrócenie pętli albo jest
odrzucane przez Odina, albo daje zegar 20–21 zamiast 14.

To blokada architektoniczna, nie kolejna granica. Potrzebny jest
refactor wydzielający procedurę kontynuacji tego samego korzenia.
Dodatkowo po tym progu pozostaje ok. 800 obiegów i nieportowana
publikacja `006D26B0`/`006D1CC0` (99 RNG), więc domknięcie G2 w tej
sesji jest nierealne bez tego refaktoru i dalszych portów.

Stan dowodowy: `odin_matched_rng=5019`, `boundary=006F873D`,
`g2_full_match_complete=false`, pierścień 11/11, display 53 okna.

## Runda 20 — pierwszy krok refaktoru (2026-11-06)

Zamiast `continue` owinąłem pętlę `006B98C0` w `for reenter` i dodałem
flagę `post_reception` oraz parametr `continuation` do
`loop_restart_prefix`/`loop_restart_coach_gate` (pomija opóźnienie
stylu 3/4). Efekt:

- powrót do góry pętli działa bez `continue`,
- zegar po restarcie pozostaje **14** (wcześniej 20–21),
- ale carrier i RNG nadal się różnią: po przywróceniu `0xF582`
  kursor potrafi przeskoczyć do 36 838 vs 36 819, a pierwsza różnica
  RNG to nadal 5021.

Wniosek: sam restart prefix z pominiętym opóźnieniem to za mało —
potrzebna jest **dedykowana procedura kontynuacji** (pre-clock +
bramka trenera) bez bocznych skutków prefixu. Szkic refaktoru
zapisany w `build/refactor-continuation-wip.patch`; stan roboczy
wrócił do czystego `006F873D`/5019.

## Runda 21 — 006B9B to pre-event, nie brakujący port (2026-11-06)

Deasemblacja `006B9BEC` pokazuje, że dwa brakujące losowania
`006B9BF2` (zakres 2) i `006B9BFB` (zakres 20) to **pre-event**:
`RNG(2)` wybiera stronę, `RNG(20)` slot, potem kod liczy
`PLAYERS+(side*20+slot)*0x1BE`. Port `loop_pre_event` **już je
wykonuje** (te same dwa `r.bounded`), więc 5021/5022 nie są
brakującym portem — to różnica stanu/kolejności: portowy 5021
używa stanu o jeden kursor wcześniej (36 819 vs 36 823).

Pozostałe `006C5821` (50) i `006C6397` (10) to druga pętla bramki
trenera/strategia. Kontynuacja musi wykonać pre-event i tę pętlę
bez bocznych skutków prefixu (carrier), których oryginał tu nie ma.

Następny krok po zakończeniu pełnego core: wydrukować obserwowane
losowania 5018–5025 i sprawdzić kolejność `loop_post_time` →
`loop_pre_event` oraz drugą pętlę coach gate.

## Runda 22 — obserwowane losowania 5018–5025: brakuje jednego losowania przed pre-event (2026-11-06)

Diagnostyczny checker wydrukował portowe losowania:

| indeks | port | oryginał |
|---:|---|---|
| 5018 | zakres 30, kursor 36816 | `006D71B9` zakres 30 |
| 5019 | 10, 36817 | `006BA6B4` 10 |
| 5020 | 2, 36818 | `006BA6DB` 2 |
| 5021 | 2, **36819** | `006B9BF2` 2, **36823** |
| 5022 | 20, 36820 | `006B9BFB` 20 |
| 5023 | 110, 36821 | `006C5821` **50** |
| 5024 | 2, 36822 | `006C6397` **10** |
| 5025 | 20, 36823 | — |

Do 5020 włącznie port zgadza się co do stanu. Między 5020 a 5021
oryginał przesuwa kursor o **5 jednostek** (36818 → 36823), a port
o 1 (36818 → 36819). Czyli przed pre-eventem brakuje jednego
losowania/advance'u — nie jest to `006B9BF2`/`006B9BFB` (te port
już wykonuje), tylko efekt po drugim losowaniu `loop_post_time`.

Skutek: port wybiera innego zawodnika w pre-evencie i idzie w
`RNG(110)`/kolejne próby, a oryginał przechodzi do bramki trenera
(50/10). Następny krok: znaleźć ten jeden advance w ogonie
`006BA6DB`/`loop_post_time` (energy/condition po drugim losowaniu)
i dopiero potem wracać do coach gate.

Pełny core został anulowany, żeby nie mieszać raportu; uruchomię go
ponownie na finalnym stanie. Szkic refaktoru:
`build/refactor-continuation-wip.patch`.

## Runda 23 — różnica jest w zużyciu RNG przez `0090CFC0`, nie w pętli (2026-11-06)

Porównanie stanów z diagnostycznego checkera:

- port: 5020 → kursor 36818, po losowaniu 36819,
- oryginał: 5020 → kursor 36818, a 5021 (pre-event) startuje od **36823**.

Kod między `006BA6DB` a `006B9BF2` (ogon `loop_post_time` i powrót)
**nie woła RNG**. Skoro kursor oryginału przesuwa się o 5 jednostek
(20 bajtów), to samo wywołanie `0090CFC0` przy indeksie 36818 i
zakresie 2 zużyło **5 wpisów tabeli**, a portowe `bounded` zużywa 1
(`state.index += 1`). To nie brakujące losowanie w pętli, tylko
różnica modelu zużycia RNG w tym konkretnym wywołaniu.

Następny krok: odtworzyć zachowanie `0090CFC0` dla
`index=36818, bound=2` (prawdopodobnie dodatkowe przejścia/refill
tabeli) i dopiero potem wracać do pre-eventu i coach gate. To
mniejszy, testowalny cel niż cała kontynuacja.

Pełny core: do powtórzenia po finalnym stanie (poprzedni job
anulowany, żeby nie mieszać raportu). Szkic refaktoru:
`build/refactor-continuation-wip.patch`.

## Runda 24 — 4 jednostki kursora to ukryte losowania innego wątku (2026-11-06)

Oracle `0090CFC0` na dokładnie tym stanie (`crt=849783796`,
`index=36818`, `bound=2`, CW `0x27f`) daje:

```
przed: (849783796, 36818, 11252, 0)
po:    (849783796, 36819, 11252, 0)
```

Czyli samo wywołanie zużywa **1** wpis, nie 5. Skok kursora
36818 → 36823 między 5020 a 5021 to **4 dodatkowe losowania**, których
nie ma w śladzie. Tracer `trace_loop_entry.c` obsługuje RNG tylko dla
wątku `tid` (820); wywołania `0090CFC0` z drugiego wątku (496) trafiają
w breakpoint, ale nie są zapisywane — stan RNG nadal się przesuwa.
To wyjaśnia stały brak 4 jednostek i dlaczego port nie może dogonić
stanu niezależnie od pętli.

Wniosek: to nie brakujący efekt pętli/refaktoru, tylko **niepełny
pomiar RNG**. Następny krok: rozszerzyć tracer o zapis wywołań RNG z
innych wątków (tid, site, stan) i albo je jawnie odtwarzać, albo
zablokować ich wpływ na ślad; potem ponowić capture. Dopiero to pozwoli
uczciwie porównać 5021+.

Pełny core: do powtórzenia po finalnym stanie. Szkic refaktoru pętli
zostaje w `build/refactor-continuation-wip.patch` jako osobny wątek.

## Runda 25 — plan rozliczenia `foreign_rng` (2026-11-06)

Tracer zapisuje teraz `foreign_rng` (tid, site, bound, stan), ale stary
ślad `full-regulation` ich nie ma — potrzebny nowy capture.

Plan rozliczenia po capture:

1. W śladzie rozdzielić `rng` (wątek główny) i `foreign_rng` (inne
   wątki); dla każdego `foreign_rng` zapisać liczbę wcześniejszych
   `rng` — to pozycja wstawienia.
2. Rozszerzyć format serii/korpusu o sekcję „external draws”: po
   `n`-tym losowaniu głównym port wykonuje wskazane losowania
   zewnętrzne (tylko przesunięcie stanu, jeśli wynik nie jest
   używany przez logikę meczu).
3. Sprawdzić, czy wyniki `foreign_rng` są w ogóle czytane przez
   wątek główny; jeśli nie — wystarczy advance stanu, jeśli tak —
   trzeba je odtworzyć jako realne losowania.
4. Dopiero potem porównywać 5021+ i coach gate.

Bez nowego meczu (start od kickoffu) tego nie zweryfikujemy; stary
ślad ma tylko stan po ukrytych losowaniach.
