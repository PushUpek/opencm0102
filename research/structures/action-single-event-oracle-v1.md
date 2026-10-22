# ASE1 — continuous flagged normal event and real registration

Little-endian header: magic `0x31455341` (ASE1), 24576 records, size 3668,
then 3328 original injury-class bytes. Records begin at file offset 3344.

Each record starts with the 896-byte [PKR1 body](action-pair-risk-oracle-v1.md)
and 2016-byte [LEW1 extension](action-low-event-oracle-v1.md). Here the first
field fixture is forced to >=4000, the fifth caller argument has a nonzero
low byte, and LEW1 exit is always 1 (actual original parent return).
The PKR1 final state and LEW1 pair state describe the risk boundary; LEW1
final state describes the whole function. LEW1 event traces exclude selector
RNG, which has its own ordered trace below. Positive event-call code is 1..5;
severity uses its signed low byte, source is first, other is null.

The following 756-byte extension starts at record+2912:

| Relative offset | Field |
| --- | --- |
| 0 | u32 original fifth argument, low byte nonzero |
| 4 | i32 actual threshold EAX returned by __ftol |
| 8 | u32 selector draw count (1 or 2) |
| 12 | Two 40-byte selector RNG slots |
| 92 | u32 actual registration call count |
| 96 | u32 actual registry iterator step count |
| 100 | u32 original operator-new call count |
| 104 | u32 real HeapAlloc call count |
| 108 | u32 real HeapFree call count during cleanup |
| 112 | u32 actual setter call count |
| 116 | 258-byte initial owned registry snapshot |
| 374 | 258-byte final owned registry snapshot |
| 632 | Three allocations: u32 original call site, logical size, identity |
| 668 | Three u32 actual HeapAlloc sizes |
| 680 | Nineteen u32 actual free identities, in release order |

Unused trace/journal slots are zero. A 40-byte draw is u32 site/depth,
i32 bound/result, three u32 before words and three after words (CRT,index,bias).

Registry snapshots use normalized identities: null=0, header=1,
node[i]=100+i and payload[i]=200+i. Six u32 header fields describe present,
logical u16 count, head, tail, cursor and number of owned nodes. Nine packed
26-byte node slots follow: five u32 fields (node identity, payload identity,
logical payload size, next, previous), then six payload bytes (i32 metadata ID,
i8 code, i8 severity). Unused nodes are zero. Maximum fixture input is eight
nodes; a registration can append a ninth. Logical count can start at 65535.

Snapshots precede teardown. Teardown executes original destruction and
freeing; its journal is matched to actual independent Odin frees. It is not
part of the function's game behavior. Native 14-byte headers/nodes and 6-byte
payloads round to 16-byte HeapAlloc requests; Odin native pointer-width sizes
are checked separately against their corresponding logical allocation kinds.
