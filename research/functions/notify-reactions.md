# Category 12 reaction contract — 2026-10-23

Scope: static control/data-flow audit of `00630EE0` against the original
`game/cm0102.exe`. This is **not** a native reaction oracle or a completed
Odin port. Existing message APIs continue rejecting category 12.

Reproduce: `PYTHONDONTWRITEBYTECODE=1 python3 tools/penalty_oracle/audit_notify_reactions.py`.
The audit reuses the independent objdump/byte/relocation/category-table audit
and checks 24 semantic anchors. [Machine report](../experiments/notify-reactions-static-result.json).

## Entry and common behavior

Only event types 77–81 have category 12 in the checked 128-byte lookup.
Source-null and route0 recipient rejection return before construction/RNG.
Once admitted, all five types execute `0090CFC0(32000)` at `0063101E`,
including branches which later ignore that result. Type81 branches before
checking the low byte of `first`.

Let `r = i16(u16(first_draw))`, matching comparisons against **AX**,
not full EAX. Byte comparisons against source fields use signed AL.
Initially reaction `BL=-1`, local effect byte at `ESP+13=0`.
Parameters 9 and 10 receive the sign-extended reaction and effect bytes.

For types77–80, let `T = *(u32*)this + source.id * 31`.
`T+12` and `T+13` below are hexadecimal offsets. The separate global table
at `*(u32*)00AE2D0C + source.id*79 + 0C` must also be provisioned.
No source-ID bounds check occurs in this block.

## Types77–80

| first low byte | kind | Decision and writes |
| --- | --- | --- |
| 0 | 77 | r==0: reaction2, T+12=FF, T+13=0. Otherwise signed r<5: reaction1, T+13=0. Otherwise reaction0, no T writes. Relation effects described below. |
| 0 | 78,79,80 | reaction-1, effect0; no reaction table writes and no global-bit clear. |
| nonzero | 79 | signed r<30000: reaction2, T+12=FF, T+13=0. Otherwise RNG(5): nonzero gives reaction1 and T+13=0; zero calls RNG(4), gives reaction3 and adds low-byte(draw+1) to T+13 modulo256. |
| nonzero | 78 | signed r<29500: reaction2, T+12=FF, T+13=0. Otherwise r<30000: reaction1, T+13=0. Otherwise reaction0, no T writes. |
| nonzero | 77,80 | reaction-1; no T writes. |

**Every nonzero-first path** for77–80 clears bit0 of the global stride79
record at `006314DD..006314F8`, even if kind77/80 has no other effect.
All these paths retain effect0 and restore EBP to source club before handoff.
They do not call the manager relation helpers.

Type77/first0 relation conditions:

- r==0: positive effect only if signed source+59 >10.
- r!=0 and signed r<5: positive effect only if signed source+59 >15
  **and** signed source+57 >10. The jump from `00631392` reuses the
  comparison at `006312F3`; checking only the first field is wrong.
- Otherwise: negative effect only if signed source+5D <5.

Positive/negative branches set effect to1/-1 **before** testing source club.
A null club therefore does not suppress the message effect parameter.
If a direct club manager exists, positive branch executes
`00547840(source,manager)` and conditionally `00547C50`, then
RNG(signed source+59), calling `00547A10(source,manager,1)` iff draw>5.
Negative branch executes `00547810` and conditionally `00547C10`, then
RNG(signed source+5D), calling `00547AF0(source,manager,1)` iff draw==0.
Without a direct manager these helper calls and additional draws are skipped.

## Type81 and remaining dependencies

The initial draw is consumed but not used to choose the type81 reaction.
`004CF5A0` resolves the player using global00AE1050 and source.
No resolved player, no source+61, or no source club yields reaction0/effect1
and proceeds to the ordinary handoff. These are dependencies to execute,
not constants which may be substituted into a full oracle.

With player/source+61/club present, bits20000/20/40 of player+45 select
up to three ordered pairs RNG(signed source+5B), RNG(25), followed by
`008674E0` if the first draw is greater. The remainder can change signed
player+44, source+57/+59/+5D and `[source+61]+44`, and call the positive
relation helpers. The alternate `00419840` path at006311CC returns through
0063152A **without dispatching a message**. A checker must allow zero captures.
Full type81 helper behavior is still open; this document does not assign
semantic names to those fields or claim all dependencies have been ported.

