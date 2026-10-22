# Alternate clubs: 00540A50 and safe 0053CA90 composition

`records.club_alternate` ports whole non-diagnostic 00540A50 from initialized
raw global inputs. It uses 82 ordered left/right club-ID pairs and three
eligible nation IDs, supplied as values. They are runtime database globals,
not hardcoded universal club identities.

The original first requires a nation pointer at club+53. When its third
argument is nonzero it also requires byte club+244!=0. The nation record's
first dword must match one of the three nation globals. Then:

1. Search the entire left membership first; a match selects the first left
   pair in mapping order and writes optional direction=1.
2. Only if no left membership matches, search right IDs in mapping order and
   write optional direction=0 on a match.
3. For left→right, target -1 clears club+244 and returns null. Other negative
   targets are preserved as raw 32-bit address arithmetic.
4. For right→left, **any signed negative target** clears club+244 and returns
   null. This asymmetry is visible in original CMP/JG vs CMP/JNZ instructions.
5. An unmatched ID returns null without clearing the flag or writing direction.

A successful result is base+target*581 modulo 2^32. The value port returns a
found bit and raw offset separately: offset zero is a valid selected first row.
It never converts an unchecked raw offset into a host pointer.

`club_alternate_resolve` composes actual 0053CA90 behavior for a direct manager
or safe alternate target. A direct club manager returns before checking nation,
pair eligibility or source flag. Otherwise the resolver calls 00540A50 with
required=1 and a null direction pointer, checks the alternate club's manager,
and falls back to null for a lower-partition source. Required parent fallback
is explicitly rejected by this bounded API. File/global mutation or queue
creation is not part of these operations.

## Original-code acquisition

The oracle retains all original alternate/resolver bodies and their connecting
relative call. Diagnostic and needed-parent entries are fatal guards, not
helpers supplying answers. Three nation globals and the 82 ID pairs are
initialized synthetically; the baseline pair values are retained once in the
corpus header. Each row records its explicit selected-pair overrides. This
avoids duplicating the whole global table in every fixture while preserving
raw inputs for independent replay.

All 82 pair slots are activated across 16 profiles: ordinary/zero target,
forward -1/-2/INT32_MIN/INT32_MAX, reverse valid/negative targets, unmatched
source, zero required flag, invalid/absent nation, bypassed flag requirement,
duplicate left membership, and direct source manager. Duplicate cases verify
earlier left priority. All three eligible nation globals occur. These are
constructed initialization states, not a running-match capture.

1312 cases match with zero differences. There are 738 nonnull alternate results
and 246 flag clears. Unsafe raw results are never dereferenced. Of these
fixtures, 984 execute actual 0053CA90 continuously with the alternate helper,
producing 410 nonnull manager results. This composition resets the source flag
between the standalone and resolver calls, so it does not claim two consecutive
native calls sharing an already-mutated flag.

The standalone alternate harness checks ESP, nonvolatile registers, x87 CW/TOP,
FS:[0], and restricts source mutation to byte+244. The composed resolver is
called normally; it has no separate ABI-canary acquisition. Both runs are
byte-for-byte identical. Eighty-eight controlled corruptions cover direction,
flag, found/offset and reached resolver token/flag across all profiles.

The complete 1076-instruction alternate export matches independent objdump
decoding, including 502 absolute relocations. Prior resolver inventories are
also rechecked. [Export and pair-global addresses](club-alternate-static.json),
[result, audit and source hashes](../experiments/club-alternate-result.json).

```sh
PYTHONDONTWRITEBYTECODE=1 python3 tools/penalty_oracle/run_club_alternate.py
```

One approximately 93 KiB corpus remains. The runner removes repeat/mutated
files. Null-source diagnostics, unrestricted allocations, required parent
fallback, gate/message/queue composition, full cold refresh and live remain
open. Next compose 0053CA90's parent fallback with this mutating alternate
lookup before claiming the full resolver domain.

The [whole parent-fallback resolver](club-manager-resolver.md) now supersedes
the earlier safe-only composition. Its acquisition found and corrected the
missing final pair; the refreshed result above covers all 82 slots.
