# TODO wykonawcze — od klocków do pierwszego meczu

## Stan na 2026-11-07

Odcinek `h` daje 69 kolejnych zgodnych obiegów i 53 963 uporządkowane
losowania. G3 jest zamknięta dla komendy 11. Okno pięciu minut G2
jest potwierdzone w `j`, a stan po wznowieniu w `halftime-edge`.
Do odbioru T10 pozostaje ciągły przebieg 990 jednostek.
[Pomiar live G2/G3](LOOP-LIVE-G2-G3-2026-11-05.md)

| Zadanie | Stan |
|---|---|
| T8 | porównanie port↔live istnieje dla odcinków `gates-live-*`, domknięcie według D5 |
| T9 | 55/55 obiegów live, pełna arena 1 MiB, 42 364 losowania, 110/110 próbek pierścienia |
| T10 | przerwa i pierwszy obieg po wznowieniu zgodne w `halftime-edge`, pełny przebieg 990 jednostek otwarty |
| T11 | dispatcher w głównej ścieżce, bez obejścia |
| T12 | komenda 11 z wynikiem, posiadaniem i następną akcją |
| T13 | 20/20 łańcuchów komendy 11 w jednym przebiegu bez resetu |

## Wspólne wejście i dalsza kolejka — 2026-10-26

[Integracja i dowody](LOOP-LIVE-2026-10-26.md): pełne powiązania i `006BC030`
sprawdzone live (**419 RNG, 0 różnic**). To samo utrwalone wejście kontynuuje
w prywatnym x86 przez reakcje, pozycjonowanie, sąsiada 4/12 i kolejnych
zawodników: **433 RNG, 0 różnic**, granica `006CFEBB`.
Nowe pomiary drugiej połowy: **396/379 RNG**, 21 aktywnych zawodników;
naprawiony indeks statystyk timera 990. Wszystkie 13 profili x86 po 36
przebiegów bez różnic. Podłączone pierwsze recovery do `006CFFBE` sprawdzone
na **jawnie syntetycznym złożeniu** dwóch pomiarów: 433 RNG, sześć lokalnych
wyników x86, zero różnic i 6/6 wykrytych mutacji lokalnych wartości.
Punkt 2 ma utrwalone wejścia i replay. Punkty 3–4 nadal częściowe: brak
kompletnego ticka i 55 ukończonych jednostek; G2/G3 otwarte. Następne:
pojedyncze wejście live aktywujące recovery oraz `00714D40`/reszta kierunku.
Pełna przebudowa regresji: **163/163 PASS**: [raport](experiments/regression-loop-integrated-2026-10-26.json).


Aktualizacja: 2026-11-05. Podstawa: drzewo robocze po pomiarze live
(bez commitów od `a3d8916`). Powiązane: [ocena bram](GATE-ASSESSMENT-2026-10-26.md),
[pomiar live](LOOP-LIVE-G2-G3-2026-11-05.md), [plan](PLAN.md).

**Poprawki po audycie:** [regresje](REGRESSION-FIXES-2026-10-26.md)
138/138 core, bieżący case 63 zielony; [port/live](PORT-LIVE-2026-10-26.md)
4 wywołania, 135 RNG, 0 różnic. T8 nadal deferred: brak ciągłej minuty.

**T9 po kolejnej integracji:** [rzeczywisty prefiks](functions/match-loop-prefix.md),
36 oryginalnych przypadków, 1 MiB i PRNG bez różnic; core 139/139 po
przebudowie. `units55` nie omija już granic. Pozostaje `006F4C62`
w normalnej ścieżce i `006B9BEC` na migawce decyzji; G2 otwarta.

**Weryfikacja 2026-10-26:** [nowy audyt](AUDIT-2026-10-26.md) wskazuje
niespójne pokrycie pętli (pełny graf: 51 callees), czerwony `tactic-lookup`
poza core oraz kontynuowanie próby 55 jednostek po `006CFE10`.
T10 ma otwarte DoD mimo gotowej kontroli okresów. G1 zachowuje wyjątek T8
deferred; G2–G5 pozostają otwarte. Starsze liczniki w dzienniku są historyczne.

Ten dokument **nie zastępuje** `STAGE-5-TODO.md` (96 otwartych pozycji).
Jest listą 17 zadań, które prowadzą do M10 w kolejności zależności.
Reszta otwartych pozycji trafia do backlogu i **nie jest robiona** przed
bramką G3 — chyba że konkretna bramka jest przez nią zablokowana.

Zasada nadrzędna: **każde zadanie kończy się artefaktem, nie kolejnym
raportem z 100 tys. przypadków.** Artefakt = kod + ślad + raport + wpis
w `STATUS.md`.

**Jeśli masz jedną sesję:** zrób T1. **Jeśli masz tydzień:** T1–T3 i pierwsze
11 jednostek z T7. **Jeśli masz miesiąc:** domknij G0 i G1 — dopiero wtedy
wiadomo, ile realnie kosztuje reszta.

### Skrót — 17 zadań

| # | Zadanie | Brama | Rozmiar | Zależy |
|---|---|---|---|---|
| T1 | Czerwony `decision-follow case=63` | G0 | M | — |
| T2 | Runner regresji i manifest | G0 | M | T1 |
| T3 | Ghidra: dekompilator + nazwy | G0 | M | — |
| T4 | Triage zakresu i `STATUS.md` | G0 | S | — |
| T5 | Ślad `match-trace-v1` + comparator | G1 | M | T4 |
| T6 | Minimalny stan meczu bez GUI | G1 | L | T5 |
| T7 | Szkielet pętli i 11 jednostek | G1 | M | T6 |
| T8 | Live 1 minuta i porównanie | G1 | M | T7 |
| T9 | Pętla `006B98C0` (5 min) | G2 | L | T7/T8 |
| T10 | Okresy `006BD930` | G2 | M | T9 |
| T11 | Dispatcher `007109F0` + selekcja | G2 | L | T9 |
| T12 | `006CD770` + pierwsza klasa wyniku | G3 | L | T11 |
| T13 | Posiadanie, kolejka, 5 min ciągłe | G3 | M/L | T12 |
| T14 | Wznowienia i przepisy (M6) | G4 | L | T13 |
| T15 | Stan zawodnika w pętli (M7) | G4 | M/L | T13 |
| T16 | Koniec meczu (M8), 990 jednostek | G4 | M | T14/T15 |
| T17 | Dwa pełne mecze (M10) | G5 | L | T16 |

