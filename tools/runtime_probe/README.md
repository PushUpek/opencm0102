# Full-process startup probe

This tool inspects a deliberately launched local CM test process. It does not
start the game or interact with its windows. It reads the executable path,
32-bit PEB current directory/command line, PRNG globals and thread contexts.
Each thread is briefly suspended individually and resumed after GetThreadContext.
The result is not a globally atomic snapshot.

For diagnosis it also reads the first 1024 bytes of each suspended thread's
stack, emitting only words in the CM code-address range as candidates. These
values can include ordinary data; they are not an unwound or verified call stack.

Use the separate `cm-analysis` CrossOver bottle, with its installation registry
Location redirected to the workspace copy (`build/runtime-game`). See
`research/experiments/runtime-isolation.md` for preparation and observed limits.
Never assume that `--workdir` alone isolates CM data: original WinMain can replace
it using the registry.

With exactly one test CM process already running in that bottle:

```bash
python3 tools/runtime_probe/run.py --bottle cm-analysis
```

The runner compiles an x86 helper, checks original/copy EXE hashes, checks the
loaded module and current directory, takes two snapshots and records
`research/experiments/runtime-startup-result.json`. It requires MinGW and
CrossOver permissions to run Wine outside the filesystem sandbox.

The C helper optionally accepts a Windows PID; without it it requires exactly
one `cm0102.exe` in the bottle. It performs no remote-code injection, window
inspection, input simulation or file writes in the target process.

A measured startup control word is evidence for that observation only; it does
not establish the control word during a match or validate UI labels. The runner
is local-workspace-specific and intentionally fails if isolation paths differ.

## Read-only match prefix capture

```bash
python3 tools/runtime_probe/capture_match.py --self-test
python3 tools/runtime_probe/capture_match.py --bottle cm-analysis
```

The first command creates a controlled fixture in a helper process. A child
helper reads its parent and writes a binary prefix and JSON description in
`build/`; the parent compares all 50,389 bytes. It also tests each pointer and
side/slot rejection, an invalid address, discovery, and scan budget exhaustion.
This is a test of the collector, not of a live match.

The second command requires an already-running isolated CM process. It verifies
module and CWD with the existing probe, then scans committed private readable
memory, bounded to 256 MiB. It requires exactly one initialized candidate and
rejects budget exhaustion or unreadable regions. It never launches the game,
sends input, injects code, or writes target memory.

A candidate must have all four internal tactic pointers and the correct
match self-reference, side and slot in each team's first player object:

- `M+8EBC/8EC0/8EC4/8EC8 -> M+930F/ABF2/9330/AC13`;
- players at `M+4796`, 40 records of `1BE` bytes;
- first player of each side: `+19E=M`, `+27=side`, `+19=0`.

Capture covers only `M..M+C4D4`; it includes the 40 inline player objects and
both tactic tables. It does **not** capture external staff, player, club or
relationship records, so it cannot yet feed the complete Odin API by itself.
Only initialized first-player records matching this fingerprint are recognized.
The prefix is read twice without suspending the process. Byte equality is
reported, but does not establish atomicity or identify a GUI screen.

Successful live runs write `build/live-match-prefix.bin` and `.json`, plus
`research/experiments/live-match-capture-result.json`. The self-test writes
`research/experiments/match-capture-self-test.json`. Failed live runs leave
previous successful reports unchanged; check timestamps before interpreting them.

Path isolation resolves the loaded module through the bottle's `dosdevices`
symlinks and compares the canonical local EXE path. Thus a `Y:` alias of the
same copy is accepted; matching a filename suffix alone is insufficient.
`check_capture_paths.py` tests eight accepted/rejected path cases without
accessing a real bottle. It also runs as part of `--self-test`.

Each completed scan writes `research/experiments/match-scan-result.json`,
including a scan with zero candidates. No live-capture success report is
created unless exactly one valid candidate was captured.

## External records from the captured match

```bash
python3 tools/runtime_probe/capture_records.py --self-test
python3 tools/runtime_probe/capture_records.py --bottle cm-analysis
```

The collector follows the existing prefix's `+69/+6D` player-object pointers
to 110-byte staff and 70-byte player records. It also reads the fixture at
`M+4792` through `+41`, and the two club pointers at fixture `+1C/+20`
through club `+244`. Club data is a bounded prefix, not a complete object.
Every read is repeated; the entire collection is repeated after traversal.
All 40 inline objects must still equal the captured prefix, including their
external pointers. Original/copy hashes, PID and canonical process paths are
checked. Equality across sequential reads does not establish atomicity.

The native reader permits at most 128 records, each at most 4096 bytes,
and emits no result on an invalid plan or failed/unequal read. Its self-test
checks an exact 4096-byte controlled buffer and rejects an invalid address;
the Python runner also checks eight invalid plans/process cases.

Successful runs save raw records only to ignored `build/live-match-records.json`;
the tracked `live-match-records-result.json` contains addresses, sizes and hashes.
The self-test writes `record-collector-self-test.json`. These records are an
input collection step. Relationships, managers, session tables and the PRNG
stream remain to be collected before complete refresh API replay.

