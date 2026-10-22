# ASS1 — flagged first-player selector

Little endian header: magic `0x31535341` (ASS1), 49152 records, record size
152, reserved zero. Each record has the following byte offsets:

| Offset | Field |
| --- | --- |
| 0 | u32 case ID |
| 4 | u32 PC: 24, 53 or 64 |
| 8 | u32 input f32 factor bits |
| 12 | u32 input class byte, 0..255 interpreted as i8 |
| 16 | u32 severity stack word, low byte interpreted as i8 |
| 20 | Initial RNG: CRT, index, bias (3 u32) |
| 32 | Final RNG: CRT, index, bias (3 u32) |
| 44 | i32 observed __ftol EAX threshold |
| 48 | u32 outgoing event count: 0 or 1 |
| 52 | u32 outgoing code |
| 56 | u32 complete outgoing severity stack word |
| 60 | u32 source token 0x12340000 when selected |
| 64 | u32 other token, always zero |
| 68 | u32 RNG draw count: 1 or 2 |
| 72 | Two 40-byte RNG trace slots |

Each RNG slot: u32 site, depth; i32 bound, result; three u32 before-state
words; three u32 after-state words. Unused slots are zero. No selection
requires zero outgoing arguments. The source token is not dereferenced.

The first draw is site 006D0120 / bound 50000. The optional second draw is
site 006D0155 / bound 11, continuing the first state. The corpus contains no
player snapshots or registration answers; outgoing helper calls stop at a
recording boundary. See the [contract](../functions/action-single-selection.md).
