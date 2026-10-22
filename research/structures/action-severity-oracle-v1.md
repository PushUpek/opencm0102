# ASV1 — severity and classification oracle

Little-endian header: four u32 values — magic `0x31565341` (ASV1), 24576
severity records, record size 484, and 1024 classification records.

The header is followed by 3328 raw original bytes starting at `009E7459`,
then 1024 eight-byte records `{u32 argument, u32 AL_result}`. The argument
patterns are 0, `12345600`, `FFFFFF00`, `80000000`, each ORed with all 256
low-byte encodings. AL_result is zero-extended; upper native EAX is ignored.

Each 484-byte severity record has the following offsets:

| Offset | Field |
| --- | --- |
| 0 | u32 case index |
| 4 | u32 precision: 24, 53, 64 |
| 8 | u32 mode: 0 private prefix stop, 1 full original both-null return |
| 12 | Five original u32 stack arguments: player0, code0, player1, code1, flag |
| 32 | Three u32 initial PRNG words: CRT, index, bias |
| 44 | Three u32 final PRNG words |
| 56 | Two sign-extended i32 severity bytes |
| 64 | Two sign-extended i32 injury-kind bytes |
| 72 | Two u32 raw f32 factor encodings |
| 80 | u32 number of RNG records |
| 84 | Ten slots of 40 bytes each; unused slots are zero |

Each RNG slot is `{u32 site, u32 depth, i32 bound, i32 result,
u32 before[3], u32 after[3]}`. Depth is zero throughout this bounded scope.
The locals at offsets 56..79 are captured at `006CFEAC`, also for full-return
cases; they are auxiliary observations, not the original void function's
return value. The native runner separately verifies full-return ABI and
baseline/observer agreement. The checker does not infer full execution merely
from a forged mode flag: nonnull players in full mode are rejected.

Table identity and native acquisition provenance are sealed by the audit and
result manifests; a standalone corrupted corpus must not be treated as new
evidence without those hashes. This format is not a full match snapshot.

[Contract, results and limits](../functions/action-severity.md).
