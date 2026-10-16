# 006E1CD0: first record with matching pointer identity

[Assembly](choice-dependencies-static.json),
[oracle/port report](../experiments/record-lookup-result.json).
Port: `src/sim/geometry/record_lookup.odin`.

ECX points to an object whose unaligned +23 field points to a valid contiguous
array of 20 records, each 446 bytes. The stack argument is a target pointer;
RET 4. The function compares each record's pointer field +69 against that
target. Return the **first** matching record address or null after 20 misses.
It does not filter slot/activity, check the target's ID or dereference the
target pointer. A null target can therefore match the first record with
null +69; this differs from the already ported relation predicates, which
reject null targets.

Normalized tokens preserve pointer identity; token zero is null. The Odin
result is index 0..19, or -1 for no match. Null target and no-match result
must not be conflated. The surrounding object's class, database record type
and caller integration remain unassigned.

Run `python3 tools/penalty_oracle/run_record_lookup.py`.
**20,480 original cases, zero differences**, identical repeat. Explicit
fixtures cover every first-match position and no match, then randomized
identity arrays exercise duplicate occurrences. Four distinct native target
objects deliberately carry the same stored ID, plus a null target. Every
record has inactive slot byte FF, confirming there is no slot filter. Native
checks preserve all 20 record bodies and the source object. Mutations of
result, null identity and target are detected. This is a complete standalone
lookup contract, not equality for the candidate-choice caller or a live match.

The subsequent [flags-0 neighboring choice](neighbor-choice.md) is also ported
and compared; action/external-record/numeric dependencies remain open.
