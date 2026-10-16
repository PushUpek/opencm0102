# Independent first candidate scores

`geometry.choice_initial` now computes the first candidate scores through
006C6EF0 from the recorded roster/tactical/attribute input. It does not consume
an observed distance or score. Full caller scoring remains open.

## Exact sequence

Scan the 20 records opposite match+8EAE in order. Skip negative signed slots
and tactical words with bit 0 set. A null match pointer or slot >=11 yields
word zero through the original tactical helper. Take the smallest original
pitch-distance lookup from candidate coordinates; zero short-circuits and an
empty filtered roster keeps the f32 sentinel 5000. Candidate tactical word is
read directly using candidate side/slot, without testing candidate+19E.

The first x87 sequence is `distance * distance`, multiply by f32 **-50**,
then reverse subtract from f32 **5000**, followed by original truncating ftol.
Each arithmetic instruction rounds independently at PC24/53/64. The port
uses exact dyadics, not host double arithmetic.

Position correction: position_end(candidate) subtracts 1500. Otherwise,
position_half(candidate) adds 10000 when match side 0 and candidate y<3,
or match side 1 and candidate y>8; other true-half cases add 3000. Match side
and candidate side remain distinct inputs to the literal conditions.

If candidate tactical word is exactly 1, the initial quality score is zero
and the next numeric sequence is skipped. Otherwise FLD f32 candidate+4D,
FIADD signed word candidate+35, FSUB f32 **15000**, FMUL f32 **0.25**, then
ftol. The operation order and signed word are preserved.

## Domain

Finite pitch coordinates, match/candidate side 0/1, an active candidate and
valid needed tactical identities/tables. Distance is zero or finite 1..5000;
quality float is zero or finite magnitude 2^-32..5000, with unrestricted signed
i16 word35 and explicit nearest-even PC24/53/64. Unsupported used inputs return
ok=false; the quality float is not evaluated on the exact-word-1 branch.
This is a bounded port, not proof of every possible live caller state.

## Original comparisons

[Wider numeric report](../experiments/choice-initial-numeric-result.json):
62,784 cases = 109 distances × 16 signed words × 12 f32 inputs × three
precisions. Zero differences in 251,136 raw-value/integer comparisons and
identical repeat. Inputs include signed-word extremes, cancellation near
15000, positive/negative tiny operands and adjacent f32 values. 19,632 input
sets differ in raw value across precisions; 3,702 differ in the integer result.
Six targeted mutations are detected.

The native wider oracle executes the original numeric fragments and original
ftol. Four absolute constant operands and both converter calls are fingerprinted;
private returns delimit the sequences. A passive observer stores/reloads f80
without host-double conversion. Shared PE loader also patches an unrelated
unused penalty fragment. Original game files remain unchanged.

[Full-caller report](../experiments/choice-caller-acquisition-result.json):
588 original invocations yield 6,270 checkpoints at 006C6EF0. Odin independently
reconstructs nearest opponent, candidate word, positional bound score and initial
quality score; all four observed fields agree. It also compares the first two
numeric sites' raw dyadic values against its arithmetic. Baseline/observation
and repeat equality remain intact. The new checkpoint trampoline replays MOV
ECX,EBP and the original 0070DFA0 call before rejoining at 006C6EF7.
Three additional mutations of checkpoint distance/bound/quality are detected.
The full-caller mutation suite now has 19 checks.

Run `python3 tools/penalty_oracle/run_choice_initial_numeric.py` and
`python3 tools/penalty_oracle/run_choice_caller.py` in the local Wine environment.

Next independently compute goal/tactical adjustments and manager/context terms
before neighbor/action scoring. The remaining caller conversions/control flow,
full-state domain, dispatcher integration and live equality stay open.
