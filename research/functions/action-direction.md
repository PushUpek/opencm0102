# Action direction: 00713E90

Complete original closure `00713E90 -> 006CB6C0 / 00945640`, ported in
`src/sim/geometry/action_direction.odin`. The caller at 006C76F4 supplies action
0x5D and explicit source/target coordinates; they are not necessarily the player's
current coordinates. The function receives ECX subject and seven stack arguments,
returns AL and consumes 28 stack bytes.

It first clears the output short, including on early return. Eleven action words
(5B,5C,3D,36,34,37,5A,33,35,39,03) return 2 immediately. Otherwise 006CB6C0
selects match+8ED8 for identical coordinates, or the runtime word at
B67C30 + 2*(signed-byte dy + 24*signed-byte dx). The selected table word is an
explicit normalized input; table initialization is outside this port.

Subtract current angle subject+19A as a wrapping short. Form signed-short
absolute magnitude, fold values above 180 with 360-magnitude, and multiply
by the original sign, preserving even the -32768 case. This is the actual
short arithmetic, not a conventional normalized shortest-angle replacement.

The x87 sequence is FMUL f32 18, FSUB subject+E5 f32, FSUBR f32 90, then
original truncating __ftol. Each operation rounds at the selected precision.
The numeric port uses exact dyadics for finite operands zero or magnitude
2^-32..5000. Signed-short delta > short(threshold) returns 0;
otherwise delta < short(-threshold) returns 1. Other cases return the raw byte
subject+2C, including values above 2. Returns 0/1 write low short
`(20 - signed-byte attribute)*12`, using backing record +30/+3B respectively.
The output is non-aliasing; there is no RNG inside this closure.

## Verification

[Report](../experiments/action-direction-result.json): all 65,536 action words
under PC24/53/64, 196,608 comparisons, zero differences and identical repeat.
Compare AL, output word, threshold observation tag, full ftol EAX and signed
delta. 17,552 input fixtures change threshold with precision. Seven mutations
are detected. Native output canaries, subject bytes, x87 control and stack
are preserved.

The oracle executes original instructions in a private PE image. Three absolute
data references are fingerprinted and rebased. A passive observer at 00713F7D
records EAX/DI and replays MOV ECX,EAX / NEG ECX / CMP DI,AX with flags intact.
The shared loader also patches an unrelated unused penalty fragment; no applicable
helper is mocked. Original game files are untouched.

Run `python3 tools/penalty_oracle/run_action_direction.py` in the local Wine
environment. This closes a helper within the documented numeric/pointer domain;
full 006C6A30 selection, integration and live equality remain open.
