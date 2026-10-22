# 006CFE10: severity prefix, empty return and injury classification

`geometry.action_severity_prefix` independently implements the 50 instructions
from `006CFE10` to exclusive `006CFEAC`. `geometry.action_event_empty` covers
the complete original function only when **both player pointers are null**.
Neither API completes event selection for a real player or the caller action.

## RNG before player checks

The function initializes two injury-kind bytes to -1 and two f32 factors to
4.0. For each side, in order:

1. Draw with bound 102, then use its result as the next draw's bound.
2. Store the second result's low byte as signed severity.
3. If severity is greater than 50, draw with bound 3.
4. If that result is nonzero, draw with bound 76 and use its result as another
   draw's bound. Replace severity with the final low byte.

This consumes 4, 5, 6, 7, 8 or 10 calls, depending on both sides' branches.
A draw with bound zero still appears in the trace and returns zero without
advancing RNG state. No bound exceeds 102, so there is no recursive RNG here.
The result owns a separate ten-entry trace; the existing eight-entry trace
used by other APIs remains unchanged.

The initial inputs are the actual copied PRNG state, the verified 51000-entry
raw table and PC24/53/64. Captured draw results are not inputs. The port calls
the existing independently verified `random.bounded`, constructing each trace
entry from its own before/after states and the original call-site address.

Player pointers, codes, flag and match are not read before `006CFEAC`. Once
both players are null, the original skips both risk calculations, skips both
event-loop bodies and returns via `006D057D` (`RET 0x14`). It still consumed
the prefix's RNG. Codes and flag are ignored, and even an invalid match
pointer is not dereferenced on this path. The Odin empty entry rejects any
nonnull player rather than silently omitting its effects.

The returned severity/kind/factor fields are auxiliary observations of the
initialized locals at the prefix boundary. The original function is void;
these fields do not claim an original EAX return value or complete stack image.

## 0062EC00 table access

`records.injury_class` ports all four instructions of `0062EC00`: sign-extend
the argument's low byte, multiply by 13 and load the byte at
`009E7AD9 + 13*index`, returning through `RET 4`. Upper argument bytes and
ECX do not influence the load. Only the returned AL byte is contractual.

The API accepts the raw 3328-byte range starting at `009E7459`, covering
indices -128..127 with stride 13. It uses original table data, not captured
helper answers. Negative indices genuinely address preceding data in the PE;
checking them is a machine-level result, not a claim that negative injury IDs
are semantically valid. The table hash is sealed against the original PE by
the byte audit and separately against the native corpus. All 256 signed
indices and four upper-argument patterns are compared (1024 cases).

## Evidence and boundaries

The [Ghidra export](action-event-selection-static.json) contains all 887
instructions of `006CFE10` for subsequent work; exporting and byte-checking
them does not imply that the full function is ported. The
[classification export](injury-class-static.json) contains four instructions.
The [audit](../experiments/action-severity-audit.json) verifies every exported
byte against the hash-checked PE, independently decodes the 50-instruction
prefix, all 86 instructions reachable on the explicitly pruned both-null CFG,
and the classifier. It proves stack delta -40 at the prefix boundary and
+24 after the full path's original RET20, including arguments and return address.

The isolated native oracle executes actual original RNG and classifier code.
It never invokes the game entrypoint or attaches to the running game. Prefix
cases stop at `006CFEAC` with a private unwind that restores the original
callee-save frame and removes five arguments. These are **prefix stops**, not
evidence of full original returns with players. Both-null baseline cases have
no boundary hook and reach the original RET20. Observed both-null cases use
a passive local capture followed by the displaced MOV/TEST instructions and
continue through the same return. Match ECX is the deliberately invalid value
1, and nonnull prefix-only player arguments are unread poison values.

Baseline/observed final RNG states agree; prefix cases additionally compare
captured locals before and after RNG observers. Native execution checks ESP,
EBP/EBX/ESI/EDI, CW and x87 TOP. Arbitrary scratch registers/flags, full x87
status, and uninitialized stack bytes are outside the contract. Classifier
input table bytes remain unchanged throughout acquisition.

The [result](../experiments/action-severity-result.json) records **24576 cases**
(12288 prefix stops, 12288 complete empty returns), **115917 ordered RNG**,
**510 zero-bound calls**, **11256 index wraps**, all ten call sites and all
six possible draw counts, **0 differences**. PC triplets and repeated native
corpora are byte-identical in compared results. All **27 mutations** are
detected, covering local fields, final PRNG, each trace field, order swaps,
zero-bound no-op state, missing-player contract and raw classification data.

Run:

```sh
PYTHONDONTWRITEBYTECODE=1 python3 tools/penalty_oracle/run_action_severity.py
```

The runner retains one original corpus in ignored `build/`, removing repeat
and mutation copies after success. No new live or action/dispatcher integration
is claimed. Next: actual `0062ED70`/`0062ECE0` input graph and ordered risk
arithmetic for a present player, followed by event selection and composition
with `action_event_registered`; then remaining action helpers and epilogue.
