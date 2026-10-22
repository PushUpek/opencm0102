# 006CFE10: low-field event and actual parent return

`geometry.action_low_event` composes [both-player risk](action-pair-risk.md)
with the original strict first.field+4D <4000 check. Low-field cases call the
existing independent `action_event` port with code -1, severity 0, the first
player as source and **other=null**, then complete the original parent path.
Other cases stop before `006D0107`, where normal event selection begins.

This closes one nonempty-player return path of `006CFE10`; it does not close
the whole function, the caller action, dispatcher epilogue or stage 5.

## Order, state and identities

The input contains the pair-risk raw graph, complete 446-byte player snapshots,
their identity tokens, the signed match counter+F639 and match flag+8EB5.
Player field+4D must agree with the risk input. Present player+69/+6D references
and identity links are checked; separate players use separate source-info
pointers, while Shared_Metadata requires equal +69 pointers. Same_Player
requires identical initial snapshots/tokens. The inherited raw metadata/info
bindings and cold-refresh restrictions remain as documented for pair risk.

Risk and lookup/date/class/hint/RNG work for all present players execute before the low-field
check. A low-field event therefore sees the final RNG state of the whole pair;
it does not restart from the entry or first-player state. Even when the risk
second pointer aliases the source, the event's explicit other argument is null.
There is no decrement of source/other word+31 on this path.

The event helper's admission guards still execute before its numeric writes.
Consequently the caller can call `006D0980`, have it reject the event after
consuming one or two draws, and nevertheless take the parent's full RET20.
`event_called`, `event.entered` and `full_return` are separate observations.

On admission, severity zero produces two actual RNG calls with bound zero.
They return zero without advancing state, clear source+55/+59, halve field+D5,
set the low-field match/player flags, clamp field+4D to [1,10000], and increment
the counter according to the original helper. Code -1 skips registration; the
unchanged low field cannot reach the >5000 setter branch. Same_Player exports
the same final bytes through both logical player views. Other second-player
snapshots remain unchanged, including Shared_Metadata.

Reached numeric event fields retain the existing finite zero or absolute
2^-16..32768 contract. The risk itself still runs before admission, so field+4D
must satisfy risk requirements even if the event will be rejected. Field+D5
is inspected only on admission; ignored NaN values are preserved on rejected
or normal cases. The fixture matrix uses 2^-16 endpoints instead of the old
pair-only 2^-32 inputs and includes the adjacent binary32 values around 4000.
No host float arithmetic is needed to test the finite strict threshold.

## Native execution and stopping boundaries

The native oracle reuses the exact pair fixture/main through reproducible,
asserted source transformations in `prepare_action_low_event.py`. The generated
shared/main sources live in ignored `build/`; their hashes and every source
dependency are sealed in the result manifest. Transformations change only
the stated numeric fixture patterns, match/counter/player inputs, observation
hooks, allowed write footprint and output record. They do not replace helper
answers. The private PE executes the actual risk, event, RNG and converter.

At the old pair boundary `006D00DB`, a passive hook captures locals/RNG and
replays the displaced first-present TEST/FLD before original FCOMP/branching.
The normal edge privately unwinds at `006D0107`. The low edge executes the
original call at `006D00F8`, complete event RET16, original saved-register
restoration and **unchanged RET20 at `006D0104`**. There is no private unwind
on that parent return. Match is real private arena storage, and the complete
arena footprint includes the permitted row, player, counter and flag writes.

Baseline/observed arena, locals, date scratch, first seam, risk-boundary RNG
and final RNG agree. Observed event entry records actual stack arguments;
admission and ordered RNG are separately observed, forwarding execution to
original code. Native ESP, EBP/EBX/ESI/EDI, CW, TOP and SEH are preserved.
The game entrypoint is not called and the running game is not attached.
Uninitialized stack bytes, arbitrary scratch registers/flags, full x87 status
and temporary extended residues are not contractual.

The [audit](../experiments/action-low-event-audit.json) verifies 221 original
parent instructions and an independent decode, the 4000 f32 bits, actual
call arguments, 388 deduplicated relocation operands and both conditional
dependency audits. It proves normal-boundary ESP delta -40, original low RET20
delta +24 including arguments/return address, and x87 depth zero on both exits.

## Comparison results

[Result](../experiments/action-low-event-result.json): **24576 cases / 163518
ordered RNG / 0 differences**, PC24/53/64, four identity shapes with 6144
cases each. The stream contains 131979 risk draws and 31539 event draws.

- 15360 actual full parent returns, including 6873 admitted events and 8487
  helper rejections; 9216 explicit normal-boundary stops.
- 768 cases immediately below 4000 take the low path; 768 at 4000 and 768
  immediately above take the normal edge.
- Every event draw count 0..4 occurs; 13746 zero-bound event calls, 27 zero
  second guards and 774 event-stage index wraps are checked.
- 1752 admitted Same_Player cases preserve coherent shared writes; 6144
  ignored NaN D5 cases retain their input bytes.
- Repeated native corpora are byte-identical; all **42 mutations** of branch,
  admission, actual arguments, player aliases, row/risk state, final state and
  ordered RNG are detected.

```sh
PYTHONDONTWRITEBYTECODE=1 python3 tools/penalty_oracle/run_action_low_event.py
```

One original corpus remains in ignored `build/`; repeat/mutation copies are
removed on success. [Binary format](../structures/action-low-event-oracle-v1.md).
Next: normal event selection and its positive registrations, followed by the
remaining large action helpers, source+198 write, actual dispatcher list
destruction/epilogue, integration with the next step and live verification.
