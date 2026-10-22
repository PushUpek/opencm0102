# Parent-club policy traversal: 00600A50 → 0053B3D0

`records.club_notify_parent` extends the immediate notification-policy port
with a bounded graph of at most four clubs. The root may have the previously
validated manager state. Ancestors in this value model have no manager.
All calls use expiry arguments `(club,0,1,null,0)`. Notification creation is
not part of this operation.

When immediate root approval fails, 005409B0 either returns a refusal for a
club below its signed cutoff, or 00600A50 reads club+53, clears its byte flag,
and calls the original 0053B3D0 lookup. Its successful mapping is:

```
index = (link_record_id - 2*AE2350 + AE235C) modulo 2^32
address = (AE23B4 + index*581) modulo 2^32
```

0053B3D0 requires a nonnull link-record pointer, nonzero AE23B4 and nonzero
AE23A8. The integer-address leaf `club_parent_address` models that successful
arithmetic; it does not dereference host pointers or replace diagnostics.
The graph port independently derives the index from the raw link record,
checks allocation bounds, then follows the selected node. It rejects cycles
and graphs larger than four nodes. These are value-API limits, not claims
that the original detects cycles.

Root manager approval preserves its original early-return order, so ignored
links in that case need not describe a traversable graph. For rejected roots,
manager-free ancestors eventually refuse at a lower-partition club. A
manager-bearing ancestor would enter further policy after the original byte
flag has been cleared; 005FD480/005FD6B0 remain outside this node model and
fatal guards in the oracle. Their answers are not supplied as fixtures.

## Original execution

The native oracle executes whole original 00600A50, its original parent lookup
and reached immediate helpers. The club array really has 581-byte rows and
links contain real pointers to raw ID records. No parent answer is stubbed.
AE23B4 points to that private array and AE23A8 is initialized. Diagnostics and
unsupported manager-policy helpers fail the harness if reached.

4096 cases cover chain lengths 1..4, 1024 cases each, and steps 1/3 through
the allocated array, so logical order differs from physical order. Root
manager configurations retain 1536 approvals and 2560 refusals. The matrix's
expected traversals total 3840 parent hops among refusals; this count is
derived from fixture structure, not a runtime call-count observation.
An additional 16384 direct executions of original 0053B3D0 normalize actual
returned pointers to allocated row tokens and compare them with the port's
address arithmetic. This does not test arbitrary wrapping addresses or
unallocated parent rows.

The same complete 407-instruction export and 58-relocation independent decode
audit are reused. Native checks cover ESP, nonvolatile registers, x87 CW/TOP,
FS:[0] and unchanged entire club array/manager table. Repeat acquisition must
be identical. Twenty-four mutations cover policy outcomes and returned parent
row tokens across every chain length. The checker also rejects a cycle and
an unallocated mapping, without executing those invalid graphs natively.
[Result and source hashes](../experiments/club-notify-parent-result.json).

```sh
PYTHONDONTWRITEBYTECODE=1 python3 tools/penalty_oracle/run_club_notify_parent.py
```

The runner retains one 384 KiB corpus and removes repeat/mutated copies.
Native globals remain count=32, AE2350=8, AE235C=32 with one manager row,
as in the previous immediate-policy matrix. This is a bounded parent-traversal
proof, not full unrestricted notification policy.

Next acquire manager-bearing ancestor paths with the cleared byte flag,
then 00630EE0 notification effects and continuous expiry/history composition.
Full cold refresh and live validation remain open.

The [manager-bearing ancestor paths](club-notify-manager.md) are now separately
validated for fixed expiry arguments, including original flag-cleared helpers
and selected-manager identity. Notification construction remains open.
