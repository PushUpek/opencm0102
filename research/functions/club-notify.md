# 00600A50: immediate notification decisions for expiry arguments

`records.club_notify_immediate` ports a bounded whole-function domain of
00600A50 for the actual expiry call `(club, 0, 1, null, 0)`. The club is present.
The API returns `(notify, ok)`; `ok=false` means an unsupported/unsafe path,
not an ordinary refusal. It does not create a notification.

If club+CF points to a manager whose signed ID is at least global_count-16
(with original 32-bit wrapping), the routine reads that manager's row through
005FE040. The row index is signed32(manager_id-global_count+16). In the accepted
domain it must identify an allocated row. A nonzero dword at row+9ACE blocks
this immediate approval. If it is zero, a nonzero dword at row+9A01 also blocks
approval. Both zero allow the original 0053B900 classification followed by
an immediate true result, because the expiry call's byte flag is 1. Both
classification branches return true for this fixed argument tuple.

When no immediate approval occurs, the original checks 005409B0's club
partition. A club below its signed wrapped cutoff returns false. Otherwise
00600A50 follows a parent club via 0053B3D0 and changes the byte flag to zero.
That traversal and its additional policy helpers are explicitly unsupported
by the current port. Their entrypoints are fatal guards in this oracle, not
substitutes providing answers. Invalid manager allocation and null diagnostics
are also outside the accepted domain.

## Original-code evidence

The oracle executes original 00600A50 to its actual return and the reached
original 005FE040, 0053B900 and 005409B0 helpers. Their bodies/results are not
stubbed. It builds real club/manager pointers and a manager table with stride
0xA6EF; globals point to that private fixture. No game entrypoint or running
game state is used. It compares whole club/table contents after execution and
checks ESP, nonvolatile registers, x87 CW/TOP and FS:[0].

The complete static inventories contain 407 instructions across five functions
(the parent-club lookup is inventoried but not reached in this corpus).
Independent objdump decoding matches every address/byte. All 58 absolute
relocations are verified. [Export](club-notify-static.json).

4096 cases cover eight scenarios: absent manager, ID below manager cutoff,
nonzero +9ACE, nonzero +9A01, and approved variants with signed club-ID extrema
and upper-partition IDs. High-bit-only flag values demonstrate that full
manager dwords are tested. The native matrix uses global_count=32, AE2350=8,
AE235C=32 and one allocated manager row. Its fallback club IDs stay below the
signed partition cutoff. This matrix is not exhaustive over the value API.

There are 1536 approvals and 2560 refusals. Repeat acquisition is identical;
eight controlled result corruptions are detected. The checker also rejects
parent traversal and an unallocated manager index. The runner retains one
160 KiB corpus and deletes the repeat/mutated files.
[Result, counts and source hashes](../experiments/club-notify-result.json).

```sh
PYTHONDONTWRITEBYTECODE=1 python3 tools/penalty_oracle/run_club_notify.py
```

Next close parent traversal (0053B3D0 and flag-cleared policy paths), then
00630EE0's notification effects and continuous expiry composition. A true
result here proves a policy decision only. Full notification, cold refresh
and live equivalence remain open.

The [bounded parent-club traversal](club-notify-parent.md) is now separately
validated for manager-free ancestors. Manager-bearing ancestors and the
flag-cleared 005FD480/005FD6B0 paths remain open.

The [manager-bearing ancestor paths](club-notify-manager.md) are now separately
validated for fixed expiry arguments, including original flag-cleared helpers
and selected-manager identity. Notification construction remains open.
