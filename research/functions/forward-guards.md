# 006CBAD0 and 006BD5B0: neighboring cells and opposite-roster guard

[Original assembly](choice-dependencies-static.json),
[oracle/port report](../experiments/forward-guards-result.json).
Port: `src/sim/geometry/forward_guards.odin`.

Both methods take match in ECX and subject on stack; `006BD5B0` also takes a
low-byte mode. Original dependencies are `00714D30` and, for the roster scan,
`00717410 -> 006C38C0`. No calls are substituted in the native oracle.
Neither closure uses RNG, x87 arithmetic, allocation or writes to game state.

## Neighbor predicate 006CBAD0

The counted side is `(subject.side==0)`. Side 1 decrements y, side 0
increments y. A step beyond the pitch end returns AL=0. Otherwise check:

1. x+1 at the new y if x<8;
2. x-1 at the new y if x>0;
3. unchanged x at the new y.

Return 1 on the first **zero** count byte; return 0 if all available cells
are nonzero. Negative signed counts are occupied too. The apparently distinct
bases `25EE`, `1D7E`, `21B6` are the count-byte base shifted by +12/-12/0
cells, rather than different grids. The normalized input retains the actual
108 count bytes for each side; it does not synthesize neighbors from a bool.

## Roster predicate 006BD5B0

Mode zero first checks the opposite-side byte in the current subject cell.
Any nonzero value returns 0. Every nonzero mode skips **only this check**.
Then scan exactly 20 opposite-side records, including inactive entries in
the scan order but skipping signed slots<0. Skip exact tactical word==1;
other words such as 257 remain eligible. Null match and slots>=11 obtain
word zero under the actual tactical helper contract.

An eligible candidate blocks only when it is strictly ahead (higher signed
y for side 0, lower signed y for side 1) **and** in exactly the same x column.
The original integer inequalities `subject.x-1 < candidate.x < subject.x+1`
mean equality for byte-valued x; this is not a three-column strip. Equal y
is not ahead. Candidate side selects its tactical table even if it differs
from its physical roster array. Own-side decoys must not block this scan.
Return 0 when blocked, otherwise 1.

The port domain requires a pitch-valid subject on side 0/1. Candidate x/y
remain arbitrary signed bytes, since this helper only compares them and does
not use them to index pitch memory. Match pointers normalize to null/current
match; foreign matches are outside this contract.

## Evidence

Run `python3 tools/penalty_oracle/run_forward_guards.py`.
**55,296 cases / 110,592 comparisons, zero differences**, identical repeat.
All subject pitch positions, both sides, eight forward occupancy masks,
modes 0/1/2/255 and eight roster/filter variants. Cases cover pitch-end and
x-edge behavior, 0/positive/negative count bytes, equal/adjacent x, equal/forward
y, inactive/slot-11 candidates, first/last opposite entry, null match,
word 1 versus 257 and mismatched candidate-side metadata. Raw surrounding
record coordinates include the signed-byte extremes. Control words rotate
24/53/64 per fixture (not an exhaustive PC cross product); the closure has
no floating-point arithmetic.

Native true results: 42,944 neighbor, 24,192 roster-clear. Whole 64 KiB match,
external tactics, RNG globals and x87 CW/TOP remain preserved. Ten mutations
cover both results, sole open neighbor, current-cell count, mode, signed
slot, tactical word, null match, exact column and strict y direction. Each
mutation must fail at the exact modified record. No live or complete
`006C6A30` equality is claimed.
