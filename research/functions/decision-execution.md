# From decision to action execution — 2026-10-21

Target: cm0102.exe SHA256
`0c78e7da6d0bcb4603fa179449bbe6d1b6b5e1c627a22c445d14d489bd9bff86`.
Ghidra confirmed the currently open program. All exported instruction bytes
were independently checked against the PE. The original game was not attached
or modified during this work.

## Two outgoing decision edges

Early edge `007139CB` receives ESI=source and one already pushed dword `1`.
The preceding fragment's ESP is therefore -4 relative to its entry frame.
`MOV ECX,ESI; CALL 0070EC80` invokes thiscall `(source, byte argument)`.
The action consumes its stack argument (`RET 4` on all three return paths).
After it returns, `007139D2` unconditionally stores word `source+198=0x10`,
then jumps to `00713CC5`. The store occurs even if the action returns through
its source-identity rejection. Do not assign a football meaning from 0x10 alone.

`00713CC5` calls the local list destructor `0068D040` at original frame+78,
sets the exception-unwind state at frame+2B4 to -1, returns AL=0, restores
FS:[0], nonvolatile registers and 0x2A8 bytes of local stack, then `RET 4`.
The destructor walks node+6, calls `0068D010` then `00944C94` to release each
node, and advances the head at list+2. Allocation identities/lifetime and
node payload destruction require their own integration; a logical empty list
is not evidence that the original allocations were released.

Normal edge `00711A87` first compares float frame+18 with double 3.0.
When C0 is set and signed frame+10>0, it subtracts `trunc(frame10/5)` from
frame+44 with dword wrapping. This reaches `00711ABA` without RNG or helper
calls and overwrites scratch EAX/EDX/flags. An unordered x87 comparison also
sets C0, so NaN cannot silently be treated as an ordinary false comparison.
The next block through `00711B1A` reads source+19E, tactical role via
`006C38C0`, byte +10A, float +9D and source side/Y; it can alter frame+14 and
frame+10. It is a separate candidate numeric/role milestone, not an action call.
Neither edge can be skipped when composing the next dispatcher boundary.

## Complete intraprocedural action graph

`0070EC80` has **1788 reachable instructions**, five resolved indirect jump
tables, **72 direct call sites / 21 targets**, and **27 direct RNG sites**.
Returns are `0070F78F`, `0070FFF3`, `00710267`, each `RET 4`.
Ghidra's function body contains only 1671 instructions: 117 switch-arm
instructions are missing from that body. The checked GNU disassembly fills
those arms, and all destinations were traversed; none of the 1788 code
instructions is unreachable from entry when branch alternatives are allowed.
This is structural reachability, not proof that every branch combination is
semantically feasible.

[Raw instructions and five helper exports](decision-execution-static.json),
[byte/CFG audit](../experiments/decision-execution-audit.json),
[two-level dependency inventory](decision-execution-dependencies.json).
Reproduce: `python3 tools/choice_audit/decision_execution.py`.
The audit reruns the raw decoder and compares every instruction and byte.

The 21 direct targets are:

| Targets | Current contract status |
| --- | --- |
| 00945640, 0090CFC0 | Existing ftol/PRNG mechanisms; new call sites and input bounds still require action-prefix oracle |
| 006BB950 → 00716450 | Complete action-specific multiplier closure ported and independently checked below |
| 006C38C0, 006C3A00 | Existing role/flag queries; action call sites and aliases need composition checks |
| 006CB650, 006BB9A0 | Direct leaves in Ghidra's call inventory; leaf status alone is not a port |
| 006CFC60, 006CFCD0, 006BB8D0 | Each has one direct callee; outcomes feed action routing |
| 006C87E0, 006CFE10, 006CEB90 | Large unresolved closures (133/54/47 call sites at the next level) |
| 006D6F70 | 15 call sites at the next level; comment/event machinery must retain RNG/state effects |
| 006CDA20, 00716E10, 0070D430, 006CD770 | 14/26/20/19 next-level call sites; not yet closed |
| 006F0630, 00716C90, 006F4920 | 2/3/4 next-level call sites; not yet closed |

