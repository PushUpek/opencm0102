# Spatial decision trace v2

v1 remains supported unchanged by `spatial_step_trace.py`; `role_cache_trace.py`
accepts both versions and compares the first difference structurally. CLI exit
codes: 0 equal, 1 difference, 2 invalid/missing data. Internal Odin JSON runners
require this strict Python front end; they do not independently detect omitted
JSON fields.

v2 boundaries: entry `0x00711046`, exclusive exit `0x007110BB`, exact target
SHA256. Each ordered record has required id, precision (24/53/64), input,
events, rng, changes, output, after. Input holds subject_index 0..39 and state:
forty players, two eleven-word tactical arrays, two normalized cache indices.
Players hold signed slot, alternate_slot, field_20, side, x, y; unsigned busy
and has_match. Sides and has_match are 0/1, null match is zero, subject match
must be present. All keys and array lengths are required; unknown keys rejected.

Output has distance_bits u32, weight u8, selected index -1..39, local_49 u8,
local_4c u32. After repeats the full modeled state. Events record original
static call order: minimum at 711069, weighted-nearby at 711091, role-cache
at 7110B6. These events are derived from observed outputs and verified assembly,
not a separate breakpoint log of each internal call.

RNG retains three raw before/after u32 globals and an ordered calls array.
This closure has no RNG calls: the reference array is empty, no dummy calls or
invented outputs. There are no clock reads, so no simulation-time input is
required; live acquisition can separately retain clock metadata. Nonempty RNG
mutation tests prove comparison sensitivity, not coverage of an RNG branch.

Changes are **net differences in ascending match-offset order**, not an
instruction store journal. `match-byte` records unsigned byte before/after for
+19/+1A. `roster-index` records normalized cache pointers -1..39 for +F59E/+F5A2.
Unchanged writes and transient writes are not represented. Actual before/after
snapshots and native whole-buffer checks establish the persistent effects.
A future instruction-write journal requires a different explicit contract.

Binary oracle: 8-byte header little-endian u32 magic 32534352, u32 count.
Each 477-byte row: precision u32; input 376 bytes; output 97 bytes. Input:
subject u32, cache indices 2xi32, tactics 22xu16, players 40x8 bytes ordered
slot/alternate_slot/field_20/side/busy/x/y/has_match. Output: distance u32,
weight u8, selected i32, caches 2xi32, forty interleaved slot/alternate bytes.
The two known-zero scratch locals are read and asserted by the native oracle.