## Relations, manager and selector session dependencies

```bash
python3 tools/runtime_probe/capture_session.py --bottle cm-analysis
python3 tools/runtime_probe/check_session_capture.py
python3 tools/runtime_probe/replay_source_selector.py
```

The first command requires the earlier prefix and external-record capture.
It gathers relation prefixes at staff `+65`, club human/manager pointers,
leader data at match `+904D+side*D0`, the relevant session window from
`+9A01` through `+9AD1`, regular/alternate selector rows and the staff IDs
referenced by those rows. It verifies the entire earlier capture before and
after traversal, including the fixture pointer and both leader pointers.
Each record is read twice and all collected records are read again afterward.
Per-call limits remain 128 records of at most 4096 bytes.

This collector handles regular clubs and rejects affiliate/parent paths.
The observed staff threshold is **not** an allocation bound: Waterford's
generated staff indices extend above it. Collection bounds physical indices
independently and requires successful native reads. Raw records remain in
ignored `build/live-match-session.json`; the tracked report contains their
hash, addresses, sizes and decoded selector cases.

The offline traversal check uses the saved fixture and rejects six mutated
inputs. The replay command executes the original row/slot selector in a private
mapped PE, relocates its pointers to buffers holding captured rows/IDs, and
compares four real cases with Odin. It neither injects code into the game nor
executes the full attribute refresh. Links, database rows and PRNG tracing
remain separate work.

## Link records and source-helper replay

```bash
python3 tools/runtime_probe/capture_links.py --bottle cm-analysis
python3 tools/runtime_probe/check_link_capture.py
python3 tools/runtime_probe/replay_refresh_source.py
```

The collector reads 79-byte per-staff database rows below the classification
threshold and the referenced 80-byte link records. Negative first indices
suppress the second entry, matching the original lookup. It also records all
82 runtime alias pairs, the three alias-country IDs, the club database pointer
and the raw current date. The earlier inline/external/session capture must
remain byte-identical before and after traversal. New records are read twice,
then the complete new collection is read again. Raw data is saved only under
ignored `build/live-match-links.json`; the tracked report holds metadata/hash.

The offline test verifies the captured traversal, oversized-index rejection
and the absent-first-link rule. Replay runs 004CF5F0, 0053CE90 and 006EBD70
in a private PE against Odin for all 31 populated player objects, at explicit
PC24/53/64. Only direct-link and staff-threshold routes are admitted; alias
entry is rejected before execution. Link indices/pointers are relocated to
local buffers; record contents and source inputs are preserved. The verified
date-helper CRT initialization bypass is used. This does not trace the live
game's control word/calls or replay the complete attribute refresh.

## Remaining context and full API ingestion

```bash
python3 tools/runtime_probe/capture_context.py --bottle cm-analysis
python3 tools/runtime_probe/check_context_capture.py
python3 tools/runtime_probe/run_refresh_input.py
```

Context collection reads the fixture competition through `+6A`, related-club
and staff-country IDs, special competition/country globals, CRT mode and PRNG
globals. It reads all 51,000 table entries and requires the established target
table hash. The full earlier 50,389-byte match prefix and all prior external
records must still match before and after collection. New records are read
twice and the complete set is read again; sampled PRNG globals must remain
unchanged. This is a stable sequential observation, not an atomic snapshot.
The offline check rejects six invalid state/table mutations.

`build_refresh_input.py` converts the captured records into explicit Odin API
values for the 22 on-pitch players. The scope is regular clubs with the observed
direct-link/staff-threshold routes; affiliate graphs are rejected. Actual
pointer values are retained as relation identity tokens. The raw current date,
source players, selector rows, masks/flags, session status, manager data,
competition context, link data and PRNG state/table are carried through.

`run_refresh_input.py` builds and runs `tools/run_live_refresh`, checks the
adapter against 93 original source-helper observations, and executes the full
API for 22 players × PC24/53/64 × update=false/true. Every call starts from the
same captured input/state; calls are independent, not a simulated live order.
A second complete run must produce identical output. The 34 float outputs are
stored as raw bits alongside 63 derived inputs/outputs, auxiliary/roll bytes,
penalty/counter and final PRNG state in ignored `build/`.

Tracked reports: `live-match-context-result.json`, `context-collector-checks.json`,
`live-refresh-input-result.json`, `live-refresh-api-result.json`.
Successful API execution and repeatability do **not** establish equality with
the original full caller. That differential replay and the live x87/PRNG
call-order trace remain open.

## Complete original-vs-Odin replay of the saved match

```bash
python3 tools/runtime_probe/replay_refresh_caller.py
python3 tools/runtime_probe/check_caller_build.py
```

