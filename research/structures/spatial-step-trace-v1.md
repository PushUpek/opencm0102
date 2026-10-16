# Spatial preparation trace, version 1

This schema covers only `00711046` through the instruction before `00711096`.
It is not the final whole-match event format. The strict front end is
`tools/runtime_probe/spatial_step_trace.py`; the internal Odin runner consumes
only already validated inputs. Missing/extra fields, wrong array sizes, invalid
integer ranges, duplicate record IDs and unsupported versions are rejected.

Root fields are all required: `schema_version` (integer 1), `target_sha256`,
`entry` (`0x00711046`), `exit_before` (`0x00711096`), and nonempty `records`.
Each record requires:

| Field | Meaning |
| --- | --- |
| `id` | Original-corpus case index, unique u32; array order defines step order |
| `precision` | Original x87 PC24/53/64 variant, integer 24/53/64 |
| `input` | Subject side/x/y and exactly two ordered sides of twenty candidates |
| `events` | Ordered query observations: site, kind and unsigned value |
| `rng` | Three raw globals before/after plus ordered site/bound/result calls |
| `changes` | Ordered area/offset/before/after observations |
| `output` | `distance_bits` u32 and `weight` byte |

`input` requires `subject_side` (0/1), signed-byte `subject_x`, `subject_y`,
and `sides`. Every candidate requires signed-byte `slot`, `x`, `y`, unsigned
word `tactical_word`, and unsigned byte `busy`. Coordinate policy is enforced
by the port only on paths which actually read geometry; the schema preserves
the full signed-byte representation even for inactive entries.

For this straight-line span, query events are `minimum` at `00711069` with
float32 bits, followed by `weighted-nearby` at `00711091` with the AL value.
Original query events are derived from captured final outputs and verified
unconditional call order; they are not additional internal live probes.
No match/tactic writes or RNG calls exist in this bounded graph. The native
oracle checks entire match/tactic buffers and three PRNG globals unchanged
for every case. Thus original `changes` and `rng.calls` are empty.

The private PE globals `[1,0,0]` are recorded as raw bytes interpreted as three
u32 values, not presented as a usable initialized game RNG stream. No RNG is
executed. Later steps that draw random values need separate captured inputs
and transition validation; inserting a call here is a detected divergence.

The comparator checks record order, inputs, events, RNG, changes and outputs,
returning the first differing path and both values, e.g.
`records[1].rng.after[0]`. It also detects missing records and array-length
changes. Strict schema validation precedes comparison, so absent data is
never silently replaced with zero. Time is not read by this substep and is
not invented in the trace; future scheduler traces must carry simulated time.

234 representative records cover all 13 fixtures, both sides, three coordinate
patterns and PC24/53/64. Their outputs refer to the independent 909,792-case
original corpus; all corpus records are separately compared in the exhaustive
checker. See [result](../experiments/spatial-preparation-port-result.json).

Compare saved traces directly:

```sh
python3 tools/runtime_probe/spatial_step_trace.py build/spatial-step-original.json build/spatial-step-odin.json
```

Exit codes: 0 equal, 1 first divergence returned as JSON, 2 invalid/missing data.