---

## 0. Zasady prowadzenia

1. **Jedno zadanie w toku.** Następne zaczyna się po spełnieniu DoD
   poprzedniego, chyba że jest jawnie oznaczone jako równoległe (tor A).
2. **Nieudany przebieg też jest artefaktem.** Każdy czerwony test zapisuje
   seed, hash korpusu, pierwszy różniący się wiersz i komendę odtworzenia.
   Brak raportu z porażki jest błędem procesu, nie „brakiem wyniku”.
3. **Stub nie kłamie.** Nieportowana gałąź zwraca `Unported{address}`,
   zatrzymuje ślad i trafia do raportu. Nie wolno jej kontynuować
   wymyślonym wynikiem ani zerem.
4. **Scenariusz rządzi zakresem.** Portujemy to, co osiąga scenariusz
   referencyjny, nie cały graf „na zapas”. Każda pominięta gałąź jest
   jawnie wypisana.
5. **Procent tylko przy bramkach.** Nie podnosimy oceny etapu po commicie
   ani po korpusie helpera; przeliczamy ją po przejściu bramki G1–G5.

### Decyzje do potwierdzenia przez właściciela projektu

| # | Decyzja | Rekomendacja |
|---|---|---|
| D1 | Czy dopuszczamy pionowy przekrój ze stubami? | **Tak**, pod zasadą 3. Bez tego nie zmierzymy kosztu integracji. |
| D2 | Czy zamrażamy zakres poboczny do G3? | **Tak**: pule 419840, lokalizacja/GUI, active81 live, rzadkie aliasy. |
| D3 | Czy Ghidra ma być źródłem prawdy? | **Tak**: nazwy, komentarze i tagi dla portowanych funkcji, eksport w repo. |
| D4 | Czy live jest główną walidacją? | **Nie**: live = okresowa kontrola (1 min), główna walidacja = oracle + ślad. |
| D5 | Czy T8 uznajemy za domknięte na podstawie odcinków `gates-live-*` (wspólny odczyt startowy, 40/55 obiegów, 31 801 RNG)? | **Tak warunkowo**: domknąć T8 przy odbiorze G2, gdy obiegi 41–55 będą zgodne; do tego czasu zostaje „deferred”. |

### Wspólna definicja ukończenia (DoD) każdego zadania

- [ ] kod w `src/sim/match` (lub wskazanym pakiecie), bez raylib i bez GUI;
- [ ] `odin check` wszystkich pakietów zielony;
- [ ] nowy checker/oracle albo rozszerzenie istniejącego — z liczbą przypadków,
      RNG i jawną listą niepokrytych gałęzi;
- [ ] raport w `research/experiments/` (także dla przebiegu nieudanego);
- [ ] wpis w `research/STATUS.md` (zakres, wynik, następny krok);
- [ ] brak nowych zależności pobocznych (pule, GUI, lokalizacja).

### Rozmiary

`S` = 1 sesja (~2–3 h), `M` = 2–4 sesje, `L` = 1–2 tygodnie.
To **rozmiar względny**, nie deklaracja terminu.

---

## 1. Bramki i kolejność

| Brama | Zadania | Warunek przejścia | KPI po bramce |
|---|---|---|---|
| **G0** — warsztat | T1–T4 | **domknięta 2026-10-25** | 21/21 core; 50/50 nazw; 1 known-red; runner + hook |
| **G1** — 1 minuta | T5–T8 | **domknięta: T5–T7 gotowe, T8 deferred** | ślad + stan + 1 krok/granica; live odroczone |
| **G2** — 5 minut | T9–T11 | pętla, okresy i dispatcher bez stubów sterowania | 55 jednostek; 0 „controlled suffix” |
| **G3** — wynik akcji | T12–T13 | zamknięta dla komendy 11 | 20/20 łańcuchów w `h`; granica `006E1090` po ostatnim łańcuchu |
| **G4** — pełny mecz | T14–T16 | wznowienia, przepisy, stan zawodników, koniec meczu | 990 jednostek; wynik i statystyki |
| **G5** — M10 | T17 | dwa pełne mecze, dwa ślady, wyjaśnione rozbieżności | 2×990 jednostek |

Równoległe tory: **A (T1–T4)** może iść przed/podczas **B (T5–T8)**.
Od T9 tor jest serialny. T3 i T4 nie blokują T5.

---

## 2. Tor A — warsztat (G0)

### T1. Czerwony `decision-follow case=63` i porządek w drzewie
**Brama:** G0 · **Zależy:** — · **Rozmiar:** M · **Stan:** [x] — domknięte jako `known-red`

Po co: obecny stan nie odtwarza ostatniego raportu; nie wiadomo, czy to
regresja portu, czy dryf fixture. Bez tego każda dalsza zmiana jest
nieufna.

Kroki:
- [x] Zapisać stan: `git status --porcelain=v1 > build/git-status-2026-10-25.txt`;
      sklasyfikować 5 zmodyfikowanych i 47 nieśledzonych plików.
- [x] Odtworzyć przebieg: seed 0 i seed 1 dają `f1781702…`/0 różnic;
      `CM_FOLLOW_COVER=1` daje `36a5f11c…`/0 różnic. Zachowany korpus
      `ee5a7e9b…` nie odtwarza się z bieżącego runnera.
- [x] Zachować pełny korpus (466 MB) + checker + instrumentowany wariant
      w `build/evidence-g0/`; redukcja do 64 wierszy nie była potrzebna do
      diagnozy (case 63 odtwarza się deterministycznie).
- [x] Zbadać przyczynę: 006CFE10→…→`action_post_direction:102` ustawia
      `outgoing_argc=9` dla `0x70ef39`, a `decision_execution_follow` nie
      czyści go, gdy apply/carrier nie zostały wywołane. Oryginał oczekuje 0.
      To realna rozbieżność na zachowanym wejściu, nie błąd formatu.
