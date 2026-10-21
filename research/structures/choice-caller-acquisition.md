# Full choice caller: acquisition and independent replay

The native oracle executes complete `006C6A30`, including all taken helper
calls, in a private PE mapping. No applicable helper is mocked. The original
EXE SHA256 is checked before running. [Report](../experiments/choice-caller-acquisition-result.json).

For each of 3492 cases (1164 synthetic fixtures × PC24/53/64), first run the
function without observation hooks, then reset the exact input arena and RNG
and run with hooks. Native checks compare selected identity, four output bytes,
signed dword score, full RNG state, the entire recorded arena (128 KiB or 1 MiB), x87 control/TOP
and a diagnostic-state sentinel. Only match+8EB2 may change in the arena.
The original game entry point is never executed and game files are untouched.

The private image uses 269 fingerprinted absolute operand/code-pointer
relocations. These come from original Ghidra instructions and are individually
checked against the original PE bytes before installation. The eleven switch
code pointers are also relocated. Shared loader patches an unrelated unused
penalty fragment; this caller never reaches it.

The historical 588-call corpus had 171 selected-candidate cases and 417 null results. A
fixture explicitly exercises the early-null conditions; other fixtures have
zero, one, five or nineteen same-side candidates, with ordinary-club manager
lookups, varied tactical flags, cells and positional/attribute data. It is a
bounded synthetic matrix, not full branch coverage or live data.

## Observation and replay

Thirteen call sites observe RNG: nine direct sites, the angle gate, two neighbor
helper sites and the recursive RNG call. The wrapper invokes the real original
RNG. Events are stored in entry order, with original call-site address,
recursion depth, current roster identity, bound/result and before/after state.
A candidate-loop observer replays its original MOV instructions with flags intact.

A proposal observer also records each reached final score comparison.
Twenty-four caller __ftol sites observe raw ten-byte x87 input and the complete
EDX:EAX result, invoking the original converter. No host double conversion is
used to capture these values. The C wrapper returns EDX:EAX to the caller.

The file is variable length. Buffers currently hold 65,536 RNG and numeric
events each, with a depth guard of 64; capacity overflow aborts acquisition.
Nothing is silently truncated. Measured maximum is 173 RNG events per call,
well above the earlier eight-event decision trace format.

The first corpus has 40,059 RNG events (1,668 recursive), and 62,613 numeric events.
The Odin acquisition checker replays every top-level draw and its nested trace
using the existing verified PRNG, checking every event and final state. It
independently decodes f80 and verifies truncation to the captured EDX:EAX.
It also checks initial score, no-winner preservation and winner identity/score
invariants. It replays final reduction from captured proposals using the Odin
port, but **does not calculate full candidate scores independently**.

Run `python3 tools/penalty_oracle/run_choice_caller.py`. Two full binary
acquisitions must be identical. Nineteen targeted corruptions test RNG state/site/
depth/result, no-winner output and ftol input/result detection.

## Binary format history (CCH5; current CCH6 below)

All integers little-endian. Original pointers in the input arena use the fixed
private fixture base 20000000; they are identity data, never native pointers to
be dereferenced by an Odin consumer. The module mapping address is normalized
out of event sites/cursor states. Module globals and angle-word setup follow
the versioned fixture constructor and exact target EXE; they are not a snapshot
of a live game process.

Header: eight u32 values: magic 34484343, case count 588, maximum arena size
1048576, RNG event size 44, numeric event size 26, proposal event size 16,
external-query event size 36, initial/goal-score event size 36. Each case records
its actual arena size.

Each case starts with 24 u32 values:

| Index | Field |
| --- | --- |
| 0 | case ID |
| 1 | precision 24/53/64 |
| 2,3 | input x/y |
| 4 | signed selector in a dword |
| 5,6 | four incoming output bytes packed as u32; incoming score |
| 7..9 | RNG before: CRT/cursor index/bias |
| 10..12 | RNG after |
| 13 | selected roster index+1, or zero for null |
| 14,15 | four resulting output bytes; resulting score |
| 16,17 | match+8EB2 before/after |
| 18,19 | RNG and numeric event counts |
| 20 | arena size |
| 21 | proposal event count |
| 22 | external-query event count |
| 23 | initial-score checkpoint count |

