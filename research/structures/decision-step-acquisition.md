# Decision-step debugger acquisition

The tracer in `tools/runtime_probe/trace_decision.c` captures entry `007110BB`
and exclusive normal/mode-4 exits `007111F9` / `00711339`. It observes raw
pressure results at `00711118`, RNG entries at `0090CFC0`, and original root /
recursive returns at `007111AE` / `0090D073`. RNG breakpoints are enabled only
while a captured invocation is active. Actual nested calls are paired with a
LIFO stack and emitted in entry order, including parent after-state.

Acquisition reads the entire 64 KiB match, 768 frame bytes, external fixture,
external word tactics, complete linked-list payloads and RNG globals at entry
and exit. Lists are checked for payload size, count, previous/next links and
tail identity. This bounded reader accepts at most 64 list entries; larger or
invalid lists fail capture instead of being truncated or replaced with empty
lists. The decoder checks whole-match preservation outside subject+29,
fixture/tactics preservation, x87 CW/TOP and stack/subject identity.

The raw trace retains machine pointer bits. Normalization follows v3: player
and match pointers become logical identities; frame return address and list
pointers receive canonical representations. Explicit null pointers in unused
cell slots normalize to index zero; a null used candidate is rejected. This
rule never supplies missing memory. Other bytes, including unknown frame
locals, remain unchanged in the trace.

## Controlled original-code test

Run:

```
python3 tools/runtime_probe/run_decision_trace.py --self-test
```

The wrapper generates an ignored include directly from the tracked native
oracle, changing only include paths, its entry name, and a readiness hook.
A suspended child maps the original executable and runs the existing full
original-code corpus. The debugger observes its first 64 invocations and
then detaches; the child completes all 3,072 cases normally. Captured complete
v3 records are independently compared with the native binary oracle output,
then replayed twice in Odin.

[Report](../experiments/decision-tracer-self-result.json): 64 pairs, zero
trace differences, 34 RNG calls including 14 recursive calls, seven mode-4
exits, ten nonempty input lists and 66 appended copies. Repeat Odin output is
identical. This is a controlled acquisition test, **not match coverage**.
The relocated oracle's RNG observer introduces a shared callback return site;
the self-test discovers that address, whereas live acquisition uses the two
fixed original return sites. Successful self-test does not prove those live
paths have executed.

## Live prerequisites and operation

`run_decision_trace.py --label decision-live-01 --calls 100` verifies original
and copied EXE hashes, source/test identity, resolved isolated module/CWD,
seven instruction fingerprints and the full original RNG table. It attaches
unarmed. After the ordinary match phase is visually confirmed, create the
printed `.arm` file. An `.arm.stop` file requests clean termination between
invocations. The wrapper independently verifies restoration of all seven
instruction bytes and the same process identity after detach.

Run `check_decision_capture.py decision-live-01` only after a complete trace
and successful cleanup. Report the measured branch/clock coverage separately
from the synthetic corpus; do not imply a full match or continuous simulation.

## Current interruption

The old Arsenal–Bolton process no longer existed when work resumed. Its
minute-19 pause is not recoverable from the earlier memory observations.
A new isolated process was launched, but the available native UI tool could
not bind its Wine window (`Invalid app` / app binding timeout). No ordinary
match phase was verified and no new decision live equality is claimed.
The new process has not been armed for decision capture.

Test podłączenia/odłączenia do nowej izolowanej kopii (bez uzbrajania):
0 przechwyconych wywołań, poprawne odłączenie, siedem instrukcji bez zmian
i ta sama tożsamość procesu. [Raport](../experiments/decision-idle-smoke-result.json).