- [x] Zdecydować: `known-red` (bez fałszywej poprawki). Raport:
      `research/experiments/decision-follow-case63-failure.json`; wpis
      w `tools/audit/checks.json` z `known_red: true`.
- [x] Pociąć zmianę na logiczne commity (G0/tooling, raport, dokumentacja).

DoD:
- [x] `case=63` jawnie `known-red` z zachowanym repro;
- [x] raport istnieje także dla przebiegu nieudanego;
- [x] `git status` po commitach bez nieopisanych plików;
- [x] hash EXE `0c78e7da…` i zapisu `f24ab61a…` bez zmian.

### T2. Runner regresji, manifest i pre-commit
**Brama:** G0 · **Zależy:** T1 (miękko) · **Rozmiar:** M · **Stan:** [x] — 21 core + 1 slow + 1 known-red

Po co: 327 checkerów nie ma jednego uruchomienia; regresje są niewidoczne,
a raporty powstają tylko po sukcesie.

Kroki:
- [x] `tools/audit/checks.json`: 21 pozycji „core” + 1 „slow” + 1 „known-red”;
      `id`, checker, korpus, tabela, oczekiwany wzorzec, raport, `known_red`.
- [x] `tools/audit/run_checks.py`: przebudowa z `tools/check_*`, timeout,
      stdout/stderr, raport `regression-<data>.json`, exit≠0 przy
      nieoczekiwanym. `decision_execution_post_helpers` dostał brakujący
      `fixture.odin`; jego build >5 min → profil `slow`.
- [x] Tryby `--profile core|slow|known-red|all`, `--list`, `--only <id>`,
      `--no-build`, `--hash`; brak automatycznego „poprawiania” oczekiwań.
- [x] `make audit`, `make check`, `make install-hooks`; hook
      `tools/audit/hooks/pre-commit`: `odin check` + core.
- [x] Test odporności: podmieniony bajt w `pitch-distance` →
      `geometry mismatch mode=2 x=8 y=11 tx=6 ty=11`, exit 3.

DoD:
- [x] jedna komenda daje deterministyczny wynik;
- [x] 21/21 core zielone; `known-red` osobno z linkiem;
- [x] raport zawiera per-check status, czas, hash korpusu i komendę;
- [x] podmieniony korpus jest wykryty jako różnica.

### T3. Ghidra jako baza wiedzy, nie tylko disassembler
**Brama:** G0 · **Zależy:** — · **Rozmiar:** M · **Stan:** [x] — 50/50 nazw, fallback headless

Po co: 9 286 funkcji, **0 nazwanych funkcji silnika**, 0 tagów; cała wiedza
jest w 175 Markdownach. Dekompilator MCP był zawieszony; fallback opisany
w [tools/ghidra/README.md](../tools/ghidra/README.md).

Kroki:
- [x] Spróbować naprawić dekompilator: kill procesu `decompile`, zapis,
      close/open programu — **bez efektu**. Standardem jest headless 12.2
      read-only; MCP służy do disassembly, nazw, tagów i xrefs.
- [x] Archiwum projektu: `build/ghidra-cm-pre-g0.gar` (103 MB); obecne
      annotacje w `research/ghidra_*.json` zachowane.
- [x] Konwencja `cm_<obszar>_<rola>`; przy adresach współdzielonych przez
      kilka plików nazwa ma sufiks adresu. Tagi `ported`, `stage5`.
- [x] 50/50 funkcji z `src/` ma nazwę i plate comment; 0 kolizji;
      50/50 ma tagi; 23 z 50 mają link do dedykowanego kontraktu.
- [x] `tools/ghidra/apply_annotations.py` + plan
      `research/ghidra-engine-annotations.json`; wynik
      `research/experiments/g0-ghidra-annotations-result.json`.
- [x] `find_functions?name_pattern=cm_` → 50 funkcji.

DoD:
- [x] 50 funkcji silnika ma nazwę i tag; 0 kolizji;
- [x] dekompilacja GUI nie działa, ale fallback headless jest opisany i użyty;
- [x] annotacje są w repo i odtwarzalne skryptem;
- [x] gra i oryginalny EXE nietknięte (hash `0c78e7da…`).

### T4. Triage zakresu i `STATUS.md`
**Brama:** G0 · **Zależy:** — · **Rozmiar:** S · **Stan:** [x]

Po co: 96 otwartych pozycji miesza critical path z pobocznymi; brak jednej
strony stanu.

Kroki:
- [x] `research/CRITICAL-PATH.md` (15 pozycji C0–C15) i
      `research/BACKLOG-STAGE5.md` (grupy B1–B6, zasada powrotu).
- [x] `research/STATUS.md`: bramki, regresje, pokrycie, Ghidra, live,
      znana czerwień, następne zadania.
- [x] W nagłówku `STAGE-5-TODO.md` link do tego TODO i do `STATUS.md`.
- [x] Backlog zamrożony: data 2026-10-25, warunek odmrożenia G3.

DoD:
- [x] critical path na jednej stronie, każda pozycja ma zadanie T#;
- [x] backlog ma jawne kryterium powrotu;
- [x] `STATUS.md` aktualizowany ręcznie w 5 min (na razie).

---

## 3. Tor B — pionowy przekrój (G1)

### T5. Format śladu v1 i comparator pierwszej różnicy
**Brama:** G1 · **Zależy:** T4 · **Rozmiar:** M · **Stan:** [x]

Po co: bez wspólnego formatu każde porównanie jest ad-hoc; M1 i M10
wymagają tego samego mechanizmu.

Kroki:
- [x] `research/structures/match-trace-v1.md`: nagłówek
      (`format`, `exe_sha256`, `scenario_sha256`, `seed`, `initial_rng`,
      `start_clock`) i wiersze JSONL:
      `seq, unit, minute, period, kind, actor, action, event,
      rng, delta, unported`.