Then arena bytes, RNG events, numeric events, proposal events, external queries
and initial-score checkpoints. A RNG event is site/depth/
candidate (three u32), signed bound/result (two i32), before/after (six u32).
Candidate FFFFFFFF means the candidate loop has not started.
A numeric event is site/candidate (two u32), ten f80 bytes, low/high result
(two u32). A proposal event is candidate, packed four proposed output bytes,
signed old score and signed proposed score (four dwords). An external-query event
contains site, candidate identity, club identity, signed selector/mode, returned
record token and three helper-call counts (parent lookup, availability05,
availability06), nine dwords total. An initial-score checkpoint has candidate,
nearest-distance bits, low tactical word, signed bound score and signed quality
score, five dwords.

## Still open

All nine direct RNG sites, both neighbor draws, angle-gate draw and recursive
RNG site are now observed. All 24 caller ftol sites are observed, including
the power/multiply block. Reaching every site does not establish every branch
combination or the full valid-state domain.

The corpus has 5,793 proposal events, 738 equal-score proposals and 486
accepted improvements; the maximum is six improvements in one invocation.
The reusable port `geometry.choice_consider` implements 006C86E4..006C872C:
negative action is ignored, then only a strictly greater signed score replaces
the candidate identity and all four outputs. It replays the recorded proposals
and matches the final native winner, score and bytes for all cases. These
proposals still contain scores computed by the original, so this is a bounded
winner-reduction port, not independent Odin scoring/selection.

A passive observer at 006C86F0 records the pre-comparison old/new scores and
four proposed bytes. Its trampoline preserves CMP, expands the relocated JLE,
replays the original score store only on the winning path, and rejoins the
original code. Baseline/observer equality verifies this hook too. Targeted
fixtures produce equal scores across distinct roster identities and verify
that the first winner survives ties.

Generated-record caller fixtures and query replay are now included as described
below. Next extend state-domain checks and port caller arithmetic/control flow to produce
scores and proposals independently; compare all outputs/writes and RNG.
Dispatcher integration and live equality remain separate open requirements.


## Generated records in the full caller

The last 96 cases add 32 fixtures × three precisions: 24 cases with normal or
reserve-type roots and 72 with generated roots. Parent paths have one to three
transitions, including direct recent competition pointers, initially null
competition pointers and a retained old competition identity distinct from the
ancestor's newer competition. Availability bytes cover 0/1/128/255 and existing
owner scores 399/400. Both lookup modes occur in actual full-caller queries.

These cases record a 1 MiB arena, containing the actual generated record table
and 17 availability records with original strides 581 and 42735. Arena offsets:
calendar header 18000, competition identities 18100/18130, owner 18200, score
18300, parent-reference IDs 18400, generated table 20000 (96 entries), and
calendar 30000 (17 entries). Root clubs remain at 16000/16245. Each generated
physical record has a distinct normalized identity; matching stored IDs do not
collapse identities. Runtime globals select these arena tables in the versioned
fixture constructor.

Three original caller sites now record actual 00897DC0 queries and invoke the
real original function. Passive entry counters on 0053B3D0, 005FD480 and
005FD6B0 replay original prologues, preserving flags. Baseline/observer equality
covers these additional hooks and the expanded arena.

The corpus contains 12,672 queries, including 3,654 in the new fixture series.
That series executes 4,788 actual parent lookups, 684 availability05 calls and
1,368 availability06 calls. The acquisition checker reconstructs the record
graph and ordered manager entries from recorded bytes, validates arguments
against candidate side and match metadata, then compares each result with the
existing Odin external_lookup port. No precomputed index or predicate result
is supplied to the port.

Additional mutation checks corrupt a returned token, selector/mode, the actual
availability byte and parent-reference ID. The last two must alter query replay;
they demonstrate that the checker consumes the recorded tables and links.