This stage runs entirely offline. It verifies all capture/input hashes and
rejects conflicting overlapping captured bytes before building a binary pack.
The optional `CM_LIVE_REPLAY` mode of the established caller harness reserves
captured dynamic address ranges in its own process, failing on collisions.
It copies saved dynamic records at those addresses to preserve pointer
identity; module globals/table are copied into the private PE, with PRNG
pointers rebased. Every call restores all saved regions. The current object
uses a padded private copy for the existing diagnostic hooks.

The full original caller executes for 22 players × three explicit precisions
× two update arguments. Comparison covers 213 values per call: 34 float bit
patterns, 63 derived inputs and 63 outputs, penalty/counter, 10 auxiliary and
10 roll bytes, 14 roll bounds/results each, and three final PRNG state values.
Both original and Odin runs repeat identically; a single-bit output mutation
must be detected. `live-refresh-caller-result.json` records the result.

`check_caller_build.py` compares all five content sections and symbol-resolved
relocations of the default synthetic build against baseline commit `548ef6b`.
This verifies that adding the optional mode leaves that build unchanged;
it does not claim a fresh run of the entire synthetic corpus.

The differential result is limited to this pre-kickoff regular-club snapshot.
Calls reset to the same observed state; no real call order or entry-time x87
mode is inferred. The remaining live x87/PRNG trace still needs the game.

## GUI diagnostic helpers

`game_windows.swift` lists only visible CM windows through macOS CoreGraphics.
A verified window number can be captured with `screencapture -x -l NUMBER`
into `build/`. Window numbers must be refreshed when the window is recreated.
`window_probe.py` verifies process isolation and reports native WinAPI HWNDs;
its GDI capture currently fails for this CrossOver game, so do not treat its
capture flag or window presence as proof of visible content.

`game_input.c` accepts PID,HWND and click/drag/text/key arguments, verifies
the game title/ownership/visibility, then focuses the window and sends input.
It moves the real host cursor. Use fresh screenshots for coordinates and
verify results after each meaningful step; never replay a stored navigation
sequence across unknown screens. Text is bounded printable ASCII, sent with
120ms spacing. The tested GUI flow is in `tactic-gui-result.json`.


## Bounded live refresh trace

`python3 tools/runtime_probe/run_trace.py --self-test` checks two software
breakpoint modes (32 ordered hits, x87 and successful child continuation).
Hardware breakpoints produced no hits under this CrossOver setup.
`--launch` requires no existing game and starts only the hash-verified isolated
copy under a debugger. It remains unarmed until `build/trace-arm.txt` exists.
Create that marker at an identified match-preparation screen, then continue
through the GUI. Software mode temporarily patches four process instructions;
it restores them and detaches after 22 on-pitch callers. EXE files are unchanged.
Do not describe this as read-only collection or a timing-neutral trace.

`check_live_trace.py` validates matching caller/refresh entries, side/slot order,
x87 precision/rounding, each observed PRNG pre-state and caller end-state,
and the 14 terminal helper call sites. It uses the separately captured table
and requires the identity/cleanup evidence in `build/`. PRNG return values are
predicted, not directly sampled. `check_trace_model.py` independently compares
that transition model with 1,848 original draws from the earlier offline replay.

Measured Arsenal–Liverpool preparation: 22 calls, 308 bounded entries,
374 x87 samples all 0x027F, zero state/order mismatches. Four restored bytes
were independently read after detach. See `live-match-trace-result.json`.
This covers preparation before lineup confirmation, not in-play refresh,
substitutions or a whole-match/all-thread trace. Raw trace, screenshots, table,
identity and cleanup evidence remain under ignored `build/`.

### Attach for in-play measurements

`python3 tools/runtime_probe/run_inplay_trace.py --self-test` checks launch,
detach and attach against controlled children (48 ordered hits, x87, child exit).
The attach test also exercises Wine's additional `ntdll!DbgBreakPoint` event.
`--attach --label inplay-01 --calls 22` attaches unarmed to the single existing
hash-verified isolated game. Both the Python wrapper and C tracer check its
module/CWD; the C side also checks the supplied thread belongs to that process.
This mode accepts only the existing Z: isolated path. It does not restart the game.

Use a fresh label. The wrapper saves `<label>.identity.json`, then waits for
`build/<label>.arm`. Create this marker only after verifying the intended GUI
phase. The trace also records caller return addresses and complete 0x1A2-byte
player prefixes at caller entry/exit. These prefixes do not include all external
API inputs and do not by themselves establish replay equality. Preserve the
separate preparation reports; the old checker assumes preparation order and
must not be applied unchanged to arbitrary in-play calls. Independently verify
the four restored bytes after detach. Software instrumentation changes timing.

`python3 tools/runtime_probe/check_inplay_trace.py` validates the separate
`inplay-01` trace: caller-local PRNG transitions, observed order/sites/x87,
entry/exit player prefixes, identity and independently restored bytes. It
replays `006F44A0` in Odin using captured post-refresh inputs and compares
10 output bytes, 14 observed bounds and three final PRNG fields per call.
It does not reset the RNG across distinct live callers or claim to record
intervening calls outside refresh. The second tactical batch ends at slot 9
because of the 22-call limit. The game is paused at minute 5 after detach.

