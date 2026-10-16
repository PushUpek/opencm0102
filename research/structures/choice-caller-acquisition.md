# Full choice caller: original acquisition and winner reduction

The native oracle executes complete `006C6A30`, including all taken helper
calls, in a private PE mapping. No applicable helper is mocked. The original
EXE SHA256 is checked before running. [Report](../experiments/choice-caller-acquisition-result.json).

For each of 588 cases (196 synthetic fixtures × PC24/53/64), first run the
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

The first corpus has 171 selected-candidate cases and 417 null results. A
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

## Binary format CCH4

All integers little-endian. Original pointers in the input arena use the fixed
private fixture base 20000000; they are identity data, never native pointers to
be dereferenced by an Odin consumer. The module mapping address is normalized
out of event sites/cursor states. Module globals and angle-word setup follow
the versioned fixture constructor and exact target EXE; they are not a snapshot
of a live game process.

Header: eight u32 values: magic 34484343, case count 588, maximum arena size
1048576, RNG event size 44, numeric event size 26, proposal event size 16,
external-query event size 36, initial-score event size 20. Each case records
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

This replaces only the first scoring block. Later goal/context/neighbor/action
adjustments and proposal generation still execute in the original oracle. Full
independent scoring, full-state domain closure, dispatcher integration and live
remain open.
