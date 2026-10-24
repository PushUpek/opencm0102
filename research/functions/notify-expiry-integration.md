# Ordinary expiry/history/notification integration — 2026-10-23

The four controlled implementation steps are independently validated. Live
queue state is readable in the isolated running game; observing a new injury
expiry notification is a separate acceptance condition, not supplied by the
synthetic tests.

| Step | Evidence | Scope |
| --- | --- | --- |
| Creation/growth | 1024 cases, 0 differences, 96 mutations | New 100-slot partition with 0/100 old slots |
| Postprocessing | 4096 cases, 0 differences, 72 mutations | Actual 784100/782B70 calls for message2001 |
| Preparation → queue | 4096 cases, 0 differences, 56 mutations | Direct-root gate and existing partition |
| Expiry → history → queue | 4096 cases, 0 differences, 192 mutations | Original parent RET8; direct manager, 16 nonreaction event types |
| Regression/live | Regression described below; live state report | A state snapshot alone does not establish execution of a new expiry |

## 1. Allocation and partition initialization

`notify_queue_create` models the real writer's successful new-partition branch.
The original 00785D40 increases total slots by100, sets the selected partition's
start/cursor to the old total, requests 223*new_total bytes and initializes each
new record's +D6=0 and +DA=1 before ordinary insertion/duplicate handling.

The native allocator boundary at 00945667 uses real harness malloc/copy/free,
forces a moved allocation, fills new bytes A5, verifies the old pointer and byte
count, and preserves old data. This establishes caller behavior and allocation
semantics, not original CRT implementation or allocation-failure diagnostics.
All fresh slots are checked in the native harness and hashed over the complete
22300-byte new block in the independent checker. 768 cases copy a message and
256 skip a duplicate; half begin with no queue, half retain 100 old slots.

[Creation report](../experiments/notify-queue-create-result.json).

## 2. What postprocessing means for message2001

The initial description called this formatting. Actual code is more specific:
00785D40 may invoke 00784100, which calls renderer 00782B70. Message2001 has
classification3, but that renderer's corresponding branch handles only IDs
2002/2003. For ID2001 it returns byte0, so the postprocessor exits without a text
template or callback. Its scratch buffer's first byte is cleared; remaining
1999 bytes are preserved. This does not port rendering for other message IDs.

The native observer records a call then tail-enters the unchanged postprocessor.
4500 real postprocessor calls across 3000 copied messages match
`notify_queue_post_2001`; zero calls on duplicates. The existing all-disabled
queue corpus separately covers copies when postprocessing is bypassed.

[Postprocessing report](../experiments/notify-queue-post-result.json).

## 3. Continuous preparation and delivery

`notify_delivery_existing` combines the actual route0 gate/preparation port with
queue insertion. Original 00630EE0 and all reached gate/resolver/constructor/
queue/classification/copy helpers run continuously, with actual private ring
writes. Enabled manager flags also reach the real postprocessor/renderer.
2048 admitted and 2048 rejected inputs match all queued bytes and counters.

Admitted native manager IDs are limited to the allocated queue row. The gate's
flag reader permits some out-of-table IDs by returning0, but the queue writer
then dereferences its partition index without an equivalent upper bound. The
previous gate-only out-of-table fixtures must not be blindly reused as safe
full-delivery fixtures. No original safety check is invented.

[Delivery report](../experiments/notify-delivery-result.json).

## 4. Whole successful expiry/history/delivery

`recovery_expiry_delivery` performs history update with the original injury,
checks actual expiry policy (club,0,1,null,0), then gate/preparation/delivery,
then invalidates the injury byte and row index. It preserves the two different
policy tuples: the nested notification gate uses (club,1,1,null,0).

The native whole 0062E700 call includes original 0058E340, actual successful
file-list operations through six harness CRT I/O adapters, original policy and
message/queue helpers, and the parent RET8. A transparent observer at dispatcher
entry checks that history archiving has completed, the original injury payload
is unchanged and its original index is still live. ABI/x87/SEH and surrounding
source/table/other ring bytes are checked; the observer does not supply a result.

4096 cases: 1928 archives, 2048 invalidations, 120 silent type81 cases, 964
notifications, 1024 count exits and 1024 inactive-index exits. Four file-list
shapes cover append, reuse and links; queued bytes/counters and all history
bytes match the independent port. Silent type81 has notifications disabled to
avoid claiming admitted category12 reaction coverage.

[Integrated report](../experiments/recovery-expiry-delivery-result.json).

## Reproduction and acceptance boundaries

