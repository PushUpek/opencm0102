# AFN1 — original first-null fault and both-null controls

Little-endian header: magic `0x314E4641` (AFN1), 12288 records, size 691,
then 3328 original injury-class bytes. Records start at offset 3344.

| Offset | Field |
| --- | --- |
| 0,4 | u32 case ID, precision 24/53/64 |
| 8,12 | u32 second present (0/1), fifth argument flag |
| 16 | u32 second field4D f32 bits |
| 20,24 | Sign-extended i32 second info2D/info34 bytes |
| 28 | i32 metadata ID |
| 32,36,40,44 | u32 metadata info-present, index limit, club24, club39 |
| 48,60 | Initial/final pre-fault RNG triples |
| 72,103 | 31-byte metadata record before/after |
| 134 | 8-byte current date |
| 142,150 | 8-byte date scratch before/after |
| 158 | Nine original injury-byte fixture values |
| 167 | u32 observed AV count, equal to second-present |
| 171 | u32 original fault instruction VA, or zero for control |
| 175,179 | u32 operation (read=0), actual failing read address |
| 183,187 | u32 actual ESI, EBX from exception context |
| 191 | i32 fault ESP delta relative to harness saved SP |
| 195 | u32 final control word |
| 199 | u32 fault TOP delta modulo8, 7 means one pushed x87 value |
| 203 | Two sign-extended i32 pre-fault severity bytes |
| 211 | Two sign-extended i32 pre-fault kind bytes |
| 219 | Two u32 pre-fault factor bit patterns |
| 227 | u32 injury lookup token |
| 231,235,239 | u32 lookup, classification and date-copy counts |
| 243 | i32 recovery elapsed days |
| 247 | u32 draw count |
| 251 | Eleven 40-byte RNG slots |

Fault records have site=006D0039, read address=0000006D, ESI=0,
EBX=20001000, fault ESP delta=-64 and TOP delta=7. Control records have no
fault context or local capture: those fields are zero; CW still records the
actual original-return control word. The pre-fault factor is only 4/6,
not the never-completed numeric risk result.

RNG slots contain u32 site/depth, i32 bound/result, three before and three
after state words. Original prefix sites plus optional 006CFFF9/bound25 are
present; no hint, selector or event-helper draw can occur after the fault.
Unused slots are zero. Metadata row/date modifications precede the exception.

Faulting records use a private VEH recovery unwind after the original AV.
Only both-null controls execute a complete original parent return. The two
outcomes must never be conflated. See the [contract](../functions/action-first-null.md).
