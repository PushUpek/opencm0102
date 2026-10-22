# 006CFE10: first-null is an invalid original entry when second is present

The planned first-null composition exposed an invalid-input boundary in the
original image. With first==null and second!=null, the original function does
**not** reach its normal event loop. It faults at `006D0039`:

```
006CFEAC  MOV ESI,[ESP+2C]       ; first argument
006CFEB2  JZ  006CFFBE          ; first is null: skip first risk
006CFFBE  MOV EBX,[ESP+34]      ; second argument
006CFFC4  JZ  006D00DB          ; skips second risk only if second is null
...
006D0039  MOV ECX,[ESI+6D]      ; ESI is still zero: read address 0000006D
006D003C  CMP byte [ECX+2D],10  ; never reached for this input
```

This is the already-observed second-risk dependency on the **first player's**
info+2D. The first-null jump skips only first-player work; it does not remove
that later dereference. The fifth argument's flag is consulted after this
point, so a nonzero flag cannot avoid the fault. If both pointers are null,
second risk is also skipped and the original returns normally.

No evidence here shows that a valid game caller supplies this invalid pointer
combination. Caller reachability/invariants remain a separate audit. The
result establishes a contract of this exact original executable under normal
null-page protection, not a new crash observed in a live game.

## Native proof and partial state

Run `PYTHONDONTWRITEBYTECODE=1 python3 tools/penalty_oracle/run_action_first_null.py`.
The oracle maps a private copy of the checked original image, starts at actual
`006CFE10` and never patches the faulting instruction. A vectored exception
handler accepts only ACCESS_VIOLATION/read at original `006D0039`, ESI=0 and
address `0x6D`. It records actual exception context and pre-fault locals. Any
other access violation fails the test. The original file and live game are
not changed or launched.

The handler redirects only the test process to a **private recovery unwind**.
The fault leaves one x87 value on the stack: the second player's denominator
has been formed and divided into 10000, but the first-player info load has not
succeeded. The private unwind observes TOP/CW, discards that one value,
restores the saved nonvolatile registers and stack, and cleans the original
five argument slots. This is test teardown; it is **not an original return**
and is not presented as successful execution of the function.

Before faulting, the original has consumed the complete severity prefix,
looked up/refreshed the second metadata record and, if active, classified its
injury and consumed the bound25 draw. Severity1 can already be doubled and
factor1 set to 6; first factor stays 4 and first kind stays -1. Recovery rows
and shared date scratch can already be modified. The second risk factor,
hints, loop and events have not completed/executed.

The baseline uses direct original RNG/lookup/class/date calls. The observed
run adds forwarding observers. Both must reach the same original fault with
identical normalized arena, RNG, locals and date scratch. Writes are limited
to the previously verified recovery-row ranges. Private recovery preserves
ESP/nonvolatile registers/CW/TOP/SEH, while actual both-null controls preserve
those through an original RET20. Two full corpora must be byte-identical.

Independent Odin replay uses existing severity, real refresh/lookup, injury
classification and RNG ports to compare **only pre-fault state**. It checks
the exact original exception metadata, helper counts, full recovery row/date
scratch and ordered draws. It does not invent a second risk result or normal
first-null continuation. Existing `action_low_event`, `action_single_event`
and `action_risk_loop` APIs are checked to reject the invalid first-null entry
without creating a registry. Their first-present contracts need no widening.
The isolated post-risk `action_loop_events` API remains useful for testing
component behavior; its first-null fixtures are not a whole-entry proof.

12288 cases, PC24/53/64, zero comparison differences:

- 6144 original null-read exceptions, all at 006D0039/address 0x6D;
- 6144 actual both-null parent returns;
- flag arguments 0, 1, 255 and 0xDEAD0000 occur among fault cases;
- 2304 record updates, 2304 active classifications and 60642 ordered RNG.

Exact repeat/mutation evidence and source hashes are in the
[result](../experiments/action-first-null-result.json).
[Binary format](../structures/action-first-null-oracle-v1.md).

## Consequence for point 10

The previous TODO assumed first-null could be ported as a normal entry path.
That assumption is withdrawn. For this image, a nonnull second player requires
a nonnull first player at the full function boundary. Both-null remains valid.
No source/game patch silently substitutes second.info2D for first.info2D.

The [seven direct call sites](action-entry-callers.md) now have a bounded static
nonnull-first proof. Continue with excluded cold refresh branches and remaining
caller helpers/epilogue.
This does not close point 10, caller integration or live validation.