```sh
PYTHONDONTWRITEBYTECODE=1 python3 tools/penalty_oracle/run_notify_queue_create.py
PYTHONDONTWRITEBYTECODE=1 python3 tools/penalty_oracle/run_notify_queue_post.py
PYTHONDONTWRITEBYTECODE=1 python3 tools/penalty_oracle/run_notify_delivery.py
PYTHONDONTWRITEBYTECODE=1 python3 tools/penalty_oracle/run_recovery_expiry_delivery.py
PYTHONDONTWRITEBYTECODE=1 python3 tools/runtime_probe/capture_notify_queue.py
```

The integrated expiry fixture has an existing queue and direct manager16 at
count32/lo8/hi32; parent/alternate recipients and new allocation are separately
validated, not yet exercised in the same expiry call. I/O/allocator failures,
reaction types77..81, other renderable message IDs, full cold refresh and match
integration remain open. Only a real observed event may close the live check.
The read-only live probe verifies EXE hashes and isolated module/CWD, obtains
two equal queue/partition reads, and never patches the game or invokes remote
functions. Its preliminary thread-context probe briefly pauses/resumes threads.

[Live state/coverage report](../experiments/notify-queue-live-result.json).

## Regression and live readiness

Ten reference corpora have current source/corpus hashes and independent checker
replay: 39,200 comparisons, zero differences, 1135 detected deliberate mutations.
Nine earlier checkers were freshly built/replayed, the final integrated checker
was rebuilt by its native runner; records/numeric/random package checks pass.

The loaded isolated game initially had 100 allocated slots, 16 manager rows,
one active partition, counter3 and no message2001. Nine successive equal-double
reads over about45 seconds observed no queue change or type2001. This is
explicitly missing event coverage, not a successful live expiry validation.

The bounded live-derived private replay adapter is prepared and independently
self-tested (two cases: preserve ID / generate new ID). That self-test uses a
synthetic snapshot and is separately labeled; it is not evidence from the game.
When a real message2001 exists in a captured queue, use:

```sh
PYTHONDONTWRITEBYTECODE=1 python3 tools/runtime_probe/capture_notify_queue.py
PYTHONDONTWRITEBYTECODE=1 python3 tools/penalty_oracle/run_notify_queue_live.py --live
```

The second command refuses snapshots without a real captured message2001.
It normalizes the captured partition and manager identity in a private mapped
oracle; it does not invoke code or write memory in the game. Even a successful
live-derived queue replay does not by itself establish full live history/expiry
ordering. The actual new event remains the open part of step5.

[Replay adapter self-test](../experiments/notify-queue-live-self-test-result.json).

### Subsequent live message — 2026-10-23

A subsequent snapshot contains message2001 at slot7, sequence8 (queue counter13).
Private normalized replay of its real payload/partition passes two cases with
zero differences and identical repetition. This closes the live-derived queue
check. Its first parameter is0, however; original expiry 0062E700 supplies1 at
0062E7F0. Thus it does not close the full live expiry/history path. The user's
training-resumption notification is useful evidence but a different variant.

[Observed parameters](../experiments/notify-queue-live-observation.json),
[live-derived replay](../experiments/notify-queue-live-replay-result.json).

### Expiry-compatible variants subsequently observed — 2026-10-23

A new snapshot contains six messages2001, including first=1/extra=0 at slots14
and24 (sequence15/25). Their source IDs7359/10164 previously had first=0
messages at slots7/15. This matches the argument variant used by 0062E700; the
callsite itself was not instrumented. Further manual time advance is not needed
for this queue-data check.

All six captured payloads pass independent preparation reconstruction for
bytes0..213 and original private queue replay in both ID modes: 12 cases, zero
differences, identical repetition. The synthetic adapter self-test still passes
separately (2 cases). Full live archive/invalidation ordering remains untraced;
controlled whole-parent evidence must not be described as a live trace.

### New partition integrated into whole expiry — 2026-10-23

The subsequent [whole-parent creation composition](recovery-expiry-delivery-create.md)
passes 4096 cases without differences, including moved growth retaining an old
partition and generated-ID wrap0 duplicate handling. New partition creation is
therefore no longer only a separate helper test. Parent/alternate composition
and full live event ordering remain separate open checks.

### Parent/alternate routing integrated — 2026-10-23

The [whole routed expiry composition](recovery-expiry-routed.md) passes2624
cases without differences, covering parent policy, actual alternate mutations,
recipient observation and dispatcher refusal without a direct source manager.
309 prepared messages deliberately do not enqueue; direct-manager controls still
exercise allocation. This closes that bounded composition gap while preserving
the distinction between a prepared message and an inserted queue record.
