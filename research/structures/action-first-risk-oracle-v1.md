# AKR1 — first-player continuous risk oracle

Little-endian header: four u32 — magic `0x31524B41` (AKR1), 24576 records,
659 bytes per record, 3328 bytes of original class data following the header.
Those raw bytes start at original VA `009E7459`; severity records follow them.

All words below are packed and may be unaligned. Signed fields use their raw
two's-complement bits. Precision is 24/53/64, not the x87 control word.

| Offset | Field |
| --- | --- |
| 0 | u32 case ID |
| 4 | u32 precision |
| 8 | u32 constructed scenario |
| 12 | u32 raw player field+4D |
| 16 | i32 sign-extended info+2D |
| 20 | i32 sign-extended metadata info+34 |
| 24 | i32 metadata record ID |
| 28 | u32 metadata info-present flag |
| 32 | i32 manager index limit |
| 36, 40 | u32 club+24 / club+39 presence |
| 44 | Three u32 initial PRNG words: CRT, index, bias |
| 56 | Three u32 final PRNG words |
| 68 | Raw 31-byte input recovery row |
| 99 | Raw 31-byte output recovery row |
| 130 | Raw current date, 8 bytes |
| 138 | Raw input date scratch, 8 bytes |
| 146 | Raw output date scratch, 8 bytes |
| 154 | First byte of each of nine allocated 48-byte injury rows |
| 163 | Two sign-extended i32 severity bytes |
| 171 | Two sign-extended i32 injury-kind bytes |
| 179 | Two raw f32 factor encodings |
| 187 | u32 actual returned lookup pointer normalized to one-based injury row |
| 191 | u32 last actual hint AL, zero-extended |
| 195 | u32 lookup-call count |
| 199 | u32 classification-call count |
| 203 | u32 hint-call count |
| 207 | u32 actual recovery date-copy count |
| 211 | i32 encoded elapsed time captured in the reached recovery tail |
| 215 | u32 RNG record count |
| 219 | Eleven 40-byte RNG slots, unused slots zero |

RNG slots have the same shape as ASV1: site, depth, signed bound/result,
three before-state words and three after-state words. The optional last
`006CFEE7` call follows the actual prefix stream. Initial state is never reset
between severity and risk. The first player is present, global record count
is 8 and the input contract requires initialized static flags. Scenario is
coverage metadata; replay derives all behavior from raw inputs.

Locals are captured at exclusive `006CFFBE`. No full original function return
or second-player effect is implied. The remaining 47 bytes of each injury row
are unread in the supported block; the native arena nevertheless checks that
all row/player/info/manager bytes outside the allowed refresh writes stay intact.

[Contracts, evidence and limits](../functions/action-first-risk.md).
