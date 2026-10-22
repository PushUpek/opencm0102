# 006CFE10: post-correction loop selector

`geometry.action_loop_selection` ports one present-player selection from
`006D038F`. The input factor is already corrected by the preceding
[action_loop_correction](action-loop-correction.md). The port stops at ordered
outgoing event calls and either the parent's early return or `006D0564`,
before the loop advances to the next side. It does not execute event effects.

It first draws `bounded(50000)` at `006D0394`, then compares against the
signed low32 of `__ftol(f32_factor * f32(10))`. The multiplication rounds at
PC24/53/64. `draw >= threshold` produces no event and continues the loop.
This reuses the independently verified [threshold arithmetic](action-single-selection.md),
including negative thresholds, signed zero and signed64-to-low32 wrapping.

On admission, branches are ordered as follows:

1. **Own command 5.** Signed kind 6, 9 or 10 directly selects that code and
   returns early from the parent. Other kind bytes draw 5 at `006D03E0`:
   choices 0..4 map to `[9,9,9,6,10]`, with other=null, then continue the loop.
2. **Match byte+8EA9 ==4 and partner present.** Select code 11 with the partner
   as other, then continue. This takes priority over the usual kind dispatch.
3. **No partner.** Signed kind 1..5 directly selects the matching code with
   other=null and returns early. Other kinds draw 11 at `006D0474`:
   `[1,3,3,3,4,4,2,2,5,1,1]`, then continue.
4. **Partner present.** Signed kind 1..9 directly selects the matching code,
   passes the partner as other and returns early. Other kinds draw 9 at
   `006D04E8`, select code `draw+1`, pass the partner and continue.

There is an important original fallthrough in branch 3: random choices 6/7
call code **2** at `006D04C5`, then fall through `006D04CA` and call code
**5** at `006D055F`. The result must contain both ordered calls. Direct kind 2
instead calls code 2 once and returns. Every outgoing call receives the
current source and its original severity byte. Source=partner aliases are
retained as equal tokens.

`early_return` records an actual parent epilogue only on the direct-kind
paths. `false` means stop before the loop's increment, including no-event
paths. It does not imply that the whole function has completed.

## Evidence and scope

Run `PYTHONDONTWRITEBYTECODE=1 python3 tools/penalty_oracle/run_action_loop_selection.py`.
The native oracle initializes a private original frame at `006D038F` and
executes the original RNG, __ftol, dispatch tables and early epilogues. The
19 event CALL sites forward to recording boundaries with RET16; the helper
is not run. `006D0564` privately unwinds before advancing the index.

A baseline without RNG/threshold observers is compared with a passive observed
run: final RNG, complete ordered canonical event arguments, count and exit
kind match. Both preserve ESP/nonvolatile registers/CW/TOP/SEH and the entire
match arena. A second complete acquisition must be byte-identical. The
independent Odin checker compares threshold, exit, both possible event records
and each complete ordered RNG draw. Severity arguments are canonicalized to
the signed low byte consumed by the helper; ignored upper stack bytes are not
part of this contract.

The matrix covers 49152 cases, PC24/53/64, both current indices, all 256 kind
and severity input bytes, command 5 and an argument with ignored high bits,
null/same/distinct partner and match modes 0/3/4/255. All 11 outgoing codes,
19 call sites and every outcome of all three selection RNG bounds occur.
The comparison has zero differences: 77052 RNG calls, 37356 outgoing
records, 519 early returns and 489 ordered double-call cases. 1024 precision
triplets have different native thresholds. Both acquisitions are identical;
all 40 mutations are detected, including swapped event and RNG order.
Only one corpus is retained.

The [result](../experiments/action-loop-selection-result.json) contains exact
counts, source hashes and mutation checks. The
[audit](../experiments/action-loop-selection-audit.json) checks 482 original
instructions with a second decoder, 45 local rebases, all five dispatch tables
and the actual code2→code5 fallthrough. [Format](../structures/action-loop-selection-oracle-v1.md).

Accepted factors use the existing threshold domain: finite signed zero or
normal magnitude <=2^58, nearest-even PC24/53/64. Current player must be
present. Other input fields remain fixture locals. There is no correction/risk
composition, registration, helper-admission RNG, player mutation, index
increment or full-loop return claim. In particular, both recording boundaries
consume no helper RNG: continuous composition must insert actual helper work
before advancing to the next iteration.
