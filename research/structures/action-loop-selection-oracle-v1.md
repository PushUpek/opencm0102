# ALS1 — one post-correction loop selector

Little-endian header: magic `0x31534C41` (ALS1), 49152 records, size 200,
reserved zero. Records follow at byte 16.

| Offset | Field |
| --- | --- |
| 0 | u32 case ID |
| 4 | u32 precision 24/53/64 |
| 8 | u32 current index 0/1 |
| 12 | u32 current corrected f32 factor bits |
| 16 | u32 own command argument, consumed as signed low word |
| 20 | u32 own kind byte, interpreted as i8 |
| 24 | u32 own severity argument, consumed as signed low byte |
| 28 | Two u32 player identity tokens |
| 36 | u32 match byte+8EA9 |
| 40 | Three initial RNG words: CRT,index,bias |
| 52 | Three final RNG words |
| 64 | i32 actual __ftol EAX threshold |
| 68 | u32 exit kind: 1 original early RET20, 0 private continuation stop |
| 72 | u32 outgoing event count 0..2 |
| 76 | u32 RNG count 1..2 |
| 80 | Two 20-byte event boundary records |
| 120 | Two 40-byte RNG records |

Event record: u32 original call site, u32 code, sign-extended i32 severity,
u32 source token, u32 other token. Unused records are zero. Only the signed
severity byte is semantic; undefined upper stack bytes are canonicalized.
Source token is 0x12340000; partner is null, equal source or 0x56780000.
The selector does not dereference those tokens; match uses a private arena.

RNG record: u32 site/depth, i32 bound/result, three u32 before and three u32
after words. Unused records are zero. Draw1 is 006D0394/bound50000; optional
draw2 is 006D03E0/5, 006D0474/11 or 006D04E8/9. No event-helper draw is present.

Two outgoing records occur only for the original random no-partner code2→code5
fallthrough (sites 006D04C5 then 006D055F). Continuation stops at 006D0564 before
increment; early returns use original parent epilogues. No full-loop claim.
