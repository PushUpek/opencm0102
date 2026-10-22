# ALE1 — complete post-risk loop with actual event/registry effects

Little-endian header: magic `0x31454C41` (ALE1), 12288 records, size 3816,
reserved zero. First record starts at byte 16.

| Offset | Field |
| --- | --- |
| 0,4 | u32 case ID, precision 24/53/64 |
| 8 | Two u32 command arguments, signed low words |
| 16 | Two u32 input factor f32 bit patterns |
| 24 | Two u32 input kind bytes |
| 32 | Two u32 input severity bytes |
| 40 | Two u32 player identity tokens |
| 48,52 | u32 designated token and match mode byte+8EA9 |
| 56 | Two sign-extended i32 info+2D bytes |
| 64 | Two i32 metadata IDs |
| 72,76 | Sign-extended i32 counter before/after |
| 80,84 | u32 match flag before/after |
| 88,100 | Initial/final RNG triples: CRT,index,bias |
| 112 | Two 446-byte input players |
| 1004 | Two 446-byte final players |
| 1896 | u32 actual event count 0..2 |
| 1900,1904,1908 | u32 admission, setter and registration counts |
| 1912 | u32 actual registry iteration-step count |
| 1916,1920,1924 | u32 new, HeapAlloc and teardown HeapFree counts |
| 1928 | u32 ordered global RNG count |
| 1932 | Two 302-byte actual event records |
| 2536 | Sixteen 40-byte global RNG records |
| 3176,3434 | 258-byte initial/final registry snapshots |
| 3692 | Three 12-byte allocations: call site, logical size, identity |
| 3728 | Three u32 real HeapAlloc sizes |
| 3740 | Nineteen u32 free identities in release order |

Event record: u32 site/code, sign-extended i32 severity, u32 source/other;
three before RNG words at +20, three after words at +32, followed by a
258-byte owned registry snapshot at +44. Event order is actual execution order.
Severity is normalized to the signed low argument byte. Unused records and
journal slots are zero. Event snapshots precede the next helper/iteration.

RNG slots contain u32 site/depth, i32 bound/result, three before and three
after words. Selector and helper draws are interleaved in original order;
the corpus has at most 10 used slots. State is never reset between events or
indices. A double-call 2→5 has first.after == second.before.

Player tokens are null, 0x20001000 or 0x20001200; equal tokens describe one
physical player. Null player snapshots are zero. Raw +69/+6D pointers bind
metadata/info in the private arena; equal tokens share the final raw pointers.

Registry snapshot: six u32 fields present, logical u16 count, head, tail,
cursor, number of nodes; nine 26-byte node slots follow. Node slot: five u32
fields identity/payload/size/next/previous, then six raw payload bytes (i32 ID,
i8 code, i8 severity). Normalized identities are header=1, node[i]=100+i,
payload[i]=200+i, null=0. Initial lists have four nodes; at most one is appended.
A logical input count of 65535 may wrap to zero after append.

Native node/header logical size is 14 and payload size 6; original CRT rounds
HeapAlloc to 16. Odin checks its native pointer-width allocation sizes against
these logical kinds. Cleanup executes actual original destruction/free and is
compared with independent actual Odin frees; cleanup is outside game behavior.
See the [contract](../functions/action-loop-events.md).
