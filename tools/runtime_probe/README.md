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
