# Refresh trait draws and record gate

Target:`cm0102.exe`, SHA256
`0c78e7da6d0bcb4603fa179449bbe6d1b6b5e1c627a22c445d14d489bd9bff86`.
This extends the verified continuous prefix beyond006EE502. Original function
end remains006EECA9; later relationship corrections and live-match behavior
are not yet ported or verified.

## Ordered trait blocks

`src/sim/penalty/working_trait_draws.odin` models two independent tests:

| Range | Link flag | Fallback draw |
| --- | --- | --- |
| 006EE503..006EE61C | 20000 | bounded(20) |
| 006EE61D..006EE72D | 40 | bounded(25) |

The first flag is always evaluated before the second. Both can apply. The
following signed conditions select a path with no random draw:

- staff5A<5;
- staff5B<6;
- staff5D<10;
- staff61 points to a valid other record and signed other0D>5250.

The original dereferences staff61 after the first three tests, before testing
other0D. The API rejects a missing record on that path even if an arbitrary
value for other0D would otherwise cause the fallback. When the first three
conditions do not hold, a missing other record is allowed because the original
does not read it. Active inputs must represent a valid resolved link; the
wrapper skips this region when the previous staff gate returned or the link
is absent.

The no-draw path stores F5/91 multiplied by binary32(.8), and9D/F1/95/C1
multiplied by binary32(.9). On the fallback path, the draw is consumed even
if the comparison does not trigger a correction. If signed staff5A<draw,
F5/91/C1 receive binary32(.95), and9D/F1/95 receive binary32(.9).
Every original FSTP boundary is preserved. Positive factors retain either sign
of zero. Numeric inputs have the same zero-or-[2^-120,2^120] magnitude contract
as the earlier shared correction helpers.

The result records each consumed bound and value, in order, plus the number
of no-draw paths. The state object is the existing verified table/CRT stream.
No replacement random distribution or host PRNG is used.

## Record gate and source-selection coupling

006EE72E..006EE744 reloads the match record and returns through the real
006EECA2 epilogue when its byte40 is zero. All nonzero bytes, including128
and255, continue at006EE745; this is a zero test rather than a signed comparison.

That same byte also affects the much earlier home-side source selections:
006EC06D and006EC108 supply `alternate=(record40==0)` to00897590. Away-side
selection uses record41. The full fixture keeps record41=0 and varies
record40=0/1/128/255. Its native expected-source call, selected input row and
Odin `Refresh_Pipeline_Input.alternate` all follow this rule. The wrapper's
explicit source-selection input must be coherent with the supplied record
flags; general raw-record resolution is still a separate task.

An initial continuous comparison that changed record40 while keeping the
home source-selection setup fixed was rejected: PC24, profile2, pattern1,
raw1 disagreed at the first prefix local. Updating the fixture's selected row
and alternate input resolved that difference; no arithmetic was changed.

## Evidence and oracle boundaries

`trait-draws-result.json` records:

- 393,216 isolated scenarios and16,515,072 comparisons, zero differences;
- 290,112 native draws,4,800 no-draw paths and48,192 two-draw cases;
- 71,328 observed wrap cases, including starting one or two entries before
  the table end;
- separate cumulative endpoints after the first block and after both blocks;
- strict threshold samples4/5,5/6,9/10,5249/5250/5251, signed extremes,
  both flags individually/together and unrelated flags;
- all34 float outputs, both consumed bounds/results and complete CRT/index/bias
  state in PC24/53/64. Signed zeros are included.

`refresh-through-trait-draws-result.json` records98,304 continuous scenarios
and13,467,648 comparisons, zero differences through006EE744. This includes
all earlier intermediate checks and the new endpoint fields, ordered draws,
PRNG state and actual continuation/early-return marker. The report includes
counts for two-trait-draw cases, combined50+20+25 cases, wraps and record40
returns.

The original random helper executes unchanged. The call wrapper records50,
then up to two20/25 results. A private hook before006EE503 preserves the prior
34 fields and random state, captures the original high flag before a possible
early return, executes the replaced original MOV instructions and resumes at
006EE50B. Earlier comparison checkpoints retain their own values and state.
The real record40 zero branch returns through the original epilogue; only the
nonzero path reaches the synthetic endpoint at006EE745. Game files are never
patched on disk. Full-prefix staff IDs remain valid and links non-null; other
upstream gate cases were tested by the preceding isolated fragment oracle.

## Next work

The unported interval now begins006EE745. Static decompilation shows the next
helpers compare pointer identity in staff65 relationship records:
547D30 checks offsets10/14/18 against a club pointer;547D60 checks04/08/0C.
547840 checks28/2C/30 against an opponent manager pointer;547810 checks1C/20/24.
These helpers and the downstream arithmetic still require differential tests
and integration. General aliases/club parents, derived int16 input construction,
GUI and an actual match trace remain open.
