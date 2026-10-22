# 006CFE10: continuous first-present flag-zero path

`geometry.action_risk_loop` composes the original entry prefix, both-player
risk and the [complete registered event loop](action-loop-events.md), ending
at an original parent return. First player is present, its initial field+4D
is finite and >=4000, and the original fifth argument has low byte zero.
Ignored high flag argument bits do not change that branch.

This closes the continuous normal-loop path with a present first player.
The [first-null audit](action-first-null.md) establishes an invalid original
entry when second is nonnull. Excluded cold recovery paths remain open;
this result does not establish all of `006CFE10`, its caller or stage 5.

The input reuses `Action_Low_Event_Input` for the raw pair graph, complete
player snapshots, identity tokens and match state. Additional inputs are two
signed command words, designated player token match+F582 and match mode+8EA9.
An address of the owned registry and an allocator supply real storage.

`action_low_event` executes the independently ported prefix/risk and validates
the raw identity/field bindings. In this input domain it reaches 006D0107
without calling the low-field helper. The result's computed factor, kind and
severity locals, final risk RNG, players, counter and flag go directly into
`action_loop_events`. Metadata IDs and info+2D are derived from the input risk
graph, respecting Same_Player and Shared_Metadata. The wrapper does not accept
captured risk locals or reset RNG at the join.

The loop then executes both indices and actual registered effects. No-event,
early direct-class returns, normal completion and the no-partner 2→5 double
call remain distinct paths. The second helper/iteration sees updated players,
registry, counter, flag and RNG, while its risk locals retain their original
per-index storage. The output contains both the computed risk result and the
complete loop result, including recovery rows/date scratch and event traces.

## Continuous native evidence

Run `PYTHONDONTWRITEBYTECODE=1 python3 tools/penalty_oracle/run_action_risk_loop.py`.
The native oracle extends the checked pair/low fixture using asserted source
replacements. It starts at the actual original entry **006CFE10**, observes
the existing first/pair risk seams, follows the unmodified zero-flag branch
into 006D01FC and executes the original loop, registration, setters, allocation
and return. No helper output is substituted and no private stop replaces a
parent return. The source EXE is unchanged and its game entrypoint is not run.

Risk observers and loop/event observers log separate ordered traces. Their
boundary states must match exactly. Baseline and observed runs compare full
normalized arenas, lists, final RNG, seam locals, recovery/date scratch and
allocation counts. ESP, nonvolatile registers, CW, TOP and SEH are preserved.
All original calls use one continuous RNG state. Repeated complete acquisitions
must be byte-identical.

Independent Odin replay constructs the initial risk graph from input rows,
current date, injury bytes and the original classification table. It computes
all risk locals itself and calls the composed API. Observed risk factors,
classifications, helper answers and boundary RNG are checked as outputs;
**none are fed into the composed execution**. Full raw player writes, risk
rows/scratch, helpers/counts, ordered prefix/injury/selector/event RNG,
metadata IDs, actual event arguments, per-event registry checkpoints,
allocations and actual releases are compared.

The matrix keeps all four pair identities: no second player, distinct players,
same player and shared metadata. It forces first field>=4000 and low flag=0.
For even-group no-partner cases, legal warm input rows have no active injury,
info2D=127 and own command 1. This exposes rare random 2→5 paths without
forcing an RNG result or replacing original helper behavior. Other fixtures
retain the original pair fixture's refresh/class/hint cases.

24576 cases, PC24/53/64, zero differences: 130827 risk RNG calls followed by
49815 loop/helper RNG calls, **180642 total**. The pipeline executes 3267
actual event calls, 2436 admissions, 48 real new allocations and 221232 actual
frees during fixture cleanup. Both indices are visited in 18234 cases.
Eighteen complete 2→5 sequences are reached from real prefix/risk, and all
11 outgoing event codes occur. This corpus exercises 14 event CALL sites;
the remaining direct no-partner sites are covered by the prior complete-loop
and isolated-selector corpora, not claimed as newly exercised here.

Both acquisitions are identical. All 99 targeted mutations are detected,
including risk boundary/local/row/scratch fields, per-event registry/RNG
checkpoints, final writes and swapped event/draw order. Earlier complete-loop
and flagged-branch corpus regressions still have zero differences. Only one
continuous corpus is retained.

Exact coverage, repeat/mutation evidence and hashes are in the
[result](../experiments/action-risk-loop-result.json).
[Audit](../experiments/action-risk-loop-audit.json),
[binary format](../structures/action-risk-loop-oracle-v1.md).

## Limits

The inherited pair-risk refresh and reached numeric domains still apply.
All allocations succeed, with original CRT mode zero on a private heap. Native
registry fixtures seed four nodes with the first metadata ID present; the
second can append. Same_Player and Shared_Metadata reuse the first identity
as appropriate. Partial raw pointer overlaps and caller-byte aliases into owned
payloads are excluded. Cleanup frees are fixture teardown, not extra game
behavior. Failed allocation is not transactional.

First-null with a nonnull second player faults in the original before the
loop; it must not be composed as a normal-return branch. Caller invariants
remain to be proved. Other cold refresh
paths, large caller helpers, source+198, actual caller epilogue, integration
and live validation remain open. Point 10 stays open.
