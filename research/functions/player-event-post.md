# BC0 queue postprocessing and renderer boundary: F1–F10 — 2026-10-23

This series extends E's formatting-disabled boundary through actual784100,
782B70 and53B900. For eventBC0 the real renderer returns0 and leaves its
callback null. Therefore784100 exits before text-template/callback handling.
00419840 is not a dependency reached on this bounded BC0 branch; it remains
open for other relevant event paths, not a missing call in the branch tested here.

Reproduce:
`PYTHONDONTWRITEBYTECODE=1 python3 tools/penalty_oracle/run_player_event_post.py`.
[Machine report](../experiments/player-event-post-result.json).

| Step | Native coverage |
| --- | --- |
| F1 | Both controls zero: postprocessing skipped and scratch headA5 preserved |
| F2 | Global word low byte1 enables postprocessing with manager flag0 |
| F3 | Global word0100: nonzero high byte alone enables postprocessing |
| F4 | Actual manager flag reader returns1 with global word0 |
| F5 | Manager flag80000000/FFFFFFFF: any nonzero DWORD enables processing |
| F6 | Two actual784100 calls: primary and distinct secondary club |
| F7 | Two calls even when secondary club aliases the primary record |
| F8 | All1024 duplicate fixtures skip enabled postprocessing and preserve scratch |
| F9 | All1024 destination99 fixtures wrap and run both postprocessors |
| F10 | Original867240→event→ring→postprocessor→player tail and recursive cleanup |

Each group has1024 cases; these are ten bounded substeps of point10, not ten
whole-stage milestones. They share the underlying event and ring coverage.

## Exact behavior and club arguments

The native fixture uses eight actual human-manager rows with strideA6EF and
actual005FD210 reading row+9A01. DD6BEC is a full16-bit control word, including
high-byte-only fixtures. After a nonduplicate insertion,785D40 calls784100
when either this word or the actual manager flag is nonzero. The first call
passes the receiving person and their club+39; a non-null person+24 causes a
second call, even when both club pointers are identical.

784100 calls53B900 with the **club record**, not the person. It compares the
club's signed ID with globalAE235C−2*globalAE2350. The corpus uses four club
IDs and thresholds0..15, comparing both true/false results independently for
each actual call. Club identity is observed separately from this Boolean.

782B70 clears the first byte of the2000-byte scratch buffer, initializes the
callback output to null, classifiesBC0 and returnsAL0. Both direct caller
observers forward into the original helper, recording the actual result.
784100 sees a return other than2 and exits; remaining1999 scratch bytes stay
A5. No text is invented by the port. Original00419840,66F4E0 text formatting
and786D30 are fatal boundaries in this harness, not successful stand-ins.

The source event and all queue records remain bit-for-bit compatible with E's
ring algorithm. Duplicate suppression occurs before any postprocessing.
F10 begins at the first instruction of original867240; the production API
`player_update_record_active_post` composes the already bounded post-veto
entry from8672F8, queue insertion, postprocessing and the player tail in that
order. Full production prefix integration into reaction81 remains open.

## Validation

10240 original/port fixtures have zero differences. There are5692 queue copies,
4548 duplicate skips and8764 actual postprocessor/renderer calls;1172 club-policy
results are true. Full-corpus repetition must be identical. Each fixture also
runs without observers and compares complete ring, player/mapping, partition
metadata, counter and scratch head with the observed run. All other299 ring
slots,15 partitions, entire human-manager table, source/club/name/aux buffers
and neighboring records are guarded. The1999 scratch-tail bytes must remain
unchanged. ESP/nonvolatile registers, x87 control/TOP, SEH and exact player
cache pointers are checked.

The existing full784100/782B70 inventory contains2594 instructions and266
absolute relocations, independently checked against fresh disassembly and PE
bytes. Inventory includes other event/error branches without claiming their
runtime coverage. The indirect-jump operand at7833D3 is checked explicitly;
its branch is not reached byBC0. Event/queue/flag-reader inventories are also
reused and freshly audited. Every one of739 serialized output bytes is
individually mutated and must be rejected. Only one reference corpus is kept;
repeat/mutated files are removed after success.

Fresh checker regressions: E10240/0, D10240/0, earlier2001 postprocessing4096/0,
active81 10240/0 and continuous expiry/parent-alternate2624/0. Records package
check passes. All execution uses a private EXE mapping; no live game or source
EXE file is changed.

Remaining: integrate the full867240 guard prefix into the production reaction
path; compose BC0 with allocation/new partitions; wider source/player overlaps;
continuous reaction→expiry/queue and live validation. Other event types with
nonempty rendering/callbacks and00419840 require separate evidence. Point10
and stage5 remain open.
