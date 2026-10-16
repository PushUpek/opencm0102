# First bounded dispatcher substep: opponent spatial queries

Target: the established `cm0102.exe` SHA-256. The selected 80-byte span has
24 original instructions, entry `00711046`, exclusive exit `00711096` in
`007109F0`. [Instruction and dependency export](spatial-preparation-static.json).

This is preparation within an action path. It does not select/execute the
whole action, emit a match event, change possession or advance the clock.
Earlier dispatch guards and later decision/event code remain outside scope.

## Inputs, outputs and complete bounded dependency graph

ESI identifies the subject; reads are side `+27`, x/y `+102/+103`, and match
pointer `+19E`. Subject side must be 0 or 1 in the port. SETZ selects side 1
for subject side 0, otherwise side 0. Both calls use the subject coordinates
and include-busy byte 1.

First call at `00711069`: `006C3950`, giving minimum opponent distance.
The original stores its float32 result at entry ESP+`60` (the instruction
uses ESP+`64` after pushing the next include-busy argument).
Second call at `00711091`: `006C3A00`, giving a weighted nearby count in AL.
These two values are the explicit substep outputs. No persistent match or
tactic state is written, and there are no RNG calls.

`006C3A00` is the only newly required dependency: 53 instructions, twenty-entry
scan, skip negative slots, skip exactly tactical word 1, and conditionally skip
busy candidates if include-busy is zero. Zero distance contributes 3; other
distances at most the exact double 1.5 at `00968940` contribute 1. The maximum
is 60. Word 3 is counted here but excluded by minimum's low-bit filter; these
rules must remain distinct. All geometry uses the original float32 lookup.

Both queries depend on `00717410 → 006C38C0` for tactical-word resolution
and on `006F09B0` for geometry. Together with these helpers, the bounded call
graph is complete. Pointer resolution is an adapter responsibility in Odin;
the port receives explicit candidate values. Parent dispatcher dependencies
are not thereby complete.

## Original execution and port

The private-PE harness enters the actual original dispatcher span, providing
ESI and scratch stack space. It executes both original calls and their original
relative-call dependencies. Five absolute dependency operands are relocated.
A jump at the exclusive exit captures the already written float32 local and
AL, then returns to the harness; it does not execute the following dispatcher
instructions. The shared loader also patches an unused penalty fragment.
No running-game injection or game EXE modification is involved.

Thirteen fixtures cover role filtering, inactive/busy entries, slot 11/null
match role resolution, final candidate, a zero-distance second candidate and
all twenty opponents at target. Both sides, all 108×108 candidate/subject
coordinate pairs, PC24/53/64: 909,792 original cases, identical repeat.
Entire match/tactic buffers and private PE PRNG globals are checked unchanged
for every case, as are x87 TOP and control word.

The Odin substep and the new weighted-count dependency agree on both outputs:
**1,819,584 comparisons, zero mismatches**. Independent single-bit mutations
of the float and count are detected. The schema/comparator also matches 234
representative original/Odin traces, repeats Odin identically, rejects six
missing-field cases and detects changes to query observations, outputs, RNG
state/calls, state changes and record order. A two-error check verifies that
the earlier record is reported. [Format](../structures/spatial-step-trace-v1.md).

Reports: [original](../experiments/spatial-preparation-original-result.json),
[port and comparator](../experiments/spatial-preparation-port-result.json).

```sh
python3 tools/penalty_oracle/run_spatial_preparation.py
python3 tools/runtime_probe/check_spatial_step.py
```

## Remaining work toward a longer action path

Next instructions read the subject/match and call `006CE110` at `007110B6`,
then `006CE310` at `007110E2`, followed by mode/event-dependent branches.
Their inputs, outputs, side effects, RNG and event helpers must be mapped
before extending this boundary. The earlier `006CB700`/`006CB780` calls also
belong to the parent preparation, not this span. A live minimum-helper trace
is separate evidence and does not validate the full compound substep live.
The complete action, scheduler and whole-match trace remain open.
