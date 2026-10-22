# PKR1 — continuous pair-risk oracle

Little-endian header: four u32 values — magic `0x31524B50` (PKR1), 24576
records, 896 bytes per record and 3328 bytes of original class-table data
following the header. Records follow that raw range from original VA 009E7459.

Each packed record has these offsets (words may be unaligned):

| Offset | Field |
| --- | --- |
| 0, 4, 8 | u32 case ID, precision 24/53/64, link 0/1/2/3 |
| 12 | First player's 94-byte descriptor |
| 106 | Second player's 94-byte descriptor |
| 200 | Three u32 initial PRNG words: CRT, index, bias |
| 212 | Three u32 final PRNG words |
| 224 | Raw current date, 8 bytes |
| 232 | Raw initial date scratch, 8 bytes |
| 240 | Raw final shared date scratch, 8 bytes |
| 248 | First byte of each of nine 48-byte injury rows |
| 257 | Six first-boundary local words |
| 281 | Three first-boundary PRNG words |
| 293 | First-boundary date scratch, 8 bytes |
| 301 | First-boundary first recovery row, 31 bytes |
| 332 | Six final local words |
| 356 | Two actual lookup-pointer tokens, one-based injury-row index or zero |
| 364 | Two actual hint AL bytes, zero-extended to u32 |
| 372 | Two lookup-call counts |
| 380 | Two classification-call counts |
| 388 | Two hint-call counts |
| 396 | Two recovery date-copy counts |
| 404 | Two signed encoded elapsed times, captured in reached cold tails |
| 412 | u32 total draw count |
| 416 | Twelve RNG slots of 40 bytes; unused slots zero |

The local words are sign-extended severity[2], sign-extended kind[2] and raw
f32 factor bits[2]. The first boundary is 006CFFBE; the final boundary is
006D00DB. Neither is an original full return for a present first player.

Each player descriptor stores eight u32 words: raw field+4D, sign-extended
info+2D, sign-extended metadata info+34, metadata ID, metadata-info presence,
manager index limit, club+24 presence and club+39 presence. Raw 31-byte input
and final output recovery rows follow at descriptor offsets 32 and 63.

Links are 0=Absent, 1=Distinct, 2=Same_Player, 3=Shared_Metadata. Native
acquisition emits duplicate metadata/row inputs for aliases. Replay derives
alias metadata from the first player and its updated row; an ignored second
descriptor is not a separate object. Same_Player also ignores the second
field/info arguments. Output rows describe the logical targets, so aliased
final rows agree even though only one physical row is shared. Global record
count is 8; current date and class/injury tables are shared.

RNG slot shape is `{u32 site, u32 depth, i32 bound, i32 result,
u32 before[3], u32 after[3]}`. Optional injury calls 006CFEE7 and 006CFFF9
extend the original prefix stream in order. No RNG or scratch reset occurs
between players. Per-side call counters are actual observer counts; elapsed
observation is reset at the first boundary to avoid inheriting its value on
a second cached exit.

[Contract, evidence and limitations](../functions/action-pair-risk.md).