For a distinct paused in-play snapshot, `capture_inplay_snapshot.py` reuses
the dependency walkers and rereads the entire collected set before writing
`build/inplay-snapshot.json` and `build/inplay-refresh-input.json`. It requires
the existing trace PID/match and a stable paused game; it is not an atomic
entry-time debugger capture. `replay_inplay_snapshot.py` compares the full
caller in private PE/Odin processes on those inputs (132 independent variants,
28,116 values), without replacing the preparation reports. The explicit
`--captured-snapshot` mode of `run_live_refresh` permits this bundle without
the old snapshot's 93 separate source checks; the full original caller supplies
the independent comparison. The default runner still requires those checks.

### Clock, period boundaries, and exact caller-entry capture

`sample_clock.py --label NEW --phase DESCRIPTION --samples 40 --interval-ms 250`
uses the read-only collector with an operator-supplied GUI phase. It records
the contiguous clock block and separate PRNG reads; this is polling, not an
atomic trace. See `research/functions/match-clock.md` for measured limits.

`run_period_trace.py --self-test` validates the controlled period fixture.
`--attach --label NEW --boundary 495` (or 990) attaches unarmed. Create the
fresh label's `.arm` marker only near the intended boundary. `.arm.stop`
requests a clean detach while inactive. The four software breakpoints record
period entry, nested RNG/refresh entries and immediate return. Independent
cleanup verifies restored bytes and the table hash. `check_period_trace.py`
checks the two recorded scenario types and requires fresh GUI evidence;
the current 990 checker specifically expects the observed direct-to-penalties
branch, not every possible end-of-regulation outcome.

`run_entry_capture.py --self-test` validates attach and two capture gates.
`--label NEW` attaches unarmed for one real caller. At entry and final-output
boundary, the native tracer holds the debug event for up to 120 seconds while
the Python reader captures dependencies/output and acknowledges each gate.
Game threads remain stopped during each walk. The entry collection is reread
in full before adaptation. Do not reuse labels or stale gate files.
`check_entry_capture.py --label entry-call-01` selects the observed precision
and update argument, compares 122 modeled final outputs and 14 observed RNG
bounds, checks PRNG transitions, repeated Odin output, a bit mutation and
independently restored instructions. No live equality is claimed for the other
five variants generated by the driver. See `research/functions/entry-caller-replay.md`.

### Nearest-candidate live trace

`run_selector_trace.py --self-test` verifies sixteen calls at two dynamically
captured return sites, alternating AL, x87 and successful child exit.
`--label NEW --calls 100` attaches unarmed to the exact isolated module/CWD.
At an independently verified ordinary-match screen, create `build/NEW.arm`.
The tracer records `006C3010` entry inputs, twenty selected-side candidate
records, original-memory resolved tactical word, immediate-return AL, x87 and
PRNG. It permits the four known main-loop returns and rejects nested/foreign
thread hits. `NEW.arm.stop` requests clean inactive detach; the wrapper
independently checks all five instruction sites after detach.

`check_selector_trace.py --label selector-live-01 --gui selector-match-ready.png selector-observing.png selector-final-state.png`
replays all recorded calls in Odin, verifies caller/order/identity/clock/PRNG,
checks a result mutation and reports only witnessed words, callers and inferred
branches. The native capture resolves tactical pointers; the port consumes
explicit values. See `research/functions/nearest-candidate.md` for scope.

### Minimum-distance trace and bounded dispatcher preparation

`run_minimum_trace.py --self-test` verifies sixteen known ST0 results at TOP
6/7 and two dynamic returns. `--label NEW --calls 40` attaches unarmed;
create `build/NEW.arm` only after verifying the intended ordinary-match phase.
It captures twenty candidates with original-memory resolved tactical words,
side/target/include-busy, x87 register bytes/status/control word and PRNG.
`check_minimum_trace.py --label minimum-live-01 --gui minimum-tactics-return.png minimum-observing.png`
uses the fixture-verified physical TOP slot, rejects unsupported ST0 formats,
compares exact float32 bits in Odin and checks mutation/cleanup evidence.
The measured forty calls cover only return `0071106E` and include-busy=1.

`tools/penalty_oracle/run_spatial_preparation.py` executes the original bounded
dispatcher span in a private PE, with an exit-capture trampoline. It checks
whole match/tactic buffers and private PRNG globals unchanged, repeated output,
x87 TOP and control word. This is not injection into the running game.
`check_spatial_step.py` compares 909,792 original cases (two outputs each),
234 versioned original/Odin records, first-difference mutations and missing
data rejection. `spatial_step_trace.py EXPECTED ACTUAL` is the strict v1 CLI;
exit 0 is equal, 1 is divergence, 2 is invalid input. Use the validated Python
front end before the internal `run_spatial_step` Odin runner. There are no
RNG calls or persistent writes in this selected preparation span; it does not
execute a whole action. See `research/functions/spatial-preparation.md`.

### Spatial decision and persistent role-cache effects