The second-level inventory is explicitly **not** a complete transitive action
closure. This distinction prevents declaring the full action implementation
ready simply because all direct calls have names.

Direct action stores already show why the full match graph is needed:
match +8EA7/+8EA8/+8EAE/+8EB2, +F582, +478A, +8EA9/+8EAB,
side counters +8D46; source/other-player +16/+198/+4/+35/+19C/+2B/+FD/+5,
and source float +1A2. Helpers add further writes and aliases. These are an
inventory of visible direct stores, not a complete transitive write contract.

## Selected next execution boundary

Use **0070EC80..0070ED1F**, with the source-rejection return as a second exit.
This boundary includes real state writes and its complete helper closure is
small: actual ftol, the existing bounded PRNG, and `006BB950 → 00716450`.
It stops before the next two RNG calls and the unresolved `006C87E0` closure.
It is an action prefix, not the whole action or whole early dispatcher exit.

Inputs: ECX=source; byte argument on stack; source float +4D, side +27,
match pointer +19E; match+F582 identity and own-side byte counter +8D46;
40 roster records at match+4796 with stride446, each +69 pointer, +1A2 float,
signed record+5D; explicit x87 PC and complete PRNG state/table.
Only selected present records need readable +5D and valid numeric +1A2.

The first instructions always truncate float source+4D with original ftol,
sign-extend its low word, calculate
`bound = (10000 - signed_word)^2 / 50000`, and call RNG at `0070ECB8`.
The low-word range keeps the square below INT32_MAX; bound is 0..36582.
Only then does it compare source with match+F582. Rejection still consumes
that RNG operation. Zero bounds must preserve the established zero-bound RNG
contract, not manufacture a draw or skip its trace record.

On an accepted source and nonzero argument, the opponent side (`source.side==0`)
is passed to `006BB950` with f32 bits40100000 (2.25), then the **source's own**
side byte counter is incremented by10 with byte wrapping. Argument zero
skips both effects. These side selections are different instructions.

Outputs: changed +1A2 bits for selected present players, own counter,
ordered first RNG and final state, accepted/rejected exit identity. For the
normal continuation also export its physical local frame/nonvolatile register
contract: ESP=-56 relative to callee entry, ESI=source, EBP=full first RNG
result, EDI=0, BL=argument. Higher EBX bits are inherited; do not invent them.
The locally initialized bytes/dwords must be retained if later instructions
consume them. Rejected execution unwinds the actual callee and pops its argument.
The prefix oracle must observe these contracts, input arena writes and x87 TOP,
compare unobserved/observed original passes, repeat and detect mutations before
composition with `decision_late_step`.

Next milestones: prefix oracle/port → continuous prefix integration → normal
continuation numeric/role block → full action dependency contracts. Full action
execution and renewed live coverage remain pending.

## Completed dependency: action-specific side adjustment

`geometry.action_side_adjust` ports the entire `006BB950(side,2.25)` loop and
actual `00716450` calculation. Exactly 20 slots on that side are visited;
only nonnull +69 records are processed. No match/slot filter is invented.

For each reached player, x87 multiplies +1A2 by2.25, stores f32 without
popping the extended product, compares that retained value with
`2*(25 - signed(record+5D))`, selects the lower bound on less-or-equal,
stores again and caps values strictly greater than100. The port preserves
negative zero when the comparisons do not replace it. No RNG is called.

[Original oracle and report](../experiments/action-side-adjust-result.json):
12,288 configurations across PC24/53/64 and both sides; 491,520 bitwise field
comparisons; 158,256 helper executions; 158,082 changed fields; zero differences.
All 256 signed record-byte values, absent records, unrelated-side preservation,
150 negative-zero outputs and cap boundaries occur. Native unobserved/observed
whole-arena results match, repeated files are identical, all writes are confined
to +1A2 and x87 control/TOP are preserved. Six mutation classes are detected.

Reproduce: `python3 tools/penalty_oracle/run_action_side_adjust.py`.
Domain: actual caller multiplier2.25, zero or finite absolute +1A2 in
2^-16..5000, valid selected record pointers, nearest-even x87 at the three
supported PC values. Other multipliers, NaN/infinity/subnormals, generic FP
status and intermediate write-event equivalence are not claimed. This result
does not execute the rest of `0070EC80` and is not live action validation.

