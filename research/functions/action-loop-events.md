# 006CFE10: complete post-risk event loop with real helper effects

`geometry.action_loop_events` ports the whole loop from `006D01FC` to its
original parent returns: pointer/command setup, both indices, corrections,
threshold/dispatch, actual registered events and the next iteration. Factor,
kind and severity locals are input values **after risk**. This milestone does
not yet compose the earlier `006CFE10` prefix/risk acquisition with the loop.

The loop accepts two complete player snapshots, identity tokens, metadata IDs,
info+2D, command words, risk locals, match+F582 designation, match+8EA9 mode,
match counter/flag and initial RNG. A null player is skipped without drawing.
Equal nonzero tokens require identical snapshots, IDs and info+2D. Both null
is a supported private loop fixture; the original outer function would return
before entering this loop when both players are null.

For each present index, [corrections](action-loop-correction.md) run first,
then [selection](action-loop-selection.md) consumes RNG. Every selected event
executes `action_event_registered` with the current source/other, counter,
flag, RNG and owned registry. The next event and next player see all resulting
state. The two independent factor/severity locals retain their original
per-index storage even when the player pointers alias. Actual event effects
update player bytes; they do not replace these precomputed risk locals.

When other is distinct, its word+31 receives the helper's decrement. When
source==other, both output views mirror the single physical player's writes.
The second iteration uses the latest player snapshots and shared registry.
A direct-class selection returns from the parent immediately; a random choice
or match-mode override continues to the next index. The output records
`visited`, corrections, selections and actual event results for both stages.

The no-partner random code2→code5 path executes **two real helpers in order**.
The first can change severity through a registry merge, consume RNG, change
player fields and increment the counter. The second uses that resulting RNG,
counter, flag, player and registry. It receives the original outgoing severity
byte for its own call, which can then be changed again by registration.
At most two events occur: no-partner double calls have only one present player;
with two present players each iteration selects at most one event.

## Native and independent replay evidence

Run `PYTHONDONTWRITEBYTECODE=1 python3 tools/penalty_oracle/run_action_loop_events.py`.
The x86 oracle starts a private original frame at `006D01FC`. It executes the
original corrections, RNG, __ftol, all five dispatch tables, actual event
helper, registration, setters, CRT allocation/free and original parent return.
No helper result is replaced. A passive thiscall wrapper observes outgoing
arguments, before/after RNG and the owned list after each actual event.
The baseline executes direct original calls without that wrapper or the
RNG/admission/registration/setter/new observers. Both compare full normalized
arenas, final lists, allocation counts and RNG. ESP, nonvolatile registers,
CW, TOP and SEH must be preserved. The original file/game entrypoint is never
modified/executed. Two full acquisitions must be byte-identical.

Independent Odin replay reconstructs only input players, locals and owned
lists. It compares full output players/counter/flag, ordered event arguments,
RNG handoffs, interleaved selector/helper draw traces, final owned links and
payloads, allocation sites/kinds/order and every actual free. Per-event registry
checkpoints are also checked by replaying the port's **computed** outgoing
sequence against a fresh input list; no captured selector result, merged
severity, helper RNG answer or allocation result is fed into the port.
Teardown frees are fixture cleanup, not extra operations of the game loop.

12288 cases, nearest-even PC24/53/64, zero differences:

- 12546 actual event calls, 5316 admitted registrations, 1587 setter calls.
  All 11 codes and all 19 event CALL sites execute.
- 7065 cases visit both indices; the corpus also includes null-first,
  null-second, both-null, distinct pointers and shared player identity.
- 282 actual double-call sequences 2→5. In 198 the first changes RNG; in
  129 it changes the registry before the second call.
- 48120 ordered RNG calls, at most 10 per fixture; 3681 two-event cases.
- 2340 real new allocations and 112932 real frees; 99 logical list-count
  wraps from 65535 to zero. Per-event lists and final ownership remain valid
  for the verified original operations, including merge after wrapping.

Both acquisitions are identical; 82 mutations are detected, including per-event
registry checkpoints, handoff RNG states, full player fields, allocation/free
journals and swapped event/RNG order. Three two-event fixtures reach a second
helper after the first append wraps logical count to zero. Detailed counts,
mutation checks and hashes
are in the [result](../experiments/action-loop-events-result.json).
The [audit](../experiments/action-loop-events-audit.json) checks 574 original
instructions and 353 unioned absolute rebases plus registration dependencies.
[Binary format](../structures/action-loop-events-oracle-v1.md).

## Limits and next composition

Reached numeric inputs inherit correction, threshold and registered-event
contracts: finite values in their documented domains, quiet NaN only for the
own79 unordered-floor case, round-nearest PC24/53/64. Arbitrary ignored fields
are not required to be valid. Pointer graphs are acyclic and do not partially
overlap; code/severity inputs are external to owned payloads. All allocations
succeed, with original CRT mode zero on a real private heap.

Native list fixtures seed four nodes and an existing header. ID111 is present;
ID222 may append, so at most two new allocations occur per fixture. Null-owner
header construction is covered by the earlier registered-event/flagged-branch
milestones, not this complete-loop corpus. Allocation failure is not
transactional. The fixture can start logical count at 65535.

The continuous first-present entry is now covered by
[action_risk_loop](action-risk-loop.md). The [first-null audit](action-first-null.md)
shows that first=null/second!=null faults before this loop in the full original
entry. Standalone post-risk first-null fixtures do not prove that full entry. Remaining cold refresh paths, other large helpers,
source+198, full caller epilogue/integration and live remain open. Complete
post-risk loop equivalence is not full `006CFE10` or caller equivalence.
