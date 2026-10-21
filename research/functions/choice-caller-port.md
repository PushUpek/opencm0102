# Independent full choice caller — 006C6A30

Production entry: `src/sim/geometry/choice_caller.odin`, `choice_caller`.
It composes entry guards, angle/corridor tests, lookup, all score corrections,
final RNG, record relationships, action selection and strict signed winner
reduction. No captured score or helper result is supplied to the model.

Inputs include raw 446-byte player records, normalized record identities and
external parent graphs, tactics/flags, ordered cell identities/counts, roster
slots, call arguments, match state, relationship arrays, module angle table and
class/global values, RNG state and x87 precision. The adapter reconstructs
these from the native fixture arena; it is outside the production API.

Final RNG preserves signed byte bounds/results and order. Negative record
relationships reject before positive relationships add 1000. Explicit selectors
preserve proposals scored -100000 when their predicate fails. Automatic action
ordering and strict signed comparisons preserve ties. Numeric operations round
at each original instruction under PC24/53/64, including f32 stores and signed
AX versus full dword consumption; integer arithmetic wraps like x86.

`angle_gate` accepts an optional source-record box side. The caller supplies
this separately from match side, which still controls corridor semantics.

## Verification

[Full report](../experiments/choice-caller-acquisition-result.json): 3,492 calls
(1,164 fixtures × three precision modes), 9,132 candidate checkpoints,
58,347 RNG events, 86,943 numeric events and 8,583 generated proposals.
There are 1,239 winning calls and 2,253 null results. Zero differences; repeat
identical; all 162 mutation kinds / 270 attempts detected. Two added fixture
sets expose precision-dependent proposal scores/outputs.

Native baseline and observed runs compare outputs, complete arena, RNG and
x87 state; only match+8EB2 is allowed to change. Independent replay compares
candidate eligibility, every proposal and score/output update, full ordered RNG
trace including computed bounds/results and state transitions, final winner,
outputs and match write. Numeric checkpoints additionally retain raw f80.
All nine direct RNG sites and 24 caller ftol sites are exercised.

## Limits

This proves the explicit finite pitch/float and valid normalized record-graph
fixture domain. It does not prove all graph shapes, malformed pointers/cycles,
all possible module tables or live match equivalence. The private PE loader
uses 269 fingerprinted relocations and also patches an unrelated unused penalty
fragment; no reached choice helper is mocked. Original EXE files are unchanged.
For corpus layout/history see [acquisition](../structures/choice-caller-acquisition.md).
