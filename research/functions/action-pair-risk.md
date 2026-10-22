# 006CFE10: continuous risk for both players and pointer identities

`geometry.action_pair_risk` executes the independent prefix through exclusive
`006D00DB`, extending [first-player risk](action-first-risk.md) with the second
player's lookup/refresh, classification, RNG, hint and numeric operations.
The first player is required; the second may be absent. The stop is before
the low-field event check, not a complete original return for a present player.

## Cross-player numeric dependency

The original at `006D0039` loads the **first** player's info pointer from
ESI+6D, then compares its signed byte+2D to 10 at `006D003C`. Inside either
branch it loads the numeric operand from the **second** player's info through
EBX+6D. Therefore the second risk is not an independent repetition of the
first-player formula with a different player argument.

`numeric.action_second_injury_risk` explicitly separates the branch byte
from the operand byte. For first.info2D >10 it multiplies second.info2D by
the base risk, then by the original binary32 0.1. Otherwise it evaluates
`(second.info2D-10) * binary32(0.1) + 1` before multiplying the base risk.
Every instruction rounds at PC24/53/64, with the same explicit first f32
store and later hint multiplication as the first-player contract.

The existing `action_first_injury_risk` API delegates to the shared arithmetic
with both byte arguments equal. Its native regression remains byte-identical
to the previous corpus: 24576 cases / 125133 RNG / 0 differences. This code
sharing does not change the first-player contract or treat the two players'
branch inputs as interchangeable.

The new matrix includes **6528** cases where the players' bytes select
different branches, and **1024** witnesses whose native second-factor bits
would differ if its own byte were incorrectly used to select the branch.
It also has **1884** input triplets whose second f32 factor changes with PC.

## Ordered state and aliases

The initial state, raw player fields and recovery rows, current date, date
scratch, nine raw injury-row first bytes and original classification data are
inputs. Returned tokens, factors, hints and RNG answers are not inputs. The
geometry port reuses the first-player result, then continues its final RNG
and date scratch without reseeding or replaying the prefix.

Four explicit identity shapes are covered, 6144 cases each:

| Link | Second-player identity and recovery behavior |
| --- | --- |
| Absent | No second lookup, hint, risk arithmetic or extra RNG |
| Distinct | Separate players and metadata, distinct numeric metadata IDs |
| Same_Player | Same player pointer, metadata/info fields and recovery row |
| Shared_Metadata | Separate player/info pointers, shared metadata pointer and row |

For Same_Player, second field/info/metadata inputs are ignored in favor of
the first player's identity. Shared_Metadata retains its own field+4D and
source info+2D, but uses the first metadata and **updated** recovery row.
The metadata+61 info pointer refers to the first info block in that shape;
the second source+6D still refers to its separate numeric info block.

Distinct metadata must agree on the shared global record count and manager
index limit; inconsistent counts/limits and equal metadata IDs are rejected.
The second lookup always starts with the first lookup's final date scratch.
On shared metadata after a first refresh, the original sees the current date
and takes its cache exit; the port does the same. **4608** cases verify this
reuse without a second date copy. The Distinct shape also includes **888**
cases where both records actually refresh and the second replaces shared
date scratch with its own computed gap. Same-player identity does not remove
the original second lookup or its possible injury RNG: those calls still occur.

The existing initialized-static and cold-clubless/no-active-row limitations
of `recovery_lookup_clubless` remain. Warm/cache and missing-info exits may
return active injury rows. Partial object overlaps, distinct metadata objects
with equal numeric IDs, cold club/active-injury refresh and arbitrary alias
graphs are excluded. Player/metadata/manager storage does not overlap the
stack, recovery table, class data or injury rows.

## Native comparison and boundaries

The native oracle maps a private copy of the hash-checked PE and executes
the original `006CFE10..006D00DB` code continuously with real date, refresh,
lookup, class, hint, ftol and RNG functions. Match ECX is the deliberately
invalid value 1, still unread before this boundary. It neither invokes the
game entrypoint nor attaches to a running game.

Both baseline and observed passes capture the first-player boundary at
`006CFFBE`, replay its displaced MOV/TEST instructions and continue into the
second block. Helper/RNG observers are enabled only on the observed pass;
they forward to the actual functions. Actual returned lookup pointers are
normalized; helper answers are not injected. At `006D00DB`, both passes
capture initialized locals and privately unwind the stack. This does not
claim the later event call, the original full return or action epilogue.

Baseline/observed comparisons include the full 64 KiB arena, final locals,
RNG and date scratch, plus the first-boundary locals/RNG/row/scratch. The
native harness checks ESP, EBP/EBX/ESI/EDI, CW, TOP and SEH; allowed arena
writes are limited to the two recovery-row footprints. Player/info/metadata,
manager, injury rows and other guard bytes remain unchanged. Static cache
area and current date are checked separately. Arbitrary scratch registers,
flags, entire x87 status and temporary extended residues are not contractual.

The [audit](../experiments/action-pair-risk-audit.json) verifies all 202
instructions and an independent decode, the cross-player operand bytes,
constant widths, 376 deduplicated relocation operands and the conditional
recovery closure. Both second-present and second-null CFG edges are retained;
only the first-null edge is pruned. Boundary ESP delta is -40 and x87 depth
is zero.

[Result](../experiments/action-pair-risk-result.json): **24576 cases / 131979
ordered RNG / 0 differences**, PC24/53/64. First/second actual refresh counts
are 9216/2349 and active injury counts 9216/6846. All 12 call sites and every
draw count 4..12 occur. The second injury RNG doubles severity 6537 times,
returns zero 309 times and produces 153 negative wrapped severity bytes.
There are 510 zero-bound calls and 12774 index wraps. Repeated corpora are
identical; all **42 mutations** of fields, aliases, state, row/scratch writes,
helper counts and ordered RNG are detected.

```sh
PYTHONDONTWRITEBYTECODE=1 python3 tools/penalty_oracle/run_action_pair_risk.py
```

One original corpus is retained in ignored `build/`; repeat/mutation copies
are removed after success. [Binary format](../structures/action-pair-risk-oracle-v1.md).
TODO now proceeds to the low-field early event and event selection, followed
by remaining action dependencies, the actual epilogue and live verification.
Point 10 remains open.
