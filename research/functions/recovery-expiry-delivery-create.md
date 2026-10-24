# Whole expiry/history with new queue partition — 2026-10-23

`records.recovery_expiry_delivery_create` closes the successful direct-root
composition of original 0062E700 → history/policy → 00630EE0/gate → actual
route-0 dispatcher/writer with creation of the selected queue partition.
The allocated queue initially has either zero slots or one existing 100-slot
partition; the selected partition is uninitialized in both cases.

The native harness executes the original parent through RET8. Six file I/O
entrypoints use harness CRT adapters for real file-list reads/writes. The
allocator entry uses real malloc/copy/free, forces a moved allocation, fills
fresh bytes A5 and verifies the original allocation request. This tests the
caller's allocation semantics, not original CRT internals or failure handling.
There is no successful replacement result for policy, gate, resolver,
constructor, dispatcher, classification or message copy.

At dispatcher entry the transparent observer verifies that history is already
archived and original injury/index are not yet invalidated. After parent return,
all row/injury/file bytes, queue metadata, source/destination bytes and the hash
of the whole new 22300-byte block match the independent port. Old partition
bytes and remaining 99 new slots are checked in the native harness. The latter
have D6=0, DA=1 and untouched A5 bytes elsewhere. ABI/x87/SEH are preserved.

4096 cases cover four file-list shapes, active/inactive/count exits, 16
nonreaction event types plus silent81 with notification disabled, old totals
0/100, and ordinary/wrapping counters. Results:

- 1928 archives, 2048 invalidations and 120 silent81 cases.
- 964 dispatcher arrivals and allocations; 484 actual message copies.
- 480 allocated partitions without insertion: generated ID wraps to0 and
  matches the initialized previous slot's ID0. Allocation and source/counter
  updates still occur; cursor/unread do not advance. No invented fix is added.
- 0 differences, identical repeat, 272 deliberate mutations detected.

All allocation fields and the complete new-block hash participate in mutation
checks, including skipped paths where allocation must remain absent. Existing
expiry/delivery regression (4096/0), standalone creation regression (1024/0)
and the records package check also pass with the new composition present.

```sh
PYTHONDONTWRITEBYTECODE=1 python3 tools/penalty_oracle/run_recovery_expiry_delivery_create.py
```

[Result, audit and source hashes](../experiments/recovery-expiry-delivery-create-result.json).
One reference corpus remains in build; repeat/mutation/history temporary files
are removed on success. Running-game memory and EXE files are not modified.

Scope: allocated direct manager16/count32, lower-partition root club, successful
I/O/allocation, one or two total 100-slot partitions. Parent/alternate recipients,
reaction77..81, allocation/I/O diagnostics and full live ordering remain open.

The next parent/alternate composition must distinguish gate recipient selection
from queue routing. Static 007861E0 reads the source club's direct manager at
00786295 and returns without queue writing if it is null (007862A4 → 0078628A),
even when the earlier gate admitted through an ancestor. Prepared payload and
recipient resolution alone are not proof that a notification was enqueued.
