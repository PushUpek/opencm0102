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
