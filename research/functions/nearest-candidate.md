# First bounded selection predicate: 006C3010

Chosen from the main state loop `006B98C0`, which calls it at `006BA0C4`,
`006BA0E9`, `006BA64E`, `006BA673`. It is a small geometry consumer adjacent
to the larger action-dispatch path; it is not the full `007109F0` dispatcher.
[Instruction export and references](nearest-candidate-static.json).

ABI: ECX is the match, stack arguments are subject pointer, target x, target y;
callee pops twelve bytes. Only AL is the Boolean result. The subject supplies
side (`+27`), signed pitch coordinates (`+102/+103`), match pointer (`+19E`)
and slot (`+19`). The selected side has twenty entries at match `+4796`,
stride `1BE`, side stride `22D8`. Candidate filtering reads signed slot
`+19`, identity and busy byte `+2B`. Normal coordinates are x=0..8, y=0..11.

Dependencies are the original side-byte getter `00714D30`, geometry lookup
`006F09B0`, and tactical-word getter `00717410 → 006C38C0`. The latter uses
the subject's match pointer, side and slot to read a word from the first two
tactic pointers at match `+8EBC`; null match or a slot outside 0..10 yields zero.
The meaning of tactical word 1 is left unnamed.

Behavior confirmed against original instructions:

- A subject at distance zero returns true immediately unless its tactical word
  equals exactly 1.
- Scan the subject's side: skip negative candidate slots, the subject itself,
  and candidates with nonzero busy byte.
- Any strictly closer eligible candidate makes the result false.
- Equal distance also makes it false when the **subject's** tactical word is 1.
- Otherwise return true. Candidate role is not consulted for this tie rule.

The assembly stores distances to float32 before comparisons. No RNG, writes,
or events occur in this bounded predicate or its four dependencies. A
nonnegative candidate slot 11 still passes its initial filter; this is distinct
from the subject role getter's 0..10 bounds.

Before a production port, `nearest_candidate.c` executes the original function
and all relative-call dependencies in a private PE. Only its absolute zero
constant and geometry-table operand are relocated. Twelve fixtures cover no
rival, closer/equal/farther, inactive/busy/self, subject role 1/2, last entry,
slot 11 and the opposite side. Every 108×108 source/target pair is run for both
sides and PC24/53/64: **839,808 original cases**, zero contract mismatches,
identical repeat, no match-buffer writes and unchanged control word.

[Original-case report](../experiments/nearest-candidate-original-result.json).
Case bytes remain in ignored `build/nearest-candidate-original.bin`; fixture
generation and output ordering are versioned. These are synthetic original
cases, not a live selection trace. The shared PE loader additionally patches
an unused penalty fragment in private memory. A production Odin selection
predicate and differential test against these case bytes are the next work.

```sh
python3 tools/penalty_oracle/run_nearest_candidate.py
```
