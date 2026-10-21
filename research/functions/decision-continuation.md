# Continuation after 007110BB — selected next boundary

[Instruction export](decision-continuation-static.json),
[numeric operands and helper assembly](decision-numeric-static.json).

The selected next boundary starts at 007110BB and has **two exclusive exits**:
007111F9 for the joined normal paths, 00711339 for stack mode byte +2BC==4.
Mode 4 is included as an early-exit outcome after 006CE310, before any later
mode-4 instructions execute. It does not write player+29 in this boundary;
its subsequent action remains outside the selected step. All other mode
bytes retain every pressure/constant/RNG branch through 007111F9.
For other modes the next CMP reads match+8EA9. FF writes word 200 to subject+29.
Otherwise `006BCBD0(match,subject,&local70,&local78)` computes a signed count
and short sum and can append player snapshots to the output list.

When count is zero, clamp local distance only if greater than double 3.5,
then multiply by float 60 and add float 57 before original `__ftol`; write AX
to player+29. When count is nonzero, negative signed low-word sum becomes zero
(the original clears all four bytes of local70). Multiply signed count by
sum squared with 32-bit wrapping, convert to x87, multiply double 0.75, negate,
truncate. For values below -500 call `0090CFC0` with signed (value+500)/3,
subtract 500, clamp to [-2000,32000], multiply by 0.75, truncate and write AX.
The actual PRNG bound can be negative; the existing generator contract must be
reused exactly, not normalized to a positive bound. This write is not yet a
ported extended step and no football meaning is assigned to field +29.

## 006BCBD0 dependencies and pitfalls

The decompiler omits float inputs and misidentifies some method arguments.
Instruction analysis establishes:

- ECX match, then subject, short-output pointer, list-output pointer on stack.
- Ordered cell at match+215E+(subject.y+12*subject.x)*5A. Opposite-side signed
  count at cell+58+side; pointer array at cell+2C*side. Nonpositive count skips.
- `00714D30` reads subject.side. `00714C60` tests candidate identity against
  subject's signed count +101 and pointer array +1AE. Capture actual counts
  and identities; do not substitute a boolean fabricated by replay code.
- Only candidates with nonnegative signed slot enter the arithmetic. Linked
  entries contribute count +2, otherwise eligible entries +1. Non-linked
  entries require busy >=0, tactical word !=1, and either +10A nonzero or
  flag +198 bit 100. Tactical lookup is the already analyzed 717410→6C38C0.
- Both paths use signed subject+19C divided by 20 (truncate toward zero),
  signed subject+107, and candidate+10A. Linked path additionally calls
  `006F4600`, which selects signed candidate+108 or +10A according to bit 2
  of the tactical **byte** at candidate.match+9796+side*18E3+slot. This is a
  different table from the tactical word lookup; no guessed equivalence.
- Linked contribution is trunc((selected+candidate10A-subject19C/20-subject107)
  * binary64 1.7). Add its low word to the short sum; double its low word for
  ranking. Unlinked contribution is trunc((candidate10A-subject19C/20-
  subject107)*binary64 1.7/(signed busy+1)); add low word and use it for ranking.
- Ranking compares signed low words >5; strict greater updates first/second,
  retaining original encounter-order tie behavior. When output list pointer
  is nonnull, append best then second via 0068D0D0, with payload size 1BE.
- 0068D0D0 allocates a 14-byte node and 0068CFC0 allocates/copies the **entire
  446-byte player**. Nodes hold data ptr +0, signed size +4, next +6, prev +A.
  List has count +0, first +2, last +6 and another field +A. Existing list
  content and aliases must be captured, not assumed empty. There is another
  list-related caller before this span; constructor alone does not prove entry
  emptiness. Allocation failure is outside the successful-allocation oracle domain.

`__ftol` at 945640 saves CW, forces truncation bits 0C00, FISTP qword and
restores CW; decompiler ROUND is misleading. PC24/53/64 can differ for a
binary64 1.7 product just below an integer; ordinary host f64 arithmetic does
not automatically reproduce PC64. Existing dyadic arithmetic needs extension
for division and this exact rounding sequence.

## Dependency validation completed

[Score-context oracle/port](score-context.md): 262,144 cases / 1,572,864
byte comparisons, no differences. [Pressure oracle/port](pressure.md):
1,536 complete helper cases, 4,608 scalar and 2,055,168 fixed-record payload
byte comparisons, no differences. Separate original x87 sequence: 3,146,112
comparisons, no differences; all corpora repeat identically. Original list
building/copying and the applicable successful CRT allocation path execute.
The explicit heap-mode-0 domain excludes allocation failure and other CRT
heap modes; logical list payload semantics are modeled without machine heap
addresses. No RNG call is present in the pressure helper itself.

## Integrated boundary contract

Input must retain the preceding cache result (entry EAX, preserved in EBP),
raw distance-local bits, stack mode byte +2BC, match+8EA9, score-context fields,
subject and ordered cell/candidate inputs, tactical word/role-byte tables,
actual before-list structure and copied payloads, RNG state/table and PC.
Do not infer an empty list from its earlier constructor. Known incoming frame
bytes must be captured for every conditional unchanged local; do not replace
them with zeros. The zeroed locals from the preceding validated span may be
asserted only when that span is part of the same measured entry contract.

Outputs: selected exclusive exit; subject+29 before/after (unchanged on the
mode-4 early exit); five score-context bytes; pressure count/sum where called;
complete resulting list/header/payloads; RNG calls with arguments/results and
state before/after; preserved cache identity in EBP; changed/untouched used
frame locals. Writes in this boundary include +28,+49,+4A,+4B,+58,+60,+6D..+70
and list header +78. Short-only writes to +70 preserve its upper two bytes,
while the negative-sum branch clears the entire dword. Unexecuted writes
retain incoming bytes. Mode-4 early exit must not synthesize a pressure result.

The integrated oracle and Odin port now compare 3,072 original executions
across PC24/53/64 with no differences and identical repeats. This includes
1,245 actual RNG calls (474 recursive), the distance transform, both 0.75
products, all 768 normalized frame bytes, copied list payloads and the raw
pressure result. Thirteen output mutations are detected. 126 inputs are
precision-sensitive. [Measured result](../experiments/decision-step-result.json).

The [v3 trace](../structures/decision-step-trace-v3.md) compares 144 complete
records, including nested draws and nonempty lists, without differences.
Missing-field and value mutations, first-difference ordering and repeatability
are checked. Existing v1/v2 still validate. Regression after integration:
909,792 spatial, 12,288 cache, 262,144 score, 1,536 pressure and 3,146,112
pressure-arithmetic cases, all without differences.

Live replay of this boundary remains pending. Existing live cache evidence
ends at its entry and does not establish equality for this continuation.
No full action, match scheduler or full-match equality is claimed.

## Extended composed boundary (2026-10-20)

The independently compared span now reaches before 00711370, including both
full-choice calls and list payloads. See [integration contract](decision-choice-followup.md).
This extends synthetic native verification; the live-match gate remains open.