`tools/penalty_oracle/run_role_cache_step.py` executes original instructions
`00711046..007110BA` and all their dependencies in private PE memory. Its
12,288-case corpus includes complete inputs and normalized pointer/slot outputs,
PC24/53/64, targeted edge cases and identical repeat. It checks whole match
memory outside the allowed caches/slot bytes, tactics, PRNG, scratch zero locals
and x87 TOP/control. `check_role_cache_step.py` compares 1,044,480 scalar outputs
and 240 strict v2 records; mutation/missing-field/order/repeat checks retain v1
compatibility. Changes describe net differences sorted by offset, not an
instruction-level store journal. This closure has zero RNG calls and no clock
reads; those facts do not validate later RNG paths or a full match action.

`run_role_cache_trace.py --self-test` verifies sixteen pairs at fixed entry/exit
breakpoints using known full input/output bytes and cache/slot effects in a
controlled child. The fixture validates acquisition, not the game logic (the
private PE corpus provides that). `--label NEW --calls 100` attaches unarmed to
the exact isolated module/CWD. After independently verifying an ordinary match
phase, create `build/NEW.arm`. `NEW.arm.stop` requests clean inactive detach.
The tracer captures full used inputs, output locals/return pointer, final caches
and slots, clock metadata, x87 and PRNG. It rejects foreign roster pointers and
unexpected writes in the captured 64 KiB match; the wrapper independently checks
both patched instruction bytes restored after detach.

`check_role_cache_trace.py --label NEW --gui BEFORE.png AFTER.png` replays every
live pair in Odin, compares v2 traces, verifies repeated Odin output, mutations,
identity and cleanup, and reports observed sides/results/net changes. Calls are
replayed independently: intervening unported dispatcher work is not a simulated
sequence. See `research/functions/role-cache-step.md` and
`research/structures/spatial-step-trace-v2.md` for the boundary and contract.

## Flag block and autonomous match control

`trace_target_flags.c` captures006C949B..006C955D and scoped RNG/geometry
helpers. Run `run_target_flags_self_test.py` before a new collection.
The832-byte live rows include raw inputs, output flag, ordered RNG and states.
`audit_target_flags_live.py --pid PID --tid TID` accepts only7/7 restored
instructions,error0 and successful detach. `--diagnostic --trace PATH` writes
an explicitly unaccepted report for a process that exited before cleanup.
The collector now logs forwarded exceptions and process exit codes.

The first live attempt ended near90min with process exit and unknown cause.
A new friendly collected32/0 with clean detach and continued live GUI.
See `research/functions/action-target-flags.md` and the autonomous-match-control
report for screenshots and bounds. Always refresh current game identities;
GUI coordinates are observations, not a reusable blind action sequence.

## Candidate classification observation

`trace_target_classify.c` observes006C9613..006C978D or rejection006C986B.
Run `run_target_classify_self_test.py` with `PYTHONPATH=tools/penalty_oracle`
before collecting. It validates10 restored instructions and child completion.
The842-byte rows include raw candidate/context,role word,conditional nested RNG,
score and command. `audit_target_classify_live.py --pid PID --tid TID` accepts
only a clean10/10 restoration and detach. This is classification,not full
selector or final winner observation. See `research/functions/action-target-tail.md`.


### Skutek po wyborze `006F56C0`

`trace_selection_effect.c` obserwuje wejście i dwa wyjścia helpera w izolowanej
kopii gry; zapisuje cały rekord gracza przed/po i stan PRNG. Trzy tymczasowe
breakpointy są przywracane przed odłączeniem. Najpierw uruchom
`python3 tools/runtime_probe/run_selection_effect_self_test.py`; analiza
zakończonego śladu: `python3 tools/runtime_probe/audit_selection_effect_live.py`.
Self-test nie jest pomiarem meczu. Wynik live i granice zakresu opisano w
[kontrakcie](../../research/functions/action-selection-effect.md).


### Prefiks `006CFE10..006CFEAC`

`trace_severity.c` zapisuje surowe argumenty,PC,locals i uporządkowany PRNG.
Przed użyciem w grze uruchom `python3 tools/runtime_probe/run_severity_self_test.py`.
Audyt zakończonego pomiaru: `python3 tools/runtime_probe/audit_severity_live.py`.
13 breakpointów jest przywracanych przed odłączeniem. Prefiks nie obejmuje
późniejszych odczytów recovery ani zdarzeń; granice w
[kontrakcie](../../research/functions/selector-severity.md).


### Diagnostyka procesu po nieudanym pomiarze ryzyka

`risk_process_state.c` otwiera wyłącznie prawa query/read. Sprawdza dokładną
ścieżkę izolowanej kopii EXE, `CheckRemoteDebuggerPresent`, kod wyjścia
oraz8 bajtów przy adresie wyjątku i17 miejscach kolektora. Nie podłącza
kolejnego debuggera i nie wznawia/zatrzymuje procesu.

