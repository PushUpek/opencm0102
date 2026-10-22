# ALC1 — one present-player loop correction

Little-endian header: magic `0x31434C41` (ALC1), 49152 records, size 88,
reserved zero. No additional tables are stored in the corpus.

| Offset | Field |
| --- | --- |
| 0 | u32 case ID |
| 4 | u32 x87 precision: 24, 53 or 64 |
| 8 | u32 current side: 0 or 1 |
| 12 | u32 identity/designation fixture shape: 0..7 |
| 16 | Two u32 original command arguments, consumed as low signed words |
| 24 | Two u32 input f32 factor bit patterns |
| 32 | Two u32 input severity bytes, consumed as signed bytes |
| 40 | Two u32 player identity tokens |
| 48 | u32 match+F582 designated player token |
| 52 | Two u32 raw player field79 f32 bit patterns |
| 60 | Two u32 raw player fieldD9 f32 bit patterns |
| 68 | Two u32 observed final f32 factor bit patterns |
| 76 | Two sign-extended i32 observed final severity bytes |
| 84 | u32 boundary capture count, exactly 1 |

Current token is 0x20001000. Partner is null, the same token or 0x20001200.
A designation can be current, partner, null or unrelated 0x20001400. Equal
nonzero player tokens require equal raw fields/snapshots. Null player fields
are fixture data only and are not read by original instructions.

The private entry is 006D0221, with ESI and AL holding side. It sets up the
same pointer/command/factor/severity arrays used by the loop and stops before
006D038F's PUSH 50000. It does not execute either iteration's RNG, helper or
registration. See the [contract](../functions/action-loop-correction.md).
