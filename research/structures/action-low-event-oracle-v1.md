# LEW1 — pair risk, low event and original return

Little-endian header: magic `0x3157454C` (LEW1), 24576 records, 2912 bytes
per record and 3328 original classification-table bytes following the header.

Each record starts with the unchanged 896-byte
[PKR1 body](action-pair-risk-oracle-v1.md), without its header/class data.
Its final RNG field at body+212 is the **risk boundary** state; risk draws,
locals and recovery rows likewise describe the state before the event.
The low fixture changes five numeric patterns to respect the event domain
and cover the three adjacent values around 4000.

The following 2016-byte extension uses these relative offsets:

| Offset | Field |
| --- | --- |
| 0 | u32 exit: 1 original low RET20, 0 private normal-boundary stop |
| 4 | u32 actual event-call count |
| 8 | u32 actual admitted-body count |
| 12 | Four u32 actual event arguments: code, severity, source, other |
| 28, 32 | Sign-extended i32 counter before/after |
| 36, 40 | u32 flag before/after |
| 44 | Three risk-boundary RNG words |
| 56 | Three final RNG words |
| 68 | u32 event draw count |
| 72 | Four 40-byte RNG slots, unused slots zero |
| 232 | Two 446-byte input player snapshots |
| 1124 | Two 446-byte final player snapshots |

RNG slots use the existing site/depth/bound/result/before[3]/after[3] layout.
The extension separates event draws from risk draws for storage, preserving
their exact common stream: event[0].before equals risk.final. Bound-zero
records are retained and do not advance state. Normal cases have no event
arguments, admission, event draws or player changes.

The private arena binds source to 20001000 and a separate second player to
20001200; Same_Player uses the source token twice and Absent uses zero for
the second. Absent second snapshots are zero; aliased snapshots are duplicate
views of the same physical player. The event's other argument is always zero,
independent of the risk link. Full-return metadata comes from the original
RET20 path, while rejected admission still counts as an actual event call.

The initial counter/flag and full player bytes are inputs; captured event
arguments, admission, final bytes and final RNG are outputs. Original file,
raw tables and generated-harness identity are sealed by the result manifest.

[Contract, evidence and limitations](../functions/action-low-event.md).