```
i686-w64-mingw32-gcc -O2 -Wall -Wextra -Werror -Wno-unused-function -Wno-misleading-indentation tools/runtime_probe/risk_process_state.c -lpsapi -o build/risk_process_state.exe
wine --bottle cm-analysis --no-update --no-gui build/risk_process_state.exe 208 > build/risk-process-state.json
python3 tools/runtime_probe/audit_risk_process_state.py
```

PID208 opisuje konkretną obecną sesję;przed użyciem wybierz aktualny PID.
Audyt odczytu porównuje kod z chronionym hashem PE i zapisuje raport
`research/experiments/risk-process-state-result.json`.
Obecność debuggera i przywrócone instrukcje nie oznaczają,że przyczyna
wyjątku została naprawiona albo że gra reaguje na wejście.

## Pełny kierunek006CFC60/006E9820

`prepare_direction_collector.py` generuje kolektor na sprawdzonej pętli debuggera
z `trace_first_risk.c`. Wejścia to surowe rekordy obu graczy, kontekst meczu,
staff/sędzia/taktyka/klub, faza i PRNG. Żaden wynik helpera nie jest wejściem portu.
RNG jest obserwowany tylko podczas aktywnego wywołania, z obsługą rekurencji.
Format: magic314C4446, liczba rekordów, rozmiar133874; tabela51000×i32 osobno.

```sh
python3 -B tools/runtime_probe/run_direction_complete_self_test.py
python3 -B tools/runtime_probe/prepare_direction_collector.py
/opt/homebrew/bin/i686-w64-mingw32-gcc -O2 -Wall -Wextra -Werror \
  -Wno-unused-function -Wno-misleading-indentation -Itools/runtime_probe \
  -Wl,--disable-dynamicbase build/trace_direction_complete.c -lpsapi \
  -o build/trace_direction_complete.exe
# Uruchomienie w cm-analysis: trace_direction_complete.exe PID TID TRACE STOP
# Gra musi być we właściwej butelce i zweryfikowanym runtime-game.
python3 -B tools/runtime_probe/audit_direction_complete_live.py
```

Self-test używa osobnego procesu z oryginalnymi instrukcjami i wymaga jego
normalnego zakończenia. Po live audyt sprawdza wszystkie56 zakresów instrukcji
(8B każdy), brak debuggera, niezmienione EXE/zapisy i odtwarzalność wyników.
Nie należy wnioskować o zgodności całego callera lub pełnego meczu.

## Shared loop-entry fixtures (2026-10-26)

`python3 tools/runtime_probe/restore_loop_scenarios.py` verifies the committed
archive and each raw member before restoring `build/` inputs and regenerating
canonical replay corpora. Existing differing files are preserved with an error.
It does not attach to a game. See `research/LOOP-LIVE-2026-10-26.md` for the exact
live/private/synthetic provenance and boundaries. Run `make loop-linked-live`
for the held live prefix, `make loop-linked-replay` for the private continuation,
and `make loop-recovery-fixture` for the explicitly synthetic recovery graph.
None constitutes a completed tick or G2/G3 acceptance.

### Continuous loop cycle (2026-10-27)

Run `python3 tools/runtime_probe/restore_loop_scenarios.py` to verify all four raw
archives and reconstruct canonical corpora. The 2026-10-27 archive includes a
new held live root plus read-only choice dependencies; synthetic composites and
precision variants retain explicit provenance. Private original-code replays
use `replay_loop_graph.py LABEL --neighbor-step` (or an earlier checkpoint).
`--neighbor-step` compares each reached original f80 neighbor score and checks
observer/non-observer equivalence before comparing Odin. The reached input uses
flags 2 and three cells; flags 3 and a complete tick remain unvalidated here.
See `research/LOOP-CYCLE-2026-10-27.md` for the scope of each checkpoint.


### Action execution in the shared root (2026-10-27)

The additional `loop-action-2026-10-27.zip` manifest stores 153 raw files for
19 continuous checkpoints/precision variants. The restore tool verifies it and
regenerates all replay inputs. A clean temporary restore matches 76/76 replay
files and refuses to overwrite a differing local input.

Fresh isolated x86 comparison:

```sh
PYTHONDONTWRITEBYTECODE=1 python3 tools/runtime_probe/replay_loop_graph.py loop-choice-live-20261027 --accept-rank
PYTHONDONTWRITEBYTECODE=1 python3 tools/runtime_probe/check_loop_continuation_guards.py loop-choice-live-20261027-accept-rank
```

The cumulative profile runs through dispatcher ranking, actual five-argument
`006FA250`, busy increment, seven-argument `006FAD40`, distance/direction and
the reached action-0x3C ranking. It stops at `006FB4D2` before the selector
call for command 0x6C. Earlier checkpoints: `--neighbor-resolve`, `--random-score`,
`--score-gate`, `--score-flags`, `--direction-score`, `--final-margin`,
`--late-random`, `--rank-step`, `--pick-step`, `--action-route`, `--action-call`,
`--action-busy`, `--accept-prefix`, `--accept-score`.

