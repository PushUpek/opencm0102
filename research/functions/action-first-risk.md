# 006CFE10: continuous first-player refresh and risk

`geometry.action_first_risk` extends the independently ported severity prefix
through exclusive `006CFFBE`, before the second player's argument is loaded.
It composes real `0062ED70 → 0062C680`, `0062EC00`, `0062ECE0` and the
first player's risk arithmetic. It does not complete the full function,
event selection/registration, action return or dispatcher epilogue.

## Actual record graph and order

Inputs are the copied initial PRNG and raw table, PC24/53/64, player field+4D,
signed info+2D, raw metadata/31-byte recovery row/date scratch, raw 48-byte
injury rows and original classification table data. No lookup token, hint,
class answer, risk factor or RNG answer is accepted from a captured trace.
Source+69/+6D must be valid. The native graph uses distinct player, metadata,
manager and table storage; the read-only info block is shared by source+6D
and metadata+61. Other pointer aliases have not been validated here.

The port first executes the whole severity prefix, then calls the existing
`records.recovery_lookup_clubless` contract with the same precision and actual
raw inputs. Refresh can change the 31-byte row and shared date scratch before
the resulting row index is interpreted. A nonzero token selects the first
byte of the resulting 48-byte row; `records.injury_class` performs its original
signed stride-13 table access. The base risk multiplier becomes 6 instead of
4. RNG at `006CFEE7`, bound 25, follows the entire prefix stream. A nonzero
result doubles the first severity byte with byte wrapping; zero preserves it.

The initialized-static/cold-refresh limitations of the
[existing contract](recovery-refresh.md) remain: reached cold updates require
null club pointers and injury index -1 after normalization. Cached-date and
missing-metadata-info exits may still select an existing active injury row.
Global record count, manager+8 index limit and allocated injury-row count
remain distinct. Negative IDs and cold club/active-injury paths are rejected.

After the first risk calculation has been stored to f32, the original reads
`0062ECE0`. A nonzero result causes a second actual call. Both use the row
**after** refresh; the numeric port consumes the independently calculated
hint, not the oracle's captured return value. The second severity, injury kind
and base factor remain at the values initialized by the prefix.

## Independent x87 arithmetic

`numeric.action_first_injury_risk` accepts field+4D signed zero or finite
absolute magnitude 2^-32..32768, all signed info+2D bytes and hint 0..127.
It reuses bounded integer-significand binary arithmetic, including rounded
division, and independently encodes the original f32 stores. Host float
expressions are not used to approximate the original instruction sequence.

At the selected x87 precision, it evaluates, rounding each instruction:

1. Denominator: `field4D * 0.5 + 5000`; values <=1000 become 1000.
2. Divide 10000 by it, then multiply by 4 or 6 according to the actual lookup.
3. For info+2D >10, multiply by the signed byte, then the **binary32**
   coefficient `0x3DCCCCCD`. Otherwise evaluate
   `(info2D-10) * coefficient + 1` before multiplying the risk.
4. Store that result to f32. If hint is nonzero, independently evaluate
   `hint * binary64(0.5) + binary64(1.5)`, cap only values >3 to f32 3,
   multiply the already stored first factor and store f32 again.

The first store is a real rounding boundary. The coefficient is not replaced
with binary64 0.1, and risk is not clamped to an assumed positive physical
range. For the native case with field4D=0, info2D=0, no active injury and
hint=1, PC24 produces `00000000`, while PC53/64 produce `B4800000`.
This difference is reproduced independently. The matrix has 2617 distinct
input triplets whose final f32 result changes with PC.

## Native oracle and comparison

The private native PE maps the original bytes and executes the continuous
`006CFE10..006CFFBE` instruction sequence with actual lookup, refresh, date
helpers, converter, class table, hint and RNG. Only observer call sites,
absolute relocations and the explicit stopping boundary are changed in memory.
The game entrypoint is not invoked, and the running game is not attached.

Baseline calls have no RNG/helper observers. Observed calls forward to the
same actual functions and record returned lookup pointers, hint bytes, helper
counts, date-copy count, elapsed time and every ordered RNG record. Normalized
lookup tokens come from the **actual returned pointer**. Baseline/observed
arena, locals, RNG and date scratch are identical. No helper answers are
stubbed or injected. The match pointer is 1 and the second player argument is
poison; both remain unread in this block.

At `006CFFBE`, both passes capture six initialized locals and privately unwind
the frame. This is a prefix comparison, **not an original full return for a
present player**. Native checks cover ESP, EBP/EBX/ESI/EDI, CW, TOP and SEH;
the complete 64 KiB input arena's allowed write footprint is checked against
the actual refreshed row. Metadata, player, info, injury rows, manager and
other arena/guard bytes remain unchanged; static date/cache area and current
date are checked separately. Arbitrary scratch flags/registers, full x87
status and temporary extended-register residues are outside the contract.

The [audit](../experiments/action-first-risk-audit.json) verifies all 125
instructions against the original hash-checked PE and an independent decoder,
all actual constant widths/bits and 360 deduplicated relocation operands over
the composed dependencies. CFG analysis prunes only the explicit first-null
edge in this block, proves boundary ESP delta -40 and x87 depth zero, and
links the separately audited conditional recovery closure.

[Native result](../experiments/action-first-risk-result.json): **24576 cases,
125133 ordered RNG, 0 differences**, PC24/53/64; 9216 actual refreshes,
9216 active rows, 9216 nonzero hints, 6144 normalized indices, 9216 cached
club-pointer cases, 3072 missing-info and 3072 out-of-global-count cases.
All 11 call sites and every draw count 4..11 occur. The matrix contains
8814 severity doublings, 402 zero injury draws, 207 negative wrapped severity
bytes, 510 zero-bound RNG calls and 12498 index wraps. It reaches all 53
distinct bytes in the original signed classification table and 61 hint values.
Repeated corpora are identical and all **38 mutations** are detected.

```sh
PYTHONDONTWRITEBYTECODE=1 python3 tools/penalty_oracle/run_action_first_risk.py
```

One original corpus is retained in ignored `build/`; repeat/mutation copies
are removed after success. [Binary format](../structures/action-first-risk-oracle-v1.md).

Next: second-player risk, including its branch that reads the **first**
player's info+2D; then low-field early event, full event selection and
composition with owned registration. Cold club/active-injury refresh,
remaining large action helpers, epilogue and live remain open in point 10.