There are18 RNG call sites in the reaction block, not18 draws per invocation.
The existing RNG implementation `0090CFC0` also needs its real cursor/end/seed
state: DE1F60, DE2798, DE1F5C and backing table. A zero bound returns0
without advancing the cursor; cursor exhaustion calls00946A04. Do not use a
constant-return stub or assume that every call advances the PRNG.

## Next implementation boundary

Start with complete types77–80 under forced route1, keeping the original
constructor/setters and actual RNG. First cover null club/direct manager,
then include the relation helpers rather than substituting their results.
Compare222 initialized message bytes, both complete reaction tables,
source/club/manager state, exact ordered RNG arguments/results/state, and
ABI/x87/SEH. Compare observer-enabled and unobserved original executions.

Required boundary fixtures: first0/1/128/255; draws0/1/4/5,
29499/29500/29999/30000/31999; signed source bytes -128/-1/0/1/4/5/10/11/15/16/127;
T+13 near255 for addition wrap; global flag0/1/FE/FF; manager absent/present;
RNG(5) zero/nonzero and RNG(4) all results. Include route0 rejections that
consume no RNG. Mutation checks must detect omitted initial draw, unsigned
AX comparisons, wrong stride, missed global-bit clear, incorrect effect sign,
and missed second guard for type77 reaction1.

Type81 follows separately with real resolver/player-method/relation graph;
then compose reactions into expiry/history/queue. A static audit closes only
the contract-discovery substep, leaving behavioral equivalence open.

## Native oracle and bounded Odin port — 2026-10-23

`records.notify_reaction_no_club` implements77–80 with null source club/nation,
forced nonzero low route byte, explicit original RNG state/table and a trace.
It shares ordinary message construction and replaces reaction parameters9/10.
Other production message APIs continue rejecting category12; integration is
not silently enabled for callers which cannot supply reaction state.

Reproduce:
`PYTHONDONTWRITEBYTECODE=1 python3 tools/penalty_oracle/run_notify_reaction.py`.
Native harness maps a private original image, executes complete00630EE0 with
original constructor/setters and0090CFC0. Only dispatcher00786090 is replaced
by a222-byte capture boundary; excluded gate/manager/type81 dependencies fail
explicitly if unexpectedly called. The entrypoint of the game is not run.

- 3072 cases,768 per type, first low byte0/1/128/255 equally represented.
- 3189 actual RNG calls; trace compares site/bound/result/cursor before/after.
 Final cursor/bias/CRT state and all880 bytes of two guarded tables match.
- The51000-entry RNG table in the corpus is independently checked against the
 EXE section. Initial cursor/bias are fixture inputs, not stubbed RNG results.
 Cursors remain in-table, so refill and time-derived seeding are outside scope.
- 12 positive and45 negative effects; all other3015 effects zero. Reaction
 counts{-1:1728,0:240,1:203,2:880,3:21}. All four RNG(4) results observed,
 including5 byte-add wraps.
- 0 differences; repeat identical. For every case, observed and unobserved
 originals produce identical message/tables/final RNG state. ESP/nonvolatile
 registers, x87CW/TOP, SEH, source and name buffers are preserved.
- 750 output mutations rejected, including every initialized message byte,
 both reaction parameters, all three draws and selected table/metadata fields.
- Regressions use freshly built checkers against existing original corpora:
 ordinary preparation4096/0, continuous parent/alternate2624/0. Records check passes.

[Report](../experiments/notify-reaction-result.json).
Next: source club present, first with no direct manager, then real relation
helpers with a direct manager. Type81, queue/expiry composition and live
reaction evidence remain open.


Club-present77–80 with actual relation helpers is now independently compared:
7680/0, including nested RNG and empty/full/duplicate lists. See the
[club reaction contract](notify-reaction-club.md) for exact scope and remaining
identity-alias/type81/integration boundaries.
