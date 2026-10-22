# ARL1 — continuous entry/risk/flag-zero loop/return

Little-endian header: magic `0x314C5241` (ARL1), 24576 records, size 4712,
then 3328 bytes of original injury-class data. Records start at offset 3344.

Each record consists of:

| Record offset | Contents |
| --- | --- |
| 0 | 896-byte [PKR1 body](action-pair-risk-oracle-v1.md) |
| 896 | 3816-byte [ALE1 loop body](action-loop-events-oracle-v1.md) |

PKR1 initial RNG+200 is the original 006CFE10 entry state. Its final RNG+212,
locals+332 and ordered risk trace describe the seam before the low-field check
and zero-flag dispatch. ALE1 initial RNG+88 must equal that final risk state;
ALE1 final RNG+100 is the actual parent's final state.

ALE1 factor/kind/severity fields are **observed post-risk locals**, not fixture
inputs. The checker computes them from PKR1 raw inputs, compares them and then
uses the computed values in its composed port. ALE1 original commands,
players, designation, mode, metadata IDs/info, counter and flag describe the
same input arena used by risk. Metadata/info bindings are independently
checked against the original pair graph. Raw player bytes do not change during
this risk subset; manager records and date scratch are exported separately.

All ALE1 event records, per-event lists, interleaved loop/helper draws, final
players/list and allocation/free journals retain their documented layout.
Risk has its own 12-slot trace; loop/helper draws have 16 slots. No state is
reset at the join. Same_Player snapshots mirror one physical player's effects.

The original fifth argument is either 0 or 0xDEAD0000; its low byte is always
zero and it is not an additional serialized field. First player is always
0x20001000 with field4D>=4000. Second is null, 0x20001200 or the first token;
Shared_Metadata keeps a separate player but shares metadata+69. This format
does not contain first-null entry cases.
