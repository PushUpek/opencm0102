# Pressure/context corrections: 006C77FF..006C78E9

Ports: `geometry.choice_pressure_adjust`, `numeric.choice_pressure_values`.
The [static audit](../experiments/choice-pressure-adjust-audit.json) checks all
58 instructions / 234 bytes against the original EXE, three actual ftol call
sites and constants 1.5 (double), 10, -40 and -20 (float).
Reproduce: `python3 tools/choice_audit/pressure_adjust.py` and
`python3 tools/penalty_oracle/run_choice_caller.py`.

## Branches and arithmetic

Use the independently computed nearest opposing-player distance at the selected
target. If it is strictly greater than 1.5 and the target is outside the attack
box, compute `-700*(signed source.106+5)/coefficient` and
`-500*(signed source.106+5)/coefficient`. This branch has priority even when the
neighbor step moved the target. Each FDIV rounds directly at PC24/53/64 before
its own truncating ftol; there is no intermediate double store.

Otherwise, only when the target did not move, compute the shared base in order:
`(10-candidate.AD)*(30-signed source.10B)*coefficient`. Round each subtraction
and multiplication at the selected x87 precision. Independently multiply this
base by -40 and -20, rounding and converting each result. The second product
uses the retained base, rather than the first converted product.

Add the first conversion to the preceding position/context-four value with
x86 low-dword wrapping. Store the second conversion in the secondary context
slot, initially zero. The skipped branch preserves context-four and zero.
This block does not change quality or call RNG.

The caller initializes the coefficient from the source record's +1A class-ID
pointer: six module classes select float 1, three select float 0.6 and the
fallback (including null pointer) selects float 0.2. Exact f32 encodings matter.
The fixture constructor supplies class globals 101..106 / 201..203, and default
999; these are explicit synthetic module inputs. Replay decodes those class
identities from input records. They are not claimed to be live game IDs.

## Numeric domain and comparison

The port accepts the three exact coefficient encodings and the existing
candidate-attribute domain: signed zero or finite absolute magnitude
2^-32..5000. Source attributes are signed bytes. Division uses an exact
integer numerator/denominator with nearest-even significant-bit rounding;
multiplication uses signed dyadics in 2^-64 units. No host float division is
used to approximate x87. Signed zeros are compared numerically; repeated native
runs separately require identical raw corpus bytes.

The passive checkpoint at 006C78E9 captures branch, coefficient and both
context slots. Existing numeric hooks record actual raw f80 and full EDX:EAX
at 006C784E/006C78CB and 006C78E0. Independent replay reconstructs all operands
from original arena inputs and prior ports, verifies the branch and exact
conversion count/order, raw values, consumed integers and resulting slots.
Baseline/observer comparison also checks full arena, selected identity,
outputs, score, RNG, x87 control/TOP and diagnostic sentinel.

## Coverage and remaining scope

Fixture IDs 572..667 add 48 patterns, each for both teams and all three PCs:
three coefficients, outside-box division with/without movement, attack-box
multiplication and outside-box multiplication with a coincident opponent.
Four attribute sets include signed-byte extremes, zero division factor,
zero shared base, negative/positive AD and fractional AD. Existing fixtures
also exercise the skipped branch. Class-ID, source attributes, candidate AD,
raw numeric value and all four checkpoint fields have mutation checks.

This is a synthetic bounded corpus, not all float values, class graphs or
eligibility combinations. Subsequent tactic-word-1 scoring at 006C78E9,
full proposal generation, dispatcher integration and live equality remain open.

Regression: **2,004 full calls / 7,644 checkpoints, zero differences**,
identical repeated corpus and all **97 mutations detected**. Branch counts:
skipped 1,767; division 1,545; multiplication 4,332. Every new pattern reaches
six checkpoints. [Machine-readable report](../experiments/choice-caller-acquisition-result.json).