This completes the generated-record addition to the synthetic full-caller
corpus. It does not establish every graph shape or a live-state acquisition
domain. Full independent scoring/proposal generation, dispatcher integration
and live equality remain open.


## First independent scoring block

CCH4 adds a checkpoint at 006C6EF0. The port now computes nearest opposing
player distance, direct candidate tactical word and both initial numeric/position
scores from the recorded arena, independently of observed score values.
All 6,270 checkpoints match. The first two raw ftol inputs are also recomputed
with exact PC arithmetic. [Contract, domain and wider numeric oracle](../functions/choice-initial.md).

This replaces only the first scoring block. Later context/neighbor/action
adjustments and proposal generation still execute in the original oracle. Full
independent scoring, full-state domain closure, dispatcher integration and live
remain open.


## Independent goal/tactical correction

CCH5 extends each initial checkpoint from 20 to 36 bytes: after candidate,
distance bits, tactical word and two signed initial scores, append goal-called
and AL-result dwords, then signed bound/quality scores at 006C6FC6. Header magic
is 0x35484343; the eight-dword header and 24-dword case header retain their
layout. Historical CCH3/CCH4 counts above describe earlier corpora.

The current checker computes both blocks independently from inputs. Additional
fixtures distinguish subject bit 32 from candidate bit 32 and assert reached
coverage of all six goal/flag combinations plus half skips.
[Contract and limits](../functions/choice-goal-adjust.md).

## Independent manager composition: current format CCH6

Current magic is 0x36484343. The final header width is now 52 bytes for each
initial/goal/manager checkpoint; other header fields/layouts remain unchanged.
After the first 36 bytes, append four signed dwords: manager context (local
3C), original context times -4 (30), numeric adjustment (38), and quality (1C).
Earlier CCH4/CCH5 descriptions above are historical.

The new 006C711A checkpoint preserves registers/flags and executes the original
five bytes in a trampoline. Replay supplies raw arena inputs to the composed
manager port and checks the independently selected order of external queries,
their results, four final locals and reached F1 raw conversion values.
[Manager composition and remaining coverage](../functions/choice-manager-context.md).

## Current format CCH7: first roster identity

Magic 0x37484343, 756 calls (252 fixtures × three precisions). The initial/
goal/manager checkpoint width is now 60 bytes: append called/index dwords to
the CCH6 52-byte layout. Called=0 and index=FFFFFFFF means the roster helper
was skipped; called=1/index=FFFFFFFF means it was called and returned null.
A non-null result records its exact first index 0..19 in the selected roster.
The new call observer executes the original 006E1CD0 and preserves its pointer
return. All other event/header layouts retain their prior sizes.

New fixture IDs 220..251 isolate null/non-null targets, no match, duplicate
activity ordering, first-query/numeric bypasses and distinct subject/candidate
sides. Each of 16 variant/side-relation cells contains six reached checkpoints
(two candidate teams × PC24/53/64). Coverage assertions require the exact
native returned index for every new case, separately from final quality.
[Identity matrix and limits](../functions/choice-manager-context.md).

## Current format CCH8: position/attribute/tactical block

Magic 0x38484343, 900 full calls (300 fixtures × three precisions). The initial/
goal/manager/position checkpoint is 76 bytes: after the CCH7 60-byte layout,
append signed context (3C), base-times-minus-four (30), numeric adjustment (38),
then unsigned box result. Other headers/event sizes retain their layouts.

006C723B observes the final locals before the next tactical-word test. The
original box helper is called through its return observer. Replay independently
computes this block from manager results and raw input attributes/flags, checks
both numeric sequences and their ordered raw f80 values, and compares final
locals. [Contract and bounded domain](../functions/choice-position-adjust.md).

## Current format CCH9: attribute/RNG gate

Magic 0x39484343, 1044 calls (348 fixtures × PC24/53/64), checkpoint width
104 bytes. Append to the CCH8 76-byte layout: gate-called u32, signed product,
bound and saved draw, threshold raw binary64 u64, neighbor-called u32.
Skipped tactic-one gates retain zero in all six appended fields. Other header
and event widths remain unchanged. The RNG event list still includes the
actual 006C7293 root and any recursive calls; this extension does not replace it.

