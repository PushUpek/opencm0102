# Ten reaction substeps — 2026-10-23

This series closes the ten bounded R1–R10 substeps listed in STAGE-5-TODO,
not the complete category12 implementation or stage5. Each has1024 fixtures
executing original00630EE0 in a private image under CrossOver.

Reproduce:
`PYTHONDONTWRITEBYTECODE=1 python3 tools/penalty_oracle/run_notify_reaction_batch.py`.

| Step | Domain | Cases | Draws | Changed source relation lists |
| --- | --- | ---: | ---: | ---: |
| R1 | Different source/manager sharing the same extra record | 1024 | 1272 | 73 |
| R2 | Source==manager, positive effect | 1024 | 2144 | 844 |
| R3 | Source==manager, negative effect and00547AF0 equality guard | 1024 | 2048 | 307 |
| R4 | Initial draw refills the RNG table cursor | 1024 | 2151 | 805 |
| R5 | Outer relation draw refills the cursor | 1024 | 2150 | 871 |
| R6 | Nested full-list draw refills the cursor | 1024 | 3020 | 972 |
| R7 | Type81 resolver rejects source.id>=count | 1024 | 1024 | 0 |
| R8 | Type81 resolver rejects negative mapping index | 1024 | 1024 | 0 |
| R9 | Type81 resolves a player, source+61 is null | 1024 | 1024 | 0 |
| R10 | Type81 resolves a player, source+61 exists, club is null | 1024 | 1024 | 0 |

10240 cases /16881 draws /0 differences; repeat identical,2062 controlled
output mutations detected. Observed and unobserved original executions agree.
[Machine report and source hashes](../experiments/notify-reaction-batch-result.json).

## Alias port and native evidence

`records.notify_reaction_aliased` returns both source and manager lists.
A shared record uses one logical array; source==manager also uses identity1
for the manager. Input flags must describe consistent existence of a shared
record. Partial memory overlaps between different structures are unsupported.

Membership checks read the initial manager list. Removal changes the source
list; subsequent insertion reads that changed list. Both returned arrays must
reflect the final shared memory, including duplicate entries and removal of
only the first matching slot. R1 contains both identities1/2 in the shared
list; it is not limited to empty lists or membership misses.

00547AF0 rejects source==manager before looking at its extra record, whereas
00547A10 does not have that guard. R2 therefore can still insert/replace itself,
and reaches nested RNG. R3 still performs the outer RNG and any earlier
membership-triggered removal, but the insertion helper consumes no nested RNG.
All1024 R3 fixtures have exactly two draws, including full-list fixtures.
The native harness uses actual pointer aliases, not copied helper results.

## RNG refill

R4 begins at index50999: all1024 initial draws refill at0063101E.
R5 begins at50998:512 refills at00631347 and512 at006313E4.
R6 begins at50997 with full destination lists:512 refills at00547AB2,
460 at00547B9A. The remaining R6 cases lack a source extra record, so the
insertion helper returns before its nested RNG.

These executions use original0090CFC0 and its original CRT rand00946A04,
with the unchanged51000-entry EXE table. Explicit CRT seeds/bias/cursors are
fixture inputs chosen to reach each branch. They are not substituted draw
results. The independent Odin random module agrees on every result and cursor
transition and final bias/CRT/cursor. Clock-derived initial seeding is excluded.

## Actual type81 resolver and fallback port

`records.notify_player_resolve` ports004CF5A0 for nonnegative source IDs:
signed id>=count returns null; otherwise a negative mapping value returns
null; otherwise address=player_base+mapped_index*80 with32-bit arithmetic.
Negative source IDs would index before the native mapping table and are
rejected as outside this API's domain. Resolver has24 instructions and no
callees; inventory is checked by objdump and independent PE-byte reads.

R7 covers equality and count below the source ID, including negative count.
R8 covers mapping indices -1,-2 and INT_MIN. R9/R10 cover all player indices0–7.
A transparent call observer executes the original resolver, checks its real
arguments, and captures its actual result. Non-null pointers must be aligned
to80 bytes inside the allocated eight-player fixture. The Odin result is
compared against this observed pointer index, not inferred from the message.

`records.notify_reaction_81_fallback` consumes the initial RNG draw and builds
the message with reaction0/effect1. It accepts a null lookup result, or a
resolved player with null source+61, or a resolved player with null club.
It rejects the active player+source61+club domain, which needs the remaining
player and relation graph. The first byte of `first` does not select this
fallback; type81 is selected before the first-byte branching used by77–80.

## Verification and remaining scope

All ten domains compare222 initialized message bytes, all880 table bytes,
both six-entry relation lists, helper-call order, ordered RNG sites/bounds/
results/cursors and final generator state. Type81 also compares the observed
resolver result. Native guards cover source/names/club/manager, player and
source61 fixture buffers, manager extra data when distinct, and source extra
bytes outside its six writable entries. ESP/nonvolatile registers, x87CW/TOP
and SEH agree before/after each call.

Fresh checker regressions against existing original corpora: no-club3072/0,
club/distinct7680/0, continuous parent/alternate2624/0. Records package check,
source/corpus hashes, Python syntax and git diff check pass. Repeat and mutated
corpora are removed after success; one14MiB reference corpus is retained.

Route is forced to lowbyte1, nation null, dispatcher is still a capture
boundary. There is no queue insertion, expiry composition or new live proof.
Full active type81, partial-overlap aliases and integration remain open.
