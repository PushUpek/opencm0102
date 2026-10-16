# Candidate-choice power bonus

The bounded numeric dependency at `006C76A1..006C76BD` now has an original
oracle and Odin port: `numeric.choice_power_bonus`.

## Reachable domain

At 006C75E3 BL is zeroed. The following loop visits exactly 20 records and
adds either zero, one or three to BL for each record. Thus its range is 0..60,
without signed-byte overflow. The power branch requires BL < 3, a nonzero
caller flag at stack+11 and signed stack+10 < 1. It can therefore supply only
count 0, 1 or 2. The three math inputs are `(3-count, 3.0)`.

The original instructions FILD the base, FLD double 3, call 00945FF0,
multiply by original double 100, then call the original truncating 00945640.
00945FF0 uses FXCH and serializes those arguments before 00946012. Its
positive finite path performs FYL2X and the FRNDINT/F2XM1/FSCALE sequence
in 0094BBD0. It also restores the caller control word. The initial math flag
DE2F84 selects a return path; both zero and one were checked.

The port reproduces only the consumed integer result, **2700 / 800 / 100**,
for masked exceptions and nearest-even PC24/53/64. It rejects counts >=3
and unsupported precisions. It does not implement a generic power function.
The surrounding flags, scan, previous-score additions and full caller remain
outside this small numeric API.

## Verification

[Report](../experiments/choice-power-result.json): 180 cases = three counts ×
three precisions × two math flags × five initial stack depths × two initial
precision-sticky states. Zero integer differences; identical full binary repeat;
six mutations detected. The native harness checks x87 control, stack depth,
and all lower-stack sentinels.

The corpus also records raw f80 values immediately after power and after
multiplication. On this Wine/x87 host PC64 computes 3³ as
`01000000000000d80340` (little-endian f80), just above exact 27. The scaled
value still truncates to 2700. PC24 and PC53 produce exact 27. The port
promises the final EAX result, not equality of internal transcendental residue.
These observations describe the tested host; no cross-CPU bitwise guarantee
for FYL2X/F2XM1 is claimed.

The original caller fragment, CRT power helpers and ftol execute in a private
PE mapping. Four absolute operands on the reached path are fingerprinted and
rebased. The complete caller fragment is fingerprinted before a private return
is inserted at 006C76BE. Passive observers save/reload f80 without converting
it to host doubles; the original relocated FMUL executes in a trampoline.
Masked exceptions and positive normal results do not reach CRT error callbacks;
none is mocked. Shared loader also patches an unrelated unused penalty block.
Original game files remain unchanged.

Run `python3 tools/penalty_oracle/run_choice_power.py` in the local Wine environment.
Static instructions and count-domain proof are in [the export](choice-power-static.json).
The external record family 00897DC0, full candidate choice and live equality
remain open.