The gate RNG observer reads the caller's product and threshold before calling
the actual RNG. It records the returned value afterward. The helper observer
at 006C72C4 invokes the original neighbor function. Independent replay checks
bound construction, original double rounding, actual PRNG result/state and
whether the helper is reached. [Exact gate contract and remaining scope](../functions/choice-attribute-gate.md).

## Current format CCHA: composed neighbor and target

Magic 0x41484343, 1140 calls (380 fixtures × PC24/53/64), checkpoint width
148 bytes. Append to the CCH9 104-byte checkpoint: packed canonical helper
I/O u32 (low x/y inputs, high x/y outputs), helper return u32, three-dword
RNG before and after, target x/y/moved u32, distance f32 bits and signed quality.
Offsets are 104,108,112,124,136,140,144 respectively. Header/event widths other
than the combined checkpoint retain their layouts.

The two incoming-byte lanes are zero: the helper either overwrites the output
bytes or proves them dead by returning false with both attributes zero. That
early guard is checked natively for exact preservation, then its I/O is recorded
as zero. Other actual written coordinates are recorded and independently
compared. A skipped helper leaves its entire appended helper payload zero.

The passive 006C740D checkpoint and full baseline/observer equality cover the
caller wrapper and subsequent code. [Composition, normalization proof and scope](../functions/choice-neighbor-step.md).

## Current format CCHB: byte lane, ordered draws and geometry

Magic 0x42484343, 1332 calls (444 fixtures × PC24/53/64). Combined checkpoint
width is 192 bytes. After the CCHA 148-byte prefix append entry RNG (3 u32),
entry draw cursor, exit RNG (3 u32), exit draw cursor, packed lane/attack-box/
own-box byte lanes, signed quality and target-distance f32 bits. Offsets are
148/160/164/176/180/184/188 respectively. Other header/event sizes are unchanged.

Entry state/cursor are captured at 006C740D after the neighbor step; exit and
values at 006C75DD. The full RNG replay validates each entry snapshot at its
exact root boundary. Independent stage composition checks the full draw interval
and final RNG, lane, quality and geometry from raw inputs and preceding port
results. [Detailed contract and coverage](../functions/choice-lane-adjust.md).

## Current format CCHC: weighted opponent density

Magic 0x43484343, 1476 calls (492 fixtures × PC24/53/64), combined checkpoint
width 208 bytes. Append to CCHB: weighted count u32 at 192, signed final quality
at 196, power-called u32 at 200 and signed consumed power bonus at 204. Other
headers and event widths retain their layouts.

006C76C6 records count/quality. The existing actual ftol wrapper at 006C76B9
records reached power/bonus. Replay computes the count and branch from roster,
independent target and prior lane quality, then composes the existing verified
integer power bonus. Raw original f80 conversions remain checked separately.
[Contract and fixture coverage](../functions/choice-density-adjust.md).

## Current format CCHD: source action and conditional penalty

Magic 0x44484343, 1572 calls (524 fixtures × PC24/53/64), combined checkpoint
width 256 bytes. Append to CCHC: packed source/target byte coordinates at 208,
f32 argument bits at 212, returned byte/short at 216 (value low byte, raw short
bits in bits 8..23), entry RNG at 220, entry draw cursor at 232, exit RNG at 236,
exit draw cursor at 248 and signed quality at 252. Other event/header widths
retain their layouts.

006C76C6 now captures the action entry state/cursor. A real-call wrapper at
006C76F4 records actual arguments and return/short; 006C771E captures final
state/cursor/quality. Independent replay reconstructs arguments from preceding
ports and raw source records, composes the complete helper, and verifies the
optional 006C770C draw and global stream continuity.
[Contract, identity and coverage](../functions/choice-action-adjust.md).

## Format CCHE: first selector-specific score

