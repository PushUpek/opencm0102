# Whole expiry with parent/alternate selection and actual routing

`records.recovery_expiry_routed` composes the actual expiry policy tuple
(club,0,1,null,0), nested gate tuple (club,1,1,null,0), mutating alternate/parent
resolver, message preparation and the original route-0 queue decision. History
is updated first, notification handling follows, and invalidation remains last.

The earlier static distinction is now checked in a continuous original call:
007875E0 can admit via a parent and 0053CA90 can select an alternate manager,
but 007861E0 still loads the *source club's direct manager*. A null direct
manager returns0 without invoking the writer. It does not enqueue for the
manager returned by the earlier resolver. The parent ignores that return value
and still invalidates the injury/index after notification handling.

The oracle executes original 0062E700 through RET8, original history/policy/
manager helpers, alternate and parent lookups, flag read, constructor/setters
and dispatcher. Transparent observers record the flag-read recipient and the
prepared 222-byte payload; the dispatcher observer checks archive-before-notify
with injury/index still intact and then enters the actual dispatcher. Successful
history I/O and allocation use the existing real harness CRT adapters. These
are boundaries for CRT semantics, not ports of original CRT internals.

2624 cases initialize all 82 ordered pair slots, eight profiles and four input
states per profile. Four history shapes and nonreaction types are distributed
through the matrix; silent type0x51 has notification disabled. The profiles are:

| Profile | Policy/resolver behavior |
| --- | --- |
| 0 | Parent manager1 admits; forward alternate resolves manager2 |
| 1 | Parent admits; invalid forward target clears root flag; parent fallback |
| 2 | Ancestor class16 relation399 rejects despite enabled flag6 |
| 3 | Relation400 admits; reverse alternate resolves manager2 |
| 4 | Direct manager1 control: actual new-partition writer is reached |
| 5 | Below-cutoff root manager remains selected; eligible parent ignored |
| 6 | Below-cutoff ancestor remains selected; different later manager ignored |
| 7 | Depth2 manager admits; invalid mappings clear root and first-parent flags |

Root-manager-free profiles deliberately produce a payload without routing it
into a queue. No queue or allocation is invented in the value port. The direct
manager control retains new-partition creation/growth and wrapping-ID behavior.
All fixtures use count32/lo8/hi32, four clubs and two manager tokens; ID15 is
below cutoff, IDs16/17 map to allocated manager rows. Eligible nation/link IDs
-15/-14 enable actual alternate processing. Pair-order shadowing has separate
standalone evidence; this matrix uses one selected pair, plus a second invalid
pair in profile7 (including wrap from pair81 to pair0).

Results: zero differences and identical repeated acquisition. There are 1236
archives, 1312 invalidations, 76 silent type0x51 cases and 386 prepared messages.
Of those prepared messages, **309 do not enqueue or allocate** because the source
has no direct manager. The remaining77 allocate via the direct-manager control:
45 copy a record, 32 skip insertion after generated ID wraps to0.

The observed gate recipient is manager2 in154 cases and manager1 in232. Root
flag changes in155 cases and first-parent flag in78. Every final flag, recipient
token, prepared payload byte, history byte, queue slot/counter, allocation field
and full new-block hash is compared with the independent port. The native
harness permits only the four known club+244 flag writes and verifies other
source fixture bytes, injury/row guards and ABI/x87/SEH. 464 mutations are caught,
including every profile at pair slots1 and81.

```sh
PYTHONDONTWRITEBYTECODE=1 python3 tools/penalty_oracle/run_recovery_expiry_routed.py
```

[Result, source hashes and byte audits](../experiments/recovery-expiry-routed-result.json).
Only the reference corpus remains in build. Repeat/mutation corpora and history
file are removed after success; the running game and EXE files are untouched.
Fresh checker regression also passes for direct full expiry/new partition4096,
parent gate/resolver8192 and alternate message composition1312 cases, plus the
records package check.

This closes the bounded parent/alternate composition, not exhaustive graph or
alias coverage, I/O/allocation failures, category12 reactions77..81, complete
cold refresh or live history/queue/invalidation ordering. Those remain open.