The native capture compares 73 initialized locals/ABI/neighbor values, all
canonical state bytes and 466 ordered RNG entries. PC24/64 are synthetic
variants, each independently executed in the original. Guard checks detect
77/77 corruptions. The zero/no-extra-flag branches and state-zero ranking are
the reached scope; unported branches remain explicit boundaries. Acceptance,
a full root tick, 55 completed units and G2/G3 are still open.


### Caller-qualified selector and risk continuation (2026-10-27)

`--action-cost` extends the same root through command0x6C selector rejection,
actual `006FB512 -> 006CFE10` recovery/risk, original parent return, carrier
release, weather correction and source+35 cost. It stops at `006FCE73`:
477 ordered RNG entries and zero state/local mismatches on PC24/53/64.
PC24/64 remain synthetic variants. Accepted candidates, selected events,
conditional commentary/refresh and further action branches remain boundaries.

Intermediate profiles: `--selector-init`, `--selector-factor`, `--selector-gate`,
`--selector-return`, `--action-risk`, `--risk-return`, `--action-effects`,
`--action-correction`. The new selector archive has 89 raw files / 11 labels.
All four archives restore cleanly: 508 raw and 255 replay files match.

A risk address can occur earlier in the root. New identities explicitly store
`checkpoint_caller=0x006FB512`; bit31 of the corpus row CW/flags word carries
that qualification. CW low16 and actual x87 control are unchanged. The native
checkpoint is armed only by the actual call, and earlier direction calls do
not stop at the caller-qualified address in Odin. The callee reuses its first
stack argument as scratch; at the risk checkpoint source identity comes from
the live ESI consumer rather than that overwritten slot.

Risk-return profiles compare their actual observed prefix locals and rerun
with both neighbor and risk observers disabled to verify unchanged state/RNG.
Guards detect 93/93 corruptions for `action-risk` (including lost caller scope)
and 92/92 at `action-cost`. See `research/LOOP-SELECTOR-2026-10-27.md`.

### Refresh context at a held loop entry

Use `--refresh-context --until offball` with `run_loop_entry_capture.py` to
capture the full refresh dependency graph before releasing the first root.
The collector writes `<label>.refresh-input.json` (raw source groups, decoded
reports and the existing refresh API bundle), and records its SHA-256 and
held-entry identity in `<label>.input.json`. It re-reads every dependency and
rejects changes during the hold. Missing records and unsupported source routes
fail explicitly. This option does not yet integrate refresh into the loop port.

Offline collector check using the saved `live-match-*` graph:

```sh
python3 -B tools/runtime_probe/check_loop_refresh_context.py
```

This checks 22 player cases and 502 records against the established input
adapter, plus rejection of a changed snapshot and a missing dependency. It is
not a new live capture or evidence that G2 is complete. Do not supplement an
old root with mutable records read after the match has been published.

Private native comparison of a newly captured held-entry context:

```sh
python3 -B tools/runtime_probe/replay_loop_refresh_context.py gates-live-20261107-refresh
```

This runs the existing value API and the original x86 caller on the same
snapshot, with PC24/53/64 and update false/true, then repeats the native run
and checks a single-bit mutation. It needs no attachment to a live game.
See [integration status](../../research/LOOP-REFRESH-INTEGRATION-2026-11-07.md)
for the remaining adapter work and the limits of the partial live trace.
The prefix checker accepts recorded tracer timeouts 16/22 only when every
saved root entry has a matching return and all breakpoint bytes were restored;
it still requires a final snapshot to accept a complete G2 window.

The mutable-arena adapter is now connected after the `+17` change in
`loop_action_effects`. Replay preparation verifies the held context, rebuilds
its value inputs from the raw records, and writes `.loop-refresh.json` bound
to the initial arena hash. The loop checker accepts this as its optional
tenth argument; the series runner supplies it automatically. Captures without
this context retain the explicit `006EECB0` boundary.

```sh
python3 -B tools/runtime_probe/check_loop_refresh.py gates-live-20261107-refresh
```

This compares the complete player record, both team counters and shared RNG
against private original execution in 264 calls. Half use the held snapshot;
half change mutable fields and RNG after binding. The latter are synthetic
coverage, not additional live roots. Unknown players or changed identities
remain unsupported. The adapter rejects a different initial arena and does
not reset the loop RNG to the captured seed.

## Formatter context and a bounded replay window

`capture_loop_formatter_context.py LABEL` reads commentary templates and font-5
metrics twice from the same isolated process after the trace. It verifies the
held definitions before and after reading. This collects immutable renderer
inputs; it does not reconstruct earlier mutable match state. Preparation checks
all recorded widths against the collected glyph metrics and includes ring
changes without renderer RNG.

The series checker additionally compares 40 `player+10A` bytes and 216 pitch-cell
counters when the trace contains them. Series format `0x34533247` carries these
observations after the clock/RNG and ring data. They are assertions in the
checker, never inputs to engine decisions.