Magic 0x45484343, 1716 calls (572 fixtures × PC24/53/64), combined checkpoint
width 268 bytes. Append to CCHD: selector-conversion-called u32 at 256, signed
bonus at 260 and resulting signed quality at 264. The existing numeric list
still records actual raw f80 and full EDX:EAX at 006C77F6. Other event/header
sizes retain their layouts.

006C77FF records quality before subsequent scores. Independent replay composes
candidate goal distance or ordered attribute products/sums, checks the strict
source-target distance gate and count gate, then compares raw f80, integer and
final quality. [Contract and precision-sensitive coverage](../functions/choice-selector-adjust.md).

## Format CCHF: pressure/context correction

Magic 0x46484343, 2004 calls (668 fixtures × PC24/53/64), combined checkpoint
width 284 bytes. Append to CCHE: branch u32 at 268 (0 skipped, 1 division,
2 multiplication), coefficient f32 bits at 272, context-four i32 at 276 and
secondary context i32 at 280. Other header/event widths remain unchanged.

A passive 006C78E9 checkpoint captures resulting slots. The numeric list still
records actual raw f80 and full EDX:EAX at 006C784E/006C78CB and 006C78E0.
Replay independently composes branch predicates, coefficient and operands;
checks conversion presence/order, raw values and both resulting slots.
Source class-ID fixtures add an arena object at offset 0x18600, reached via
source record +1A. Module globals for the six unit-coefficient and three
0.6-coefficient classes are supplied as 101..106 and 201..203; default ID 999
selects 0.2. These fixed synthetic identities are part of the acquisition setup.
[Contract, arithmetic and bounded coverage](../functions/choice-pressure-adjust.md).

## Format CCHG: exact-word-1 tactic guard and score

Magic 0x47484343, 2292 calls (764 fixtures × PC24/53/64), combined checkpoint
width 336 bytes. Append to CCHF: entry RNG state at 284, entry draw cursor at
296, exit RNG state at 300, exit draw cursor at 312, normal-completion u32 at
316, signed quality at 320, context-four at 324, secondary at 328 and numeric
adjustment at 332. RNG states retain the three-u32 CRT/index/bias layout.
Other header/event widths are unchanged.

006C78E9 captures entry state and slots. 006C79D5 captures normal completion;
nonzero 006C7909 rejects early and only records exit state/cursor through the
real RNG observer. Initial slots remain the earlier captured values. Replay
checks the full-stream entry boundary, real recursive guard trace, both source
position predicates, raw f80/ftol at 006C7961 and all four output slots. Rejected
candidates must not reach later numeric events or proposals.
[Contract and rare zero-draw fixture](../functions/choice-tactic-one.md).

## Current format CCHH: source/target-box scores

Magic 0x48484343, 2676 calls (892 fixtures × PC24/53/64), combined checkpoint
width 356 bytes. Append to CCHG: reached u32 at 336, conversion mask u32 at 340
(bit 0 square, bit 1 linear), square i32 at 344, linear i32 at 348 and final
quality i32 at 352. A passive 006C7AAA checkpoint captures final quality; real
numeric wrappers record presence and consumed values at 006C7A6F/006C7AA1.
Other header/event widths retain their layouts. Original call source X is now
supplied in the case header and may be 0/4; its source Y may differ from the
source record position. [Contract](../functions/choice-source-box.md).

## Current CCHL independent replay (2026-10-20)

Magic `0x4C484343`, 3,492 calls, 440-byte combined checkpoints. CCHI added
cross corrections (392 bytes), CCHJ route (420), CCHK near (440); CCHL adds
relationship/trait and selector/precision fixtures. Earlier counts above are
historical milestones. The current production port independently generates
all scores, proposals and winner from raw/normalized inputs, without observed
helper results. See [full contract](../functions/choice-caller-port.md) and
[dispatcher integration](../functions/decision-choice-followup.md).

Current results: 9,132 candidate checkpoints, 8,664 reach the final score blocks,
58,347 RNG events, 86,943 numeric events, 8,583 proposals, 1,239 winning calls.
All 162 mutation kinds (270 attempts) detected. No live-match validation.
