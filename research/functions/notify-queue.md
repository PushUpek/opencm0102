# Original route-0 existing-partition queue

`records.notify_queue_existing` ports the existing-partition branch of
00786090 → 007861E0 → 00785D40, including original classification and copy
helpers 00784EB0/00785670 and 00786010/00417C10. The native oracle executes the
actual dispatcher and writes actual records into a private allocated ring.
There is no dispatcher/copy/classification result stub on this path.

The environment check found Ghidra and CrossOver running, but no cm0102 process
and no reachable GhidraMCP backend on localhost:8080. Acquisition therefore used
the local source EXE and objdump. The versioned byte inventory is checked on
every run, as are all mapped absolute references and six dispatcher table
entries. The indirect JMP table operand itself is also relocated explicitly.
The source EXE hash remains the established build hash.

The allocated queue record stride is **223 bytes**. Earlier preparation tests
compared 222 initialized bytes; route-0 dispatch now initializes byte +DE (222)
to zero, and the copy helper copies it as well. The second stack-padding byte
from the earlier preparation boundary is not a queue record byte.

For message ID2001, original classification returns byte0. The writer stores
that classification at +4, resets +DA (218) to zero, assigns a wrapping sequence
ID at +D6 (214) if the input ID is zero, then compares that ID with the previous
ring slot. An equal ID skips insertion, without skipping the prior source and
counter updates. A copied message replaces the current destination; if its old
+DA marker was zero, unread is first decremented. After copying, position wraps
at 100 and unread is incremented. Counter/unread arithmetic wraps at 32 bits.

4096 cases cover all 100 destination positions, duplicate/nonduplicate IDs,
zero/explicit source IDs, zero/nonzero destination markers and counter wrap.
Results: 3000 copies, 1096 duplicate skips, 30 ring wraps and 800 generated-ID
counter wraps. Zero Odin differences and identical repeated native acquisition.
The checker compares source output, destination output (all 223 bytes each),
result, position, unread and counter. 56 deliberate mutations are detected.
The native harness checks stack/nonvolatile ABI, x87 and SEH, unchanged queue
metadata except permitted counters, and no writes to other 99 ring slots.

Run:

```sh
PYTHONDONTWRITEBYTECODE=1 python3 tools/penalty_oracle/run_notify_queue.py
```

[Report and source hashes](../experiments/notify-queue-result.json),
[byte inventory](notify-queue-static.json).
Only the reference corpus remains in build (about 4.7 MB); repeat/mutation
corpora are removed after success.

Boundaries: a present club/direct manager ID16, global count32; one allocated
100-slot partition with start0. Original manager flag read returns zero and
global word DD6BEC is zero, so post-insertion formatting is bypassed naturally.
Allocation, initial partition creation, formatting when enabled, other routing
modes and preparation/expiry/history/live composition remain open. Allocator,
formatting and diagnostics are fatal excluded boundaries, never successful
stand-ins. This closes the bounded queue-write branch, not the full notification
path or point 10. No running-game memory is changed.
