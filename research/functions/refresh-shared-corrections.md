# Shared refresh corrections after F5

Target `cm0102.exe`, SHA256
`0c78e7da6d0bcb4603fa179449bbe6d1b6b5e1c627a22c445d14d489bd9bff86`.
This extends the existing continuous refresh port beyond F5 creation. The
original exception-masked, nearest-even x87 modes24/53/64 are tested separately.
No live match or complete refresh-function claim is made.

## First three added blocks

`src/sim/penalty/working_after_f5.odin` implements:

| Original range | Condition | Binary32 stores |
| --- | --- | --- |
| 006EE239..006EE2CC | staffID>=staff limit returns immediately; otherwise unsigned database0A>8 and signed staff5B<15 | 7D/F5/C1 *.95; F1/9D/95 *.9 |
| 006EE2CD..006EE36D | non-null resolved link, flags&40000; draw bounded(50), then signed staff5A+age<draw | F5/95/91/C1 *.95; 9D/F1 *.9 |
| 006EE36E..006EE45A | resolved link and staff61 record; signed link44<-25, other44<15, staff5B<10, other0B>3750 and other0B>signed club80+250 | F5 *.95; 7D *.9; additionally link44<-75 scales F1/9D/99 *.9 and95/C1 *.95 |

The link is the lookup result saved in original frame local2C by004CF5F0,
not the club pointer or the manager entry. The other record is read through
staff+61; its semantic label is deliberately left open. No guessed label is
needed to preserve the actual pointer tests, signedness or arithmetic.

All factors are **binary32**, notably .95 bits3F733333 and .9 bits3F666666.
The positive multipliers preserve either sign of zero. To keep intermediate
reloads normal and leave headroom for later multiplication, the API accepts
zero or finite values with2^-120<=abs(value)<=2^120. Null staff/match/club
inputs, negative staff IDs and arbitrary alias resolution are outside this
fragment's contract.

The conditional random draw uses the existing verified table/CRT port in
`src/sim/random/stream.odin`. A skipped block consumes no draw, including
staff-limit exits and null links. On the active path it consumes exactly one
draw even if the comparison does not trigger a multiplier. The test compares
its actual return and the resulting CRT state, table index and bias. Clock
seeding and the ordering of draws throughout a running match remain separate.

The isolated oracle checks three cumulative endpoints, each restarted with
identical inputs and random state. It supplies the original register/frame
inputs and executes all original instructions in each tested block. A small
call wrapper records the return from the **real** original0090CFC0; it does not
replace the random algorithm. The null-link branch is cropped to the endpoint
instead of entering the unmodeled range at006EE72E. Staff IDs beyond the limit
use the original early return at006EECA2. Game files are unchanged on disk.

Evidence:

- `after-f5-result.json`:589,824 cases,23,003,136 comparisons, zero differences;
  86,016 native random draws and28,896 wraps. Includes signed zeros, all
  signed database-byte boundary interpretations, signed staff qualities,
  staff IDs0/15/16/17/INT32_MAX, null links/other records and strict thresholds.
- `refresh-through-after-f5-result.json`:98,304 full-prefix cases,
  9,142,272 comparisons, zero differences through006EE45A. The earlier F5
  checkpoint is preserved by a private snapshot hook that first executes
  the original FSTP at006EE231, then captures values without changing flags,
  registers or remaining x87 stack. All34 endpoint floats and random state
  are compared in addition to earlier intermediate results. This full-prefix
  corpus uses valid staff IDs below the limit and resolved non-null links;
  the other gate cases are covered by the isolated oracle.

## Three accumulating F5 flag blocks

`src/sim/penalty/working_link_flags.odin` preserves independent tests and
individual binary32 stores. Multiple matching masks compound their effects.

| Original range | Flag mask | F5 correction |
| --- | --- | --- |
| 006EE45B..006EE496 | 17 | staff5B>15 and staff57>15:binary32(1.1), else staff5B<5:binary32(.9) |
| 006EE497..006EE4CB | 2088 | (other0B>4250 and staff5B<10) or staff5B<5:binary32(.9) |
| 006EE4CC..006EE502 | 38DA00 | staff5B==1:binary32(.8), else staff5B<6:binary32(.95) |

The original2088 branch dereferences staff61 before testing staff quality.
The API therefore requires that record when this flag mask is active, even
when the quality alone would satisfy the arithmetic condition. It returns an
invalid-input result for a missing record rather than modeling a native fault.

`link-flags-result.json` records4,423,680 original comparisons, zero differences:
all32 individual flag bits, eight combined/empty cases, all256 signed staff5B
values, staff57 samples, other0B4249/4250/4251, signed zeros and bounded normal
float values. Three phases verify the cumulative result after each block.

`refresh-through-link-flags-result.json` records98,304 continuous-prefix cases
and9,240,576 comparisons, zero differences through006EE502. It adds current
staff-quality boundary samples, combined flags, other-record thresholds and
checks the earlier random state unchanged across these three blocks. A private
hook saves F5 before the first flag test, then executes its original TEST and
reassembled JZ/fallthrough destinations; earlier endpoint comparisons retain
their own checkpoint values.

## Remaining work

The next unported range starts at006EE503. Flag20000 has a deterministic
low-quality path or a bounded(20) fallback. Flag40 has a similar path but its
fallback uses **bounded(25)**. When both are set their calls can accumulate;
their exact order and fast-path conditions must be preserved. Subsequent
relationship predicates begin at006EE72E. Full integration, general club
aliases/parents, derived int16 input construction and live match/GUI validation
remain open. Original function end:006EECA9.
