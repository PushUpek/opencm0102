# 006BCBD0: ordered candidate contributions and copied-player list

[Complete applicable instruction closure and relocations](pressure-closure-static.json).
[Original/port report](../experiments/pressure-result.json).

ECX is match; stack arguments are subject, short-output pointer and optional
list-output pointer. The original reads the opposite-side cell selected from
subject coordinates and side, then scans its signed count of ordered pointers.
The Odin API accepts this resolved cell view explicitly: subject identity,
ordered candidate identities, signed count and normalized roster. The adapter
must obtain it from the original cell, not choose or sort candidates itself.

The previously exported analysis of filters, link membership and ranking is
retained in [decision-continuation.md](decision-continuation.md). The decompiler
alone was insufficient: its 006F4600 signature omits tactical-byte lookup,
and ROUND in its __ftol output hides an explicit truncation control word.

## Original execution and list allocation

The private PE oracle executes 006BCBD0 and all applicable original helpers,
including 0068D0D0, 0068CFC0, operator new, __nh_malloc and 944E84. Eight absolute
operands are fingerprinted and relocated. The HeapAlloc IAT slot is bound to
the actual Win32 function; a real private heap handle and **CRT heap mode 0**
are initialized explicitly. The game logic, node construction, ranking and
446-byte copying are not replaced by native C equivalents. The native C
harness only builds input state, captures/normalizes output, verifies it and
frees resulting allocations using the owning heap.

Scope is successful allocation in this explicit heap mode. Other CRT heap
strategies, allocation failure, new-handler invocation and exception unwinding
are not validated. This is separate from a future observational live capture
using the actual game's allocator configuration. The shared PE loader also
patches an unused penalty fragment; no original file is modified.

The harness checks every node's signed size, prev/next chain, first/last header,
unchanged extra header field and complete payload. Existing list length is 0/1
in this corpus; optional null list, rotated candidate order, repeated identities,
null non-linked candidate matches and nonpositive signed cell counts occur.
Whole 64 KiB match and tactics remain unchanged, as do three raw private PE
PRNG globals. x87 TOP and CW are checked per invocation. No RNG occurs in this
helper's applicable closure.

Original repeats produce identical normalized corpora. 1,536 helper cases
compare 4,608 scalar outputs and 2,055,168 fixed-record payload bytes (including
unused payload-slot padding). Seven mutations cover count, sum, list count,
payload bytes, actual appended bytes, append order and numeric output.
Forty-five of the 512 input states differ across precision modes.

## Exact arithmetic

The binary64 constant at 96D2E0 is exactly
`7656119366529843 * 2^-52`, not the exact rational 17/10. Multiplication rounds
at PC24/53/64; the unlinked path additionally rounds division by signed busy+1.
The original __ftol then truncates toward zero while restoring CW. Linked
ranking doubles the low word of its contribution; short sums wrap and ranking
compares signed low words. Strict greater comparisons preserve encounter-order
ties, including duplicate cell identities.

`truncated_pressure_ratio` uses integer arithmetic for both precision rounds
and the final truncation. Domain: integer value -4096..4096, positive divisor
1..128, PC24/53/64, nearest-even arithmetic. This covers all intermediate
values from the bounded signed source fields. The original six-instruction
arithmetic span 6BCD55..6BCD6D executes in a separate private PE oracle, exiting
before 6BCD6E. All **3,146,112** domain combinations match exactly; repeated
output is identical. 6,320 value/divisor pairs differ across precision modes.
For example, 10*binary64(1.7) truncates to 17 at PC53, 16 at PC64. Five numeric
out-of-domain guards are checked separately from original comparisons.

## Odin API and remaining integration

The normalized roster has forty opaque 446-byte players. Match pointer bytes
are 0 for null, 1 for this match; four known link pointer fields are 0 for null,
1..40 for roster index+1. Foreign match pointers are outside this API. Tactical
words and the separate tactical role-byte table are explicit inputs. Unlinked
null candidate matches resolve word zero; linked null matches are rejected
because the original dereferences that match in 006F4600. Link count is signed
and bounded above by four; cell capacity is eleven. These are bounded API
policies, not fabricated original results for malformed memory.

The API returns count, short sum, final list count and up to two newly copied
payloads. Existing list payloads are preserved by the caller and are not read
by this helper. It models valid list structure and existing counts 0..32765,
excluding signed-count overflow; only initial lengths 0/1 have native corpus
evidence here. It excludes machine heap addresses, allocation failure and
exception behavior. Every new payload byte is preserved. Six invalid-input
cases reject with an empty result, separately from oracle comparisons.

This completes a necessary dependency, not the extended dispatcher write to
player+29. Integrated RNG/frame/list capture and a new trace contract remain
pending. Existing spatial and cache traces are not relabeled as pressure live
validation.

```sh
python3 tools/penalty_oracle/run_pressure.py
```