- [x] Biała lista pól `state_delta` **wyłącznie z istniejących kontraktów**
      (zegar `+8ED0/+8ED2/+8ED4`, wynik, posiadanie `+F582`, pozycje
      `+102/+103`, ogon kolejki); brak zgadywanych pól.
- [x] `tools/trace/compare_trace.py`: pierwsza różnica
      `(seq, unit, kind, field)`, tryby `--strict` (domyślny) i
      `--until-first-unported`, kody 0/2/3.
- [x] Self-test: dwie identyczne ślady = 0; mutacje zegara, wyniku,
      posiadania, RNG, kolejności zdarzeń i flagi `unported` wykryte
      dokładnie w zmienionym wierszu.

DoD:
- [x] dokument ma przykład nagłówka i 3 wierszy;
- [x] comparator wykrywa 6/6 klas mutacji;
- [x] ślad jest czytelny bez Ghidry (nazwy pól z kontraktów).

### T6. Minimalny stan meczu bez GUI (M2)
**Brama:** G1 · **Zależy:** T5 (miękko) · **Rozmiar:** L · **Stan:** [x] w wariancie migawki decyzyjnej

Po co: są adaptery i migawki, ale nie ma programu, który z tych samych
wejść tworzy stan meczu.

Kroki:
- [x] Nowy pakiet `src/sim/match`: `state.odin`, `scenario.odin`,
      `loop.odin`; zero raylib.
- [x] Adapter z zapisanej migawki decyzyjnej (nie przed Kick Off):
      udało się użyć tylko 1 MiB areny z case 20; jawnie oznaczono to jako
      adapter migawki, nie port tworzenia meczu. Brak areny przed Kick Off
      jest luką T8, nie ukrytym założeniem.
- [x] `Match_Init_Report`: 40/22/216/2/96, `missing=0`, błędny wskaźnik =
      błąd, nie zero.
- [x] `tests/fixtures/match-snapshot-v1.json` + generator
      `tools/match_fixture/extract.py`; binarium w `build/` (poza git).
- [x] `tools/run_match_state`: digest `0x711c178d…` identyczny w dwóch
      wczytaniach.

DoD:
- [x] stan powstaje z fixture bez GUI;
- [x] digest stabilny między uruchomieniami;
- [x] raport pokrycia pól: `missing=0`; brak areny przed Kick Off jawnie
      odnotowany;
- [x] `odin check` zielony, brak nowych zależności.

### T7. Szkielet pętli i 11 jednostek (1 minuta)
**Brama:** G1 · **Zależy:** T6 · **Rozmiar:** M · **Stan:** [x] w wariancie „jawna granica”

Po co: pierwszy przebieg, który łączy stan → pętlę → decyzję → akcję.
Ma się zatrzymać na pierwszej nieportowanej gałęzi, nie ją udawać.

Kroki:
- [x] `src/sim/match/loop.odin`: `Match_Step_Result` z `boundary/reason`;
      budżet jednostek, licznik zdarzeń, hook na ślad.
- [x] Podłączono realne `decision_choice_step` (007110BB → 006C6A30);
      action execution = jawna granica `006CFE10`.
- [x] `tools/run_match_slice <fixture> <table> <trace> <report>`.
- [x] Ślad: 1 jednostka, potem stop na pierwszej granicy `006CFE10`;
      11 jednostek zablokowane przez brak pętli `006B98C0`.
- [x] Raport `experiments/g1-slice-result.json`: jednostka, decyzja,
      56 losowań, RNG, granica, hash.

DoD:
- [x] program uruchamia się z fixture i kończy kodem 0 z jawną granicą;
- [x] ślad przechodzi walidację comparatora (4 wiersze, 6/6 mutacji);
- [x] raport nie zawiera „kontynuacji” po nieportowanej gałęzi;
- [x] granica `006CFE10` i powód są wypisane.

### T8. Live 1 minuta i pierwsze porównanie
**Brama:** G1 · **Zależy:** T7 · **Rozmiar:** M · **Stan:** [ ] — **deferred**; porównanie port↔live istnieje dla odcinków `gates-live-*` (40/55 obiegów, 31 801 RNG), domknięcie = D5

Po co: bez śladu live porównujemy port z samym sobą.

