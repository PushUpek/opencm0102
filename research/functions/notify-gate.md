# 007875E0: direct-root recipient gate

`records.notify_gate_direct` ports whole 007875E0 for direct resolution of the
current club's manager, including the null-club return. This is a gate decision,
not a notification insertion and not a selected-manager state mutation.

The original evaluates:

1. Null club returns zero.
2. Call 00600A50 with **(club,1,1,null,0)**. This differs from the earlier
   expiry-policy tuple (club,0,1,null,0): the second argument bypasses the
   +9ACE/+9A01 status tests before initial approval.
3. A false policy result returns zero.
4. Resolve a manager with 0053CA90, call 005FD210, discard its return value,
   and return one.

For an immediately approved root with a manager, 0053CA90 simply returns
club+CF. 005FD210 reads dword+9A01 from the allocated manager table; it is not
a setter. If the normalized index is outside the table it returns zero.
007875E0 still returns one. The independent `notify_manager_flag` models that
present-record read, separately from the gate result. The native checker
compares additional direct read calls as well as the nested original gate.
Neither lookup nor flag read changes the selected manager in this domain.

A present club with no immediately eligible manager can refuse below the
signed club partition cutoff. A required parent/alternate lookup is rejected
by the value API as unsupported rather than treated as a false decision.
The original manager resolver's 00540A50/parent routes and null-manager user
fallback remain open. Zero-valued manager status fields are not required for
an immediate gate approval.

## Native evidence

The oracle executes original 007875E0 to its RET 4, original 00600A50,
0053B900/005409B0 as reached, direct-root 0053CA90 and original 005FD210.
No reached helper/result is replaced. Excluded parent/alternate/policy paths
and diagnostics fail the harness if reached. All state is private; no game
entrypoint is executed and no running game memory is accessed.

4096 cases cover eight scenarios: absent manager, manager ID below cutoff,
null club, allocated manager with varying status, one-past-allocation manager,
allocated manager with zero status, INT32_MAX manager ID and INT32_MIN ID.
Native globals are count=32, AE2350=8, AE235C=32, with one allocated manager
row. Both signed club-ID classification paths are exercised on approval.
The matrix is synthetic and does not assert these unusual IDs occur live.

2048 approvals and 2048 refusals match the independent port. There are 1640
approvals whose separately queried flag read is zero, including 1024
out-of-table IDs. There are also 1536 approvals with nonzero manager status.
These guard against incorrectly importing the expiry tuple's status checks
or treating the discarded read as a second gate.

Native checks cover ESP, nonvolatile registers, x87 CW/TOP, FS:[0] and unchanged
club/manager table. Both acquisitions match byte-for-byte. Sixteen controlled
mutations cover the decision and flag-read outputs in all eight scenarios.
The checker also rejects an unsupported required-parent path.

The independent decoder checks 561 instructions across the retained base
policy and three new functions, with 76 absolute relocations total.
[New export](notify-gate-static.json),
[result, audit and source hashes](../experiments/notify-gate-result.json).

```sh
PYTHONDONTWRITEBYTECODE=1 python3 tools/penalty_oracle/run_notify_gate.py
```

The runner retains one 208 KiB corpus and removes repeat/mutated copies.
Next close 0053CA90's alternate/parent manager resolution and compose the real
gate with message preparation. The actual route-0 dispatcher/queue,
category-12 reactions, full expiry composition, cold refresh and live remain
open. Gate approval alone is not an enqueued notification.

The [82-pair alternate lookup and safe resolver composition](club-alternate.md)
are now separately validated, including flag mutation and directional target
checks. Required parent fallback and continuous notification remain open.

The [whole bounded manager resolver](club-manager-resolver.md) now includes
the parent fallback and persistent alternate-lookup flag effects. It also
corrects the earlier pair catalog from 81 to 82. Queue work remains open.