```sh
python3 -B tools/runtime_probe/prepare_loop_prefix_window.py gates-live-20261107-refresh 55
python3 -B tools/audit/run_checks.py --only loop_refresh_prefix55_20261107 --hash
```

The prefix tool verifies source hashes, retains the original entry arena and
uses actual paired native returns. It creates no terminal arena or registry;
the checker reports `full_arena=false`. The current 55-root window matches
44,000 ordered RNG calls and 110 ring/physical samples. The longer trace first
differs at root 55, RNG site `00711EFC`, so this is not full G2 acceptance.
See [selection evidence](../../research/LOOP-G2-SELECTION-2026-11-07.md).

The G4 captures also provide a regression window for G2:
`prepare_loop_prefix_window.py g4-live-20261108n 14`, followed by
`run_checks.py --only loop_g4_live_20261108n_prefix14`. This preserves the
actual entry and 14 recorded returns (10,508 ordered RNG calls); it does not
invent a terminal arena or an initial event registry. Physical samples are
now compared in ordinary shorter series as well as full-match series.

`--direction-context` collects typed global/fixture records through
`capture_direction_context.py`. Prepare builds the synthetic `0xFF100`
descriptor from those records. That offset belongs to the replay arena;
reading `native_match+0xFF100` does not capture this descriptor.

`replay_loop_choice_state.py LABEL PREFIX` diagnoses an exported port choice
state against private original x86 using the held raw dependency graph and
the scenario's typed inverse pointer mapping. It reads `PREFIX-arena.bin`,
`PREFIX-config.json`, `PREFIX-frame.bin` and `PREFIX-result.json`, repeats the
native run and records hashes. Its result does not establish equality with
the live choice-entry state, which was not recorded. See
[new-capture evidence](../../research/LOOP-G2-NEW-CAPTURES-2026-11-08.md).


The first event/reserve pass of held `g4-live-20261108l` reached two complete roots (1657 RNG,
four commentary-ring and physical samples) and a longer 2233-draw prefix.
`run_checks.py --only loop_g4_live_20261108l_prefix2` checks the shorter window.
That pass stopped at 0070E0B8, whose continuation needed the original
interception callback distance argument. No live process is needed for replay.

`tools/penalty_oracle/run_loop_event_integration.py` checks the match adapter
against native event-loop outputs for standard and command-16/108 inputs,
including real registry mutations. `run_carrier_advantage_reserve.py` checks
the x87 reserve block at 006F2893. `run_shot_caller_abi.py` observes the six
arguments pushed by the real dispatcher, including its fifth argument from
frame+78; it does not execute the complete shot callee.
See [event/reserve evidence](../../research/LOOP-G2-EVENTS-RESERVE-2026-11-08.md).


`prepare_loop_partial_window.py LABEL` retains the held entry, complete native
root samples, the next root entry and the shared RNG prefix from a gate report.
Series magic 0x35533247 deliberately omits the final return sample. The checker
requires the explicit port boundary and verifies the boundary latch; this is
not another completed native root or a terminal full-arena comparison.
Current l replay: two complete roots and 2237 shared draws, stopping at 00703ECA.
See [shot prefix evidence](../../research/LOOP-G2-SHOT-PREFIX-2026-11-08.md).


The next outcome pass completes l/prefix3 (three native roots, 2253 root draws,
six ring/physical samples). Partial2255 additionally computes three caller draws
from original CFG text and preserved font metrics, compares seven samples and
stops before restart preparation at 006DF460. `prepare_loop_formatter_assets.py`
records the asset origins and verifies all 22 recorded template fragments; the
width outputs are never supplied to the replay. Full replay still needs the
missing restart coach/manager graph and current seed. See
[shot outcome evidence](../../research/LOOP-G2-SHOT-OUTCOME-2026-11-08.md).

### Complete player records in new G2 series

New `trace_loop_entry.c` root samples also include `players`: 40 consecutive
446-byte native records, hex encoded from the same read that supplies `p10a`.
This preserves energy, arrival and choice inputs at each actual entry/return.
It adds no breakpoint or read of the debuggee. Older captures without this
field remain supported by the existing replay tools.

`--restart-world` adds the bounded world/club/alias/story graph to an ordinary
series without changing its stopping condition to a half-time window.
For a new isolated kickoff, the complete ordinary capture is:

```sh
python3 -u -B tools/runtime_probe/run_loop_entry_capture.py --label LABEL \
  --until offball --series-units 165 --refresh-context --recovery --choice \
  --commentary --direction-context --restart-context --restart-calendar \
  --restart-world --event-registry --late-calendar --entry-timeout 900
```

Run the same options with `--self-test` first. The recorder attaches unarmed;
verify the visible kickoff before creating `build/LABEL.arm` and starting it.
It validates full-record lengths, their `p10a` projections and equality with
both repeated held snapshots. Then run:

```sh
python3 -B tools/runtime_probe/audit_full_player_capture.py LABEL
```

The audit retains exact byte changes between a return and the next entry.
Those changes are outside the observed root invocations; they do not alone
identify the responsible function or establish equality with the port.
