# Club date selection: 005409B0 → 0076D780 → 0076E040

For a nonnull record, 005409B0 reads its first dword and globals AE2350 and
AE235C. The original SUB wraps at 32 bits; the subsequent CMP/SETGE compares
signed 32-bit values:

```
upper_partition = signed32(record_id) >= signed32((AE235C - AE2350) mod 2^32)
```

This is not an unsigned range check and is not a subtraction in mathematical
integers. Equality is included. Negative IDs are covered as raw machine inputs
in this leaf test; this does not authorize negative IDs in the surrounding
recovery manager, where the ID is also a table index.

0076D780 really calls 005409B0, then reads the **full 32-bit flag**. Its byte
result is:

| Flag | Predicate | Returned AL |
|---|---|---|
| Nonzero | Either | 1 |
| Zero | False | 0 |
| Zero | True | 2 |

Only AL is the semantic return value. The original can retain upper bits of
the flag in EAX; these are not an independent result. In particular 0x100,
0x80000000 and 0xDEAD0000 all select 1. The real recovery caller passes
record+5E masked with 8, but the helper itself tests the whole argument.

`records.club_record_upper_partition` and `records.club_date_selector` are
independent value ports for a present record. A null record enters formatting
and error-reporting calls in 005409B0; this diagnostic path remains excluded,
and no value-only substitute claims to reproduce its side effects.

## Acquisition and checks

The static audit verifies all 75 instructions in the predicate, selector and
address helper against an independent objdump decode of the SHA256-locked EXE.
Pruning only the null-record edge leaves 16 predicate instructions with no
callees. The full selector has one real nested call to that predicate; the
address helper has none. Only the predicate's two absolute global operands
need relocation in the private mapped image; relative calls remain intact.
[Export](club-date-selector-static.json),
[audit](../experiments/club-date-selector-audit.json).

The native oracle executes the original predicate separately, then the whole
original selector (including another real predicate call), and passes the
selector's actual full EAX to the original 0076E040. That leaf sign-extends its
low byte. No captured predicate or selector answer is substituted for a call.
The resulting synthetic date address is never dereferenced. The game
entrypoint is never executed and the running game's memory is not touched.

The 65536-case matrix combines boundary/global-count values, IDs immediately
below/equal/above the wrapped threshold, signed extrema, address wrapping,
and eight flags including nonzero flags with zero low bytes. The independent
Odin checker compares the predicate, returned selector byte and composed
address. The native harness checks ESP, nonvolatile registers, x87 CW/TOP,
FS:[0], input record/manager memory and both count globals.

The runner repeats the whole acquisition byte-for-byte, checks eight controlled
corruptions and rebuilds/runs the preceding address-only checker as a regression.
It retains one 2.25 MiB corpus and removes the repeat/mutation files.
[Counts, hashes and result](../experiments/club-date-selector-result.json).

```sh
PYTHONDONTWRITEBYTECODE=1 python3 tools/penalty_oracle/run_club_date_selector.py
```

This closes the nonnull selector and selector-to-address composition. It does
not validate a dereferenced club date, allocation bounds, club query/cache
policy, active-injury counter partition, complete cold refresh or live play.
The [cold dependency map](recovery-cold.md) tracks those remaining boundaries.
