# Club-present reactions77–80 — 2026-10-23

`records.notify_reaction_with_club` extends the bounded category12 port to a
present source club, optional direct manager and actual relation operations.
The original dispatcher remains a capture boundary. This does not enable
category12 in the existing expiry/queue composition.

Reproduce:
`PYTHONDONTWRITEBYTECODE=1 python3 tools/penalty_oracle/run_notify_reaction_club.py`.

## Executed closure

The native harness executes complete00630EE0, original message constructor,
parameter setters and RNG. It now also executes the original implementations
of00547840/00547810,00547C50/00547C10 and00547A10/00547AF0. Call observers
forward the original arguments to the actual helpers. RNG observers likewise
execute0090CFC0. Each fixture runs with observers disabled and enabled, and
compares message, both tables, relation arrays and final RNG state.

The helper inventory contains270 instructions, checked with objdump and
independently against mapped PE bytes. The only calls made by these six
helpers are the two RNG sites00547AB2 and00547B9A. The parent inventory
continues covering all521 instructions of00630EE0.

The fixtures use20 profiles ×384 cases. Club is always present, nation null,
route lowbyte1. Profile0 has no direct manager; profile1 no source relation
record; profile2 no manager relation record. Other profiles exercise empty,
partially filled, full and duplicate-containing relation lists. Original raw
pointers are normalized to identities0=null,1=source,2=manager,3=another object
for comparison. Source/manager and their relation records are distinct.

## Relation semantics

Let `S=source+65` and `M=manager+65` point to optional extra records. List A
occupies extra+1C/+20/+24, list B extra+28/+2C/+30 (hexadecimal offsets).
The message effect is set before the club/manager tests and remains part of
the payload even when no manager is present.

For effect+1:

1. 00547840 checks whether **manager list B contains source**.
2. If true,00547C50 removes the first **manager identity in source list B**,
  provided S exists. These are deliberately different records/directions.
3. RNG(signed source+59) at00631347 is called whenever the direct manager
  exists, regardless of membership result or availability of S/M.
4. Draw>5 calls00547A10(source,manager,1): with S present, it returns if
  source list A already contains manager; otherwise removes the first manager
  from list B and returns; otherwise fills the first empty A slot; otherwise
  RNG(3) at00547AB2 chooses an A slot to replace.

For effect-1,00547810 tests manager list A for source,00547C10 conditionally
removes manager from source list A, and RNG(signed source+5D) at006313E4
calls00547AF0(source,manager,1) only when its result equals0. That helper uses
B as destination, A as opposition, with full-list RNG(3) at00547B9A.
A zero bound returns0 without advancing the RNG cursor. Missing S suppresses
insertion effects and its nested RNG, but does not suppress the outer draw.

## Validation and limits

7680 cases,9575 draws,0 differences; identical repeat and identical observed/
unobserved original executions. There are603 changed source relation lists,
73 nested RNG(3) draws with all0/1/2 outcomes at both sites, and171 zero-bound
draws without cursor advancement. All1752 controlled output mutations are
rejected. Effects+1/-1/0 occur220/900/6560 times respectively.

[Machine report](../experiments/notify-reaction-club-result.json) records the
native comparison, repeated corpus, detected mutations and exact source hashes.
The checker compares222 initialized payload bytes, all880 bytes of the two
reaction tables, both normalized six-entry relation lists, exact helper order,
and every ordered RNG site/bound/result/cursor plus final cursor/bias/CRT.
The harness additionally checks source/name/club/manager buffers, all bytes
outside the writable source relation lists, ESP/nonvolatile registers,
x87CW/TOP and SEH.

The original51000-entry RNG table is checked directly against EXE bytes.
The cursor remains in-table: refill and clock-dependent seeding remain open.
No game entrypoint or code in the running game is executed by this harness;
all execution is in a private mapped image under CrossOver.

Regressions: freshly rebuilt no-club checker3072/0 and continuous
parent/alternate checker2624/0 against their existing original corpora;
records package check and git diff check pass.

Still open: source/manager identity aliases or shared relation blocks,
type81 resolver/player/relation graph, queue/expiry composition, and live
reaction evidence. [Previous reaction contract](notify-reactions.md).
