# Full candidate-choice caller: static audit

Target `006C6A30`, original SHA256
`0c78e7da6d0bcb4603fa179449bbe6d1b6b5e1c627a22c445d14d489bd9bff86`.
[Machine-readable audit](../experiments/choice-caller-audit.json),
[callee return and switch evidence](choice-caller-abi-static.json).

Run `python3 tools/choice_audit/run.py`. The script compares all 2,093
instruction byte strings, the sampled callee RET instructions and both switch
tables with the original PE file. It then checks ESP changes through a complete
static control-flow graph: 2,413 edges, all 2,093 instructions reached in the
graph, consistent stack offsets at every merge, and entry-relative ESP zero
at both returns. This is static graph reachability, not runtime branch coverage.

## Entry and outputs

ECX = match. Offsets below are relative to entry ESP, before any pushes.
RET 20h consumes all eight stack arguments.

| Entry offset | Meaning |
| --- | --- |
| +04 | source x, signed low byte |
| +08 | source y, signed low byte |
| +0C | action-byte output pointer |
| +10 | moved-byte output pointer |
| +14 | target-x-byte output pointer |
| +18 | target-y-byte output pointer |
| +1C | signed dword score output pointer |
| +20 | signed low-byte action selector |

EAX returns the selected candidate pointer, or null. Selection and score are
different outputs. The four byte pointers and score pointer must be valid and
non-aliasing for the planned normalized API.

Seven direct nonstack stores are present, targeting six regions:

| Site | Store |
| --- | --- |
| 006C6A45 | match+8EB2 = 0 |
| 006C6AF4 | initialize caller's score after two RNG(500) calls |
| 006C86F4 | replace score when candidate score is strictly greater |
| 006C8705 | replace action byte |
| 006C8719 | replace moved byte |
| 006C8726 | replace target x byte |
| 006C872C | replace target y byte |

The winning stores are one guarded block: equal scores do not replace a winner.
With no winner, all four incoming output bytes survive, while the initial score
has already changed. The early-null return also follows the first two RNG draws
and score store. A future oracle must vary initial output bytes and snapshot
all six writable regions plus complete RNG state. Helper writes to caller locals
(such as angle count and action-direction short) are separate observations.

## Calls and numeric frontier

89 static CALL sites target 24 distinct functions. ABI evidence includes all
RET sites in each fetched callee body; every callee has one consistent cleanup
size. The report records stack delta and nearby original instructions for every
call, including three 00897DC0 calls, twelve EDX:EAX tactical-flag calls and
one flags-0 neighbor-choice call. No indirect CALL exists in this body.

There are 292 x87 instructions, 24 original __ftol sites and one pow-wrapper
site. Forty original absolute x87 constants are recorded with size and exact
bytes. For example, double 00967880 is 0.1, while f32 0096AFC4 is
0.10000000149011612. Expressions must preserve operand type, operation order,
PC rounding and any intermediate FSTP f32/f64. The bounded power block is
already compared separately; the other caller arithmetic still needs its own
exact port and original observations.

The decompiler's apparent uninitialized floating values are not a reliable
contract. One example is entry-relative local -56: initially a distance f32,
then a tactical word stored via EBX. After that overwrite all three reads are
explicit word compares (006C723B, 006C78E9, 006C80DA). Treating the later value
as an f32 or using EBX's dirty high word would introduce a false dependency.
Other reused locals must likewise follow instruction widths and lifetimes.

## RNG acquisition

The nine direct sites are 006C6AC1, 006C6AE3, 006C7293, 006C7474,
006C74B8, 006C770C, 006C7909, 006C825D and 006C82C2. The first two have
bound 500. The site at 006C7909 has bound 100,000 and can recurse inside the
original bounded RNG. Candidate-loop multiplicity and helper RNG add events;
nine static sites do not imply nine draws. The earlier eight-record trace
buffer cannot be reused for the full function.

The next oracle must record a variable-length event stream with original site,
recursion depth, candidate identity, signed bound/result and before/after state.
A configured capacity failure must abort acquisition rather than silently
truncate. Candidate score checkpoints should include raw f80 at each ftol,
plus exact f32/f64 stored locals where needed.

## Switch and required fixtures

The indirect jump at 006C8348 uses an 85-byte selector map for selectors
6..90, then an eleven-entry jump table. Both tables are read from the original
file and included in the CFG; other selector paths reach the ordinary branch
instructions. An oracle must vary selector -1, the explicit action cases and
representatives of default cases, preserving signed-byte comparisons.

Required state includes the full 40-player roster, ordered cell identities,
tactical word and two-word flag tables, selected angle-table words, subject
and candidate record identities, relationship data, manager/external-record
graph and availability tables. Match+4792 provides additional record/side
state, match+F582 the subject, and +8EAE the side. Bytes +8EAF/+8EB0 feed
wrapping byte arithmetic; +8EA9 selects later behavior. Global identity groups
at the start affect an exact f32 multiplier. None may be replaced by a fixed
predicate or a fabricated null result during full-caller acquisition.

## Next work and limits

1. Build the full private-image oracle fixture and normalized identity map;
   fingerprint/rebase the union of caller and reached helper references.
2. Add complete RNG events and raw numeric checkpoints; exercise early null,
   zero/one/multiple eligible candidates, no winner, improving winners and ties.
3. Port the caller's 24 conversion sequences and scoring/control flow, reusing
   already verified helpers; compare all outputs, writes and RNG events.
4. Extend the dispatcher boundary only after full-caller equality. Acquire live
   evidence separately; earlier cache captures do not verify this function.

This audit closes static ESP/switch inventory. It does not establish a full
transitive dynamic read set, exact numeric-domain closure, complete caller oracle,
port or live equality. Those items remain unchecked in the stage plan.

## Subsequent implementation (2026-10-20)

The bounded independent caller is now implemented and dynamically compared;
see [current contract and limits](choice-caller-port.md). Earlier open work in
this static-audit milestone is historical, not the current port status.
