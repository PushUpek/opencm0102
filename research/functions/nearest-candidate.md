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
an unused penalty fragment in private memory. The completed production Odin predicate and differential check are described below.

## Odin API and completed corpus comparison

`Selection_Subject` supplies opaque identity, signed x/y, and the already
resolved unsigned tactical word. `[20]Selection_Candidate` supplies the
selected side in original order: opaque identity, signed slot, busy byte and
signed x/y. `is_nearest_candidate` returns `(nearest, ok)` and uses the existing
float32 lookup. Identities model pointer equality without dereferencing memory;
the adapter remains responsible for side selection and tactical-word lookup.

The API rejects coordinates outside x=0..8/y=0..11 only on paths that actually
read them: subject/target always, eligible candidates until a decision. Negative
slots, self and busy candidates are skipped; the original zero-distance early
return also skips candidate geometry. Rejection is an API policy, not claimed
original behavior on out-of-domain inputs. Candidate slot 11 is not rejected.
Inputs are values; no state, RNG or pointers are modified.

[Port report](../experiments/nearest-candidate-port-result.json): 839,808 exact
Boolean comparisons, zero mismatches, 1,473 invalid-coordinate rejections,
four skipped-invalid-coordinate path checks and a detected output mutation.
The corpus was generated independently before the port. Original PC24/53/64
all agree because this predicate compares exact stored float32 lookup values.

```sh
python3 tools/penalty_oracle/check_nearest_candidate.py
```

## Bounded live replay

The isolated session advanced through the previous shootout (not traced here)
to the ordinary Premier Division match Blackburn–Arsenal, 18 August 2001.
The starting XI excludes injured Bergkamp, replaced by Ljungberg. The tracer
was attached unarmed at Kick Off, then armed before starting ordinary play.

The capture records entry-resolved subject identity/coordinates/tactical word,
all twenty ordered candidates' identities/slots/busy bytes/coordinates, target,
match clock, return address, x87, and entry/exit PRNG. The four immediate
return sites are allowed explicitly; each dynamic return breakpoint is removed
at exit, and the next call supplies its own return. A controlled attach fixture
checks sixteen calls alternating between two return sites, both AL values,
x87 and successful child completion before live use.

[Live result](../experiments/selector-live-01-result.json): 100 calls match
Odin, with clock 4..55 and boundary 495. Return sites `006BA0C9` / `006BA0EE`
have 24 calls each; `006BA653` / `006BA678` have 26 each. Both sides have
50 calls. All 200 x87 samples are `027F`, with identical PRNG at each call's
entry/exit. Five instruction bytes were independently checked unchanged after
detach. Mutating the first captured result is detected by the Odin replay.

All captured tactical words equal 1. Input/output witnesses imply 84 rejecting
closer candidates, 7 rejecting ties and 9 accepting scans. These classifications
are inferred from captured inputs and observed AL, not internal branch probes.
No live coverage is claimed for other tactical words or the zero-distance early
accept path. This is a bounded primary-thread measurement, with software timing
effects, not a whole-match replay. Capture resolves the original tactical-word
pointer traversal; the Odin API receives its final value explicitly.

The game later advanced outside the trace and is paused at minute 71 on the
Arsenal Tactics screen following Henry's red card. That later event is outside
the 100-call evidence.

```sh
python3 tools/runtime_probe/check_selector_trace.py --label selector-live-01 --gui selector-match-ready.png selector-observing.png selector-final-state.png
```

```sh
python3 tools/penalty_oracle/run_nearest_candidate.py
```
