# Attribute product and RNG gate: 006C723B..006C72C4

Port: `geometry.choice_attribute_gate` plus `choice_attribute_gate_passes`.
[Byte audit](../experiments/choice-attribute-gate-audit.json) fingerprints 37
instructions / 142 bytes through the neighbor call, including the exact double
at 00967880. Reproduce with `python3 tools/choice_audit/attribute_gate.py`.

If the candidate's direct tactical word is exactly 1, skip this entire block:
no product, threshold, 006C7293 draw or 006C72C4 neighbor call is evaluated.
Otherwise sign-extend candidate bytes +104/+105 and subject byte +10B. Compute
`product = 38 * candidate104 * candidate105 * subject10B`. The full signed-byte
domain fits i32, including -128 cubed times 38.

Load the integer with FILD, multiply at current x87 PC by the original double
0.1 (`7205759403792794 * 2^-56`), then store the threshold as binary64. The
store rounds separately to 53 bits, including when the arithmetic PC is 64.
The implementation carries exact integers in 2^-56 units and performs both
rounding steps explicitly.

The RNG bound is **six times the bound score after the initial/goal blocks**,
with x86 signed-dword wrapping. It is not the context score modified by manager
or positional corrections. The real bounded RNG is called even if the later
comparison rejects the neighbor path.

Crucial stack alias: product initially occupies local 64. While the RNG bound
is still pushed, `MOV [ESP+68],EAX` stores the returned draw into that same
local 64. After removing the pushed argument, FILD reads the **draw**, not the
old product. The FCOMP therefore tests `draw <= stored_threshold`. Equality
also reaches the neighbor call. The initial product-only interpretation failed
against native case 57 and was corrected before accepting the port.

`choice_attribute_gate` prepares the arithmetic and independently determined
bound. The checker invokes the existing actual Odin RNG port using that bound,
then `choice_attribute_gate_passes` decides whether to call the neighbor helper.
The supplied PRNG state is the reached event's input; the full caller's ordered
RNG replay separately proves that state is continuous from the case's initial
state, including recursive draws and all preceding events. No observed draw
value, bound, product, threshold or predicate result is supplied as an answer
to this composed calculation.

## CCH9 observations

The original RNG observer records product, bound, returned draw and the stored
binary64 threshold at site 006C7293. The caller frame is located through the
cdecl observer frame pointer; the temporary pushed bound is accounted for.
The neighbor observer calls the actual original 006BCE80 and records only its
called tag, retaining its real return and output pointers. No helper is mocked.
All baseline/observer comparisons cover these changes as well as the full
arena, outputs, selected identity, final score, RNG, x87 control/TOP and sentinel.

The replay independently checks every gate event, draw presence/count, bound,
result, RNG after-state, exact saved threshold and neighbor-call decision.
The global RNG trace checker also uses the computed gate bound at this root
site, and compares all recursive events in sequence.

Fixture IDs 300..347 add twelve signed-byte triples (including -128, 127,
zero and mixed signs), exact tactic word 1 on/off, both physical teams and all
three PCs. The subject is placed in its half so these fixtures reach the
checkpoint instead of the earlier caller exit. All 24 triple/tactic cells must reach six checkpoints each. Existing
fixtures additionally reach positive/zero/negative products with both taken
and rejected neighbor paths. Negative wrapped bounds retain the original RNG
behavior; they are not clamped or normalized.

See [current report](../experiments/choice-caller-acquisition-result.json) for
counts and detected mutations. This bounded corpus does not enumerate all
signed triples, scores or RNG states. No native draw exactly equal to the
threshold has been selected yet; the <= relation is established by the original
FCOMP/AH-bit branch, not claimed as targeted dynamic boundary coverage.

The neighbor's chosen coordinates/result and subsequent scoring after
006C72C4 remain separate composition work. Full proposal generation, dispatcher
integration, full-state closure and live equality remain open.

Current regression: 1044 calls, 6,684 gate checkpoints, zero differences and
identical repeats. All 48 mutations are detected. The gate is skipped 570
times; all six sign/neighbor-decision combinations are reached. Forty distinct
products have a precision-sensitive stored threshold in this corpus.
