# Active-injury counter partition: 0062C83A..0062C8B5

`records.recovery_active_partition` ports the isolated integer branch after the
injury date difference has already been calculated. Inputs are the refresh
elapsed days E, injury elapsed days D, signed injury word+2A L and signed
word+28 U. E and D are accepted in 0..4096; all signed 16-bit thresholds are
accepted. The four parent-local counters start at zero.

| Condition, in original evaluation order | Half-rate (+10) | Full-rate (+14) | Injured (+18) | Expire call |
|---|---|---|---|---|
| D < L | 0 | 0 | E | No |
| D >= L, D < U, E < L+D | D-L | 0 | E-(D-L) | No |
| D >= L, D < U, E >= L+D | E | 0 | 0 | No |
| D >= L, D >= U, E > D-L | (D-L)-(E-U) | E-U | E-(E-U)-((D-L)-(E-U)) | Yes |
| D >= L, D >= U, E <= D-L | 0 | E | 0 | Yes |

The penalty counter (+1C) stays zero. Stack offsets in this table are relative
to ESP at fragment entry. Temporary PUSH instructions change the literal store
offsets in the assembly; they do not change which parent counter is updated.
The three day counters sum to E. The original does not clamp them individually
to zero: signed or inverted thresholds can produce negative results. The port
preserves that behavior within its bounded day-input domain.

Expiry is a requested operation, not an implementation of `0062E700`. The
original calls it at 0062C895 or 0062C8AC with manager as this, the source
record pointer and flag 1. `Recovery_Partition.expire` exposes precisely that
boundary; it does not invalidate or release an injury record.

## Native comparison

The oracle privately maps the original EXE, enters at 0062C83A with its
original register/stack inputs, and captures all four counters at 0062CB35.
The branch instructions and their relative calls are unchanged. The entry of
0062E700 is redirected to a boundary observer that checks manager, source
record and flag, counts the call and returns with the original RET 8 cleanup.
**The expiry helper's body and side effects are not executed in this oracle.**
This is a component proof, not a full cold-refresh execution.

The 65536-case matrix is the Cartesian product of 16 E values, 16 D values,
16 signed lower thresholds and 16 signed upper thresholds. It covers all five
branches, equalities, signed extrema and negative outputs. All four counters
and the expiry-call count are compared with the independent Odin port. The
native harness checks unchanged injury input and x87 CW/TOP/SEH; its synthetic
fragment frame is restored by the harness, so it does not claim whole-parent
nonvolatile-register or return-ABI equivalence.

The runner independently decodes and checks every fragment instruction against
the retained Ghidra export, repeats the corpus byte-for-byte, and corrupts each
counter/expiry output in each of the five branches. It keeps one 2.5 MiB corpus.
[Counts, mutations, hashes and result](../experiments/recovery-partition-result.json).

```sh
PYTHONDONTWRITEBYTECODE=1 python3 tools/penalty_oracle/run_recovery_partition.py
```

Next implement/acquire the effects of 0062E700, then compose the date helpers,
partition and general numeric tail before accepting active-injury inputs in
full recovery refresh. Club query/cache/RNG and live validation remain open.
