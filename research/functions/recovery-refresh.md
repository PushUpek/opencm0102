# Lazy record refresh: 0062ED70 → 0062C680

This dependency is reached by `006CFE10`. It can change a 31-byte row before
returning a pointer into a separate 48-byte-row table. It is not an immutable
lookup. The current port covers initialized statics, early exits, date cache
hits, and the cold path with null record pointers at +24/+39 and no active
48-byte row after index normalization. Cold club/active-row paths, including
their RNG and further mutations, remain outside the port's accepted domain.

## Inputs, identities and writes

`records.Recovery_Refresh_Input` carries the raw 31-byte row, an 8-byte current
date, the 8-byte shared date-difference scratch, raw signed byte info+34,
record presence/info presence, signed record id, global record count and a
**separate** manager index limit. The source record, info block and manager
remain unchanged in the supported domain.

`0062C680` first performs its one-time static-date/atexit setup. That setup is
excluded here: native statics are initialized to `B63D10&7=7` and
`AE249D&1=1`, as required by the port contract. It then exits in this order:
null record; id >= global record count; null info+61; cached row date equal
to current date. Date equality compares only the first dword (day/year),
ignoring the auxiliary dword. Negative ids are outside the port domain.

On the reached cold path it computes the date difference, then checks signed
row+0E against manager+8. The invalid conditions are `index > limit` or
`index < -1`; it writes -1. Equality with the limit is retained by the
original and enters the active-row branch. The port rejects that cold branch
rather than normalizing it away or accepting a captured helper answer.

For a supported cold update, only row+0..+0B and optionally +0E..+11 may
change. The current 8-byte date is copied into row+0, and signed words +8/+A
receive the numeric results. The rest of the row is preserved. Shared
scratch+0 receives the encoded difference; scratch+4 remains unchanged.
The original's static club cache is unchanged on this path.

`recovery_lookup_clubless` composes the refresh with actual `0062ED70`
selection: id >= global count returns null immediately; otherwise it refreshes,
then reads the **resulting** row+0E. -1 returns null, other accepted indexes
produce a one-based token into the supplied count of allocated 48-byte rows.
Warm cache hits or null info may therefore return an existing non-null row.
The allocated row count is independent of manager+8. Null lookup records
invoke original diagnostics and are explicitly excluded.

`recovery_hint` separately ports `0062ECE0`. It does not refresh. Null record,
out-of-range id, absent info or negative signed byte row+12 returns zero.
Otherwise it returns `max(1, signed byte row+13)`. It reads the two bytes at
offsets 18/19, not the signed numeric word at offset 12.

## Original date arithmetic and x87

`0054CC30` reverses its operands recursively when needed, obtaining an
absolute difference. A day borrow adds 365/366 according to the **later
date's year**, then reduces the year difference by one. Its caller encodes
the result as `year_difference*365 + day_difference`; this is not replaced
by a standard calendar library. The port bounds raw day to 0..365, year to
1800..2200, and the resulting encoded gap to 0..4096. Auxiliary date dwords
do not influence the difference.

`numeric.recovery_clubless_values` ports the reached numeric tail from raw
signed words/bytes. The byte subtraction row+1E - info+34 wraps before its
signed clamp to 0..100. The arithmetic includes signed truncating division,
the original piecewise thresholds, binary64 factors rounded at PC24/53/64,
low **signed AX** from intermediate ftol calls, and final signed-word
narrowing. Values and thresholds are not replaced with assumed physical
ranges. Shared bounded binary arithmetic supplies independent instruction
rounding; the native oracle executes the original converter.

## Evidence and reproduction

[Static export](recovery-refresh-static.json) contains complete instruction
inventories for refresh, lazy lookup, hint, date difference and date copy.
The [audit](../experiments/recovery-refresh-audit.json) checks PE bytes and
an independent objdump decode, all nine binary64 constants and all 74
relocations. Under the stated branch conditions the only refresh callees
are date difference, date copy and existing ftol; there are no RNG sites.
The conditions are explicit pruned edges, not a claim that the full
unrestricted function has no RNG.

The native oracle uses a private mapped PE, never the game entrypoint or a
running game's memory. Each input runs a baseline and passive observer pass.
Observers capture elapsed/update counts while preserving original operations;
they do not supply dates, numeric values, query results or RNG answers.
Unexpected RNG is fatal. Native validation checks final row/scratch, table
guards, unchanged source/info/48-byte table, selected static globals, ESP,
nonvolatile registers, x87 CW/TOP and FS:[0] restoration. The native lookup
return is normalized by its actual offset in an allocated 48-byte table.

The Odin checker derives the refresh from the input record and date state,
compares all 31 output bytes and all 8 scratch bytes, elapsed/update counts,
the returned token and hint. It also checks that a second **port** refresh
hits the published date, and rejects unsupported cold club/active-row inputs.
This does not claim a separate continuous two-call native acquisition.

Run `PYTHONPYCACHEPREFIX=build/pycache python3 tools/penalty_oracle/run_recovery_refresh.py`.
The runner acquires both direct refresh and full lazy lookup, repeats each
corpus byte-for-byte, compares the independent port, injects controlled
corruptions, and removes duplicate/temporary corpora after success.
Final counts and source hashes are in
[the result](../experiments/recovery-refresh-result.json).

Result: **49152 cases / 24566 updates / 0 differences**, split evenly between
direct refresh and full lazy lookup. Each corpus repeats identically and has
12283 actual updates. All 256 info+34 byte encodings occur under all three
x87 precisions, eight scenarios and four year seeds (1900/2000/2001/2100).
The 21 controlled corruptions of output rows, date scratch, elapsed/update
counts, index normalization, hint and returned-row token are detected.
Coverage is a constructed matrix, not exhaustive coverage of the accepted
numeric/date domain or a capture from a running match.

This is a bounded dependency implementation. It does not close `006CFE10`,
the remaining action graph, ownership integration or live verification.

The next cold-path boundaries and completed 0076E040 address helper are
tracked in [the cold-refresh map](recovery-cold.md). This does not widen the
accepted domain of `recovery_refresh_clubless`.
