# Manager context: 006C6FC6..006C711A

The [byte audit](../experiments/choice-manager-context-audit.json) checks all
110 instructions / 340 bytes against the original PE and the double at
0096D410 (`-5.0`). Reproduce with `python3 tools/choice_audit/manager_context.py`.
This is a static contract; it does not close the full input domain.

At entry ESI is match, EBP candidate, EDI zero. The block initializes local
44/4C/50 to zero. If `[match+4792]+14` is non-null, its signed word +69 gives
`context = (word - 12) * 25`; otherwise context remains zero. Local 3C gets
context, local 30 gets `-4*context`, local 38 gets zero.

The candidate's side selects metadata club +1C/+20 and byte +40/+41.
`mode = (byte == 0)`. All queries call the real `00897DC0` with that club:

1. Query selector 0. If its returned record pointer equals candidate+69,
   add 1000 to quality (local 1C) and skip the remaining queries.
2. Otherwise query selector 1. If this differs from candidate+69, enter the
   numeric branch below; no roster lookup is performed.
3. Otherwise query selector 0 again, then call `006E1CD0` in the **subject's**
   side roster (match+9032+subject.side*208). Preserve first identity match,
   including null. If no match, or that first matching player's signed slot
   +19 is negative, add 1000 to quality. An active first match gives no bonus.

Thus candidate side chooses the external club, while subject side chooses the
roster. Replacing pointer equality with IDs, filtering inactive entries before
lookup, rejecting null up front, or memoizing the repeated query changes the
original contract.

## Numeric mismatch branch

006C70F7 loads candidate f32 +F1, duplicates it, squares it at the current
x87 precision and multiplies by the exact double -5 at that precision. Actual
`__ftol` truncates the result; its low dword is used. Subtract it from context
(local 3C); local 38 receives its negation. The duplicated original float is
popped. Local 30 remains based on the original metadata context.

`numeric.choice_manager_value` ports this sequence for signed zero or finite
absolute F1 in 2^-16..5000. Both arithmetic instructions round separately at
PC24/53/64, using exact dyadic integers. The raw result uses 2^-80 units.
All values in this bounded domain fit the signed dword result.

The [numeric report](../experiments/choice-manager-numeric-result.json) covers
12,288 cases / 24,576 raw-f80 and integer comparisons, with zero differences,
identical repeats and four detected mutations. Of 4096 inputs, 4085 have
precision-sensitive raw results and 245 have precision-sensitive integers.
The native oracle executes the actual original sequence and converter with a
private RET boundary and passive f80 observer. It checks x87 control/TOP.
The shared loader patches an unrelated unused penalty fragment.

The corpus includes both signs, signed zeros, endpoints, boundary-adjacent
values and deterministic generated inputs. It is not exhaustive f32 coverage.
NaN, infinity, subnormals and nonzero magnitudes below 1 are excluded. No live
capture or complete manager branch selection is claimed. The composition and its full-caller checkpoint are described below; targeted
full-caller identity coverage remains open.

## Independent composition and caller checkpoint (CCH6)

`geometry.choice_manager_context` now composes the actual `external_lookup`,
`record_lookup` and F1 numeric ports. Inputs contain the record graph, ordered
manager entries, candidate token, subject-side roster tokens/slots and optional
signed context attribute. No captured query result or proposed score is an
input. It preserves the first pointer match, including null, repeated selector-0
query, and the original base context for local 30 even when local 3C changes.

The full caller has an additional passive checkpoint at 006C711A, before the
position predicate. It records locals 3C/30/38/1C. Baseline/observer comparison
also covers this hook; its trampoline replays the original MOV AL,[EBP+27]
and MOV ECX,EBP. Arena replay independently computes the prior goal quality,
then the manager block, checks its selected query sequence (including tokens),
and compares every reached F1 raw f80 input/result at 006C7107.

Fixtures now vary context presence and signed word values -32768, -1, 11, 12,
13, 32767 and 100. The current full-caller corpus remains bounded: ordinary,
reserve and generated graph shapes, candidates on their existing match side,
and 1/2/3-query paths. The original CCH6 matrix did not cover targeted
null/duplicate/inactive combinations or deliberately different sides. CCH7
adds the bounded identity matrix described below; full state coverage remains
open. The standalone lookup contract covers these identity rules separately;
it does not substitute for the remaining full-caller coverage work.

Current regression: 6,300 checkpoints, zero differences across 660 calls and
identical repeats; 1/2/3-query paths occur 27/6096/177 times. All 30 mutations
are detected, including the context word and first matching roster activity.

## Targeted full-caller identity coverage (CCH7)

The next 32 fixtures (96 calls under PC24/53/64) execute eight variants for
both physical candidate teams, with equal or deliberately different subject
and candidate side bytes. All fixtures reach exactly one manager checkpoint.

| Variant | Primary selector-0 target | Subject-side roster | Expected lookup |
| --- | --- | --- | --- |
| 0 | non-null | no matching identity | null |
| 1 | non-null | active index 3, inactive duplicate at 9 | index 3 |
| 2 | non-null | inactive index 3, active duplicate at 9 | index 3 |
| 3 | null | no null identity | null |
| 4 | null | active null at 3, inactive null at 9 | index 3 |
| 5 | null | inactive null at 3, active null at 9 | index 3 |
| 6 | candidate's record | bypass roster (one query) | not called |
| 7 | different selector-1 record | numeric branch (two queries) | not called |

Variants 0..5 make selector 1 return the candidate's record, so the third query
and real `006E1CD0` call are mandatory. The selected roster is a separate
contiguous copy at arena+40000; the opposite side points at arena+45000 with a
different first-match/activity outcome. This makes wrong-side lookup observable
when the subject's side differs from the candidate's side. Record tokens retain
physical pointer identity even where stored record data match.

A wrapper at original call 006C70DD invokes the actual lookup and records its
called tag and first returned roster index (FFFFFFFF for no match). It returns
the original pointer. Every instrumented full caller is still compared with an
uninstrumented baseline, and every reached returned index is checked against
independent Odin composition. Null result and null target are kept distinct.

These are synthetic, valid-pointer states used to separate side/identity rules;
they do not establish that a normal live match reaches mismatched side bytes.
The source and candidate database pointers remain valid. The fixtures do not
claim complete graph/state coverage or a port of later candidate scores.

CCH7 regression: 756 complete calls, 6,396 manager checkpoints, zero differences
and identical repeats. All 34 mutations are detected. The new first-identity
mutations replace the first null/non-null match with a different **valid** record
pointer; the later duplicate must then become the first match. These checks
exercise ordering rather than only rejecting malformed pointers.

Live 2026-10-20 exposed F1=0.9845366477966309 (bits 3F7C0A98). At that milestone the decoder domain started at 0.5; the refreshed 12,288-case numeric oracle includes this value and adjacent boundary floats, with zero differences.

Live 2026-10-21 exposed F1 bits 3E00D1B6 (about 0.1258). The decoder now uses an exact 2^-40 input grid and exports raw results in 2^-80 units. The refreshed 12,288-case original x87 oracle includes that input and the new lower boundary, with zero raw/integer differences; full-caller replay decoding was updated to match. The recorded 3492-case full-caller regression also passes.