**Stan (2026-10-26):** uprawnienia macOS działają i mecze **wystartowały**:
FC Bayern 0-0 Man Utd i HSV 1-1 Man Utd
([raport](experiments/g1-live-bayern-2026-10-25.json),
[raport](experiments/g1-live-hsv-2026-10-25.json)). Z żywej pamięci nagrano
11 kolejnych jednostek 363–373 (klatka 33'), z RNG, wynikiem, posiadaniem
i pozycjami. Porównanie z portem jest **partial**: inny scenariusz, a port
zatrzymuje się na `006CFE10`
([g1-compare](experiments/g1-compare-2026-10-25.json)). To `deferred`,
nie zamknięte.

**Stan 2026-11-05:** odcinki `gates-live-20261105c/g` startują z fizycznego
odczytu tego samego odcinka, więc wspólny stan startowy istnieje. Odin zgadza
się przez 40 obiegów i 31 801 losowań; pierwsza różnica jest po obiegu 40,
na pięciu losowaniach wywołującego (`006DB2E8`, kursor 8504 vs 8508).
DoD „RNG i zegar co jednostkę” jest spełniony dla 40 obiegów, nie dla 55.

Kroki:
- [x] Rozszerzyć runtime probe o zapis 11 jednostek: zegar, zdarzenia, RNG,
      wynik, posiadanie, pozycje; JSONL w formacie v1.
      ([g1-live-memory-11units-2026-10-25.jsonl](experiments/g1-live-memory-11units-2026-10-25.jsonl), jednostki 363–373)
- [x] Uruchomić świeży mecz (ta sama migawka/taktyki), nagrać 1 minutę.
      (11 kolejnych jednostek = 1 minuta zegara, klatka 33')
- [x] Porównać z `run_match_slice`; zapisać pierwszy rozjazd.
      ([g1-compare-2026-10-25.json](experiments/g1-compare-2026-10-25.json) — rozjazd
      `unit/scenario`, port staje na `006CFE10`)
- [x] Jeśli wystąpi crash (jak `0x0090C510`): zapisać parametry wyjątku,
      rejestry, ochronę strony i **nie kontynuować** do czasu wyjaśnienia.
      ([direction-coverage-live-crash.json](experiments/direction-coverage-live-crash.json))
- [x] Raport: [g1-compare-2026-10-25.json](experiments/g1-compare-2026-10-25.json)
      (nazwa inna niż planowana, `slice-1min-compare.json` nie powstał).

DoD:
- [x] pierwszy rozjazd wskazany (adres/zdarzenie/pole) albo port zatrzymuje
      się wcześniej na jawnej granicy. (scenariusz; port staje na `006CFE10`)
- [ ] RNG i zegar porównane co jednostkę. (live RNG/clock jest, brak
      porównania port↔live)
- [x] hash EXE i zapisu bez zmian.
- [x] wniosek: która gałąź jest następna do portu (wejście do T9) —
      `006CFE10`/akcja, potem pętla.

---

## 4. Tor C — pętla i dispatcher (G2)

### T9. Pętla `006B98C0` — sterowanie, kolejki, zegar (5 minut)
**Brama:** G2 · **Zależy:** T7/T8 · **Rozmiar:** L · **Stan:** [x] 69 zgodnych obiegów i 139/139 próbek pierścienia w odcinku `h`; pełna arena pozostaje do porównania

Po co: 50 bezpośrednich callees, tylko 9 w `src/`. To jest brakująca góra
łańcucha.

Kroki:
- [x] Inwentarz: [match-loop-inventory.md](functions/match-loop-inventory.md)
      — 50 callees z rozmiarami i statusem (port/partial/granica/brak).
- [ ] Port sterowania: `+8ED0/+8ED2/+8ED4`, kolejki aktywnych zawodników,
      gałąź `006BD930`, warunki zdarzeń `006F6C00`/`006C9CD0`.
      **Częściowo (2026-11-05):** zegar (`clock.odin`, 6/6), kolejki
      (`active_queue` 7/7, `queue_walk` 7/7), `006BD930` (25/25) oraz
      `006F6C00` (`loop_receive`). W `006C9CD0` (`loop_unclaimed`)
      działają puste redukcje oraz przejęcie piłki przez jednego
      wybranego zawodnika w odcinku `j`.
- [ ] Stuby tylko dla zdarzeń/helperów pobocznych; każdy `Unported`.
- [x] Oracle/ślad live 5 min. [Odcinek `j`](experiments/gates-live-20261106j-gate-check.json)
      daje 55/55 obiegów, 42 364 uporządkowane losowania, 110/110 próbek
      pierścienia, 6/6 losowań formatera i pełną arenę po normalizacji.
- [x] Raport pokrycia callees pętli: [loop-coverage-2026-10-26.json](experiments/loop-coverage-2026-10-26.json)
      — **25/50 (50%)**; próg ≥60% nieosiągnięty.

DoD:
- [x] 55 jednostek (5 min) bez nieportowanej gałęzi **sterowania**.
      **2026-11-05:** 55/55 obiegów bez granicy, zegar 72, 43 648 RNG, arena
      1 MiB — [LOOP-55](LOOP-55-2026-11-05.md). Wcześniejsza próba z 2026-10-26
      zatrzymywała każdą jednostkę na `006CFE10`.
- [x] zegar i pierścień komentarzy zgodne z live w 69 kolejnych obiegach;
- [ ] każdy stub ma adres, powód i wpis w raporcie.

### T10. Przejścia okresów `006BD930`
**Brama:** G2 · **Zależy:** T9 · **Rozmiar:** M · **Stan:** [ ] — wpięta przerwa i skutki regulaminowego końca do `006D26B0`; wznowienie zgodne w krótkim pomiarze, pełny pomiar 990 jednostek gotowy (809 obiegów, status 2), port odtwarza 176 pełnych obiegów i 139 199 RNG do `006EECB0` (2026-11-07)

Po co: bez przerwy i drugiej połowy nie ma pełnego meczu; dotąd
zaobserwowano dwa przejścia.

**2026-11-07, dalsza integracja:** `006EECB0` podłączone po zmianie `+17`
dla wejścia z pełnym kontekstem. Adapter: 264 wywołania, 121 440 porównań
bajtów z x86, zero różnic; obca arena i zmiana tożsamości są odrzucane.
Stary korpus nie ma tego kontekstu i nadal kończy się na 176 obiegach.
Nowy korpus przechodzi te gałęzie i ma zgodny przedrostek 55 obiegów /
44 000 RNG / 110 próbek pierścienia i stanu; pozostała różnica jest na
`00711EFC` w obiegu 55 (5386 wobec 5322). [Dowody](LOOP-REFRESH-INTEGRATION-2026-11-07.md).

Kroki:
- [x] Port wszystkich gałęzi osiągalnych w 90 min: wznowienie, przerwa,
      koniec regulaminowy; dogrywka/karne za flagą, jeśli scenariusz ją włączy.
      (`period.odin`, `check_period` 25/25, 2026-10-26)
- [x] Stałe 495/990/1155/1320, porównania ze znakiem, semantyka pauzy.
- [ ] Porównanie obu połówek w jednym przebiegu. Przerwa i pierwszy
      obieg po wznowieniu przeszły w osobnym odcinku `halftime-edge`.
- [x] Raport: [g2-period-result.json](experiments/g2-period-result.json),
      [period-reset-result.json](experiments/period-reset-result.json),
      [team-stats-result.json](experiments/team-stats-result.json).

DoD:
- [ ] przerwa i wznowienie działają w przebiegu 990 jednostek;
      (obsługiwana ścieżka przerwy wykonuje efekty w `match_loop_step`)
      **2026-11-06:** pomiar `full-regulation` ma 809 obiegów i status 2,
      port przechodzi obieg 0 i dochodzi do obiegu 5 (`006F873D`) po 5019 RNG.
- [x] brak nieportowanej gałęzi okresu w scenariuszu;
- [x] stan po wznowieniu zgodny z live w odcinku `halftime-edge`
      (końcowa arena 1 MiB i rejestr zdarzeń).

**Stan 2026-11-05:** przerwa jest w śladzie live — zegar 539 → 495, okres
495 → 990, `AL=4`, wynik 0–2 (odcinek `d`, 127 powrotów). Skutki okresu
i przebieg 990 jednostek nadal nieporównane. Sterowanie przerwą
porównano z 77 wywołaniami `006BD930` z pomiaru `period-half-01`.
Bieżące odtworzenie `d` zatrzymuje się przed przerwą w `006D0980`,
po jednym pełnym obiegu i 1 378 zgodnych losowaniach. Wariant
kierunku wybiera zdarzenie dodatnie, dla którego w archiwum `d`
brakuje rejestru. [Raport `d`](experiments/gates-live-20261105d-gate-check.json)

**Pomiar 2026-11-06:** `--through-half-time` zapisał 44 obiegi
i migawki z rejestrem zdarzeń. Oryginał przeszedł z zegara 533 do 495
(status 4) i z 495 do 496 po wznowieniu (status 1). Port zgadza się
przez trzy obiegi i 2 097 losowań. Następna granica to dane klubowe
dla `006C668E`; odczyt dodano do trybu pomiaru.
[Raport dłuższego odcinka](experiments/gates-live-20261106-halftime-retry-gate-check.json)

**Pomiar `halftime-edge`:** 2/2 obiegi, status 4 przed wznowieniem,
927/927 losowań, 4/4 próbki pierścienia, pełna arena i rejestr zdarzeń
po wznowieniu. Identyfikatory klubów powiązanych oraz kontekst formatera
pochodzą z późniejszych, podwójnych odczytów tego samego procesu.
[Raport krótkiego odcinka](experiments/gates-live-20261106-halftime-edge-gate-check.json)

**Pomiar pełnego meczu (2026-11-06):** `full-regulation` — 809 obiegów
od zegara 0 do 1015, przerwa w obiegu 414 (531 → 495, 495 → 990,
status 4), koniec w obiegu 808 (status 2, okres 0). Zgadza się
635 439 losowań pętli, 110 losowań formatera, 1618/1618 próbek
pierścienia, 426 szerokości (RNG formatera w 52 oknach, bez liczenia
znaków — brak kontekstu fontu) i 195/195 akcji komendy 11. Weryfikator
przyjmuje format serii `0x33533247` z budżetem w nagłówku, a replay
przygotowuje 809 obiegów. **Port przechodzi obieg 0** (neutralna
taktyka po restarcie) i **dochodzi do obiegu 5** (`006F873D`) po 5019 RNG; pierścień 11/11, display 53 okna, więc
`g2_full_match_complete=false`. Drugi brak to publikacja `006D26B0`
(99 RNG). [Raport](experiments/gates-live-20261106-full-regulation-gate-check.json)

### T11. Dispatcher `007109F0` i selekcja `007103E0` — bez „controlled suffix”
**Brama:** G2 · **Zależy:** T9 · **Rozmiar:** L · **Stan:** [x] 69 kolejnych obiegów live bez obejścia i 53 963 uporządkowane losowania.

Po co: dispatcher ma 59 miejsc RNG i 20 callees; 80% callees istnieje, ale
sam nie jest portem. To wąskie gardło integracji.

Kroki:
- [x] Port wszystkich wczesnych wyjść `007109F0` i brakujących callees:
      `006C2BE0`, `006CB700` (`count_ahead`), `006FA250`, `00715F50`
      (wszystkie z checkerami, 2026-10-26); `006BBA80` dodatkowo.
- [ ] Port brakujących callees `007103E0`: `006BCE20`, `00713FC0`, `00714D40`.
- [ ] Usunąć z `run_match_slice` obejście „controlled suffix”; akcja musi
      wejść przez rzeczywisty dispatcher.
- [ ] Raport pokrycia gałęzi: ile różnych ścieżek dispatchera osiągnięto
      w 5 min, ile pozostało.

DoD:
- [ ] 5-minutowy ślad przechodzi przez rzeczywisty dispatcher;
- [ ] 0 „controlled suffix” w kodzie ścieżki;
- [ ] lista nieosiągniętych gałęzi jest jawna;
- [ ] RNG dispatchera zgodne z live co miejsce.

---

**Stan 2026-11-05:** dispatcher i selekcja działają w głównej ścieżce bez
obejścia; 55/55 obiegów kontrolowanych przechodzi przez rzeczywisty dispatcher,
a w live zarejestrowano 29 wykonań `006FAD40`. Zgodność RNG co miejsce jest
potwierdzona dla 40 obiegów.

## 5. Tor D — wynik akcji i posiadanie (G3)

### T12. `006CD770` — analiza i pierwsza klasa wyniku
**Brama:** G3 · **Zależy:** T11 · **Rozmiar:** L · **Stan:** [x] dla komendy
11: 20 pełnych łańcuchów live z wynikiem, posiadaniem i następną akcją. Bramkarz
`0070A910`/`0070C040` pozostaje jawną granicą.

Po co: bieżący port kończy się na `0070FC7B`, **przed** skutkiem akcji.
Bez `006CD770` M5 nie ruszy.

Kroki:
- [x] Analiza statyczna `006CD770` (19 dalszych call sites): klasy wyników,
      zapisy stanu, RNG, warunki.
- [x] Wybrać najprostszą gałąź osiągalną w scenariuszu (np. podanie bez
      pojedynku); opisać kontrakt i granice. ([action-result-006cd770.md](functions/action-result-006cd770.md))
- [x] Oracle dla tej gałęzi na rzeczywistych wejściach, port i integracja.
- [x] Zgodność posiadania `+F582`, pola piłki, kolejnej akcji i RNG z live.
      Pierścień komentarzy porównano na wejściach i powrotach obiegów.
- [x] Raport: [action-result-result.json](experiments/action-result-result.json),
      [action-follow-result.json](experiments/action-follow-result.json),
      [action-chain-result.json](experiments/action-chain-result.json).

DoD:
- [x] ≥10 zakończonych akcji jednej klasy w ciągłym odcinku obejmującym 5 minut;
- [x] stan po akcji zgodny z live dla zmapowanych pól;
- [x] nieportowane klasy wyniku jawnie wypisane (bramkarz `0070A910`/`0070C040`);
- [x] M5 częściowo odblokowane (wynik akcji + następstwo sportowane).

**Stan 2026-11-05:** 29 wykonań komendy 11 w odcinku `d` — wynik `AL` 1 w 26
i 0 w 3, posiadanie puste po powrocie, przy następnej akcji wskazany zawodnik;
10 pełnych łańcuchów porównanych w `c`. Pełna arena po akcji nadal
nieporównana.

### T13. Posiadanie, kolejka następnej akcji i 5 minut ciągłe
**Brama:** G3 · **Zależy:** T12 · **Rozmiar:** M/L · **Stan:** [x] **20/20** łańcuchów komendy 11 i 69 kolejnych obiegów w jednym przebiegu live.

Po co: pojedyncza akcja to jeszcze nie mecz; potrzebny jest następny krok
bez ręcznego resetu.

Kroki:
- [x] Po wyniku: aktualizacja posiadacza i następnej decyzji. Zgodna kolejka komentarzy na granicach obiegów.
- [x] Ponad 5 minut ciągłego przebiegu bez resetu RNG i bez podmiany stanu.
- [ ] Dodać drugą klasę akcji (pojedynek albo strzał) tylko jeśli pierwsza
      jest stabilna.
- [x] [Raport odcinka h](experiments/gates-live-20261106h-gate-check.json) z pierwszą granicą.

DoD:
- [x] 55 jednostek ciągłych, ≥20 akcji;
- [x] brak ręcznych resetów między akcjami;
- [x] pierwsza granica wyjaśniona przed rozszerzeniem klas (`006E1090`, decyzja trenera o zmianie);
- [x] brama G3 zamknięta dla komendy 11.

---

**Stan 2026-11-06:** 20/20 łańcuchów w odcinku `h` (69 obiegów, 53 963 RNG,
139/139 pierścieni); pierwsza granica `006E1090` wyjaśniona. Wcześniejsze
blokady `006D0980` i `007024F9` pokonane w tej serii.

## 6. Tor E — przepisy i pełny mecz (G4)

### T14. Wznowienia i przepisy (M6)
**Brama:** G4 · **Zależy:** T13 · **Rozmiar:** L · **Stan:** [ ]

Kroki:
- [ ] Aut, rzut rożny, wybicie od bramki, wolny, karny, spalony — w kolejności
      występowania w scenariuszu.
- [ ] Faule, kartki, wykluczenia, kontuzje; wykorzystać istniejące porty
      recovery/notify.
- [ ] Celowany oracle dla każdej ścieżki; jawne granice.
- [ ] Raport `experiments/restarts-rules-result.json`.

DoD:
- [ ] co najmniej 3 klasy wznowień + faul/kartka w przebiegu;
- [ ] stan po wznowieniu zgodny z live;
- [ ] lista niepokrytych przepisów jawna.

### T15. Stan zawodników w pętli (M7) i połowa
**Brama:** G4 · **Zależy:** T13 · **Rozmiar:** M/L · **Stan:** [ ]

Kroki:
- [ ] Zmęczenie, kondycja, oceny i modyfikatory aktualizowane w pętli,
      nie tylko w izolowanym callerze.
- [ ] Zmiany/pozycje: moment zastosowania i ograniczenia; jeśli scenariusz
      nie ma zmian, jawna granica.
- [ ] Digest stanu przed/po każdej jednostce; porównanie z live.
- [ ] Przebieg 495 jednostek (połowa).

DoD:
- [ ] połowa meczu bez nieportowanej gałęzi stanu zawodnika;
- [ ] oceny/zmęczenie porównane w punktach kontrolnych;
- [ ] M7 w pętli, nie tylko helper.

### T16. Zakończenie meczu i pełne 990 jednostek (M8)
**Brama:** G4 · **Zależy:** T14/T15 · **Rozmiar:** M · **Stan:** [ ]

Kroki:
- [ ] Koniec meczu: wynik, statystyki, oceny, aktualizacje zawodników,
      rekord meczu.
- [ ] Granica przekazania do etapu 6 (co dokładnie wychodzi z meczu).
- [ ] Pełny przebieg 990 jednostek + dogrywka, jeśli scenariusz ją uruchamia.
- [ ] Raport `experiments/full-match-1-result.json`.

DoD:
- [ ] pełny mecz kończy się poprawnie;
- [ ] końcowy stan i statystyki zgodne z live;
- [ ] M8 domknięte w domenie;
- [ ] brama G4 zamknięta.

---

## 7. Tor F — odbiór M10 (G5)

### T17. Dwa pełne mecze i raport rozbieżności
**Brama:** G5 · **Zależy:** T16 · **Rozmiar:** L · **Stan:** [x] — domknięte 2026-11-24 (`stage5-m10-result.json`)

Kroki:
- [x] Scenariusz A: zwykły mecz towarzyski z bramkami, kontuzją, żółtą kartką, zmianami i przerwą (`g2-publication-20261118a`, Köln–Man Utd 0:3, 739/739 kroków, 0 różnic).
- [x] Scenariusz B: inny przebieg — pełny mecz ligowy Premier Division z samobójem, 3 żółtymi kartkami, rozliczeniem ligowym i epilogiem sędziowskim (`g4-league-20261124b`, Leeds–Man Utd 1:0, 783/783 kroków, 0 różnic).
- [x] Dwa pełne ślady, porównanie pierwszej różnicy; każda wyjaśniona i usunięta (0 różnic na 1 522 krokach, 1 187 722 + 190 RNG, 3 044 pełnych próbkach `40×446B` i 2 × 1 MiB końcowej areny).
- [x] Manifest scenariuszy, wyniki regresji (`577 PASS / 7 KNOWN-RED / 0 FAIL`), jawna lista niepokrytych warunków ([G5-STAGE5-M10-2026-11-24.md](G5-STAGE5-M10-2026-11-24.md)).
- [x] Raport `experiments/stage5-m10-result.json`.

DoD:
- [x] dwa mecze 990 jednostek, dwa ślady, 0 niejawnych rozbieżności;
- [x] pierwsze rozbieżności wyjaśnione i usunięte;
- [x] lista niepokrytych warunków opublikowana;
- [x] M10 zamknięte **zgodnie z definicją z PLAN.md**, bez testów
      statystycznych jako zamiennika.

---

## 8. Backlog zamrożony do G3

Nie robić przed G3, chyba że bramka jest zablokowana i istnieje pisemne
uzasadnienie w `BACKLOG-STAGE5.md`:

- pełny model alokatora pul 419840 i rzadkie błędy CRT2/3;
- lokalizacja 3013, gramatyka/odmiana, resolver nazw, GUI;
- aktywna reakcja 81 live (0 kandydatów);
- rzadkie aliasy wskaźników i duże przesunięcia od zerowej bazy;
- kolejne tysiące kombinacji już zielonych helperów;
- zapis/odczyt save, dzień i sezon (etap 6);
- ray lib i jakikolwiek interfejs.

---

## 9. KPI i przeliczenie postępu

| KPI | Dziś | G1 | G2 | G3 | G4 | G5 |
|---|---:|---:|---:|---:|---:|---:|
| Jednostki zegara w śladzie | 55 kontrolowanie / 40 live | 11 | 55 | 55 | 990 | 2×990 |
| Miejsca RNG w `src/` | do przeliczenia | 30% | 45% | 60% | 80% | ≥90% |
| Callees pętli `006B98C0` | do przeliczenia (25/50 na 2026-10-26) | 30% | 60% | 80% | 95% | 100% |
| Funkcje silnika z nazwą w Ghidrze | do przeliczenia (50/328 na 2026-10-26) | 50 | 100 | 150 | 220 | 328 |
| Długość śladu live | 55 powrotów (c), 127 (d), 165 (e) | 1 min | 5 min | 5 min | połowa | 2 mecze |
| Znane czerwone regresje | 1 | 0 | 0 | 0 | 0 | 0 |

Procent etapu przeliczamy **tylko po bramce**, według wag M1–M10
z [audytu](AUDIT-2026-10-25.md#L182). Nie podnosimy go za commit ani za
liczbę przypadków.
Wiersze „Miejsca RNG”, „Callees pętli” i „Funkcje z nazwą w Ghidrze” pochodzą
z 2026-10-26 i wymagają przeliczenia inwentarza; nie zgadujemy ich poza bramką.

---

## 10. Pierwsze pięć sesji

| Sesja | Zadanie | Konkretny efekt |
|---|---|---|
| 1 | T1 | `case=63` odtworzony, mały fixture, raport porażki, decyzja fix/revert |
| 2 | T2 (start) | `checks.json` z 20 pozycjami, runner `--profile core` |
| 3 | T2 (koniec) + T4 | runner zielony, `STATUS.md` i `CRITICAL-PATH.md` |
| 4 | T3 | 50 nazw w Ghidrze, eksport annotacji, decyzja o dekompilatorze |
| 5 | T5 | format `match-trace-v1` + comparator z 6 klasami mutacji |

Po sesji 5 wchodzimy w T6 (stan meczu) — to najdłuższe zadanie toru B.

---

## 11. Czego świadomie nie robimy

- nie portujemy callees „na zapas”, jeśli scenariusz ich nie osiąga;
- nie dodajemy przypadków do zielonego helpera, jeśli nie jest na ścieżce
  bramki;
- nie piszemy GUI, dopóki M10 nie jest zamknięte;
- nie deklarujemy „0 różnic”, jeśli przebieg się zatrzymał;
- nie zapisujemy raportu bez informacji o niepokrytych gałęziach;
- nie mieszamy danych z gry do repo bez manifestu i zgody;
- nie przeliczamy procentu poza bramkami.

---

## 12. Przegląd po każdej bramce

1. Uruchomić `make audit`; zapisać raport.
2. Zaktualizować `STATUS.md` i jeden akapit w `PROGRESS.md` (bez przepisywania
   historii).
3. Sprawdzić KPI z §9; jeśli któryś spadł — wyjaśnić przed dalszą pracą.
4. Przeliczyć ocenę M1–M10; zapisać nowy `AUDIT-<data>.md` tylko jeśli
   zmiana jest ≥3 pkt.
5. Zaktualizować to TODO: odhaczyć, przenieść następne zadanie do „w toku”.


---

## 13. Dziennik sesji 2026-10-25/26 (G2/G3)

15 commitów od `899d2df` do `3c025e5`, 12 nowych checkerów, `make audit`
21/21 po każdym commicie. Pełna ocena:
[GATE-ASSESSMENT-2026-10-26.md](GATE-ASSESSMENT-2026-10-26.md).

| commit | co |
|---|---|
| `855bb11` | `006FA250` + `006BB9A0` (`check_boundary_effect` 16/16) |
| `a86ff42` | `006EA760` + brama/licznik (`check_player_lookup` 20/20) |
| `a881f4a` | `006BD930` decyzje 990/1155/1320 (`check_period` 25/25) |
| `760a007` | `006CE9C0` procenty (`check_team_stats` 7/7) |
| `533a313` | `006CE460` reset okresu (`check_period_reset` 8/8) |
| `a19f702` | `00715F50` + `006C38C0` (`check_role` 10/10) |
| `5c7637f` | poprawka indeksu `tactic_cell` + `005B5270` (`check_tactic_cell` 4/4) |
| `a698445` | `006C2BE0` + filtry (`check_tactic_resolve` 11/11) |
| `0827671` | predykaty defaultu (`check_default_predicates` 8/8) |
| `3ccbd3a` | `006BBA80` (`check_last_event` 9/9) |
| `ddbb513` | prolog `00710ABD..00711046` (`check_default_prologue` 5/5) |
| `889adf0` | `006CD770` (`check_action_result` 8/8) |
| `1858c97` | `006CD490` (`check_action_follow` 9/9) |
| `9355605` | `006C38F0` + chain test (`check_action_chain` 5/5) |
| `3c025e5` | ocena bram G2/G3 |
