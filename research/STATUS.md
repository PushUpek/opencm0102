# STATUS — 2026-10-25

## Jedno zdanie

Etap 5 jest na **~30%**; **G0 i G1 są domknięte** (G1 z T8
`blocked_continuous_trace` — live osiągnięty, ciągły trace udokumentowanie zablokowany), a **G2 jest otwarta**: zegar, okresy i
sześć stanów dispatcherа są portowane częściowo, ale default/`006FA250`
i kolejka nie są domknięte. macos-cu: OCR/AXRaise działają, ale CGEvent/Win32 clicks nie docierają; restart gry przez wine nie utworzył okna; po restarcie użytkownika **Win32 input działa** (`HWND 131172`, PID 292) — [raport](experiments/game-input-restart-2026-10-25.json); doszedłem do 26.7 Team Selection/Tactics, XI puste — [postęp](experiments/game-input-progress-2026-10-25.json); druga próba live zablokowana na pustej XI — [raport](experiments/g1-live-restart-2026-10-25b.json); klik w puste DR otwiera instrukcje, a Edit nie ma wyboru zawodników; klik tagu i slotu zmienia pozycje, ale nie usuwa Inj; po deklaracji użytkownika o ustawieniu składu **mecz wystartował**: FC Bayern 0-0 Man Utd, 26.7.2001, **Full Time 0-0 (92')**, czerwona kartka Lizarazu 57', frekwencja 39564 — [raport](experiments/g1-live-bayern-2026-10-25.json); HSV 1-1 Man Utd 28.7.2001, AOL Arena, 30853, **Full Time 93'** (Romeo 80, Solskjær pen 90) — [raport](experiments/g1-live-hsv-2026-10-25.json); **mechanizm zegara**: pauza na ramkach komentarza, potem skok — ciągły 11-unit capture niewykonalny. Pomocniki: `tools/macos/`. Ghidra MCP **działa** (`program=cm0102.exe`); `006FAD40` ma ~132 KB
C i jest jawną granicą, nie szybkim portem.

## Handoff

Pełny stan i kolejność dalszej pracy: [HANDOFF-2026-10-25.md](HANDOFF-2026-10-25.md).

## G0 — warsztat (domknięta 2026-10-25)

| Zadanie | Stan | Dowód |
|---|---|---|
| T1. Czerwony `decision-follow case=63` | **domknięte jako `known-red`** | [raport](experiments/decision-follow-case63-failure.json); pełny korpus `ee5a…` w `build/evidence-g0/`; port daje `outgoing argc=9`, oryginał `0`; seed 0/1/COVER przechodzą |
| T2. Runner regresji | **domknięte** | [checks.json](../tools/audit/checks.json), [run_checks.py](../tools/audit/run_checks.py), `make audit`; 21/21 core, 1 slow, 1 known-red; [raport](experiments/regression-20261025-110137.json) |
| T3. Ghidra jako baza wiedzy | **domknięte** | 50/50 nazw i tagów, [plan](ghidra-engine-annotations.json), [skrypt](../tools/ghidra/apply_annotations.py), [raport](experiments/g0-ghidra-annotations-result.json); dekompilator **działa po restarcie** ([raport](experiments/ghidra-decompiler-restart-result.json)) |
| T4. Triage i STATUS | **domknięte** | [critical path](CRITICAL-PATH.md) (15 pozycji), [backlog](BACKLOG-STAGE5.md), ten plik |

## G1 — pionowy przekrój (zamknięta z T8 deferred, 2026-10-25)

| Zadanie | Stan | Dowód |
|---|---|---|
| T5. `match-trace-v1` + comparator | **domknięte** | [format](structures/match-trace-v1.md), [comparator](../tools/trace/compare_trace.py); 6/6 mutacji |
| T6. Stan meczu z fixture | **domknięte** | [src/sim/match](../src/sim/match/state.odin), [manifest](../tests/fixtures/match-snapshot-v1.json); 40 zawodników, 216 komórek, 2 kluby, 96 wpisów, `missing=0`; digest powtarzalny |
| T7. Szkielet pętli + 1 krok | **domknięte w wariancie „jawna granica”** | [slice tool](../tools/run_match_slice/main.odin), [trace](../experiments/g1-slice-result.json); 1 jednostka, decyzja + 56 losowań, granica `006CFE10`; brak wierszy po granicy |
| T8. Live 1 minuta | **11 kolejnych unitów z pamięci** | [trace](experiments/g1-stpauli-clock-trace.json): **13 kolejnych jednostek 33–45** (wizualnie); [trace](experiments/g1-live-memory-11units-2026-10-25.jsonl): 363–373, clock/period/state/score/RNG; pozycje i posiadanie dodane; **compare partial** — inny stan (korpus case20 vs live kickoff), live dump ma 176 zerowych stron |

Kontrakt przekroju: [match-slice.md](functions/match-slice.md).
`make fixture/state/slice/trace-selftest/trace-compare` odtwarzają wszystko.
**G1 jest zamknięta operacyjnie z jawnym zastrzeżeniem:** T8 ma **13 kolejnych
jednostek zegara (33–45)** z wideo 10 fps (St. Pauli 0–0 Man Utd, 30.07.2001),
ale to trace **wizualny**. Brak JSONL runtime, RNG, zdarzeń, posiadania i
porównania z `run_match_slice`; DoD T8 **nie jest** spełnione. Wszystkie
artefakty T5–T7 są gotowe i powtarzalne.

## G2 — pętla i dispatcher (**otwarta**, 2026-10-25)

- `src/sim/match/clock.odin`: statyczny port fragmentu zegara `006B9E72..006B9EF3`
  (`+8ED2`, `+8ED0`, `+F638*11`, `+8EBB`, `006BD930`);
- `tools/check_clock`: 6/6 przypadków, `make clock`;
- `tools/run_match_clock`: fixture ma `sched=0`, więc pierwszy tick dochodzi
  do `period`, drugi do `scheduled_end` — migawka nie jest normalnym zegarem;
- kontrakt: [match-clock-port.md](functions/match-clock-port.md);
- `src/sim/match/period.odin`: **pełny `006BD930`** — 495 (half-time),
  990 (full-time albo dogrywka wg `meta+0x38 & 2` i handicapu `+0x4B`),
  1155 (`+0x1A8`/koniec 1. połowy dogrywki) i 1320 (znaczniki `+0x8EB3`
  4/1 albo `006BE120`); skutki (`006BE120`, `006CE460`, 40× `006F5810`,
  0x20F1/2/3, `006F0970`) wracają w `Period_Effects`, nie są wykonane;
  `tools/check_period`: **25/25**; `check_match_period_step`: **4/4**;
  `006CE460` (reset okresu: RNG, floaty, agregacja 2×20 zawodników) i
  `006CE9C0` (procenty) sportowane — `check_period_reset`: **8/8**,
  `check_team_stats`: **7/7**; `check_clock_advance`: **3/3**; `check_loop_control`: **3/3** (55 ticków/54 jednostki; dispatch to granica); `check_candidate_eligible`: **8/8**; `check_dispatch_first`: **8/8**; `check_dispatch_state`: **9/9** (router stanów + default); `check_dispatch_case8`: **3/3** (stan 8, fallthrough); `check_dispatch_default`: **5/5** (pierwszy branch defaultu); `check_cleanup_entry`: **3/3** (busy +1, granica `006FAD40`); `check_pass_target`: **8/8** (bramki `00700420`); `check_pass_validity`: **5/5** (walidacja `00713D90`); `check_accept_ball`: **6/6** (posiadanie po `006FA250`); `check_path_distance`: **5/5** (`006CC4E0`); `check_choice_angle`: **4/4** (`006CB6C0`); `check_match_tables`: **5/5** (realne tabele z EXE); `check_table_distance`: **4/4** (`00700420`); `check_player_side`: **3/3** (`00714D30`); `check_ball_cell`: **4/4** (clamp `006C2BE0`); `check_tactic_cell`: **4/4** (nibble `006C2BE0`, indeks poprawiony); `check_tactic_side`: **7/7** (cVar9); `check_tactic_lookup`: **2/2** (złożenie); `check_boundary_reaction`: **5/5** (stan 7 + pola); `check_selection_trigger`: **5/5** (wejście `007103E0`); `check_boundary_event`: **5/5** (gałęzie); live clock JSONL 13 wierszy; `check_dispatch_case2`: **25/25** (stan 2, gałąź bez wyboru); `check_dispatch_case3`: **23/23** (stan 3, gałąź bez wyboru); `check_dispatch_case4`: **23/23** (stan 4, gałąź bez wyboru); `check_dispatch_case5`: **201/201** (stan 5, RNG(100)); `check_dispatch_case6`: **6/6** (stan 6, fallback); `check_dispatch_case7`: **6/6** (stan 7, bez RNG); `check_dispatch_second`: **8/8**; `check_dispatch_third`: **8/8**; `check_dispatch_tail`: **9/9**; `check_active_queue`: **7/7**; `check_queue_walk`: **7/7**; `check_ball_out`: **8/8**; `check_carrier_release`: **4/4**; `check_apply_ball_out`: **4/4**; `check_ball_place`: **5/5**; `check_apply_ball_place`: **3/3**; `check_ball_after_action`: **3/3**; `check_ball_jitter`: **5/5**; `check_ball_jitter_place`: **3/3**; `check_ball_player_loop`: **4/4**; `check_ball_full`: **3/3**; `check_ball_jitter_rng`: **20/20**; `check_ball_place_rng`: **20/20**; `check_ball_player_loop_rng`: **20/20**; `check_player_busy`: **4/4**; `check_apply_player_loop`: **3/3**; `check_ball_full_rng`: **20/20**; `make ball-fixture`: subject 0, place state 3, boundary `0070C040`; `make ball-full-fixture`: arena state 3, applied 0, boundary `0070C040`; `check_commentary_gate`: **8/8**;
  `make period` → [raport](experiments/g2-period-result.json);
  kontrakt: [match-period-port.md](functions/match-period-port.md);
- **006FA250 sportowane w pełni** (kontrola przepływu + wszystkie zapisy,
  `006BB9A0` jako `commentary_slot_write`); granice: `006FAD40`, komentarz
  `006D6F70`, selekcja `007103E0`; wybór zawodnika `006CFD70`→`006EA760`
  jest sportowany osobno (**20/20**,
  [kontrakt](functions/player-lookup-006ea760.md), `make player-lookup`) —
  [kontrakt](functions/dispatcher-006fa250.md),
  [raport](experiments/boundary-effect-result.json), `make boundary-effect`
  **16/16**. Korekty: roll = `rng(int(2*d*d))` (nie `int(d)`), `rng(0)` bez
  losowania, gałąź commentary-8 wpada w selekcję, licznik `0x8D46` czyta
  przeciwną stronę.
- **G2 nie jest zamknięta:** brak pełnego defaultu `00710ABD`,
  `006FAD40`, gałęzi choice/near-goal, `00700BD0`/`00702050`/`00713CBE`,
  `006CE460` i pełnego `007103E0`. Przegląd: [g2-dispatch-coverage](experiments/g2-dispatch-coverage-2026-10-25.json).
- **`006C2BE0` sportowane** z pomocnikami `00716270`/`00716310`/`00717410`
  — `check_tactic_resolve`: **11/11** (`make tactic-resolve`); `tactic_bits`
  (`005B5270`) dodane, indeks `tactic_cell` poprawiony po disassembly.
- **predykaty defaultu** (`006CB910`, `006CB930`, `006C4180`, `00713D90`)
  sportowane — `check_default_predicates`: **8/8**
  (`make default-predicates`).
- **`006BBA80`** (selektor ostatniego zdarzenia, RNG 200) sportowane —
  `check_last_event`: **9/9** (`make last-event`).
- **prolog defaultu `00710ABD..00711046`** sportowany (cell/lane,
  odległość tabelowa, `006CB700`) — `check_default_prologue`: **5/5**
  (`make default-prologue`); granica przesunięta na `cm_goal_predicate`.
- **G3: `006CD770`** (wynik akcji/położenie piłki) sportowane z granicami
  `0070A910`/`0070C040` i `006CD490` — `check_action_result`: **8/8**
  (`make action-result`); następstwo `006CD490` też sportowane —
  `check_action_follow`: **9/9** (`make action-follow`); łańcuch
  `006CD770`→`006CD490` z posiadaniem i stanami —
  `check_action_chain`: **5/5** (`make action-chain`); `006C38F0`
  (drugi word roli) sportowane.
- **`006BCE20`** (kwalifikacja kandydata `007103E0`) z `006F4600`/`005B57C0`
  sportowane — `check_candidate_gate`: **8/8** (`make candidate-gate`);
  poprawiona konwencja `match+0xF582`/`+0xF57A` na wskaźniki gry
  (`check_player_lookup` nadal 20/20).
- **małe callees pętli** `00714D00`/`006BBA10`/`006BD6B0` sportowane —
  `check_loop_helpers`: **8/8** (`make loop-helpers`).
- **`006CD660`** (skrajni zawodnicy obu stron) sportowane —
  `check_extreme_players`: **6/6** (`make extreme-players`).
- **`006BD760`** (lista aktywnych + sort jako granica) sportowane —
  `check_player_list`: **4/4** (`make player-list`).
- **`006BBE40`** (korekta pozycji piłki + `006CD490`) sportowane —
  `check_ball_adjust`: **9/9** (`make ball-adjust`).
- **`007103E0`** (reakcja bez piłki/selekcja) sportowane z granicami
  `00714D40`/`00713FC0`/`007109F0` — `check_off_ball`: **7/7**
  (`make off-ball`).
- **`006D4A20`** (poziom trudności z `0079CE10` jako granicą) sportowane —
  `check_difficulty`: **9/9** (`make difficulty`).
- **`006F55C0`** (energia/kondycja z `auxiliary_rolls` i `pow`) sportowane —
  `check_energy`: **5/5** (`make energy`).
- **`006CFDA0`/`006C2A40`** (flaga strony i komórka siatki dla zawodnika,
  wejście `00714D40`) sportowane — `check_selection_helpers`: **11/11**
  (`make selection-helpers`).
- **`006F46B0`** (siatka zajętości, wejście `00714D40`) sportowane —
  `check_grid_move`: **6/6** (`make grid-move`); ścieżki fatalne zwracają
  `fatal=true` zamiast kończyć proces.
- **`007164B0`** (losowanie progu `pow(x,2)` + 4 progi dzielenia)
  sportowane — `check_attempt_roll`: **6/6** (`make attempt-roll`).
- **`006D0F80`** (skan najlepszego zawodnika po ważonej ocenie) sportowane —
  `check_best_player`: **8/8** (`make best-player`).
- **`007160F0`** (zawodnik przeciwnej strony po rekordzie rejestru) sportowane
  z wstrzykiwanym `registry_base` — `check_find_role_player`: **6/6**
  (`make find-role-player`).
- **`00714D40`** — prefiks wejścia sportowany (ścieżka `-1` z `rng(0x14)`,
  bit 4, rola, ścieżka offside `006C2A40` + `006F46B0`) z granicą
  `006F09F0`; `check_selection_entry`: **5/5** (`make selection-entry`).
- **`006F0630`** (przekazanie posiadania, G3/C9) sportowane —
  `check_set_carrier`: **6/6** (`make set-carrier`).
- **`006C4130`/`006CD5F0`/`006F5B80`** (pomocniki `00713FC0`) sportowane —
  `check_selection_helpers2`: **8/8** (`make selection-helpers2`).
- **`006CF750`** (akumulator statystyk okresu/stref) sportowane —
  `check_accumulate`: **8/8** (`make accumulate`).
- **`00713FC0`** — prefiks wejścia sportowany (macierz `+0x8EA9/+0x8EAE`,
  `rng(0x14)`, ścieżka offside, brama dystansu `<= 2.0`) z granicami
  `006F09F0`/`006BCE80`/`007143A7`; `check_selection_entry2`: **6/6**
  (`make selection-entry2`).
- **`006C30E0`** (najbliższy zawodnik strony) sportowane —
  `check_nearest_player`: **6/6** (`make nearest-player`).
- **builder `arena_state`/`arena_cells`** (Role_State i komórki sąsiadów
  z areny) — `check_arena_state`: **5/5** (`make arena-state`); wejście pod
  `neighbor_choice_zero` i dispatcher.
- **`neighbor_from_arena`** — wejście `006BCE80` z areny (ścieżka flags-0)
  — `check_neighbor_arena`: **4/4** (`make neighbor-arena`).
- **`00713FC0`** — ogon decyzyjny (`+0x1AA == 0`) sportowany: stany
  `0x6B`/`0x76`/`0x6A`/`0x69`/`0x68`, `+0x35 += 7`, granice
  `006F09F0`/`006BCE80`; `check_selection_tail`: **6/6**
  (`make selection-tail`).
- **`00713FC0`** — komórka docelowa sportowana (`006C2BE0` + `role_adjust`,
  bit `0x400000000`, korekty ról `0x80`/`0x800`) —
  `check_selection_target`: **6/6** (`make selection-target`).
- **`00713FC0`** — `local_221` (`0x10`/`0x12`/`0x14`/`0`) i brama
  `+0x9766`/`0x800000` sportowane — `check_selection_effort`: **5/5**
  (`make selection-effort`).
- **`00713FC0`** — korekty `y` (C7/E2, `count_ahead`, `lane_delta`) i krok
  pasa sportowane — `check_selection_y`: **6/6** (`make selection-y`);
  ścieżka `+0x1AA == 0` domknięta między komórką docelową a ogonem.
- **`position_chain`** — kompozycja całej ścieżki `00713FC0`
  (`+0x1AA == 0`) z propagacją granic — `check_position_chain`: **5/5**
  (`make position-chain`); obejmuje payload `+0x1AA`.
- **`00713FC0`** — ścieżka `+0x1AA` (payload, stan `0x105`, brama
  `own_third`/`rng(0x15)`, korekty `ty`/`tx`) sportowana —
  `check_selection_payload`: **8/8** (`make selection-payload`);
  ścieżki `-5`/`-1` zwracają `fatal`.
- **`006CFE10`** — nagłówek `cm_action_entry` (podwójne losowania urazu,
  brama `0x32`, retry `rng(0x4C)`) sportowany — `check_action_rolls`: **4/4**
  (`make action-rolls`); gałąź kontuzji pozostaje granicą.
- **`006CFE10`** — skalowanie ryzyka (`f32[+0x4D]`, `10000/f`, `club+0x2D`)
  sportowane — `check_action_risk_scale`: **5/5** (`make action-risk-scale`).
- **`006CFE10`** — modyfikator ryzyka wg typu akcji (`0x01..0x2F`, klasa
  urazu `<<1` dla `0x2C`/`0x2F`) sportowany — `check_action_risk_modifier`:
  **7/7** (`make action-risk-modifier`); `0x22` pozostaje granicą.
- **`006CFE10`** — blok ryzyka zawodnika z wstrzykiwanym stanem kontuzji
  (`4.0/6.0`, `rng(0x19)`, `refresh` z clampem 3.0) sportowany —
  `check_action_risk_player`: **6/6** (`make action-risk-player`).
- **`006BBF60`/`005B5910`** (odświeżanie slotów ról) sportowane —
  `check_role_slots`: **5/5** (`make role-slots`); wariant `_auto` używa
  sportowanego `006D4330`.
- **`005B73A0`** (maska ról → dwa indeksy) sportowane —
  `check_role_pair_indices`: **5/5** (`make role-pair-indices`).
- **`006D4330`** (dopasowanie po rolach + fallback `005B73A0` z tabelą
  dystansu) sportowane — `check_find_role_match`: **6/6**
  (`make find-role-match`).
- **`006C3AA0`** (górna granica `y` obu stron, `0x8EB0`) sportowane —
  `check_y_bounds`: **5/5** (`make y-bounds`).
- **`006F4AA0`** — prefiks kondycji (busy, energia, podłogi `+0x35`,
  ukryty `ftol`) sportowany — `check_condition_prefix`: **6/6**
  (`make condition-prefix`); dalsza część pod `0x006F4C62` to granica.
- **`00716450`** (skalowanie energii z podłogą klubu i sufitem 100)
  sportowane — `check_scale_energy`: **5/5** (`make scale-energy`).
- **`00716630`** — drabinka prób `4/3/2` (`007164B0`) sportowana —
  `check_step_attempts`: **5/5** (`make step-attempts`); efekty gałęzi
  (komentarz/energia) poza helperem.
- **`00716630`** — efekty próby 2 (`rng(2)`, kody komentarza, energia
  `(3.1-attr*0.1)`) sportowane — `check_attempt2_effects`: **5/5**
  (`make attempt2-effects`); `006BB950` pozostaje granicą.
- **`00716630`** — efekty prób 3/4 (kody `0x20E3`/`0x2108`/`0x20E4`/
  `0x20E1`/`0x20E5`, współczynniki 2.25/2.5/2.0, energia `4.0-attr*0.16`)
  sportowane — `check_attempt34_effects`: **5/5** (`make attempt34-effects`).
- **`resolve_cell_attempt`** — kompozycja drabinki i efektów prób
  `4/3/2` z granicą `006BB950` — `check_resolve_attempt`: **4/4**
  (`make resolve-attempt`).
- **`00716630`** — pętla ściągania zawodników do komórki aktora
  (`007164B0(...,1,0)` + `006F46B0`) sportowana — `check_pull_players`:
  **3/3** (`make pull-players`).
- **`00716630`** — decyzja końcowego komentarza (`rng(5)`/`rng(3)`, `0x210C`,
  `+0x198`) sportowana — `check_final_commentary`: **5/5**
  (`make final-commentary`); kolejka `006D6F70` pozostaje granicą.
- **`00716630`** — aktualizacja wpisu kolejki akcji (`+0xB1`, 11 bajtów,
  `+0x1A3`) sportowana — `check_queue_entry`: **4/4** (`make queue-entry`);
  wartości `006CFC60` są wejściami.
- **`emit_action`** — kompozycja `resolve_cell_attempt` → `final_commentary`
  → `queue_action_entry` — `check_emit_action`: **4/4** (`make emit-action`);
  poprawiono rozdzielenie **kodu komentarza** (`uVar9`) od **stanu**.
- **granica potwierdzona:** `006F5810` (condition 40 zawodników) zależy od
  `DAT_00b63d28`/`0062C590` (system dat, etap 6) — pozostaje jawną granicą
  `Period_Effects.player_resets`, nie jest udawany.
- **następne:** default `00710ABD` (woła już sportowane `006C2BE0` i
  `00715F50`); `006FA250` jest wołane
  przez dispatcher `007109F0` z gałęzi `'4'`/`'6'`/`'Z'`/`'7'`, ale ślad
  zatrzyma się na granicy `006FAD40`, dopóki ta funkcja nie ma portu.

## Regresje

```text
make audit        -> 21/21 core PASS, 0 fail
make audit-known-red -> 1 known-red (case 63), 0 unexpected
make audit-all    -> core + slow (build >5 min) + known-red
```

Raport: [regression-20261025-110137.json](experiments/regression-20261025-110137.json).
Test odporności runnera: podmieniony bajt w korpusie `pitch-distance` →
`geometry mismatch mode=2 x=8 y=11 tx=6 ty=11`, exit 3 (wykryte).

## Etap 5 — bramki

| Brama | Stan | Następne |
|---|---|---|
| M1 ślad | ~72% | format i comparator gotowe; brak śladu pełnego meczu i live |
| M2 stan | ~48% | adapter stanu z migawki; brak stanu przed Kick Off |
| M3 zegar/okresy | ~20% | T9/T10 |
| M4 decyzje/posiadanie | ~50% | pierwszy krok decyzji; granica `006CFE10` przed wykonaniem akcji |
| M5 wynik akcji | ~12% | T12/T13 |
| M6 przepisy | ~8% | T14 |
| M7 stan zawodnika | ~45% | T15 |
| M8 koniec | ~5% | T16 |
| M9 silnik bez GUI | ~5% | T7 |
| M10 dwa mecze | 0% | T17 |

## Pokrycie silnika (proxy)

- 18/86 funkcji z RNG w `src/` (21%), 273/1285 miejsc RNG (21%);
- `006CFE10`: 7/8 bezpośrednich callees (88%);
- `007109F0`: 16/20 w zredukowanym zestawie zależności; pełny inwentarz
  to **46 bezpośrednich callees** (20 ported / 7 partial / 19 not), a sam
  dispatcher nie jest portem — patrz mapa;
- `007103E0`: 5/9 (56%);
- `006B98C0` (pętla): **23/50 (46%)**; **55 jednostek**: zegar 0→55, każda jednostka staje na `006CFE10` (wykonanie akcji) — [raport](experiments/units55-attempt-2026-10-26.json).; **55 jednostek**: zegar 0→55, każda jednostka staje na `006CFE10` (wykonanie akcji) — [raport](experiments/units55-attempt-2026-10-26.json). ported, 2 partial, 7 granic błędów — [inwentarz](functions/match-loop-inventory.md); wcześniejsze „19/51” liczyło funkcje spoza listy callees. Dodane w sesji: `00714D00`, `006BBA10`, `006BD6B0`, `006CD660`, `006BD760`, `006BBE40`, `007103E0`, `006D4A20`, `006F55C0`, `007164B0`, `006F46B0`, `006D0F80`, `007160F0`, `006F0630`, `006CF750`, `006C30E0`, `006C3AA0`, `006F4AA0` (prefiks).

## Ghidra

- program: `cm0102.exe` (`/older/cm0102.exe`), 9 286 funkcji;
- **50/328** funkcji silnika ma nazwę, tag i plate comment; 0 kolizji;
- dekompilator MCP: **działa po restarcie Ghidry** (2026-10-25); sprawdzone
  `006CFE10`, `006B98C0`, `006BD930`, `007103E0`, `007109F0`, `006CD770`;
  disassembly, xrefs, nazwy i tagi również działają;
- fallback headless nie jest już potrzebny do dekompilacji;
- archiwum przed zmianami: `build/ghidra-cm-pre-g0.gar` (103 MB).

## Live

- proces gry żyje (CrossOver/wine, kopia `build/runtime-game`);
- **sterowanie grą działa** po nadaniu uprawnień macOS: `screencapture` i
  `SendInput`; dotarto do `Next Match: HSV (Away)` i ekranu wyboru składu,
  ale nie do kickoffu (kontuzjowani w XI) — [raport](experiments/g1-live-control-progress.json);
- EXE i zapis zgodne z manifestem (`0c78e7da…`, `f24ab61a…`);
- ostatni pełny pomiar: 77 wywołań, 80 RNG, 0 różnic;
- wcześniejszy crash `0xC0000005 @ 0x0090C510` — przyczyna otwarta;
- brak śladu pełnego meczu.

## Znana czerwień

- **case 63** z zachowanego korpusu `ee5a7e9b…`: `outgoing argc` 9 vs 0.
  Nie jest to regresja seed-0; parametrów generacji korpusu nie udało się
  odtworzyć. Wraca przy T12 (`006CD770`).
- **dekompilator GUI** — obejście: headless.

## Następne zadania

1. **Ciało defaultu `00710ABD..00713CC5`** (3 359 instrukcji) — port etapami
   z granicą na kolejnym nieportowanym adresie; odblokowuje 55 jednostek.
2. `007103E0` (pełne ciało), `00700BD0` (strzał), `00702050` (commit).
3. `0070A910`/`0070C040` (bramkarz) albo jawne granice w śladzie.
4. `006F5810` — dopiero gdy daty/kontrakty będą dostępne (etap 6).
5. **55 jednostek** + 20 akcji end-to-end + C9 (kolejka, 5 minut).

Ocena sesji: [GATE-ASSESSMENT-2026-10-26.md](GATE-ASSESSMENT-2026-10-26.md).

## Linki

[Audyt](AUDIT-2026-10-25.md) ·
[TODO wykonawcze](TODO-EXECUTION.md) ·
[Critical path](CRITICAL-PATH.md) ·
[Backlog](BACKLOG-STAGE5.md) ·
[STAGE-5-TODO](STAGE-5-TODO.md#L1559)


## Runda 60 — zamknięcie sesji (2026-10-26)

- Ostatni commit sesji: `15958b8`; drzewo czyste; `make audit` 21/21.
- Pętla `006B98C0`: **25/50 (50%)** ported, 3 partial, 7 granic błędów.
- 55 jednostek: zegar 0→55, każda staje na `006CFE10` (wykonanie akcji).
- `00713FC0` domknięte end-to-end; `00716630` (drabinka/efekty/komentarz/
  kolejka) i `00714D40` prefiks sportowane.
- **G2 otwarta** (dispatcher/`00710ABD..`, `cm_action_entry`), **G3
  rozpoczęta** (20 akcji + kolejka w pętli). Bez podnoszenia bram.