## Implemented prefix and both-edge composition — 2026-10-21

`geometry.action_prefix` now executes the first bound/RNG, identity guard,
argument-byte branch, complete side adjustment and own-counter update.
The signed-word reciprocal was checked for all65,536 word values. Its maximum
bound is **36582** (correcting the initial planning estimate36581).
Float+4D is finite with magnitude<=2^31 in the port; its original ftol low
word is consumed, including wrapping above signed-word limits. Ignored roster
metadata is not needlessly required on rejected/argument-zero paths.

[Standalone oracle](../experiments/action-prefix-result.json):12,288 cases,
8190 continuations,4098 rejections,5850 side-helper branches,2646 zero RNG
bounds,258 counter wraps and3510 arguments with nonzero high bytes. Full
PRNG order/state, player fields/counters, actual stack/nonvolatile contract
and initialized physical frame bytes match. Native original/observed passes
and repeated files agree;17 mutation classes detected. This invokes only the
prefix, with a real callee RET4 on rejection.

`geometry.decision_execution_prefix` composes it with `decision_late_step`.
The source, attributes, counters and PRNG come from initial raw state and the
independent preceding results. Reached record+5D data has an explicit presence
mask: omission is rejected. Prefix EBX and its known mask are derived from
the preceding port plus argument BL; captured intermediate EBX is not supplied
as an answer. [Continuous oracle](../experiments/decision-execution-prefix-result.json):
52 entries,24 real original action-entry calls,24 side adjustments/counter
wraps,4741 RNG events,0 differences.24 missing-record tests are rejected;
17 mutation classes, native scratch perturbation and stack checks pass.

## Implemented normal continuation — 2026-10-21

`geometry.decision_normal_continuation` covers all42 instructions through
exclusive711B1A, including actual role-table semantics and exact PC rounding
of `source9D*250 - 5000`, truncated by original ftol and added with wrapping
to frame+14. Role1 can subtract25000 from frame+10 for side0,Y<6 or side1,Y>=6.
The earlier ratio branch uses the incoming frame+10, before that subtraction.
No RNG or player write is introduced; all nonvolatile registers remain live.

[Standalone normal oracle](../experiments/decision-normal-continuation-result.json):
24,576 entries,16,380 role calls,1296 numeric calls,6816 net frame+44 changes,
954 net frame+14 changes and888 half-related adjustments. There are6048 NaN
comparisons (including signaling inputs) and4032 infinity comparisons under
masked x87. The entire frame and raw pre-ftol value agree; repeated outputs,
original/observed passes, whole-arena/nonvolatile/CW/TOP checks and8 mutation
classes pass. The reached +9D numeric domain is zero or finite absolute
2^-16..5000; other values may remain ignored on unreached branches.

`geometry.decision_branch_step` joins both edges and keeps a single PRNG.
[Both-edge continuous oracle](../experiments/decision-branch-step-result.json):
52 initial entries,28 normal continuations (20 numeric calls),24 action
prefixes,4741 ordered RNG events,0 differences. Normal entries include two
BL-only masks and26 full-EBX masks.13 mutation classes, repeated native
execution and52 scratch perturbations pass. Source+198=0x10, the remaining
0070EC80 body, the local list destructor and the next normal branch starting
at711B1A are still outside this proof. No new live capture or full-match
validation is claimed.

Commands:

```
python3 tools/penalty_oracle/run_action_prefix.py
python3 tools/penalty_oracle/run_decision_execution_prefix.py
python3 tools/penalty_oracle/run_decision_normal_continuation.py
python3 tools/penalty_oracle/run_decision_branch_step.py
```

[Binary formats and compiler note](../structures/decision-branch-oracle-v1.md).
Continuous checkers use `-o:none` to avoid a measured expensive LLVM EarlyCSE
pass over large aggregate values. Optimized compilation performance remains
unverified. Repeat and mutation copies are deleted after successful runs;
original corpora remain available for regression.
